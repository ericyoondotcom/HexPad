# Design doc: Color Palette Utility

Hex Pad is a MacOS-native utility that lives in the MacOS menu bar. It enables users to quickly save and copy hex codes they use frequently.

> Use case: I work at a company that has three main brand colors. I can put them in a folder named after my company, assign each hex code a name (like "accent" or "warning"), and click to copy.

## UI

You can click on the menu bar icon and a small dropdown appears from the icon.

The dropdown shows a list of folders (each can be given a name), plus an option to add a new folder.

When you click into a folder, the hex codes that have been put into that folder are displayed. Each has a small rounded square showing the color swatch, plus the hex code next to it. When the user clicks the hex code, it is copied to the clipboard. Each hex code also can optionally be assigned a name.

There is also an option to add a new color -- the "add new" UI mirrors the existing hex codes, just in a placeholder state, where the hex is an input field rather than a textbox. The swatch dynamically updates as you type your hex.

Other notes:
- Respect system light/dark mode

## Technical considerations
- Support alpha -- not all hex colors have to have an alpha channel, but if the user types 8 hex digits, an alpha will be entered.
    - To display the swatch for colors with alphas, add a 2x2 "transparency grid" icon behind the swatch
- Try to use liquid glass where possible
- Respect system light/dark mode
- There should be a settings page to adjust these options:
    - Open on startup
    - Upper/lowercase hex codes toggle
- The app should be "always open background task", ie does not show in the dock when open

## LLM instructions
- Write a README.md with instructions on how to build and install the app (assume the user is a developer and knows the basics of unix systems, but not necessarily the stack you're working with)
- Do not leave excessive comments; only leave a comment if it's something even a senior swe wouldn't understand
