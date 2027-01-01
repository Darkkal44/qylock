<p align="center">
  <img src="./Assets/title.png" alt="qylock" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.5);"/>
</p>

<p align="center">
  <a href="#sddm-setup"><img src="https://img.shields.io/badge/SDDM-black?style=for-the-badge&color=7aa2f7&labelColor=1a1b26&logo=linux&logoColor=white"/></a>&nbsp;<a href="#quickshell-setup"><img src="https://img.shields.io/badge/QUICKSHELL-black?style=for-the-badge&color=bb9af7&labelColor=1a1b26&logo=qt&logoColor=white"/></a>&nbsp;<a href="#greetd-setup"><img src="https://img.shields.io/badge/GREETD-black?style=for-the-badge&color=9ece6a&labelColor=1a1b26&logo=linux&logoColor=white"/></a>&nbsp;<a href="https://github.com/Darkkal44/qylock/stargazers"><img src="https://img.shields.io/github/stars/Darkkal44/qylock?style=for-the-badge&color=9ece6a&labelColor=1a1b26&logo=github&logoColor=white"/></a>&nbsp;<a href="https://github.com/Darkkal44/qylock"><img src="https://img.shields.io/github/repo-size/Darkkal44/qylock?style=for-the-badge&color=e0af68&labelColor=1a1b26&logo=git&logoColor=white"/></a>
</p>

<div align="center">
<pre>
<a href="#sddm-setup">ꜱᴅᴅᴍ</a>  •  <a href="#quickshell-setup">ǫᴜɪᴄᴋsʜᴇʟʟ</a>  •  <a href="#greetd-setup">ɢʀᴇᴇᴛᴅ</a>  •  <a href="#nixos-setup">ɴɪxᴏs</a>  •  <a href="#faq">ꜰᴀǫ</a>  •  <a href="#gallery">ɢᴀʟʟᴇʀʏ</a>  •  <a href="#acknowledgements">ᴀᴄᴋɴᴏᴡʟᴇᴅɢᴇᴍᴇɴᴛꜱ</a>  •  <a href="#credits">ᴄʀᴇᴅɪᴛꜱ</a>
</pre>
</div>

<br>

<p align="center">
  <img src="https://img.shields.io/badge/-HELLO%20THERE!!-e0af68?style=for-the-badge&labelColor=1a1b26&logo=coffeescript&logoColor=white" height="60" />
</p>

<p>Welcome to <b>Qylock</b>! Pretty much a bunch of lockscreen themes I've put together for SDDM, Quickshell, and greetd. Enjoyyyyyyy!!!! </p>

<p><i>Hope ya find something that fits your setup~</i></p>
<br>

> [!IMPORTANT]
> Have a problem? Please check the [FAQ](#faq) before opening a new issue. Most common setup errors are already documented there!

<br>

<br>
<p align="center">━━━━━━━ ❖ ━━━━━━━</p>

<a id="sddm-setup"></a>
<br>

<p align="center">
  <img src="https://img.shields.io/badge/-SDDM%20SETUP-7aa2f7?style=for-the-badge&labelColor=1a1b26&logo=linux&logoColor=white" height="60" />
</p>
<br>

Start by installing these dependencies using the package manager of your distro. (Note: Names might vary depending on your distribution.)

#### 📦 DEPENDENCIES

| | Packages |
|--:|:---|
| **Core** | `sddm` `qt6-declarative` `qt6-5compat` `qt6-svg` |
| **Video** | `qt6-multimedia` `qt6-multimedia-ffmpeg` |
| **GStreamer** | `gst-plugins-base` `gst-plugins-good` `gst-plugins-bad` `gst-plugins-ugly` |
| **Optional** | `fzf` |

<details>
<summary><b>View Font Requirements</b></summary>
<br>

Some themes rely on fonts that cannot be bundled here (copyright issues). Download the font and drop it into `themes/<theme_name>/font/` — it loads automatically.

| Theme | Font | Filename |
|--:|:---|:---|
| NieR: Automata | FOT-Rodin Pro DB | `FOT-Rodin Pro DB.otf` |
| Terraria | Andy Bold | `Andy Bold.ttf` |
| Genshin Impact | HYWenHei-85W | `zhcn.ttf` |
| Sword | The Last Shuriken | `The Last Shuriken.ttf` |
| Minecraft | Minecraft Regular | `minecraft.ttf` |
| Honkai: Star Rail | DIN Next | `font.ttf` |
| osu! | Torus Regular | `Torus Regular.otf` |
| BioShock Infinite | Steelfish (Typodermic) | any `steelfish*.otf` / `.ttf` |

</details>

<br>

#### 🚀 INSTALLATION
> [!NOTE]
> These themes are made and tested only on arch linux, but the script will work in most of the distro's out there, so all you gotta do is get the dependencies right as its different for all the distros.

```sh
chmod +x sddm.sh && ./sddm.sh
```

<br>
<p align="center">━━━━━━━ ❖ ━━━━━━━</p>

<a id="quickshell-setup"></a>
<br>

<p align="center">
  <img src="https://img.shields.io/badge/-QUICKSHELL%20SETUP-bb9af7?style=for-the-badge&labelColor=1a1b26&logo=qt&logoColor=white" height="60" />
</p>

<br>

Start by installing these dependencies using the package manager of your distro. (Note: Names might vary depending on your distribution.)

#### 📦 DEPENDENCIES

| | Packages |
|--:|:---|
| **Core** | `quickshell` `qt6-declarative` `qt6-5compat` |
| **Video** | `qt6-multimedia` `qt6-multimedia-ffmpeg` |
| **GStreamer** | `gst-plugins-base` `gst-plugins-good` `gst-plugins-bad` `gst-plugins-ugly` |
| **Optional** | `fzf` |

<br>

#### 🚀 INSTALLATION

```sh
chmod +x quickshell.sh && ./quickshell.sh
```


<br>

#### ⌨️ SHORTCUT BINDING

Point your Window Manager keybind (e.g., in Hyprland, Qtile, Sway, or i3) directly to:

```sh
~/.local/share/quickshell-lockscreen/lock.sh
```

<br>

<p align="center">━━━━━━━ ❖ ━━━━━━━</p>

<a id="greetd-setup"></a>
<br>

<p align="center">
  <img src="https://img.shields.io/badge/-GREETD%20SETUP-9ece6a?style=for-the-badge&labelColor=1a1b26&logo=linux&logoColor=white" height="60" />
</p>

<br>

Themes can also run as a **greetd** login greeter via Quickshell (`Quickshell.Services.Greetd`), using the wrapper and shim under `quickshell-greeter/`.

#### 📦 DEPENDENCIES

| | Packages |
|--:|:---|
| **Core** | `greetd` `quickshell` `qt6-declarative` `qt6-5compat` `qt6-svg` |
| **Compositor** | `cage` *(recommended)*, `hyprland` *(0.57+ Lua config included)*, `sway`, or `labwc` |
| **Video** | `qt6-multimedia` `qt6-multimedia-ffmpeg` |
| **GStreamer** | `gst-plugins-base` `gst-plugins-good` `gst-plugins-bad` `gst-plugins-ugly` |
| **Optional** | `fzf` |

<br>

#### 🚀 INSTALLATION

Preview safely in a window or inspect the planned commands before modifying system files:

```sh
chmod +x greetd.sh

# Preview a theme locally (no sudo, no system changes; press Esc to exit)
./greetd.sh --preview nier-automata

# Walk through setup and print commands without applying them
./greetd.sh --dry-run

# Print manual installation steps
./greetd.sh --print-steps

# Run the interactive installer (installs to /usr/share/qylock-greeter & updates /etc/greetd/config.toml)
./greetd.sh
```

> [!NOTE]
> The installer copies files to `/usr/share/qylock-greeter/` with world-readable permissions because the `greeter` user cannot read inside a `0700` home directory. You can choose to install either a single theme (recommended) or all themes (~588 MB).

#### 🔧 NOTES

- **Switching themes later:** Write the theme name to `/etc/qylock-greeter/theme` (e.g. `echo minecraft | sudo tee /etc/qylock-greeter/theme`).
- **Default session / user (optional):** Set `/etc/qylock-greeter/default-session` (e.g. `hyprland.desktop`) or `/etc/qylock-greeter/default-user`.
- **Compositor config:** `greetd.sh` supports `cage -s -- /usr/local/bin/qylock-greeter` (recommended), `Hyprland -c /usr/share/qylock-greeter/hyprland-greeter.lua` (Hyprland 0.57+ Lua config; `Ctrl+Alt+BackSpace` exits while testing), `sway`, and `labwc`.
- **Display manager conflicts:** Disable any other active display manager (e.g., `sddm`) before enabling `greetd.service`. Keep `Ctrl+Alt+F2` in mind if you need a TTY to restore the backed-up `/etc/greetd/config.toml.bak.*`.
- **Power buttons & PAM:** Reboot/power off/suspend may require a polkit rule allowing the `greeter` user. Authentication currently supports standard single-password PAM prompts (multi-step 2FA prompts are not yet handled).

<br>

<p align="center">━━━━━━━ ❖ ━━━━━━━</p>

<a id="nixos-setup"></a>
<br>

<p align="center">
  <img src="https://img.shields.io/badge/-NIXOS%20SETUP-5277c3?style=for-the-badge&labelColor=1a1b26&logo=nixos&logoColor=white" height="60" />
</p>

<br>

A flake is provided for NixOS users — no `sddm.sh` / `quickshell.sh` needed. Themes live in the Nix store and the active theme is chosen declaratively.

#### 🚀 USAGE

Add the input and import the module in your `flake.nix`:

```nix
{
  inputs.qylock.url = "github:Darkkal44/qylock";

  outputs = { self, nixpkgs, qylock, ... }: {
    nixosConfigurations.my-host = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        qylock.nixosModules.default
        ({ pkgs, ... }: {
          services.displayManager.sddm.enable = true;
          services.displayManager.sddm.wayland.enable = true;

          programs.qylock = {
            enable = true;
            theme = "nier-automata";          # any directory name under themes/
            # sddm.enable = true;             # installs theme + sets it active (default)
            # quickshell.enable = true;       # adds `qylock-lock` to PATH (default)

            # Optional per-theme tweaks (replaces the interactive prompts):
            themeOptions = {
              terraria.backgroundMode = "time";              # time | random | static
              Genshin.backgroundMode = "time";
              clockwork.orbital = { themeMode = "dark"; enableWindup = true; };
              osu.gameMode = "menu";                         # menu | game
            };
          };
        })
      ];
    };
  };
}
```

> [!IMPORTANT]
> To display **Quickshell-based wallpapers** on NixOS, make sure the following
> GStreamer packages are installed system-wide. Without these, background videos
> will fail to render.

```nix
{ config, pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
  ];
}
```

> [!NOTE]
> `qt6.qtmultimedia` is not required here — the `qylock-lock` wrapper already
> wires the QML import path. It is only needed if you invoke `quickshell`
> directly.

For the Quickshell lockscreen, bind your WM keybind to `qylock-lock` (instead of `~/.local/share/quickshell-lockscreen/lock.sh`). Pass a theme name as `$1` to override on the fly: `qylock-lock clockwork/tape`.

#### 📦 OUTPUTS

| Output | Purpose |
|--:|:---|
| `packages.<sys>.qylock-sddm-themes` | SDDM themes under `share/sddm/themes/` |
| `packages.<sys>.qylock-quickshell` | `qylock-lock` wrapper with Qt6 QML deps wired in |
| `devShells.<sys>.default` | `quickshell`, qt6, gstreamer, fzf — to run the bash scripts locally |
| `nixosModules.default` | `programs.qylock.*` options shown above |

> [!NOTE]
> The flake pins `nixos-unstable` because `quickshell` isn't in stable nixpkgs yet. If your system tracks a stable channel, override the flake's `nixpkgs` input to your unstable channel.

<br>

<p align="center">━━━━━━━ ◈ ━━━━━━━</p>

<a id="faq"></a>
<br>

<p align="center">
  <img src="https://img.shields.io/badge/-FAQ-7aa2f7?style=for-the-badge&labelColor=1a1b26&logo=helpdesk&logoColor=white" height="60" />
</p>

<br>

> [!TIP]
> Can't find your issue here? Feel free to open a discussion or an issue, but please double-check the sections below first!

<br>

#### ⌨️ Virtual Keyboard popping up?
If the virtual keyboard keeps opening on its own at startup, run `./sddm.sh` again and answer `y` when it offers to turn it off. To do it by hand instead:

1. Open `/etc/sddm.conf.d/virtualkeyboard.conf` as root.
2. Under the `[General]` section, set `InputMethod` to empty:

```ini
[General]
InputMethod=
```

<br>

#### 📺 Low quality background video?
To keep the download size small, some videos are compressed. For the full 4K/HD version:
1. Get the original video from the links in the [Acknowledgements](#acknowledgements) section.
2. Rename it to `bg.mp4`.
3. Replace the `bg.mp4` inside your current theme's folder.

<br>

#### 🛠️ Themes not loading (library import version error)?
> [!NOTE]
> This error typically occurs because many stable distributions (like Debian or older Fedora versions) still use the **Qt5-based** version of SDDM. Since these themes are written in native Qt6 for modern systems, they require a specific transpilation step to work on legacy backends.

If you encounter library errors at the login screen:
1. Re-run the installation script: `./sddm.sh`.
2. When prompted, select the **Qt5 (Legacy)** option.
3. The script will automatically convert the themes and install the compatible versions for you.

| | Required Packages (Qt5 Legacy Mode) |
|--:|:---|
| **Core** | `sddm` `qt5-declarative` `qt5-graphicaleffects` `qt5-quickcontrols2` |
| **Video**| `qt5-multimedia` `gst-plugins-base` `gst-plugins-good` `gst-plugins-bad` `gst-plugins-ugly` |
| **Tools**| `perl` |

<br>

#### ❄️ Quickshell not working on KDE Plasma?
> [!NOTE]
> This is a known limitation of KWin. You can still use the SDDM portion of the themes — or the [greetd greeter](#greetd-setup) — for your login screen (and log straight into Plasma), but the Quickshell lockscreen itself is a no-go on Plasma because it lacks support for the `ext-session-lock-v1` protocol.

<br>

<p align="center">━━━━━━━ ❖ ━━━━━━━</p>

<a id="gallery"></a>
<br>
<p align="center">
<img src="https://img.shields.io/badge/-GALLERY-9ece6a?style=for-the-badge&labelColor=1a1b26&logo=unsplash&logoColor=white" height="60" />
</p>
<br>
<div align="center">
<table style="border-collapse: collapse; border: none;">
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Coffee</b><br><br>
<img src="./Assets/pixel_coffee.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Dusk City</b><br><br>
<img src="./Assets/pixel_dusk_city.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Hollow Knight</b><br><br>
<img src="./Assets/pixel_hollowknight.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Munchlax</b><br><br>
<img src="./Assets/pixel_munchlax.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Night City</b><br><br>
<img src="./Assets/pixel_night_city.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Rainy Room</b><br><br>
<img src="./Assets/pixel_rainyroom.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Skyscrapers</b><br><br>
<img src="./Assets/pixel_skyscrapers.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Cyberpunk</b><br><br>
<img src="./Assets/pixel-cyberpunk.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Emerald</b><br><br>
<img src="./Assets/pixel-emerald.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Sakura</b><br><br>
<img src="./Assets/pixel-sakura.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Pixel · Waterfall</b><br><br>
<img src="./Assets/pixel-waterfall.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Enfield</b><br><br>
<img src="./Assets/enfield.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Sword</b><br><br>
<img src="./Assets/sword.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Forest</b><br><br>
<img src="./Assets/forest.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Winter</b><br><br>
<img src="./Assets/winter.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Dog Samurai</b><br><br>
<img src="./Assets/dog_samurai.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>The Last of Us</b><br><br>
<img src="./Assets/the_last_of_us.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Field</b><br><br>
<img src="./Assets/field.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Girl · Coffee</b><br><br>
<img src="./Assets/girl_coffee.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Girl · Pillow</b><br><br>
<img src="./Assets/girl_pillow.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Man · Bicycle</b><br><br>
<img src="./Assets/man_bicycle.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Women · Umbrella</b><br><br>
<img src="./Assets/women_umbrella.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Nothing</b><br><br>
<img src="./Assets/nothing.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Material You</b><br><br>
<img src="./Assets/material-you.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Honkai: Star Rail</b><br><br>
<img src="./Assets/star_rail.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Genshin Impact</b><br><br>
<img src="./Assets/genshin.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Wuthering Waves</b><br><br>
<img src="./Assets/wuwa.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>osu!</b><br><br>
<img src="./Assets/osu.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>osu! mania</b><br><br>
<img src="./Assets/osumania.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Minecraft</b><br><br>
<img src="./Assets/minecraft.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>NieR: Automata</b><br><br>
<img src="./Assets/nier_automata.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Reverse: 1999 - I</b><br><br>
<img src="./Assets/R1999_1.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Reverse: 1999 - II</b><br><br>
<img src="./Assets/R1999_2.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Clockwork</b><br><br>
<img src="./Assets/clockwork.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Terraria</b><br><br>
<img src="./Assets/terraria.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Ninja Gaiden</b><br><br>
<img src="./Assets/ninja_gaiden.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Windows 7</b><br><br>
<img src="./Assets/win7.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Material You Dark</b><br><br>
<img src="./Assets/material-you-dark.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Skyrim</b><br><br>
<img src="./Assets/skyrim.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>BioShock Infinite</b><br><br>
<img src="./Assets/bioshock-infinite.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
</tr>
<tr>
<td align="center" width="50%" style="padding: 15px; border: none;">
<b>Paper Mario: The Thousand-Year Door</b><br><br>
<img src="./Assets/paper-mario.gif" width="100%" style="border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.3);"/>
</td>
<td></td>
</tr>
</table>
</div>

<br>

<p align="center">━━━━━━━ ❖ ━━━━━━━</p>

<a id="acknowledgements"></a>
<br>

<p align="center">
  <img src="https://img.shields.io/badge/-ACKNOWLEDGEMENTS-bb9af7?style=for-the-badge&labelColor=1a1b26&logo=google-photos&logoColor=white" height="60" />
</p>

<br>

Huge thanks to all the amazing artists for these wallpapers and fonts! Here's where everything comes from:

| Theme | Wallpaper | Font | Theme | Wallpaper | Font |
|:---|:---|:---|:---|:---|:---|
| **Pixel · Coffee** | [MoeWalls](https://moewalls.com/pixel-art/cyberpunk-coffee-pixel-live-wallpaper/) | Pixelify Sans | **Pixel · Munchlax** | [MoeWalls](https://moewalls.com/pixel-art/munchlax-sleeping-on-the-field-pixel-live-wallpaper/) | Pixelify Sans |
| **Pixel · Dusk City** | [WallsFlow](https://wallsflow.com/live-wallpapers/pixel-art/505-pixel-dusk-city-retro-anime-streets-live-wallpaper.html) | Pixelify Sans | **Pixel · Night City** | [WallsFlow](https://wallsflow.com/live-wallpapers/pixel-art/400-night-city-pixel-art-cyberpunk-live-wallpaper.html) | Pixelify Sans |
| **Pixel · Hollow Knight** | [MoeWalls](https://moewalls.com/pixel-art/hollow-knight-3-live-wallpaper/) | Pixelify Sans | **Pixel · Rainy Room** | [MoeWalls](https://moewalls.com/pixel-art/pixel-room-rainy-night-live-wallpaper/) | Pixelify Sans |
| **Pixel · Skyscrapers** | [WallsFlow](https://wallsflow.com/live-wallpapers/pixel-art/61-pixel-city.html) | Pixelify Sans | **Pixel · Cyberpunk** | [Pixiv](https://www.pixiv.net/en/artworks/84120766) | Pixelify Sans |
| **Pixel · Emerald** | - | Pixelify Sans | **Pixel · Sakura** | - | Pixelify Sans |
| **Pixel · Waterfall** | - | Pixelify Sans | **Enfield** | [WallsFlow](https://wallsflow.com/live-wallpapers/games/777-arknights-endfield-sakura-sanctuary-live-wallpaper.html) | Orbitron |
| **Sword** | [WallsFlow](https://wallsflow.com/live-wallpapers/anime/761-silent-katana-forest-samurai-live-wallpaper.html) | The Last Shuriken | **The Last of Us** | [MoeWalls](https://moewalls.com/games/the-last-of-us-sunset-live-wallpaper/) | Outfit |
| **Field** | [MoeWalls](https://moewalls.com/anime/fading-away-live-wallpaper/) | - | **Girl · Coffee** | [MoeWalls](https://moewalls.com/anime/chill-afternoon-girl-live-wallpaper/) | - |
| **Girl · Pillow** | [MoeWalls](https://moewalls.com/anime/lazy-afternoon-girl-live-wallpaper/) | Itim | **Man · Bicycle** | [MoeWalls](https://moewalls.com/landscape/traveling-with-the-bicycle-live-wallpaper/) | Itim |
| **Women · Umbrella** | [MoeWalls](https://moewalls.com/anime/women-with-umbrella-live-wallpaper/) | Itim | **Forest** | [MoeWalls](https://moewalls.com/landscape/in-the-early-morning-forest-live-wallpaper/) | Figtree |
| **Winter** | [MoeWalls](https://moewalls.com/landscape/winter-forest-snow-live-wallpaper/) | Orbitron | **Dog Samurai** | [MoeWalls](https://moewalls.com/others/doge-samurai-crying-live-wallpaper/) | Orbitron |
| **Honkai: Star Rail** | [YouTube](https://www.youtube.com/watch?v=Pz7Tu25EyXI) | DIN Next | **Genshin Impact** | [YouTube](https://www.youtube.com/watch?v=XG3vTgitBLE) | HYWenHei |
| **Wuthering Waves** | [YouTube](https://www.youtube.com/watch?v=xKKqi1zLrZ4) | Orbitron | **osu!** | [Official](https://osu.ppy.sh) | Torus Regular |
| **osu! mania** | [Official](https://osu.ppy.sh) | Torus Regular | **Minecraft** | [Minecraft Wiki](https://www.google.com/url?sa=t&source=web&rct=j&url=https%3A%2F%2Fminecraft.fandom.com%2Fwiki%2FBackground&ved=0CBkQjhxqFwoTCIC45qWs4pMDFQAAAAAdAAAAABAH&opi=89978449) | Minecraft |
| **NieR: Automata** | [Reddit](https://www.reddit.com/r/nier/comments/7nqcy7/the_final_nier_automata_title_screen_made_into/) | FOT-Rodin Pro DB | **Reverse: 1999** | [Taptap](https://www.taptap.com/topic/21175628) | Outfit |
| **Clockwork** | [WallsFlow](https://wallsflow.com/live-wallpapers/abstract/321-clock-mechanism-live-wallpaper.html) | Orbitron | **Terraria** | [Terraria Forums](https://forums.terraria.org/index.php?threads/terraria-desktop-wallpapers.12644/) | Andy Bold |
| **Ninja Gaiden** | [Noisy Pixel](https://noisypixel.net/ninja-gaiden-4-wallpapers-art-team/) | Tektur | **Windows 7** | [WallpaperAccess](https://wallpaperaccess.com/windows-7-lock-screen) | Segoe UI |
| **Skyrim** | [The Elder Scrolls V: Skyrim](https://elderscrolls.bethesda.net/en/skyrim) | Futura Condensed Light | **BioShock Infinite** | Game footage (fan theme) | Steelfish (falls back to Oswald) |
| **Paper Mario: TTYD** | Game footage (fan theme) | Itim | | | |

<br>

<p align="center">━━━━━━━ ❖ ━━━━━━━</p>

<a id="credits"></a>
<br>

<p align="center">
  <img src="https://img.shields.io/badge/-CREDITS-f7768e?style=for-the-badge&labelColor=1a1b26&logo=kofi&logoColor=white" height="60" />
</p>

<div align="center">

### 💖 SUPPORTERS
**[Max](https://ko-fi.com/B0B1UPVVB)**  •  **Awkward**  •  **Chương Kính**  •  **MerhawiGhebrekal**  •  **Silenett**  •  **wawzi**  •  **franchecol**  •  **MerhawiGhebrekal**  •  **Trench Martyr**

<br>

### 🛠️ SPECIAL THANKS
**Pumphium**, **kaizky**, **DragonChicken**

</div>
<br>
<p align="center">━━━━━━━ ༓ ━━━━━━━</p>

<div align="center">
  <p><i>Make your login your own.</i></p>
  <a href="https://ko-fi.com/darkkal">
    <img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Support me on Ko-fi">
  </a>
</div>
