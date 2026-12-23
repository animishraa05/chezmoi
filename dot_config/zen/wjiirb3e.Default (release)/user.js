// user.js — Zen Browser persistent preferences
// Applied on every launch, overriding prefs.js.

// Scale everything (UI + web pages) to 140%
// -1.0 = system default, 1.4 = 140%
user_pref("layout.css.devPixelsPerPx", "1.4");

// Startup: 3 = windows and tabs from the last session (session restore).
// Do NOT use 2 -- that is a DEPRECATED value ("last page the user visited").
// ZenSessionManager.sys.mjs hardcodes BROWSER_STARTUP_RESUME_SESSION = 3, and with
// anything else it filters the restored sidebar down to pinned tabs only (empty Zen).
// The Vague startpage below is still used for new tabs / Ctrl+Home.
user_pref("browser.startup.page", 3);
user_pref("browser.startup.homepage", "file:///home/ani/.config/startpage/index.html");
user_pref("dom.ipc.processCount", 2);
user_pref("fission.autostart", false);
user_pref("extensions.webextensions.remote", false);
user_pref("dom.ipc.processCount", 2);
user_pref("fission.autostart", false);
user_pref("extensions.webextensions.remote", false);

// --- Session restore fix -----------------------------------------------------
// Zen ships privacy.clearOnShutdown.cache = true (upstream Firefox uses false).
// Sanitizer's "cache" item runs CLEAR_ALL_CACHES, which INCLUDES
// CLEAR_SESSION_STORE -- so Zen was deleting sessionstore-backups/* on every
// quit, making browser.startup.page = 3 useless.
//
// Both v1 and v2 prefs are set because the v1->v2 migration (hasMigratedToNewPrefs3
// is false in this profile) rewrites the v2 value from the v1 value on first run.
user_pref("privacy.clearOnShutdown.sessions", false);
user_pref("privacy.clearOnShutdown.cache", false);
user_pref("privacy.clearOnShutdown_v2.cache", false);
