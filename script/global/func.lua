--退出游戏
function F_exitGame()
    if G_isIOS() == true then
        --制造错误让程序闪退
        local ccsp = CCSprite:create()
        sceneGame:addChild(ccsp)
        ccsp:release()
        ccsp:release()
    else
        deviceHelper:exitGameForAndroid()
    end
    do return end
end

--判断是否停留在游戏主基地（有些面板需要只在游戏主基地弹出）
function F_stayMainUI()
    if(newGuidMgr and newGuidMgr.isGuiding == true) or (otherGuideMgr and otherGuideMgr.isGuiding == true) or (buildingGuildMgr and buildingGuildMgr.isGuildSmallOpen == true)then
        return false
    end
    if mainUI:isVisible() == false then
        return false
    end
    if sceneController:isPortScene() and base.allShowedCommonDialog == 0 and SizeOfTable(G_SmallDialogDialogTb) == 0 then
        return true
    end
    return false
end

--获取月份的天数
function F_getMonthDays(year, month)
    local m = {[1] = 31, [3] = 31, [5] = 31, [7] = 31, [8] = 31, [10] = 31, [12] = 31}
    if m[month] then
        return m[month]
    elseif month == 2 then
        if (year % 4 == 0 and year % 100 ~= 0) or year % 400 == 0 then
            return 29
        else
            return 28
        end
    else
        return 30
    end
end

--获取指定时间为星期几
--return 1-6为周一到周六，0为周日
function F_getWeekDay(time)
    local dt = os.date("*t", time)
    local f_year, f_month, f_day = 2019, 12, 1 --2019-12-01这天为周日
    --获取当年已经过去的天数
    local passDays = 0 --不包含2019-12-01这一天
    if dt.year == f_year and dt.month == f_month then
        passDays = dt.day - f_day
    else
        passDays = 30
    end
    if dt.year - f_year > 1 then
        for y = f_year + 1, dt.year - 1 do
            if (y % 4 == 0 and y % 100 ~= 0) or y % 400 == 0 then
                passDays = passDays + 366
            else
                passDays = passDays + 365
            end
        end
    end
    if dt.year > f_year then
        for m = 1, dt.month do
            if m ~= dt.month then
                passDays = passDays + F_getMonthDays(dt.year, m)
            end
        end
        passDays = passDays + dt.day
    end
    return passDays % 7
end

function table.length(array)
    local len = 0
    if type(array) == 'table' then
        for _ in pairs(array) do
            len = len + 1
        end
    end
    
    return len
end

function table.keys(self)
    local keys = {}
    for k, _ in pairs(self) do
        table.insert(keys, k)
    end
    return keys
end

function table.values(self)
    local values = {}
    for _, v in pairs(self) do
        table.insert(values, v)
    end
    return values
end

function table.contains(self, value)
    for _, v in pairs(self) do
        if v == value then return true end
    end
    return false
end

function table.contains_key(self, key)
    for k, v in pairs(self) do
        if k == key then return true end
    end
    return false
end

function table.print(lua_table, indent)
    if type(lua_table) ~= 'table' then 
        print '------------------ptb--------------------\n'
        print (lua_table) 
        print '------------------ptb--------------------\n'
        return
    end
    indent = indent or 0
    for k, v in pairs(lua_table) do
        if type(k) == "string" then
            k = string.format("%q", k)
        end
        local szSuffix = ""
        if type(v) == "table" then
            szSuffix = "{"
        end
        local szPrefix = string.rep("    ", indent)
        formatting = szPrefix.."["..k.."]".." = "..szSuffix
        if type(v) == "table" then
            print(formatting)
            table.print(v, indent + 1)
            print(szPrefix.."},")
        else
            local szValue = ""
            if type(v) == "string" then
                szValue = string.format("%q", v)
            else
                szValue = tostring(v)
            end
            print(formatting..szValue..",")
        end
    end
end

--获取功能配置
function F_getConfig(key, active)
    local arr = string.split(key, "%.")
    if #(arr) < 1 then return nil end
    
    local rf
    if active then
        rf = require("luascript/script/config/gameconfig/activity/"..arr[1])
    else
        rf = require("luascript/script/config/gameconfig/"..arr[1])
    end
    if not rf then
        rf = _G[arr[1]]
    end
    
    if arr[2] then
        return rf[arr[2]]
    end

    return rf
end

function unrequire()
end

function string.longNumberToString(num)
    return G_getNumberString(num)
    -- local numMax = 100000000000000
    -- if tonumber(num) >= numMax then
    --     local str = string.format("%18d", num)
    --     for k = 1, 18 do
    --         local n = string.sub(str, 1, 1)
    --         if n == "0" or n == " " then
    --             str = string.sub(str, 2)
    --         else
    --             do break end
    --         end
    --     end
    --     return str
    -- end

    -- return tostring(num)
end

--判断一个数是否是浮点型
function isFloat(num)
    if string.find(tostring(num), "%.") then
        return true
    end
    return false
end

function rand(m, n)
    math.random(m,n); math.random(m,n); math.random(m,n)
    return math.random(m,n)
end