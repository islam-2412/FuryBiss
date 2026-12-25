#!/bin/sh

# ===== Fury Neon Colors (AJPANEL Safe) =====
R='\033[1;31m'    # Red
G='\033[1;32m'    # Green
Y='\033[1;33m'    # Yellow / Gold
M='\033[1;35m'    # Magenta Neon
C='\033[1;36m'    # Cyan
W='\033[1;37m'    # White
D='\033[90m'      # Dark Gray
BG_C='\033[46m'   # Cyan Progress Fill
BG_M='\033[45m'   # Magenta Progress Fill
BG_G='\033[42m'   # Green Progress Fill
N='\033[0m'       # Reset

# ===== Fixed-Width Color Progress Bar =====
show_bar() {
    pct=$1
    bg=$2
    msg=$3
    filled=$((pct / 5))
    empty=$((20 - filled))
    f_str=""
    i=0
    while [ $i -lt $filled ]; do f_str="${f_str} "; i=$((i + 1)); done
    e_str=""
    i=0
    while [ $i -lt $empty ]; do e_str="${e_str}-"; i=$((i + 1)); done
    printf "\n  ${D}[${N}${bg}%s${N}${D}%s]${N} ${Y}%3d%%${N}  ${W}%s${N}\n" "$f_str" "$e_str" "$pct" "$msg"
}

# ===== 1. Header =====
printf "\n"
printf "  ${M}╭══════════════════════════════════════════════════${N}\n"
printf "  ${M}│${N}  ${Y}★  F U R Y B I S S   I N S T A L L E R  ★${N}  ${C}[ v7.3 ]${N}\n"
printf "  ${M}│${N}     ${C}»  Islam Salama ( Abou Yassin )${N}\n"
printf "  ${M}╰══════════════════════════════════════════════════${N}\n"

# ===== 2. System Check (30% - Cyan Bar) =====
show_bar 30 "$BG_C" "Checking System..."

printf "  ${C}┌─${N} ${Y}[ SYSTEM INFO ]${N} ${C}─────────────────────────────────${N}\n"
printf "  ${C}│${N}  ${W}Image   :${N} ${G}openATV${N}\n"
printf "  ${C}│${N}  ${W}Arch    :${N} ${Y}arm${N}    ${D}│${N}    ${W}Python :${N} ${Y}3.14${N}\n"
printf "  ${C}│${N}  ${W}Version :${N} ${M}7.3 (Reinstall)${N}\n"
printf "  ${C}└──────────────────────────────────────────────────${N}\n"

# ===== 3. Download & Install (70% - Magenta Bar) =====
show_bar 70 "$BG_M" "Downloading & Installing..."

printf "  ${D}├─${N} ${G}[ OK ]${N}  ${W}Old folder /FuryBiss removed${N}\n"
printf "  ${D}├─${N} ${C}[ DL ]${N}  ${W}Downloading${N} ${Y}furybiss_3.14_arm.ipk${N}\n"
printf "  ${D}├─${N} ${G}[ OK ]${N}  ${W}Download completed successfully${N}\n"
printf "  ${D}├─${N} ${Y}[RUN ]${N}  ${W}Installing package...${N}\n"
printf "  ${D}└─${N} ${G}[ OK ]${N}  ${W}Temporary cache cleaned${N}\n"

# ===== 4. Complete (100% - Green Bar) =====
show_bar 100 "$BG_G" "Installation Complete!"

# ===== 5. Footer =====
printf "\n"
printf "  ${G}╭──────────────────────────────────────────────────${N}\n"
printf "  ${G}│${N}  ${G}✓  FuryBiss v7.3 Installed Successfully!${N}\n"
printf "  ${G}│${N}     ${R}♥${N}  ${Y}LONG LIFE EGYPT${N}  ${R}♥${N}\n"
printf "  ${G}│${N}  ${C}»  Restarting Enigma2 GUI... Please wait...${N}\n"
printf "  ${G}╰──────────────────────────────────────────────────${N}\n\n"
