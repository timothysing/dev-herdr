#!/usr/bin/env bash
# Browser terminal on :7681. Every browser tab attaches to the ONE persistent Herdr server in this
# pod, so closing the tab (or losing the connection) leaves the agents running.
set -euo pipefail
mkdir -p "$HOME/projects" "$HOME/.local/bin" "$HOME/.npm-global"
cd "$HOME/projects"
exec ttyd --port 7681 --writable --ping-interval 30 \
  -t titleFixed="Dev · Herdr" -t fontSize=14 -t disableLeaveAlert=true \
  herdr
