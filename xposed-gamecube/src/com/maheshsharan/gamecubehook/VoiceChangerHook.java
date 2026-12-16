package com.maheshsharan.gamecubehook;

import android.content.Context;
import de.robv.android.xposed.XC_MethodReplacement;
import de.robv.android.xposed.XposedHelpers;
import java.util.ArrayList;
import java.util.Arrays;

/**
 * Unlocks all Voice Changer modes in com.vivo.gamecube (bypassing overseas c0() restriction).
 *
 * Verified against GameCube.apk (yb.b.e / yb.d.f / zc.b):
 * -1=Original, 11=Girl, 13=Lady, 14=Cute girl, 12=Little boy, 10=Uncle,
 * 16=Sweet, 15=Magnetic, 17=Electronic sound, 2=AI, 4=Commander,
 * 3=War correspondent, 5=Cowboy, 6=Child
 */
final class VoiceChangerHook {
    private static final String[] ALL_VOICES = {
        "-1", "11", "13", "14", "12", "10", "16", "15", "17", "2", "4", "3", "5", "6"
    };

    private VoiceChangerHook() {}

    static void install(ClassLoader cl) {
        try {
            XposedHelpers.findAndHookMethod("yb.b", cl, "e", new XC_MethodReplacement() {
                @Override
                protected Object replaceHookedMethod(MethodHookParam param) {
                    return new ArrayList<>(Arrays.asList(ALL_VOICES));
                }
            });
            XposedHelpers.findAndHookMethod("yb.d", cl, "f", Context.class,
                    XC_MethodReplacement.returnConstant(Boolean.TRUE));
            HookLog.info("VoiceChangerHook installed");
        } catch (Throwable t) {
            HookLog.err("Failed VoiceChangerHook", t);
        }
    }
}
