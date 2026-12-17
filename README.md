# Macro keyboard (AutoHotkey v2 + LuaMacros)

Turns a second keyboard (or a numpad) into a macro keyboard on Windows 10 / 11.
LuaMacros catches keys from that one keyboard only, and AutoHotkey runs your macro for that key.

Setup does not require editing any paths, usernames or keyboard IDs.

## Install

Choose **one** of these:

**A. One line (nothing to download by hand).** Open PowerShell (`Win+X` → *Terminal* / *Windows PowerShell*), paste this and press Enter:

```powershell
irm https://raw.githubusercontent.com/loeiks/lua-macros/main/install.ps1 | iex
```

It downloads everything to `%USERPROFILE%\lua-macros` and runs the setup.

**B. Zip.** On GitHub, click *Code → Download ZIP*, extract it anywhere you like, and double-click **`Setup.cmd`**.
(If Windows shows *"Windows protected your PC"*, click *More info → Run anyway*.)

### What setup does

For each question, press Enter to answer yes.

1. Unblocks the downloaded files, so Windows doesn't show a security prompt every time a script runs.
2. Creates `%USERPROFILE%\.ahk\keypresses.txt`.
3. **Gets LuaMacros**: it tries several download sources, because the official site is often down:
   our GitHub release → hidmacros.eu → archive.org copy → a backup mirror.
   Every download is checked against a known SHA-256 of `LuaMacros.exe`, so a bad or changed file is never installed.
   If you already downloaded `luamacros.zip` yourself, leave it in your **Downloads** folder (don't unzip it). Setup picks it up there.
4. Finds **AutoHotkey v2**. If it's missing, setup offers to install it with `winget`, or opens the download page.
5. Optionally starts everything when Windows starts. It adds a *Macro Keyboard* shortcut to the startup folder and replaces the old `LuaMacrosAutoRunner` shortcut.
6. Starts everything.

### First start

LuaMacros opens and shows **"Press a key to identify device MACROS..."**.
Press any key **on the keyboard you want to use for macros**. That's all.
LuaMacros saves the keyboard to `%USERPROFILE%\.ahk\keyboard-id.txt`. From then on it starts minimized to the tray and uses that keyboard automatically.
If you plug the keyboard into a different USB port, LuaMacros finds it again on its own.

Picked the wrong keyboard? Double-click **`Reset Keyboard.cmd`**.

## Writing macros

Edit **`scripts/macros.ahk`**:

```ahk
Macros["num0"] := () => Run("calc.exe")
Macros["num1"] := () => SendInput("^c")
Macros["num2"] := () => SendInputWithFocus("^!2", "ahk_exe obs64.exe")
Macros["num5"] := MyLongerMacro   ; a function defined in the same file
```

If you press a key that has no macro yet, a tooltip shows its name, so you don't need to look up key names.
After editing, double-click `Start.ahk` (or use *Reload* from the AHK tray icon) to load the changes.

Key names come from the `config` table in `lua/LuaMacros.lua`. If a key prints "not in the key list" in the LuaMacros window, add its number there.

## How it works

```
macro keyboard ──► LuaMacros (lua/LuaMacros.lua)
                    │ writes key name to %USERPROFILE%\.ahk\keypresses.txt
                    │ sends F24
                    ▼
                  AutoHotkey (scripts/luamacros_engine.ahk + macros.ahk)
                    reads keypresses.txt on F24 → runs Macros[key]
```

| File                            | What it is                                                             |
| ------------------------------- | ---------------------------------------------------------------------- |
| `Setup.cmd` / `tools/setup.ps1` | Setup / repair. Safe to run again at any time.                         |
| `install.ps1`                   | The one-line installer (option A).                                     |
| `Start.ahk`                     | Starts LuaMacros + the macro engine. The startup shortcut points here. |
| `Reset Keyboard.cmd`            | Forget the saved keyboard and choose it again.                         |
| `lua/LuaMacros.lua`             | LuaMacros script. Nothing to edit.                                     |
| `scripts/macros.ahk`            | **Your macros.**                                                       |

## Troubleshooting

- **LuaMacros download failed everywhere**: open any link printed by setup in a browser, save `luamacros.zip` into Downloads, and run `Setup.cmd` again.
- **`LuaMacros.exe` disappears / setup says Windows Security removed it**: Defender sometimes flags LuaMacros because it reads the keyboard (false positive). Open *Windows Security → Virus & threat protection → Protection history*, click *Allow* for LuaMacros, then run `Setup.cmd` again.
  If it keeps happening, add the `lua` folder as an exclusion.
- **Keys type normally instead of running macros**: LuaMacros isn't running or is using the wrong keyboard. Run `Start.ahk`, or `Reset Keyboard.cmd`.
- **Nothing happens in some apps**: Windows does not let a normal app send keys to an app running *as administrator*.

## Maintainer: hosting the LuaMacros copy

The first download source is a GitHub release asset of this repo: tag `luamacros`, file `luamacros.zip`.
Release assets are not part of the repository source zip, so the repo stays free of `.exe` files (antivirus scanners flagged the repo when the exe was committed).
To (re)publish it:

```sh
gh release create luamacros luamacros.zip --title "LuaMacros (mirror)" --notes "Mirror of hidmacros.eu/luamacros.zip"
```
