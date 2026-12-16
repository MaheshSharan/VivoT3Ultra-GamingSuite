package com.maheshsharan.gamecubehook;

import de.robv.android.xposed.IXposedHookLoadPackage;
import de.robv.android.xposed.callbacks.XC_LoadPackage;

/** Vector / LSPosed entry point scoped strictly to com.vivo.gamecube. */
public final class HookEntry implements IXposedHookLoadPackage {
    private static final String GAMECUBE_PKG = "com.vivo.gamecube";

    @Override
    public void handleLoadPackage(XC_LoadPackage.LoadPackageParam lpparam) {
        if (!GAMECUBE_PKG.equals(lpparam.packageName)) {
            return;
        }
        HookLog.info("Loaded into " + lpparam.packageName + " (" + lpparam.processName + ")");
        SuperGyroHook.install(lpparam.classLoader);
        TouchRateHook.install(lpparam.classLoader);
        VoiceChangerHook.install(lpparam.classLoader);
        ExperimentalHook.install(lpparam.classLoader);
    }
}
