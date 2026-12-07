#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

TOOLS_DIR="${HOME}/.local/share/android-tools"
BIN_DIR="${HOME}/.local/bin"
mkdir -p "${TOOLS_DIR}" "${BIN_DIR}"

SMALI_VER="3.0.10"
APKTOOL_VER="3.0.3"

download_if_missing() {
  local dest="$1"
  local url="$2"
  if [ ! -s "${dest}" ]; then
    local tmp="${dest}.tmp.$$"
    curl -fsSL -o "${tmp}" "${url}"
    mv -f "${tmp}" "${dest}"
  fi
}

download_if_missing \
  "${TOOLS_DIR}/smali-${SMALI_VER}.jar" \
  "https://github.com/baksmali/smali/releases/download/${SMALI_VER}/smali-${SMALI_VER}-fat-release.jar"

download_if_missing \
  "${TOOLS_DIR}/baksmali-${SMALI_VER}.jar" \
  "https://github.com/baksmali/smali/releases/download/${SMALI_VER}/baksmali-${SMALI_VER}-fat-release.jar"

download_if_missing \
  "${TOOLS_DIR}/apktool-${APKTOOL_VER}.jar" \
  "https://github.com/iBotPeaches/Apktool/releases/download/v${APKTOOL_VER}/apktool_${APKTOOL_VER}.jar"

cat > "${BIN_DIR}/smali" <<EOF
#!/usr/bin/env bash
exec java -jar "${TOOLS_DIR}/smali-${SMALI_VER}.jar" "\$@"
EOF

cat > "${BIN_DIR}/baksmali" <<EOF
#!/usr/bin/env bash
exec java -jar "${TOOLS_DIR}/baksmali-${SMALI_VER}.jar" "\$@"
EOF

cat > "${BIN_DIR}/apktool" <<EOF
#!/usr/bin/env bash
exec java -jar "${TOOLS_DIR}/apktool-${APKTOOL_VER}.jar" "\$@"
EOF

chmod +x "${BIN_DIR}/smali" "${BIN_DIR}/baksmali" "${BIN_DIR}/apktool"

ANDROID_HOME_DIR="${ANDROID_HOME:-/opt/android-sdk}"
if [ -d "${ANDROID_HOME_DIR}/build-tools/35.0.0" ]; then
  BUILD_TOOLS_DIR="${ANDROID_HOME_DIR}/build-tools/35.0.0"
elif [ -d "${ANDROID_HOME_DIR}/build-tools" ]; then
  BUILD_TOOLS_DIR="$(find "${ANDROID_HOME_DIR}/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -n 1)"
else
  echo "ERROR: Android SDK build-tools not found under ${ANDROID_HOME_DIR}" >&2
  exit 1
fi

if [ -d "${ANDROID_HOME_DIR}/platforms/android-35" ]; then
  PLATFORM_DIR="${ANDROID_HOME_DIR}/platforms/android-35"
elif [ -d "${ANDROID_HOME_DIR}/platforms" ]; then
  PLATFORM_DIR="$(find "${ANDROID_HOME_DIR}/platforms" -mindepth 1 -maxdepth 1 -type d -name 'android-*' | sort -V | tail -n 1)"
else
  echo "ERROR: Android SDK platforms not found under ${ANDROID_HOME_DIR}" >&2
  exit 1
fi

touch "${HOME}/.bashrc"
sed -i '/case \$- in/,/esac/d' "${HOME}/.bashrc" 2>/dev/null || true

for line in \
  "export ANDROID_HOME=\"\${ANDROID_HOME:-${ANDROID_HOME_DIR}}\"" \
  "export ANDROID_SDK_ROOT=\"\${ANDROID_SDK_ROOT:-${ANDROID_HOME_DIR}}\"" \
  "export ANDROID_BUILD_TOOLS=\"\${ANDROID_BUILD_TOOLS:-${BUILD_TOOLS_DIR}}\"" \
  "export ANDROID_PLATFORM=\"\${ANDROID_PLATFORM:-${PLATFORM_DIR}}\"" \
  'export PATH="$HOME/.local/bin:$ANDROID_BUILD_TOOLS:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"'
do
  grep -qxF "${line}" "${HOME}/.bashrc" || echo "${line}" >> "${HOME}/.bashrc"
done

export ANDROID_HOME="${ANDROID_HOME_DIR}"
export ANDROID_SDK_ROOT="${ANDROID_HOME_DIR}"
export ANDROID_BUILD_TOOLS="${BUILD_TOOLS_DIR}"
export ANDROID_PLATFORM="${PLATFORM_DIR}"
export PATH="${BIN_DIR}:${BUILD_TOOLS_DIR}:${ANDROID_HOME_DIR}/cmdline-tools/latest/bin:${ANDROID_HOME_DIR}/platform-tools:${PATH}"

for cmd in smali baksmali apktool aapt2 d8 zipalign apksigner dexdump javac keytool python3; do
  command -v "${cmd}" >/dev/null || { echo "ERROR: Missing required tool: ${cmd}" >&2; exit 1; }
done

if [ -d "构建脚本/v3/v3_026/tests" ]; then
  python3 -m unittest discover -s 构建脚本/v3/v3_026/tests
fi
