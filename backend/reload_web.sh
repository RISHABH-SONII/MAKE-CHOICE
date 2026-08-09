#!/bin/bash
# Reload the app that serves www.makechoice.org (Apache mod_wsgi + cof.wsgi).
# Use this after editing Python; template .html edits reload automatically if
# TEMPLATES_AUTO_RELOAD is True in cof/__init__.py.
set -e
sudo systemctl reload apache2
sudo touch /var/www/cof/cof.wsgi
echo "OK: apache reloaded, cof.wsgi touched."
