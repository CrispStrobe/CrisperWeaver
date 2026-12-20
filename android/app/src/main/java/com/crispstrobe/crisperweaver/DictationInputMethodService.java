package com.crispstrobe.crisperweaver;

import android.Manifest;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.inputmethodservice.InputMethodService;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import android.text.InputType;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputConnection;
import android.view.inputmethod.InputMethodManager;
import android.widget.Button;
import android.widget.TextView;

/** Push-to-dictate keyboard. Only Record can open the microphone. */
public final class DictationInputMethodService extends InputMethodService {
    private TextView status;
    private Button record;
    private Button cancel;
    private DictationTarget target;
    private DictationRecorder recorder;
    private boolean transcribing;

    @Override public View onCreateInputView() {
        View view = getLayoutInflater().inflate(R.layout.dictation_keyboard, null);
        status = view.findViewById(R.id.dictation_status);
        record = view.findViewById(R.id.dictation_record);
        cancel = view.findViewById(R.id.dictation_cancel);
        record.setOnClickListener(v -> toggleRecording());
        cancel.setOnClickListener(v -> discard());
        view.findViewById(R.id.dictation_switch).setOnClickListener(v -> {
            discard();
            if (Build.VERSION.SDK_INT >= 28 && switchToPreviousInputMethod()) return;
            getSystemService(InputMethodManager.class).showInputMethodPicker();
        });
        render(0);
        return view;
    }

    // Never enter extracted-text mode, including on small landscape screens.
    @Override public boolean onEvaluateFullscreenMode() {
        return false;
    }

    private boolean hasMicrophonePermission() {
        return checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED;
    }

    private int inputType() {
        EditorInfo info = getCurrentInputEditorInfo();
        return info == null ? InputType.TYPE_NULL : info.inputType;
    }

    private InputConnection visibleEditor() {
        return getCurrentInputStarted() && isInputViewShown() && status != null && status.isShown()
                ? getCurrentInputConnection() : null;
    }

    private void toggleRecording() {
        if (recorder != null) {
            recorder.stop();
            record.setEnabled(false);
            return;
        }
        InputConnection editor = visibleEditor();
        if (editor == null || transcribing || !DictationTarget.accepts(inputType())) return;
        if (!hasMicrophonePermission()) {
            Intent intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.fromParts("package", getPackageName(), null))
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (intent.resolveActivity(getPackageManager()) != null) startActivity(intent);
            else render(R.string.ime_permission);
            return;
        }

        DictationTarget destination = new DictationTarget(editor);
        target = destination;
        recorder = new DictationRecorder();
        render(0);
        recorder.start(new DictationRecorder.Listener() {
            @Override public void onError() {
                if (target == destination) reset(R.string.ime_mic_failed);
            }

            @Override public void onAudio(byte[] pcm) {
                if (target != destination) return;
                recorder = null;
                if (!destination.matches(visibleEditor(), inputType())) {
                    discard();
                    return;
                }
                transcribing = true;
                render(0);
                new DictationTranscriber().start(getApplicationContext(), pcm,
                        (text, error) -> complete(destination, text, error));
            }
        });
    }

    private void complete(DictationTarget destination, String text, int error) {
        transcribing = false;
        if (target != destination) {
            render(0);
            return;
        }
        target = null;
        if (error != 0) {
            render(error);
        } else if (text.trim().isEmpty()) {
            render(R.string.ime_silence);
        } else {
            boolean inserted = destination.commit(visibleEditor(), inputType(), text);
            render(inserted ? R.string.ime_inserted : R.string.ime_rejected);
        }
    }

    private void discard() {
        reset(0);
    }

    private void reset(int message) {
        if (target != null) target.cancel();
        target = null;
        if (recorder != null) recorder.cancel();
        recorder = null;
        // An in-flight native decode must unwind and release its model before
        // another can start. Its result has lost its destination immediately.
        render(message);
    }

    private void render(int message) {
        if (status == null) return;
        boolean allowed = DictationTarget.accepts(inputType());
        boolean granted = hasMicrophonePermission();
        record.setEnabled(allowed && !transcribing);
        record.setText(recorder != null ? R.string.ime_stop
                : granted ? R.string.ime_record : R.string.ime_settings);
        cancel.setEnabled(target != null);
        if (!allowed) message = R.string.ime_unavailable;
        else if (!granted) message = R.string.ime_permission;
        else if (recorder != null) message = R.string.ime_listening;
        else if (transcribing) message = target == null ? R.string.ime_discarded : R.string.ime_working;
        else if (message == 0) message = R.string.ime_ready;
        status.setText(message);
    }

    @Override public void onStartInput(EditorInfo info, boolean restarting) {
        super.onStartInput(info, restarting);
        discard();
    }

    @Override public void onStartInputView(EditorInfo info, boolean restarting) {
        super.onStartInputView(info, restarting);
        render(0);
    }

    @Override public void onUpdateSelection(int oldStart, int oldEnd, int start, int end,
            int candidatesStart, int candidatesEnd) {
        super.onUpdateSelection(oldStart, oldEnd, start, end, candidatesStart, candidatesEnd);
        if (target != null && (oldStart != start || oldEnd != end)) discard();
    }

    @Override public void onFinishInputView(boolean finishingInput) {
        discard();
        super.onFinishInputView(finishingInput);
    }

    @Override public void onFinishInput() {
        discard();
        super.onFinishInput();
    }

    @Override public void onUnbindInput() {
        // A client can disconnect without first finishing its input view.
        discard();
        super.onUnbindInput();
    }

    @Override public void onWindowHidden() {
        discard();
        super.onWindowHidden();
    }

    @Override public void onDestroy() {
        status = null;
        record = null;
        cancel = null;
        discard();
        super.onDestroy();
    }
}
