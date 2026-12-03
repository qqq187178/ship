acYhzcVoApi={
	
}

function acYhzcVoApi:getAcVo()
	return activityVoApi:getActivityVo("yhzc")
end

function acYhzcVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYhzcVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acYhzcVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acYhzcVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end

	-- 任务奖励
	local hasTaskR = self:checkHasTaskR()
	if hasTaskR == true then
		do return true end
	end
	-- 宝箱奖励
	local hasChargeR = self:checkHasBoxR()
	if hasChargeR == true then
		do return true end
	end
	return canReward
end

-- 活动时间的字符串
function acYhzcVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acYhzcVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 当前是活动第几天
function acYhzcVoApi:getAcCurDay()
	local vo=self:getAcVo()
	local days = 1
	if vo and vo.st then
		local acSt = vo.st
		local duringTime = base.serverTime - acSt
		days = math.ceil(duringTime/86400)
	end
	return days
end

-- 当前的活动积分
function acYhzcVoApi:getCurScore()
	local vo=self:getAcVo()
	local score = 0
	if vo and vo.score then
		score = vo.score
	end
	return score
end

-- 任务配置
function acYhzcVoApi:getTaskCfg(tid)
	local tCfg = self:getAcCfg("taskList")
	if tid then
		return tCfg[tid]
	else
		return tCfg
	end
end

-- 任务数据
function acYhzcVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	if vo then
		local allTaskCfg = self:getTaskCfg()
		local curDay = self:getAcCurDay()
		for k,v in pairs(allTaskCfg) do
			local cfg=v
			if curDay == v.openday then
				local info=self:getTaskSData(k)
				local sortIdx=cfg.index
				local taskAwardState = self:getTaskAwardState(k)
				local realIndex = k
				if taskAwardState == 2 then  -- 完成的
					sortIdx=cfg.index+10000
				elseif taskAwardState == 1 then -- 可领奖的
					sortIdx=cfg.index+10
				else -- 没完成的
					sortIdx=cfg.index+1000
				end
				table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx, realIdx=realIndex})
			end
		end
	
		local function sortFun(a,b)
			return a.sortIdx<b.sortIdx
		end
		table.sort(tb, sortFun)
	end
	return tb
end

-- 判断任务奖励是否可领取  k == 配置里面的index  （0 未完成 1 可领取但是没领取 2 完成了）
function acYhzcVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local canGetRTime = 0 -- 可领取奖励的次数
	local taskData = self:getTaskSData(k)
	local acTaskCfg = self:getTaskCfg(k)

	local sch = taskData[1] -- 任务进度
	local getRNum = taskData[2] -- 领取奖励次数
	local needSch = acTaskCfg.value

	local canGetNum = math.floor(sch/needSch) -- 可以领奖的次数
	if getRNum >= acTaskCfg.limittimes  then -- 已经完成了
		state = 2
	else
		if canGetNum > 0 and canGetNum then -- 可领奖
			state = 1
			canGetRTime = math.min(canGetNum, acTaskCfg.limittimes-getRNum)
		else -- 没完成
			state = 0
		end
	end

	return state, canGetRTime
end

-- 某个任务的服务器数据
function acYhzcVoApi:getTaskSData(k)
	local retData = {0, 0}
	local vo=self:getAcVo()
	if vo and vo.task and vo.task[k] then
		retData = vo.task[k]
	end
	return retData
end

-- 是不是有可以领取的任务奖励
function acYhzcVoApi:checkHasTaskR()
	local hasReward = false
	local vo=self:getAcVo()
	if vo then
		local allTaskCfg = self:getTaskCfg()
		for k,v in pairs(allTaskCfg) do
			local taskAwardState = self:getTaskAwardState(k)
			if taskAwardState == 1 then
				hasReward = true
				do break end
			end
		end
	end
	return hasReward
end

-- 是不是有可以领取的进度奖励
function acYhzcVoApi:checkHasBoxR()
	local hasReward = false
	local showGiftId, rewardBeginIndex = self:getFirstShowGiftId()
	if rewardBeginIndex > 0 then
		do return true end
	end
	return hasReward
end

-- 某个礼包的配置
function acYhzcVoApi:getGiftCfg(giftId, isAll)
	if giftId ~= nil then
		return self:getAcCfg("rewardList")[giftId]
	elseif isAll == true then
		return self:getAcCfg("rewardList")
	end
end

-- 礼包的类型数量
function acYhzcVoApi:getGiftCount()
	local giftCount = 0
	local allGift = self:getGiftCfg(nil, true)
	if allGift then
		giftCount = #allGift
	end
	return giftCount
end

-- 当前第一个可购买或者可领取奖励的礼包对应的id
function acYhzcVoApi:getFirstShowGiftId()
	local giftId = 1
    local giftCount = self:getGiftCount()
	local rewardBeginIndex = -1
    for i = 1, giftCount, 1 do
        local gId = i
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

	if self:checkAllBought() == true then -- 都领完了
		local giftCount = self:getGiftCount()
		giftId = giftCount
	end

	return giftId, rewardBeginIndex
end

-- 判断礼包是不是全购买完了（只判断最后一个礼包的奖励领取状态就可以了） ps：每个礼包最多能领一次奖励
function acYhzcVoApi:checkAllBought()
	local giftCount = self:getGiftCount()

	local allBought = false
	-- 领过奖励了就算是购买完了
	local giftData = self:getGiftDataById(giftCount)
	local rewardGetNum = giftData[2]
	if rewardGetNum > 0 then
		allBought = true
	end
	return allBought
end

-- 某个礼包是不是有可以领取的奖励
-- giftType=礼包类型（1=直购，2=消耗钻石，3=免费领取）
function acYhzcVoApi:checkHasGiftReward(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = self:getGiftCfg(giftId)
	local hasReward = false
	local buyNum = giftData[1]
	local getRewardNum = giftData[2]
	local curScore = self:getCurScore()

	-- 前置的礼包领完奖励或者没有前置礼包
	local preGid = giftId-1
	if preGid <= 0 or (preGid > 0 and self:checkHasGetReward(preGid) == true) then
		-- 积分值
		if curScore < giftCfg.Points then
			hasReward = false
		else
			if giftCfg.giftType == 1 or giftCfg.giftType == 2 then
				-- 购买次数大于0 && 礼包购买次数大于领奖次数
				if buyNum > 0 and getRewardNum <= 0 then
					hasReward = true
				end
			elseif giftCfg.giftType == 3 then
				hasReward = (getRewardNum <= 0)
			end
		end
	end
	return hasReward
end

-- 某个礼包的当前购买数据
function acYhzcVoApi:getGiftDataById(giftId)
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

-- 判断某个礼包是不是可以购买
function acYhzcVoApi:checkCanBuyByGiftId(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = self:getGiftCfg(giftId)
	local curBuyNum = giftData[2] or 0
	local canBuy = false
	local buyFlag = 0

	if curBuyNum <= 0 then
		local preId = giftId - 1
		if preId > 0 then -- 有前置礼包
			-- 前置礼包奖励领了之后才能买
			if self:checkHasGetReward(preId) == true then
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

-- 判断某个礼包是不是领完奖励了
--（1=直购，2=消耗钻石，3=免费领取）
function acYhzcVoApi:checkHasGetReward(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = self:getGiftCfg(giftId)
	local getRewardNum = giftData[2] or 0
	return getRewardNum > 0
end

-- 刷新接口
function acYhzcVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.yhzc then
			self:updateData(sData.data.yhzc)
			if callback then
				callback()
			end
		end
	end
	socketHelper:yhzc_refresh(realSwitchSubTab)
end

-- 领礼包奖励
function acYhzcVoApi:buyR(idx, callback, gemCost)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.yhzc.reward then
				FormatItem2(sData.data.yhzc.reward, true, true)
			end
			if gemCost and gemCost > 0 then
				playerVoApi:setGems(playerVoApi:getGems()-gemCost)
			end

			self:updateData(sData.data.yhzc)

			if callback then
				callback()
			end		
			-- 打点 领宝箱奖励
			G_dadian2("ac_yhzcBox_"..idx, 1)
		end
	end
	socketHelper:yhzc_gift(idx, requestCallBack)
end

-- 领任务奖励
function acYhzcVoApi:getTaskReward(taskId, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.yhzc.reward then
				FormatItem2(sData.data.yhzc.reward, true, true)
			end
			self:updateData(sData.data.yhzc)
			if callback then
				callback()
			end
			-- 打点 任务奖励
			G_dadian2("ac_yhzcTask_"..taskId, 1)
		end
	end
	socketHelper:yhzc_task(taskId, requestCallBack)
end

-- 活动主界面
function acYhzcVoApi:showDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYhzcDialog"
	local openDialog=acYhzcDialog:new()
	local tabTb={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

-- 礼包购买界面
function acYhzcVoApi:showGiftBuySD(layerNum, gid, confirmCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYhzcBuyDialog"
	local openDialog=acYhzcBuyDialog:new(gid, confirmCallBack)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum)
end