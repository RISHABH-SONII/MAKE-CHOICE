"""Load COF SMTP settings from common/config/brand_smtp.php (PrivateEmail)."""
from __future__ import annotations

import os
import re


def _load_brand_smtp(domain: str) -> dict:
    path = '/var/www/common/config/brand_smtp.php'
    defaults: dict[str, str] = {}
    if not os.path.isfile(path):
        return defaults

    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()

    block = re.search(
        r"'" + re.escape(domain) + r"'\s*=>\s*\[(.*?)\n\s*\],",
        content,
        re.DOTALL,
    )
    if not block:
        return defaults

    section = block.group(1)

    def _get(key: str, default: str = '') -> str:
        m = re.search(r"'" + re.escape(key) + r"'\s*=>\s*'([^']*)'", section)
        return m.group(1) if m else default

    return {
        'smtp_host': _get('smtp_host'),
        'smtp_port': _get('smtp_port', '587'),
        'smtp_encryption': _get('smtp_encryption', 'tls'),
        'username': _get('username'),
        'password': _get('password'),
        'from_address': _get('from_address'),
    }


def load_cof_email_config() -> dict:
    defaults = {
        'MAIL_SERVER': 'mail.privateemail.com',
        'MAIL_PORT': 587,
        'MAIL_USE_TLS': True,
        'MAIL_USE_SSL': False,
        'MAIL_USERNAME': 'admin@makechoice.org',
        'MAIL_PASSWORD': '',
        'MAIL_DEFAULT_SENDER': 'admin@makechoice.org',
    }
    cfg = _load_brand_smtp('makechoice.org')
    if not cfg:
        return defaults

    port = cfg.get('smtp_port', '587')
    encryption = (cfg.get('smtp_encryption') or 'tls').lower()
    use_ssl = encryption == 'ssl'
    use_tls = encryption in ('tls', 'starttls') and not use_ssl

    return {
        'MAIL_SERVER': cfg.get('smtp_host') or defaults['MAIL_SERVER'],
        'MAIL_PORT': int(port) if str(port).isdigit() else 587,
        'MAIL_USE_TLS': use_tls,
        'MAIL_USE_SSL': use_ssl,
        'MAIL_USERNAME': cfg.get('username') or defaults['MAIL_USERNAME'],
        'MAIL_PASSWORD': cfg.get('password') or '',
        'MAIL_DEFAULT_SENDER': cfg.get('from_address') or cfg.get('username') or defaults['MAIL_DEFAULT_SENDER'],
    }
