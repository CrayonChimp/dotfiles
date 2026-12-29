#!/usr/bin/env bash
set -eu

systemctl --user daemon-reload
systemctl --user enable --now kitty-theme-sync.path
