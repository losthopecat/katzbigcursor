# BigCursor

A slider that makes the mouse cursor bigger, from 1x to 4x, for OctoWoW and the 1.12 client.

An addon can't resize the cursor on its own, so this needs two parts: this addon (the slider) and `bigcursor.dll` (does the resizing).

## Install

Do this with the game closed.

1. Put this folder in `Interface\AddOns`. It must be named `bigcursor`.
2. Download `bigcursor.dll` from [WeirdUtils v0.7.0](https://codeberg.org/MarcelineVQ/WeirdUtils/releases/tag/v0.7.0). Put it in the main game folder, next to `WoW.exe` and `VanillaFixes.exe`, not in `AddOns`.
3. Open `dlls.txt` in that same folder and add this on its own line, with no `#` in front:
   ```
   bigcursor.dll
   ```
4. Start the game with `VanillaFixes.exe`, not `WoW.exe`.

If you already use `weirdutils.dll`, it includes the big cursor. Skip steps 2 and 3.

The DLL is made by someone else and changes the running game. Check that OctoWoW allows it before using it.

## Use

Click the minimap button or type `/bigcursor`, then drag the slider. `/bigcursor 2.5` sets a size directly. The size is saved for all characters.

## If the cursor doesn't change

- **"bigcursor.dll is not loaded":** check steps 2 to 4. Windows may be hiding the real file name, such as `bigcursor.dll.txt` or `bigcursor(1).dll`. A launcher or antivirus may also have removed the file or the line in `dlls.txt`.
- **No message:** turn on Hardware Cursor in Video Options.
