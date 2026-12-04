## MendezTerminal-Config 🚀

BASED ON THE BEST THEME EVER, [TermuxVoid-Theme](https://github.com/termuxvoid/TermuxVoid-Theme)

```text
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
#******     #*******#     *******
```

A fast, clean, and personalized terminal setup for Termux that upgrades your mobile Linux workflow with:

- 🐟 **Fish shell** with intelligent tab completion and custom aliases
- 🚀 **Starship** cross-shell prompt customized with your name
- 🎨 **Custom color scheme and Nerd Font** for clean icons and readability
- 🖼️ **Embedded ASCII art banner** (`Welcome To MendezTerminal!`) with zero extra dependencies
- ⚡ **Nala package manager** aliased to `pkg` (with `apkg` preserved for original `pkg`)
- 📝 **Micro editor** aliased to `nano` (with `anano` preserved for original `nano`)
- 🔄 **Automatic dependency handling** & self-cleaning installer

## ✨ Features

- **One-command installation**
- **Custom prompt name** (defaults to `MendezTerminal`)
- **Lightweight embedded ASCII banner** (no `jp2a` or external image rendering needed)
- **Preconfigured productivity aliases** (`eza` for `ls`, `micro` for `nano`, `nala` for `pkg`)
- **Self-cleaning script** (removes temporary files and installer after setup)

## 🛠️ Installation

### Quick Install (Recommended)
```bash
curl -sL [https://raw.githubusercontent.com/elmendezz/MendezTerminal-Config/main/MendezTerminal-Config.sh](https://raw.githubusercontent.com/elmendezz/MendezTerminal-Config/main/MendezTerminal-Config.sh) -o MendezTerminal-Config.sh && bash MendezTerminal-Config.sh
```

## 🖼️ Banner & Greeting
During installation you can choose to:
1. Enable the embedded **MendezTerminal** ASCII banner (`~/.termux/wlcm.sh` + `fish_greeting`)
2. Skip the banner and apply a clean `Welcome To MendezTerminal!` MOTD

## 🎨 Components & Aliases Installed
| Component / Alias  | Location / Command             |
|--------------------|--------------------------------|
| Fish config        | `~/.config/fish/config.fish`   |
| Welcome script     | `~/.termux/wlcm.sh`            |
| Starship config    | `~/.config/starship.toml`      |
| Color scheme       | `~/.termux/colors.properties`  |
| Custom font        | `~/.termux/font.ttf`           |
| `pkg` / `apkg`     | `nala` / original `pkg`        |
| `nano` / `anano`   | `micro` / original `nano`      |
| `ls` / `la` / `ll` | `eza` with icons & colors      |

## 🔄 Post-Installation
After installation **fully close and reopen Termux** to apply all changes.

## 📝 Requirements
- Termux (latest F-Droid / GitHub release recommended)
- Active internet connection for package installation

## 🌟 Credits
- Customized & maintained by [elmendezz](https://github.com/elmendezz)
- Based on the original work by [Alienkrishn](https://github.com/Anon4You) & [TermuxVoid Team](https://github.com/termuxvoid)
