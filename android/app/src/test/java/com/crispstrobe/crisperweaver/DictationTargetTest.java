package com.crispstrobe.crisperweaver;

import static android.text.InputType.*;
import static org.junit.Assert.*;

import android.view.inputmethod.InputConnection;
import org.junit.Test;

import java.lang.reflect.Proxy;
import java.util.ArrayList;
import java.util.List;

public class DictationTargetTest {
    private final List<String> commits = new ArrayList<>();

    private InputConnection editor(boolean acceptsText) {
        return (InputConnection) Proxy.newProxyInstance(InputConnection.class.getClassLoader(),
                new Class<?>[] { InputConnection.class }, (proxy, method, args) -> {
                    // Fail on reads of surrounding text, editor actions or retries.
                    assertEquals("commitText", method.getName());
                    assertEquals(1, args[1]);
                    commits.add((String) args[0]);
                    return acceptsText;
                });
    }

    @Test public void restrictsRecordingToNonPasswordText() {
        assertTrue(DictationTarget.accepts(TYPE_CLASS_TEXT | TYPE_TEXT_FLAG_MULTI_LINE));
        assertTrue(DictationTarget.accepts(TYPE_CLASS_TEXT | TYPE_TEXT_VARIATION_EMAIL_ADDRESS));
        assertFalse(DictationTarget.accepts(TYPE_NULL));
        assertFalse(DictationTarget.accepts(TYPE_CLASS_NUMBER | TYPE_NUMBER_VARIATION_PASSWORD));
        assertFalse(DictationTarget.accepts(TYPE_CLASS_PHONE));
        for (int variation : new int[] {TYPE_TEXT_VARIATION_VISIBLE_PASSWORD,
                TYPE_TEXT_VARIATION_PASSWORD, TYPE_TEXT_VARIATION_WEB_PASSWORD}) {
            assertFalse(DictationTarget.accepts(TYPE_CLASS_TEXT | variation | TYPE_TEXT_FLAG_NO_SUGGESTIONS));
        }
    }

    @Test public void commitsOnceAtCursorWithoutReadingTheField() {
        InputConnection original = editor(true);
        DictationTarget target = new DictationTarget(original);
        assertTrue(target.commit(original, TYPE_CLASS_TEXT, "Ça va ?"));
        assertFalse(target.commit(original, TYPE_CLASS_TEXT, "duplicate"));
        assertEquals(1, commits.size());
        assertEquals("Ça va ?", commits.get(0));
    }

    @Test public void dropsStaleResultsEvenIfAndroidReusesConnection() {
        InputConnection original = editor(true);
        DictationTarget cancelled = new DictationTarget(original);
        cancelled.cancel();
        assertFalse(cancelled.commit(original, TYPE_CLASS_TEXT, "stale"));
        assertFalse(new DictationTarget(original).commit(editor(true), TYPE_CLASS_TEXT, "wrong field"));
        assertFalse(new DictationTarget(original).commit(null, TYPE_CLASS_TEXT, "hidden"));
        assertFalse(new DictationTarget(original).commit(original,
                TYPE_CLASS_TEXT | TYPE_TEXT_VARIATION_PASSWORD, "private"));
        assertTrue(commits.isEmpty());
    }

    @Test public void suppressesEmptyTextAndNeverRetriesARejectedCommit() {
        InputConnection original = editor(false);
        assertFalse(new DictationTarget(original).commit(original, TYPE_CLASS_TEXT, "  "));
        assertTrue(commits.isEmpty());
        DictationTarget target = new DictationTarget(original);
        assertFalse(target.commit(original, TYPE_CLASS_TEXT, "rejected"));
        assertFalse(target.commit(original, TYPE_CLASS_TEXT, "retry"));
        assertEquals(1, commits.size());
    }
}
