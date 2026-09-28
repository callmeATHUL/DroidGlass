# DroidGlass Installation & Setup Guide

This guide walks you through installing and configuring DroidGlass on Omarchy (Arch Linux + Hyprland).

---

## 1. Prerequisites

Install required packages via `pacman`:

```bash
sudo pacman -S android-tools scrcpy jq curl libnotify
```

Optional (for Wayland clipboard integration):
```bash
sudo pacman -S wl-clipboard
```

---

## 2. Enable Wireless ADB on Your Phone

1. Connect your Android phone to your laptop via USB cable.
2. Enable **USB Debugging** in Android Developer Options.
3. Open a terminal and enable TCP/IP mode on port 5555:
   ```bash
   adb tcpip 5555
   ```
4. Unplug the USB cable. DroidGlass will now automatically discover and connect to your phone over Wi-Fi.

---

## 3. Install DroidGlass

### A. Make the CLI Available (Optional)

Nothing is copied into a shared directory. Add the plugin's own `bin/` to your
`PATH`; every wrapper resolves its own location, and `phone` / `phone-clip` are
already included alongside `droidglass`, `droidglassd`, `droidglass-clip` and
`bq-ai`:

```bash
# For this shell session only:
export PATH="$HOME/.config/omarchy/plugins/droidglass.mirror/bin:$PATH"

# To keep it, add that same line to ~/.bashrc or ~/.zshrc.
```

### B. Configure Hyprland Window Rules
Append the window rules and keybindings to your Hyprland configuration (or `~/.config/hypr/hyprland.lua`):

```bash
cat hypr/phone-mirror.lua >> ~/.config/hypr/hyprland.lua
hyprctl reload
```

### C. Install Omarchy Bar Widget
If using Omarchy Shell:
```bash
omarchy plugin add https://github.com/callmeATHUL/DroidGlass --enable
```

To remove the plugin:

```bash
~/.config/omarchy/plugins/droidglass.mirror/bin/droidglass daemon stop
omarchy plugin disable droidglass.mirror
omarchy plugin remove droidglass.mirror --yes
```

If you followed older instructions that copied the wrappers into `~/.local/bin`,
remove only the DroidGlass-owned files. The script checks each path — symlink into
the plugin, symlink to another wrapper, or a file naming droidglass — and reports
anything else instead of deleting it:

```bash
"$HOME/.config/omarchy/plugins/droidglass.mirror/bin/droidglass-uninstall-cli"
```

The current instructions copy nothing into `~/.local/bin`, so a fresh install has
no such files to remove.

---

## 4. Environment Variables (Optional)

Configure in your shell profile (e.g., `~/.bashrc` or `~/.profile`):

```bash
export PHONE_SERIAL="XXXXXXXX"        # Specific USB serial if multiple devices
export PHONE_NETBIRD_IP="100.112.x.y" # Mesh IP for cross-network mirroring
export PHONE_NTFY_TOPIC="your-topic"  # ntfy.sh topic for notifications & clipboard
```

---

## 5. Starting the State Daemon

To enable automatic screen hand-off (mirror wakes when physical phone sleeps, mirror parks when physical phone wakes):

```bash
droidglass daemon start
```

To enable it on login, add `droidglass daemon start` to your Hyprland autostart execs (`hyprland.conf` or `autostart.lua`):
```lua
o.exec("droidglass daemon start")
```
