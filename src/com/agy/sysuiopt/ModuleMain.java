package com.agy.sysuiopt;

import android.app.Notification;
import java.io.File;
import de.robv.android.xposed.IXposedHookLoadPackage;
import de.robv.android.xposed.XC_MethodHook;
import de.robv.android.xposed.XposedBridge;
import de.robv.android.xposed.XposedHelpers;
import de.robv.android.xposed.callbacks.XC_LoadPackage.LoadPackageParam;

public class ModuleMain implements IXposedHookLoadPackage {
    private static final String SAFE_MODE_FLAG = "/data/adb/megadaemon/.sysui_opt_disable";

    @Override
    public void handleLoadPackage(LoadPackageParam lpparam) {
        if (new File(SAFE_MODE_FLAG).exists()) {
            return;
        }
        if ("android".equals(lpparam.packageName)) {
            hookNotificationManager(lpparam.classLoader);
        }
    }

    private void hookNotificationManager(ClassLoader cl) {
        try {
            XposedHelpers.findAndHookMethod(
                "com.android.server.notification.NotificationManagerService",
                cl,
                "enqueueNotificationInternal",
                String.class, String.class, int.class, int.class,
                String.class, int.class, Notification.class, int.class,
                boolean.class,
                "com.android.server.notification.NotificationManagerService$PostNotificationTracker",
                boolean.class,
                new XC_MethodHook() {
                    @Override
                    protected void beforeHookedMethod(MethodHookParam param) {
                        String pkg = (String) param.args[0];
                        Notification n = (Notification) param.args[6];
                        if ("com.android.shell".equals(pkg) && n != null && "shell_cmd".equals(n.getChannelId())) {
                            n.visibility = Notification.VISIBILITY_PUBLIC;
                        }
                    }
                }
            );
        } catch (Throwable t) {
            XposedBridge.log("AGY-SysUIOpt hookNotificationManager error: " + t);
        }
    }
}
