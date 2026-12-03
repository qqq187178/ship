acFymmVoApi={
	
}

function acFymmVoApi:getAcVo()
	return activityVoApi:getActivityVo("fymm")
end

function acFymmVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFymmVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acFymmVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acFymmVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	-- 有礼包奖励
	local showGiftId, rewardBeginIndex = self:getFirstShowGiftId()
	if rewardBeginIndex > 0 then
		do return true end
	end

	return canReward
end

-- 活动时间的字符串
function acFymmVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acFymmVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

function acFymmVoApi:getBuyStAndEt()
	local vo = self:getAcVo()
	local buySt, buyEt = 0, 0
	if vo and vo.buySt and vo.buySt > 0 then
		buySt = vo.buySt
		if vo.et then
			local acEt = vo.et
			buyEt = math.min(acEt, vo.buySt + self:getAcCfg("giftTime"))
		end
	end
	return buySt, buyEt
end

function acFymmVoApi:checkFymmNeedShow()
	-- do return true end -- todo

	local needShow = false
	if self:acIsStop() == true then
		do return needShow end
	end

	-- 玩家等级
	local levelLimit = self:getAcCfg("levelLimit")
	local playerLv = playerVoApi:getPlayerLevel()
	if playerLv < levelLimit then -- 等级不够
		do return needShow end
	end

	-- 礼包的购买的截止时间
	local buySt, buyEt = self:getBuyStAndEt()
	if buyEt > 0 and base.serverTime < buyEt and self:checkAllBought() == false then
		needShow = true
	end
	return needShow
end

-- 某个礼包的配置
function acFymmVoApi:getGiftCfg(giftId, isAll)
	if giftId ~= nil then
		return self:getAcCfg("giftList")[giftId]
	elseif isAll == true then
		return self:getAcCfg("giftList")
	end
end

-- 礼包的类型数量
function acFymmVoApi:getGiftCount()
	local giftCount = 0
	local allGift = acFymmVoApi:getGiftCfg(nil, true)
	for k, v in pairs(allGift) do
		if v~= nil then
			giftCount = giftCount + 1
		end
	end
	return giftCount
end

-- 当前第一个可购买或者可领取奖励的礼包对应的id
function acFymmVoApi:getFirstShowGiftId()
	local giftId = "g1"
    local giftCount = self:getGiftCount()
	local rewardBeginIndex = -1
    for i = 1, giftCount, 1 do
        local gId = "g"..i
		if self:checkHasGiftReward(gId) == true then
			giftId = gId
			rewardBeginIndex = i
			do break end
		end

		if self:checkCanBuyByGiftId(gId) == true then
			giftId = gId
			do break end
		end
    end
	return giftId, rewardBeginIndex
end

-- 某个礼包的当前购买数据
function acFymmVoApi:getGiftDataById(giftId)
	local buyData = {
		0, -- 购买次数
		0  -- 领取奖励的次数
	}

	local giftCfg = self:getGiftCfg(giftId)
	if giftCfg then
		local vo=self:getAcVo()
		if giftCfg.giftType == 1 then
			if vo and vo.buyRecord and vo.buyRecord[giftId] then
				buyData[1] = vo.buyRecord[giftId]
			end
		else
			buyData[1] = 0
		end

		if vo and vo.rewardGotRecord and vo.rewardGotRecord[giftId] then
			buyData[2] = vo.rewardGotRecord[giftId]
		end
	end
	return buyData
end

-- 某个礼包是不是有可以领取的奖励
-- giftType=礼包类型（1=直购，2=消耗钻石，3=免费领取）
function acFymmVoApi:checkHasGiftReward(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = self:getGiftCfg(giftId)
	local hasReward = false
	local buyNum = giftData[1]
	local getRewardNum = giftData[2]

	-- 前置的礼包领完奖励或者没有前置礼包
	local preGid = giftCfg.preGid
	if preGid == nil or (preGid ~= nil and acFymmVoApi:checkHasGetReward(preGid) == true) then
		if giftCfg.giftType == 1 or giftCfg.giftType == 2 then
			-- 购买次数大于0 && 礼包购买次数大于领奖次数
			if buyNum > 0 and getRewardNum <= 0 then
				hasReward = true
			end
		elseif giftCfg.giftType == 3 then
			hasReward = (getRewardNum <= 0)
		end
	end
	return hasReward
end

-- 判断某个礼包是不是领完奖励了
--（1=直购，2=消耗钻石，3=免费领取）
function acFymmVoApi:checkHasGetReward(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = self:getGiftCfg(giftId)
	local getRewardNum = giftData[2] or 0
	return getRewardNum > 0
end

-- 判断某个礼包是不是可以购买
function acFymmVoApi:checkCanBuyByGiftId(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = self:getGiftCfg(giftId)
	local curBuyNum = giftData[2] or 0
	local canBuy = false
	local buyFlag = 0

	if curBuyNum <= 0 then
		if giftCfg.preGid ~= nil then -- 有前置礼包
			-- 前置礼包奖励领了之后才能买
			if self:checkHasGetReward(giftCfg.preGid) == true then
				canBuy = true
			else
				canBuy = false
				buyFlag = -1
			end
		else -- 没有前置礼包
			if self:checkHasGetReward(giftId) == false then
				canBuy = true
			end
		end
	end
	return canBuy, buyFlag
end

-- 判断礼包是不是全购买完了（只判断最后一个礼包的奖励领取状态就可以了） ps：每个礼包最多能领一次奖励
function acFymmVoApi:checkAllBought()
	local maxGiftId = self:getAcCfg("lastGid")
	local allBought = false
	-- 领过奖励了就算是购买完了
	local giftData = self:getGiftDataById(maxGiftId)
	local rewardGetNum = giftData[2]
	if rewardGetNum > 0 then
		allBought = true
	end
	return allBought
end

-- 需要展示的三个礼包id（从当前这个开始往后找1~3个礼包id）
function acFymmVoApi:showGiftId()
	local idTb = {}
	local firstShowId = self:getFirstShowGiftId() -- 当前可以购买或者领奖的礼包id
	table.insert(idTb, firstShowId)
	local giftCfg = self:getGiftCfg(firstShowId)
	if giftCfg.nextGid ~= nil then
		local maxSize = 3
		local nextGiftId = giftCfg.nextGid
		local nextGiftCfg = self:getGiftCfg(nextGiftId)
		for i = 1, maxSize, 1 do
			if nextGiftId ~= nil and nextGiftCfg ~= nil then
				table.insert(idTb, nextGiftId)
				if nextGiftCfg.nextGid ~= nil then
					nextGiftId = nextGiftCfg.nextGid
					nextGiftCfg = self:getGiftCfg(nextGiftId)
				else
					nextGiftId = nil
					nextGiftCfg = nil
				end
			end
		end
	end

	return idTb
end

-- 刷新接口
function acFymmVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.fymm then
			acFymmVoApi:updateData(sData.data.fymm)
			if callback then
				callback()
			end
		end
	end
	socketHelper:fymm_refresh(realSwitchSubTab)
end

-- 领取充值奖励或者钻石购买道具
function acFymmVoApi:getChargeReward(giftId, callback)
	local giftCfg = self:getGiftCfg(giftId)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acFymmVoApi:updateData(sData.data.fymm)
			if sData.data.fymm and sData.data.fymm.reward then
				FormatItem2(sData.data.fymm.reward, true, true)
			end

			-- 刷新钻石数量
			if giftCfg and giftCfg.giftType == 2 then
				local costGems = giftCfg.price
				playerVoApi:setGems(playerVoApi:getGems() - costGems)
			end

			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_fymm_giftReward_"..giftId, 1)
		end
	end
	socketHelper:fymm_getChargeReward(giftId, requestCallBack)
end

-- 直购测试
function acFymmVoApi:chargeTest(product_name, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acFymmVoApi:updateData(sData.data.fymm)
			if callback then
				callback()
			end
		end
	end
	socketHelper:fymm_testCharge(product_name, requestCallBack)
end

-- 活动主界面
function acFymmVoApi:showDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFymmDialog"
	local openDialog=acFymmDialog:new()
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end