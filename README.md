# BoarOS

A Discourse theme that makes the forum look like a desktop OS:

- a macOS or Windows feel, switchable in the theme settings
- a wallpaper: macOS-style color fields, rolling hills, Haystack Rock at Cannon
  Beach, plain grass, or your own upload
- a taskbar instead of the header: a start menu behind the Discourse logo (profile,
  messages, preferences, admin, log out), a button per open window, search,
  notifications and a clock
- desktop icons instead of the sidebar: configurable links on the left, top-level
  categories as colored folders on the right
- the main content as a window you can close (back to the desktop) and maximize,
  titled with the current page; modals and the composer as windows
- tiling windows: open chat from the taskbar and it takes a full-height column
  beside the main window, which shrinks to make room; click Chat again to close it
- chunky buttons with a pressed-in bottom edge

Ships BoarOS Light and BoarOS Dark palettes. In dark mode the built-in wallpapers turn to night and uploads are dimmed.

## Settings

- `desktop_style`: `macos` (traffic lights on the left, centered titles, frosted
  glass, system font) or `windows` (minimize, maximize and close on the right,
  solid taskbar, IBM Plex Sans).
- `wallpaper_style`: `auto` (aurora for macOS, hills for Windows), `aurora`,
  `hills`, `cannon_beach` or `grass`.
- `wallpaper`: upload an image to use as the desktop instead.
- `wallpaper_color`: the desktop color behind (or instead of) the wallpaper.
- `desktop_icons`: the left-hand icons (label, icon, URL, logged-in only).
- `category_icons`: how many top-level categories to show as folders; 0 hides them.

The desktop only applies from tablet width up; phones keep the standard header and
sidebar and get the palette and buttons.

## Font

Bundles IBM Plex Sans (SIL Open Font License, `assets/OFL.txt`).
