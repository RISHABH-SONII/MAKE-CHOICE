#!/bin/bash
# Wrapper script to send activation reminder emails
# Usage: ./send_activation_reminders.sh [--dry-run] [--limit N]

cd /var/www/cof
source venv/bin/activate 2>/dev/null || true

python3 send_activation_reminders.py "$@"
