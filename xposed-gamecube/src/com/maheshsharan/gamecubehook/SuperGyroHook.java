package com.maheshsharan.gamecubehook;

import android.content.Context;
import de.robv.android.xposed.XC_MethodReplacement;
import de.robv.android.xposed.XposedHelpers;

/**
 * Unlocks Super Gyroscope and Control Adjustment gates in com.vivo.gamecube.
 *
 * Verified against GameCube.apk:
 * - com.vivo.common.utils.m.D2() -> isSupportSuperGyroscope
 * - com.vivo.common.a.F1(Context) -> cached super gyroscope flag
 * - com.vivo.gameassistant.gamemanipulation.e.h(String) -> per-game super gyroscope support
 * - com.vivo.common.a.J1() -> /sys/touchscreen/game_para_adjust gate
 * - com.vivo.gameassistant.gamemanipulation.c.k(String) -> Control Adjustment panel gate
 */
final class SuperGyroHook {
    private static final String TARGET_PKG = "com.pubg.imobile";

    private SuperGyroHook() {}

    static void install(ClassLoader cl) {
        hookReturnTrue(cl, "com.vivo.common.utils.m", "D2");
        hookReturnTrue(cl, "com.vivo.common.a", "F1", Context.class);
        hookReturnTrue(cl, "com.vivo.common.a", "J1");
        hookReturnTrueForPkg(cl, "com.vivo.gameassistant.gamemanipulation.e", "h");
        hookReturnTrueForPkg(cl, "com.vivo.gameassistant.gamemanipulation.c", "k");
        HookLog.info("SuperGyroHook installed");
    }

    private static void hookReturnTrue(ClassLoader cl, String cls, String method, Object... params) {
        try {
            Object[] args = new Object[params.length + 1];
            System.arraycopy(params, 0, args, 0, params.length);
            args[params.length] = XC_MethodReplacement.returnConstant(Boolean.TRUE);
            XposedHelpers.findAndHookMethod(cls, cl, method, args);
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
                        return de.robv.android.xposed.XposedBridge.invokeOriginalMethod(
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
