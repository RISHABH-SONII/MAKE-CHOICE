import json
import os

_DEFAULT_CONFIG_PATH = '/var/www/cof/config/stripe.json'


def load_stripe_config():
    """Load Stripe credentials, preferring STRIPE_SECRET_KEY/STRIPE_WEBHOOK_SECRET
    environment variables over the on-disk config file (STRIPE_CONFIG_PATH, defaults
    to /var/www/cof/config/stripe.json). Returns None if no config is available."""
    secret_key = os.environ.get('STRIPE_SECRET_KEY')
    webhook_secret = os.environ.get('STRIPE_WEBHOOK_SECRET')
    if secret_key and webhook_secret:
        return {'secret_key': secret_key, 'webhook_secret': webhook_secret}

    config_path = os.environ.get('STRIPE_CONFIG_PATH', _DEFAULT_CONFIG_PATH)
    if not os.path.exists(config_path):
        return None
    with open(config_path, 'r') as f:
        file_config = json.load(f)

    return {
        'secret_key': secret_key or file_config.get('secret_key'),
        'webhook_secret': webhook_secret or file_config.get('webhook_secret'),
    }
