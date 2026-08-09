#!/bin/bash
#
# Send first-quiz nudges to activated members who never took the test
# Usage: ./send_first_quiz_nudges.sh [--max N] [--dry-run]
#

cd /var/www/cof
source venv/bin/activate 2>/dev/null || true
python3 first_quiz_nudge_sender.py "$@"
