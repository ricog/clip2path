# clip2path - Clipboard Image to File Path Converter

A solution for pasting screenshots directly into terminal applications.

## The Problem

Terminal emulators cannot receive raw image data from the clipboard - they only handle text. When you take a screenshot on Ubuntu, the screenshot tool puts raw image data (PNG/JPG bytes) in the clipboard:

- **GUI applications** can read raw image data directly from the clipboard
- **Terminal applications** can only paste text data
- This is why you normally have to save the screenshot, copy the file path, then paste into the terminal

When you copy a file in the file manager, it works because the file manager puts the **file path as text** in the clipboard.

## The Solution

This tool provides a workaround by:

1. **Intercepting Ctrl+Shift+V** in wezterm (or your custom paste key)
2. **Checking if clipboard contains an image** using `wl-paste` (Wayland) or `xclip` (X11)
3. **If yes**: Automatically saves the image to `/tmp/clipboard-images/` and pastes the file path
4. **If no**: Performs normal text paste

## Files

- `clip2path` - Main script that detects and saves clipboard images
- `cleanup-clipboard-images` - Optional cleanup script for old temporary files
- `wezterm/wezterm-config-snippet.lua` - WezTerm configuration snippet

## Installation

### 1. Clone Repo

```bash
git clone https://github.com/ricog/clip2path.git
cd clip2path
```

### 2. Dependencies

**For Wayland (Ubuntu 25.04 default):**
```bash
sudo apt install wl-clipboard
```

**For X11:**
```bash
sudo apt install xclip
```

### 3. Script Installation

The scripts should be in your PATH. For example, symlink them to `~/bin/`:

```bash
# Create ~/bin if it doesn't exist
mkdir -p ~/bin

# Create symlinks (adjust paths to where you cloned the repo)
ln -s ~/path/to/clip2path/clip2path ~/bin/clip2path
ln -s ~/path/to/clip2path/cleanup-clipboard-images ~/bin/cleanup-clipboard-images

# Make scripts executable
chmod +x ~/path/to/clip2path/clip2path
chmod +x ~/path/to/clip2path/cleanup-clipboard-images
```

Verify installation:
```bash
# Verify symlinks exist
ls -l ~/bin/clip2path
ls -l ~/bin/cleanup-clipboard-images

# Make sure ~/bin is in your PATH
echo $PATH | grep -q "$HOME/bin" || echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
```

### 4. Terminal Configuration (WezTerm example)

Add the configuration snippet from `wezterm/wezterm-config-snippet.lua` to your `~/.wezterm.lua` file.

The snippet should be added to your `config.keys` table. See the file for the exact code.

## Usage

1. **Take a screenshot** using your normal screenshot tool (it will be in your clipboard)
2. **Press Ctrl+Shift+V** in any terminal application
3. The file path will appear automatically!

The temporary files are saved to `/tmp/clipboard-images/` with timestamps like:
```
/tmp/clipboard-images/clipboard_20250129_143022_123456789.png
```

## Optional: Automatic Cleanup

To automatically delete clipboard images older than 1 day, add a cron job:

```bash
crontab -e
```

Add this line:
```
0 3 * * * /home/<your-user>/bin/cleanup-clipboard-images
```

This will run the cleanup script daily at 3 AM.

## How It Works

### clip2path Script

1. Detects your display server (Wayland or X11)
2. Checks if the clipboard contains image data
3. If yes:
   - Creates `/tmp/clipboard-images/` if needed
   - Saves the image with a timestamped filename
   - Outputs the file path to stdout
   - Exits with success (code 0)
4. If no:
   - Exits with failure (code 1)
   - WezTerm falls back to normal paste

### WezTerm Integration

The WezTerm configuration:
1. Intercepts Ctrl+Shift+V
2. Runs the `clip2path` script
3. If the script succeeds (found an image):
   - Sends the file path to the terminal
4. If the script fails (no image):
   - Performs normal text paste

## Troubleshooting

### Script doesn't work
```bash
# Test the script manually
~/bin/clip2path

# Check if clipboard tools are installed
command -v wl-paste   # For Wayland
command -v xclip      # For X11

# Check permissions
ls -l ~/bin/clip2path
```

### WezTerm not loading config
```bash
# Check for syntax errors
wezterm --config-file ~/.wezterm.lua &
```

### Images not pasting
1. Make sure you've restarted WezTerm (not normally necessary, but good practice)
2. Take a screenshot to put an image in clipboard
3. Check if the script works manually: `~/bin/clip2path`
4. Check WezTerm's debug overlay: Ctrl+Shift+L

## Credits

Based on solutions for Kitty terminal adapted for WezTerm.

### References
- [Claude Code Image Paste Issue #1361](https://github.com/anthropics/claude-code/issues/1361)
- [Quick Fix: Claude Code Image Paste in Linux Terminal](https://blog.shukebeta.com/2025/07/11/quick-fix-claude-code-image-paste-in-linux-terminal/)
- [WezTerm PasteFrom Documentation](https://wezterm.org/config/lua/keyassignment/PasteFrom.html)

## License

Free to use and modify.
