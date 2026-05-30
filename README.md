# Hex Pad

Hex Pad is a macOS-native menu bar utility for managing and quickly copying frequently used color palettes. It's designed to live quietly in your menu bar (without cluttering your Dock) and provides a clean, native interface for your brand colors, project palettes, and more.

## Features
- **Menu Bar Native:** Lives entirely in your menu bar. Click the palette icon to open.
- **Folders:** Organize your colors into folders.
- **Click to Copy:** One click copies the hex code to your clipboard.
- **Alpha Support:** Supports standard 6-digit hex and 8-digit hex codes with alpha channels (displays a transparency grid).
- **Customizable:** Choose to copy upper or lower case hex codes, and opt to launch at login.

## Prerequisites to Build

To build this project from source, you will need:
- **Xcode** (14.0 or newer recommended) installed from the Mac App Store.
- **Homebrew** (for installing XcodeGen).

## Building from Source

This project uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) to generate its Xcode project file. This keeps the source control clean and avoids merge conflicts in the `.xcodeproj` file.

1. **Install XcodeGen** via Homebrew:
   ```bash
   brew install xcodegen
   ```

2. **Generate the Xcode Project:**
   In the root directory of this repository (where `project.yml` is located), run:
   ```bash
   xcodegen
   ```
   This will create a `HexPad.xcodeproj` file.

3. **Build and Run (Development):**
   - Open the generated project:
     ```bash
     open HexPad.xcodeproj
     ```
   - In Xcode, select the "Hex Pad" target and hit the Run button (or `Cmd + R`).

## Installation (Release)

To install Hex Pad permanently on your system so you can run it without Xcode:

1. Generate the project if you haven't already: `xcodegen`
2. Build the app for Release using the command line:
   ```bash
   xcodebuild -project HexPad.xcodeproj -scheme HexPad -configuration Release SYMROOT=build build
   ```
3. Copy the compiled `.app` to your Applications folder:
   ```bash
   mkdir -p ~/Applications
   cp -R build/Release/HexPad.app ~/Applications/
   ```
   *(Note: You can also build it in Xcode by going to `Product > Archive` and then clicking "Distribute App" -> "Custom" -> "Copy App" to export the `.app` file).*
4. Open your `~/Applications` folder and double-click `HexPad.app` to launch it.

## Launch on Startup

Hex Pad has a built-in setting to automatically launch when you log into your Mac:

1. Click the Hex Pad icon in your menu bar to open it.
2. Click the gear icon (⚙️) in the top right corner of the popover to open Settings.
3. Toggle the **"Launch at Login"** switch to ON.

## Where is my data?
Hex Pad stores your color palettes as a simple `data.json` file. You can find this file and easily back it up or move it to another machine at:
`~/Library/Application Support/com.yoonicode.HexPad/data.json`
