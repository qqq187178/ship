require "luascript/script/config/gameconfig/reactorCfg"

reactorVoApi =
{
    initTime = 0, -- 初始化时间
    reactorList = {}, -- 反应堆四系强度顺序 第一位最强
    totalPower = nil, -- 最强位置
    attValue = {}, -- 反应堆属性值 key=value
    propList = {}, -- 道具列表
    reactorLv = 0, -- 反应堆等级
    upgradeLv = 0, -- 反应堆改造等级
    fosterTimes = 0, -- 每日已培养次数
    fosterResetTime = 0, -- 每日培养重置时间
    shakeLvList = {0, 0, 0}, -- 共振等级
    shakeLvLimit = {0, 0, 0}, -- 共振等级上限
    reactorAddTroop = nil, -- 共振增加带兵量
}

-- 清理数据
function reactorVoApi:clear()
    self.initTime = 0
    self.reactorList = {}
    self.totalPower = nil
    self.attValue = {}
    self.propList = {}
    self.reactorLv = 0
    self.upgradeLv = 0
    self.fosterTimes = 0
    self.fosterResetTime = 0
    self.shakeLvList = {0, 0, 0}
    self.shakeLvLimit = {0, 0, 0}
end

function reactorVoApi:initData(data)
    if self:isOpen() == false then
        do return end
    end
    if data then
        if data.reactor then
            self.reactorList = data.reactor
        end
        if data.qd then
            self.totalPower = data.qd
        end
        if data.ratt then
            self.attValue = data.ratt
        end
        if data.rlv1 then
            self.reactorLv = data.rlv1
        end
        if data.rlv2 then
            self.upgradeLv = data.rlv2
            self:initShakeLvLimit()
        end
        if data.rt1 then
            self.fosterTimes = data.rt1
        end
        if data.rt2 then
            self.fosterResetTime = data.rt2
        end
        if data.gzlv then
            self.shakeLvList = data.gzlv
        end

        self.reactorAddTroop = nil -- 重置
        self.initTime = base.serverTime
    end
end

-- 请求初始化数据
function reactorVoApi:requestInitData(callBack, needCheck)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            accessoryVoApi:updateAccData(sData)
            if callBack then
                callBack(needCheck == true and sData.data.changeflag or nil)
            end
        end
    end
    socketHelper:reactorRefresh(requestCallBack)
end

-- 配件功能主界面
function reactorVoApi:showAccessoryMainDialog(layerNum)
    if self:isShow() == true then
        self:showAccessoryBuildDialog(layerNum)
    else
        accessoryVoApi:showAccessoryDialog(sceneGame, layerNum)
    end
end

-- 配件功能集合
function reactorVoApi:showAccessoryBuildDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/accessory/accessoryFuncDialog"
    local td = accessoryFuncDialog:new()
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("accessory_factory"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 反应堆主界面
function reactorVoApi:showMainDialog(layerNum)
    if playerVoApi:getPlayerLevel() < self:getOpenLevel() then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("joinNeedLv", {self:getOpenLevel()}), 28)
        do return end
    end
    local function showDialog(changeflag)
        require "luascript/script/game/scene/gamedialog/accessory/reactor/reactorMainDialog"
        local td = reactorMainDialog:new(changeflag)
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("reactor_name"), nil, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end
    self:requestInitData(showDialog, true)
end

-- 反应堆升级
function reactorVoApi:showLevelUpSmallDialog(layerNum, parent)
    if self:checkLevelMax() == true then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("reactor_prompt1"), 28)
        do return end
    end
    require "luascript/script/game/scene/gamedialog/accessory/reactor/reactorLevelUpSD"
    local td = reactorLevelUpSD:new()
    td:init(layerNum, parent)
end

-- 反应堆属性培养
function reactorVoApi:showFosterSmallDialog(layerNum, parent)
    if SizeOfTable(self.attValue) <= 0 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("reactor_fosterPrompt2"), 28)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/accessory/reactor/reactorFosterSD"
        local td = reactorFosterSD:new()
        td:init(layerNum, parent)
    end
    if base.serverTime >= self.fosterResetTime then
        self:requestInitData(showDialog)
    else
        showDialog()
    end
end

-- 反应堆属性培养结果
function reactorVoApi:showFosterResultSmallDialog(layerNum, parent, data)
    require "luascript/script/game/scene/gamedialog/accessory/reactor/reactorFosterResultSD"
    local td = reactorFosterResultSD:new()
    td:init(layerNum, parent, data)
end

-- 反应堆改造
function reactorVoApi:showUpgradeSmallDialog(layerNum, parent)
    if self:checkUnlockUpgrade() == false then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("reactor_upgradePrompt1", {self:getConfig("transformUnlockLv")}), 28)
        do return end
    end
    require "luascript/script/game/scene/gamedialog/accessory/reactor/reactorUpgradeSD"
    local td = reactorUpgradeSD:new()
    td:init(layerNum, parent)
end

-- 共振
function reactorVoApi:showShakeDialog(layerNum, parent)
    local unlockFlag, unlockLv = self:checkShakeUnlock()
    if unlockFlag == false then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("reactor_sharePrompt1", {G_LV()..unlockLv}), 28)
        do return end
    end
    require "luascript/script/game/scene/gamedialog/accessory/reactor/reactorShakeDialog"
    local td = reactorShakeDialog:new()
    td.parent = parent
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("reactor_shakeEffect"), nil, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 共振信息介绍
function reactorVoApi:showShakeInfoSmallDialog(layerNum, parent, shakeType)
    require "luascript/script/game/scene/gamedialog/accessory/reactor/reactorShakeInfoSD"
    local td = reactorShakeInfoSD:new()
    td:init(layerNum, parent, shakeType)
end

-- 共享
function reactorVoApi:showShareDialog(layerNum, parent)
    local unlockFlag, unlockLv = self:checkShareUnlock()
    if unlockFlag == false then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("reactor_sharePrompt1", {G_LV()..unlockLv}), 28)
        do return end
    end
    require "luascript/script/game/scene/gamedialog/accessory/reactor/reactorShareDialog"
    local td = reactorShareDialog:new()
    td.parent = parent
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("reactor_shareEffect"), nil, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 共享详情
function reactorVoApi:showShareInfoSmallDialog(layerNum, parent, accIdx)
    require "luascript/script/game/scene/gamedialog/accessory/reactor/reactorShareInfoSD"
    local td = reactorShareInfoSD:new()
    td:init(layerNum, parent, accIdx)
end

-- 最强位信息
function reactorVoApi:showFleetInfoSmallDialog(layerNum, parent, index)
    require "luascript/script/game/scene/gamedialog/accessory/reactor/reactorFleetInfoSD"
    local td = reactorFleetInfoSD:new()
    td:init(layerNum, parent, index)
end

function reactorVoApi:getOpenLevel()
    return self:getConfig("openLv")
end

function reactorVoApi:isShow()
    if base.reactorSwitch == 1 and playerVoApi:getPlayerLevel() >= self:getConfig("showLv") then
        return true
    else
        return false
    end
end

function reactorVoApi:isOpen()
    if base.reactorSwitch == 1 and playerVoApi:getPlayerLevel() >= self:getConfig("openLv") then
        return true
    else
        return false
    end
end

-- 获取涂装配置
function reactorVoApi:getConfig(key)
    if key then
        return reactorCfg[key]
    else
        return reacotrCfg
    end
end

-- 反应堆等级
function reactorVoApi:getReactorLv()
    return self.reactorLv
end

-- 反应堆总强度
function reactorVoApi:getPower()
    return self.totalPower
end

-- 配件总强度
function reactorVoApi:getAccessoryPower()
    local power = 0
    for k = 1, 4 do
        local key, value = self:getReactorFleet(k)
        power = power + value
    end
    return power
end

-- 配件精炼总强度
function reactorVoApi:getSuccinctPower(fleetId)
    local power = 0
    if fleetId then
        for j = 1, accessoryCfg.unLockPart do
            local accVo = accessoryVoApi:getAccessoryByPart(fleetId, j)
            if accVo then
                power = power + accVo:getGsAdd()
            end
        end
    else
        for i = 1, 4 do
            for j = 1, accessoryCfg.unLockPart do
                local accVo = accessoryVoApi:getAccessoryByPart(i, j)
                if accVo then
                    power = power + accVo:getGsAdd()
                end
            end
        end
    end
    return power
end

-- 反应堆改造等级
function reactorVoApi:getUpgradeLv()
    return self.upgradeLv
end

function reactorVoApi:checkUpgradeLvMax()
    local cfg = self:getConfig("transformList")
    if self:getUpgradeLv() >= #cfg then
        return true
    else
        return false
    end
end

function reactorVoApi:getAttMaxValue(attKey, notSymbol, wuNai)
    local cfg = self:getConfig("trainList")[attKey]
    local lv = self:getReactorLv()
    local bRet = 0
    local needLv = nil
    for k, v in pairs(cfg) do
        if lv >= v.needLv then
            bRet = v.maxValue
        else
            needLv = v.needLv
            do break end
        end
    end
    return bRet, needLv, redEquipVoApi:getEffectValueStr(attKey, bRet, notSymbol, wuNai, 6)
end

-- 获取反应堆属性值
function reactorVoApi:getAttValueAndStatus(attKey, formatFlag, notSymbol, wuNai)
    local value = self.attValue[attKey]
    local status = 0
    local tmpValue = value
    if value then
        local cfg = self:getConfig("trainList")[attKey]
        if value >= self:getAttMaxValue(attKey) then
            status = 2
        else
            status = 1
        end
        if formatFlag == true then
            value = redEquipVoApi:getEffectValueStr(attKey, value, notSymbol, wuNai, 6)
        end
    end
    return value, status, tmpValue
end

-- 获取最强战舰系(idx不为空，则对应第几强)
function reactorVoApi:getReactorFleet(idx)
    local index = idx or 1
    if self.reactorList and self.reactorList[index] then
        return self.reactorList[index][1], self.reactorList[index][2]
    end
end

-- 获取最强战舰系的强度(idx不为空，则对应第几强)
function reactorVoApi:getReactorFleetPower(idx)
    local bRet = 0
    local key, power = self:getReactorFleet(idx or 1)
    if key and power then
        bRet = power
    end
    return bRet
end

-- 获取共振强度
function reactorVoApi:getShakePower()
    local power = 0
    local cfg = self:getConfig("resonanceList")
    for k, v in pairs(cfg) do
        local tmp = v[self:getShakeLv(k)]
        if tmp then
            power = power + tmp.qdParam
        end
    end
    return power
end

-- 获取共享进度
function reactorVoApi:getSharePower()
    local shareNum = 0
    local maxNum = accessoryCfg.unLockPart * 2
    for k = 1, accessoryCfg.unLockPart do
        for kk = 1, 2 do
            if self:checkAccIdxShare(kk, k) == true then
                shareNum = shareNum + 1
            end
        end
    end
    return shareNum / maxNum
end

-- 是否解锁改造
function reactorVoApi:checkUnlockUpgrade()
    if self:getReactorLv() >= self:getConfig("transformUnlockLv") then
        return true
    else
        return false
    end
end

-- 材料道具数量
function reactorVoApi:getPropNum(key)
    local num = 0
    local id = tonumber(RemoveFirstChar(key))
    num = bagVoApi:getItemNumId(id)
    return num
end

function reactorVoApi:checkLevelMax()
    local cfg = self:getConfig("lvUpList")
    if self:getReactorLv() >= #cfg then
        return true
    else
        return false
    end
end

-- 获取升级配置
function reactorVoApi:getLvUpCfg()
    local cfg = self:getConfig("lvUpList")[self:getReactorLv() + 1]
    return cfg
end

-- 获取升级提升效果文字
function reactorVoApi:getLvUpEffectStr()
    local cfg = self:getLvUpCfg()
    local param1, param2, param3 = cfg.attrType, cfg.initValue, cfg.maxValue
    if param1 then
        param1 = G_getBuffNameById(G_getFleetBuffIndexByKey(param1))
    end
    if cfg.valueType == 1 then
        if param2 then
            param2 = (param2 * 100) .. "%%"
        end
        if param3 then
            param3 = (param3 * 100) .. "%%"
        end
    end
    return getlocal("reactor_lvUpEffect"..cfg.unlockType, {param1, param2, param3})
end

-- 今日可培养次数/最多培养次数
function reactorVoApi:getDailyFosterTimes()
    local maxTimes = self:getConfig("dailyTrainLimit")
    return maxTimes - self.fosterTimes, maxTimes
end

-- 获取改造配置
function reactorVoApi:getUpgradeCfg()
    local cfg = self:getConfig("transformList")[self:getUpgradeLv() + 1]
    return cfg
end

-- 获取改造提升效果文字
function reactorVoApi:getUpgradeEffectStr()
    local cfg = self:getUpgradeCfg()
    return getlocal("reactor_upgradeEffect"..cfg.type, {cfg.param})
end

-- 初始化共振等级上限
function reactorVoApi:initShakeLvLimit()
    self.shakeLvLimit = {0, 0, 0}
    local upLv = self:getUpgradeLv()
    local cfg = self:getConfig("resonanceList")
    for k, v in pairs(cfg) do
        for kk, vv in pairs(v) do
            if upLv >= vv.transformLv then
                self.shakeLvLimit[k] = vv.lv
            else
                do break end
            end
        end
    end
end

-- 获取共振的配置最大等级
function reactorVoApi:getShakeMaxLv(shakeType)
    local cfg = self:getConfig("resonanceList")[shakeType]
    return #cfg
end

-- 获取共振的等级
function reactorVoApi:getShakeLv(shakeType)
    return self.shakeLvList[shakeType], self.shakeLvLimit[shakeType]
end

-- 获取某个共振的属性加成
function reactorVoApi:getShakeAtt(shakeType, lv)
    local attData = {}
    local cfg = self:getConfig("resonanceList")[shakeType]
    local tmp = cfg[lv]
    if tmp then
        for kk, vv in pairs(tmp.attr) do
            attData[kk] = vv
        end
    end
    return attData
end

-- 获取所有共振的总属性加成
function reactorVoApi:getAllShakeAtt()
    local cfg = self:getConfig("resonanceList")
    local attData = {}
    -- 十维属性全展示,值为0
    for k, v in pairs(cfg) do
        local tmp = v[#v]
        if tmp then
            for kk, vv in pairs(tmp.attr) do
                attData[kk] = 0
            end
        end
    end
    for k, v in pairs(cfg) do
        local tmp = v[self:getShakeLv(k)]
        if tmp then
            for kk, vv in pairs(tmp.attr) do
                if attData[kk] then
                    attData[kk] = attData[kk] + vv
                else
                    attData[kk] = vv
                end
            end
        end
    end
    return attData
end

-- 获得某个共振的效果（先手、带兵量和技能）
function reactorVoApi:getShakeEffect(shakeType, lv, needShowZero)
    local effect, skill, effectUnlock = {}, {}, {}
    local cfg = self:getConfig("resonanceList")[shakeType]
    local tmp = cfg[lv]
    if tmp then -- 当前有技能生效
        if tmp.effect then
            for kk, vv in pairs(tmp.effect) do
                effect[kk] = vv
            end
        end
        if tmp.skill then
            for kk, vv in pairs(tmp.skill) do
                skill[kk] = vv
            end
        end
    end
    if needShowZero == true then -- 0级用1级配置
        if SizeOfTable(effect) <= 0 and SizeOfTable(skill) <= 0 then
            for k, v in pairs(cfg) do
                if v.effect then
                    for kk, vv in pairs(v.effect) do
                        effect[kk] = 0
                        effectUnlock[kk] = {vv, v.lv}
                    end
                    do break end
                end
            end
            for k, v in pairs(cfg) do
                if v.skill then
                    for kk, vv in pairs(v.skill) do
                        skill[kk] = 0
                    end
                    do break end
                end
            end
        end
    end
    return effect, skill, effectUnlock
end

-- 获得所有共振的效果（先手、带兵量和技能）
function reactorVoApi:getAllShakeEffect()
    local effect = {}
    local skill = {}
    local cfg = self:getConfig("resonanceList")
    for k, v in pairs(cfg) do
        local tmp = v[self:getShakeLv(k)]
        if tmp then
            if tmp.effect then
                for kk, vv in pairs(tmp.effect) do
                    if effect[kk] then
                        effect[kk] = effect[kk] + vv
                    else
                        effect[kk] = vv
                    end
                end
            end
            if tmp.skill then
                for kk, vv in pairs(tmp.skill) do
                    if skill[kk] and skill[kk] < vv then
                        skill[kk] = vv
                    else
                        skill[kk] = vv
                    end
                end
            end
        end
    end
    return effect, skill
end

-- 获取共振增加的带兵量
function reactorVoApi:getShakeAddTroops()
    if self.reactorAddTroop == nil then
        self.reactorAddTroop = self:getAllShakeEffect().add or 0
    end
    return self.reactorAddTroop
end

-- 共振技能配置
function reactorVoApi:getSkillCfg(key, lv)
    local cfg = self:getConfig("skillList")[key]
    if lv then
        return cfg[lv]
    else
        return cfg
    end
end

-- 共振技能描述
-- 如果lv为0，说明技能未解锁，属性显示1级的
function reactorVoApi:getSkillDesc(key, lv)
    local level = 1
    if lv > 0 then
        level = lv
    end
    local cfg = self:getSkillCfg(key, level)
    local paramTb = {}
    local index = 1
    if cfg.tid then
        paramTb[index] = getlocal("accessory_techName_"..cfg.tid)
    end
    if cfg.param and cfg.paramType then
        for k, v in pairs(cfg.param) do
            paramTb[index + k] = cfg.paramType[k] == 1 and v * 100 or v
        end
    end
    local bRet = getlocal("reactor_skillName_"..key, paramTb)
    if lv <= 0 then
        bRet = bRet .. "  " .. getlocal("ac_zjdz_lab5", {getlocal("reactor_shakeLvActive", {G_LV()..cfg.needTransformLv})})
    end
    return bRet
end

-- 配件是否共享强化或改造
-- fleetId：非nil，则代表查看此舰队是否享受别人的共享
function reactorVoApi:checkAccIdxShare(shareType, accIdx)
    local cfg = self:getConfig("shareList")[shareType][accIdx]
    if self:getUpgradeLv() >= cfg.transformLv then
        return true
    else
        return false, cfg.transformLv
    end
end

-- 获取最强配件的舰队id(1,2,3,4)
function reactorVoApi:getBestAccFleet(number)
    local fleetId
    if self:checkUnlockUpgrade() == true then
        local bestFleet = self:getReactorFleet(1)
        if bestFleet then
            fleetId = bestFleet
            if number == true then
                fleetId = tonumber(RemoveFirstChar(fleetId))
            end
        end
    end
    return fleetId
end

-- 获取配件共享状态
function reactorVoApi:checkAccShareStatus(fleetId, accIdx)
    local status = 0
    if self:isOpen() == true then
        local bestFleetId = self:getBestAccFleet(true)
        if bestFleetId == fleetId then
            if self:checkAccIdxShare(1, accIdx) == true then
                status = 1 -- 共享给别人
            end
        else
            if bestFleetId and accessoryVoApi:getAccessoryByPart(bestFleetId, accIdx) ~= nil then
                if self:checkAccIdxShare(1, accIdx, fleetId) == true then
                    status = 2 -- 受别人共享
                end
            end
        end
    end
    return status
end

function reactorVoApi:getReactorIconAndEffect(parent, posX, posY, scale)
    
    scale = scale or 1
    
    local actionSp = CCSprite:createWithSpriteFrameName("reactor_iconAction1.png")
    actionSp:setPosition(posX, posY)
    actionSp:setScale(scale)
    parent:addChild(actionSp)
    
    local pfAction = G_getImageSequenceAnimate("reactor_iconAction", 1, 20, 0.1, true)
    actionSp:runAction(pfAction)
    
    local lightSp = CCSprite:createWithSpriteFrameName("reactor_iconLight1.png")
    lightSp:setScale(2 * scale)
    lightSp:setPosition(posX, posY)
    parent:addChild(lightSp)
    
    G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
    
    local pfAction = G_getImageSequenceAnimate("reactor_iconLight", 1, 20, 0.1, true)
    lightSp:runAction(pfAction)
end

-- 升级或改造特效
function reactorVoApi:playOperateActionTip(parent, strIdx, sx, sy)
    local sp = G_addSp(parent, ccp(sx, sy), "ai_tp_bkg.png", {anchorCcp = ccp(0.5, 0.5), childNum = 10})
    local showStr = getlocal("reactor_operateTip"..strIdx)
    local lb = G_addLb(sp, ccp(G_getW(sp) * 0.5, G_getH(sp) * 0.5), showStr, G_getLS(30, 22), {anchorCcp = ccp(0.5, 0.5)})
    E_fadeIn(sp, 0.5, nil)
    E_fadeIn(lb, 0.5, nil)
    
    G_addOneEff(parent, ccp(sx, sy), 10, "ai_level_eff", {childNum = 12, delay = 0.07, isOne = true, scale = 2})
    
    local function hideFun(...)
        E_fadeOut(sp, 0.5, nil)
        E_fadeOut(lb, 0.5, nil)
    end
    E_dealyFun(sp, 1.5, hideFun)
end

function reactorVoApi:checkShakeUnlock()
    local unlockLv = self:getConfig("resonanceUnlockLv")
    if self:getUpgradeLv() >= unlockLv then
        return true
    else
        return false, unlockLv
    end
end

function reactorVoApi:checkShareUnlock()
    local unlockLv = self:getConfig("shareUnlockLv")
    if self:getUpgradeLv() >= unlockLv then
        return true
    else
        return false, unlockLv
    end
end

-- 根据配件数据获取受共享的等级
function reactorVoApi:getLvByAccData(fleetId, accIdx, shareType, lv)
    local level = lv
    local isSharing = false
    -- 享受别人的
    if self:checkAccShareStatus(fleetId, accIdx) == 2 then
        local bestFleetId = self:getBestAccFleet(true)
        if bestFleetId then
            local bestVo = accessoryVoApi:getAccessoryByPart(bestFleetId, accIdx)
            if bestVo then
                level = shareType == 1 and bestVo.lv or bestVo.rank
                isSharing = true
            end
        end
    end
    return level, isSharing
end

-- 获取配件反应堆的加成属性 培养：四维  共振：十维
function reactorVoApi:getFleetAddAtt()
    local fosterAtt = G_clone(self.attValue)
    local shakeAtt = self:getAllShakeAtt() or {}
    for k, v in pairs(fosterAtt) do
        if shakeAtt[k] then
            shakeAtt[k] = shakeAtt[k] + v
        else
            shakeAtt[k] = v
        end
    end
    return shakeAtt
end



