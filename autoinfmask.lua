script_name('{e6953e}Inf Mask{ffffff} by {6ce698}yargoff')
script_author('yargoff')

local ev = require('lib.samp.events')

local tag = '{c99732}[Inf Mask]{ffffff}'
local base_color = 0xFFe69f35

function json(filePath)
    local filePath = getWorkingDirectory()..'\\config\\'..(filePath:find('(.+).json') and filePath or filePath..'.json')
    local class = {}
    if not doesDirectoryExist(getWorkingDirectory()..'\\config') then
        createDirectory(getWorkingDirectory()..'\\config')
    end
    
    function class:Save(tbl)
        if tbl then
            local F = io.open(filePath, 'w')
            F:write(encodeJson(tbl) or {})
            F:close()
            return true, 'ok'
        end
        return false, 'table = nil'
    end

    function class:Load(defaultTable)
        if not doesFileExist(filePath) then
            class:Save(defaultTable or {})
        end
        local F = io.open(filePath, 'r+')
        local TABLE = decodeJson(F:read() or {})
        F:close()
        for def_k, def_v in next, defaultTable do
            if TABLE[def_k] == nil then
                TABLE[def_k] = def_v
            end
        end
        return TABLE
    end

    return class
end

local name_file = 'InfMask.json'
local settings = json(name_file):Load({
    autoinfmask = false,
})

function main()
    while not isSampAvailable() do wait(0) end
    
    sampAddChatMessage(tag..' Скрипт загружен!', base_color)

    sampRegisterChatCommand('onmask', function()
        sendCEF('mainMenu.status|1 ')
        sendCEF('mainMenu.selectScreen|2 ')
        sendCEF('mainMenu.settings.updateValue|{"id":50,"value":true} ')
        sendCEF('mainMenu.status|0 ')
    end)

    sampRegisterChatCommand('offmask', function()
        sendCEF('mainMenu.status|1 ')
        sendCEF('mainMenu.selectScreen|2 ')
        sendCEF('mainMenu.settings.updateValue|{"id":50,"value":false} ')
        sendCEF('mainMenu.status|0 ')
    end)

    sampRegisterChatCommand('aimask', function()
        settings.autoinfmask = not settings.autoinfmask
        json(name_file):Save(settings)
        sampAddChatMessage(tag .. ' Автоматическая маска-невидимка ' .. (settings.autoinfmask and '{65d13b}включено' or '{e34040}выключено'), base_color)
    end)

    while true do
        wait(0)

    end
end

function ev.onServerMessage(color, text)
    if text:match('{DFCFCF}%[Подсказка%] {DC4747}На сервере есть инвентарь, используйте клавишу Y для работы с ним.') then
        if settings.autoinfmask then
            sendCEF('mainMenu.status|1 ')
            sendCEF('mainMenu.selectScreen|2 ')
            sendCEF('mainMenu.settings.updateValue|{"id":50,"value":true} ')
            sendCEF('mainMenu.status|0 ')
        end
    end
end

sendCEF = function(str)
    local bs = raknetNewBitStream()
    raknetBitStreamWriteInt8(bs, 220)
    raknetBitStreamWriteInt8(bs, 18)
    raknetBitStreamWriteInt16(bs, #str)
    raknetBitStreamWriteString(bs, str)
    raknetBitStreamWriteInt32(bs, 0)
    raknetSendBitStream(bs)
    raknetDeleteBitStream(bs)
end