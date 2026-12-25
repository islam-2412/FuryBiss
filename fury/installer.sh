#!/bin/sh
#
# Command: wget -q --no-check-certificate -O - https://raw.githubusercontent.com/islam-2412/FuryBiss/main/fury/installer.sh | /bin/sh
#

# ==============================================================================
# تعريف الألوان (Fury Neon - متوافق مع AJPanel و Telnet)
# ==============================================================================
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
MAGENTA='\033[1;35m'
CYAN='\033[1;36m'
WHITE='\033[1;37m'
GRAY='\033[0;90m'
NC='\033[0m'

# ==============================================================================
# روابط ومسارات البلاجين
# ==============================================================================
REPO_BASE_URL="https://raw.githubusercontent.com/islam-2412/FuryBiss/main/fury"
REMOTE_VERSION_URL="${REPO_BASE_URL}/version.txt"
LOCAL_VERSION_FILE="/usr/lib/enigma2/python/Plugins/Extensions/FuryBiss/version.txt"
PLUGIN_DIR="/usr/lib/enigma2/python/Plugins/Extensions/FuryBiss"

# ==============================================================================
# دوال التصميم (Option 3: Modern Compact - Neon Hybrid)
# ==============================================================================
print_header() {
    clear
    printf "%b\n" "${MAGENTA}╭────────────────────────────────────────────────────────╮${NC}"
    printf "%b\n" "${MAGENTA}│${NC}               ${YELLOW}⚡ FURYBISS INSTALLER ⚡${NC}                 ${MAGENTA}│${NC}"
    printf "%b\n" "${MAGENTA}│${NC}             ${CYAN}Islam Salama  ( Abou Yassin )${NC}              ${MAGENTA}│${NC}"
    printf "%b\n" "${MAGENTA}╰────────────────────────────────────────────────────────╯${NC}"
    printf "\n"
}

print_progress() {
    PCT="$1"
    BAR_FILLED="$2"
    BAR_EMPTY="$3"
    LABEL="$4"
    BAR_COLOR="$5"
    [ -z "$BAR_COLOR" ] && BAR_COLOR="$CYAN"
    printf "%b\n" "${WHITE}[${BAR_COLOR}${BAR_FILLED}${GRAY}${BAR_EMPTY}${WHITE}] ${YELLOW}${PCT}%${NC} ${CYAN}➜${NC} ${WHITE}${LABEL}${NC}"
}

print_ok()   { printf "%b\n" "  ${GREEN}✔${NC} ${WHITE}$1${NC}"; }
print_step() { printf "%b\n" "  ${CYAN}➜${NC} ${WHITE}$1${NC}"; }
print_warn() { printf "%b\n" "  ${YELLOW}!${NC} ${YELLOW}$1${NC}"; }
print_err()  { printf "%b\n" "  ${RED}✘${NC} ${RED}$1${NC}"; }

# دالة تحميل ذكية تدعم Open Source و DreamOS
download_file() {
    URL="$1"
    OUT_FILE="$2"
    rm -f "$OUT_FILE"

    if command -v curl >/dev/null 2>&1; then
        curl -s -k -L "$URL" -o "$OUT_FILE"
        return $?
    fi

    if command -v wget >/dev/null 2>&1; then
        wget -q --no-check-certificate -O "$OUT_FILE" "$URL"
        return $?
    fi

    print_warn "curl/wget not found. Trying to install..."
    if [ "$IS_DREAMOS" = true ]; then
        apt-get update >/dev/null 2>&1
        apt-get install -y wget curl >/dev/null 2>&1
    else
        opkg update >/dev/null 2>&1
        opkg install wget curl >/dev/null 2>&1
    fi

    if command -v wget >/dev/null 2>&1; then
        wget -q --no-check-certificate -O "$OUT_FILE" "$URL"
        return $?
    fi

    if command -v curl >/dev/null 2>&1; then
        curl -s -k -L "$URL" -o "$OUT_FILE"
        return $?
    fi

    return 1
}

normalize_version() {
    echo "$1" | tr -cd '0-9.\n' | head -n 1 | sed 's/^\.*//; s/\.*$//'
}

version_newer_than() {
    "$PY_BIN" - "$1" "$2" <<'PY'
import sys, re
def parse(value):
    parts = re.findall(r'\d+', value or '')
    return tuple(int(p) for p in parts) if parts else (0,)
left = parse(sys.argv[1])
right = parse(sys.argv[2])
sys.exit(0 if left > right else 1)
PY
}

# ==============================================================================
# بداية التثبيت
# ==============================================================================
print_header
print_progress "30" "██████" "░░░░░░░░░░░░░░" "Checking System..." "$CYAN"

# 1. التعرف على نوع الصورة (DreamOS vs Open Source)
IS_DREAMOS=false
if grep -qi "opendreambox" /etc/issue /etc/os-release /etc/image-version 2>/dev/null; then
    IS_DREAMOS=true
    IMAGE_NAME="DreamOS (opendreambox)"
else
    if [ -f /etc/issue ]; then
        IMAGE_NAME=$(sed -n '1p' /etc/issue | sed -e 's/[Ww]elcome to //g' -e 's/\\n//g' -e 's/\\l//g' | awk '{print $1}')
    else
        IMAGE_NAME="Open Source"
    fi
fi

# 2. التعرف على معمارية النظام
SYS_ARCH=$(uname -m)
case $SYS_ARCH in
    armv*|aarch32)
        ARCH="arm"
        ;;
    aarch64)
        ARCH="aarch64"
        ;;
    mips*)
        ARCH="mipsel"
        ;;
    *)
        print_err "Unsupported architecture ($SYS_ARCH) for this plugin."
        exit 1
        ;;
esac

# 3. التعرف على إصدار البايثون
PY_BIN=""
PY_VER=$(python -c 'import sys; print(str(sys.version_info[0])+"."+str(sys.version_info[1]))' 2>/dev/null)
if [ -n "$PY_VER" ]; then
    PY_BIN="python"
else
    PY_VER=$(python3 -c 'import sys; print(str(sys.version_info[0])+"."+str(sys.version_info[1]))' 2>/dev/null)
    if [ -n "$PY_VER" ]; then
        PY_BIN="python3"
    fi
fi

if [ -z "$PY_VER" ] || [ -z "$PY_BIN" ]; then
    print_err "Python is not installed or detected on this device!"
    exit 1
fi

case $PY_VER in
    2.7|3.9|3.10|3.11|3.12|3.13|3.14|3.15)
        ;;
    *)
        print_err "Python $PY_VER is not supported by this plugin."
        exit 1
        ;;
esac

# 4. مقارنة إصدار البلاجين (Local vs Remote)
LOCAL_VERSION=""
if [ -f "$LOCAL_VERSION_FILE" ]; then
    LOCAL_VERSION=$(normalize_version "$(cat "$LOCAL_VERSION_FILE" 2>/dev/null)")
fi

REMOTE_VERSION_TMP="/tmp/furybiss_version.txt"
download_file "$REMOTE_VERSION_URL" "$REMOTE_VERSION_TMP"
REMOTE_VERSION=$(normalize_version "$(cat "$REMOTE_VERSION_TMP" 2>/dev/null)")
rm -f "$REMOTE_VERSION_TMP"

if [ -n "$REMOTE_VERSION" ] && [ -n "$LOCAL_VERSION" ]; then
    if version_newer_than "$REMOTE_VERSION" "$LOCAL_VERSION"; then
        VER_DISPLAY="${YELLOW}${LOCAL_VERSION}${NC} ${CYAN}➜${NC} ${GREEN}${REMOTE_VERSION} (New Update)${NC}"
    else
        VER_DISPLAY="${YELLOW}${LOCAL_VERSION}${NC} ${CYAN}➜${NC} ${YELLOW}${REMOTE_VERSION} (Reinstall)${NC}"
    fi
elif [ -n "$REMOTE_VERSION" ]; then
    VER_DISPLAY="${GREEN}${REMOTE_VERSION} (Fresh Install)${NC}"
else
    VER_DISPLAY="${YELLOW}Checking skipped (Continuing...)${NC}"
fi

# عرض بطاقة معلومات النظام
printf "%b\n" "${GRAY}┌─ ${CYAN}System${GRAY} ──────────────────────────────────────────────${NC}"
printf "%b\n" "${GRAY}│${NC}  ${WHITE}Image   :${NC} ${YELLOW}${IMAGE_NAME}${NC}"
printf "%b\n" "${GRAY}│${NC}  ${WHITE}Arch    :${NC} ${YELLOW}${ARCH}${NC}  ${GRAY}|${NC}  ${WHITE}Python :${NC} ${YELLOW}${PY_VER}${NC}"
printf "%b\n" "${GRAY}│${NC}  ${WHITE}Version :${NC} ${VER_DISPLAY}"
printf "%b\n" "${GRAY}└───────────────────────────────────────────────────────${NC}"
printf "\n"

# 5. تنظيف الإصدارات القديمة + 6. تحميل الحزمة
print_progress "70" "██████████████" "░░░░░░" "Downloading package..." "$CYAN"

rm -f /tmp/furybiss_*

if [ "$IS_DREAMOS" = true ]; then
    apt-get remove -y enigma2-plugin-extensions-furybiss >/dev/null 2>&1
    apt-get remove -y enigma2-plugin-extensions-furybis >/dev/null 2>&1
else
    opkg remove enigma2-plugin-extensions-furybiss --force-depends >/dev/null 2>&1
    opkg remove enigma2-plugin-extensions-furybis --force-depends >/dev/null 2>&1
fi

if [ -d "$PLUGIN_DIR" ]; then
    rm -rf "$PLUGIN_DIR"
    print_ok "Old folder /FuryBiss deleted"
else
    print_ok "System is clean (No old folder found)"
fi

cd /tmp || exit 1

if [ "$IS_DREAMOS" = true ]; then
    FILE_NAME="furybiss_${PY_VER}_${ARCH}_dreamos.deb"
else
    FILE_NAME="furybiss_${PY_VER}_${ARCH}.ipk"
fi

DOWNLOAD_URL="${REPO_BASE_URL}/${FILE_NAME}"
print_step "Downloading ${YELLOW}${FILE_NAME}${NC}"
download_file "${DOWNLOAD_URL}" "/tmp/${FILE_NAME}"

if [ ! -s "/tmp/${FILE_NAME}" ] || [ "$(stat -c%s "/tmp/${FILE_NAME}")" -lt 1000 ]; then
    print_err "Failed to download ${FILE_NAME} or file is corrupted."
    rm -f "/tmp/${FILE_NAME}"
    exit 1
fi
print_ok "Download completed successfully"

# 7. تثبيت التحديث
print_step "Installing package..."
INSTALL_LOG="/tmp/furybiss_install.log"

if [ "$IS_DREAMOS" = true ]; then
    dpkg -i "/tmp/${FILE_NAME}" > "$INSTALL_LOG" 2>&1
    apt-get install -f -y >> "$INSTALL_LOG" 2>&1
    INSTALL_RESULT=$?
else
    opkg install --force-reinstall --force-overwrite "/tmp/${FILE_NAME}" > "$INSTALL_LOG" 2>&1
    INSTALL_RESULT=$?
fi

if [ $INSTALL_RESULT -ne 0 ]; then
    print_err "Installation of FuryBiss failed."
    cat "$INSTALL_LOG"
    rm -f "/tmp/${FILE_NAME}"
    rm -f "$INSTALL_LOG"
    exit 1
fi

rm -f "/tmp/${FILE_NAME}"
rm -f "$INSTALL_LOG"
print_ok "Temporary files cleaned"
printf "\n"

# ==============================================================================
# نهاية التثبيت
# ==============================================================================
printf "%b\n" "${WHITE}[${GREEN}████████████████████${WHITE}] ${GREEN}100% ✔ Installation Complete!${NC}"
printf "\n"
printf "%b\n" "${MAGENTA}╭────────────────────────────────────────────────────────╮${NC}"
printf "%b\n" "${MAGENTA}│${NC}          ${GREEN}✔  FuryBiss Installed Successfully!${NC}           ${MAGENTA}│${NC}"
printf "%b\n" "${MAGENTA}│${NC}                  ${RED}♥${NC} ${YELLOW}LONG LIFE EGYPT${NC} ${RED}♥${NC}                   ${MAGENTA}│${NC}"
printf "%b\n" "${MAGENTA}│${NC}         ${CYAN}Restarting Enigma2 GUI... Please wait...${NC}       ${MAGENTA}│${NC}"
printf "%b\n" "${MAGENTA}╰────────────────────────────────────────────────────────╯${NC}"

sleep 3
if command -v systemctl >/dev/null 2>&1; then
    systemctl restart enigma2
else
    killall -9 enigma2
fi

exit 0
