# katzbigcursor

A slider that makes the mouse cursor bigger, from 1x to 4x, for OctoWoW and the 1.12 client.

An addon can't resize the cursor on its own, so this needs two parts: this addon (the slider) and `bigcursor.dll` (does the resizing).

## Install

Do this with the game closed.

1. Put this folder in `Interface\AddOns`. It must be named `katzbigcursor`, so if you downloaded the ZIP from GitHub, remove `-main` from the end of the name.
2. Open the `dll` folder inside it and copy `bigcursor.dll` to the main game folder, next to `WoW.exe` and `VanillaFixes.exe`. The game won't load it from `AddOns`.
3. Open `dlls.txt` in the main game folder and add this on its own line, with no `#` in front:
   ```
   bigcursor.dll
   ```
4. Start the game with `VanillaFixes.exe`, not `WoW.exe`.

If you already use `weirdutils.dll`, it includes the big cursor. Skip steps 2 and 3.

The DLL is made by someone else and changes the running game. Please use this dll and any other untrusted dll at your own risk.  This also would potentially affect Linux users as well. 

## About the DLL

The included `bigcursor.dll` is by MarcelineVQ, an unmodified copy from [WeirdUtils v0.7.0](https://codeberg.org/MarcelineVQ/WeirdUtils/releases/tag/v0.7.0). The project is archived and no longer developed. Its [source](https://codeberg.org/MarcelineVQ/WeirdUtils/src/branch/main/src/bigcursor/bigcursor.zig) is public, under the [Unlicense](dll/WeirdUtils-LICENSE.txt). It also contains code based on HDE32 by Vyacheslav Patkov, under a [BSD license](dll/HDE32-LICENSE.txt).

To check that your copy matches the original, run one of these from the game folder.

Windows (PowerShell):

```
Get-FileHash bigcursor.dll
```

Linux:

```
sha256sum bigcursor.dll
```

The SHA-256 should be:

```
daa85d8e29e5458fd9962f922ba1e2a65ff2ac6cddff1242a2d6240c287a22d8
```

PowerShell shows it in capitals, which is fine.

## Use

Click the minimap button or type `/bigcursor`, then drag the slider. `/bigcursor 2.5` sets a size directly. The size is saved for all characters.

## If the cursor doesn't change

- **"bigcursor.dll is not loaded":** check steps 2 to 4. Windows may be hiding the real file name, such as `bigcursor.dll.txt` or `bigcursor(1).dll`. A launcher or antivirus may also have removed the file or the line in `dlls.txt`.
- **No message:** turn on Hardware Cursor in Video Options.

AI assistance was used to create this.
