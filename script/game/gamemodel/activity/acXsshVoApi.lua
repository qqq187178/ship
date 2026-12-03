acXsshVoApi={
	rankNum = -1,
}

function acXsshVoApi:getAcVo()
	return activityVoApi:getActivityVo("xssh")
end

function acXsshVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXsshVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acXsshVoApi:clearAll()
    self.rankNum = -1
end

function acXsshVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acXsshVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end
	canReward = self:hasScoreR()
	if canReward == false then
		canReward = self:hasGiftR()
	end

	if canReward == false then
		canReward = self:hasRankR()
	end

	return canReward
end

-- 是不是领奖期
function acXsshVoApi:isRewardTime(showTips)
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
function acXsshVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acXsshVoApi:getAcCfg(key)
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
function acXsshVoApi:getShopCoinNum()
	local shopProp = self:getShopPropInfo()
	local vo=self:getAcVo()
	local coinNum = 0
	if vo and vo[shopProp.key] then
		coinNum = vo[shopProp.key]
	end
	return coinNum
end

-- 当前已经累计获得的VIP点数
function acXsshVoApi:getCurVP()
	local vo=self:getAcVo()
	local vipPoint = 0
	if vo and vo.vp then
		vipPoint = vo.vp
	end
	return vipPoint
end

-- 当前已经达到的积分倍率的对应配置的下标
function acXsshVoApi:getRateIndex()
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
function acXsshVoApi:getRateCfg(rateIndex)
	if rateIndex then
		return self:getAcCfg("multiple")[rateIndex], self:getAcCfg("vip")[rateIndex]
	else
		return self:getAcCfg("multiple"), self:getAcCfg("vip")
	end
end

-- 当日已经购买道具的次数
function acXsshVoApi:getPropBuyNum()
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

function acXsshVoApi:getDrawPropInfo()
	local proCfg = self:getAcCfg("Uitem")
	return FormatItem(proCfg)[1]
end

function acXsshVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo then
		if vo[key] then
			itemNum = vo[key]
		end
	end
	return itemNum
end

function acXsshVoApi:addAcItem(key, num)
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
function acXsshVoApi:getGiftBuyInfo()
	local vo = self:getAcVo()
	local buyInfo
	if vo and vo.buy then -- {{总购买次数, 直购奖励状态--1直购后没领奖 0领完直购奖励}}
		buyInfo = vo.buy
	else
		buyInfo = {}
	end
	return buyInfo
end

-- 获取某个礼包的配置
function acXsshVoApi:getGiftCfg(gIdx)
	if gIdx then
		return self:getAcCfg("activebox")[gIdx]
	else
		return self:getAcCfg("activebox")
	end

end

-- 某个礼包的奖励领取状态 -- 0 可领奖 -1 没买 -2 已买完
function acXsshVoApi:getGiftRewardFlag(gIdx)
	local vo = self:getAcVo()
    local giftBuyInfo = self:getGiftBuyInfo()
	local giftCfg = self:getGiftCfg(gIdx)
	local buyType = giftCfg.weight -- 3免费  2钻石  1直购
	local buyLimit = giftCfg.lim

	local rFlag = -1

	local buyNum = 0 -- 礼包购买次数
	if giftBuyInfo and giftBuyInfo["i"..gIdx] then
		if buyType == 1 then
			buyNum = giftBuyInfo["i"..gIdx][2] or 0
		else
			buyNum = giftBuyInfo["i"..gIdx] or 0
		end
	end

	if buyType == 3 then
		if (buyLimit == nil) or (buyLimit > buyNum) then
			rFlag = 0
		elseif buyNum >= buyLimit then
			rFlag = -2
		end
	elseif buyType == 2 then
		if buyLimit and buyNum >= buyLimit then
			rFlag = -2
		end
	elseif buyType == 1 and giftBuyInfo["i"..gIdx] then
		local getRTime = giftBuyInfo["i"..gIdx][1] or 0 -- 已经领奖的次数
		if getRTime < buyNum then
			rFlag = 0
		else
			if buyLimit and buyNum >= buyLimit then
				rFlag = -2
			end
		end
	end

	return rFlag, buyNum
end

-- 是不是有可领取的任务奖励
function acXsshVoApi:hasScoreR()
	local hasReward = false
	local vo=self:getAcVo()

	local scoreRCfg = self:getAcCfg("sreward")
	local curScore = self:getAcScore()
	if vo and activityVoApi:isStart(vo) == true then
		for k, v in pairs(scoreRCfg) do
			local needScore = v.score
			local rFlag = self:getScoreRFlag(k)
	
			if curScore >= v.score and rFlag ~= 1 and self:isRewardTime() == false then
				hasReward = true
				do break end
			end
		end
	end

	return hasReward
end

-- 某个任务的配置
function acXsshVoApi:getTaskCfg(k)
	local vo=self:getAcVo()
	local cfg = {}
	if vo and vo.acCfg and vo.acCfg.task then
		cfg = vo.acCfg.task[k]
	end
	return cfg
end

-- 某资源的捐献次数
function acXsshVoApi:getDTaskInfo()
	local vo=self:getAcVo()
	local info = {}
	if vo and vo.dInfo then
		info = vo.dInfo
	end
	return info
end

-- 任务数据
function acXsshVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	if vo then
		-- 捐献任务
		local dTask = self:getAcCfg("dtask")
		for k, v in pairs(dTask) do
			table.insert(tb, {tKey=v.key, cfg=v})
		end
		-- 普通任务
		for k,v in pairs(vo.acCfg.task) do	
			table.insert(tb, {tKey=v.key, cfg=v})
		end
	end
	return tb
end

-- 是不是有可领取的礼包奖励
function acXsshVoApi:hasGiftR()
	local hasR = false
	local giftTb = self:getGiftCfg()
	for k, v in pairs(giftTb) do
		if self:getGiftRewardFlag(k) == 0 and self:isRewardTime() == false then
			hasR = true
			do break end
		end
	end
	return hasR
end

-- 当前自己的积分排名
function acXsshVoApi:getSelfRank()
	return self.rankNum
end

-- 当前是不是有排行奖励可领取
function acXsshVoApi:hasRankR()
	local vo = self:getAcVo()
	local rankNum = self:getSelfRank()
	if rankNum > 0 and self:isRewardTime() == true and vo and vo.rw ~= 1 then
		return true
	else
		return false
	end
end

function acXsshVoApi:getAcScore()
	local vo=self:getAcVo()
	local num = 0
	if vo then
		num = vo.score or 0
	end
	return num
end

function acXsshVoApi:getScoreRFlag(rIndex)
	local vo=self:getAcVo()

	if vo and vo.scoreR then
		return vo.scoreR["i"..rIndex] or 0
	end
end

-- 评分奖励数据
function acXsshVoApi:getScoreRewardData()
	local vo=self:getAcVo()

	local tb = {}
	local scoreRCfg = self:getAcCfg("sreward")
	local curScore = self:getAcScore()

	for k, v in pairs(scoreRCfg) do
		local needScore = v.score
		local rFlag = self:getScoreRFlag(k)

		local temp = {}
		temp.cfg = v
		temp.rFlag = rFlag
		temp.index = k

		local sortIdx = k

		if curScore >= v.score then
			if rFlag == 1 then -- 已经领过了
				sortIdx = k + 1000
			end
		else -- 没到条件的
			sortIdx = k + 100
		end
		temp.sortIdx = sortIdx

		table.insert(tb, temp)
	end
	
	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

-- 刷新接口
function acXsshVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.xssh then
			self:updateData(sData.data.xssh)
			if callback then
				callback()
			end
		end
	end
	socketHelper:xssh_refresh(realSwitchSubTab)
end

-- 捐资源
function acXsshVoApi:donate(rType, time, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end		
			self:updateData(sData.data.xssh)

			if callback then
				callback(sData.data.xssh)
			end
		end
	end
	socketHelper:xssh_donate(rType, time, requestCallBack)
end

-- 领评分奖励
function acXsshVoApi:getScoreR(rIdx, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			-- if rIdx then
			-- 	G_dadian2("ac_xssh_score_"..rIdx, 1)
			-- else
			-- 	local vo=self:getAcVo()

			-- 	local scoreRCfg = self:getAcCfg("sreward")
			-- 	local curScore = self:getAcScore()
			-- 	for k, v in pairs(scoreRCfg) do
			-- 		local needScore = v.score
			-- 		local rFlag = self:getScoreRFlag(k)
			
			-- 		if curScore >= v.score and rFlag ~= 1 then
			-- 			G_dadian2("ac_xssh_score_"..k, 1)
			-- 		end
			-- 	end
			-- end
			if sData.data.xssh then
				self:updateData(sData.data.xssh)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:xssh_scoreR(rIdx, requestCallBack)
end

-- 买消耗钻石的礼包
function acXsshVoApi:buy_gemGift(gid, callback, costGemNum)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if sData.data.xssh then
				self:updateData(sData.data.xssh)
			end

			-- 钻石数量更新
			if costGemNum > 0 then
				playerVoApi:setGems(playerVoApi:getGems()-costGemNum)
			end

			if callback then
				callback()
			end
			G_dadian2("ac_xssh_gift"..gid, 1)
		end
	end
	socketHelper:xssh_buyGift(gid, requestCallBack)
end

-- 领直购奖励
function acXsshVoApi:getZGReward(gid, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if sData.data.xssh then
				self:updateData(sData.data.xssh)
			end

			if callback then
				callback()
			end
			G_dadian2("ac_xssh_gift"..gid, 1)
		end
	end
	socketHelper:xssh_getZGReward(gid, requestCallBack)
end

-- 领排行奖励
function acXsshVoApi:getRankReward(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if sData.data.xssh then
				self:updateData(sData.data.xssh)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:xssh_getRankReward(requestCallBack)
end

-- 获取排行数据
function acXsshVoApi:getRank(callback)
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
	socketHelper:xssh_getRank(requestCallBack)
end

-- 活动主界面
function acXsshVoApi:showDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXsshDialog"
	local openDialog=acXsshDialog:new()
	-- 任务、礼包、排行
	local tabTb={getlocal("ac_xssh_tab1"), getlocal("ac_xssh_tab2"), getlocal("ac_xssh_tab3")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("activity_xssh_title"), true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

function acXsshVoApi:showScoreSD(layerNum, closeCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXsshScoreRewardSD"
	local td = acXsshScoreRewardSD:new(closeCallFunc)
	local titleStr = getlocal("ac_xssh_rTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 755, noTouch=true}
	td:init(params)
end