-- 机甲 领地玩法
require "luascript/script/config/gameconfig/mechaGameCfg"
mechaGameVoApi = {
    curUid = nil, -- 当前所在领地对应的玩家uid
}

-- 清理数据
function mechaGameVoApi:clear()
    self.curUid = nil
    self.domainInfoSelf = nil
    self.domainInfoOther = nil
end

-- 读取配置
function mechaGameVoApi:getConfig(key)
    if key then
        return mechaGameCfg[key]
    else
        return mechaGameCfg
    end
end

-- 某个资源箱子的配置
function mechaGameVoApi:getBoxCfg(bid)
    return self:getConfig("boxList")[bid]
end

-- 自己领地的数据
function mechaGameVoApi:initSelfDomainData(data)
    if data.report then -- 记录
        self.robReport = data.report
    end

    if data.props then -- 道具信息
        self.itemTb = data.props
    end

    if data.info then -- 自己领地信息
        self.domainInfoSelf = data.info
    end
end

-- 别人领地的数据
function mechaGameVoApi:initOtherDomainData(data)
    if data.info then -- 敌人领地信息
        self.domainInfoOther = data.info
    else
        self.domainInfoOther = data
    end
end

-- 当前领地的玩家uid
function mechaGameVoApi:getCurUid()
    return self.curUid
end

function mechaGameVoApi:setCurUid(uid)
    self.curUid = uid
end

-- 系统道具的数量
function mechaGameVoApi:getItemNum(key)
	local itemNum = mechaVoApi:getStorePropList(key)
	return itemNum
end

-- 剩余的抢更多资源的次数
function mechaGameVoApi:getLeftRobTime()
	local num = 0
    local domainInfo = self:getDomainData(true)
    local robNum = domainInfo.robnum or 0
    local maxRobNum = self:getConfig("robLimit")

    num = math.max(maxRobNum-robNum, 0)
    
	return num, maxRobNum
end

-- 开关开了没
function mechaGameVoApi:checkSwitchOpen()
    return G_checkSwitchOpen("mechaGameSwitch")
end

-- buff数据
function mechaGameVoApi:getBuffData()
    local buffData = {}

    local domainInfo = self:getDomainData(true)

    if domainInfo and domainInfo.buff then
        local buffTb = domainInfo.buff
        for k, v in pairs(buffTb) do
            table.insert(buffData, {id=k, v=v})
        end
    end
    return buffData
end

-- 判断是否已经解锁
function mechaGameVoApi:checkOpen(showTips)
    if self:checkSwitchOpen() == false then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
        end
        return false
    end
    if playerVoApi:getPlayerLevel() < self:getConfig("levelLimit") then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tactical_lvNotEnought", {self:getConfig()["levelLimit"]}), 28)
        end
        return false
    end
    return true
end

-- 抢夺日志
function mechaGameVoApi:getCollectLog()
    return self.robReport or {}
end

-- 获取箱子名字 todo
function mechaGameVoApi:getBoxName(bid)
    local bCfg = self:getBoxCfg(bid)
    local bLv = bCfg.boxLv
    local bType = bCfg.type
    return getlocal("mechaGame_lb_type"..bType, {bLv})
end

-- 领地信息
function mechaGameVoApi:getDomainData(isSelf)
    if isSelf == true then
        return self.domainInfoSelf or {}
    else
        return self.domainInfoOther or {}
    end
end

-- 回收队配置
function mechaGameVoApi:getMainLvCfg(mainLv)
    local mainCfg = mechaGameVoApi:getConfig("mainList")
    if mainLv then
        return mainCfg[mainLv]
    else
        return mainCfg
    end
end

-- 回收队等级
function mechaGameVoApi:getMainLv()
    local domainInfo = self:getDomainData(true)
    return domainInfo.mainlv
end

--  当日已经抢了资源的次数
function mechaGameVoApi:getMainLv()
    local domainInfo = self:getDomainData(true)
    return domainInfo.mainlv
end

-- 相关道具配置信息
function mechaGameVoApi:getPropInfo(key)
    local pData = {mecha={}}
    pData.mecha[key] = 1
    return FormatItem(pData)[1]
end

-- 升级回收队需要消耗的道具
function mechaGameVoApi:getUpgradeProp()
    return self:getPropInfo("e5")
end

-- 锁定资源需要消耗的道具
function mechaGameVoApi:getLockProp()
    return self:getPropInfo("g1")
end

-- 相关道具
function mechaGameVoApi:getPropCfg(key)
    return self:getConfig("propList")[key]
end

-- 船的总数量
function mechaGameVoApi:getTotalShipNum()
    local domainInfo = self:getDomainData(true)
    return domainInfo.shipnum
end

-- 已经购买的船的数量
function mechaGameVoApi:getCurBuyShipNum()
    local domainInfo = self:getDomainData(true)
    return domainInfo.buynum
end

-- 买下一艘船需要花费的钻石数量
function mechaGameVoApi:getBuyShipCost()
    local costNum = 0
    local curBuyNum = self:getCurBuyShipNum()
    local curMainLv = self:getMainLv()
    local houseCfg = self:getMainLvCfg(curMainLv)
    local buyLimit = houseCfg.buyCargo
    local priceCfg = self:getShipPriceCfg()

    if curBuyNum < buyLimit then
        costNum = priceCfg[curBuyNum+1]
    end

    return costNum
end

-- 船价格的配置
function mechaGameVoApi:getShipPriceCfg()
    local mainLvList = self:getMainLvCfg()
    return mainLvList[#mainLvList].cargoPrice
end

-- 回收队等级上限
function mechaGameVoApi:getHouseLvLimit()
    return SizeOfTable(self:getMainLvCfg())
end

-- 空闲的船的数量
function mechaGameVoApi:getFreeFleetNum()
    local domainInfo = self:getDomainData(true)
    local freeNum = domainInfo.shipnum
    -- 抢夺别人资源消耗的船只数量
    if domainInfo and domainInfo.queue and SizeOfTable(domainInfo.queue) > 0 then
        for k, v in pairs(domainInfo.queue) do
            if v[7] and v[7][2] then
                freeNum = freeNum - v[7][2]
            end
        end
    end
    -- 抢自己资源消耗的船只数量
    if domainInfo and domainInfo.boxList and SizeOfTable(domainInfo.boxList) > 0 then
        for k, v in pairs(domainInfo.boxList) do
            if v[6] and v[6][2] then
                freeNum = freeNum - v[6][2]
            end
        end
    end

    return freeNum
end

-- 获取箱子的展示图片
function mechaGameVoApi:getResPic(bid)
    local bCfg = self:getBoxCfg(bid)
    return "mechaGame_res"..bCfg.pic..".png"
end

-- 获取某种buff的品质
function mechaGameVoApi:getBuffBgColor(bid, rate)
    local bCfg = self:getConfig("buffColor")[bid]
    local color = 1
    for k, v in pairs(bCfg) do
        if rate > v.values[1] and rate <= v.values[2] then
            color = v.buffBg
            do break end
        end
    end
    return color
end

-- 自己的船的运输队列信息
function mechaGameVoApi:getQueueInfo()
    local domainInfo = self:getDomainData(true)
    local queueTb = {} 
    -- {
        -- 箱子唯一id、配置id
        -- 左侧被抢夺方uid、昵称、头像,
        -- 右侧抢夺方uid、昵称、头像,
        -- 左侧船数量,
        -- 右侧船数量,
        -- 是否是自己领地的箱子,
        -- 箱子归属方向（0 被抢夺方 1 抢夺方 -1 没动）,
        -- 拉到目的地的时间戳
    -- }
    
    -- 抢夺别人资源的队列
    for k, v in pairs(domainInfo.queue) do
        local data = {}
        data[1] = {v[2], v[3]}

        local ownerName = ""
        if type(v[1][2]) == "string" then
            ownerName = v[1][2]
        elseif type(v[1][2]) == "table" then
            ownerName = G_getRobotName(v[1][2][1], v[1][2][2], v[1][2][3])
        end

        data[2] = v[1] -- uid、昵称、头像、头像框、挂件
        data[2][2] = ownerName

        local pic2 = playerVoApi:getPicOther() -- 自己的头像框、挂件信息
        data[3] = {playerVoApi:getUid(), playerVoApi:getPlayerName(), playerVoApi:getPic(), pic2[1] or "", pic2[2] or ""}

        data[4] = v[6] and v[6][2] or 0
        data[5] = v[7] and v[7][2] or 0
        data[6] = false

        local yPer, dirFlag, leftTime = self:getBoxPosInfoNew(v[4], v[5], v[6], v[7])
        data[7] = dirFlag
        data[8] = leftTime+base.serverTime
        if leftTime > 0 then
            table.insert(queueTb, data)
        end
    end

    -- 拉自己资源的队列
    
    for k, v in pairs(domainInfo.boxList) do
        if next(v) and (next(v[6] or next(v[7]))) then
            local data = {}
            data[1] = {v[1], v[2]}

            local pic2 = playerVoApi:getPicOther() -- 自己的头像框、挂件信息
            data[2] = {playerVoApi:getUid(), playerVoApi:getPlayerName(), playerVoApi:getPic(), pic2[1] or "", pic2[2] or ""}
    
            if next(v[7]) then
                data[3] = v[7][3]
            end

            data[4] = v[6] and v[6][2] or 0
            data[5] = v[7] and v[7][2] or 0

            data[6] = true

            local yPer, dirFlag, leftTime  = self:getBoxPosInfoNew(v[4], v[5], v[6], v[7])
            data[7] = dirFlag
            data[8] = leftTime + base.serverTime

            table.insert(queueTb, data)
        end
    end

    return queueTb
end

-- 免费的最大刷新次数
function mechaGameVoApi:getMaxFreeRefreshTime()
    local cfgMax = self:getConfig("freeMax")
    local addNum = 0

    -- vip加的次数
    local vipAddAttr = playerVoApi:getVipAddAttrForFleet()
    if vipAddAttr and vipAddAttr.mRefresh then
        addNum = addNum + vipAddAttr.mRefresh or 0
    end

    return cfgMax + addNum
end

-- 剩余免费刷新的次数、下次免费次数出现的剩余时间
function mechaGameVoApi:getNextRefreshLeftTime()
    local leftTime = 0
    local selfDomainData = self:getDomainData(true)
    local freeTime = selfDomainData.freenum or 0
    local lastTS = selfDomainData.freets-- 上次出现免费次数的时间
    local maxFreeTime = self:getMaxFreeRefreshTime()
    local refreshInterval = self:getConfig("perFreeTime")
    if freeTime >= maxFreeTime then
        leftTime = 0
    else
        leftTime = refreshInterval - (base.serverTime - lastTS)%refreshInterval
        freeTime = freeTime + math.floor((base.serverTime - lastTS)/refreshInterval)
    end
    return math.min(freeTime, maxFreeTime),leftTime
end

-- 获取当前使用钻石刷新需要用到的钻石数量
function mechaGameVoApi:getGemCost()
    local costNum = 0
    local selfDomainData = self:getDomainData(true)
    local buyTime = selfDomainData.rf
    local costCfg = self:getConfig("refreshCost")
    local nextCostIdx = math.min(#costCfg, buyTime+1)
    costNum = costCfg[nextCostIdx]
    return costNum
end

-- 箱子的位置信息
function mechaGameVoApi:getBoxPosInfo(isSelf, bIndex)
    local domainInfo = self:getDomainData(isSelf)
    local bInfo = domainInfo.boxList[bIndex]
    local dirFlag = -1 -- 0 拥有方 1 抢夺方 -1 没动
    local leftTime = 0 -- 剩余时间
        
    -- y
    local beginPer = bInfo[4] -- 初始的相对位置
    local beginSt = bInfo[5] -- 开始抢夺的时间
    local selfSpeedInfo = bInfo[6] -- 己方采集信息
    local ememySpeedInfo = bInfo[7] -- 敌方采集信息

    local speedSelf = 0
    local speedEnemy = 0

    if selfSpeedInfo and next(selfSpeedInfo) then
        speedSelf = selfSpeedInfo[1]
    end

    if ememySpeedInfo and next(ememySpeedInfo) then
        speedEnemy = ememySpeedInfo[1]
    end

    local moveDistancePer = 0
    local yPer = beginPer -- 当前应该停留的位置
    local leftPer = 0 -- 剩余的需要移动距离的百分比
    if speedSelf > speedEnemy then -- 向拥有方的方向拖
        moveDistancePer = (speedSelf-speedEnemy)*(base.serverTime - beginSt)
        dirFlag = 0

        yPer = beginPer - moveDistancePer
        leftPer = beginPer - moveDistancePer
    elseif speedSelf < speedEnemy then -- 拖向对方
        moveDistancePer = (speedEnemy-speedSelf)*(base.serverTime - beginSt)
        dirFlag = 1

        yPer = beginPer + moveDistancePer
        leftPer = 1 - (beginPer + moveDistancePer)
    elseif speedEnemy == speedSelf then
        if isSelf == true then
            leftPer = beginPer
        else
            leftPer = 1-beginPer
        end
    end

    if (speedSelf > 0 or speedEnemy > 0) and speedSelf ~= speedEnemy then
        leftTime = math.ceil(leftPer/(math.abs(speedSelf-speedEnemy)))
    end

    return yPer, dirFlag, leftTime, moveDistancePer, leftPer
end

-- 箱子位置信息逻辑重构
function mechaGameVoApi:getBoxPosInfoNew(beginPer, beginSt, ownerSpeedInfo, robSpeedInfo, isSelfBox)
    local dirFlag = -1 -- 0 被抢夺方 1 抢夺方 -1 没动
    local leftTime = 0 -- 剩余时间
        
    -- y
    local speedOwner = ownerSpeedInfo[1] or 0
    local speedEnemy = robSpeedInfo[1] or 0

    local moveDistancePer = 0
    local yPer = beginPer -- 当前应该停留的位置
    local leftPer = 0 -- 剩余的需要移动距离的百分比
    if speedOwner > speedEnemy then -- 向拥有方的方向拖
        moveDistancePer = (speedOwner-speedEnemy)*(base.serverTime - beginSt)
        dirFlag = 0

        yPer = beginPer - moveDistancePer
        leftPer = beginPer - moveDistancePer
    elseif speedOwner < speedEnemy then -- 拖向抢夺方
        moveDistancePer = (speedEnemy-speedOwner)*(base.serverTime - beginSt)
        dirFlag = 1

        yPer = beginPer + moveDistancePer
        leftPer = 1 - (beginPer + moveDistancePer)
    elseif speedEnemy == speedOwner then
        leftPer = beginPer
        if isSelfBox == false then
            leftPer = 1 - beginPer
        end
    end

    if (speedOwner > 0 or speedEnemy > 0) and speedOwner ~= speedEnemy then
        leftTime = math.ceil(leftPer/(math.abs(speedOwner-speedEnemy)))
    end

    return yPer, dirFlag, leftTime, moveDistancePer, leftPer
end

-- 获取某个宝箱的加速buff总值，buff值为后端传过来，前端不算了
function mechaGameVoApi:getSpeedBuffValue(isSelf, uniqueKey)
    local info = mechaGameVoApi:getDomainData(isSelf) or {}
    for k,v in pairs(info.boxList) do
        if v[1]==uniqueKey then
            if isSelf==true then
                return v[6] and v[6][4]
            else
                return v[7] and v[7][4]
            end
        end
    end
end

-- 计算自己抢箱子时临时的速度
function mechaGameVoApi:countSelfSpeed(boxId, shipNum, isSelf, uniqueKey)
    local speedValue = 0
    
    local bCfg = self:getBoxCfg(boxId)

    local baseSpeed = shipNum > 0 and self:getConfig("baseSpeed")[shipNum].speed or 0
    local buffSpeed = self:getSpeedBuffValue(isSelf, uniqueKey)

    local acValue = 0 
    local vo = activityVoApi:getActivityVo("jjsw")
    if vo~=nil and activityVoApi:isStart(vo)==true then
        local fightTb = acJjswVoApi:getAcVo().posStr
        acValue = acJjswVoApi:getBuff(1, fightTb[1])
    end
    if isSelf == true then -- 货船基础速度speed(x)*(1+b95)*boxList.speedRate
        local bData = G_findBuffData("b95")
        local selfSpeedUp = self:getConfig("speedUp")
        local bValue = bData and bData.rate or 0 
        if buffSpeed==nil then
            buffSpeed = bValue+acValue+selfSpeedUp
        end
        speedValue = baseSpeed*(1+buffSpeed)*bCfg.speedRate
    else -- 抢夺方速度=货船基础速度speed(x)*(1+b96-b97-speedDown)*boxList.speedRate
        local b1 = G_findBuffData("b96")
        local b1Value = b1 and b1.rate or 0
        local b2Value = 0 -- 被抢夺方的b97

        local otherDomainInfo = self:getDomainData(false)
        if otherDomainInfo and otherDomainInfo.buff and otherDomainInfo.buff["b97"] then
            b2Value = otherDomainInfo.buff["b97"]
        end

        local downValue = self:getDownSpeed(uniqueKey)

        if buffSpeed==nil or buffSpeed == 0 then
            buffSpeed = b1Value+acValue-b2Value
        end
        speedValue = baseSpeed*(1+buffSpeed-downValue)*bCfg.speedRate

    end
    return speedValue
end

-- 判断在抢别人的的箱子的时候是不是有对方攻击自己的速度的衰减 boxKey 箱子的唯一Id
function mechaGameVoApi:getDownSpeed(boxKey)
    local downV = 0
    local domainInfo = self:getDomainData(true)
    local queueData = domainInfo.queue or {}
    if SizeOfTable(queueData) > 0 then
        for k, v in pairs(queueData) do
            if G_checkIsSameString(v[2], boxKey) == true and v[9] == 1 then -- 同一个人领地的不同箱子
                downV = self:getConfig("winSpeedDown")
                do break end
            end
        end
    end
    return downV
end

-- 当前已经通过的关卡等级
function mechaGameVoApi:getChallengStage()
    local domainInfo = self:getDomainData(true)
    local passLv = domainInfo.clv
    return passLv
end

-- 判断自己是不是正在抢某个个玩家领地上的的东西 uid -- 被抢的用户id  bKey -- 箱子的唯一id
function mechaGameVoApi:checkIsRob(uid, bKey)
    local selfUid = playerVoApi:getUid()
    local robNum = 0
    if G_checkIsSameString(selfUid, uid) == false then
        local domainInfo = self:getDomainData(true)
        local queueData = domainInfo.queue or {}
        for k, v in pairs(queueData) do
            if G_checkIsSameString(v[1][1], uid) == true and G_checkIsSameString(bKey, v[2]) == false then -- 同一个人领地的不同箱子
                robNum = robNum + 1
                do break end
            end
        end
    end
    return robNum
end

-- 商店上次刷新时间、刷新间隔、商品购买信息
function mechaGameVoApi:getShopInfo()
    local domainInfo = self:getDomainData(true)
    local intervalCfg = self:getConfig("shopRtimes") -- 刷新间隔
    return domainInfo.sts, intervalCfg, domainInfo.shop
end

-- 附近领地的上次刷新时间
function mechaGameVoApi:getNearListRefreshTS()
    local domainInfo = self:getDomainData(true)
    return domainInfo.mts
end

-- 某个商店的宝箱奖池配置
function mechaGameVoApi:getShopPoolCfg(gIdx)
    if gIdx then
        return self:getConfig("chipsShop")[gIdx]
    else
        return self:getConfig("chipsShop")
    end
end

-- 商店的商品购买次数
function mechaGameVoApi:getShopBuyData()
    local domainInfo = self:getDomainData(true)
    local lastTS, intervalCfg = self:getShopInfo()

    if base.serverTime - lastTS > intervalCfg then
        return {0, 0, 0, 0}
    else
        return domainInfo.shop
    end
end

-- 战斗需要携带的机甲id
function mechaGameVoApi:getBattleMechaID()
    local curUseingMechaId = mechaVoApi:getBuildShowMechaId()
    if mechaVoApi:getMechaStatus(curUseingMechaId) == 1 then
        return curUseingMechaId
    else
        return nil
    end
end

-- 购买下一个船需要的回收队等级
function mechaGameVoApi:getNextAddShipNeedLv()
    local lv, lvNeedCfg

    local mainlv = self:getMainLv()
    local curBuyNum = self:getCurBuyShipNum() -- 当前已经购买的船的数量
    local mainLvCfg = self:getMainLvCfg()
    local buyLimit = mainLvCfg[mainlv].buyCargo -- 当前可以购买的船的数量上限
    if curBuyNum >= buyLimit then
        for k, v in pairs(mainLvCfg) do
            if v.buyCargo > curBuyNum then
                lv = v.mainLv
                lvNeedCfg = v
                do break end
            end
        end
    end

    return lv, lvNeedCfg
end

-- 芯片商人购买次数刷新的提示标志
function mechaGameVoApi:setShopRedFlag()
    local weekDay = G_getFormatWeekDay(base.serverTime) -- 现在是周几
    -- 周一的零点时间戳
    local mondaySt = G_getWeeTs(base.serverTime)-(weekDay-1)*86400

	local key=base.curZoneID.."@"..playerVoApi:getUid().."@mechaGame.shop"
    local valueStr=mondaySt
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
end

function mechaGameVoApi:getShopRedFlag()
    local key=base.curZoneID.."@"..playerVoApi:getUid().."@mechaGame.shop"
	local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)

    local ts = 0 -- 最新一次进商店的周一0点时间戳
	if valueStr and valueStr~="" and tonumber(valueStr)>0 then
		ts = tonumber(valueStr)
	end
	return ts
end

-- 判断是否需要展示商店刷新次数的红点
function mechaGameVoApi:checkShowShopRed()
    local weekDay = G_getFormatWeekDay(base.serverTime) -- 现在是周几
    -- 本周一的零点时间戳
    local mondayTS = G_getWeeTs(base.serverTime)-(weekDay-1)*86400

    local showFlag = false
    local lastEnterTS = self:getShopRedFlag()
    if mondayTS > lastEnterTS then
        showFlag = true
    end
    return showFlag
end

-- 模块初始化
function mechaGameVoApi:requestInit(callBack, noR)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_init(requestCallBack, noR)
end

-- 拉箱子（自己领地的）
function mechaGameVoApi:gatherRes(callBack, boxId, fleetNum)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_gather(requestCallBack, boxId, fleetNum)
end

-- 拉别人领地的箱子
function mechaGameVoApi:robRes(callBack, uid, boxIdx, fleetNum)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then

        end

        if callBack then
            callBack(sData)
        end
    end
    socketHelper:mechaGame_rob(requestCallBack, uid, boxIdx, fleetNum)
end

-- 召回
function mechaGameVoApi:callFleet(callBack, boxKey)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_back(boxKey, requestCallBack)
end

-- 锁定资源
function mechaGameVoApi:lockRes(callBack, boxId)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local lockProp = self:getLockProp()
            mechaVoApi:setPropNum(lockProp.key, -1)

            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_lockRes(boxId, requestCallBack)
end

-- 升级小房子
function mechaGameVoApi:upgradeHouse(callBack, buyCost, propKey)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if buyCost > 0 then
                mechaVoApi:setPropNum(propKey, -1*buyCost)
            end
            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_upHouse(requestCallBack)
end

-- 打关卡 机甲id
function mechaGameVoApi:challenge(callBack)
    local curUseingMechaId = self:getBattleMechaID() -- 当前正在使用外观的机甲id
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_challenge(curUseingMechaId, requestCallBack)
end

-- 抢夺的战斗
function mechaGameVoApi:fight(boxIdx, callBack)
    local curUseingMechaId = self:getBattleMechaID() -- 当前正在使用外观的机甲id
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_fight(boxIdx, curUseingMechaId, requestCallBack)
end

-- 刷新物资
function mechaGameVoApi:refreshRes(callBack, refreshType, gemNeedNum)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if gemNeedNum > 0 then
				playerVoApi:setGems(playerVoApi:getGems() - gemNeedNum)
            end
            if callBack then
                callBack(sData)
            end

            -- eventDispatcher:dispatchEvent("mechaGame.res.refresh")
        end
    end
    socketHelper:mechaGame_refreshRes(refreshType, requestCallBack)
end

-- 获取可抢夺的领地资源信息  isSync 0 刷新 1 同步数据
function mechaGameVoApi:searchRes(isSync, callBack)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_searchRes(requestCallBack, isSync)
end

-- 获取某个玩家的领地资源信息
function mechaGameVoApi:getResDetail(uid, callBack)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_getResDetail(uid, requestCallBack)
end

-- 商店购买
function mechaGameVoApi:shopBuy(shopIdx, cidx, buyNum, callBack)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData.data.reward then
                local addBagFlag = true
                if shopIdx == 4 then
                    addBagFlag = false
                end
                FormatItem2(sData.data.reward, addBagFlag, false)
            end

            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_shop(shopIdx, cidx, buyNum, requestCallBack)
end

-- 买船
function mechaGameVoApi:buyShip(callBack, buyCost)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            -- if sData.data.reward then
            --     FormatItem2(sData.data.reward, true, false)
            -- end
            if buyCost > 0 then
                playerVoApi:setGems(playerVoApi:getGems() - buyCost)
            end

            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:mechaGame_buyShip(requestCallBack)
end

-- 主界面
function mechaGameVoApi:showMainDialog(layerNum, callFunc)
    if self:checkOpen(true) == true then
        local function refreshFunc(sData)
            require("luascript/script/game/scene/gamedialog/mechaGame/mechaGameMainDialog")
            local titleKey="mechaGame_title"
            local rInfo = nil
            local extraRInfo = nil
            local acRinfo = nil
            if sData and sData.data.reward and next(sData.data.reward) then
                rInfo = sData.data.reward
            end
            if sData and sData.data.extraReward and next(sData.data.extraReward) then
                extraRInfo = sData.data.extraReward
            end
            if sData and sData.data.acReward and next(sData.data.acReward) then
                acRinfo = sData.data.acReward
            end
            -- rInfo = {p={{p6897=1,index=1},{p6454=1,index=2},{p6457=1,index=3}}}  -- todo
            local openDialog=mechaGameMainDialog:new(callFunc, rInfo, extraRInfo, acRinfo)
            local tabTb ={}
            local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(titleKey), true, layerNum);
            sceneGame:addChild(vd,layerNum+1)
        end
        self:requestInit(refreshFunc)
    end
end

-- 某个资源箱的信息弹板
function mechaGameVoApi:showResInfoSD(isSelf, resIndex, closeCallFunc, layerNum)
    require("luascript/script/game/scene/gamedialog/mechaGame/mechaGameResInfoSD")
	local td = mechaGameResInfoSD:new(isSelf, resIndex, closeCallFunc)
    local titleStr = getlocal("mechaGame_lb_resDetail")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 515, noTouch = true, dataTb={}}
	td:init(params)
end

-- 采集日志
function mechaGameVoApi:showCollectLogSD(layerNum, callFunc)
    local function refreshFunc()
        require("luascript/script/game/scene/gamedialog/mechaGame/mechaGameCollectLogSD")
        local td = mechaGameCollectLogSD:new()
        local titleStr = getlocal("ac_jjhd_log")
        local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 755, noTouch = true, dataTb={refreshFun=callFunc}}
        td:init(params)
	end
    self:requestInit(refreshFunc)
end

-- 刷新资源的提示弹板
function mechaGameVoApi:showRefreshConfirmSD(layerNum, callFunc)
    require("luascript/script/game/scene/gamedialog/mechaGame/mechaGameRefreshTipsSD")
    local td = mechaGameRefreshTipsSD:new(callFunc)
    local titleStr = getlocal("mechaGame_btn_search")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 325, noTouch = true, dataTb={}}
    td:init(params)
end

-- 关卡列表弹板
function mechaGameVoApi:showChallengeListSD(layerNum, callFunc)
    require("luascript/script/game/scene/gamedialog/mechaGame/mechaGameChallengeListSD")
    local td = mechaGameChallengeListSD:new()
    local titleStr = getlocal("mechaGame_btn_challenge")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 590, noTouch = true, dataTb={closeFun=callFunc}}
    td:init(params)
end

-- 特权展示弹板
function mechaGameVoApi:showPrivilegeSD(layerNum)
    require("luascript/script/game/scene/gamedialog/mechaGame/mechaGamePrivilegeSD")
    local td = mechaGamePrivilegeSD:new()
    local params = {layerNum = layerNum, titleStr = "", width = 540, height = 590, noTouch = true, dataTb={}}
    td:init(params)
end

-- 回收队升级界面
function mechaGameVoApi:showTeamDialog(layerNum, closeCallFunc)
    require("luascript/script/game/scene/gamedialog/mechaGame/mechaGameTeamDialog")
	local openDialog=mechaGameTeamDialog:new(closeCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("mechaGame_lb_teamTitle"), true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

-- 领地搜索界面
function mechaGameVoApi:showSearchDialog(layerNum, closeCallFunc)
    local function refreshCallBack(sData)
        require("luascript/script/game/scene/gamedialog/mechaGame/mechaGameSearchDialog")
        local openDialog=mechaGameSearchDialog:new(closeCallFunc, sData)
        local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("mechaGame_btn_snatch"), true, layerNum);
        sceneGame:addChild(vd,layerNum)
    end
    local isSync = 1 -- 0 刷新 1 同步
    if self:getNearListRefreshTS() == 0 then -- 刷新附近领地
        isSync = 0
    end

    self:searchRes(isSync, refreshCallBack) -- 获取仇人领地信息
end

-- 芯片商人界面（商店）
function mechaGameVoApi:showShopDialog(layerNum, closeCallFunc)
    self:setShopRedFlag() -- 重置红点展示展示标记

    require("luascript/script/game/scene/gamedialog/mechaGame/mechaGameShopDialog")
	local openDialog=mechaGameShopDialog:new(closeCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("mechaGame_btn_shop"), true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

-- 商店兑换弹板
function mechaGameVoApi:showExchangeSD(layerNum, shopIndex, callBack)
    require("luascript/script/game/scene/gamedialog/mechaGame/mechaGameExchangeSD")
    local td = mechaGameExchangeSD:new(shopIndex, callBack)
    local titleStr = getlocal("mechaGame_lb_exchange")
    if shopIndex == 4 then
        titleStr = getlocal("code_gift")
    end
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 460, noTouch = true, dataTb={}}
    td:init(params)
end

-- 回收队等级详情弹板
function mechaGameVoApi:showHouseLvSD(layerNum)
    require("luascript/script/game/scene/gamedialog/mechaGame/mechaGameHouseLvInfoSD")
    local td=mechaGameHouseLvInfoSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("mechaGame_lb_teamLv"), width = 540, height = 460, noTouch = true, dataTb={}}
    td:init(params)
end
