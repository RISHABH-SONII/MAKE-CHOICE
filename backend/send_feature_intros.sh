#!/bin/bash
#
# Send feature introduction emails (compatibility or career)
# Usage: ./send_feature_intros.sh compatibility [--max N]
#        ./send_feature_intros.sh career [--max N]
#        ./send_feature_intros.sh compatibility --dry-run
#
# Cron: Run weekly - compatibility on week 1&3, career on week 2&4
# Example: 0 10 * * 4 cd /var/www/cof && ./send_feature_intros.sh compatibility --max 50
#

cd /var/www/cof
source venv/bin/activate 2>/dev/null || true
python3 feature_intro_sender.py "$@"
