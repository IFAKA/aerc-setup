# aerc Setup

> One-liner to install aerc email TUI

Terminal email client with Vim keybindings and automatic Gmail setup.

## Install

```bash
curl -sSL https://github.com/IFAKA/aerc-setup/raw/master/remote-install.sh | bash
```

This installs aerc and guides you through email setup.

## Uninstall

```bash
curl -sSL https://github.com/IFAKA/aerc-setup/raw/master/remote-uninstall.sh | bash
```

Backs up your config and removes everything cleanly.

## Usage

```bash
aerc                    # Launch aerc TUI
```

### Vim Keybindings

**Navigation:**
- `j/k` - Move up/down in message list
- `h/l` - Switch between panels
- `gg` - Go to first message
- `G` - Go to last message
- `/` - Search
- `n/N` - Next/previous search result

**Actions:**
- `Enter` - Open message
- `c` - Compose new message
- `r` - Reply
- `a` - Reply all
- `f` - Forward
- `d` - Delete
- `!` - Flag/unflag

**Tabs & Windows:**
- `gt/gT` - Next/previous tab
- `:` - Command mode (Ex mode like Vim)
- `:q` - Quit

**Composer:**
- Uses your `$EDITOR` (Vim if set)
- Write message, save & quit
- `:send` to send the email

## Gmail Setup (Important!)

Gmail requires an App Password (not your regular password):

1. **Enable 2-Step Verification** at https://myaccount.google.com/security
2. **Create App Password** at https://myaccount.google.com/apppasswords
3. **Select "Mail"** as the app
4. **Copy the 16-character password** (looks like: `abcd efgh ijkl mnop`)
5. **Use this password** when the installer asks for it

## Other Providers

- **Outlook/Hotmail**: Use your regular password
- **Other IMAP/SMTP**: Works with any standard email provider

## Configuration

Your config lives at:
- **macOS**: `~/Library/Preferences/aerc/`
- **Linux**: `~/.config/aerc/`

Main files:
- `accounts.conf` - Email account settings
- `aerc.conf` - General settings
- `binds.conf` - Keybindings (customize Vim keys)

## Features

- **Full-screen TUI** - Interactive email browsing
- **Vim keybindings** - Navigate like a pro
- **Multi-account** - Manage multiple email accounts
- **HTML rendering** - View HTML emails in terminal
- **Thread support** - Email threading
- **Compose while browsing** - tmux-style split view
- **Fast & efficient** - Asynchronous IMAP
- **Highly customizable** - Extensive configuration options

## Advanced Usage

### Search emails
```
/from:github
```

### Filter by folder
Press `h` to see folder list, navigate with `j/k`, press `Enter`

### Compose with custom headers
```
:compose
```

### Run shell commands
```
:term
```

### Custom keybindings
Edit `~/.config/aerc/binds.conf` to customize

## Requirements

- macOS or Linux
- Internet connection
- Homebrew (macOS) or package manager (Linux)
- Optional: Vim/Neovim for composing emails

## Resources

- [aerc Official Site](https://aerc-mail.org)
- [aerc Documentation](https://man.sr.ht/~rjarry/aerc/)
- [aerc Source Code](https://git.sr.ht/~rjarry/aerc)

## License

MIT

---

**Email with Vim movements** ⚡

---

## Support

If this project is useful to you, you can support my work:

[![Support me on Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/zfaka)
