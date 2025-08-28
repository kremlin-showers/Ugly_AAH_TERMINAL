
#!/bin/bash

# Exit on any error
set -e

echo "🛠️ Updating package lists..."
sudo apt update

echo "📦 Installing zsh, eza, neovim, zoxide, and Cascadia Code Nerd Font..."
sudo apt install -y zsh eza neovim zoxide fonts-cascadia-code dconf-cli git curl

echo "🔁 Setting zsh as the default shell for user: $USER"
chsh -s "$(which zsh)"

echo "🗑️ Creating ~/Trash directory..."
mkdir -p "$HOME/Trash"

echo "🎨 Setting GNOME Terminal font to 'Cascadia Code 12'..."
PROFILE_ID=$(gsettings get org.gnome.Terminal.ProfilesList list | awk -F"'" '{print $2}')

if [ -n "$PROFILE_ID" ]; then
    PROFILE_PATH="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$PROFILE_ID/"
    gsettings set "$PROFILE_PATH" font 'Cascadia Code 12'
    echo "✅ Font set for profile ID: $PROFILE_ID"

    echo "🌈 Installing and applying Catppuccin theme..."
    git clone https://github.com/catppuccin/gnome-terminal.git /tmp/catppuccin-gnome-terminal
    /tmp/catppuccin-gnome-terminal/install.sh --profile "$PROFILE_ID" --scheme mocha

    echo "🔲 Setting terminal transparency to 80%..."
    gsettings set "$PROFILE_PATH" use-transparent-background true
    gsettings set "$PROFILE_PATH" background-transparency-percent 20

else
    echo "⚠️ Could not determine GNOME Terminal profile ID. Skipping font, theme, and transparency settings."
fi

echo "📄 Installing your custom .zshrc file..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSHRC_SOURCE="$SCRIPT_DIR/zshrc_copy"
ZSHRC_DEST="$HOME/.zshrc"

if [ -f "$ZSHRC_DEST" ]; then
    BACKUP="$ZSHRC_DEST.backup-$(date +%Y%m%d-%H%M%S)"
    echo "🗂️ Backing up existing .zshrc to $BACKUP"
    cp "$ZSHRC_DEST" "$BACKUP"
fi

cp "$ZSHRC_SOURCE" "$ZSHRC_DEST"
echo "✅ Copied custom zshrc to ~/.zshrc"

echo "🚀 Setup complete! Please log out and log back in to start using zsh."

