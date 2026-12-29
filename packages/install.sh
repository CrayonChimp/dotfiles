#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
APT_LIST="$SCRIPT_DIR/apt-packages.txt"
PYTHON_LIST="$SCRIPT_DIR/python-packages.txt"
PACKAGE_LIST="$SCRIPT_DIR/packages.txt"
OPT_DIR="$HOME/.local/opt"

export PATH="$HOME/.local/bin:$PATH"

WORK_DIR=""

log() {
	printf '\n\033[1;34m==> %s\033[0m\n' "$*"
}

die() {
	printf '\n\033[1;31mERROR: %s\033[0m\n' "$*" >&2
	exit 1
}

cleanup() {
	if [[ -n "$WORK_DIR" && -d "$WORK_DIR" ]]; then
		rm -rf -- "$WORK_DIR"
	fi
}

trap cleanup EXIT

check_common() {
	for cmd in curl realpath; do
		command -v "$cmd" >/dev/null 2>&1 ||
			die "$cmd is not available"
	done

	mkdir -p "$HOME/.local/bin" "$OPT_DIR"
}

check_base() {
	[[ -f "$APT_LIST" ]] || die "Missing $APT_LIST"
	[[ -f "$PYTHON_LIST" ]] || die "Missing $PYTHON_LIST"

	for cmd in apt-get sudo; do
		command -v "$cmd" >/dev/null 2>&1 ||
			die "$cmd is not available"
	done
}

check_command_link() {
	local name="$1"
	local target="$HOME/.local/bin/$name"

	if [[ -e "$target" && ! -L "$target" ]]; then
		die "Refusing to replace existing file: $target"
	fi
}

replace_install() {
	local staged="$1"
	local target="$2"
	local backup="${target}.old.$$"

	if [[ -e "$backup" || -L "$backup" ]]; then
		die "Backup path already exists: $backup"
	fi

	if [[ -e "$target" || -L "$target" ]]; then
		mv -- "$target" "$backup"
	fi

	if ! mv -- "$staged" "$target"; then
		if [[ -e "$backup" || -L "$backup" ]]; then
			mv -- "$backup" "$target" ||
				die "Installation failed and rollback failed: $target"
		fi

		return 1
	fi

	if [[ -e "$backup" || -L "$backup" ]]; then
		rm -rf -- "$backup"
	fi
}

link_command() {
	local source="$1"
	local name="$2"
	local target="$HOME/.local/bin/$name"
	local link_target

	[[ -x "$source" ]] ||
		die "Executable not found: $source"

	link_target="$(realpath --relative-to="$HOME/.local/bin" "$source")"

	if [[ -L "$target" ]]; then
		ln -sfnT -- "$link_target" "$target"
	elif [[ -e "$target" ]]; then
		die "Refusing to replace existing file: $target"
	else
		ln -s -- "$link_target" "$target"
	fi
}

install_apt() {
	log "Updating APT package index"
	sudo apt-get update

	log "Installing APT packages"

	mapfile -t packages < <(
		grep -Ev '^[[:space:]]*(#|$)' "$APT_LIST"
	)

	((${#packages[@]} > 0)) ||
		die "No APT packages found"

	sudo apt-get install -y "${packages[@]}"
}

install_python() {
	log "Installing Python tools through pipx"

	command -v pipx >/dev/null 2>&1 ||
		die "pipx is not installed"

	local installed_packages package

	installed_packages="$(pipx list --short)" ||
		die "Failed to query pipx packages"

	while IFS= read -r package; do
		package="${package#"${package%%[![:space:]]*}"}"
		package="${package%"${package##*[![:space:]]}"}"

		[[ -z "$package" || "$package" == \#* ]] && continue

		if awk '{print $1}' <<<"$installed_packages" |
			grep -Fxq "$package"; then
			log "Upgrading $package"
			pipx upgrade "$package"
		else
			log "Installing $package"
			pipx install "$package"
		fi
	done <"$PYTHON_LIST"
}

install_fzf() {
	log "Installing fzf"

	local arch asset_url
	case "$(uname -m)" in
	x86_64) arch="amd64" ;;
	aarch64) arch="arm64" ;;
	*) die "Unsupported architecture for fzf: $(uname -m)" ;;
	esac

	command -v python3 >/dev/null 2>&1 ||
		die "python3 is not available"

	command -v tar >/dev/null 2>&1 ||
		die "tar is not available"

	check_command_link fzf

	asset_url="$(
		curl -fsSL https://api.github.com/repos/junegunn/fzf/releases/latest |
			python3 -c '
import json, sys
data = json.load(sys.stdin)
arch = sys.argv[1]
suffix = f"-linux_{arch}.tar.gz"
matches = [
    asset["browser_download_url"]
    for asset in data["assets"]
    if asset["name"].endswith(suffix)
]
if not matches:
    raise SystemExit("No matching fzf release asset")
print(matches[0])
' "$arch"
	)"

	WORK_DIR="$(mktemp -d "$OPT_DIR/.fzf-install.XXXXXX")"

	curl -fL "$asset_url" -o "$WORK_DIR/fzf.tar.gz"
	mkdir -p "$WORK_DIR/new/bin"

	tar -xzf "$WORK_DIR/fzf.tar.gz" -C "$WORK_DIR"

	[[ -x "$WORK_DIR/fzf" ]] ||
		die "fzf binary not found in archive"

	"$WORK_DIR/fzf" --version >/dev/null ||
		die "fzf binary verification failed"

	install -m 755 "$WORK_DIR/fzf" "$WORK_DIR/new/bin/fzf"

	replace_install "$WORK_DIR/new" "$OPT_DIR/fzf"

	link_command "$OPT_DIR/fzf/bin/fzf" fzf

	log "fzf installed: $("$OPT_DIR/fzf/bin/fzf" --version)"

	rm -rf -- "$WORK_DIR"
	WORK_DIR=""
}

install_neovim() {
	log "Installing Neovim"

	local arch url
	case "$(uname -m)" in
	x86_64) arch="x86_64" ;;
	aarch64) arch="arm64" ;;
	*) die "Unsupported architecture for Neovim: $(uname -m)" ;;
	esac

	command -v tar >/dev/null 2>&1 ||
		die "tar is not available"

	check_command_link nvim

	url="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${arch}.tar.gz"

	WORK_DIR="$(mktemp -d "$OPT_DIR/.neovim-install.XXXXXX")"

	curl -fL "$url" -o "$WORK_DIR/neovim.tar.gz"

	mkdir -p "$WORK_DIR/new"

	tar -xzf "$WORK_DIR/neovim.tar.gz" \
		--strip-components=1 \
		-C "$WORK_DIR/new"

	[[ -x "$WORK_DIR/new/bin/nvim" ]] ||
		die "Neovim binary not found in archive"

	"$WORK_DIR/new/bin/nvim" --version >/dev/null ||
		die "Neovim binary verification failed"

	replace_install "$WORK_DIR/new" "$OPT_DIR/neovim"

	link_command "$OPT_DIR/neovim/bin/nvim" nvim

	log "Neovim installed: $("$OPT_DIR/neovim/bin/nvim" --version | head -1)"

	rm -rf -- "$WORK_DIR"
	WORK_DIR=""
}

install_eza() {
	log "Installing eza"

	local asset
	case "$(uname -m)" in
	x86_64) asset="eza_x86_64-unknown-linux-gnu.tar.gz" ;;
	aarch64) asset="eza_aarch64-unknown-linux-gnu.tar.gz" ;;
	*) die "Unsupported architecture for eza: $(uname -m)" ;;
	esac

	command -v tar >/dev/null 2>&1 ||
		die "tar is not available"

	check_command_link eza

	local url="https://github.com/eza-community/eza/releases/latest/download/$asset"

	WORK_DIR="$(mktemp -d "$OPT_DIR/.eza-install.XXXXXX")"

	curl -fL "$url" -o "$WORK_DIR/eza.tar.gz"
	mkdir -p "$WORK_DIR/new"

	tar -xzf "$WORK_DIR/eza.tar.gz" -C "$WORK_DIR/new"

	[[ -x "$WORK_DIR/new/eza" ]] ||
		die "eza binary not found in archive"

	"$WORK_DIR/new/eza" --version >/dev/null ||
		die "eza binary verification failed"

	replace_install "$WORK_DIR/new" "$OPT_DIR/eza"

	link_command "$OPT_DIR/eza/eza" eza

	log "eza installed: $("$OPT_DIR/eza/eza" --version | head -1)"

	rm -rf -- "$WORK_DIR"
	WORK_DIR=""
}

install_dprint() {
	log "Installing dprint"

	local asset
	case "$(uname -m)" in
	x86_64) asset="dprint-x86_64-unknown-linux-gnu.zip" ;;
	aarch64) asset="dprint-aarch64-unknown-linux-gnu.zip" ;;
	*) die "Unsupported architecture for dprint: $(uname -m)" ;;
	esac

	command -v unzip >/dev/null 2>&1 ||
		die "unzip is not available"

	check_command_link dprint

	local url="https://github.com/dprint/dprint/releases/latest/download/$asset"

	WORK_DIR="$(mktemp -d "$OPT_DIR/.dprint-install.XXXXXX")"

	curl -fL "$url" -o "$WORK_DIR/dprint.zip"
	mkdir -p "$WORK_DIR/new"

	unzip -q "$WORK_DIR/dprint.zip" -d "$WORK_DIR/new"

	[[ -f "$WORK_DIR/new/dprint" ]] ||
		die "dprint binary not found in archive"

	chmod 755 "$WORK_DIR/new/dprint"

	"$WORK_DIR/new/dprint" --version >/dev/null ||
		die "dprint binary verification failed"

	replace_install "$WORK_DIR/new" "$OPT_DIR/dprint"

	link_command "$OPT_DIR/dprint/dprint" dprint

	log "dprint installed: $("$OPT_DIR/dprint/dprint" --version)"

	rm -rf -- "$WORK_DIR"
	WORK_DIR=""
}

install_deja() {
	log "Installing Deja"

	local arch asset base_url checksum
	case "$(uname -m)" in
	x86_64) arch="amd64" ;;
	aarch64) arch="arm64" ;;
	*) die "Unsupported architecture for Deja: $(uname -m)" ;;
	esac

	command -v python3 >/dev/null 2>&1 ||
		die "python3 is not available"

	command -v sha256sum >/dev/null 2>&1 ||
		die "sha256sum is not available"

	command -v tar >/dev/null 2>&1 ||
		die "tar is not available"

	check_command_link deja

	local version
	version="$(
		curl -fsSL https://api.github.com/repos/Giammarco-Ferranti/deja/releases/latest |
			python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"].lstrip("v"))'
	)"

	asset="deja_${version}_linux_${arch}.tar.gz"
	base_url="https://github.com/Giammarco-Ferranti/deja/releases/download/v${version}"

	WORK_DIR="$(mktemp -d "$OPT_DIR/.deja-install.XXXXXX")"

	curl -fL "$base_url/$asset" -o "$WORK_DIR/deja.tar.gz"
	curl -fsSL "$base_url/checksums.txt" -o "$WORK_DIR/checksums.txt"

	checksum="$(awk -v name="$asset" '$2 == name {print $1}' "$WORK_DIR/checksums.txt")"

	[[ "$checksum" =~ ^[a-fA-F0-9]{64}$ ]] ||
		die "SHA256 checksum not found for $asset"

	printf '%s  %s\n' "$checksum" "$WORK_DIR/deja.tar.gz" |
		sha256sum -c - ||
		die "Deja checksum verification failed"

	mkdir -p "$WORK_DIR/new"
	tar -xzf "$WORK_DIR/deja.tar.gz" -C "$WORK_DIR/new"

	[[ -x "$WORK_DIR/new/deja" ]] ||
		die "Deja binary not found in archive"

	"$WORK_DIR/new/deja" --version >/dev/null ||
		die "Deja binary verification failed"

	replace_install "$WORK_DIR/new" "$OPT_DIR/deja"

	link_command "$OPT_DIR/deja/deja" deja

	log "Deja installed: $("$OPT_DIR/deja/deja" --version)"

	rm -rf -- "$WORK_DIR"
	WORK_DIR=""
}

install_tree_sitter() {
	log "Installing Tree-sitter"

	local arch asset digest url version
	case "$(uname -m)" in
	x86_64) arch="x64" ;;
	aarch64) arch="arm64" ;;
	*) die "Unsupported architecture for Tree-sitter: $(uname -m)" ;;
	esac

	command -v python3 >/dev/null 2>&1 ||
		die "python3 is not available"

	command -v sha256sum >/dev/null 2>&1 ||
		die "sha256sum is not available"

	command -v unzip >/dev/null 2>&1 ||
		die "unzip is not available"

	check_command_link tree-sitter

	local release
	release="$(
		curl -fsSL https://api.github.com/repos/tree-sitter/tree-sitter/releases/latest
	)" || die "Failed to retrieve Tree-sitter release"

	version="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])' <<<"$release")"
	asset="tree-sitter-cli-linux-${arch}.zip"

	digest="$(
		python3 -c '
import json, sys
data = json.load(sys.stdin)
name = sys.argv[1]
for asset in data["assets"]:
    if asset["name"] == name:
        print(asset.get("digest") or "")
        break
' "$asset" <<<"$release"
	)"

	[[ "$digest" =~ ^sha256:[a-fA-F0-9]{64}$ ]] ||
		die "SHA256 digest not found for $asset"

	digest="${digest#sha256:}"
	url="https://github.com/tree-sitter/tree-sitter/releases/download/${version}/${asset}"

	WORK_DIR="$(mktemp -d "$OPT_DIR/.tree-sitter-install.XXXXXX")"

	curl -fL "$url" -o "$WORK_DIR/tree-sitter.zip"

	printf '%s  %s\n' "$digest" "$WORK_DIR/tree-sitter.zip" |
		sha256sum -c - ||
		die "Tree-sitter checksum verification failed"

	mkdir -p "$WORK_DIR/new"
	unzip -q "$WORK_DIR/tree-sitter.zip" -d "$WORK_DIR/new"

	[[ -x "$WORK_DIR/new/tree-sitter" ]] ||
		die "Tree-sitter binary not found in archive"

	"$WORK_DIR/new/tree-sitter" --version >/dev/null ||
		die "Tree-sitter binary verification failed"

	replace_install "$WORK_DIR/new" "$OPT_DIR/tree-sitter"

	link_command "$OPT_DIR/tree-sitter/tree-sitter" tree-sitter

	log "Tree-sitter installed: $("$OPT_DIR/tree-sitter/tree-sitter" --version)"

	rm -rf -- "$WORK_DIR"
	WORK_DIR=""
}

install_kitty() {
	log "Installing Kitty"

	check_command_link kitty
	check_command_link kitten

	WORK_DIR="$(mktemp -d "$OPT_DIR/.kitty-install.XXXXXX")"

	log "Downloading official Kitty installer"

	curl -fL \
		https://sw.kovidgoyal.net/kitty/installer.sh \
		-o "$WORK_DIR/installer.sh"

	log "Running official Kitty installer"

	sh "$WORK_DIR/installer.sh" \
		"dest=$WORK_DIR/stage" \
		launch=n

	local staged="$WORK_DIR/stage/kitty.app"

	[[ -x "$staged/bin/kitty" ]] ||
		die "Kitty binary not found in installation"

	[[ -x "$staged/bin/kitten" ]] ||
		die "Kitten binary not found in installation"

	"$staged/bin/kitty" --version >/dev/null ||
		die "Kitty binary verification failed"

	replace_install "$staged" "$OPT_DIR/kitty"

	link_command "$OPT_DIR/kitty/bin/kitty" kitty
	link_command "$OPT_DIR/kitty/bin/kitten" kitten

	log "Kitty installed: $("$OPT_DIR/kitty/bin/kitty" --version)"

	rm -rf -- "$WORK_DIR"
	WORK_DIR=""
}


install_zsh_patina() {
	log "Installing zsh-patina"

	local target release_info asset_url digest
	case "$(uname -m)" in
	x86_64) target="x86_64-unknown-linux-gnu" ;;
	aarch64) target="aarch64-unknown-linux-gnu" ;;
	*) die "Unsupported architecture for zsh-patina: $(uname -m)" ;;
	esac

	command -v python3 >/dev/null 2>&1 ||
		die "python3 is not available"
	command -v tar >/dev/null 2>&1 ||
		die "tar is not available"
	command -v sha256sum >/dev/null 2>&1 ||
		die "sha256sum is not available"

	check_command_link zsh-patina

	WORK_DIR="$(mktemp -d "$OPT_DIR/.zsh-patina-install.XXXXXX")"

	curl -fsSL \
		https://api.github.com/repos/michel-kraemer/zsh-patina/releases/latest \
		-o "$WORK_DIR/release.json"

	release_info="$(
		python3 - "$target" "$WORK_DIR/release.json" <<'PY_RELEASE'
import json
import sys

target, path = sys.argv[1:]
with open(path, encoding="utf-8") as f:
    release = json.load(f)

suffix = f"-{target}.tar.gz"
matches = [
    asset for asset in release.get("assets", [])
    if asset["name"].startswith("zsh-patina-v")
    and asset["name"].endswith(suffix)
]

if len(matches) != 1:
    raise SystemExit(
        f"Expected one Linux asset for {target}, found {len(matches)}"
    )

asset = matches[0]
digest = asset.get("digest") or ""

if not digest.startswith("sha256:"):
    raise SystemExit(f"SHA256 digest unavailable for {asset['name']}")

print(asset["browser_download_url"])
print(digest)
PY_RELEASE
	)" || die "Failed to identify zsh-patina release asset"

	mapfile -t release_fields <<<"$release_info"
	((${#release_fields[@]} == 2)) ||
		die "Invalid zsh-patina release metadata"

	asset_url="${release_fields[0]}"
	digest="${release_fields[1]}"

	[[ "$digest" =~ ^sha256:[a-fA-F0-9]{64}$ ]] ||
		die "Invalid SHA256 digest for zsh-patina"

	curl -fL "$asset_url" -o "$WORK_DIR/zsh-patina.tar.gz"

	printf '%s  %s\n' "${digest#sha256:}" "$WORK_DIR/zsh-patina.tar.gz" |
		sha256sum -c - ||
		die "zsh-patina checksum verification failed"

	mkdir -p "$WORK_DIR/new"

	tar -xzf "$WORK_DIR/zsh-patina.tar.gz" \
		--strip-components=1 \
		-C "$WORK_DIR/new"

	[[ -x "$WORK_DIR/new/zsh-patina" ]] ||
		die "zsh-patina binary not found in archive"

	"$WORK_DIR/new/zsh-patina" activate >/dev/null ||
		die "zsh-patina binary verification failed"

	replace_install "$WORK_DIR/new" "$OPT_DIR/zsh-patina"

	link_command "$OPT_DIR/zsh-patina/zsh-patina" zsh-patina

	log "zsh-patina installed: $("$OPT_DIR/zsh-patina/zsh-patina" --version 2>&1 | head -1)"

	rm -rf -- "$WORK_DIR"
	WORK_DIR=""
}

install_imagemagick() {
	log "Installing ImageMagick"

	local arch asset digest url version release
	case "$(uname -m)" in
	x86_64) arch="x86_64" ;;
	*) die "Unsupported architecture for ImageMagick AppImage: $(uname -m)" ;;
	esac

	command -v python3 >/dev/null 2>&1 ||
		die "python3 is not available"

	command -v sha256sum >/dev/null 2>&1 ||
		die "sha256sum is not available"

	check_command_link magick

	release="$(
		curl -fsSL https://api.github.com/repos/ImageMagick/ImageMagick/releases/latest
	)" || die "Failed to retrieve ImageMagick release"

	version="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])' <<<"$release")"
	asset="ImageMagick-${version}-${arch}.AppImage"

	digest="$(
		python3 -c '
import json, sys
data = json.load(sys.stdin)
name = sys.argv[1]
for asset in data["assets"]:
    if asset["name"] == name:
        print(asset.get("digest") or "")
        break
' "$asset" <<<"$release"
	)"

	[[ "$digest" =~ ^sha256:[a-fA-F0-9]{64}$ ]] ||
		die "SHA256 digest not found for $asset"

	digest="${digest#sha256:}"
	url="https://github.com/ImageMagick/ImageMagick/releases/download/${version}/${asset}"

	WORK_DIR="$(mktemp -d "$OPT_DIR/.imagemagick-install.XXXXXX")"

	curl -fL "$url" -o "$WORK_DIR/ImageMagick.AppImage"

	printf '%s  %s\n' "$digest" "$WORK_DIR/ImageMagick.AppImage" |
		sha256sum -c - ||
		die "ImageMagick checksum verification failed"

	chmod 755 "$WORK_DIR/ImageMagick.AppImage"

	"$WORK_DIR/ImageMagick.AppImage" --version >/dev/null ||
		die "ImageMagick AppImage verification failed"

	local target="$OPT_DIR/imagemagick/ImageMagick.AppImage"
	install -d "$OPT_DIR/imagemagick"

	replace_install "$WORK_DIR/ImageMagick.AppImage" "$target"

	link_command "$target" magick

	log "ImageMagick installed: $("$target" --version | head -1)"

	rm -rf -- "$WORK_DIR"
	WORK_DIR=""
}


install_managed_packages() {
	[[ -f "$PACKAGE_LIST" ]] ||
		die "Missing $PACKAGE_LIST"

	log "Installing managed packages from packages.txt"

	awk -F '\t' '
		/^[[:space:]]*(#|$)/ { next }
		NF != 5 {
			printf "Invalid packages.txt format at line %d: expected 5 columns, got %d\n", NR, NF > "/dev/stderr"
			failed = 1
			next
		}
		{
			for (i = 1; i <= 5; i++) {
				if ($i == "") {
					printf "Empty field in packages.txt at line %d, column %d\n", NR, i > "/dev/stderr"
					failed = 1
				}
			}
		}
		END { exit failed }
	' "$PACKAGE_LIST" ||
		die "Invalid packages.txt"

	local name version method package_source location

	while IFS=$'\t' read -r name version method package_source location ||
		[[ -n "$name$version$method$package_source$location" ]]; do
		[[ "$name" =~ ^[[:space:]]*(#|$) ]] && continue

		case "$name:$method" in
		fzf:github-release) install_fzf ;;
		neovim:github-release) install_neovim ;;
		eza:github-release) install_eza ;;
		dprint:github-release) install_dprint ;;
		deja:github-release) install_deja ;;
		tree-sitter:github-release) install_tree_sitter ;;
		kitty:official-installer) install_kitty ;;
		zsh-patina:github-release) install_zsh_patina ;;
		imagemagick:appimage) install_imagemagick ;;
		chezmoi:bootstrap)
			log "Skipping bootstrap package: $name"
			continue
			;;
		*)
			die "Unknown package or mismatched installation method: $name ($method)"
			;;
		esac
	done < "$PACKAGE_LIST"
}

usage() {
	cat <<'EOF'
Usage: bash install.sh [OPTION]

Options:
  --fzf          Install or update fzf
  --neovim       Install or update Neovim
  --eza          Install or update eza
  --dprint       Install or update dprint
  --deja         Install or update Deja
  --tree-sitter  Install or update Tree-sitter
  --kitty        Install or update Kitty
  --zsh-patina   Install or update zsh-patina
  --imagemagick  Install or update ImageMagick
  --base         Install APT and pipx packages
  --all          Install everything
  --help         Show this help
EOF
}

main() {
	if (($# > 1)); then
		die "Only one option is allowed. Use --help."
	fi

	case "${1:---help}" in
	--fzf)
		check_common
		install_fzf
		;;
	--neovim)
		check_common
		install_neovim
		;;
	--eza)
		check_common
		install_eza
		;;
	--dprint)
		check_common
		install_dprint
		;;
	--deja)
		check_common
		install_deja
		;;
	--tree-sitter)
		check_common
		install_tree_sitter
		;;
	--kitty)
		check_common
		install_kitty
		;;
	--zsh-patina)
		check_common
		install_zsh_patina
		;;
	--imagemagick)
		check_common
		install_imagemagick
		;;
	--base)
		check_base
		install_apt
		install_python
		;;
	--all)
		check_base
		[[ -f "$PACKAGE_LIST" ]] ||
			die "Missing $PACKAGE_LIST"

		install_apt

		check_common

		for cmd in python3 pipx tar unzip sha256sum; do
			command -v "$cmd" >/dev/null 2>&1 ||
				die "$cmd is not available"
		done

		install_python

		install_managed_packages

		log "Full installation completed"
		;;
	--help | -h)
		usage
		;;
	*)
		die "Unknown option: $1. Use --help."
		;;
	esac
}

main "$@"
