import os
import warnings

from flask import Flask, jsonify, send_from_directory
from werkzeug.middleware.proxy_fix import ProxyFix
from flask_login import LoginManager
from cof.views import followup_email
from cof.views.followup_email import email_scheduler, should_send_email, send_email

# APScheduler + pytz-deprecation-shim emit noisy PytzUsageWarning on cron/CLI imports.
# Filter before importing apscheduler (same pattern as ai_forum_assistant.py).
warnings.filterwarnings('ignore', message='.*zone attribute.*')
warnings.filterwarnings('ignore', message='.*normalize method.*')
warnings.filterwarnings('ignore', category=UserWarning, module='apscheduler')
warnings.filterwarnings('ignore', category=DeprecationWarning, module='apscheduler')
try:
    from pytz_deprecation_shim import PytzUsageWarning

    warnings.filterwarnings('ignore', category=PytzUsageWarning)
except ImportError:
    pass

from apscheduler.schedulers.background import BackgroundScheduler

def create_app():
    app = Flask(__name__)
    # Honor X-Forwarded-Proto / Host from Apache (or other reverse proxies) so request.url matches HTTPS.
    app.wsgi_app = ProxyFix(app.wsgi_app, x_for=1, x_proto=1, x_host=1, x_prefix=1)
    from cof.jinja_filters import register as register_jinja_filters

    register_jinja_filters(app)

    from cof.avatar_util import DEFAULT_AVATAR_FILE, normalize_avatar_filename

    @app.route('/static/img_avatars/<path:filename>')
    def static_img_avatars(filename):
        """Serve img_avatars with legacy filename normalization (overrides generic /static)."""
        avatar_dir = os.path.join(app.root_path, 'static', 'img_avatars')
        safe = normalize_avatar_filename(filename)
        if not os.path.isfile(os.path.join(avatar_dir, safe)):
            safe = DEFAULT_AVATAR_FILE
        return send_from_directory(avatar_dir, safe)

    @app.route('/favicon.ico')
    def favicon():
        """Browsers request /favicon.ico by default; we reuse the PNG used in layout templates."""
        return send_from_directory(
            os.path.join(app.root_path, 'static', 'images'),
            'favicon.png',
            mimetype='image/png',
        )

    @app.route('/avatars/<path:filename>')
    def serve_avatar(filename):
        """Serve avatar images from the upload folder so paths work consistently."""
        avatar_dir = os.path.join(app.root_path, 'static', 'img_avatars')
        if filename.startswith('img_avatars/'):
            filename = filename[len('img_avatars/') :]
        safe = normalize_avatar_filename(filename)
        if not os.path.isfile(os.path.join(avatar_dir, safe)):
            safe = DEFAULT_AVATAR_FILE
        return send_from_directory(avatar_dir, safe)

    @app.route('/healthz', strict_slashes=False)
    def healthz():
        """Lightweight liveness probe for site health checks (no templates / ORM user)."""
        return jsonify(status='ok', service='cof'), 200

    _env_secret_key = os.environ.get('FLASK_SECRET_KEY') or "makechoice_static_production_secret_key_2026_jwt_token_auth"
    app.secret_key = _env_secret_key
    app.config['SECRET_KEY'] = _env_secret_key
    # Load DB credentials from database.ini (keeps password rotation in one place),
    # with DB_HOST/DB_PORT/DB_NAME/DB_USER/DB_PASSWORD env vars taking precedence.
    _ini_path = os.path.join(os.path.dirname(__file__), 'database.ini')
    _db_host, _db_port, _db_name, _db_user, _db_pass = '127.0.0.1', '54432', 'cofdb', 'cof', ''
    try:
        from configparser import ConfigParser, RawConfigParser
        _parser = RawConfigParser()
        _parser.read(_ini_path)
        if _parser.has_section('postgresql'):
            _db_host = _parser.get('postgresql', 'host', fallback=_db_host)
            _db_port = _parser.get('postgresql', 'port', fallback=_db_port)
            _db_name = _parser.get('postgresql', 'database', fallback=_db_name)
            _db_user = _parser.get('postgresql', 'user', fallback=_db_user)
            _db_pass = _parser.get('postgresql', 'password', fallback=_db_pass)
            if len(_db_pass) >= 2 and ((_db_pass[0] == _db_pass[-1] == '"') or (_db_pass[0] == _db_pass[-1] == "'")):
                _db_pass = _db_pass[1:-1]
    except Exception:
        pass
    _db_host = os.environ.get('DB_HOST') or _db_host
    _db_port = os.environ.get('DB_PORT') or _db_port
    _db_name = os.environ.get('DB_NAME') or _db_name
    _db_user = os.environ.get('DB_USER') or _db_user
    _db_pass = os.environ.get('DB_PASSWORD') or _db_pass
    from urllib.parse import quote_plus
    app.config['SQLALCHEMY_DATABASE_URI'] = (
        f'postgresql://{quote_plus(_db_user)}:{quote_plus(_db_pass)}'
        f'@{_db_host}:{_db_port}/{_db_name}'
    )
    app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False
    app.config['SQLALCHEMY_ENGINE_OPTIONS'] = {
        'pool_pre_ping': True,
        'pool_recycle': 300,
        'pool_size': 5,
        'max_overflow': 10,
        'connect_args': {
            'connect_timeout': 10,
            'keepalives': 1,
            'keepalives_idle': 30,
            'keepalives_interval': 10,
            'keepalives_count': 5,
        },
    }
    # app.config['SERVER_NAME'] = 'www.makechoice.org'
    # Live site uses Apache mod_wsgi (cof.wsgi). Reload .html from disk when files change.
    app.config['TEMPLATES_AUTO_RELOAD'] = True

    # IMPORTANT: do NOT permanently push app.app_context() here.
    # A permanent context makes Flask-SQLAlchemy share one Session across all
    # requests in the WSGI worker, which caused DetachedInstanceError on
    # current_user.role and left Postgres connections "idle in transaction".
    from . import models, views, mail_management, apis
    mail_management.init_app(app)
    models.init_app(app)
    views.init_app(app)
    apis.init_app(app)

    login_manager = LoginManager()
    login_manager.login_view = 'auth.login'
    login_manager.login_message_category = 'info'
    login_manager.init_app(app)

    @login_manager.user_loader
    def load_user(user_id):
        try:
            uid = int(user_id)
        except (TypeError, ValueError):
            return None
        try:
            user = models.Member.query.get(uid)
        except Exception:
            try:
                models.db.session.rollback()
            except Exception:
                pass
            return None
        if user is None:
            return None
        # Touch scalar attrs while bound so navbar/template access is safe even
        # if a later commit expires other state.
        try:
            _ = user.role
            _ = user.id
            _ = user.email
        except Exception:
            try:
                models.db.session.rollback()
            except Exception:
                pass
            return None
        return user

    @app.before_first_request
    def init_data():
        try:
            models.init_data()
        except Exception as exc:
            app.logger.warning('init_data skipped: %s', exc)

    @app.errorhandler(Exception)
    def handle_error(e):
        """
        Handle all exceptions, especially database transaction errors.
        Rollback invalid transactions and let Flask handle the error.
        """
        from sqlalchemy.exc import InvalidRequestError, StatementError, OperationalError

        if isinstance(e, (InvalidRequestError, StatementError, OperationalError)):
            try:
                models.db.session.rollback()
            except Exception:
                pass

        raise

    @app.teardown_appcontext
    def shutdown_session(exception=None):
        """
        Per-request session cleanup. Do not auto-commit here — views already
        commit explicitly; auto-commit left idle transactions and expired users.
        """
        try:
            if exception is not None:
                models.db.session.rollback()
        except Exception:
            try:
                models.db.session.rollback()
            except Exception:
                pass
        finally:
            try:
                models.db.session.remove()
            except Exception:
                pass

    scheduler = BackgroundScheduler()
    scheduler.add_job(email_scheduler, args=[app], trigger='interval', hours=24)
    scheduler.start()

    return app
