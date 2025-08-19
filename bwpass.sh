#!/usr/bin/env bash
# Wrapper for Bitwarden CLI to behave like "pass"
# Dependencies: jq, fzf, pbcopy/xclip/wl-copy, sha256sum

# --- Clipboard helper ---
copy_clipboard() {
  if command -v pbcopy &>/dev/null; then
    pbcopy
  elif command -v xclip &>/dev/null; then
    xclip -selection clipboard
  elif command -v wl-copy &>/dev/null; then
    wl-copy
  else
    echo "No clipboard tool found (pbcopy/xclip/wl-copy)."
    exit 1
  fi
}

# --- Auto-clear clipboard like pass -c ---
copy_with_timeout() {
  local secret="$1"
  local timeout="${BW_CLIPBOARD_TIMEOUT:-45}"  # Use env variable, default 45s

  # Copy to clipboard
  echo -n "$secret" | copy_clipboard
  echo "Copied to clipboard. Will clear in $timeout seconds if unchanged..."

  # Save hash of copied secret
  local hash_before=$(echo -n "$secret" | sha256sum | awk '{print $1}')

  # Background job
  (
    sleep "$timeout"

    # Get current clipboard contents
    local current
    if command -v pbpaste &>/dev/null; then
      current=$(pbpaste)
    elif command -v xclip &>/dev/null; then
      current=$(xclip -o -selection clipboard)
    elif command -v wl-paste &>/dev/null; then
      current=$(wl-paste)
    fi

    local hash_now=$(echo -n "$current" | sha256sum | awk '{print $1}')

    if [ "$hash_before" = "$hash_now" ]; then
      # Clipboard still holds the secret → clear it
      echo -n "" | copy_clipboard
      echo "Clipboard cleared."
    fi
  ) &
}

# --- Ensure session is unlocked ---
if [ -z "$BW_SESSION" ]; then
  echo "Unlocking Bitwarden vault..."
  export BW_SESSION=$(bw unlock --raw)
fi

cmd=$1
name=$2

case "$cmd" in
  add)
    username=$3
    password=$4
    if [ -z "$username" ] || [ -z "$password" ]; then
      echo "Usage: bwpass add <name> <username> <password>"
      exit 1
    fi
    bw create item login \
      "{\"name\":\"$name\",\"login\":{\"username\":\"$username\",\"password\":\"$password\"}}" \
      --session "$BW_SESSION" >/dev/null
    echo "Added: $name"
    ;;

  show)
    bw get item "$name" --session "$BW_SESSION" \
      | jq -r '.login.username + " " + .login.password'
    ;;

  copy)
    password=$(bw get password "$name" --session "$BW_SESSION")
    copy_with_timeout "$password"
    ;;

  list)
    search_term=$2
    bw list items --search "$search_term" --session "$BW_SESSION" \
      | jq -r '.[].name'
    ;;

  find)
    # Step 1: Pick an entry
    selected=$(bw list items --session "$BW_SESSION" \
      | jq -r '.[].name' | fzf --prompt="Select entry: ")

    if [ -n "$selected" ]; then
      echo "Selected: $selected"
      item=$(bw get item "$selected" --session "$BW_SESSION")
      uname=$(echo "$item" | jq -r '.login.username // empty')
      passwd=$(echo "$item" | jq -r '.login.password // empty')
      totp=$(bw get totp "$selected" --session "$BW_SESSION" 2>/dev/null)

      # Step 2: Pick what to copy
      options="Username\nPassword"
      [ -n "$totp" ] && options="$options\nTOTP"

      choice=$(echo -e "$options" | fzf --prompt="Copy which field: ")

      case "$choice" in
        Username)
          copy_with_timeout "$uname"
          ;;
        Password)
          copy_with_timeout "$passwd"
          ;;
        TOTP)
          copy_with_timeout "$totp"
          ;;
        *)
          echo "No field selected."
          ;;
      esac
    else
      echo "No entry selected."
    fi
    ;;

  *)
    echo "Usage: bwpass {add|show|copy|list|find} <name/search>"
    exit 1
    ;;
esac
