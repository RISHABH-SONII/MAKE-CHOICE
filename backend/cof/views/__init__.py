from .home import home
from .profile import profile
from .auth import auth
from .test import test
from .forum import forum
from .company import company
from .poll import poll
from .scholarpoll import scholarpoll
from .personality import personality
from .ist import ist
from .admin import admin
from .corporate_admin import corporate
from .error import error
from .email_preferences import email_prefs
from .llm import llm


def init_app(app):
    app.register_blueprint(home)
    app.register_blueprint(profile)
    app.register_blueprint(auth)
    app.register_blueprint(test)
    app.register_blueprint(forum)
    app.register_blueprint(company)
    app.register_blueprint(poll)
    app.register_blueprint(scholarpoll)
    app.register_blueprint(personality)
    app.register_blueprint(ist)
    app.register_blueprint(admin)
    app.register_blueprint(corporate)
    app.register_blueprint(error)
    app.register_blueprint(email_prefs)
    app.register_blueprint(llm)
