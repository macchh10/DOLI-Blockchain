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

## Step 7 — Get Notified When Your Computer Restarts (Recommended)

By default, nothing tells you when your computer restarts — whether from a power
outage, an update, or any other reason. The steps below add a lightweight
notification that fires automatically whenever your Mac boots and you log back in.

You'll get a macOS notification on your Mac. If you set a topic in the script,
you'll also get a push alert on your phone via the free **ntfy** app.

### 7a — Copy the notification script

```
mkdir -p ~/Library/LaunchAgents
cp /path/to/doli-notify-startup.sh ~/Library/LaunchAgents/doli-notify-startup.sh
chmod +x ~/Library/LaunchAgents/doli-notify-startup.sh
```

Replace `/path/to/` with wherever you saved the file. If it's on your Desktop:

```
cp ~/Desktop/doli-notify-startup.sh ~/Library/LaunchAgents/doli-notify-startup.sh
chmod +x ~/Library/LaunchAgents/doli-notify-startup.sh
```

### 7b — (Optional) Enable phone notifications

If you want alerts on your phone:

1. Install the free **ntfy** app on your phone ([iOS](https://apps.apple.com/app/ntfy/id1625396347) / [Android](https://play.google.com/store/apps/details?id=io.heckel.ntfy)).
2. Open the app and subscribe to a topic — pick any name that's hard to guess,
   for example `my-doli-node-abc123`. Tap the **+** button and type your topic name.
3. Open `~/Library/LaunchAgents/doli-notify-startup.sh` in a text editor.
4. Find the line that says `NTFY_TOPIC=""` and add your topic name between the quotes:
   ```
   NTFY_TOPIC="my-doli-node-abc123"
   ```
5. Save the file.

### 7c — Copy and edit the notification plist

Open `network.doli.startup-notify.plist` in a text editor. Find the line that
says `YOUR_USERNAME` and replace it with your macOS username (same as Step 1).

Then copy it to the right folder:

```
cp /path/to/network.doli.startup-notify.plist ~/Library/LaunchAgents/network.doli.startup-notify.plist
```

### 7d — Load the notification service

```
launchctl load ~/Library/LaunchAgents/network.doli.startup-notify.plist
```

That's it. The next time your computer restarts and you log in, you'll receive a
notification letting you know the computer restarted and the node is coming back online.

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
will reboot on its own when power comes back. Without this setting, a brief
power blip at 3am means your node is down until you manually turn the machine
back on.

### 4. Enable automatic login

Go to **System Settings → Users & Groups** → click your user → turn on
**Automatic login**.

This is the most important setting for a 24/7 node. Here's why: when your Mac
restarts (power outage, update, anything), it boots to a login screen and sits
there — doing nothing — until someone types a password. Automatic login tells
macOS to skip that screen, log in on its own, and immediately load your
LaunchAgents (including your DOLI node and the startup notification).

Without automatic login:
- Your node stays offline until you physically sit down and log in.
- You won't receive any notifications because the notification script only runs
  after login.

With automatic login:
- Your Mac boots, logs itself in, starts the node, and sends you an alert —
  all without you touching anything.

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

**My node didn't restart automatically after a power outage**

There are two things to check:

1. **Did you load the LaunchAgent before the outage?**
   The `launchctl load` command is what registers the service with macOS. You
   only need to do this once — it persists across reboots. But if you never ran
   it (e.g. you only downloaded the files), there's nothing registered to restart.
   Run this to check:
   ```
   launchctl list | grep network.doli.mainnet
   ```
   If it returns nothing, the service was never loaded. Go back to Step 5.

2. **Is automatic login enabled?**
   LaunchAgents only run after a user logs in. If your Mac booted to a login
   screen and waited for you to type your password, the node was offline the
   entire time. Enable automatic login (see macOS Energy Settings, item 4 above)
   so the Mac logs in and restarts the node on its own.

**I'm not receiving phone notifications after a restart**

- Check that `NTFY_TOPIC` is set correctly in
  `~/Library/LaunchAgents/doli-notify-startup.sh` (no extra spaces or quotes
  around the value).
- Make sure you subscribed to the exact same topic name in the ntfy app.
- Confirm the notification plist is loaded:
  ```
  launchctl list | grep network.doli.startup-notify
  ```
  If it returns nothing, run Step 7d again.
- Notifications only fire if the system booted within the last 10 minutes.
  If you log in more than 10 minutes after booting, no notification is sent
  (to avoid false alerts from normal logins). You can raise the `BOOT_THRESHOLD`
  value in the script if needed.

---

## File Locations Reference

| File | Path |
|---|---|
| Node plist | `~/Library/LaunchAgents/network.doli.mainnet.plist` |
| Notification plist | `~/Library/LaunchAgents/network.doli.startup-notify.plist` |
| Notification script | `~/Library/LaunchAgents/doli-notify-startup.sh` |
| Log file | `~/Library/Logs/doli/mainnet.log` |
| Node binary | `/usr/local/bin/doli-node` (Intel) or `/opt/homebrew/bin/doli-node` (Apple Silicon) |
