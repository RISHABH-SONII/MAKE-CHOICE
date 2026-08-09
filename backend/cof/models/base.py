from flask_sqlalchemy import SQLAlchemy

# expire_on_commit=False keeps loaded attrs (e.g. current_user.role) usable after
# explicit commits inside a request — avoids DetachedInstanceError in templates.
db = SQLAlchemy(session_options={"expire_on_commit": False})