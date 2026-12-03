require "luascript/script/config/gameconfig/supplyShopCfg"
require "luascript/script/config/gameconfig/pirateMerchantCfg"

-- 火线补给
supplyShopVoApi=
{   
    rt = 0,
    rn = nil,
    info = {},
    statlog = nil,
    lastRefreshDay = nil,
    nextInitTs = 0, -- 下次刷新的时间点

    ------extend------
    localRefreshTime=0, -- 本地存的已经刷新的次数

    pirateData = {}, -- 海盗商人的数据
}

-- 清理数据
function supplyShopVoApi:clear()
    self.rt = 0
    self.rn = nil
    self.info = {}
    self.statlog = nil
    self.lastRefreshDay = nil
    self.nextInitTs = 0
    self.localRefreshTime = 0
    self.pirateData = {}
end

-- 初始化数据
function supplyShopVoApi:initData(data)
    if data then
        if data.rt then -- 上次更新标记 ymd
            self.rt = data.rt
            -- self:setLastRefreshDay()
        end

        if data.rn then -- 刷新次数
            self.rn = data.rn
            self:setLocalFreeRefreshTime(data.rn)
        end

        if data.info then -- 商店信息
            self.info = data.info
        end

        if data.statlog then
            self.statlog = data.statlog
        end
    end
end

-- 上次更新标记
function supplyShopVoApi:getLastRefreshTime()
    return self.rt
end

-- 上次刷新日期
function supplyShopVoApi:getLastRefreshDay()
    return self.lastRefreshDay
end

function supplyShopVoApi:setLastRefreshDay(day)
    if day == nil then
        local rt = self:getLastRefreshTime()
        self.lastRefreshDay = tonumber(string.sub(rt, 7, 8))
    else
        self.lastRefreshDay = day
    end
end

-- 下次自动刷新时间
function supplyShopVoApi:getNextRefreshTime()
    local timeTb = self:getTimeCfg()
    local len = #timeTb

    local tab = G_getDate(base.serverTime)
    local time = 0
    local curDay = tab.day
    local curHour = tab.hour
    local st = timeTb[1] -- 开始刷新的时间点

    if self.lastRefreshDay == nil or self.lastRefreshDay~=curDay then -- 上次刷新时间是上一天
        self:setLastRefreshDay(curDay)
    end

    -- 是不是当天最后一次刷新
    if curHour >= timeTb[len] then
        time = G_getWeeTs(base.serverTime) + 86400 + st * 3600
    else
        for i = 1, len do
            if timeTb[i] > curHour then
                time = G_getWeeTs(base.serverTime) + timeTb[i] * 3600
                break
            end
        end
    end

    return time
end

-- 刷新时间点配置
function supplyShopVoApi:getTimeCfg()
    return supplyShopCfg.refreshTime
end

-- 已经刷新次数
function supplyShopVoApi:getRefreshTimes()
    return self.rn
end

-- 刷新花费钻石数的配置
function supplyShopVoApi:getRefreshCostCfg()
    local costConfig = G_clone(supplyShopCfg.refreshCost)

    -- 天梯科技增加的免费刷新次数
    local addFreeNum = warTechVoApi:getAddNumByDes(29)
    if addFreeNum > 0 then
        for i = 1, addFreeNum, 1 do
            table.insert(costConfig, 1, 0)
        end
    end

    return costConfig
end

-- 每次商品上新后的免费刷新次数
function supplyShopVoApi:getRefreshFreeTimes()
    local costCfg = self:getRefreshCostCfg()
    local freeNum = 0
    for k, v in pairs(costCfg) do
        if v == 0 then
            freeNum = freeNum + 1
        end
    end
    return freeNum
end

-- 刷新次数上限
function supplyShopVoApi:getRefreshLimit()
    return #self:getRefreshCostCfg()
end

-- 上次免费刷新时间
function supplyShopVoApi:getLocalFreeRefreshTime()
	local cacheKey="supplyShop_hasRefreshTime"..playerVoApi:getUid()
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function supplyShopVoApi:setLocalFreeRefreshTime(rn)
	local cacheKey="supplyShop_hasRefreshTime"..playerVoApi:getUid()
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, tostring(rn))
end

-- 判断是否有免费刷新次数
-- function supplyShopVoApi:checkHasFreeTime()
--     local hasFree = false
--     local rn = self:getRefreshTimes()
--     if rn and rn <= 0 then
--         hasFree = true
--     end
--     return hasFree
-- end

function supplyShopVoApi:checkHasFreeTime()
    local hasFree = false
    local rn = self:getLocalFreeRefreshTime()
    if rn == nil or rn == "" then
        hasFree = true
    elseif tonumber(rn) <= 0 then
        hasFree = true
    end
    return hasFree
end

-- 商店信息
function supplyShopVoApi:getShopItemInfo()
    return self.info
end

-- 开启等级
function supplyShopVoApi:getOpenLevel()
    return supplyShopCfg.openLv
end

-- 开关开了没
function supplyShopVoApi:checkSwitchOpen()
    local open = false
    if base.supplyShop == 1 then
        open = true
    end
    return open
end

-- 是否显示火线补给的页签
function supplyShopVoApi:checkShowSupplyTab()
    return self:checkSwitchOpen() and self:checkLvEnough(true)
end

-- 某个页签是否能免费抽奖啥的
function supplyShopVoApi:checkHasReward(tabIndex)
    local hasReward = false
    if tabIndex == 1 then -- 是否有免费刷新次数
        return (self:checkHasFreeTime() == true)
    elseif tabIndex == 2 then -- 幸运币抽奖是否有免费次数
        return (dailyVoApi:isFree() or dailyVoApi:getLuckyCoins()>0)
    elseif tabIndex == 3 then
        
    end

    return hasReward
end

-- 下次刷新需要的钻石数量
function supplyShopVoApi:getCostGem()
    local costGem = 0
    local refreshTimes = self:getRefreshTimes() -- 已经刷新的次数
    local refreshCostCfg = self:getRefreshCostCfg()
    local refreshLimit = #refreshCostCfg -- 刷新次数上限
    if refreshTimes and refreshTimes > 0 then
        costGem = refreshCostCfg[math.min(refreshLimit, refreshTimes + 1)]
        if refreshTimes >= refreshLimit then
            costGem = 0
        end
    end
    return costGem
end

-- 检测火线补给等级够不够 点页签按钮会用到
function supplyShopVoApi:checkLvEnough(noTips)
    local permitLevel = self:getOpenLevel()
	if permitLevel > playerVoApi:getPlayerLevel() then
		if noTips ~= true then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{permitLevel}),30)
		end
        return false
    else
    	return true
    end
end

-- 商品组配置
function supplyShopVoApi:getAllShopCfg()
    return supplyShopCfg.itemList
end

-- 某个商品组配置
function supplyShopVoApi:getShopCfg(group, iType, itemIndex)
    local cfg
    local allCfg = self:getAllShopCfg()
    if allCfg and itemIndex then
        cfg = allCfg[group][iType][itemIndex]
    end
    return cfg
end

-- 能买的商品一共有多少组
function supplyShopVoApi:getGroupNum()
    local sInfo = self:getShopItemInfo()
    return SizeOfTable(sInfo)
end

-- 配置的能购买的最大组数
function supplyShopVoApi:getMaxGroupNum()
    local allCfg = self:getAllShopCfg()
    local num = SizeOfTable(allCfg)
    return num
end

-- 某组商品的数量
function supplyShopVoApi:getItemNumByGroup(groupIndex)
    local allCfg = supplyShopCfg.groupList
    local num = 0
    if groupIndex then
        for i = 1, #allCfg do
            local groupCfg = allCfg[i]
            if groupIndex == groupCfg.group then
                num = groupCfg.nums
            end
        end
    end
    return num
end

-- 获取基础资源数量、已经对应补充资源需要的资源类型
function supplyShopVoApi:getResNumNow(key)
	if key=="r1" then
		return {type=1,ownNum=playerVoApi:getR1()}
	elseif key=="r2" then
		return {type=2,ownNum=playerVoApi:getR2()}
	elseif key=="r3" then
		return {type=3,ownNum=playerVoApi:getR3()}
	elseif key=="r4" then
		return {type=4,ownNum=playerVoApi:getR4()}
	end
end

-- 根据折扣值获取对应的折扣类型
function supplyShopVoApi:getDiscountTypeByValue(value)
    local disCountCfg = supplyShopCfg.discountList
    local type = 1
    for k, v in pairs(disCountCfg) do
        if value == v.dc then
            type = v.quality
            break
        end
    end
    return type
end

function supplyShopVoApi:tick()
    -- 下次刷新剩余时间
    local nextRT = self:getNextRefreshTime()
    local openLv = self:getOpenLevel()
    if openLv <= playerVoApi:getPlayerLevel() then
        -- 下次应该刷新的时间
        if self.nextInitTs ~= nextRT then
            if self.nextInitTs ~= 0 then
                -- 清空已经刷新的次数
                self:setLocalFreeRefreshTime(0)
            end

            self.nextInitTs = nextRT
        end
    end
end

---------------接口----------------

-- 刷新
function supplyShopVoApi:refreshData(callback)
    if supplyShopVoApi:checkLvEnough(true) == false then
        do return end
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.xsdh and acXsdhVoApi  then
                acXsdhVoApi:updateData(sData.data.xsdh)
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:supplyShop_refresh(requestCallBack)
end

-- 购买
function supplyShopVoApi:exchangeItem(id1, id2, callback, shopCfg, costTb)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                FormatItem2(sData.data.reward,true,true)
            else
                if shopCfg then
                    FormatItem2(shopCfg.r,true,true)
                end
            end

            -- 更新资源数量
            playerVoApi:costResource(costTb)

            if callback then
                callback()
            end
        end
    end
    socketHelper:supplyShop_exchange(id1, id2, requestCallBack)
end

-- 刷新商品
function supplyShopVoApi:refreshShopItem(costGem, callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            -- 更新钻石数量
            if sData.data.gems then
                local gems=tonumber(sData.data.gems)
                playerVoApi:setGems(gems)
            end

            if sData.data.xsdh and acXsdhVoApi  then
                acXsdhVoApi:updateData(sData.data.xsdh)
            end
        end
        if callback then
            callback()
        end
    end
    socketHelper:supplyShop_refreshShop(costGem, requestCallBack)
end

---------------界面----------------

-- 主界面
function supplyShopVoApi:showMainDialog(layerNum, tabIndex)

    local isShowSupplyShop = true
    if self:getOpenLevel() > playerVoApi:getPlayerLevel() then
        isShowSupplyShop = false
    end

    local function callBackFunction()
        require "luascript/script/game/scene/gamedialog/supplyShop/supplyShopMainDialog"
        local td=supplyShopMainDialog:new(tabIndex)
        -- 探宝 vip特权商店 火线补给
        local lotteryStr = getlocal("activity_wheelFortune_subTitle_1")
        if base.harmonyversion == 1 then
            lotteryStr=getlocal("harmony_lotterytitle")
        end

        local tbArr={lotteryStr, getlocal("vipShop2_title")}
        if isShowSupplyShop == true then
            table.insert(tbArr, 1, getlocal("supplyShop_tab_3"))
        end
        if self:checkPirateOpen() then
            table.insert(tbArr, getlocal("supplyShop_tab_4"))
        end
        local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("sample_build_name_115"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
     --在这尝试拿一下数据吧
    local xsdhVo = activityVoApi:getActivityVo("xsdh")
    if isShowSupplyShop and (xsdhVo and activityVoApi:isStart(xsdhVo) == true and xsdhVo.acCfg.levelLimit <= playerVoApi:getPlayerLevel()) then
        -- 拿一下数据
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret==true and sData.data.xsdh then
                acXsdhVoApi:updateData(sData.data.xsdh)
                local function getTechDataCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData.data and sData.data.alien then
                            alienTechVoApi:setTechData(sData.data.alien)
                            alienTechVoApi:getTreeCfg(true)
                            alienTechVoApi:setFlag(1)
                            callBackFunction()
                        end
                    end
                end
                socketHelper:alienGet(getTechDataCallback)
            end
        end
        socketHelper:xsdh_refresh(realSwitchSubTab) 
    else
        callBackFunction()
    end
end

-- 海盗商人请求数据
function supplyShopVoApi:requestPirateShopInit(callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.pmerchant  then
                self.pirateData = sData.data.pmerchant
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:supplyShop_pirateInit(requestCallBack)
end

-- 海盗商人购买
function supplyShopVoApi:requestPirateShopBuy(callback,tab,idx,num,bgLayer)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.pmerchant  then
                self.pirateData = sData.data.pmerchant
            end
            if sData.data.rewards then
                FormatItem2(sData.data.rewards,nil,true,num,bgLayer)
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:supplyShop_pirateBuy(requestCallBack,self:getPirateGroupIdx(),tab,idx,num)
end

-- 海盗商人获取道具列表
function supplyShopVoApi:getPirateShopList()
    local cfg = self:getPirateConfig("shopList")
    return cfg[self:getPirateGroupIdx()]
end

function supplyShopVoApi:getPirateConfig(key)
    local cfg = pirateMerchantCfg["cfg"..self:getPirateCfgVersion()]
    if key then
        return cfg[key]
    else
        return cfg
    end
end

-- 当前商店配置版本号
function supplyShopVoApi:getPirateCfgVersion()
    return self.pirateData.cfg or 1
end

-- 当前是第几期货品
function supplyShopVoApi:getPirateGroupIdx()
    return self.pirateData.gp or 1
end

-- 距离下次刷新的剩余时间戳
function supplyShopVoApi:getRefreshLeftTime()
    if self.pirateData.lastday then
        return self.pirateData.lastday + 86400 * supplyShopVoApi:getPirateConfig("groupDays")
    end
end

-- 获取商品已购买数量
function supplyShopVoApi:getPiratePropBuyNum(idx1, idx2)
    if self.pirateData.info and self.pirateData.info.shop and self.pirateData.info.shop[idx1] and self.pirateData.info.shop[idx1][idx2] and self.pirateData.info.shop[idx1][idx2][1] then
        return self.pirateData.info.shop[idx1][idx2][1]
    end
    return 0
end

function supplyShopVoApi:getPirateCoinCfg(cType)
    local cfg = self:getPirateConfig("coinList")
    for k,v in pairs(cfg) do
        if v.cType == cType then
            return v
        end
    end
end

function supplyShopVoApi:getPirateCoinData(cType)
    local cfg = self:getPirateCoinCfg(cType)
    if cfg then
        return FormatItem(cfg.prop)[1]
    end
end

function supplyShopVoApi:getPirateCoinGetWay(cType)
    local cfg = self:getPirateCoinCfg(cType)
    if cfg then
        return cfg.getActive
    end
end

function supplyShopVoApi:getPirateCoinSp(cType, callFun)
    local sp = nil
    local pic = self:getPirateCoinData(cType).pic
    if callFun then
        sp = LuaCCSprite:createWithSpriteFrameName(pic,callFun)
    else
        sp = CCSprite:createWithSpriteFrameName(pic)
    end
    return sp
end

function supplyShopVoApi:getPirateCoinHasNum(cType)
    local item = self:getPirateCoinData(cType)
    return bagVoApi:getItemNumId(item.id)
end

function supplyShopVoApi:checkPirateLevelLimit()
    if playerVoApi:getPlayerLevel() >= supplyShopVoApi:getPirateConfig("levelLimit") then
        return true
    else
        return false
    end
end

function supplyShopVoApi:checkPirateOpen()
    return G_checkSwitchOpen("pirateMerchant") and supplyShopVoApi:checkPirateLevelLimit()
end


