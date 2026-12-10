# AGY SystemUI Opt (`com.agy.sysuiopt`)

Módulo LSPosed para **Samsung OneUI SystemUI** (`com.android.systemui` y `android`).

## Objetivos
- Restaurar visibilidad de notificaciones de sistema/diagnóstico (`com.android.shell`, canal `shell_cmd`).
- Reducir *jank* en `UIThread` / `NotifPipelineChoreographerImpl` y huella de memoria (`SwapPss`).
- Incluye *safe-mode* automático mediante `/data/adb/megadaemon/.sysui_opt_disable`.

## Estructura
- `src/com/agy/sysuiopt/ModuleMain.java`: hooks LSPosed.
- `assets/xposed_init`: punto de entrada Xposed.
- `res/values/arrays.xml`: ámbito (`android`, `com.android.systemui`).
- `build.sh`: compilación y firma (`AGYSysUIOpt.apk`).
- `build/AGYSysUIOpt.apk`: artefacto compilado y firmado.
