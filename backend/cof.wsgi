#!/usr/bin/python
# makechoice.org: Apache mod_wsgi loads this file (not flaskapp.service).
# After .py changes: sudo /var/www/cof/reload_web.sh  (or: systemctl reload apache2)
import sys
import logging
logging.basicConfig(stream=sys.stderr)
sys.path.insert(0,"/var/www/cof/")

from cof import create_app
application = create_app()
# secret_key is set inside create_app() from FLASK_SECRET_KEY; do not override it here
# (a prior hardcoded override here silently shadowed the app's configured key).


class _AuthorizationHeaderFix:
    """This Apache config doesn't pass the Authorization header through to WSGI
    (WSGIPassAuthorization is off), so request.headers.get('Authorization') is
    empty even when the client sends it. Apache sometimes preserves the original
    value under a REDIRECT_-prefixed environ key instead of dropping it entirely
    - recover it from there so login_required actually sees the bearer token."""
    def __init__(self, app):
        self.app = app

    def __call__(self, environ, start_response):
        if 'HTTP_AUTHORIZATION' not in environ or not environ['HTTP_AUTHORIZATION']:
            for key in (
                'HTTP_X_ACCESS_TOKEN',
                'HTTP_X_AUTHORIZATION',
                'REDIRECT_HTTP_AUTHORIZATION',
                'REDIRECT_REDIRECT_HTTP_AUTHORIZATION',
                'REDIRECT_HTTP_X_ACCESS_TOKEN',
            ):
                if environ.get(key):
                    environ['HTTP_AUTHORIZATION'] = environ[key]
                    break
        return self.app(environ, start_response)


application = _AuthorizationHeaderFix(application)
