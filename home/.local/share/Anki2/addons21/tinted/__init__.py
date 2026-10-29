# Colors Anki with the scheme tinty last applied.
#
# Anki has no theme file of its own to write to: every color it draws comes out
# of `aqt.colors`, once into the Qt palette and stylesheet, and once more out of
# the CSS its web pages ship with. So the tinty item for Anki renders the scheme
# into a file outside of Anki, and this add-on carries it into both places when
# Anki starts. A scheme applied while Anki is running shows after a restart.
#
# Without that file, or with one it cannot read, Anki keeps its own colors.
# Anki 26.08 is what it was written against.
#
# Deployed into `addons21` for an Anki without Nix, and built into the Anki
# that modules/home/packages.nix installs, which reads no add-on from `$HOME`.

import json
import os
from pathlib import Path

from aqt import colors, webview
from aqt.qt import QWebEngineScript
from aqt.theme import theme_manager
from aqt.webview import AnkiWebPage


def _scheme_path() -> Path:
    config = os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config"
    return Path(config) / "tinted-theming" / "anki.json"


def _load() -> dict | None:
    try:
        scheme = json.loads(_scheme_path().read_text())
        if scheme["variant"] not in ("dark", "light"):
            return None
        if not all(isinstance(value, str) for value in scheme["colors"].values()):
            return None
        return scheme
    except (OSError, ValueError, KeyError, TypeError, AttributeError):
        return None


def _apply(scheme: dict) -> None:
    # Into both halves of every color, since which half Anki reads depends on
    # the theme chosen in its preferences, and the scheme is the same either way.
    css = []
    for name, value in scheme["colors"].items():
        color = getattr(colors, name, None)
        if not isinstance(color, dict):
            continue
        color["light"] = value
        color["dark"] = value
        css.append(f"--{name.lower().replace('_', '-')}: {value};")

    # A scheme is either dark or light, and Anki's night mode is what decides
    # which half of a card's own styling applies, so the scheme decides it too.
    night_mode = scheme["variant"] == "dark"
    theme_manager._determine_night_mode = lambda: night_mode

    # The style has been applied before any add-on is loaded, and Anki applies
    # it again only when the night mode differs from the one it last applied.
    theme_manager.night_mode = None
    theme_manager.apply_style()

    # The pages declare their colors on `:root` and `:root.night-mode`, and some
    # add their stylesheets after this script has run. Repeating `:root` outranks
    # both selectors wherever the rules end up in the document.
    script = QWebEngineScript()
    script.setName("tinted")
    script.setSourceCode(
        "(function () {"
        " const style = document.createElement('style');"
        f" style.textContent = {json.dumps(':root:root:root { ' + ' '.join(css) + ' }')};"
        " document.head.appendChild(style);"
        "})();"
    )
    script.setWorldId(QWebEngineScript.ScriptWorldId.ApplicationWorld)
    script.setInjectionPoint(QWebEngineScript.InjectionPoint.DocumentReady)

    # Every page Anki opens takes one of two profiles, each made when the first
    # page that needs it is. Anki's own windows have made theirs by now; the
    # rest are handed the script as they are made.
    def _insert(profile) -> None:
        if profile is not None and not profile.scripts().contains(script):
            profile.scripts().insert(script)

    _insert(webview._profile_with_api_access)
    _insert(webview._profile_without_api_access)

    profile_for_page = AnkiWebPage._profileForPage

    def _profile_with_script(self, kind):
        profile = profile_for_page(self, kind)
        _insert(profile)
        return profile

    AnkiWebPage._profileForPage = _profile_with_script


# What is reached into is Anki's own and not promised to add-ons, and older
# versions lack some of it. Without all of it, nothing changes, rather than
# half of Anki taking the scheme.
def _supported() -> bool:
    return (
        hasattr(webview, "_profile_with_api_access")
        and hasattr(webview, "_profile_without_api_access")
        and hasattr(AnkiWebPage, "_profileForPage")
        and hasattr(theme_manager, "_determine_night_mode")
    )


if _supported() and (scheme := _load()) is not None:
    _apply(scheme)
