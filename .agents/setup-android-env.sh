#!/usr/bin/env bash
# Linux x86_64, curl, tar, gzip, unzip, Python 3.
set -euo pipefail
tools="$HOME/.local/share/android-tools"
bin="$HOME/.local/bin"
mkdir -p "$tools" "$bin"
tmp=$(mktemp -d "$tools/install.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT

fetch() {
  local dest=$1 url=$2 digest=$3
  if [[ -f "$dest" ]] && echo "$digest  $dest" | sha256sum --check --status; then
    return
  fi
  curl -fsSL --retry 2 "$url" -o "$tmp/download"
  echo "$digest  $tmp/download" | sha256sum --check
  mv "$tmp/download" "$dest"
}

install_jar() {
  local jar="$tools/$1-$2.jar"
  fetch "$jar" "https://github.com/$3" "$4"
  printf '#!/usr/bin/env bash\nexec java -jar %q "$@"\n' "$jar" > "$bin/$1"
  chmod +x "$bin/$1"
}

smali=baksmali/smali/releases/download/3.0.10
install_jar smali 3.0.10 "$smali/smali-3.0.10-fat-release.jar" 32fa0e88a6c397b3922201adf5f3e534fbaed5a663c71d0c558c3ddce0af844a
install_jar baksmali 3.0.10 "$smali/baksmali-3.0.10-fat-release.jar" 37ae4a41a8886e15c20b8362fa4250f96bbdb55e1a608199ad8b5dff068b588f
install_jar apktool 3.0.3 iBotPeaches/Apktool/releases/download/v3.0.3/apktool_3.0.3.jar dbf930b076c6b9be08d57c449cacefc3bdd6b71ebd59b3066fc0e1f5b14f9423

sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/opt/android-sdk}}"
if [[ ! -x "$sdk/build-tools/35.0.0/aapt2" || ! -f "$sdk/platforms/android-35/android.jar" ]]; then
  sdk="$tools/sdk"
  mkdir -p "$sdk/build-tools" "$sdk/platforms"
  install_sdk_part() {
    [[ ! -d "$sdk/$1" ]] || return 0
    fetch "$tmp/$2" "https://dl.google.com/android/repository/$2" "$3"
    unzip -q "$tmp/$2" -d "$tmp"
    mv "$tmp/$4" "$sdk/$1"
  }
  install_sdk_part build-tools/35.0.0 build-tools_r35_linux.zip bd3a4966912eb8b30ed0d00b0cda6b6543b949d5ffe00bea54c04c81e1561d88 android-15
  install_sdk_part platforms/android-35 platform-35_r02.zip 0988cacad01b38a18a47bac14a0695f246bc76c1b06c0eeb8eb0dc825ab0c8e0 android-35
fi

# Noninteractive shells can source ~/.local/share/android-tools/env.sh directly.
printf 'export ANDROID_HOME=%q\n' "$sdk" > "$tools/env.sh"
cat >> "$tools/env.sh" <<'ENV'
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export ANDROID_BUILD_TOOLS="$ANDROID_HOME/build-tools/35.0.0"
export ANDROID_PLATFORM="$ANDROID_HOME/platforms/android-35"
export PATH="$HOME/.local/bin:$ANDROID_BUILD_TOOLS:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
ENV
if [[ -x "$tools/temurin-21.0.13.1/bin/javac" ]] || ! command -v javac >/dev/null || ! javac -version 2>&1 | grep -Eq '^javac (1[7-9]|[2-9][0-9])'; then
  jdk="$tools/temurin-21.0.13.1"
  if [[ ! -x "$jdk/bin/javac" ]]; then
    fetch "$tmp/jdk.tar.gz" \
      "https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.13.1%2B2/OpenJDK21U-jdk_x64_linux_hotspot_21.0.13.1_2.tar.gz" \
      bb8a93f9ae6e7a693b2b721e85dbeff26ae1a77447985a8d7afcdd9c7cf6222e
    mkdir "$tmp/jdk"
    tar -xzf "$tmp/jdk.tar.gz" --strip-components=1 -C "$tmp/jdk"
    mv "$tmp/jdk" "$jdk"
  fi
  printf 'export JAVA_HOME=%q\nexport PATH="$JAVA_HOME/bin:$PATH"\n' "$jdk" >> "$tools/env.sh"
fi
source "$tools/env.sh"
test -s "$ANDROID_PLATFORM/android.jar"
for cmd in smali baksmali apktool aapt2 d8 zipalign apksigner dexdump javac keytool python3; do
  command -v "$cmd" >/dev/null || { echo "Missing tool: $cmd" >&2; exit 1; }
done
for cmd in smali baksmali apktool d8; do
  "$cmd" --version
done
apksigner version
aapt2 version
line='[ -r "$HOME/.local/share/android-tools/env.sh" ] && source "$HOME/.local/share/android-tools/env.sh"'
if ! grep -qxF "$line" "$HOME/.bashrc" 2>/dev/null; then
  printf '\n%s\n' "$line" >> "$HOME/.bashrc"
fi
python3 -B -m unittest discover -s 构建脚本/v3/v3_026/tests
