require "luascript/script/config/gameconfig/alienMonsterCfg"
-- 异星怪兽
alienMonsterVoApi =
{
    monsterList = nil, -- 怪兽列表
    attackLevelMax = 0, -- 当前能攻打怪兽的最高等级
    mapLevelMax = 0, -- 当前地图怪兽最高等级
    attackLevelMax_kbhs = 0, -- 当前能攻打狂暴海兽的最高等级
}

-- 清理数据
function alienMonsterVoApi:clear()
    self.monsterList = nil
    self.attackLevelMax = 0
    self.mapLevelMax = 0
    self.attackLevelMax_kbhs = 0
end

-- 请求探索巨兽列表
function alienMonsterVoApi:requestMonsterList(callBack, lv, t)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            self.monsterList = sData.data.list
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:alienMonsterSearch(requestCallBack, lv, t)
end

-- 攻打怪兽
-- stillFlag:依然攻打有玩家进攻的怪兽
function alienMonsterVoApi:requestAttack(callBack, layerNum, stillFlag, targetId, monsterId, fleetTb, heroTb, equipId, planePos, equipSkillStr, atTb, times)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack()
            end
        elseif sData.ret == -30705 then -- 当前怪兽已经有人在攻打了，提示一下
            local function confirm()
                self:requestAttack(callBack, layerNum, true, targetId, monsterId, fleetTb, heroTb, equipId, planePos, equipSkillStr, atTb)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirm, getlocal("dialog_title_prompt"), getlocal("alienMonster_prompt2"), nil, layerNum + 1)
        end
    end
    socketHelper:alienMonsterAttack(requestCallBack, stillFlag, targetId, monsterId, fleetTb, heroTb, equipId, planePos, equipSkillStr, atTb, times)
end

function alienMonsterVoApi:showMonsterListSmallDialog(layerNum, parent, closeCallBack, targetLv, targetType)
    require "luascript/script/game/scene/gamedialog/nearSearch/alienMonsterListSD"
    local td = alienMonsterListSD:new()
    td:init(layerNum, parent, closeCallBack, targetLv, targetType)
end

function alienMonsterVoApi:showMonsterInfoSmallDialog(layerNum, parent, landVo)
    if self:checkOpen(true) == false then
        return
    end
    local function showDialog(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            require "luascript/script/game/scene/gamedialog/nearSearch/alienMonsterInfoSD"
            local td = alienMonsterInfoSD:new()
            td:init(layerNum, parent, landVo, sData.data)
        end
    end
    socketHelper:alienMonsterInfo(showDialog, landVo.oid)
end

-- -- 活动是否开启
function alienMonsterVoApi:checkOpen(showTips)
    if base.alienMonsterSwitch ~= 1 then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("not_open"), 28)
        end
        return false
    end
    if playerVoApi:getPlayerLevel() < alienMonsterVoApi:getConfig()["openLv"] then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tactical_lvNotEnought", {alienMonsterVoApi:getConfig()["openLv"]}), 28)
        end
        return false
    end
    return true
end

function alienMonsterVoApi:getConfig()
    return alienMonsterCfg
end

function alienMonsterVoApi:getNameAndFleetKey(key)
    local pos = string.find(key, "_")
    local name = key
    local fleetKey = "a10001"
    if pos and pos > 0 then
        name = string.sub(key, 1, pos - 1)
        fleetKey = string.sub(key, pos + 1)
    end
    return name, fleetKey
end

function alienMonsterVoApi:getMonsterCfg(key)
    local name = self:getNameAndFleetKey(key)
    return self:getConfig()["monsterList"][name]
end

-- 搜索出的异星怪兽列表
function alienMonsterVoApi:getMonsterList()
    return self.monsterList
end

-- 同步怪兽等级限制
function alienMonsterVoApi:syncMonsterLevelMax(data)
    self.attackLevelMax = data.monsterlv or self.attackLevelMax
    self.mapLevelMax = data.monsterMaxLv or self.mapLevelMax
end

-- 获取当前可攻击怪兽的最大等级
function alienMonsterVoApi:getCanAttackMonsterLevel()
    return self.attackLevelMax
end

-- 获取当前地图怪兽的最大等级
function alienMonsterVoApi:getMonsterMapLevelMax()
    return self.mapLevelMax
end

-- 获取最大可存储体力
function alienMonsterVoApi:getEnergyMax()
    return self:getConfig()["storeLimit"]
end

function alienMonsterVoApi:getMonsterNameStr(lv,monsterKey)
    local nameStr = getlocal("alienMonster_title")
    if monsterKey and string.sub(monsterKey,1,1) == "k" then
        nameStr = getlocal("activity_kbhs_title")
    end
    return nameStr .. (lv and (" "..G_LV()..lv) or "")
end

function alienMonsterVoApi:getMonsterPic(landVo, picType)
    local name, fleetKey = self:getNameAndFleetKey(landVo.name)
    local fleetId = tonumber(RemoveFirstChar(fleetKey))
    local fleetType = tonumber(tankCfg[fleetId].type)
    if picType == 1 then
        return "world_island_101_"..fleetType..".png"
    else
        return "alienMonster_icon_"..fleetType..".png"
    end
end

function alienMonsterVoApi:getRewardList(key, lv)
    local cfg = self:getMonsterCfg(key)
    local rewardTb = {}
    local canAttackMaxLv = string.sub(key,1,1) == "k" and alienMonsterVoApi:getCanAttackMonsterLv_kbhs() or alienMonsterVoApi:getCanAttackMonsterLevel()
    -- 首杀奖励
    if lv >= canAttackMaxLv and cfg.firstReward then
        local tmp = FormatItem(cfg.firstReward)
        for k, v in pairs(tmp) do
            v.monsterFirstRwd = true
            table.insert(rewardTb, v)
        end
    end
    -- 随机奖励
    local tmp = FormatItem(self:getConfig()[cfg.rewardPool][1].reward, nil, true)
    for k, v in pairs(tmp) do
        table.insert(rewardTb, v)
    end
    -- 必得奖励，可为空
    if cfg.reward then
        local tmp1 = FormatItem(cfg.reward)
        for k, v in pairs(tmp1) do
            table.insert(rewardTb, v)
        end
    end
    return rewardTb
end

function alienMonsterVoApi:getEnergyNowAndCdTime(data)
    local point, time = data.energy, 0
    if point < self:getEnergyMax() then
        if data.energycd > 0 then
            local perTime = self:getConfig()["spRecoverTime"]
            local goneTime = base.serverTime - data.energycd
            point = point + math.floor(goneTime / perTime)
            if point >= self:getEnergyMax() then
                point = self:getEnergyMax()
            else
                local recoverTime = data.energycd + (self:getEnergyMax() - data.energy) * perTime
                time = recoverTime - base.serverTime
            end
        end
    end
    return point, time
end

function alienMonsterVoApi:getBuyEnergyPrice(data)
    local canBuyTimes = self:getConfig()["vipBuySpNums"]
    if canBuyTimes - data.n > 0 then
        local priceCfg = self:getConfig()["spPrice"]
        return priceCfg[data.n + 1] or priceCfg[#priceCfg]
    else
        return - 1
    end
end

-- 怪物战斗力
function alienMonsterVoApi:getMonsterPower(key)
    local power = 0
    local cfg = self:getMonsterCfg(key)
    if cfg and cfg.power then
        power = cfg.power
    end
    return power
end

function alienMonsterVoApi:getFleetMonsterPic(fleetId)
    return "alienMonster_icon_"..tankCfg[fleetId].type..".png"
end

function alienMonsterVoApi:setCanAttackMonsterLv_kbhs(lv)
    self.attackLevelMax_kbhs = lv
end

-- 获取当前可攻击狂暴海兽的最大等级
function alienMonsterVoApi:getCanAttackMonsterLv_kbhs()
    return self.attackLevelMax_kbhs
end

function alienMonsterVoApi:getMapMonsterMaxLv_kbhs()
    return alienMonsterCfg.aMonsterMaxLevel
end

-- 包含了狂暴海兽的处理
function alienMonsterVoApi:getMonsterNameStr_new(data)
    local monsterKey, monsterLv = nil, nil
    if data then
        if data.defender then
            if data.defender.name  then
                monsterKey = data.defender.name
            end
            if data.defender.level  then
                monsterLv = tonumber(data.defender.level)
            end
        end
    end
    return self:getMonsterNameStr(monsterLv, monsterKey)
end