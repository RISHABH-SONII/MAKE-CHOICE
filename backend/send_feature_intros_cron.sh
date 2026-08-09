#!/bin/bash
# Cron wrapper: alternates compatibility (odd weeks) and career (even weeks)
# Add to crontab: 0 10 * * 4 /var/www/cof/send_feature_intros_cron.sh
# Runs Thursdays at 10:00

cd /var/www/cof
WEEK=$(date +\%V)
if [ $((10#$WEEK % 2)) -eq 1 ]; then
    ./send_feature_intros.sh compatibility --max 50
else
    ./send_feature_intros.sh career --max 50
fi
