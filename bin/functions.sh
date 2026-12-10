root="$(cd "${BASH_SOURCE[0]%/*}/.." && pwd)"

# Where VSCodium keeps its user settings on this platform.
if [[ "$(uname -s)" == "Darwin" ]]; then
	vscodium_dir="$HOME/Library/Application Support/VSCodium/User"
else
	vscodium_dir="$HOME/.config/VSCodium/User"
fi

# VSCodium keeps extensions in .vscode-oss, its dataFolderName, not .vscode.
vscodium_ext="$HOME/.vscode-oss/extensions"

# Where sops reads age identities from without being told: keys.txt here.
# On the Mac, shellrc sets XDG_CONFIG_HOME so that sops looks here too.
sops_age_dir="${XDG_CONFIG_HOME:-$HOME/.config}/sops/age"

# Where Files (Nautilus) looks for its Scripts menu on GNOME, and where Finder
# looks for Quick Actions on macOS.
nautilus_scripts="$HOME/.local/share/nautilus/scripts"
services_dir="$HOME/Library/Services"

# The keyring the brave-keyring package ships, and apt/ holds a copy of.
brave_keyring="brave-browser-archive-keyring.gpg"

#
# Prints a log message.
#
function log()
{
	if [[ -t 1 ]]; then
		echo -e "\x1b[1m\x1b[32m>>>\x1b[0m \x1b[1m$1\x1b[0m"
	else
		echo ">>> $1"
	fi
}

#
# Prints an error message.
#
function error()
{
	if [[ -t 2 ]]; then
		echo -e "\x1b[1m\x1b[31m!!!\x1b[0m \x1b[1m$1\x1b[0m" >&2
	else
		echo "!!! $1" >&2
	fi
}

#
# Prints an error message and exits.
#
function fail()
{
	error "$1"
	exit 1
}

#
# Checks that the script runs as root, for the tasks that change the system.
#
function check_root()
{
	[[ "$(id -u)" -eq 0 ]] && return

	error "Run it as root: sudo $0"
	return 1
}

#
# Prints the links that "task link" makes, one per line: the file in this
# repository, then the link in the home directory. The link comes last since
# it may have spaces in it.
#
function links()
{
	cat <<EOF
home/zshrc $HOME/.zshrc
home/zshenv $HOME/.zshenv
home/bashrc $HOME/.bashrc
home/gitconfig $HOME/.gitconfig
git/hooks $HOME/.config/git/hooks
home/ssh_config $HOME/.ssh/config
home/starship.toml $HOME/.config/starship.toml
vim/vimrc $HOME/.vimrc
vim/colors $HOME/.vim/colors
ghostty $HOME/.config/ghostty
vscodium/keybindings.json $vscodium_dir/keybindings.json
vscodium/extensions/darkerized-better-solarized $vscodium_ext/darkerized-better-solarized
vscodium/extensions/solarized-osaka-night $vscodium_ext/solarized-osaka-night
local/bin/theme $HOME/.local/bin/theme
local/bin/svg2png $HOME/.local/bin/svg2png
local/bin/ssh-sign-agent $HOME/.local/bin/ssh-sign-agent
local/bin/ssh-sign-forwarded $HOME/.local/bin/ssh-sign-forwarded
local/bin/zmx-portal $HOME/.local/bin/zmx-portal
claude/mods/where $HOME/.config/claude/mods/where
EOF
	if [[ "$(uname -s)" == "Darwin" ]]; then
		echo "local/bin/ssh-enclave $HOME/.local/bin/ssh-enclave"
		echo "local/bin/ssh-agent-launchd $HOME/.local/bin/ssh-agent-launchd"
	else
		echo "gnome/nautilus-scripts/svg2png $nautilus_scripts/Convert SVG to PNG"
	fi
}

#
# Prints the settings in gnome/settings, one per line: schema, key, then the
# value, which may have spaces in it. Comments and blank lines are left out.
#
function gnome_settings()
{
	grep -v '^[[:space:]]*\(#\|$\)' "$root/gnome/settings"
}


#
# Prints the extensions in vscodium/extensions.txt, one per line. Comments and
# blank lines are left out.
#
function codium_extensions()
{
	grep -v '^[[:space:]]*\(#\|$\)' "$root/vscodium/extensions.txt"
}

#
# Prints the extensions in vscodium/extensions.txt that VSCodium does not
# have. Extension ids are compared in lowercase, as VSCodium does.
#
function missing_codium_extensions()
{
	awk 'NR == FNR { have[tolower($0)]; next } !(tolower($0) in have)' \
	    <(codium --list-extensions 2>/dev/null) <(codium_extensions)
}
