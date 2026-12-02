+ Click through all the bullshit
+ Open Safari, download Firefox, install, close and nuke Safari, use Firefox
+ Sign in to Firefox -> bootstrap 1Password
+ Sign into email

+ Bootstrap dotfiles/home-manager

+ Preferences
  + Tweak screen size/scaling (Displays)
  + Turn on auto-hide Dock (Dock & Menu Bar > Automatically Hide and show the Dock) and remove superfluous Dock apps
  + Add Cmd-S Launchpad shortcut (Keyboard > Shortcuts > Launchpad & Dock > Show Launchpad)
  + Set up hot corners (System Settings > Desktop & Dock > Hot Corners…)
    + Upper left: Desktop (Show Desktop)
    + Upper right: Mission Control (shows windows and desktop Spaces)
    + Lower right: Lock Screen
    + Click Done to save
  + Remap keyboard shortcuts
    + Disable Caps Lock in System Settings > Keyboard > Keyboard Shortcuts > Modifier Keys: select the keyboard and set Caps Lock to 'No Action' (repeat for other keyboards as needed)
    + In Karabiner-Elements > Complex Modifications, ensure the 'caps lock to tmux leader' rule is enabled
    + Map Cmd-Shift-L to Lock Screen: System Settings > Keyboard > Keyboard Shortcuts > App Shortcuts > +; choose All Applications, enter the menu title exactly "Lock Screen", and assign Cmd-Shift-L
    + Run skhd and make sure Ctrl+t/Ctrl+l and friends work in Firefox
  + Give Ghostty full disk access (Security & Privacy > Privacy > Full Disk Access)

+ Install apps
  + 1Password
  + OrbStack
  + Spokenly
  + Bitwig Studio
  + Kilohearts Installer (then install plugins through it)
  + Brain.fm

+ Mint new SSH key(s) via secretive for auth/signing, copy public key(s) to GitHub/GitLab/etc.

+ Firefox customizations
  + Install Sidebery and use its vertical tabs sidebar, keeping Firefox in horizontal tab layout
    + Context Menu > Use native context menu -> on
    + Navigation Bar > Layout -> hidden
    + Appearance > Font Size -> XXS
    + Appearance > Density -> Compact
    + Styles Editor > Border Radius -> 0px
    + Styles Editor > Margin -> 0px
  + Open about:config and set toolkit.legacyUserProfileCustomizations.stylesheets to true
  + Open about:support > Profile Folder > Show in Finder; create a chrome subdirectory in the active profile
  + Copy ~/.config/home-manager/firefox/userChrome.css into that chrome directory as userChrome.css
    + Current profile: ~/Library/Application Support/Firefox/Profiles/2b76fuh2.default-release-1
    + The CSS collapses the horizontal tab toolbar while Sidebery is open; closing Sidebery restores it
  + Fully quit and reopen Firefox to apply the CSS
  + This also hides the Mac window buttons; use Cmd-M to minimize, Cmd-Shift-W to close the window, Cmd-W to close a tab, and Ctrl-Cmd-F to toggle full screen

+ (Optional) change username/home directory
  + Create alt admin account (Preferences > Users & Groups)
  + Log out of primary account
  + Log in to alt admin account
  + Click through the bullshit
  + Move primary user's home directory
  + Rename primary user (Preferences > Users & Groups > Right-click user > Advanced Options...) and choose updated home directory
  + Restart OS (login will be all fucky without this)
  + Log in to primary account
  + Delete the alt admin account
