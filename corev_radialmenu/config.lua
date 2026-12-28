Config = {}
Config.Key = 'F3'
Config.Sounds = true
-- GTA V frontend sounds (volume follows the game's SFX slider)
Config.SoundSet = 'HUD_FRONTEND_DEFAULT_SOUNDSET'
Config.Sound = { open = 'NAV_LEFT_RIGHT', hover = 'NAV_UP_DOWN', select = 'SELECT', close = 'BACK' }
Config.Title = 'MENU'

-- Clockwise from the top. Each entry has ONE of:
--   items = {...}            submenu (8 entries max looks best)
--   action = 'name'          built-in action from client.lua (arg = optional value)
--   event = 'my:event'       your own client event
--   command = 'mycommand'    chat command without the slash
Config.Items = {
    { label = 'INSPECT HEALTH', icon = 'health', items = {
        { label = 'MYSELF', icon = 'health', action = 'healthSelf' },
        { label = 'NEARBY PLAYER', icon = 'interact', action = 'healthNear' },
    } },
    { label = 'EMOTES', icon = 'emotes', resource = 'corev_animation', items = { -- items are the fallback
        { label = 'WAVE', icon = 'hand', action = 'emote', arg = 'wave' },
        { label = 'DANCE', icon = 'music', action = 'emote', arg = 'dance' },
        { label = 'SIT', icon = 'sit', action = 'emote', arg = 'sit' },
        { label = 'SMOKE', icon = 'smoke', action = 'emote', arg = 'smoke' },
        { label = 'CROSS ARMS', icon = 'person', action = 'emote', arg = 'cross' },
        { label = 'HANDS UP', icon = 'handsup', action = 'emote', arg = 'handsup' },
        { label = 'SALUTE', icon = 'salute', action = 'emote', arg = 'salute' },
    } },
    { label = 'VEHICLE', icon = 'car', items = {
        { label = 'ENGINE', icon = 'engine', action = 'engine' },
        { label = 'DRIVER DOOR', icon = 'door', action = 'door', arg = 0 },
        { label = 'HOOD', icon = 'hood', action = 'door', arg = 4 },
        { label = 'TRUNK', icon = 'trunk', action = 'door', arg = 5 },
        { label = 'WINDOW', icon = 'window', action = 'window' },
    } },
    { label = 'STOP EMOTE', icon = 'stop', action = 'stop' },
    { label = 'PLAYER INTERACT', icon = 'interact', items = {
        { label = 'SHOW ID', icon = 'card', action = 'playerId' },
        { label = 'HANDSHAKE', icon = 'shake', action = 'greet', arg = 'shake' },
        { label = 'WAVE AT', icon = 'hand', action = 'greet', arg = 'wave' },
    } },
}
