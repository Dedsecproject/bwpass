
# `bwpass` – Bitwarden CLI Wrapper

`bwpass` is a lightweight wrapper around the [Bitwarden CLI (`bw`)](https://bitwarden.com/help/cli/) that makes managing secrets from the terminal feel like using `pass`. It adds features like fuzzy search, interactive selection, and auto-clearing the clipboard after a configurable timeout. Supports usernames, passwords, and TOTP codes.

---

## Features

- Add, show, copy, or search Bitwarden items from the terminal.  
- Interactive fuzzy finder (`fzf`) to select entries.  
- Copy **username, password, or TOTP** to clipboard.  
- **Clipboard auto-clear** after a configurable timeout (default 45s), only if unchanged.  
- Minimal dependencies, scriptable in Unix-like environments.  
- Configurable timeout via environment variable (`BW_CLIPBOARD_TIMEOUT`) or `.env` file.

---

## Requirements

- [Bitwarden CLI (`bw`)](https://bitwarden.com/help/cli/)  
- [jq](https://stedolan.github.io/jq/)  
- [fzf](https://github.com/junegunn/fzf)  
- Clipboard tool:  
  - macOS → `pbcopy`  
  - Linux → `xclip` or `wl-copy`  
- Optional: `sha256sum` (for clipboard auto-clear check)

---

## Installation

1. Clone the repository:

```bash
git clone https://github.com/your-username/bwpass.git
cd bwpass
```

2. Make the script executable:

```bash
chmod +x bwpass
```

3. Optionally move it to a directory in your `$PATH`:

```bash
sudo mv bwpass /usr/local/bin/
```

---

## Usage

```bash
bwpass add <name> <username> <password>   # Add a new credential
bwpass show <name>                        # Show username and password
bwpass copy <name>                        # Copy password to clipboard (auto-clear)
bwpass list <search-term>                 # List matching entries
bwpass find                               # Interactive selection, copy username/password/TOTP
```

**Example:**
```bash
bwpass find
# 1. Select entry via fzf
# 2. Select field (Username, Password, TOTP)
# 3. Selected field copied to clipboard and auto-cleared in 45s
```

---

## Clipboard Auto-Clear

Copied secrets are cleared after a configurable timeout (default **45 seconds**) **only if unchanged**.  
This prevents leaving sensitive data in the clipboard while preserving any new clipboard contents.

---

## Environment Variables & Configuration

`bwpass` can be customized via environment variables or a `.env` file.

### `.env` Example
Create a `.env` file based on the provided example:

```bash
cp bwpass.example.env .env
```

Edit `.env` to adjust the clipboard timeout:

```bash
BW_CLIPBOARD_TIMEOUT=60
```

### Using the `.env` File
Load environment variables before running `bwpass`:

```bash
source .env
bwpass find
```

### Supported Environment Variables

| Variable                | Description                                                                 | Default |
|-------------------------|-----------------------------------------------------------------------------|---------|
| `BW_SESSION`            | Use an existing unlocked Bitwarden session instead of unlocking each time.  | none    |
| `BW_CLIPBOARD_TIMEOUT`  | Time in seconds before clearing copied secrets from the clipboard.          | 45      |

> The clipboard auto-clear only removes the secret if it hasn’t been overwritten, preventing accidental clearing of new clipboard content.

---

## Contributing

Contributions and improvements are welcome! Submit pull requests or issues to help improve functionality or compatibility.
