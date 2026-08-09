from .auth import auth_api
from .admin import admin_api
from .test import test_api
from .home import home_api
from .poll import poll_api
from .forum import forum_api
from .ist import ist_api
from .profile import profile_api
from .personality import personality_api
from .corporate_admin import corporate_api
from .best_careere import best_careere
from .compatibility_result import compatibility_result
from .comatibility_with_family import compatibility_with_family
from .friend_invites_action_api import friend_invites_action_api
from .get_connection_comparison_with_vote import connection_comparison_with_vote
# from .forum import forum
# from .company import company
# from .scholarpoll import scholarpoll
# from .personality import personality
# from .corporate_admin import corporate
# from .error import error
base_url = "https://www.makechoice.org/"

def init_app(app):
    app.register_blueprint(auth_api)
    app.register_blueprint(admin_api)
    app.register_blueprint(test_api)
    app.register_blueprint(home_api)
    app.register_blueprint(poll_api)
    app.register_blueprint(forum_api)
    app.register_blueprint(ist_api)
    app.register_blueprint(profile_api)
    app.register_blueprint(personality_api)
    app.register_blueprint(corporate_api)
    app.register_blueprint(best_careere)
    app.register_blueprint(compatibility_result)
    app.register_blueprint(compatibility_with_family)
    app.register_blueprint(friend_invites_action_api)
    app.register_blueprint(connection_comparison_with_vote)
    # app.register_blueprint(personality)
    # app.register_blueprint(ist)
    # app.register_blueprint(corporate)
    # app.register_blueprint(error)
