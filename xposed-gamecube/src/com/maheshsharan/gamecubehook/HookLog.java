package com.maheshsharan.gamecubehook;

import de.robv.android.xposed.XposedBridge;

/** Minimal tagged logger for Vector / LSPosed. */
final class HookLog {
    private static final String TAG = "[GameCubeHook] ";

    private HookLog() {}

    static void info(String msg) {
        XposedBridge.log(TAG + msg);
    }

    static void err(String msg, Throwable t) {
        XposedBridge.log(TAG + "ERROR: " + msg + " -> " + t);
    }
}
