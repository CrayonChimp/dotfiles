# Development Environment

## Restore on a New Computer

### 1. Prepare the System

Install Git and curl:

```bash
sudo apt update
sudo apt install git curl
```

Ensure GitHub SSH access is configured.

### 2. Clone the Repository

```bash
mkdir -p ~/Documents

git clone git@github.com:CrayonChimp/dotfiles.git \
	~/Documents/dotfiles
```

### 3. Install chezmoi

Install chezmoi:

```bash
sh -c "$(curl -fsLS get.chezmoi.io)"
```

Configure the repository as the chezmoi source directory:

```bash
mkdir -p ~/.config/chezmoi

cat >~/.config/chezmoi/chezmoi.toml <<EOF
sourceDir = "$HOME/Documents/dotfiles"
EOF
```

### 4. Install Software

Use the software lists and installation script in `packages/`:

- `apt-packages.txt`: install APT packages.
- `python-packages.txt`: install Python CLI tools with pipx.
- `packages.txt`: install standalone applications using `install.sh`.

Check the installation script options:

```bash
bash ~/Documents/dotfiles/packages/install.sh --help
```

Install the software listed in each manifest.

### 5. Restore Configuration

Review the configuration changes:

```bash
chezmoi status
chezmoi diff
```

Apply the configurations:

```bash
chezmoi apply
```

### 6. Verify

Check that the installed applications work and their configurations load correctly.

```bash
chezmoi status
git -C ~/Documents/dotfiles status --short
```

Verify the main applications and command-line tools as needed.
