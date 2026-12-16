package com.maheshsharan.gamecubehook;

import de.robv.android.xposed.XC_MethodReplacement;
import de.robv.android.xposed.XposedBridge;
import de.robv.android.xposed.XposedHelpers;

/**
 * Unlocks Touch Sampling Rate and Super Touch gates in com.vivo.gamecube.
 *
 * Verified against GameCube.apk:
 * - com.vivo.common.a.O() -> isDeviceSupportHighRateMode (controls SamplingRateView)
 * - com.vivo.common.a.H1() -> isSupportSuperTouch
 * - com.vivo.common.gamemanipulation.a.b(String) -> isGameSupportSuperTouch
 * - com.vivo.common.gamemanipulation.b.f(String) -> SuperTouch tab gate
 */
final class TouchRateHook {
    private static final String TARGET_PKG = "com.pubg.imobile";

    private TouchRateHook() {}

    static void install(ClassLoader cl) {
        hookReturnTrue(cl, "com.vivo.common.a", "O");
        hookReturnTrue(cl, "com.vivo.common.a", "H1");
        hookReturnTrueForPkg(cl, "com.vivo.common.gamemanipulation.a", "b");
        hookReturnTrueForPkg(cl, "com.vivo.common.gamemanipulation.b", "f");
        HookLog.info("TouchRateHook installed");
    }

    private static void hookReturnTrue(ClassLoader cl, String cls, String method) {
        try {
            XposedHelpers.findAndHookMethod(cls, cl, method,
                    XC_MethodReplacement.returnConstant(Boolean.TRUE));
        } catch (Throwable t) {
            HookLog.err("Failed " + cls + "." + method, t);
        }
    }

    private static void hookReturnTrueForPkg(ClassLoader cl, String cls, String method) {
        try {
            XposedHelpers.findAndHookMethod(cls, cl, method, String.class, new XC_MethodReplacement() {
                @Override
                protected Object replaceHookedMethod(MethodHookParam param) {
                    String pkg = (String) param.args[0];
                    if (TARGET_PKG.equals(pkg)) {
                        return Boolean.TRUE;
                    }
                    try {
                        return XposedBridge.invokeOriginalMethod(
                                param.method, param.thisObject, param.args);
                    } catch (Throwable t) {
                        return Boolean.FALSE;
                    }
                }
            });
        } catch (Throwable t) {
            HookLog.err("Failed " + cls + "." + method, t);
        }
    }
}
