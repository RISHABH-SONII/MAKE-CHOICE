"""Normalize avatar filenames for disk paths and public URLs."""

from __future__ import annotations

import re
from urllib.parse import unquote, urlparse

DEFAULT_AVATAR_FILE = 'avatars-1.png'

# Registration / legacy flows sometimes leave this literal in member.avatar_name; it must not
# replace the person's real name on public board cards or advisor headings.
_PLACEHOLDER_AVATAR_NAMES = frozenset(
    {
        'default_avatar_name',
        'default',
        'na',
        'n/a',
        'username',
        'your_name',
        'avatar_name',
        '__hide_public_name__',
    }
)


def public_member_display_name(member_name: object, avatar_name: object) -> str:
    """
    Public-facing label: prefer avatar_name when it is a real display name, otherwise member.name.
    Ignores placeholder avatar_name values from signup defaults so board cards stay correct.
    """
    av = (str(avatar_name).strip() if avatar_name is not None else '')
    if av == '__hide_public_name__':
        return ''
    name = (str(member_name).strip() if member_name is not None else '')
    if not av or av.lower() in _PLACEHOLDER_AVATAR_NAMES:
        return name or 'Member'
    return av


def coalesce_avatar_name_for_storage(member_name: object, submitted_avatar_name: object) -> str:
    """
    Value to persist on member.avatar_name: never store signup placeholder literals.
    """
    name = (str(member_name).strip() if member_name is not None else '')
    av = (str(submitted_avatar_name).strip() if submitted_avatar_name is not None else '')
    if not av or av.lower() in _PLACEHOLDER_AVATAR_NAMES:
        return name
    return av


_LEGACY_FULL_BAD = frozenset(
    {
        'avatars (0).png',
        'avatars-0.png',
        'avatars(0).png',
        'seed_0',
        'seed_0.png',
    }
)


def _basename_after_marker(s: str, marker: str) -> str:
    if marker in s:
        return s.split(marker, 1)[-1].lstrip('/')
    return s


def normalize_avatar_filename(value: object) -> str:
    """
    Return a basename that exists under static/img_avatars/ for typical DB values.
    Maps removed stock avatars (0), legacy Seed_0*, and extensionless names to DEFAULT_AVATAR_FILE.
    Also normalizes legacy stock names like "avatars (5).png" -> "avatars-5.png".
    """
    if value is None:
        return DEFAULT_AVATAR_FILE
    s = str(value).strip()
    if not s:
        return DEFAULT_AVATAR_FILE
    s = unquote(s.replace('+', ' '))
    if s.startswith(('http://', 'https://')):
        path = urlparse(s).path or ''
        s = path if path else s
    s = _basename_after_marker(s, '/static/img_avatars/')
    s = _basename_after_marker(s, 'static/img_avatars/')
    s = _basename_after_marker(s, '/avatars/')
    if s.startswith('img_avatars/'):
        s = s[len('img_avatars/') :].lstrip('/')
    if not s:
        return DEFAULT_AVATAR_FILE
    low = s.lower()
    if low in _LEGACY_FULL_BAD:
        return DEFAULT_AVATAR_FILE
    m = re.match(r'^avatars\s*\(?\s*([0-9]+)\s*\)?\.png$', low)
    if m:
        idx = int(m.group(1))
        if idx <= 0:
            return DEFAULT_AVATAR_FILE
        return f'avatars-{idx}.png'
    low_spc = re.sub(r'\s+', ' ', low)
    if re.match(r'^avatars \(0\)\.', low_spc) or re.match(r'^avatars\(0\)\.', low_spc):
        return DEFAULT_AVATAR_FILE
    stem = low.rsplit('.', 1)[0] if '.' in low else low
    stem_spc = re.sub(r'\s+', ' ', stem)
    if stem_spc == 'seed_0' or stem_spc in ('avatars (0)', 'avatars(0)', 'avatars-0'):
        return DEFAULT_AVATAR_FILE
    if '.' not in s:
        return DEFAULT_AVATAR_FILE
    return s
