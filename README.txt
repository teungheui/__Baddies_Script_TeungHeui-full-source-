TEUNGHEUI GUI MODULES - UI ONLY

Files:
  core.lua       Builds the shared window, sidebar, navigation, theme palette and shared helpers.
  home.lua       Home tab.
  fight.lua      Fight tab shell.
  aim.lua        Aim tab shell.
  esp.lua        ESP tab shell.
  customize.lua  Customize tab shell.
  loader.lua     Loads all modules in order.

SETUP:
1. Upload all six .lua files (not README.txt) into the same folder in your GitHub repository.
2. Open loader.lua and replace the base URL with the folder's RAW URL, ending in /.
   Example format: https://raw.githubusercontent.com/OWNER/REPO/BRANCH/FOLDER/
3. Run loader.lua.

IMPORTANT:
This is a UI-only modular shell. It does not include the original gameplay automation, remote interception,
anti-teleport, hitbox, aim automation, or ESP tracking code. Page tabs are placeholders so the GUI can be
loaded and tested in separate modules without packaging those gameplay-interference features.
