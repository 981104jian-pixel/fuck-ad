/* Deploy-time endpoints. Empty on GitHub Pages → beacon no-op, tip modal GitHub fallback.
   AWS deploy workflow overwrites these two strings from terraform outputs. */
window.FUCKAD_BEACON_ENDPOINT = window.FUCKAD_BEACON_ENDPOINT || "";
window.FUCKAD_TIP_ENDPOINT = window.FUCKAD_TIP_ENDPOINT || "";
