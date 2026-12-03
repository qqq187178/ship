acJyxzVoApi={
	rankNum = -1,
}

function acJyxzVoApi:getAcVo()
	return activityVoApi:getActivityVo("jyxz")
end

function acJyxzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJyxzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJyxzVoApi:clearAll()
    self.rankNum = -1
end

function acJyxzVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acJyxzVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end
	canReward = self:hasGiftR()

	if canReward == false then
		canReward = self:hasRankR()
	end

	return canReward
end

-- 是不是领奖期
function acJyxzVoApi:isRewardTime(showTips)
	local isRewardTime = false
	local vo = self:getAcVo()
	if vo and (vo.et and vo.et - base.serverTime < 86400) then
		isRewardTime = true
	end
	if showTips == true and isRewardTime == true then
		G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
	end
	return isRewardTime
end

-- 活动时间的字符串
function acJyxzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acJyxzVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 当前的商店代币数量
function acJyxzVoApi:getShopCoinNum()
	local shopProp = self:getShopPropInfo()
	local vo=self:getAcVo()
	local coinNum = 0
	if vo and vo[shopProp.key] then
		coinNum = vo[shopProp.key]
	end
	return coinNum
end

-- 当前已经累计获得的VIP点数
function acJyxzVoApi:getCurVP()
	local vo=self:getAcVo()
	local vipPoint = 0
	if vo and vo.vp then
		vipPoint = vo.vp
	end
	return vipPoint
end

-- 当前已经达到的积分倍率的对应配置的下标
function acJyxzVoApi:getRateIndex()
	local rateIndex = 0
	local curVP = self:getCurVP()
	local multiple, vip = self:getRateCfg()
	for k, v in pairs(vip) do
		if curVP >= v then
			rateIndex = rateIndex + 1
		end
	end

	return rateIndex
end

-- 积分倍率已经对应需要的VIP点数
function acJyxzVoApi:getRateCfg(rateIndex)
	if rateIndex then
		return self:getAcCfg("multiple")[rateIndex], self:getAcCfg("vip")[rateIndex]
	else
		return self:getAcCfg("multiple"), self:getAcCfg("vip")
	end
end

-- 当日已经购买道具的次数
function acJyxzVoApi:getPropBuyNum()
	local curBuyNum = 0
	local buyLimit = self:getAcCfg("dnum")
	local vo=self:getAcVo()
	if vo.dts == 0 or G_isToday(vo.dts) == false then -- 跨天或者没买过
		curBuyNum = 0
	else
		if vo and vo.dnum then
			curBuyNum = vo.dnum
		end
	end
	return curBuyNum, buyLimit
end

function acJyxzVoApi:getDrawPropInfo()
	local proCfg = self:getAcCfg("Uitem")
	return FormatItem(proCfg)[1]
end

function acJyxzVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo then
		if vo[key] then
			itemNum = vo[key]
		end
	end
	return itemNum
end

function acJyxzVoApi:addAcItem(key, num)
	local vo=self:getAcVo()
	if vo == nil then
		do return end
	end
	local oldNum = self:getAcItemNum(key)
	if vo[key] then
		vo[key] = oldNum + num
	else
		vo[key] = num
	end
end

-- 礼包购买数据
function acJyxzVoApi:getGiftBuyInfo()
	local vo = self:getAcVo()
	local buyInfo
	if vo and vo.buy then -- {{总购买次数, 直购奖励状态--1直购后没领奖 0领完直购奖励}}
		buyInfo = vo.buy
	end
	return buyInfo
end

-- 获取某个礼包的配置
function acJyxzVoApi:getGiftCfg(gIdx)
	if gIdx then
		return self:getAcCfg("activebox")[gIdx]
	else
		return self:getAcCfg("activebox")
	end

end


-- 某个礼包的奖励领取状态 -- 0 可领奖 -1 没买 -2 已买完
function acJyxzVoApi:getGiftRewardFlag(gIdx)
	local vo = self:getAcVo()
    local giftBuyInfo = self:getGiftBuyInfo()
	local giftCfg = self:getGiftCfg(gIdx)
	local buyType = giftCfg.weight -- 1免费  2钻石  3直购
	local buyLimit = giftCfg.lim

	local rFlag = -1

	local buyNum = 0
	local zgRFlag = 0
	if giftBuyInfo and giftBuyInfo["i"..gIdx] then
		buyNum = giftBuyInfo["i"..gIdx][1] or 0
		zgRFlag = giftBuyInfo["i"..gIdx][2] or 0
	end

	if buyType == 1 then
		if (buyLimit == nil) or (buyLimit > buyNum) then
			rFlag = 0
		elseif buyNum >= buyLimit then
			rFlag = -2
		end
	elseif buyType == 2 then
		if buyLimit and buyNum >= buyLimit then
			rFlag = -2
		end
	elseif buyType == 3 then
		if zgRFlag == 1 then
			rFlag = 0
		else
			if buyLimit and buyNum >= buyLimit then
				rFlag = -2
			end
		end
	end

	return rFlag, buyNum
end

-- 是不是有可领取的礼包奖励
function acJyxzVoApi:hasGiftR()
	local hasR = false
	local giftTb = self:getGiftCfg()
	for k, v in pairs(giftTb) do
		if self:getGiftRewardFlag(k) == 0 then
			hasR = true
			do break end
		end
	end
	return hasR
end

-- 当前自己的积分排名
function acJyxzVoApi:getSelfRank()
	return self.rankNum
end

-- 当前是不是有排行奖励可领取
function acJyxzVoApi:hasRankR()
	local vo = acJyxzVoApi:getAcVo()
	local rankNum = self:getSelfRank()
	if rankNum > 0 and self:isRewardTime() == true and vo and vo.rw ~= 1 then
		return true
	else
		return false
	end
end

-- -- 刷新接口
-- function acJyxzVoApi:requestInitData(callback)
-- 	local function realSwitchSubTab(fn,data)
-- 		local ret,sData=base:checkServerData(data)
-- 		if ret==true and sData.data.jyxz then
-- 			self:updateData(sData.data.jyxz)
-- 			if callback then
-- 				callback()
-- 			end
-- 		end
-- 	end
-- 	socketHelper:jyxz_refresh(realSwitchSubTab)
-- end

-- 买消耗钻石的礼包
function acJyxzVoApi:buy_gemGift(gid, callback, costGemNum)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if sData.data.jyxz then
				self:updateData(sData.data.jyxz)
			end

			-- 钻石数量更新
			if costGemNum > 0 then
				playerVoApi:setGems(playerVoApi:getGems()-costGemNum)
			end

			if callback then
				callback()
			end
			G_dadian2("ac_jyxz_gift"..gid, 1)
		end
	end
	socketHelper:jyxz_buyGift(gid, requestCallBack)
end

-- 领直购奖励
function acJyxzVoApi:getZGReward(gid, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if sData.data.jyxz then
				self:updateData(sData.data.jyxz)
			end

			if callback then
				callback()
			end
			G_dadian2("ac_jyxz_gift"..gid, 1)
		end
	end
	socketHelper:jyxz_getZGReward(gid, requestCallBack)
end

-- 领排行奖励
function acJyxzVoApi:getRankReward(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.jyxz and sData.data.jyxz.reward then
				FormatItem2(sData.data.jyxz.reward, true, true)
			end

			if sData.data.jyxz then
				self:updateData(sData.data.jyxz)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:jyxz_getRankReward(requestCallBack)
end

-- 获取排行数据
function acJyxzVoApi:getRank(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.rlist then
				if callback then
					callback(sData.data.rlist)
				end

				if sData.data.rlist[2] then
					self.rankNum = sData.data.rlist[2]
				end
			end
		end
	end
	socketHelper:jyxz_getRank(requestCallBack)
end

-- 选择概率提升的家具目标
function acJyxzVoApi:choice(cid, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then			
			self:updateData(sData.data.jyxz)

			if callback then
				callback(sData.data.jyxz)
			end
		end
	end
	socketHelper:jyxz_choice(cid, requestCallBack)
end

-- 活动主界面
function acJyxzVoApi:showDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJyxzDialog"
	local openDialog=acJyxzDialog:new()
	local tabTb={getlocal("ac_jyxz_tab1"), getlocal("ac_jyxz_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("activity_jyxz_title"), true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

-- 选择家具弹板
function acJyxzVoApi:showSelectFurnSD(layerNum, selectCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJyxzSelectSD"
	local td = acJyxzSelectSD:new(selectCallBack)
	local titleStr = getlocal("heroMiniSter_lb13")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 440, noTouch=true}
	td:init(params)
end