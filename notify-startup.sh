#!/bin/bash
# ─────────────────────────────────────────────────────────────────────────────
# DOLI Node Startup Notification
# ─────────────────────────────────────────────────────────────────────────────
# This script is called by launchd at login. If the system just booted within
# the last 10 minutes, it sends you a notification so you know the computer
# restarted (e.g. after a power outage) and the DOLI node is coming back online.
#
# macOS notifications appear on this Mac and on any linked Apple devices
# (iPhone, iPad) if you have Handoff / iCloud notifications enabled.
#
# OPTIONAL — phone push notifications via ntfy.sh:
#   1. Install the free ntfy app on your phone (iOS or Android).
#   2. Choose a unique topic name (like "my-doli-node-abc123") — anything works,
#      just make it hard to guess so only you get the alerts.
#   3. Subscribe to that topic in the ntfy app.
#   4. Set NTFY_TOPIC below to that same name.
#   ntfy.sh is free and requires no account.
# ─────────────────────────────────────────────────────────────────────────────

# ── Phone notification topic (leave blank to disable) ────────────────────────
# Example: NTFY_TOPIC="my-doli-node-abc123"
NTFY_TOPIC=""

# ── Boot threshold ────────────────────────────────────────────────────────────
# Send a notification only if the system booted within this many seconds.
# Default is 10 minutes (600). Raise it if your Mac takes longer to fully start.
BOOT_THRESHOLD=600

# ─────────────────────────────────────────────────────────────────────────────

HOSTNAME=$(hostname -s)
BOOT_TIME=$(sysctl -n kern.boottime | awk '{print $4}' | tr -d ',')
NOW=$(date +%s)
UPTIME_SECONDS=$((NOW - BOOT_TIME))

# Only alert if the system just booted — skip on ordinary session unlocks / logins
if [ "$UPTIME_SECONDS" -lt "$BOOT_THRESHOLD" ]; then
  MESSAGE="Your computer just restarted. The DOLI mainnet node is coming back online on $HOSTNAME."

  # macOS notification
  osascript -e "display notification \"$MESSAGE\" with title \"DOLI Node\" subtitle \"Computer Restarted\""

  # Phone notification via ntfy.sh (only runs if NTFY_TOPIC is set above)
  if [ -n "$NTFY_TOPIC" ]; then
    curl -s \
      -H "Title: DOLI Node — Computer Restarted" \
      -H "Priority: high" \
      -H "Tags: warning,computer" \
      -d "$MESSAGE" \
      "https://ntfy.sh/$NTFY_TOPIC"
  fi
fi
