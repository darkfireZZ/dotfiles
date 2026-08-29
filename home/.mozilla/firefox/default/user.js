// Firefox's preferences.
//
// Firefox keeps its own prefs.js beside this file and rewrites it constantly;
// user.js is read after it at every startup, so what is set here wins and
// stays won. The cost is that these particular preferences cannot be changed
// from about:preferences for longer than a session: change them here.
//
// Only deliberate choices belong here. Firefox writes plenty into prefs.js
// that looks like configuration and is really bookkeeping — counters it winds
// down, ids, timestamps, which panel was open last — and pinning any of it
// would freeze state rather than express intent.

// Enhanced Tracking Protection at its strictest. Firefox derives the whole set
// of tracking, fingerprinting, referrer and query-stripping preferences from
// this one, so this is the only line any of them needs.
user_pref("browser.contentblocking.category", "strict");

// Tell sites not to sell or share what they collect. Independent of the above.
user_pref("privacy.globalprivacycontrol.enabled", true);

// Upgrade every navigation to HTTPS, and ask before ever falling back.
user_pref("dom.security.https_only_mode", true);

// Fetch what a page asks for and nothing more: no following of prefetch hints,
// and no lookups or connections opened on the guess that a link will be
// clicked. Speculation is traffic to a host chosen by the page rather than by
// me, and it happens whether or not I go there.
user_pref("network.prefetch-next", false);
user_pref("network.dns.disablePrefetch", true);
user_pref("network.http.speculative-parallel-limit", 0);

// No telemetry, no studies.
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("datareporting.usage.uploadEnabled", false);
user_pref("app.shield.optoutstudies.enabled", false);

// Passwords live in pass, card numbers nowhere.
user_pref("signon.rememberSignons", false);
user_pref("extensions.formautofill.creditCards.enabled", false);

// The address bar suggests nothing while typing.
user_pref("browser.search.suggest.enabled", false);
user_pref("browser.urlbar.suggest.searches", false);
user_pref("browser.urlbar.suggest.engines", false);
user_pref("browser.urlbar.suggest.recentsearches", false);
user_pref("browser.urlbar.suggest.history", false);
user_pref("browser.urlbar.suggest.bookmark", false);
user_pref("browser.urlbar.suggest.openpage", false);
user_pref("browser.urlbar.suggest.topsites", false);

// Start on a blank page, and open new tabs on one. Blanking the page is not by
// itself enough to stop what would have filled it: sponsored tiles are fetched
// on opening a new tab whether or not the page that would show them is
// enabled, and only the third preference stops that request being made.
user_pref("browser.startup.homepage", "chrome://browser/content/blanktab.html");
user_pref("browser.newtabpage.enabled", false);
user_pref("browser.topsites.contile.enabled", false);

// No bookmarks toolbar. No sidebar launcher either: the toolbar button opens
// the panel and nothing occupies the window's edge for it. Which values this
// last preference accepts depends on where the tabs are — "hide-launcher" is
// the horizontal-tabs one, and Firefox silently rewrites a vertical-tabs value
// to whatever it considers the horizontal default.
user_pref("browser.toolbars.bookmarks.visibility", "never");
user_pref("browser.toolbars.bookmarks.showOtherBookmarks", false);
user_pref("sidebar.visibility", "hide-launcher");

// Remove the account button from the toolbar.
user_pref("identity.fxaccounts.toolbar.enabled", false);

// Read chrome/userChrome.css, which is where the color scheme is. Called
// legacy because a signed add-on is the supported way to restyle the browser,
// and nothing built here can be signed.
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Tell web pages the reader prefers dark, which is what the Dark option under
// Website appearance sets. Separate from the color scheme above: that one is
// the browser's own furniture, this one is a request every site is free to
// honour, ignore, or not have an answer for.
user_pref("layout.css.prefers-color-scheme.content-override", 0);

// Set the interface language to English.
user_pref("intl.locale.requested", "en-US");

// Play DRM-controlled content.
user_pref("media.eme.enabled", true);
