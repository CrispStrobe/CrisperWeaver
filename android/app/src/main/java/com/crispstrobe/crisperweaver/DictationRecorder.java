package com.crispstrobe.crisperweaver;

import android.annotation.SuppressLint;
import android.media.AudioFormat;
import android.media.AudioRecord;
import android.media.MediaRecorder;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.ShortBuffer;
import java.util.Arrays;

/** One in-memory utterance. Only the capture thread touches the microphone. */
final class DictationRecorder {
    interface Listener {
        void onAudio(byte[] pcm);
        void onError();
    }

    private static final int RATE = 16_000;
    private static final int LIMIT_SECONDS = 30;
    private final Handler main = new Handler(Looper.getMainLooper());
    private volatile boolean stopped;
    private volatile boolean cancelled;

    void start(Listener listener) {
        new Thread(() -> {
            byte[] pcm = capture();
            main.post(() -> {
                // Focus may have changed while this callback was queued.
                if (cancelled) return;
                if (pcm == null) listener.onError();
                else listener.onAudio(pcm);
            });
        }, "DictationRecorder").start();
    }

    void stop() {
        stopped = true;
    }

    void cancel() {
        cancelled = true;
        stop();
    }

    @SuppressLint("MissingPermission") // The IME checks RECORD_AUDIO before start.
    private byte[] capture() {
        final int mono = AudioFormat.CHANNEL_IN_MONO;
        final int format = AudioFormat.ENCODING_PCM_16BIT;
        try {
            int minimum = AudioRecord.getMinBufferSize(RATE, mono, format);
            if (minimum <= 0 || stopped) return null;
            AudioRecord mic = new AudioRecord(MediaRecorder.AudioSource.VOICE_RECOGNITION,
                    RATE, mono, format, Math.max(minimum, 8192));
            try {
                if (mic.getState() != AudioRecord.STATE_INITIALIZED || stopped) return null;
                mic.startRecording();
                if (mic.getRecordingState() != AudioRecord.RECORDSTATE_RECORDING) return null;

                long deadline = SystemClock.elapsedRealtime() + LIMIT_SECONDS * 1000L;
                byte[] bytes = new byte[RATE * LIMIT_SECONDS * 2];
                ShortBuffer samples = ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN)
                        .asShortBuffer();
                short[] chunk = new short[1024];
                // Non-blocking reads keep cancellation and the time cap effective
                // even if the device stops producing samples.
                while (!stopped && samples.hasRemaining() && SystemClock.elapsedRealtime() < deadline) {
                    int n = mic.read(chunk, 0, Math.min(chunk.length, samples.remaining()),
                            AudioRecord.READ_NON_BLOCKING);
                    if (n < 0) return null;
                    if (n == 0) SystemClock.sleep(10);
                    else samples.put(chunk, 0, n);
                }
                mic.stop();
                if (cancelled || samples.position() == 0) return null;
                return Arrays.copyOf(bytes, samples.position() * 2);
            } finally {
                mic.release();
            }
        } catch (RuntimeException unavailable) {
            // Includes permission revocation between the IME check and start.
            return null;
        }
    }
}
