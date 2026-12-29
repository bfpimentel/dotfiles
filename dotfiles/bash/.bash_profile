export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export TMUXDIR="$XDG_CONFIG_HOME/tmux"
export VISUAL="nvim"
export EDITOR="$VISUAL"
export MANPAGER="nvim +Man!"

export ANDROID_HOME="$HOME/.nix-profile/libexec/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export ANDROID_NDK_HOME="$ANDROID_HOME/ndk/27.1.12297006"
export NDK_HOME="$ANDROID_NDK_HOME"

_dotfiles_bash_path=(
    "$ANDROID_HOME/cmdline-tools/latest/bin"
    "$ANDROID_HOME/platform-tools"
)

if [[ "$OSTYPE" == darwin* ]]; then
    export DOCKER_HOST="unix:///tmp/podman/podman-machine-default-api.sock"
    export PI_CODING_AGENT_DIR="$XDG_CONFIG_HOME/pi/agent"
    export CLAUDE_CONFIG_DIR="$XDG_CONFIG_HOME/claude"
    export CHROME_EXECUTABLE="$HOME/Applications/Home Manager Apps/Helium.app/Contents/MacOS/Helium"

    _dotfiles_bash_path+=("$HOME/.lmstudio/bin")
fi

_dotfiles_bash_path+=("/etc/profiles/per-user/$USER/bin" "$HOME/.local/bin" "$HOME/.nix-profile/bin")
IFS=: read -r -a _dotfiles_bash_old_path <<< "$PATH"
_dotfiles_bash_new_path=""
for _dotfiles_bash_dir in "${_dotfiles_bash_path[@]}" "${_dotfiles_bash_old_path[@]}"; do
    [[ -n $_dotfiles_bash_dir && :$_dotfiles_bash_new_path: != *":$_dotfiles_bash_dir:"* ]] || continue
    _dotfiles_bash_new_path="${_dotfiles_bash_new_path:+$_dotfiles_bash_new_path:}$_dotfiles_bash_dir"
done
export PATH="$_dotfiles_bash_new_path"
unset _dotfiles_bash_path _dotfiles_bash_old_path _dotfiles_bash_new_path _dotfiles_bash_dir

if _dotfiles_bash_java=$(type -P java) && _dotfiles_bash_java=$(realpath "$_dotfiles_bash_java" 2>/dev/null); then
    _dotfiles_bash_java=${_dotfiles_bash_java%/*}
    export JAVA_HOME="${_dotfiles_bash_java%/*}"
fi
unset _dotfiles_bash_java
