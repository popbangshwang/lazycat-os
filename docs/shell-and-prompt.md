# Shell & Prompt Setup (`kitty` + `fish` + `starship`)

This setup spans several files in the repository. It reproduces the `fish` + `starship` + `FiraCode Nerd Font` prompt across new user accounts automatically.

## Files Involved

| File | Purpose |
| --- | --- |
| [`recipes/recipe.yml`](../recipes/recipe.yml) | Installs `kitty`, `fish`, `starship`, `lsd`, and `google-noto-color-emoji-fonts` via `dnf`, and installs **FiraCode Nerd Font** system-wide via the BlueBuild `fonts` module (`nerd-fonts: [FiraCode]`). |
| [`files/system/etc/skel/.config/kitty/kitty.conf`](../files/system/etc/skel/.config/kitty/kitty.conf) | Starts `kitty` directly in `/usr/bin/fish` and sets `font_family FiraCode Nerd Font Mono`. |
| [`files/system/etc/skel/.config/fish/config.fish`](../files/system/etc/skel/.config/fish/config.fish) | Adds `$HOME/.local/bin` via `fish_add_path`, aliases `ls` to `lsd`, and runs `starship init fish \| source` in interactive sessions. |
| [`files/system/etc/skel/.config/starship.toml`](../files/system/etc/skel/.config/starship.toml) | Starship `nerd-font-symbols` preset plus custom `[hostname]`, `[container]`, `[character]`, and `[time]` sections. |

## Does This Follow the Official Starship Setup Guide?

Yes, with three small notes:
1. **Init line:** `starship init fish | source` inside `if status is-interactive` matches the official Starship Fish instructions.
2. **Config path:** `~/.config/starship.toml` is the official default location. (The `nerd-font-symbols` preset supplies the language/git/OS glyphs.)
3. **Minor quirks from the original desktop config (kept intentionally):**
   - `[hostname]` uses a `💻` emoji — `google-noto-color-emoji-fonts` is installed in `recipe.yml` so it renders properly.
   - `[character]` sets `success_symbol = "❯ "` and `error_symbol = "❯ "` without color markup (Starship's default wraps them in `bold green` / `bold red`). To get green/red status arrows later, change them to `"[❯](bold green) "` and `"[❯](bold red) "`.
   - Desktop-specific NVIDIA/CUDA lines from the source workstation (`cuda-13.2`, `__GL_SHADER_DISK_CACHE_SIZE`) were intentionally omitted for the XPS 13.

## Applying to an Existing User Account

Files in `/etc/skel/` are copied automatically only when a **new** user is created (e.g. a fresh install). If you upgrade an existing VM or account and want to pull the defaults into your home directory:

```fish
mkdir -p ~/.config/fish ~/.config/kitty
cp /etc/skel/.config/starship.toml ~/.config/starship.toml
cp /etc/skel/.config/fish/config.fish ~/.config/fish/config.fish
cp /etc/skel/.config/kitty/kitty.conf ~/.config/kitty/kitty.conf
```

*(Note: `~/.config/kitty/kitty.conf` may also be referenced if you later enable Noctalia's dynamic Kitty color templates.)*

## Refreshing the Preset

To regenerate the base preset after upgrading Starship:

```sh
starship preset nerd-font-symbols -o files/system/etc/skel/.config/starship.toml
```

Then re-apply the `[hostname]`, `[container]`, `[character]`, and `[time]` blocks at the bottom of the file.
