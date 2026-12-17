-- ============================================================================
-- LuaMacros script: turns a second keyboard into a macro keyboard.
--
-- You do NOT need to edit this file.
--   * Keypresses are written to   %USERPROFILE%\.ahk\keypresses.txt
--   * The chosen keyboard is kept %USERPROFILE%\.ahk\keyboard-id.txt
-- On the first run (or when the saved keyboard is not found) LuaMacros asks
-- you to press any key on the keyboard you want to use for macros. That choice
-- is saved, and later starts are automatic and minimized to the tray.
-- To choose a different keyboard, run "Reset Keyboard.cmd".
--
-- Every key press on the macro keyboard is written to keypresses.txt and then
-- F24 is sent. scripts\macros.ahk reacts to F24 and reads that file.
-- ============================================================================
clear()

local DEVICE = 'MACROS'
local dataDir = (os.getenv('USERPROFILE') or 'C:\\Users\\Public') .. '\\.ahk'
local keypressFile = dataDir .. '\\keypresses.txt'
local keyboardFile = dataDir .. '\\keyboard-id.txt'

lmc.minimizeToTray = true

local function readFile(path)
    local f = io.open(path, 'r')
    if not f then return nil end
    local content = f:read('*a')
    f:close()
    return content
end

local function writeFile(path, content)
    local f, err = io.open(path, 'w')
    if not f then
        print('ERROR: cannot write ' .. path .. ' (' .. tostring(err) .. ')')
        print('Run Setup.cmd again, it creates the folder for you.')
        return false
    end
    f:write(content)
    f:flush()
    f:close()
    return true
end

local function trim(s)
    return (s:gsub('^%s+', ''):gsub('%s+$', ''))
end

-- lmc_device_set_name() matches with a regular expression, so the saved
-- SystemId must be escaped ("\\?\HID#...{...}" contains regex characters).
local function escapeRegex(s)
    return (s:gsub('[\\%^%$%.|%?%*%+%(%)%[%]{}]', '\\%0'))
end

local function systemIdOf(name)
    for _, device in pairs(lmc_get_devices()) do
        if device.Name == name then return device.SystemId end
    end
    return nil
end

-- Try the saved keyboard: exact SystemId first, then vendor/product id only
-- (the SystemId changes when the keyboard is plugged into another USB port).
local function useSavedKeyboard(savedId)
    if lmc_device_set_name(DEVICE, escapeRegex(savedId)) ~= '' then
        return true
    end

    local hardwareId = savedId:match('VID_%x+&PID_%x+&MI_%x+') or savedId:match('VID_%x+&PID_%x+')
    if hardwareId and lmc_device_set_name(DEVICE, escapeRegex(hardwareId)) ~= '' then
        local newId = systemIdOf(DEVICE)
        if newId then writeFile(keyboardFile, newId) end
        print('Keyboard found on a different USB port, saved the new location.')
        return true
    end

    return false
end

print('--- LuaMacros: macro keyboard ---')

local savedId = readFile(keyboardFile)
savedId = savedId and trim(savedId) or ''
local ready = savedId ~= '' and useSavedKeyboard(savedId)

if ready then
    print('Using saved keyboard: ' .. savedId)
    lmc_minimize()
else
    if savedId ~= '' then
        print('Saved keyboard was not found (unplugged?). Choose it again.')
    end
    print('>>> Press any key on the keyboard you want to use for macros <<<')
    lmc_assign_keyboard(DEVICE)

    local newId = systemIdOf(DEVICE)
    if newId and writeFile(keyboardFile, newId) then
        print('Saved keyboard: ' .. newId)
        print('Next time LuaMacros starts minimized and uses this keyboard automatically.')
    end
    print('Press keys on the macro keyboard to test. Then minimize this window.\r\n')
end

-- Write the key name for AHK and trigger the F24 hotkey in scripts\macros.ahk.
local function sendToAHK(key)
    if writeFile(keypressFile, key) then
        lmc_send_keys('{F24}')
    end
end

-- Key code -> key name. The names are what you use in scripts\macros.ahk.
local config = {
    [45] = "insert",
    [36] = "home",
    [33] = "pageup",
    [46] = "delete",
    [35] = "end",
    [34] = "pagedown",
    [27] = "escape",
    [112] = "F1",
    [113] = "F2",
    [114] = "F3",
    [115] = "F4",
    [116] = "F5",
    [117] = "F6",
    [118] = "F7",
    [119] = "F8",
    [120] = "F9",
    [121] = "F10",
    [122] = "F11",
    [123] = "F12",
    [8] = "backspace",
    [220] = "backslash",
    [13] = "enter",
    [16] = "rShift",
    [17] = "rCtrl",
    [38] = "up",
    [37] = "left",
    [40] = "down",
    [39] = "right",
    [32] = "space",
    [186] = "semicolon",
    [222] = "singlequote",
    [190] = "period",
    [191] = "slash",
    [188] = "comma",
    [219] = "leftbracket",
    [221] = "rightbracket",
    [189] = "minus",
    [187] = "equals",
    [96] = "num0",
    [97] = "num1",
    [98] = "num2",
    [99] = "num3",
    [100] = "num4",
    [101] = "num5",
    [102] = "num6",
    [103] = "num7",
    [104] = "num8",
    [105] = "num9",

    [106] = "numMult",
    [107] = "numPlus",
    [108] = "numEnter", -- sometimes this is different, check your keyboard
    [109] = "numMinus",
    [110] = "numDelete",
    [111] = "numDiv",
    [144] = "numLock", -- probably it is best to avoid this key. I keep numlock ON, or it has unexpected effects

    [192] = "`",
    [9] = "tab",
    [20] = "capslock",
    [18] = "alt",

    [string.byte('Q')] = "q",
    [string.byte('W')] = "w",
    [string.byte('E')] = "e",
    [string.byte('R')] = "r",
    [string.byte('T')] = "t",
    [string.byte('Y')] = "y",
    [string.byte('U')] = "u",
    [string.byte('I')] = "i",
    [string.byte('O')] = "o",
    [string.byte('P')] = "p",
    [string.byte('A')] = "a",
    [string.byte('S')] = "s",
    [string.byte('D')] = "d",
    [string.byte('F')] = "f",
    [string.byte('G')] = "g",
    [string.byte('H')] = "h",
    [string.byte('J')] = "j",
    [string.byte('K')] = "k",
    [string.byte('L')] = "l",
    [string.byte('Z')] = "z",
    [string.byte('X')] = "x",
    [string.byte('C')] = "c",
    [string.byte('V')] = "v",
    [string.byte('B')] = "b",
    [string.byte('N')] = "n",
    [string.byte('M')] = "m",

    [string.byte('0')] = "0",
    [string.byte('1')] = "1",
    [string.byte('2')] = "2",
    [string.byte('3')] = "3",
    [string.byte('4')] = "4",
    [string.byte('5')] = "5",
    [string.byte('6')] = "6",
    [string.byte('7')] = "7",
    [string.byte('8')] = "8",
    [string.byte('9')] = "9"
}

lmc_set_handler(DEVICE, function(button, direction)
    -- Ignore key-up events so every press fires once (and fires on key-down).
    if direction == 0 then return end

    local key = config[button]
    if key then
        print('Key ' .. button .. ' -> ' .. key)
        sendToAHK(key)
    else
        print('Key ' .. button .. ' is not in the key list yet (add it to "config" in LuaMacros.lua)')
    end
end)
