acYrjVoApi={
	
}

function acYrjVoApi:getAcVo()
	return activityVoApi:getActivityVo("foolday2022")
end

function acYrjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYrjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acYrjVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acYrjVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动时间的字符串
function acYrjVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acYrjVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

function acYrjVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if true then -- 有免费挑战次数
		
	end

	-- 有礼包奖励
	local showGiftId, rewardGiftIndex = self:getFirstShowGiftId()
	if rewardGiftIndex > 0 then
		do return true end
	end

	return canReward
end

-- 获取的对应奖励类型的奖池
function acYrjVoApi:getRewardPoolCfg(rewardType)
	local acCfg = self:getAcCfg()
	local rewardTb = {}
	if acCfg["typePool_"..rewardType] then
		rewardTb = acCfg["typePool_"..rewardType]
	end
	return FormatItem(rewardTb, nil, true) 
end

-- 某个礼包的配置
function acYrjVoApi:getGiftCfg(giftId)
	if giftId ~= nil then
		return self:getAcCfg("giftList")[giftId]
	else
		return self:getAcCfg("giftList")
	end
end

-- 当前第一个可购买或者可领取奖励的礼包对应的id
function acYrjVoApi:getFirstShowGiftId()
	local giftId = 1
    local giftCount = self:getGiftCount()
	local rewardBeginIndex = -1
    for i = 1, giftCount, 1 do
		if self:checkHasGiftReward(i) == true then
			giftId = i
			rewardBeginIndex = i
			do break end
		end

		if self:checkCanBuyByGiftId(i) == true then
			giftId = i
			do break end
		end
    end
	return giftId, rewardBeginIndex
end

-- 某个礼包是不是有可以领取的奖励
function acYrjVoApi:checkHasGiftReward(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = self:getGiftCfg(giftId)
	local hasReward = false
	local buyNum = giftData[1]
	if giftCfg.buyType == 1 then
		buyNum = giftData[2]
	end
	-- 购买次数大于0 && 领取次数小于购买次数 && 购买次数不大于礼包购买次数上限
	if buyNum > 0 and giftData[2] <= giftCfg.buyLimit and giftData[2] < giftData[1] then
		hasReward = true
	end
	return hasReward
end

-- 某个礼包的当前购买数据
function acYrjVoApi:getGiftDataById(giftId)
	local buyData = {
		0, -- 购买次数
		0  -- 领取奖励的次数
	}
	local vo=self:getAcVo()
	if vo and vo.giftBuyRecord and vo.giftBuyRecord[giftId] then
		buyData = vo.giftBuyRecord[giftId]
	end
	return buyData
end

-- 判断某个礼包是不是可以购买
function acYrjVoApi:checkCanBuyByGiftId(giftId)
	return (self:checkGetBuyLimit(giftId) == false)
end

-- 判断某个礼包购买次数是不是达到了上限
function acYrjVoApi:checkGetBuyLimit(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = self:getGiftCfg(giftId)
	local buyLimit = giftCfg.buyLimit
	local curBuyNum = giftData[1] or 0
	local getLimit = false
	if curBuyNum >= buyLimit then
		getLimit = true
	end
	return getLimit, curBuyNum, buyLimit
end

-- 礼包的类型数量
function acYrjVoApi:getGiftCount()
	local giftCount = 0
	local allGift = self:getGiftCfg()
	for k, v in pairs(allGift) do
		if v~= nil then
			giftCount = giftCount + 1
		end
	end
	return giftCount
end

-- 当前剩余的挑战次数
function acYrjVoApi:getCurLeftRoundNum()
	local vo=self:getAcVo()
	local roundNum = 0
	if vo and vo.challengeTime_left then
		roundNum = vo.challengeTime_left
	end
	return roundNum
end

-- 活动道具数量
function acYrjVoApi:getAcItemNum(type, key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo.itemData and vo.itemData[type.."_"..key] then
		itemNum = vo.itemData[type.."_"..key]
	end
	return itemNum
end

-- 当前选择的奖励类型
function acYrjVoApi:getCurRewardType()
	local vo=self:getAcVo()
	return vo.poolType
end

-- 获取牌面信息
function acYrjVoApi:getCardData(cardIndex)
	local vo=self:getAcVo()
	local card = {}
	local acVo = self:getAcVo()
	local cardData = acVo.cardInfo
	if cardIndex then
		card = cardData and cardData[cardIndex] or {}
	else
		card = cardData
	end
	return card
end

-- 当前已经翻开牌的数量
function acYrjVoApi:getOpenCardNum()
	local openNum = 0
	local acVo = self:getAcVo()
	local cardData = self:getCardData()
	if cardData then
		for k, v in pairs(cardData) do
			if v[3] == 1 then -- 已经领了奖励了
				openNum = openNum + 1
			end
		end
	end
	return openNum
end

-- 判断当前轮挑战结束了没
function acYrjVoApi:checkCurRoundEnd()
	local isEnd = true
	local cardInfo = self:getCardData()
	for k, v in pairs(cardInfo) do
		if v[3] == 0 then
			isEnd = false
			do break end
		end
	end
	return isEnd
end

-- 判断当前是否需要重新开始新一轮（没选过奖励类型 || 当前轮挑战已经完成）
function acYrjVoApi:checkNeedRestart()
	local isEnd = self:checkCurRoundEnd()
	local curRewardType = self:getCurRewardType()
	local needRestart = false
	if curRewardType and curRewardType > 0 and isEnd == false then -- 本轮没结束
		needRestart = false
	elseif isEnd == true then -- 本轮结束了
		needRestart = true
	elseif curRewardType == 0 or curRewardType == nil then -- 没选过奖励
		needRestart = true
	end
	return needRestart
end

-- 当前翻卡片需要消耗的是什么
function acYrjVoApi:getCurCostItemInfo()
	local acVo = self:getAcVo()
	local costItemCfg = self:getAcCfg("cardProp")
	local cardCost = self:getAcCfg("cardCost")
	local drawItem = FormatItem(costItemCfg)[1]
	local itemInfo, leftNum
	if acVo.freeDrawTime and acVo.freeDrawTime > 0 then	-- 有免费次数
		itemInfo = FormatItem({u={gem=0}})[1]
		leftNum = playerVoApi:getGems()
	elseif self:getAcItemNum(drawItem.type, drawItem.key) > 0 then -- 有活动道具
		itemInfo = FormatItem(cardCost)[1]
		leftNum = playerVoApi:getGems()
	else -- 花钻石
		local needGoldNum = self:getAcCfg("gem")
		itemInfo = FormatItem({u={gem=needGoldNum}})[1]
		leftNum = playerVoApi:getGems()
	end	
	local needNum = itemInfo.num
	
	return itemInfo, needNum, leftNum
end

-- 判断某张牌的状态
-- status 0 没翻过 1 翻过
-- rIndex 翻到的是哪个奖励
-- cardSide 0 反面 1 正面
function acYrjVoApi:getCardStatus(cardIndex)
	local vo = self:getAcVo()
	local cardData = self:getCardData(cardIndex)
	local rIndex = math.floor(cardData[1]) -- 翻到的是那个奖励，对pool中的奖励顺序
	local status = (rIndex and rIndex > 0) and 1 or 0
	local cardSide = cardData[2] -- 当前的牌面是正面好事反面
	return status, rIndex, cardSide
end

-- 判断翻过牌没有
function acYrjVoApi:checkIsNewTurn()
    local isNew = false
	local vo = self:getAcVo()
	if vo.snum == 0 then
		isNew = true
	end
    return isNew
end

-- 当前轮的奖池
function acYrjVoApi:getCurRPool()
	local rewardPool = {}
	local vo = self:getAcVo()
	if vo and vo.spool then
		for k, v in pairs(vo.spool) do
			local singleItem = FormatItem(v)[1]
			for i = 1, 2, 1 do
				table.insert(rewardPool, singleItem)
			end
		end
	end
    return rewardPool
end

-- 原始的奖池数据
function acYrjVoApi:getCurRPool_origin()
	local vo = self:getAcVo()
	local rewardTb = {}
	if vo.spool then
		rewardTb = vo.spool
	end
	return rewardTb
end

-- 根据奖励的index获得对应的奖励信息
function acYrjVoApi:getItemByIndex(rewardIndex)
	local vo = self:getAcVo()
	local rewardInfo
	local rPool = self:getCurRPool_origin()
	if rewardIndex and rPool[rewardIndex] then
		rewardInfo = FormatItem(rPool[rewardIndex])[1]
	end
	return rewardInfo
end

-- 礼包的种类数量
function acYrjVoApi:getGiftCount()
	local allGiftCfg = acYrjVoApi:getGiftCfg()
	return #allGiftCfg
end

-- 当前总的免费翻牌次数和剩余免费次数
function acYrjVoApi:getFreeDrawTime()
	local vo = self:getAcVo()
	local leftFreeNum = vo.freeDrawTime or 0
	local totalFreeeNum = self:getAcCfg("freeNum")
	local chargeCfg = acYrjVoApi:getAcCfg("charge")
    local chargeSchedule = vo.chargeSchedule or 0
	for k, v in pairs(chargeCfg) do
		if chargeSchedule >= v then
			totalFreeeNum = totalFreeeNum + 1
		end
	end
	return totalFreeeNum, leftFreeNum

end

-- 获取牌面中某个位置是否已经被翻过，以及对应的奖励内容
function acYrjVoApi:getCardAwardByIndex(cardIndex)
	local originPool = self:getCurRPool_origin()
	local cardInfo = self:getCardData(cardIndex)
	local rIndex = math.floor(cardInfo[1])
	local rData = originPool[rIndex] -- 翻到的奖励信息
	return FormatItem(rData)[1]
end

-- 一个带今日不在提示的确认弹板
function acYrjVoApi:showDailyPrompt(costNum, layerNum, content, key, sureFunc)
	local function gotoChargeFun()
		G_goToDialog("gb",layerNum,true)
	end
	if playerVoApi:getGems()<costNum then
    	smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{costNum}), nil, layerNum + 1)
    else
		local params = {}
		params.content = content or ""
		params.name = key or nil
		if self:checkNeedPrompt(params.name)==true then
			G_showDailyPromptSmallDialog(layerNum,params,sureFunc)
		else
			if sureFunc then
				sureFunc()
			end
		end
    end
end

function acYrjVoApi:checkNeedPrompt(name)
	local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key=zoneId.."@"..uid.."@dailyPrompt".."@"..name
    local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr==nil or valueStr=="" then
    	return true 
    else
    	valueStr = tonumber(valueStr) or 0
    	if G_isToday(valueStr)==true then
	    	return false
	    else
	    	return true
	    end
    end
end
------------------------------------------------------------------------------------------------

-- 刷新接口
function acYrjVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.foolday2022 then
			acYrjVoApi:updateData(sData.data.foolday2022)
			if callback then
				callback()
			end
		end
	end
	socketHelper:yrj_refresh(realSwitchSubTab)
end

-- 领取充值奖励
function acYrjVoApi:getChargeReward(giftId, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.foolday2022 then
				acYrjVoApi:updateData(sData.data.foolday2022)
			end

			if sData.data.rewards then
				FormatItem2(sData.data.rewards, true, true)
			end
			
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_yrj2022_giftReward_"..giftId, 1)
		end
	end
	socketHelper:yrj_getChargeReward(giftId, requestCallBack)
end

-- 直购测试
function acYrjVoApi:chargeTest(giftId, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data and sData.data.foolday2022 then
			acYrjVoApi:updateData(sData.data.foolday2022)
			if callback then
				callback()
			end
		end
	end
	socketHelper:yrj_testCharge(giftId, requestCallBack)
end

-- 刷新奖池的奖励
function acYrjVoApi:refreshRewardPool(poolType, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data and sData.data.foolday2022 then
			acYrjVoApi:updateData(sData.data.foolday2022)
			if callback then
				callback()
			end

			-- 打点
			G_dadian2("ac_yrj2022_refreshPool_"..poolType, 1)
		end
	end
	socketHelper:yrj_refreshRewardPool(poolType, requestCallBack)
end

-- 翻牌
function acYrjVoApi:turnCard(cardIndex, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data and sData.data.foolday2022 then
			acYrjVoApi:updateData(sData.data.foolday2022)
			if callback then
				callback(sData)
			end

			-- 打点
			G_dadian2("ac_yrj2022_openCard", 1)
		end
	end
	socketHelper:yrj_turnCard(cardIndex, requestCallBack)
end

-- 打开主界面（选奖池的界面）
function acYrjVoApi:showMainDialog(layerNum)
	local acTitle = "activity_foolday2022_title"
	local vo = self:getAcVo()
	if vo.appear and vo.appear > 1 then
		acTitle = "activity_foolday2022_title_v"..vo.appear
	end
	local openDialog=acYrjDialog:new()
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum+1);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 抽奖界面（翻牌界面）
function acYrjVoApi:showDrawDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYrjDrawDialog"
	local acTitle = "activity_foolday2022_title"
	local vo = self:getAcVo()
	if vo.appear and vo.appear > 1 then
		acTitle = "activity_foolday2022_title_v"..vo.appear
	end
	local openDialog=acYrjDrawDialog:new(refreshCallFunc)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum+1);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 买礼包的界面
function acYrjVoApi:showGiftBuyDialog(layerNum, callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYrjGiftBuyDialog"
	local openDialog=acYrjGiftBuyDialog:new(callBack)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum+1);
	sceneGame:addChild(vd,layerNum + 1)
end
