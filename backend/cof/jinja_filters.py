"""Shared Jinja2 filters."""

import re

from cof.avatar_util import normalize_avatar_filename


def seo_title(value, max_len=47):
    """Trim page title segment for <title>; layout adds a short brand suffix."""
    if value is None:
        return ""
    s = re.sub(r"<[^>]+>", "", str(value))
    s = s.replace("&nbsp;", " ").strip()
    s = re.sub(r"\s+", " ", s)
    if len(s) <= max_len:
        return s
    if max_len <= 3:
        return s[:max_len]
    return s[: max_len - 3].rstrip() + "..."


def register(app):
    app.jinja_env.filters["avatar_filename"] = normalize_avatar_filename
    app.jinja_env.filters["seo_title"] = seo_title
