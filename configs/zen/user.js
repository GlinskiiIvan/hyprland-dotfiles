// Enable chrome/userChrome.css (and userContent.css) at every start.
//
// This pref is normally stored in prefs.js, but Firefox rewrites
// prefs.js on shutdown from its in-memory copy. A line appended to
// prefs.js while the browser is running is therefore lost. user.js is
// read on every start and is never rewritten by Firefox, so the switch
// survives restarts.
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
