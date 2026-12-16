package com.maheshsharan.gamecubehook;

import android.content.Context;
import de.robv.android.xposed.XC_MethodReplacement;
import de.robv.android.xposed.XposedHelpers;

/**
 * Experimental side-panel feature unlocks in com.vivo.gamecube.
 * None of these auto-enable themselves; they only expose the options in the UI:
 * - Monster / Monster+ Mode:   z.b(), a.q1(), a.o0(), a.V(), a.F0() -> true
 * - Custom Game Sound Effects: a.J0(Context) -> true, a.e() -> 2, f0.k0(Context) -> true
 */
final class ExperimentalHook {
    private ExperimentalHook() {}

    static void install(ClassLoader cl) {
        hookConstant(cl, "com.vivo.common.utils.z", "b", Boolean.TRUE);
        hookConstant(cl, "com.vivo.common.a", "q1", Boolean.TRUE);
        hookConstant(cl, "com.vivo.common.a", "o0", Boolean.TRUE);
        hookConstant(cl, "com.vivo.common.a", "V", Boolean.TRUE);
        hookConstant(cl, "com.vivo.common.a", "F0", Boolean.TRUE);
        hookConstant(cl, "com.vivo.common.a", "J0", Boolean.TRUE, Context.class);
        hookConstant(cl, "com.vivo.common.a", "e", 2);
        hookConstant(cl, "com.vivo.gameassistant.utils.f0", "k0", Boolean.TRUE, Context.class);
        HookLog.info("ExperimentalHook installed");
    }

    private static void hookConstant(ClassLoader cl, String cls, String method, Object value, Object... params) {
        try {
            Object[] args = new Object[params.length + 1];
            System.arraycopy(params, 0, args, 0, params.length);
            args[params.length] = XC_MethodReplacement.returnConstant(value);
            XposedHelpers.findAndHookMethod(cls, cl, method, args);
        } catch (Throwable t) {
            HookLog.err("Failed " + cls + "." + method, t);
        }
    }
}
