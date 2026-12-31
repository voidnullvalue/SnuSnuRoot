#!/system/bin/sh
set -eu

asset_dir=/data/securedStorageLocation/codex.amazon.jni.v51
dalvikvm=/system/bin/dalvikvm64
app_process=/system/bin/app_process64
main_class=com.android.webview.chromium.WebViewChromiumFactoryProviderForP

export CLASSPATH="$asset_dir/agent.jar"

# Prefer dalvikvm64: it starts an ART runtime without Android framework class
# preloading, so it never calls NativeVerifySystemIdmaps() -> setgid(1000).
# On Fire OS, zygote's forkAndSpecialize installs seccomp filters (for uid
# >= 10000) that persist across exec() and block setgid — app_process64
# triggers class preloading on startup and crashes with SIGSYS.
if [ -x "$dalvikvm" ]; then
    export LD_LIBRARY_PATH="$asset_dir"
    exec "$dalvikvm" -cp "$asset_dir/agent.jar" "$main_class"
fi

if [ -x "$app_process" ]; then
    exec "$app_process" /system/bin "$main_class"
fi

echo "SNU_ABI_ERROR: neither dalvikvm64 nor app_process64 available" >&2
exit 70
