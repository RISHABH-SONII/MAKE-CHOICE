#!/bin/bash
#
# Send personality test reminders
# Usage: ./send_test_reminders.sh [options]
#
# Examples:
#   ./send_test_reminders.sh              # Send up to 20 reminders (default)
#   ./send_test_reminders.sh --max 10     # Send up to 10 reminders
#   ./send_test_reminders.sh --dry-run    # Preview who would receive (no emails)
#

cd /var/www/cof
source venv/bin/activate 2>/dev/null || true
python3 test_reminder_sender.py "$@"

