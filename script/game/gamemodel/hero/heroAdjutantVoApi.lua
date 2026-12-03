heroAdjutantVoApi = {
    adjutantTb = {}, --已激活的将领副官数据
    adjutantStoreTb = {}, --副官仓库数据

    lotteryFree = 0, -- 已经免费抽奖次数
    lotteryFreeTime = 0, -- 上一次免费抽检时间戳
    lotteryBoxTimes = 0, -- 累积抽奖次数,领取一次扣除数值
    lotteryTenTimes = 0, -- 当前抽奖次数，达到十次之后清零
    lotteryDayTimes = 0, -- 一天内的抽奖次数

    achieveList = {}, -- 连锁效果

    propList=nil, -- 相关道具数量
}

function heroAdjutantVoApi:clear()
    self.adjutantTb = {}
    self.adjutantStoreTb = {}
    self.achieveList = {}
    self:resetLotteryNum()
    self.propList = nil
end

function heroAdjutantVoApi:getAdjutantCfg()
    local adjutantCfg = G_requireLua("config/gameconfig/adjutant")
    return adjutantCfg
end

function heroAdjutantVoApi:getOpenLv()
    local adjutantCfg = self:getAdjutantCfg()
    if adjutantCfg and adjutantCfg.openLv then
        return adjutantCfg.openLv
    end
    return 0
end

function heroAdjutantVoApi:isOpen()
    if base.adjSwitch == 1 and playerVoApi:getPlayerLevel() >= self:getOpenLv() then
        return true
    end
    return false
end

function heroAdjutantVoApi:initData(data)
    if data then
        if data.adjutant then
            self.adjutantTb = {}
            for k, v in pairs(data.adjutant) do
                self.adjutantTb[k] = {}
                for kk, vv in pairs(v) do
                    local adjId, adjLv
                    if type(vv[3]) == "table" then
                        for kkk, vvv in pairs(vv[3]) do
                            adjId = kkk
                            adjLv = vvv
                        end
                    end
                    self.adjutantTb[k][kk] = {--k:将领id，kk:副官槽位索引
                        vv[1], --激活状态
                        vv[2], --消耗经验
                        adjId, --装配的副官id
                        adjLv, --装配的副官等级
                    }
                end
            end
        end
        if data.alladj then
            self.adjutantStoreTb = {}
            for k, v in pairs(data.alladj) do
                table.insert(self.adjutantStoreTb, {
                    k, --副官id
                    v --副官数量
                })
            end
        end
        if data.adjlottery then -- 招募副官基础数据
            self.lotteryFree = data.adjlottery.f or 0
            self.lotteryFreeTime = data.adjlottery.t or 0
            self.lotteryBoxTimes = data.adjlottery.ln or 0
            self.lotteryTenTimes = data.adjlottery.cn or 0
            self.lotteryDayTimes = data.adjlottery.dn or 0
        end
        if data.achieve then
            self.achieveList = data.achieve
        end

        -- 道具数量
        if data.wnsp and type(data.wnsp) == "table" then
            self.propList = {
                p1=0,
                p2=0
            }
            local adjutantCfg = self:getAdjutantCfg()
            for k, v in pairs(data.wnsp) do
                if k == adjutantCfg["funcPropsS"][1][1] then
                    self.propList["p1"] = v
                elseif k == adjutantCfg["funcPropsS"][2][1] then
                    self.propList["p2"] = v
                end
            end
        end
    end
end

function heroAdjutantVoApi:getAdjutantCfgData(adjId)
    if adjId == nil then
        return
    end
    local adjutantCfg = self:getAdjutantCfg()
    local adjCfgData = adjutantCfg.adjutantList[adjId]
    return adjCfgData
end

--获取副官数据
--@ hid : 将领ID
function heroAdjutantVoApi:getAdjutant(hid)
    if self.adjutantTb then
        return self.adjutantTb[hid]
    end
end

--获取副官仓库数据
function heroAdjutantVoApi:getAdjutantStoreTb()
    if self.adjutantStoreTb then
        local function sortFunc(a, b)
            local acfg, bcfg = self:getAdjutantCfgData(a[1]), self:getAdjutantCfgData(b[1])
            local aw = acfg.order * 10000 + (100 - tonumber(RemoveFirstChar(a[1]))) * 100
            local bw = bcfg.order * 10000 + (100 - tonumber(RemoveFirstChar(b[1]))) * 100
            if aw < bw then
                return true
            end
            return false
        end
        table.sort(self.adjutantStoreTb, sortFunc)
        return self.adjutantStoreTb
    end
end

--获取可装配的副官数据
function heroAdjutantVoApi:getAdjutantCanEquipData(heroVo)
    local storeTb = self:getAdjutantStoreTb()
    if storeTb then
        local adjTb = {}
        for k, v in pairs(storeTb) do
            if self:isEquip(heroVo.hid, v[1]) == false then
                local adjCfgData = self:getAdjutantCfgData(v[1])
                if heroVo.productOrder >= adjCfgData.heroStarLv then
                    table.insert(adjTb, v)
                end
            end
        end
        local function sortFunc(a, b)
            local acfg, bcfg = self:getAdjutantCfgData(a[1]), self:getAdjutantCfgData(b[1])
            local aw = acfg.order * 10000 + (100 - tonumber(RemoveFirstChar(a[1]))) * 100
            local bw = bcfg.order * 10000 + (100 - tonumber(RemoveFirstChar(b[1]))) * 100
            if aw < bw then
                return true
            end
            return false
        end
        table.sort(adjTb, sortFunc)
        return adjTb
    end
end

--获取可更换的副官数据（更换备选区数据）
function heroAdjutantVoApi:getAdjutantCanChangeData(heroVo, adjLv)
    local storeTb = self:getAdjutantStoreTb()
    if storeTb then
        local adjTb = {}
        for k, v in pairs(storeTb) do
            if self:isEquip(heroVo.hid, v[1]) == false then
                local adjCfgData = self:getAdjutantCfgData(v[1])
                if heroVo.productOrder >= adjCfgData.heroStarLv and adjCfgData.lvMax >= adjLv then
                    table.insert(adjTb, v)
                end
            end
        end
        local function sortFunc(a, b)
            local acfg, bcfg = self:getAdjutantCfgData(a[1]), self:getAdjutantCfgData(b[1])
            local aw = acfg.order * 10000 + (100 - tonumber(RemoveFirstChar(a[1]))) * 100
            local bw = bcfg.order * 10000 + (100 - tonumber(RemoveFirstChar(b[1]))) * 100
            if aw < bw then
                return true
            end
            return false
        end
        table.sort(adjTb, sortFunc)
        return adjTb
    end
end

--获取激活副官槽位消耗的材料
function heroAdjutantVoApi:getActiveCostAdjutants()
    if self.adjutantStoreTb then
        local storeTb = G_clone(self.adjutantStoreTb)
        local function sortFunc(a, b)
            local acfg, bcfg = self:getAdjutantCfgData(a[1]), self:getAdjutantCfgData(b[1])
            local aw = acfg.order * 10000 + (100 - tonumber(RemoveFirstChar(a[1]))) * 100
            local bw = bcfg.order * 10000 + (100 - tonumber(RemoveFirstChar(b[1]))) * 100
            if aw > bw then
                return true
            end
            return false
        end
        table.sort(storeTb, sortFunc)
        return storeTb
    end
    return {}
end

--判断adjId的副官是否已经装配
function heroAdjutantVoApi:isEquip(hid, adjId)
    local adjData = self:getAdjutant(hid)
    if adjData then
        for k, v in pairs(adjData) do
            if adjId == v[3] then
                return true
            end
        end
    end
    return false
end

--判断将领副官的adjPoint槽位是否激活
function heroAdjutantVoApi:isActivate(hid, adjPoint)
    local adjData = self:getAdjutant(hid)
    if adjData and adjData[adjPoint] then
        return (adjData[adjPoint][1] == 1)
    end
    return false
end

--判断该将领是否可以装配副官
function heroAdjutantVoApi:isCanEquipAdjutant(heroVo)
    if heroVo then
        return (heroVo.productOrder >= 3)
    end
    return false
end

--激活副官接口
--@ hid:将领id， adjPoint:要激活的副官槽位索引， costProps:激活所消耗的道具[道具id=数量,...]
function heroAdjutantVoApi:requestActivate(callback, hid, adjPoint, costProps)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData and sData.data then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                if sData.data.hero then
                    self:initData(sData.data.hero)
                end
                if callback then
                    callback()
                end
            end
        end
    end
    socketHelper:adjActivate(socketCallback, hid, adjPoint, costProps)
end

--装配或替换副官接口
--@ hid:将领id， adjPoint:要装备或替换的副官槽位索引， adjId:要装配或替换的副官id
function heroAdjutantVoApi:requestEquip(callback, hid, adjPoint, adjId)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData and sData.data then
                if sData.data.hero then
                    self:initData(sData.data.hero)
                end
                if callback then
                    callback()
                end
            end
        end
    end
    socketHelper:adjEquip(socketCallback, hid, adjPoint, adjId)
end

--升级副官接口
--@ hid:将领id， adjPoint:要升级的副官槽位索引
function heroAdjutantVoApi:requestUpgrade(callback, hid, adjPoint)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData and sData.data then
                if sData.data.hero then
                    self:initData(sData.data.hero)
                end
                if callback then
                    callback()
                end
            end
        end
    end
    socketHelper:adjUpgrade(socketCallback, hid, adjPoint)
end

--显示副官操作界面
function heroAdjutantVoApi:showAdjutantInfoDialog(layerNum, heroVo, parent)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantInfoDialog"
    local td = heroAdjutantInfoDialog:new(layerNum, heroVo, parent)
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("heroAdjutant_title"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

--显示副官仓库界面
function heroAdjutantVoApi:showAdjutantStoreDialog(layerNum, showType, heroVo, adjPoint)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantStoreDialog"
    local td = heroAdjutantStoreDialog:new(layerNum, showType, heroVo, adjPoint)
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("accessory_title_3"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

--显示副官更换界面
function heroAdjutantVoApi:showAdjutantChangeDialog(layerNum, heroVo, adjPoint)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantChangeDialog"
    local td = heroAdjutantChangeDialog:new(layerNum, heroVo, adjPoint)
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("armorMatrix_change"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 招募副官界面
function heroAdjutantVoApi:showAdjutantGetDialog(layerNum)
    heroVoApi:showHeroGetDialog(layerNum)
end

-- 连锁效果界面
function heroAdjutantVoApi:showAdjutantLinkDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantLinkDialog"
    local td = heroAdjutantLinkDialog:new()
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("adjutant_link_title"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

--显示副官详情(小弹板)
function heroAdjutantVoApi:showInfoSmallDialog(layerNum, params)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantSmallDialog"
    heroAdjutantSmallDialog:showInfoDialog(layerNum, getlocal("heroAdjutant_detailsText"), params)
end

--显示副官激活(小弹板)
function heroAdjutantVoApi:showActivateSmallDialog(layerNum, params)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantSmallDialog"
    heroAdjutantSmallDialog:showActivateDialog(layerNum, getlocal("activation"), params)
end

--显示副官激活的批量操作(小弹板)
function heroAdjutantVoApi:showBatchActivateSmallDialog(layerNum, params)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantSmallDialog"
    heroAdjutantSmallDialog:showBatchActivateDialog(layerNum, getlocal("heroAdjutant_batchOperation"), params)
end

--显示副官升级(小弹板)
function heroAdjutantVoApi:showUpgradeSmallDialog(layerNum, params)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantSmallDialog"
    heroAdjutantSmallDialog:showUpgradeDialog(layerNum, getlocal("upgradeBuild"), params)
end

--显示副官额外属性(小弹板)
function heroAdjutantVoApi:showExtraPropertySmallDialog(layerNum, params)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantSmallDialog"
    heroAdjutantSmallDialog:showExtraPropertyDialog(layerNum, getlocal("heroAdjutant_extraEffect"), params)
end

-- 招募副官 奖励预览
function heroAdjutantVoApi:showRewardDisplaySmallDialog(layerNum,parent,callBack)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantRewardDisplaySD"
    local td=heroAdjutantRewardDisplaySD:new()
    td:init(layerNum,parent,callBack)
end

function heroAdjutantVoApi:getAdjutantIcon(adjId, isActivate, bigBgFlag, callback, isShowLens, adjPoint, showLv)
    local iconBgImage, iconBigBgImage = "adj_iconBg_lock.png", "adj_bigBg_lock.png"
    local adjName, iconImage, quality, stateSp, levelBgImage
    if adjId then
        local adjCfgData = self:getAdjutantCfgData(adjId)
        adjName = adjCfgData.name
        iconImage = adjCfgData.icon
        quality = adjCfgData.quality
        iconBigBgImage = "adj_bigBg_default.png"
        if quality == 2 then
            iconBgImage = "adj_iconBg_green.png"
            -- iconBigBgImage = "adj_bigBg_green.png"
            levelBgImage = "adj_levelBg_green.png"
        elseif quality == 3 then
            iconBgImage = "adj_iconBg_blue.png"
            -- iconBigBgImage = "adj_bigBg_blue.png"
            levelBgImage = "adj_levelBg_blue.png"
        elseif quality == 4 then
            iconBgImage = "adj_iconBg_purple.png"
            -- iconBigBgImage = "adj_bigBg_purple.png"
            levelBgImage = "adj_levelBg_purple.png"
        elseif quality == 5 then
            iconBgImage = "adj_iconBg_orange.png"
            -- iconBigBgImage = "adj_bigBg_orange.png"
            levelBgImage = "adj_levelBg_orange.png"
        end
    else
        if isActivate == true then
            stateSp = CCSprite:createWithSpriteFrameName("adj_icon_add.png")
            stateSp:setScale(2)
        else
            stateSp = CCSprite:createWithSpriteFrameName("medal_lock.png")
            stateSp:setScale(2.2)
        end
        stateSp:setTag(502)
    end
    -- print("levelBgImage",levelBgImage,adjId)
    local iconBg = LuaCCSprite:createWithSpriteFrameName(iconBgImage, function(...) if callback then callback(...) end end)
    if iconImage then
        local icon = CCSprite:createWithSpriteFrameName(iconImage)
        icon:setPosition(iconBg:getContentSize().width / 2, iconBg:getContentSize().height / 2)
        iconBg:addChild(icon)
        if isShowLens == true then 
            local lensSp = CCSprite:createWithSpriteFrameName("datebaseShow2.png")
            lensSp:setScale(1.5)
            lensSp:setAnchorPoint(ccp(1, 0))
            lensSp:setPosition(iconBg:getContentSize().width - 10, 10)
            iconBg:addChild(lensSp)
        end
    end
    if adjPoint then
        local pointLb = GetTTFLabel(tostring(adjPoint), 30)
        pointLb:setAnchorPoint(ccp(0, 1))
        pointLb:setPosition(22, iconBg:getContentSize().height-10)
        pointLb:setColor(G_ColorBlack)
        iconBg:addChild(pointLb,1)
    end

    -- 角标
    if showCornerICon == true or showCornerICon == nil then
        local adjCfg = self:getAdjutantCfgData(adjId)
        if adjCfg and adjCfg.isSuper == 1 then
            G_addSp(iconBg, ccp(G_getW(iconBg) - 15, G_getH(iconBg) - 15), "adj_cornerIcon.png" , {scale=1, anchorCcp=ccp(1, 1)})
        end
    end

    if bigBgFlag == true then
        local iconBigBg = LuaCCSprite:createWithSpriteFrameName(iconBigBgImage, function(...) if callback then callback(...) end end)
        iconBg:setAnchorPoint(ccp(0.5, 1))
        iconBg:setPosition(iconBigBg:getContentSize().width / 2, iconBigBg:getContentSize().height - 20)
        iconBigBg:addChild(iconBg)
        if stateSp then
            stateSp:setPosition(iconBg:getPositionX(), iconBg:getPositionY() - iconBg:getContentSize().height / 2)
            iconBigBg:addChild(stateSp)
        end
        if adjName then
            local nameLb = GetTTFLabelWrap(getlocal(adjName), G_getLS(30,24), CCSizeMake(iconBigBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nameLb:setPosition(iconBigBg:getContentSize().width / 2, 90)
            iconBigBg:addChild(nameLb)
        end
        if levelBgImage then
            local levelBg = LuaCCScale9Sprite:createWithSpriteFrameName(levelBgImage, CCRect(2, 2, 1, 1), function()end)
            levelBg:setContentSize(CCSizeMake(277,40))
            levelBg:setAnchorPoint(ccp(1, 0))
            levelBg:setPosition(iconBigBg:getContentSize().width + 10, 10)
            iconBigBg:addChild(levelBg)
            levelBg:setTag(501)
            levelBg:setOpacity(0)

            if showLv ~= nil then
                self:setAdjLevel(iconBigBg, adjId, showLv)
            end
        end
        return iconBigBg
    else
        if stateSp then
            stateSp:setPosition(iconBg:getContentSize().width / 2, iconBg:getContentSize().height / 2)
            iconBg:addChild(stateSp)
        end
    end

    return iconBg
end

function heroAdjutantVoApi:setAdjLevel(adjIcon, adjId, adjCurLv)
    if tolua.cast(adjIcon, "CCSprite") then
        local levelBg = tolua.cast(adjIcon:getChildByTag(501), "CCSprite")
        if adjCurLv and levelBg then
            local adjCfgData = self:getAdjutantCfgData(adjId)
            local levelLb = GetTTFLabel(getlocal("fightLevel", {adjCurLv}) .. "/" .. getlocal("fightLevel", {adjCfgData.lvMax}), 30, true)
            levelLb:setAnchorPoint(ccp(0.5, 0.5))
            levelLb:setPosition(levelBg:getContentSize().width/2, levelBg:getContentSize().height / 2+2)
            levelBg:addChild(levelLb)
        end
    end
end

function heroAdjutantVoApi:getAdjutantQualityColor(quality)
    if quality == 2 then --绿
        return ccc3(178, 255, 191)
    elseif quality == 3 then --蓝
        return ccc3(178, 237, 255)
    elseif quality == 4 then --紫
        return ccc3(211, 161, 251)
    elseif quality == 5 then --橙
        return ccc3(237, 162, 65)
    end
    return ccc3(218, 217, 214) --灰
end

function heroAdjutantVoApi:getAdjutantName(adjId)
    if adjId == nil then
        return
    end
    local adjutantCfg = self:getAdjutantCfg()
    local adjCfgData = adjutantCfg.adjutantList[adjId]
    return adjCfgData.name
end

function heroAdjutantVoApi:getAdjutantImage(adjId)
    if adjId == nil then
        return
    end
    local adjutantCfg = self:getAdjutantCfg()
    local adjCfgData = adjutantCfg.adjutantList[adjId]
    return adjCfgData.icon
end

function heroAdjutantVoApi:getAdjutantDesc(adjId, adjLv)
    if adjId == nil then
        return
    end
    local adjutantCfg = self:getAdjutantCfg()
    local adjCfgData = adjutantCfg.adjutantList[adjId]
    local descStr = getlocal(adjCfgData.desc, {self:getAdjutantProperty(adjId, adjLv) .. "%"})
    if adjCfgData.attType == "arp" or adjCfgData.attType == "armor" then
        descStr = getlocal(adjCfgData.desc, {self:getAdjutantProperty(adjId, adjLv)})
    end
    return descStr
end

function heroAdjutantVoApi:getAdjutantProperty(adjId, adjLv)
    if adjId == nil then
        return
    end
    local adjutantCfg = self:getAdjutantCfg()
    local adjCfgData = adjutantCfg.adjutantList[adjId]
    if adjCfgData.attValuePerLv[adjLv or 1] == nil then
        return "0%"
    end
    -- return (adjCfgData.attValuePerLv[adjLv or 1] .. "%")

    local attValue = adjCfgData.attValuePerLv[adjLv or 1]
    local attValueStr = (attValue .. "%")
    if adjCfgData.attType == "arp" or adjCfgData.attType == "armor" then
        attValueStr = attValue
    end
    return attValueStr
end

--获取副官的数量
function heroAdjutantVoApi:getAdjutantNum(adjId)
    if self.adjutantStoreTb then
        for k, v in pairs(self.adjutantStoreTb) do
            if v[1] == adjId then
                return v[2]
            end
        end
    end
    return 0
end

--设置副官的数量
function heroAdjutantVoApi:setAdjutantNum(adjId,num)
    local sortnum = 0
    if self.adjutantStoreTb then
        for k, v in pairs(self.adjutantStoreTb) do
            if v[1] == adjId then
                v[2] =v[2] + num
            else
                sortnum = sortnum + 1
            end
        end
        if sortnum == SizeOfTable(self.adjutantStoreTb) then
            table.insert(self.adjutantStoreTb, {
                    adjId, --副官id
                    num --副官数量
                })
        end
    end
end

--获取副官升级消耗的物品 flag:是否越级
function heroAdjutantVoApi:getAdjutantUpgradeItem(adjId, adjLv, flag)
    if adjId == nil then
        return
    end
    local adjutantCfg = self:getAdjutantCfg()
    local adjCfgData = adjutantCfg.adjutantList[adjId]
    local itemTb
    if flag == true then
        itemTb = {}
        for i = 1, adjLv do
            local upgradeNeed = adjCfgData.upgradeNeed[i]
            if upgradeNeed then
                for k, v in pairs(upgradeNeed) do
                    if itemTb[k] == nil then
                        itemTb[k] = {}
                    end
                    for m, n in pairs(v) do
                        itemTb[k][m] = (itemTb[k][m] or 0) + n
                    end
                end
            end
        end
    else
        itemTb = adjCfgData.upgradeNeed[adjLv + 1]
    end
    if itemTb then
        return FormatItem(itemTb)
    end
end

--获取副官兑换消耗的物品 flag:是否越级
function heroAdjutantVoApi:getAdjutantExchangeItem(adjId, adjLv, flag)
    if adjId == nil then
        return
    end
    local adjutantCfg = self:getAdjutantCfg()
    local adjCfgData = adjutantCfg.adjutantList[adjId]
    local itemTb
    if flag == true then
        itemTb = {}
        for i = 1, adjLv do
            local exchangeNeed = adjCfgData.exchangeNeed[i]
            if exchangeNeed then
                for k, v in pairs(exchangeNeed) do
                    if itemTb[k] == nil then
                        itemTb[k] = {}
                    end
                    for m, n in pairs(v) do
                        itemTb[k][m] = (itemTb[k][m] or 0) + n
                    end
                end
            end
        end
    else
        itemTb = adjCfgData.exchangeNeed[adjLv + 1]
    end
    local costCfg = adjutantCfg.exchangeCost
    local gemsCost = costCfg[adjCfgData.quality - 1] or 0
    if itemTb then
        return FormatItem(itemTb), gemsCost
    end
end

--获取将领副官升级到当前等级所需的副官数量
function heroAdjutantVoApi:getAdjutantTotalNum(adjId, adjLv)
    if adjId ==nil then
        return
    end
    local adjutantCfg = self:getAdjutantCfg()
    local adjCfgData = adjutantCfg.adjutantList[adjId]
    local num = 0
    for i=1,adjLv  do
        local upgradeNeed = adjCfgData.upgradeNeed[i]
        local upgradeNeedTb = FormatItem(upgradeNeed)
        for k,v in pairs(upgradeNeedTb) do
            if v.type == "adj" and v.eType == "j" then
                num = num+v.num
            end
        end
    end
    return num
end

--获取返还原将领副官的比率（{品质,等级,比例}--A替换B，A的品质满足{品质}，B的等级≥{等级}，则返还B的比例={比例}）
function heroAdjutantVoApi:returnAdjutantRate( ... )
    local adjutantCfg = self:getAdjutantCfg()
    local adjCfgData = adjutantCfg.exchangeRule
    return adjCfgData[1],adjCfgData[2],adjCfgData[3]
end

-- 判断某个副官是不是已经装配以及已经装配的该副官的最高等级
function heroAdjutantVoApi:getAdjMaxLv(aid)
    local equipFlag = false
    local maxLv = 0
    local adjInfo
    for k, v in pairs(self.adjutantTb) do -- k 将领id
        local hid = k
        for kk, vv in pairs(v) do -- kk 槽位索引
            if vv[3] == aid then
                equipFlag = true
                if vv[4] > maxLv then
                    maxLv = vv[4]
                    adjInfo = vv
                end
            end
        end
    end
    return equipFlag, adjInfo, maxLv
end

--获取将领副官的总等级
function heroAdjutantVoApi:getAdjutantTotalLevel(hid)
    local adjTotalLv = 0
    local adjData = self:getAdjutant(hid)
    if adjData then
        for k, v in pairs(adjData) do
            local adjCurLv = v[4] or 0
            adjTotalLv = adjTotalLv + adjCurLv
        end
    end
    return adjTotalLv
end

function heroAdjutantVoApi:getPropertyCfg(propName, value)
    local propertyCfg = {
        atk = {icon = "attributeARP.png", name = getlocal("dmg") .. (value and ("+" .. value .. "%") or ""), sort = 1}, --增加伤害
        hlp = {icon = "attributeArmor.png", name = getlocal("hlp") .. (value and ("+" .. value .. "%") or ""), sort = 1}, --减少伤害
        hit = {icon = "skill_01.png", name = getlocal("sample_skill_name_101") .. (value and ("+" .. value .. "%") or ""), sort = 1}, --命中
        eva = {icon = "skill_02.png", name = getlocal("sample_skill_name_102") .. (value and ("+" .. value .. "%") or ""), sort = 1}, --闪避
        cri = {icon = "skill_03.png", name = getlocal("sample_skill_name_103") .. (value and ("+" .. value .. "%") or ""), sort = 1}, --暴击
        res = {icon = "skill_04.png", name = getlocal("sample_skill_name_104") .. (value and ("+" .. value .. "%") or ""), sort = 1}, --抗暴
        first = {icon = "positiveHead.png", name = getlocal("firstValue") .. (value and ("+" .. value) or ""), sort = 100}, --先手值
        exploit = {name = getlocal("heroAdjutant_extraProperty1", {value}), sort = 101}, --将领功勋技能等级上限提升
        skill = {name = getlocal("heroAdjutant_extraProperty2", {value}), sort = 102}, --将领常规技能等级上限提升
    }
    return propertyCfg[propName]
end

--获取副官额外属性
--propType 1=增加属性值，2=将领功勋技能等级上限提升5级，3=将领常规技能等级上限提升5级
function heroAdjutantVoApi:getExtraProperty(hid, propType)
    local adjTotalLv = self:getAdjutantTotalLevel(hid)
    local adjCfg = self:getAdjutantCfg()
    local tempTb = {}
    for k, v in pairs(adjCfg.chainEffectList) do
        if adjTotalLv >= v.totalLv then
            if v.type == 1 and v.type == (propType or 1) then
                for m, n in pairs(v.value) do
                    tempTb[m] = (tempTb[m] or 0) + n
                end
            elseif v.type == 2 and v.type == (propType or 2) then
                tempTb["exploit"] = (tempTb["exploit"] or 0) + v.value
            elseif v.type == 3 and v.type == (propType or 3) then
                tempTb["skill"] = (tempTb["skill"] or 0) + v.value
            end
        end
    end
    local propTb = {}
    for key, value in pairs(tempTb) do
        table.insert(propTb, {key = key, value = value, sort = self:getPropertyCfg(key).sort})
    end
    table.sort(propTb, function(a, b) return a.sort < b.sort end)
    return propTb, tempTb
end

--发送升级公告
function heroAdjutantVoApi:sendUpgradeMessage(hid, adjPoint)
    local function sendOnceUpgradeMsg(adjData)
        if adjData[adjPoint] then
            local adjId, adjCurLv = adjData[adjPoint][3], adjData[adjPoint][4] or 1
            if (adjId and adjCurLv == self:getAdjutantCfgData(adjId).lvMax) then
                local params = {
                    playerVoApi:getPlayerName(),
                    getlocal(heroListCfg[hid].heroName),
                    getlocal(self:getAdjutantName(adjId)),
                }
                chatVoApi:sendSystemMessage(getlocal("heroAdjutant_upgradeSysMsg1", params))
            end
        end
    end
    local adjData = self:getAdjutant(hid)
    if adjData then
        if SizeOfTable(adjData) < 4 then
            sendOnceUpgradeMsg(adjData)
        else
            local isSend = true
            for k, v in pairs(adjData) do
                local adjId, adjCurLv = v[3], v[4] or 1
                if not (adjId and adjCurLv == self:getAdjutantCfgData(adjId).lvMax) then
                    isSend = false
                    break
                end
            end
            if isSend == true then
                local params = {
                    playerVoApi:getPlayerName(),
                    getlocal(heroListCfg[hid].heroName),
                }
                chatVoApi:sendSystemMessage(getlocal("heroAdjutant_upgradeSysMsg2", params))
            else
                sendOnceUpgradeMsg(adjData)
            end
        end
    end
end

--解析获取将领副官的数据
--heroStr将领的数据串格式为 "h21-1-6-1,j3,3,2,j2,2,3,j9,1,4,j10,1"
function heroAdjutantVoApi:decodeAdjutant(heroStr)
    local adjutantTb = {}
    local heroArr = Split(heroStr, "-")
    if heroArr and #heroArr >= 4 then
        local adjutantStr = heroArr[4]
        local adjutantArr = Split(adjutantStr, ",")
        local adjutantCount = math.floor(#adjutantArr / 3)
        for k = 1, adjutantCount do
            local ajtIdx = tonumber(adjutantArr[(k - 1) * 3 + 1]) --副官位置
            local heroAjt = {}
            for j = 2, 3 do
                --heroAjt[1]：副官id，heroAjt[2]：副官等级
                heroAjt[j - 1] = j ~= 2 and tonumber(adjutantArr[(k - 1) * 3 + j]) or tostring(adjutantArr[(k - 1) * 3 + j])
            end
            adjutantTb[ajtIdx] = heroAjt
        end
    end
    return adjutantTb
end

function heroAdjutantVoApi:encodeAdjutant(hid)
    local ajtStr
    local adjutantTb = self:getAdjutant(hid) or {}
    for k, v in pairs(adjutantTb) do
        if v and v[3] and v[4] then
            local str = k..","..v[3] .. ","..v[4]
            ajtStr = ajtStr == nil and str or ajtStr..","..str
        end
    end
    return ajtStr
end

function heroAdjutantVoApi:getAdjutantMaxTotalValue(heroVo)
    if not self:isCanEquipAdjutant(heroVo) then
        return 0, 0
    end
    local adjutantCfg = self:getAdjutantCfg()
    local canQuipNum = 0
    for k, v in pairs(adjutantCfg.needHeroStar) do
        if heroVo.productOrder >= v then
            canQuipNum = canQuipNum + 1
        end
    end
    local tempTb = {}
    for k, v in pairs(adjutantCfg.adjutantList) do
        if heroVo.productOrder >= v.heroStarLv then
            table.insert(tempTb, v)
        end
    end
    table.sort(tempTb, function(a, b) return a.quality > b.quality end)
    local maxLevel, maxQuality, canEquipMaxQuality = 0, 0, 0
    for i = 1, canQuipNum do
        if tempTb[i] then
            maxLevel = maxLevel + tempTb[i].lvMax
            maxQuality = maxQuality + tempTb[i].quality
            if canEquipMaxQuality < tempTb[i].quality then
                canEquipMaxQuality = tempTb[i].quality
            end
        end
    end
    return maxLevel, maxQuality, canEquipMaxQuality
end

function heroAdjutantVoApi:getLotteryCost(num)
    local cfg = self:getAdjutantCfg()
    return cfg.gems*num
end

function heroAdjutantVoApi:getLotteryFree()
    return self.lotteryFree
end

function heroAdjutantVoApi:getLotteryFreeTime()
    return self.lotteryFreeTime
end

function heroAdjutantVoApi:getLotteryBoxTimes()
    local cfg = self:getAdjutantCfg()
    return self.lotteryBoxTimes,cfg.needNum2
end

function heroAdjutantVoApi:getLotteryTenTimes()
    return self.lotteryTenTimes
end

function heroAdjutantVoApi:getLotteryDayTimes()
    return self.lotteryDayTimes
end

function heroAdjutantVoApi:getLotteryDayMaxTimes()
    local cfg = self:getAdjutantCfg()
    return cfg.drawLimit
end

function heroAdjutantVoApi:resetLotteryNum()
    self.lotteryFree = 0
    self.lotteryFreeTime = 0
    self.lotteryBoxTimes = 0
    self.lotteryTenTimes = 0
    self.lotteryDayTimes = 0
end


-- 免费的cd倒计时
function heroAdjutantVoApi:getLotteryFreeStr()
    local cfg = self:getAdjutantCfg()
    local times = cfg.maxFreeNum-self.lotteryFree
    local leftTime = self.lotteryFreeTime + cfg.drawFreeTime - base.serverTime
    local str = ""
    local btnStr = getlocal("adjutant_get_btnLb",{1})
    local isFree = 0
    if times>0 and leftTime>0 then
        str = getlocal("adjutant_get_cd",{GetTimeStrForFleetSlot(leftTime)})
    else
        str = getlocal("adjutant_get_free",{times,cfg.maxFreeNum})
        if times>0 then
            btnStr = getlocal("daily_lotto_tip_2")
        end
    end
    if times>0 and leftTime<=0 then
        isFree = 1
    end
    return str,btnStr,isFree
end

function heroAdjutantVoApi:getLotteryPropNum()
    local cfg = self:getAdjutantCfg()
    local item = FormatItem(cfg.needPorp1)
    item = item[1]
    return bagVoApi:getItemNumId(item.id) or 0
end

function heroAdjutantVoApi:useLotteryPropNum(num)
    local cfg = self:getAdjutantCfg()
    local item = FormatItem(cfg.needPorp1)
    item = item[1]
    bagVoApi:useItemNumId(item.id,num)
end

function heroAdjutantVoApi:getAdjutantInfo(adjId)
    local cfg = self:getAdjutantCfgData(adjId)
    return cfg.name,cfg.desc,cfg.icon
end

function heroAdjutantVoApi:checkLinkActive(idx)
    if self.achieveList then
        for k,v in pairs(self.achieveList) do
            if v==idx then
                return true
            end
        end
    end
    do return false end
end

function heroAdjutantVoApi:getLinkActiveCondition(idx)
    local cfg = self:getAdjutantCfg()
    cfg = cfg.achieveEffectList[idx]
    return getlocal("adjutant_link_condition"..cfg.type,{getlocal("adjutant_colorLv_"..cfg.value1),cfg.value2})
end

function heroAdjutantVoApi:getLinkBuffTb(idx)
    local cfg = self:getAdjutantCfg()
    cfg = cfg.achieveEffectList[idx]
end

function heroAdjutantVoApi:getRewardDisplayList()
    local cfg = self:getAdjutantCfg()
    local color = 2
    
    local function sortFunc(a, b)
        local acfg, bcfg = self:getAdjutantCfgData(a.id), self:getAdjutantCfgData(b.id)
        local aw = acfg.order * 10000 + (100 - tonumber(RemoveFirstChar(a.id))) * 100
        local bw = bcfg.order * 10000 + (100 - tonumber(RemoveFirstChar(b.id))) * 100
        if aw > bw then
            return true
        end
        return false
    end
    
    local tb = {}
    for k,v in pairs(cfg.adjutantList) do
        local key = tostring(v.quality)
        if tb[key]==nil then
            tb[key] = {}
        end
        table.insert(tb[key],v)
    end
    for k,v in pairs(tb) do
        table.sort(v, sortFunc)
    end
    return tb
end

function heroAdjutantVoApi:getAdjPowerMax()
    local maxAdjPower = 0
    local qualityMax = 0
    local adjCfg = self:getAdjutantCfg()
    for k,v in pairs(adjCfg.adjutantList) do
        local len = #v.lvPower 
        if v.lvPower[len]>maxAdjPower then
            maxAdjPower = v.lvPower[len]
        end
        if v.quality>qualityMax then
            qualityMax = v.quality
        end
    end
    local maxAchivePower = 0
    for k,v in pairs(adjCfg.chainEffectList) do
        if v.power then
            maxAchivePower = maxAchivePower + v.power
        end
    end
    local maxLinkPower = 0
    for k,v in pairs(adjCfg.achieveEffectList) do
        if v.power then
            maxLinkPower = maxLinkPower + v.power
        end
    end
    return (maxAdjPower*(#adjCfg.needHeroStar) + maxAchivePower)*6 + maxLinkPower,qualityMax
end

--------------------兑换副官相关 begin------------------

-- 获取兑换某副官需要的万能碎片道具（不能通过万能碎片兑换的话返nil）
function heroAdjutantVoApi:getExchangeItemInfo(adjId)
    local itemInfo
    if adjId ~= nil then
        local adjutantCfg = self:getAdjutantCfg()
        local adjCfgData = adjutantCfg.adjutantList[adjId]
        local exchangeType = adjCfgData.usePropType -- （1=紫色万能碎片，2=橙色万能碎片，0=不能使用万能碎片）
        local itemCfg
        if exchangeType == 1 then
            itemCfg = adjutantCfg.funcPropsC[1]
        elseif exchangeType == 2 then
            itemCfg = adjutantCfg.funcPropsC[2]
        end

        if itemCfg then
            itemInfo = FormatItem(itemCfg, nil, true)[1]
        end
    end

    return itemInfo
end

-- 获取副官相关道具的名字、描述、图标信息
function heroAdjutantVoApi:getAdjPropInfo(propKey)
    local name, desc, icon
    local iconbg = ""
    if propKey then
        local eType = string.sub(propKey,1,1)
        if eType == "p" then -- 万能碎片道具
            name = getlocal("adjutant_prop_name_"..propKey)
            desc = getlocal("adjutant_prop_desc_"..propKey)
            icon = "adjutant_prop_icon_"..propKey..".png"
            if propKey == "p1" then
                iconbg = "iconBg_purple.png"
            elseif propKey == "p2" then
                iconbg = "iconBg_orange.png"
            end
            
        else
            local cfg = self:getAdjutantCfgData(propKey)
            name = getlocal(cfg.name)
            desc = heroAdjutantVoApi:getAdjutantDesc(propKey, 1)
            icon = cfg.icon
        end

    end
    return name, desc, icon, iconbg
end

-- 更新道具数量（key是p的，可能是加也可能是减）
function heroAdjutantVoApi:addPropNumByKey(key,num)
    if self.propList then
        if self.propList[key] then
            self.propList[key] = self.propList[key] + num
        else
            self.propList[key] = num
        end
    end
end

-- 获取道具数量
function heroAdjutantVoApi:getPropNumByKey(key)
    local propNum = 0
    if self.propList and self.propList[key] then
        propNum = self.propList[key]
    end
    return propNum
end

-- 兑换副官接口 adjId -- 需要兑换成的副官的id  propNum -- 需要兑换的副官数量
function heroAdjutantVoApi:requestExchangeAdj(callback, adjId, propNum, propKey)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local itemData = {adj={}}
            itemData.adj[adjId] = propNum
            -- 更新副官数量
            FormatItem2(itemData, nil, true)

            -- 更新碎片数量
            -- self:addPropNumByKey(propKey,0-propNum)
            
            if callback then
                callback()
            end
        end
    end
    socketHelper:exchangeAdjByProp(adjId, propNum, socketCallback)
end

--------------------兑换副官相关 end------------------