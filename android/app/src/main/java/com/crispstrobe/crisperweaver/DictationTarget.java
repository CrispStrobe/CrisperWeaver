package com.crispstrobe.crisperweaver;

import android.text.InputType;
import android.view.inputmethod.InputConnection;

/** Single-use destination for one utterance. Confined to the IME's main thread. */
final class DictationTarget {
    private InputConnection editor;

    DictationTarget(InputConnection editor) {
        this.editor = editor;
    }

    static boolean accepts(int type) {
        if ((type & InputType.TYPE_MASK_CLASS) != InputType.TYPE_CLASS_TEXT) return false;
        int variation = type & InputType.TYPE_MASK_VARIATION;
        return variation != InputType.TYPE_TEXT_VARIATION_PASSWORD
                && variation != InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD
                && variation != InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD;
    }

    boolean matches(InputConnection current, int type) {
        return editor != null && editor == current && accepts(type);
    }

    // Android can restart input on the same connection. Invalidate explicitly
    // on every restart, field change, cancellation and keyboard dismissal.
    void cancel() {
        editor = null;
    }

    boolean commit(InputConnection current, int type, String text) {
        boolean valid = matches(current, type);
        cancel();
        return valid && !text.trim().isEmpty() && current.commitText(text, 1);
    }
}
