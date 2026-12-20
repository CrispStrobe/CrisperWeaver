package com.crispstrobe.crisperweaver;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;

import io.flutter.FlutterInjector;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.embedding.engine.dart.DartExecutor;
import io.flutter.plugin.common.MethodChannel;

/** One headless request. The launcher activity may never have been created. */
final class DictationTranscriber implements MethodChannel.Result {
    interface Listener {
        void onResult(String text, int errorMessage);
    }

    private final Handler main = new Handler(Looper.getMainLooper());
    private final Runnable timeout = () -> finish(null, R.string.ime_timeout);
    private Listener listener;
    private FlutterEngine engine;

    void start(Context context, byte[] pcm, Listener listener) {
        this.listener = listener;
        try {
            engine = new FlutterEngine(context.getApplicationContext());
            DartExecutor executor = engine.getDartExecutor();
            MethodChannel channel = new MethodChannel(executor, "crisperweaver/dictation");
            channel.setMethodCallHandler((call, reply) -> {
                if (!call.method.equals("ready")) {
                    reply.notImplemented();
                    return;
                }
                // Wait for Dart to install its handler. Remove this one so a
                // duplicate handshake cannot submit the same audio twice.
                channel.setMethodCallHandler(null);
                reply.success(null);
                if (engine != null) channel.invokeMethod("transcribe", pcm, this);
            });
            main.postDelayed(timeout, 120_000);
            String bundle = FlutterInjector.instance().flutterLoader().findAppBundlePath();
            executor.executeDartEntrypoint(new DartExecutor.DartEntrypoint(bundle, "dictationMain"));
        } catch (RuntimeException | LinkageError unavailable) {
            finish(null, R.string.ime_failed);
        }
    }

    @Override public void success(Object result) {
        if (result instanceof String) finish((String) result, 0);
        else finish(null, R.string.ime_failed);
    }

    @Override public void error(String code, String message, Object details) {
        switch (code) {
            case "model": finish(null, R.string.ime_model); break;
            case "memory": finish(null, R.string.ime_memory); break;
            case "audio": finish(null, R.string.ime_silence); break;
            default: finish(null, R.string.ime_failed);
        }
    }

    @Override public void notImplemented() {
        finish(null, R.string.ime_failed);
    }

    private void finish(String text, int errorMessage) {
        if (listener == null) return;
        main.removeCallbacks(timeout);
        Listener callback = listener;
        listener = null;
        // Leave the platform message callback before detaching Flutter JNI.
        FlutterEngine completed = engine;
        engine = null;
        if (completed != null) main.post(completed::destroy);
        callback.onResult(text, errorMessage);
    }
}
