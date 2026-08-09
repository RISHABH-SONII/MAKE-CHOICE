from flask import Blueprint, make_response
from flask.templating import render_template

error = Blueprint('error', __name__)

_NOINDEX = 'noindex, nofollow'


def _error_page(status_code, e, error_img, message):
    resp = make_response(
        render_template('error/error.html', error=e, error_img=error_img, message=message),
        status_code,
    )
    resp.headers['X-Robots-Tag'] = _NOINDEX
    return resp


@error.app_errorhandler(404)
def page_not_found(e):
    return _error_page(404, e, '404.svg', 'Your page does not exist')


@error.app_errorhandler(403)
def forbidden_request(e):
    return _error_page(403, e, '403.svg', 'You do not have permission to proceed this request')


@error.app_errorhandler(400)
def bad_request(e):
    return _error_page(400, e, '400.svg', 'Please check your request')


@error.app_errorhandler(500)
def internal_server(e):
    return _error_page(500, e, '500.svg', 'Sorry. We are trying our best to fix this problem.')
