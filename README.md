# Lucas Garron's `dotfiles`

My own personal configuration files and scripts for various commandline-based tools and apps. Also serves as the `lgarron/lgarron` [Homebrew](https://brew.sh/) tap.

## Mac

<!-- Note: Steps are spelled out instead of written as shell comments, because `zsh` (the macOS default at first launch) is bonkers and only conditionally treats it as the start of a comment. -->

1. Open `Terminal.app`
2. Trigger Xcode commandline tool installation by trying to use `git`

```shell
git
```

3. Check out the dotfiles repo.

```shell
git clone https://github.com/lgarron/dotfiles ~/Code/git/github.com/lgarron/dotfiles
cd ~/Code/git/github.com/lgarron/dotfiles
```

4. Drag & drop `Terminal.app` into the following permissions in System Settings → Privacy & Security:
    - Full Disk Access
    - Media and Apple Music

Reveal `Privacy & Security` and `Terminal.app` like this:

```shell
open /System/Library/PreferencePanes/Security.prefPane
open -R /System/Applications/Utilities/Terminal.app
```

5. Install dotfiles:

```shell
export PATH="$PATH:/opt/homebrew/bin"
make mac-common
```

Note that `make mac-common` is what actually installs Homebrew, but the previous line ensures that Homebrew binaries are on the path for the later setup steps.

See [`./exported/`](./exported/) for files that must be manually exported/imported.

### Without app store

For step 5, use:

```shell
export PATH="$PATH:/opt/homebrew/bin"
make \
    -o mac-app-store-apps-core \
    -o mac-app-store-apps-bulk \
    mac-common
```

TODO: without Xcode (which is installed from the app store), Swift scripts won't build.

## Ubuntu/Linux

1. Install `bun` from: https://bun.sh/
2. Run:

```shell
sudo apt install git make

git clone https://github.com/lgarron/dotfiles ~/Code/git/github.com/lgarron/dotfiles
cd ~/Code/git/github.com/lgarron/dotfiles
make linux-setup
```

## Portable, minimal `fish` setup.

Requires `git` and `fish` to be installed:

```shell
git clone --depth 1 https://github.com/lgarron/dotfiles ~/Code/git/github.com/lgarron/dotfiles
fish --login --init-command "source ~/Code/git/github.com/lgarron/dotfiles/fish/config.fish"
```

Install `git` and `fish` on `debian`-based Linux if needed:

```shell
apt update || sudo apt update
env DEBIAN_FRONTEND=noninteractive apt install --yes git fish || env DEBIAN_FRONTEND=noninteractive sudo apt install --yes git fish
```

(`env DEBIAN_FRONTEND=noninteractive` is needed to avoid a `tzdata` prompt on Ubuntu.)

## Languages, ecosystems, and runtimes

- `fish`
- `bun` for TypeScript
- Homebrew

In addition:

- `bash` is needed for bootstrapping scripts on macOS and Linux (in order to install `fish` in an automated way).
- Ruby is needed for Homebrew formulas.
- Swift is used for macOS scripts where it is difficult to implement an alternative correctly and safely.

## XDG Base Directory Spec

Known compatibility chart: <https://wiki.archlinux.org/index.php/XDG_Base_Directory_support>

## Homebrew tap

This repo serves as the Homebrew tap `lgarron/lgarron`, so it can be used to install my scripts (from inside this repo) and programs (from various repos):

```shell
# Example
brew install --HEAD lgarron/lgarron/sd-card-backup
```

This uses a trick: Homebrew accepts repository redirect, and <https://github.com/lgarron/Homebrew-lgarron> redirects to <https://github.com/lgarron/dotfiles> (due to moving the repo from the latter to the former and back).

Scripts are listed [in the `./scripts` folder](./scripts/README.md).

## License

MPL
