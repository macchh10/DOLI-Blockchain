# Running a DOLI Mainnet Node on macOS

This guide is written for people running a node on a Mac Mini (or any Mac) who
aren't developers. No prior experience with the terminal is assumed — every
command is written out in full.

---

## What This Does

macOS has a built-in service manager called **launchd**. You give it a small
configuration file (called a **plist**) and it handles everything: starting your
node when you log in, restarting it if it crashes, and keeping it running in the
background without any windows open.

This is exactly what you want for a node you're leaving on 24/7.

---

## Before You Start

Make sure you have:

- `doli-node` installed on your Mac (the node binary)
- A funded wallet set up for mainnet
- A terminal app open (press `Cmd + Space`, type **Terminal**, press Enter)

To find where `doli-node` is installed, run this in Terminal:

```
which doli-node
```

You'll see something like `/usr/local/bin/doli-node` (Intel Mac) or
`/opt/homebrew/bin/doli-node` (Apple Silicon — M1, M2, M3, M4).
Make a note of this path — you'll need it in Step 2.

---

## Step 1 — Find Your Username

In Terminal, type:

```
whoami
```

It will print your username, like `alice` or `macmini`. Write it down — you'll
replace `YOUR_USERNAME` with it in the next step.

---

## Step 2 — Edit the Plist File

Open `network.doli.mainnet.plist` in a text editor.

Find the two lines that say:

```
/Users/YOUR_USERNAME/Library/Logs/doli/mainnet.log
```

Replace `YOUR_USERNAME` with the username you found in Step 1. For example, if
your username is `alice`, those lines should read:

```
/Users/alice/Library/Logs/doli/mainnet.log
```

Also check the first `<string>` inside `ProgramArguments`:

```xml
<string>/usr/local/bin/doli-node</string>
```

If `which doli-node` showed a different path (like `/opt/homebrew/bin/doli-node`),
update this line to match.

Save the file when done.

---

## Step 3 — Create the Log Folder

The log folder doesn't exist yet — create it so the node has somewhere to write:

```
mkdir -p ~/Library/Logs/doli
```

---

## Step 4 — Place the Plist File

Copy the plist file to the right folder. macOS always looks for LaunchAgent
files in `~/Library/LaunchAgents/`.

```
cp /path/to/network.doli.mainnet.plist ~/Library/LaunchAgents/network.doli.mainnet.plist
```

Replace `/path/to/` with wherever you saved the file. If it's on your Desktop:

```
cp ~/Desktop/network.doli.mainnet.plist ~/Library/LaunchAgents/network.doli.mainnet.plist
```

---

## Step 5 — Load the Service

Tell macOS to register the plist and start the node:

```
launchctl load ~/Library/LaunchAgents/network.doli.mainnet.plist
```

That's it. Your node is now running and will start automatically every time you
log in.

---

## Step 6 — Check That It's Running

```
launchctl list | grep network.doli.mainnet
```

You should see a line starting with a number (the process ID) — that means it's
running. If the first column shows a `-`, the process isn't running yet (give it
a few seconds and try again).

To watch the live log output:

```
tail -f ~/Library/Logs/doli/mainnet.log
```

Press `Ctrl + C` to stop watching the log.

---

## Common Commands

| What you want to do | Command |
|---|---|
| Stop the node | `launchctl stop network.doli.mainnet` |
| Start it again manually | `launchctl start network.doli.mainnet` |
| Unload the service entirely | `launchctl unload ~/Library/LaunchAgents/network.doli.mainnet.plist` |
| Reload after editing the plist | `launchctl unload ~/Library/LaunchAgents/network.doli.mainnet.plist` then `launchctl load ~/Library/LaunchAgents/network.doli.mainnet.plist` |
| View the log | `tail -f ~/Library/Logs/doli/mainnet.log` |

---

## macOS Energy Settings

For a node that needs to run around the clock, you also need to adjust your
Mac's power settings. Otherwise macOS might go to sleep or slow down, which
will drop your node off the network.

Go to **System Settings → Energy** (on older macOS: System Preferences → Energy Saver).

### 1. Prevent automatic sleeping when the display is off

Turn this **ON**.

Normally, when your Mac's screen goes dark (or if you close a lid), macOS
suspends most background activity to save power. That includes your node. With
this setting on, the Mac keeps running even with the display off — important if
you're running headless (no monitor) or you walk away and the screen goes dark.

### 2. Wake for network access

Turn this **ON**.

If the Mac does go to sleep for any reason, this lets it wake itself up when
it detects network activity. It's a safety net that can bring the machine back
online without you physically pressing a button.

### 3. Start up automatically after a power failure

Turn this **ON**.

If the power goes out while you're away — even for a second — your Mac Mini
will reboot on its own when power comes back. And because your LaunchAgent is
set up with `RunAtLoad: true`, macOS will automatically restart your node as
soon as you're logged in. Without this setting, a brief power blip at 3am means
your node is down until you manually turn the machine back on.

> **Tip:** If you pair this with automatic login (System Settings → Users & Groups
> → your user → enable automatic login), the Mac will boot, log itself in, and
> bring your node back up completely hands-free after a power failure.

---

## Troubleshooting

**The node isn't starting at all**

Check the log file for errors:
```
cat ~/Library/Logs/doli/mainnet.log
```

Make sure the path to `doli-node` in your plist is correct:
```
which doli-node
```

**I get "No such file or directory" when loading the plist**

Make sure you placed the file in `~/Library/LaunchAgents/` (not your Desktop or
Downloads). The filename must be exactly `network.doli.mainnet.plist`.

**The node keeps restarting over and over**

Your node is crashing on startup. Check the log:
```
tail -n 50 ~/Library/Logs/doli/mainnet.log
```

Common causes: wallet not set up, wrong network flags, or the binary path is
wrong in the plist.

**I edited the plist but nothing changed**

You need to unload and reload it after any edit:
```
launchctl unload ~/Library/LaunchAgents/network.doli.mainnet.plist
launchctl load ~/Library/LaunchAgents/network.doli.mainnet.plist
```

---

## File Locations Reference

| File | Path |
|---|---|
| Plist (the config file) | `~/Library/LaunchAgents/network.doli.mainnet.plist` |
| Log file | `~/Library/Logs/doli/mainnet.log` |
| Node binary | `/usr/local/bin/doli-node` (Intel) or `/opt/homebrew/bin/doli-node` (Apple Silicon) |
