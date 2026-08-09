#!/bin/bash
#
# Send weekly MakeChoice content digest
# Usage: ./send_weekly_digest.sh [--max N] [--dry-run]
#

cd /var/www/cof
source venv/bin/activate 2>/dev/null || true
python3 weekly_digest_sender.py "$@"
