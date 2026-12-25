# dotfiles

My shell and editor settings, and the kit: the few tools I take to any Linux server.

## The kit

`nvim`, `rg`, `fzf`, `jq`, and `starship`, with `bashrc` and `init.lua`, as one download for the current user. No
root, no package manager, the same on Red Hat and Ubuntu, x86 and ARM.

    curl -fsSL https://raw.githubusercontent.com/glmassey/dotfiles/main/install.sh | sh

It goes under `~/.local/kit`, with links in `~/.local/bin` and one line added to `~/.bashrc`. Running it again
replaces the kit with the latest. To take it away: `rm -rf ~/.local/kit` and delete that line.

`nvim` needs a system from about 2022 or later (Red Hat 9, Ubuntu 22.04); on an older one it is left out and the
editor stays `vi`.

## Changing the tools

`kit/manifest` is the list: one line for each tool and architecture, with its version, checksum, and address.
Change it, push, and run `kit/release.sh`: it builds both tarballs (`kit/build.sh`), checking every download against
its checksum, and publishes them as the latest release. `kit/workflow.yml` would do the same on every push, once it is
copied to `.github/workflows/`.

## The settings

- `bashrc`: the shell. It uses the tools it finds and installs nothing, so it also works on a bare server.
- `init.lua`: Neovim, no plugins.
- `profile.ps1`: PowerShell.

Nothing secret belongs in this repository: it is public.
