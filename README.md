# dotfiles

<p align="center">
<img src="assets/terminal.png" alt="Terminal with fastfetch and rofi" width="99%">
</p>
<p align="center">
<img src="assets/apps.png" alt="nvim, Zen Browser, Discord and Spotify" width="49%">
<img src="assets/lockscreen.png" alt="Lock screen" width="49%">
</p>

**CachyOS desktop with MangoWM and Catppuccin Mocha as the theme.**

## In use

### Desktop

| Tool                                                             | Description                                  | Files                                                                                                                                                                                                                                                |
| ---------------------------------------------------------------- | -------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [mango](mango/.config/mango)                                     | Window manager                               | [config.conf](mango/.config/mango/config.conf), [wallpaper](mango/.config/mango/wallpaper/sakura-gate.jpg)                                                                                                                                           |
| [waybar](waybar/.config/waybar)                                  | Status bar                                   | [config.jsonc](waybar/.config/waybar/config.jsonc), [style.css](waybar/.config/waybar/style.css), [mocha.css](waybar/.config/waybar/mocha.css), [music.sh](waybar/.config/waybar/scripts/music.sh), [cava.sh](waybar/.config/waybar/scripts/cava.sh) |
| [rofi](rofi/.config/rofi)                                        | App launcher, power menu & clipboard history | [config.rasi](rofi/.config/rofi/config.rasi)                                                                                                                                                                                                         |
| [mako](mako/.config/mako)                                        | Notifications                                | [config](mako/.config/mako/config)                                                                                                                                                                                                                   |
| [kanshi](kanshi/.config/kanshi)                                  | Monitor layouts                              | [config](kanshi/.config/kanshi/config)                                                                                                                                                                                                               |
| [quickshell-lock](quickshell-lock/.config/quickshell-lock)       | Lock screen                                  | [shell.qml](quickshell-lock/.config/quickshell-lock/shell.qml), [LockView.qml](quickshell-lock/.config/quickshell-lock/LockView.qml)                                                                                                                 |
| [quickshell-polkit](quickshell-polkit/.config/quickshell-polkit) | Password popup                               | [shell.qml](quickshell-polkit/.config/quickshell-polkit/shell.qml)                                                                                                                                                                                   |
| [scripts](scripts/.local/bin)                                    | Helpers for the desktop                      | [clipboard.sh](scripts/.local/bin/clipboard.sh), [lock.sh](scripts/.local/bin/lock.sh), [power.sh](scripts/.local/bin/power.sh), [screenshot.sh](scripts/.local/bin/screenshot.sh)                                                                   |

### Terminal

| Tool                                     | Description               | Files                                                                                                                    |
| ---------------------------------------- | ------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| [kitty](kitty/.config/kitty)             | Terminal                  | [kitty.conf](kitty/.config/kitty/kitty.conf), [current-theme.conf](kitty/.config/kitty/current-theme.conf)               |
| [zsh](zsh)                               | Shell, with Powerlevel10k | [.zshrc](zsh/.zshrc), [.p10k.zsh](zsh/.p10k.zsh)                                                                         |
| [tmux](tmux/.config/tmux)                | Terminal sessions         | [tmux.conf](tmux/.config/tmux/tmux.conf)                                                                                 |
| [nvim](nvim/.config/nvim)                | Editor                    | [init.lua](nvim/.config/nvim/init.lua), [config](nvim/.config/nvim/lua/config), [plugins](nvim/.config/nvim/lua/plugins) |
| [yazi](yazi/.config/yazi)                | File manager              | [yazi.toml](yazi/.config/yazi/yazi.toml), [theme.toml](yazi/.config/yazi/theme.toml)                                     |
| [btop](btop/.config/btop) | System monitor | [btop.conf](btop/.config/btop/btop.conf), [themes](btop/.config/btop/themes) |
| [fastfetch](fastfetch/.config/fastfetch) | Abacord 67 lol            | [config.jsonc](fastfetch/.config/fastfetch/config.jsonc), [logo](fastfetch/.config/fastfetch/abacordlogo.txt)            |

### Others

| Tool                              | Description                   | Files                                                                                                                                                     |
| --------------------------------- | ----------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [zen-browser](zen-browser/chrome) | Zen Browser theme             | [userChrome.css](zen-browser/chrome/userChrome.css), [userContent.css](zen-browser/chrome/userContent.css)                                                |
| [system](system)                  | Files outside the home folder | [login themes](system/usr/share/sddm/themes), [theme.conf](system/etc/sddm.conf.d/theme.conf), [spicetify.hook](system/etc/pacman.d/hooks/spicetify.hook) |

## No longer in use

| Tool       | Replaced by                  | Old config                                                                   |
| ---------- | ---------------------------- | ---------------------------------------------------------------------------- |
| Alacritty  | [kitty](kitty/.config/kitty) | [last version](https://github.com/TonyWorep/dotfiles/tree/a592007/alacritty) |
| KDE Plasma | [mango](mango/.config/mango) | Not in this repo                                                             |

## Set up a new machine

```bash
git clone https://github.com/TonyWorep/dotfiles.git ~/Prosjekter/dotfiles
cd ~/Prosjekter/dotfiles
stow btop fastfetch kanshi kitty mako mango nvim quickshell-lock quickshell-polkit rofi scripts tmux waybar yazi zsh
```

**Done manually:**

- **tmux plugins:** run the command, open tmux and press `Ctrl+Space`, then `Shift+I`.
  ```bash
  git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
  ```
- **Spicetify hook:** copy it.
  ```bash
  sudo mkdir -p /etc/pacman.d/hooks
  sudo cp system/etc/pacman.d/hooks/spicetify.hook /etc/pacman.d/hooks/
  ```
- **Zen Browser:** find the profile folder in `about:profiles` and link the theme into it.
  ```bash
  ln -s ~/Prosjekter/dotfiles/zen-browser/chrome "<profile folder>/chrome"
  ```
- **Login screen:** copy the SDDM themes. The lock screen uses the same theme, so it needs them too.
  ```bash
  sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
  sudo cp -r system/usr/share/sddm/themes/. /usr/share/sddm/themes/
  sudo cp system/etc/sddm.conf.d/theme.conf /etc/sddm.conf.d/
  ```
- **Private settings:** `.zshrc` loads `~/.zshrc.local` if it exists.
