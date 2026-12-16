{ pkgs, ... }:
let
  gitlazy = pkgs.writeShellScriptBin "gitlazy" ''
    set -e

    if [ $# -eq 0 ]; then
      cat <<EOF
      usage:  gitlazy [log message]

      This script pulls the latest source, adds all files, commits, and pushes
      back to the current branch.
    EOF
      exit 1
    fi

    branch="$(git rev-parse --abbrev-ref HEAD)"

    echo "Pulling latest changes from the remote repository..."
    git pull origin "$branch"

    echo "Adding all changes..."
    git add -A

    echo "Committing changes..."
    git commit -m "$*"

    echo "Pushing changes to the remote repository..."
    git push origin "$branch"

    echo "All done!"
  '';

  pathadd = pkgs.writeShellScriptBin "pathadd" ''
    print_usage() {
      cat <<EOF
    Usage: pathadd [options] <directory>

    This script safely adds a directory to your PATH.

    Options:
      -f, --front    Add the directory to the front of the PATH
      -s, --save     Save the change to your .zshrc file
      -h, --help     Show this help message
    EOF
    }

    POSITION="end"
    SAVE_TO_ZSHRC="no"

    while [ $# -gt 0 ]; do
      case $1 in
        -f|--front)
          POSITION="front"
          shift
          ;;
        -s|--save)
          SAVE_TO_ZSHRC="yes"
          shift
          ;;
        -h|--help)
          print_usage
          exit 0
          ;;
        -*)
          echo "Unknown option: $1"
          print_usage
          exit 1
          ;;
        *)
          DIRECTORY=$1
          shift
          ;;
      esac
    done

    if [ -z "$DIRECTORY" ]; then
      echo "Error: No directory specified."
      print_usage
      exit 1
    fi

    if [ ! -d "$DIRECTORY" ]; then
      echo "Error: Directory '$DIRECTORY' does not exist."
      exit 1
    fi

    case ":$PATH:" in
      *":$DIRECTORY:"*)
        echo "Directory '$DIRECTORY' is already in the PATH."
        ;;
      *)
        if [ "$POSITION" = "front" ]; then
          PATH="$DIRECTORY:$PATH"
        else
          PATH="$PATH:$DIRECTORY"
        fi
        export PATH
        echo "Directory '$DIRECTORY' added to PATH."
        ;;
    esac

    if [ "$SAVE_TO_ZSHRC" = "yes" ]; then
      echo "Note: ~/.zshrc is managed by Home Manager; add '$DIRECTORY' to home.sessionPath in modules/shell.nix."
    fi
  '';

  start_openvpn = pkgs.writeShellScriptBin "start_openvpn" ''
    CONFIG_FILE="''${OPENVPN_CONFIG:-$HOME/vpn/config.ovpn}"
    ENCRYPTED_CREDENTIALS="$HOME/vpn/credentials.txt.gpg"
    DECRYPTED_CREDENTIALS="$HOME/vpn/credentials.txt"
    LOG_FILE="$HOME/vpn/openvpn.log"
    PID_FILE="$HOME/vpn/openvpn.pid"

    if [ ! -f "$CONFIG_FILE" ]; then
      echo "OpenVPN configuration file not found: $CONFIG_FILE"
      exit 1
    fi

    if [ ! -f "$ENCRYPTED_CREDENTIALS" ]; then
      echo "Encrypted credentials file not found: $ENCRYPTED_CREDENTIALS"
      exit 1
    fi

    mkdir -p "$(dirname "$LOG_FILE")"
    gpg -d "$ENCRYPTED_CREDENTIALS" > "$DECRYPTED_CREDENTIALS"

    sudo nohup sh -c "openvpn --config '$CONFIG_FILE' --auth-user-pass '$DECRYPTED_CREDENTIALS' > '$LOG_FILE' 2>&1 & echo \$! > '$PID_FILE'"

    if command -v shred >/dev/null 2>&1; then
      shred -u "$DECRYPTED_CREDENTIALS"
    else
      rm -f "$DECRYPTED_CREDENTIALS"
    fi

    OPENVPN_PID=$(cat "$PID_FILE")
    echo "OpenVPN started in the background with PID $OPENVPN_PID"
    echo "Logging to $LOG_FILE"
  '';

  status_openvpn = pkgs.writeShellScriptBin "status_openvpn" ''
    LOG_FILE="$HOME/vpn/openvpn.log"
    PID_FILE="$HOME/vpn/openvpn.pid"

    if [ -f "$LOG_FILE" ] && grep -q "Initialization Sequence Completed" "$LOG_FILE"; then
      echo "OpenVPN log indicates a successful connection."
    else
      echo "OpenVPN log does not indicate a successful connection."
    fi

    if [ -f "$PID_FILE" ]; then
      OPENVPN_PID=$(cat "$PID_FILE")
      if ps -p "$OPENVPN_PID" > /dev/null 2>&1; then
        echo "OpenVPN is running with PID $OPENVPN_PID"
      else
        echo "OpenVPN is not running"
      fi
    else
      echo "PID file not found. OpenVPN might not be running."
    fi

    if command -v ip >/dev/null 2>&1; then
      if ip addr show tun0 > /dev/null 2>&1; then
        echo "tun0 interface is up."
      else
        echo "tun0 interface is not found."
      fi

      if ip route | grep -q "default via"; then
        echo "Routing table shows a default route via VPN."
      else
        echo "Routing table does not show a default route via VPN."
      fi
    fi
  '';

  stop_openvpn = pkgs.writeShellScriptBin "stop_openvpn" ''
    PID_FILE="$HOME/vpn/openvpn.pid"

    if [ ! -f "$PID_FILE" ]; then
      echo "PID file not found: $PID_FILE"
      exit 1
    fi

    OPENVPN_PID=$(cat "$PID_FILE")

    if ps -p "$OPENVPN_PID" > /dev/null 2>&1; then
      kill "$OPENVPN_PID"
      rm -f "$PID_FILE"
      echo "OpenVPN process with PID $OPENVPN_PID has been stopped."
    else
      echo "No running OpenVPN process found with PID $OPENVPN_PID."
      rm -f "$PID_FILE"
    fi
  '';

  tmux-smart-attach = pkgs.writeShellScriptBin "tmux-smart-attach" ''
    session="main"

    if ! tmux has-session -t "$session" 2>/dev/null; then
      tmux new-session -d -s "$session"
    fi

    tmux attach-session -t "$session"
  '';
in
{
  home.packages = [
    gitlazy
    pathadd
    start_openvpn
    status_openvpn
    stop_openvpn
    tmux-smart-attach
  ];
}
