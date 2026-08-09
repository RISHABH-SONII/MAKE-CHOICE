from configparser import RawConfigParser
import os


def config(filename='/var/www/cof/cof/database.ini', section='postgresql'):
    """Load PostgreSQL connection params from database.ini."""
    if not os.path.isabs(filename):
        filename = os.path.join(os.path.dirname(__file__), filename)

    parser = RawConfigParser()
    read_ok = parser.read(filename)
    if not read_ok or not parser.has_section(section):
        raise Exception('Section {0} not found in the {1} file'.format(section, filename))

    db = {}
    for key, value in parser.items(section):
        if isinstance(value, str) and len(value) >= 2 and ((value[0] == value[-1] == '"') or (value[0] == value[-1] == "'")):
            value = value[1:-1]
        db[key] = value

    # Normalize optional aliases
    if 'database' not in db and 'dbname' in db:
        db['database'] = db['dbname']

    return db
