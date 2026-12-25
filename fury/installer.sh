#!/bin/sh
#
# Command: wget -q --no-check-certificate -O - https://raw.githubusercontent.com/islam-2412/FuryBiss/main/fury/installer.sh | /bin/sh
#

# ==============================================================================
# روابط ومسارات البلاجين
# ==============================================================================
REPO_BASE_URL="https://raw.githubusercontent.com/islam-2412/FuryBiss/main/fury"
REMOTE_VERSION_URL="${REPO_BASE_URL}/version.txt"
LOCAL_VERSION_FILE="/usr/lib/enigma2/python/Plugins/Extensions/FuryBiss/version.txt"
PLUGIN_DIR="/usr/lib/enigma2/python/Plugins/Extensions/FuryBiss"

# DreamOS ولا Open Source (لازم يتعرف الأول عشان الألوان)
IS_DREAMOS=false
if grep -qi "opendreambox" /etc/issue /etc/os-release /etc/image-version 2>/dev/null; then
    IS_DREAMOS=true
fi

# ==============================================================================
# الألوان
#   Telnet / SSH       : أكواد ANSI
#   AJPanel / Console  : أكواد Enigma2 نفسها \c00RRGGBB (الحروف A-F بتتكتب : ; < = > ?)
#   DreamOS في AJPanel : من غير ألوان، لأن AJPanel مش بيلوّن هناك
# ==============================================================================
if [ -t 1 ]; then
    ESC=$(printf '\033')
    WHITE="${ESC}[1;37m"; GREY="${ESC}[0;37m"; GREEN="${ESC}[1;32m"; RED="${ESC}[1;31m"
    GOLD="${ESC}[1;33m"; TEAL="${ESC}[1;36m"; VIOLET="${ESC}[1;34m"; NC="${ESC}[0m"
    BOX=75      # عرض الكارت يناسب شاشة 80 عمود
elif [ "$IS_DREAMOS" = true ] || [ -f /etc/apt/apt.conf ]; then
    WHITE=''; GREY=''; GREEN=''; RED=''; GOLD=''; TEAL=''; VIOLET=''; NC=''
    BOX=85
else
    WHITE='\c00??????'; GREY='\c00777777'; GREEN='\c0033==77'; RED='\c00??4=4='
    GOLD='\c00??<83='; TEAL='\c002==4;?'; VIOLET='\c008;9=??'; NC=''
    BOX=85
fi

# ==============================================================================
# دوال رسم الكروت
#   مهم لـ AJPanel: كل سطر بيتطبع مرة واحدة ويبدأ بكود اللون، ومن غير \r أو clear
# ==============================================================================
VALUE_WIDTH=$((BOX - 18))
TEXT_WIDTH=$((BOX - 2))
CARD=''

line() { printf '%s\n' "$1$NC"; }

# وقفة صغيرة عشان AJPanel ياخد كل جزء لوحده وما يقطعش رمز في النص
nap() { [ -t 1 ] || sleep 0.2 2>/dev/null || sleep 1; }

repeat() {
    R_N=0; R_S=''
    while [ "$R_N" -lt "$2" ]; do R_S="$R_S$1"; R_N=$((R_N + 1)); done
    printf '%s' "$R_S"
}

# حروف إنجليزي بس، عشان عرض الكارت يفضل مظبوط
clean() { printf '%s' "$1" | tr -d '\\' | tr -cd '\040-\176'; }

center() {   # $1 لون الإطار  $2 لون الكلام  $3 الكلام
    C_L=$(( (BOX - ${#3}) / 2 )); C_R=$(( BOX - ${#3} - C_L ))
    line "$1 ║$(repeat ' ' $C_L)$2$3$(repeat ' ' $C_R)$1║"
}

card_open() {   # $1 لون الإطار  $2 لون العنوان  $3 العنوان
    CARD="$1"
    line "$CARD ╭─ $2$3$CARD $(repeat ─ $((BOX - 3 - ${#3})))╮"
}

card_close() { line "$CARD ╰$(repeat ─ $BOX)╯"; nap; }

# الصف بيتطبع على مرتين: الاسم الأول، والنتيجة لما الخطوة تخلص
row_name()  { printf '%s' "$CARD │  $GREY$(printf '%-16.16s' "$1")"; }
row_value() { printf '%s\n' "$1$(printf "%-${VALUE_WIDTH}.$((VALUE_WIDTH - 1))s" "$(clean "$2")")$CARD│$NC"; }

card_text() {   # $1 اللون  $2 الكلام (بينزل سطر جديد لو طويل)
    T_LINE=''
    for T_WORD in $2; do
        if [ -n "$T_LINE" ] && [ $(( ${#T_LINE} + 1 + ${#T_WORD} )) -gt "$TEXT_WIDTH" ]; then
            line "$CARD │  $1$(printf "%-${TEXT_WIDTH}.${TEXT_WIDTH}s" "$T_LINE")$CARD│"
            T_LINE="$T_WORD"
        else
            T_LINE="${T_LINE:+$T_LINE }$T_WORD"
        fi
    done
    line "$CARD │  $1$(printf "%-${TEXT_WIDTH}.${TEXT_WIDTH}s" "$T_LINE")$CARD│"
}

error_card() {   # $1 الخطأ  $2 سطر توضيح (اختياري)  $3 سطر توضيح تاني (اختياري)
    card_open "$RED" "$RED" "ERROR"
    card_text "$WHITE" "$1"
    [ -n "$2" ] && card_text "$GREY" "$2"
    [ -n "$3" ] && card_text "$GREY" "$3"
    card_close
}

# ==============================================================================
# دالة تحميل ذكية تدعم Open Source و DreamOS
# ==============================================================================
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

# الملف سليم؟ مش فاضي، مش أصغر من 1000 بايت، وبدايته بداية حزمة ipk/deb مش صفحة ويب
package_is_valid() {
    [ -s "$1" ] || return 1
    [ "$(wc -c < "$1")" -ge 1000 ] || return 1
    MAGIC=$(dd if="$1" bs=1 count=2 2>/dev/null)
    [ "$MAGIC" = '!<' ] || [ "$MAGIC" = "$(printf '\037\213')" ]
}

# ==============================================================================
# بداية التثبيت
# ==============================================================================
if [ -t 1 ]; then clear 2>/dev/null; fi
line ""
line "$TEAL ╔$(repeat ═ $BOX)╗"
center "$TEAL" "$WHITE" "Installing FuryBiss Plugin"
center "$TEAL" "$GOLD" "Islam Salama (Abou Yassin)"
line "$TEAL ╚$(repeat ═ $BOX)╝"
nap

card_open "$VIOLET" "$WHITE" "RECEIVER"

# 1. التعرف على نوع الصورة (DreamOS vs Open Source)
row_name "Image type"
if [ "$IS_DREAMOS" = true ]; then
    row_value "$GOLD" "DreamOS (opendreambox)"
else
    IMAGE_NAME=""
    if [ -f /etc/issue ]; then
        IMAGE_NAME=$(sed -n '1p' /etc/issue | sed -e 's/[Ww]elcome to //g' -e 's/\\n//g' -e 's/\\l//g' | awk '{print $1}')
    fi
    row_value "$GOLD" "${IMAGE_NAME:-Open Source / Others}"
fi

# 2. التعرف على معمارية النظام
row_name "Architecture"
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
        row_value "$RED" "$SYS_ARCH   not supported"
        card_close
        error_card "Unsupported architecture ($(clean "$SYS_ARCH")) for this plugin."
        exit 1
        ;;
esac
row_value "$GOLD" "$ARCH"

# 3. التعرف على إصدار البايثون
row_name "Python"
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
    row_value "$RED" "not found"
    card_close
    error_card "Python is not installed or detected on this device!"
    exit 1
fi

case $PY_VER in
   2.7|3.9|3.10|3.11|3.12|3.13|3.14|3.15)
        row_value "$GOLD" "$PY_VER"
        ;;
    *)
        row_value "$RED" "$PY_VER   not supported"
        card_close
        error_card "Python $PY_VER is not supported by this plugin version."
        exit 1
        ;;
esac

# 4. مقارنة إصدار البلاجين (Local vs Remote)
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

if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
    row_name "Downloader"
    row_value "$GOLD" "curl/wget not found, trying to install..."
fi

row_name "Version"
LOCAL_VERSION=""
if [ -f "$LOCAL_VERSION_FILE" ]; then
    LOCAL_VERSION=$(normalize_version "$(cat "$LOCAL_VERSION_FILE" 2>/dev/null)")
fi

REMOTE_VERSION_TMP="/tmp/furybiss_version.txt"
download_file "$REMOTE_VERSION_URL" "$REMOTE_VERSION_TMP"
REMOTE_VERSION=$(normalize_version "$(cat "$REMOTE_VERSION_TMP" 2>/dev/null)")
rm -f "$REMOTE_VERSION_TMP"

if [ -n "$REMOTE_VERSION" ] && [ -n "$LOCAL_VERSION" ]; then
    if ! version_newer_than "$REMOTE_VERSION" "$LOCAL_VERSION"; then
        row_value "$GOLD" "$LOCAL_VERSION > $REMOTE_VERSION   same or newer, reinstalling"
    else
        row_value "$GOLD" "$LOCAL_VERSION > $REMOTE_VERSION   new version"
    fi
elif [ -n "$REMOTE_VERSION" ]; then
    row_value "$GOLD" "$REMOTE_VERSION   no installed version found"
elif [ -n "$LOCAL_VERSION" ]; then
    row_value "$GOLD" "$LOCAL_VERSION   server version unknown, continuing"
else
    row_value "$GOLD" "unknown, continuing"
fi
card_close

card_open "$TEAL" "$WHITE" "INSTALLATION"

# 5. تحميل الحزمة وفحصها، قبل ما نلمس النسخة القديمة
row_name "Download"
rm -f /tmp/furybiss_*

# تحديد اسم الملف بناءً على نوع الصورة
if [ "$IS_DREAMOS" = true ]; then
    FILE_NAME="furybiss_${PY_VER}_${ARCH}_dreamos.deb"
else
    FILE_NAME="furybiss_${PY_VER}_${ARCH}.ipk"
fi

DOWNLOAD_URL="${REPO_BASE_URL}/${FILE_NAME}"

if ! cd /tmp || ! download_file "${DOWNLOAD_URL}" "/tmp/${FILE_NAME}" || ! package_is_valid "/tmp/${FILE_NAME}"; then
    HINT="Check your internet connection, then run the command again."
    # السيرفر رد بـ 404، أو رقم الإصدار نزل عادي والحزمة لأ: غالبًا الحزمة مش موجودة أصلًا
    if head -n 1 "/tmp/${FILE_NAME}" 2>/dev/null | grep -q '^404' ||
       { [ -n "$REMOTE_VERSION" ] && [ ! -s "/tmp/${FILE_NAME}" ]; }; then
        HINT="The server may not have a package for this image and Python version."
    fi
    KEPT=""
    [ -d "$PLUGIN_DIR" ] && KEPT="Your installed FuryBiss was not changed."
    rm -f "/tmp/${FILE_NAME}"
    row_value "$RED" "FAILED"
    card_close
    error_card "Failed to download ${FILE_NAME} or file is corrupted." "$HINT" "$KEPT"
    exit 1
fi
row_value "$GREEN" "$FILE_NAME"

# 6. تنظيف الإصدارات القديمة
row_name "Old version"
HAD_PLUGIN=""
[ -d "$PLUGIN_DIR" ] && HAD_PLUGIN=yes
if [ "$IS_DREAMOS" = true ]; then
    apt-get remove -y enigma2-plugin-extensions-furybiss > /dev/null 2>&1
    apt-get remove -y enigma2-plugin-extensions-furybis > /dev/null 2>&1
else
    opkg remove enigma2-plugin-extensions-furybiss --force-depends > /dev/null 2>&1
    opkg remove enigma2-plugin-extensions-furybis --force-depends > /dev/null 2>&1
fi

if [ -d "$PLUGIN_DIR" ] ; then
    rm -rf "$PLUGIN_DIR"
fi
if [ -n "$HAD_PLUGIN" ]; then
    row_value "$GREEN" "removed"
else
    row_value "$GREEN" "not found, system is clean"
fi

# 7. تثبيت التحديث
row_name "Install"
INSTALL_LOG="/tmp/furybiss_install.log"

if [ "$IS_DREAMOS" = true ]; then
    DEB_PACKAGE=$(dpkg-deb -f "/tmp/${FILE_NAME}" Package 2>/dev/null)
    DEB_VERSION=$(dpkg-deb -f "/tmp/${FILE_NAME}" Version 2>/dev/null)
    dpkg -i "/tmp/${FILE_NAME}" > "$INSTALL_LOG" 2>&1
    apt-get install -f -y >> "$INSTALL_LOG" 2>&1
    # النجاح يتحسب من حالة الحزمة نفسها، مش من نتيجة apt-get
    INSTALL_RESULT=1
    case "$(dpkg-query -W -f='${Status}|${Version}' "${DEB_PACKAGE:-enigma2-plugin-extensions-furybiss}" 2>/dev/null)" in
        *" ok installed|${DEB_VERSION}") INSTALL_RESULT=0 ;;
    esac
else
    opkg install --force-reinstall --force-overwrite "/tmp/${FILE_NAME}" > "$INSTALL_LOG" 2>&1
    INSTALL_RESULT=$?
fi

if [ $INSTALL_RESULT -ne 0 ]; then
    row_value "$RED" "FAILED"
    card_close
    cat "$INSTALL_LOG"
    line ""
    nap
    error_card "Installation of FuryBiss failed." "The reason is in the lines above this card."
    rm -f "/tmp/${FILE_NAME}"
    rm -f "$INSTALL_LOG"
    exit 1
fi

rm -f "/tmp/${FILE_NAME}"
rm -f "$INSTALL_LOG"
row_value "$GREEN" "done"
card_close

# ==============================================================================
# نهاية التثبيت
# ==============================================================================
END_LINE=$(repeat ━ $((BOX + 2)))
END_PAD=$((BOX / 2 + 1))
line "$GREEN $END_LINE"
line "$(repeat ' ' $((END_PAD - 15)))${WHITE}FuryBiss Installed Successfully!"
line "$(repeat ' ' $((END_PAD - 9)))$RED♥$GOLD LONG LIFE EGYPT $RED♥"
line "$(repeat ' ' $((END_PAD - 19)))${GREY}Please wait... Restarting Enigma2 GUI..."
line "$GREEN $END_LINE"

sleep 3
if command -v systemctl >/dev/null 2>&1; then
    systemctl restart enigma2
else
    killall -9 enigma2
fi

exit 0
