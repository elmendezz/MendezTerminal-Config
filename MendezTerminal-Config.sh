#!/usr/bin/env bash

# =============================================
# CHANGELOG
# =============================================
# Version: 3.3 - Original TermuxVoid-Theme Installer (fish, starship, git, jp2a, eza, custom image banner).
# Version: 3.4 - Renamed to MendezTerminal-Config.sh; removed jp2a and image banner logic; added nala and micro dependencies; embedded custom wlcm.sh ("Welcome To MendezTerminal!") and custom config.fish with ASCII logo, pkg->nala, and apkg->original pkg aliases.
# Version: 3.5 - Updated repository source to https://github.com/elmendezz/MendezTerminal-Config.git and added automatic asset path fallback (assets/ or repo root).
# Version: 3.6 - Added existing installation detection, user confirmation prompt before overwriting, automatic timestamped backup, and clean MOTD restoration when reconfiguring without banner.
# Version: 3.7 - Forced interactive terminal input (< /dev/tty) on all read prompts so user questions never get skipped when piped or invoked from subshells.
# =============================================

# MendezTerminal-Config
# Version: 3.7
# Author: elmendezz (Based on TermuxVoid Team)
# Github: https://github.com/elmendezz/MendezTerminal-Config
# Description: 
#   This script installs and configures MendezTerminal with:
#   - Fish shell setup
#   - Starship prompt configuration
#   - Embedded custom ASCII banner and wlcm.sh
#   - Automatic dependency installation using nala
#   - Safe reconfiguration detection with automatic backup
#   - Self-cleaning capability

# =============================================
# COLOR DEFINITIONS FOR OUTPUT FORMATTING
# =============================================
RED='\e[1;31m'      # Error messages
GREEN='\e[1;32m'    # Success messages
YELLOW='\e[1;33m'   # Warnings and information
CYAN='\e[1;36m'     # User prompts
NC='\e[0m'          # No Color (reset)

# =============================================
# PATH VARIABLES AND CONFIGURATION
# =============================================
REPO_URL="https://github.com/elmendezz/MendezTerminal-Config.git"
THEME_DIR="$TMPDIR/MendezTerminal-Config"  # Temporary directory for theme files
ASSETS_DIR="$THEME_DIR/assets"             # Default assets directory inside repo
CONFIG_DIR="$HOME/.config"                 # User configuration directory
TERMUX_DIR="$HOME/.termux"                 # Termux specific configuration directory
BANNER_CONFIGURED=false                    # Flag to track banner configuration
RECONFIGURED=false                         # Flag to track if previous setup was backed up
BACKUP_DIR=""                              # Backup directory path when reconfiguring
SCRIPT_NAME=$(basename "$0")               # Name of this installation script

# =============================================
# REQUIRED PACKAGES FOR THE THEME
# =============================================
REQUIRED_PKGS=(
    "fish"       # Fish shell - the default shell for this theme
    "starship"   # Starship prompt - customizable cross-shell prompt
    "git"        # Git - for cloning the repository
    "eza"        # Modern ls replacement - better file listing
    "nala"       # Modern apt/pkg frontend
    "micro"      # Modern terminal text editor
)

# =============================================
# FUNCTION: show_header
# Displays the installation header with version info
# =============================================
show_header() {
    clear
    echo -e "${CYAN}MendezTerminal-Config v3.7${NC}"
    echo -e "${GREEN}Professional terminal customization for Termux${NC}\n"
    echo -e "${YELLOW}This script will:${NC}"
    echo -e " • Install Fish shell and set as default"
    echo -e " • Configure Starship prompt"
    echo -e " • Set up Termux color scheme and font"
    echo -e " • Optionally configure MendezTerminal ASCII banner"
    echo -e " • Configure nala (pkg) and apkg (original pkg)"
    echo -e " • Clean up after installation\n"
}

# =============================================
# FUNCTION: cleanup
# Removes temporary files and self-destructs
# =============================================
cleanup() {
    echo -e "${YELLOW}[*] Cleaning up installation files...${NC}"
    
    # Remove the temporary theme directory
    if [ -d "$THEME_DIR" ]; then
        rm -rf "$THEME_DIR"
        echo -e "${GREEN}[+] Removed theme repository${NC}"
    fi
    
    # Self-destruct the installer script
    if [ -f "$SCRIPT_NAME" ]; then
        rm -f "$SCRIPT_NAME"
        echo -e "${GREEN}[+] Removed installation script${NC}"
    elif [ -f "$(pwd)/$SCRIPT_NAME" ]; then
        rm -f "$(pwd)/$SCRIPT_NAME"
        echo -e "${GREEN}[+] Removed installation script${NC}"
    fi
}

# =============================================
# FUNCTION: check_existing_config
# Prevents accidental overwrite on re-installation and creates backup
# =============================================
check_existing_config() {
    if [ -f "$CONFIG_DIR/fish/config.fish" ] || [ -f "$CONFIG_DIR/starship.toml" ] || [ -f "$TERMUX_DIR/wlcm.sh" ]; then
        echo -e "${YELLOW}[!] Existing MendezTerminal / shell configuration detected.${NC}"
        printf "${CYAN}Do you want to overwrite and reconfigure? [y/N]: ${NC}"
        read -r reconf_choice < /dev/tty
        
        if [[ ! "$reconf_choice" =~ ^[Yy]$ ]]; then
            echo -e "${GREEN}[✓] Keeping existing configuration untouched.${NC}"
            cleanup
            exit 0
        fi

        RECONFIGURED=true
        BACKUP_DIR="$HOME/.mendezterminal-backup-$(date +%Y%m%d_%H%M%S)"
        mkdir -p "$BACKUP_DIR"

        [ -f "$CONFIG_DIR/fish/config.fish" ] && cp "$CONFIG_DIR/fish/config.fish" "$BACKUP_DIR/"
        [ -f "$CONFIG_DIR/starship.toml" ] && cp "$CONFIG_DIR/starship.toml" "$BACKUP_DIR/"
        [ -f "$TERMUX_DIR/wlcm.sh" ] && cp "$TERMUX_DIR/wlcm.sh" "$BACKUP_DIR/"
        [ -f "$TERMUX_DIR/colors.properties" ] && cp "$TERMUX_DIR/colors.properties" "$BACKUP_DIR/"
        [ -f "$TERMUX_DIR/font.ttf" ] && cp "$TERMUX_DIR/font.ttf" "$BACKUP_DIR/"

        echo -e "${GREEN}[+] Previous configuration backed up to: $BACKUP_DIR${NC}\n"
    fi
}

# =============================================
# FUNCTION: check_dependencies
# Verifies and installs required packages
# =============================================
check_dependencies() {
    echo -e "${YELLOW}[*] Checking system dependencies...${NC}"
    missing_pkgs=()
    
    # Check each required package
    for pkg_item in "${REQUIRED_PKGS[@]}"; do
        if ! command -v "$pkg_item" &>/dev/null; then
            missing_pkgs+=("$pkg_item")
            echo -e "${RED}[!] $pkg_item not found${NC}"
        else
            echo -e "${GREEN}[✓] $pkg_item installed${NC}"
        fi
    done

    # Install missing packages if any
    if [ ${#missing_pkgs[@]} -gt 0 ]; then
        echo -e "\n${YELLOW}[*] Installing missing packages...${NC}"
        
        # Ensure nala is available first
        if ! command -v nala &>/dev/null; then
            echo -e "${YELLOW}[*] Bootstrapping nala...${NC}"
            apt update -y && apt install -y nala
        fi

        if command -v nala &>/dev/null; then
            if nala update && nala upgrade -y; then
                if nala install -y "${missing_pkgs[@]}"; then
                    echo -e "${GREEN}[+] Dependencies installed successfully via nala${NC}"
                else
                    echo -e "${RED}[!] Failed to install dependencies${NC}"
                    exit 1
                fi
            else
                echo -e "${RED}[!] Failed to update package lists${NC}"
                exit 1
            fi
        else
            echo -e "${RED}[!] nala could not be installed${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}[+] All dependencies are installed${NC}"
    fi
}

# =============================================
# FUNCTION: set_fish_shell
# Changes the default shell to Fish
# =============================================
set_fish_shell() {
    current_shell=$(basename "$SHELL")
    if [ "$current_shell" != "fish" ]; then
        echo -e "${YELLOW}[*] Changing shell to Fish...${NC}"
        if chsh -s fish &>/dev/null; then
            echo -e "${GREEN}[+] Default shell changed to Fish${NC}"
        else
            echo -e "${RED}[!] Failed to change shell${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}[✓] Fish is already the default shell${NC}"
    fi
}

# =============================================
# FUNCTION: fetch_theme
# Downloads the theme repository
# =============================================
fetch_theme() {
    echo -e "${YELLOW}[*] Downloading theme assets from MendezTerminal-Config...${NC}"
    [ -d "$THEME_DIR" ] && rm -rf "$THEME_DIR"
    
    if git clone --depth=1 --quiet "$REPO_URL" "$THEME_DIR"; then
        echo -e "${GREEN}[+] Theme assets cloned successfully${NC}"
        # Check if assets are inside assets/ folder or in the repository root
        if [ ! -d "$ASSETS_DIR" ]; then
            ASSETS_DIR="$THEME_DIR"
        fi
    else
        echo -e "${RED}[!] Failed to clone repository${NC}"
        echo -e "${YELLOW}Please check your internet connection and try again.${NC}"
        exit 1
    fi
}

# =============================================
# FUNCTION: customize_prompt
# Personalizes the prompt with user's name
# =============================================
customize_prompt() {
    printf "${CYAN}Enter your name for prompt (blank for default 'MendezTerminal'): ${NC}"
    read -r username < /dev/tty
    if [ -z "$username" ]; then
        username="MendezTerminal"
    fi

    if [ -f "$ASSETS_DIR/starship.toml" ]; then
        if sed -i "s/TermuxVoid/$username/g" "$ASSETS_DIR/starship.toml"; then
            echo -e "${GREEN}[+] Prompt customized with '$username'${NC}"
        else
            echo -e "${RED}[!] Failed to customize prompt${NC}"
        fi
    else
        echo -e "${RED}[!] starship.toml not found in repository${NC}"
    fi
}

# =============================================
# FUNCTION: setup_banner
# Configures custom ASCII banner (optional)
# =============================================
setup_banner() {
    printf "${CYAN}Configure MendezTerminal custom banner? [y/N]: ${NC}"
    read -r banner_choice < /dev/tty
    
    mkdir -p "$TERMUX_DIR"

    if [[ "$banner_choice" =~ ^[Yy]$ ]]; then
        BANNER_CONFIGURED=true
        
        # Remove motd file if it exists
        [ -f "$PREFIX/etc/motd" ] && rm -f "$PREFIX/etc/motd"
        
        # Create welcome script
        cat << 'EOF' > "$TERMUX_DIR/wlcm.sh"
#!/bin/bash
cols=$(tput cols)
text="Welcome To MendezTerminal!"
padding=$(( ($cols - ${#text}) / 2 ))
tput clear
tput cup 0 0
printf "%${padding}s%s\n" "" "$text"
EOF
        if chmod +x "$TERMUX_DIR/wlcm.sh"; then
            echo -e "${GREEN}[+] Installed welcome script to $TERMUX_DIR/wlcm.sh${NC}"
        else
            echo -e "${RED}[!] Failed to set permissions on welcome script${NC}"
        fi
    else
        # Clean old welcome script if switching to non-banner mode
        [ -f "$TERMUX_DIR/wlcm.sh" ] && rm -f "$TERMUX_DIR/wlcm.sh"

        # Modify or recreate motd when banner is not configured
        if [ -f "$PREFIX/etc/motd" ]; then
            if sed -i 's/Welcome to Termux!/Welcome To MendezTerminal!/g' "$PREFIX/etc/motd"; then
                echo -e "${GREEN}[+] Modified welcome message in motd${NC}"
            else
                echo -e "${RED}[!] Failed to modify welcome message${NC}"
            fi
        else
            echo "Welcome To MendezTerminal!" > "$PREFIX/etc/motd"
            echo -e "${GREEN}[+] Created clean motd greeting${NC}"
        fi
    fi
}

# =============================================
# FUNCTION: install_files
# Installs all configuration files
# =============================================
install_files() {
    echo -e "${YELLOW}[*] Installing configuration files...${NC}"
    
    # Create necessary directories
    mkdir -p "$CONFIG_DIR/fish" "$TERMUX_DIR" "$CONFIG_DIR"
    
    # Generate Fish configuration
    cat << 'EOF' > "$CONFIG_DIR/fish/config.fish"
if status is-interactive
    # Commands to run in interactive sessions can go here
end
EOF

    # Add fish_greeting only if banner was configured
    if [ "$BANNER_CONFIGURED" = true ]; then
        cat << 'EOF' >> "$CONFIG_DIR/fish/config.fish"
function fish_greeting
    bash ~/.termux/wlcm.sh
    echo ""
    set -l logo '
    #*******         #*******
  ************     ************
 **************   **************
********#******#  ******##*******
*******  ******* *******  *******
*******  ******* *******  *******
*******  ******* *******  *******
*******  ******* *******  *******
*******  ******* *******  *******
*******  ***************  *******
*******   *************   *******
#******     #*******#     *******'
    echo " "
    set -l width (tput cols)
    for line in (string split \n -- $logo)
        if test -n "$line"
            set -l pad (math "max(0, floor(($width - 33) / 2))")
            printf "%s%s\n" (string repeat -n $pad " ") "$line"
        end
    end
end
EOF
    fi

    # Append aliases and starship init
    cat << 'EOF' >> "$CONFIG_DIR/fish/config.fish"
# navigation
alias ..='cd ..'
alias ....='cd ../..'
alias ......='cd ../../..'
alias .3='cd ../../..'
alias .4='cd ../../../..'
alias .5='cd ../../../../..'

# Changing "ls" to "eza"
alias la='eza -al --color=always --group-directories-first' # my preferred listing
alias ls='eza --color=always --group-directories-first' # all files and dirs
alias ll='eza -l --color=always --group-directories-first' # long format
alias lt='eza -a --color=always --group-directories-first' # tree listing
#alias l.='eza -a | grep -E "^\."'

# Changing "nano" to "micro"
alias nano='micro'
alias anano='command nano'

# Changing "pkg" to "nala" and keeping "apkg" as original pkg
alias pkg='nala'
alias apkg='command pkg'

starship init fish | source
EOF

    if [ -f "$CONFIG_DIR/fish/config.fish" ]; then
        echo -e "${GREEN}[+] Fish configuration installed${NC}"
    else
        echo -e "${RED}[!] Failed to install Fish configuration${NC}"
    fi
    
    # Install Starship configuration
    if cp "$ASSETS_DIR/starship.toml" "$CONFIG_DIR/"; then
        echo -e "${GREEN}[+] Starship configuration installed${NC}"
    else
        echo -e "${RED}[!] Failed to install Starship configuration${NC}"
    fi
    
    # Install Termux color scheme
    if cp "$ASSETS_DIR/colors.properties" "$TERMUX_DIR/"; then
        echo -e "${GREEN}[+] Termux color scheme installed${NC}"
    else
        echo -e "${RED}[!] Failed to install color scheme${NC}"
    fi
    
    # Install Termux font
    if cp "$ASSETS_DIR/font.ttf" "$TERMUX_DIR/"; then
        echo -e "${GREEN}[+] Termux font installed${NC}"
    else
        echo -e "${RED}[!] Failed to install font${NC}"
    fi
}

# =============================================
# FUNCTION: complete_installation
# Displays final instructions and cleans up
# =============================================
complete_installation() {
    echo -e "\n${GREEN}============================================${NC}"
    echo -e "${GREEN}[✓] Installation completed successfully!${NC}"
    echo -e "${GREEN}============================================${NC}"
    
    # Important restart instructions
    echo -e "\n${RED}IMPORTANT:${NC}"
    echo -e "1. Fully close the Termux app"
    echo -e "2. Reopen Termux to apply changes\n"
    
    # Additional notes for user
    echo -e "${YELLOW}Notes:${NC}"
    echo -e "- Default shell changed to Fish"
    echo -e "- Starship prompt configured"
    echo -e "- Color scheme and font installed"
    echo -e "- 'pkg' aliased to 'nala' ('apkg' for original pkg)"
    
    if [ "$RECONFIGURED" = true ]; then
        echo -e "- Previous config backed up to $BACKUP_DIR"
    fi

    # Show banner-specific notes if configured
    if [ "$BANNER_CONFIGURED" = true ]; then
        echo -e "- MendezTerminal ASCII banner configured"
        echo -e "- Welcome script installed to ~/.termux/wlcm.sh"
    else
        echo -e "- MOTD message modified"
    fi
    
    # Clean up installation files
    cleanup
    
    # Wait for user acknowledgement
    printf "\n${CYAN}Press Enter to exit...${NC}"
    read -r < /dev/tty
}

# =============================================
# MAIN EXECUTION FLOW
# =============================================
show_header
check_existing_config
check_dependencies
set_fish_shell
fetch_theme
customize_prompt
setup_banner
install_files
complete_installation
