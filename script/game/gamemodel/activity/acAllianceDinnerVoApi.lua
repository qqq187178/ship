acAllianceDinnerVoApi={
	msgTb={}
}

function acAllianceDinnerVoApi:getAcVo()
	return activityVoApi:getActivityVo("allianceDinner")
end

function acAllianceDinnerVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acAllianceDinnerVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acAllianceDinnerVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acAllianceDinnerVoApi:canReward()
	local canReward = false

	-- 每日任务奖励
	local hasTaskReward = self:canReward_donateTask()
	if hasTaskReward == true then
		do return true end
	end

	return canReward
end

-- 活动时间的字符串
function acAllianceDinnerVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acAllianceDinnerVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

function acAllianceDinnerVoApi:clearAll()
	self:clearMesTb()
end

function acAllianceDinnerVoApi:clearMesTb()
	self.msgTb={}
end

-- 活动道具数量
function acAllianceDinnerVoApi:getAcItemNum(type, key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo.itemData and vo.itemData[type.."_"..key] then
		itemNum = vo.itemData[type.."_"..key]
	end
	return itemNum
end

-- 自己已经做好的某种料理的数量
function acAllianceDinnerVoApi:getDoneFoodCount(fid)
	local vo=self:getAcVo()
	local doneCount = 0
	if vo and vo.foodList then
		doneCount = vo.foodList[fid] and vo.foodList[fid].done_num or 0
	end
	return doneCount
end

-- 军团晚宴筹备进度
function acAllianceDinnerVoApi:getDinnerSchedule()
	local vo=self:getAcVo()
	local scheduleNum = 0
	if vo and vo.prepareScheduleNum then
		scheduleNum = vo.prepareScheduleNum
	end 
	return scheduleNum
end

-- 日常任务配置
function acAllianceDinnerVoApi:getTaskCfg(tid)
	local vo=self:getAcVo()
	local tCfg
	if tid then
		tCfg = vo.acCfg.taskRewardList[tid]
	else
		tCfg = vo.acCfg.taskRewardList
	end
	return tCfg
end

-- 获取任务数据
function acAllianceDinnerVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	local allTaskCfg = self:getTaskCfg()
	for k,v in pairs(allTaskCfg) do
		local sortIdx
		local tIndex = tonumber(string.sub(k, 2))
		if k == "t1" then -- 第一个任务置顶
			sortIdx = 0
		else
			local taskAwardState = self:getTaskAwardState(k)
			if taskAwardState == 2 then  -- 完成的
				sortIdx=tIndex+10000
			elseif taskAwardState == 1 then -- 可领奖的
				sortIdx=tIndex+100
			else -- 其他的
				sortIdx=tIndex+1000
			end
		end
		table.insert(tb, {cfg=v, tid=k, sortIdx=sortIdx, originIndex=tIndex})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)

	return tb
end

-- 获取t1任务的状态 0 未完成 1 可领取但是没领取 2 完成了
function acAllianceDinnerVoApi:getSpecialTaskState(key)
	local state = 0
	local vo=self:getAcVo()
	local taskData = self:getDonateTaskInfo(key)
	if taskData then
		if key == "t1" then -- 完成t2-t5全部任务
			local taskCfg = self:getTaskCfg(key)
			if taskData[2] >= taskCfg.limit then -- 完成了
				state = 2
			else
				local canReward = true
				local allTaskCfg = self:getTaskCfg()
				for k,v in pairs(allTaskCfg) do
					if k ~= "t1" and self:getTaskAwardState(k) == 0 then
						canReward = false
						do break end
					end
				end
				if canReward == true then
					state = 1
				end
			end
		end
	end
	return state
end

-- 获取某个捐献任务的数据
function acAllianceDinnerVoApi:getDonateTaskInfo(tid) -- 第几个任务
	local vo=self:getAcVo()
	if vo and vo.task then
		return vo.task[tid]
	end
end
-- 判断任务奖励是否可领取 0 未完成 1 可领取但是没领取 2 完成了
function acAllianceDinnerVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local vo=self:getAcVo()
	local taskData = self:getDonateTaskInfo(k)
	if taskData and vo then
		local taskCfg = self:getTaskCfg(k)
		if k == "t1" then
			state = self:getSpecialTaskState(k)
		else
			local needValue = taskData[3] -- 目标进度
			local curValue = taskData[1] -- 当前总进度
			local getRNum = taskData[2] -- 奖励领取次数
	
			local taskFinishNum = math.floor(curValue/needValue) -- 任务完成次数
			local canGet = getRNum < taskFinishNum -- 领取状态
			if taskCfg.limit then
				canGet = getRNum < math.min(taskFinishNum, taskCfg.limit)
			end
	
			if taskCfg.limit and taskFinishNum >= taskCfg.limit then -- 完成次数达到最大
				if canGet then -- 奖励没领
					state = 1
				else
					state = 2
				end
			else -- 没完成呢
				if canGet then
					state = 1
				else
					state = 0
				end
			end
		end

	end
	return state
end

-- 是否有捐献任务任务奖励可领取
function acAllianceDinnerVoApi:canReward_donateTask()
	local vo=self:getAcVo()
	local canReward = false
	if vo and activityVoApi:isStart(vo) == true then
		local allTaskCfg = self:getTaskCfg()
		for k,v in pairs(allTaskCfg) do
			if self:getTaskAwardState(k) == 1 then
				canReward = true
				do break end
			end
		end
	end

	return canReward
end

-- 某个料理需要的材料信息
function acAllianceDinnerVoApi:getDishNeedCfg(fid, checkCanMake)
	local needCfg = self:getDishCfg(fid)
	local dishNeedInfo = FormatItem(needCfg.r, nil, true)
	local canMake
	if checkCanMake == true then
		canMake = true
		for k, v in pairs(dishNeedInfo) do
			local ownNum = self:getAcItemNum(v.type, v.key)
			if v.num > ownNum then -- 材料不够
				canMake = false
				do return end
			end
		end
	end
	return dishNeedInfo, canMake
end

-- 获得、赠送料理的记录
function acAllianceDinnerVoApi:getGiveOrReceiveLog()
	local log = {}
	local vo=self:getAcVo()
	if vo and vo.record then
		log = vo.record
	end
	return log
end

-- 自己当前捐献的总进度
function acAllianceDinnerVoApi:getSelfDonateSchedule()
	local totalSchedule = 0
	-- local donateTasks = self:getTaskCfg()
	-- for k, v in pairs(donateTasks) do
	-- 	if v.prop then
	-- 		local taskData = self:getDonateTaskInfo(k)
	-- 		local curDonateNum = taskData and taskData[1] or 0 -- 当前已经捐的数量
	-- 		local fID = v.prop
	-- 		local foodCfg = self:getDishCfg(fID)
	-- 		totalSchedule = totalSchedule + curDonateNum*foodCfg.add
	-- 	end
	-- end
	local vo=self:getAcVo()
	if vo and vo.donateNums then
		totalSchedule = vo.donateNums
	end
	return totalSchedule
end

-- 料理请求记录
function acAllianceDinnerVoApi:getRequireLog(fid)
	local requireTb = {}
	local vo=self:getAcVo()
	if vo and vo.requirelog and SizeOfTable(vo.requirelog) > 0 then
		local selfUid = playerVoApi:getUid()
		for k, v in pairs(vo.requirelog) do
			if v.idx == fid then
				local originIndex = k
				local sortIdx = k
				if selfUid == v.uid then
					sortIdx = -1
				end

				table.insert(requireTb, {sortIdx=sortIdx, index=originIndex, info=v})
			end
		end
	end
	local function sortFunc(a,b)
		if a and b and a.sortIdx and b.sortIdx then
			return a.sortIdx<b.sortIdx
		end
	end
	table.sort(requireTb,sortFunc)

	return requireTb
end

-- 菜的配置
function acAllianceDinnerVoApi:getDishCfg(fID)
	local dishCfg = self:getAcCfg("foodList")
	if fID then
		return dishCfg[fID]
	else
		return dishCfg
	end
end

-- 料理的大图图标名字
function acAllianceDinnerVoApi:getFoodPic(fID)
	return "ac_aDinner_dishIcon_"..fID..".png"
end

-- 料理名字
function acAllianceDinnerVoApi:getFoodName(fID)
	local foodNeedCfg = self:getDishCfg(fID)
    local foodInfo = FormatItem(foodNeedCfg.prop)[1]
    local foodNameStr = foodInfo.name
	return foodNameStr
end

-- 某个料理可以烹饪的最大数量
function acAllianceDinnerVoApi:getMaxCookNum(fID)
	local canMakeNum
	local needCfg = self:getDishCfg(fID)["r"]
	local needItemTb = FormatItem(needCfg)
	for k, v in pairs(needItemTb) do
		local ownNum = self:getAcItemNum(v.type, v.key)
		if ownNum == 0 then
			canMakeNum = 0
			do break end
		else
			if canMakeNum == nil then
				canMakeNum = math.floor(ownNum/v.num)
			else
				if ownNum >= v.num and math.floor(ownNum/v.num) < canMakeNum then
					canMakeNum = math.floor(ownNum/v.num)
				end
			end
		end
	end
	return canMakeNum
end

-- 食材任务配置
function acAllianceDinnerVoApi:getMaterialTaskCfg(taskIndex)
	local allCfg = self:getAcCfg("resTaskList")
	if taskIndex then
		return allCfg[taskIndex]
	else
		return allCfg
	end
end

-- 食材任务数据
function acAllianceDinnerVoApi:getMaterialTaskInfo(taskIndex)
	local vo=self:getAcVo()
	local ret
	if vo.materialTaskInfo then
		if taskIndex then
			ret = vo.materialTaskInfo[taskIndex] and vo.materialTaskInfo[taskIndex][3] or 0
		else
			ret = vo.materialTaskInfo
		end
	end
	return ret
end

-- 宴会开启时间
function acAllianceDinnerVoApi:getDinnerOpenTime()
	local vo=self:getAcVo()
	return vo.openSt or 0
end

-- 宴会结束时间
function acAllianceDinnerVoApi:getDinnerEndTime()
	local vo=self:getAcVo()
	return vo.dinnerEt or 0
end

-- 判断宴会当前是不是正在进行中
function acAllianceDinnerVoApi:checkDinnerOpen()
	local isOpen = false
	local openTime = self:getDinnerOpenTime()
	local endTime = self:getDinnerEndTime()
	local dinnerDuration = self:getAcCfg("dinnerDuration")
	if base.serverTime >= openTime and base.serverTime <= endTime then
		isOpen = true
	end
	return isOpen
end

-- 获取当前宴会对应的等级
function acAllianceDinnerVoApi:getDinnerLv()
	local lv = 0
	local dinnerSchedule = self:getDinnerSchedule()
	local proList = self:getAcCfg("progressList")
	for k, v in pairs(proList) do
		if dinnerSchedule >= v.progress then
			lv = v.lv
		end
	end
	return lv
end

-- 宴会中的成员列表
function acAllianceDinnerVoApi:getDinnerMembers()
	local vo=self:getAcVo()
	if vo and vo.members then
		local allMembers = vo.members
		local selfUid = playerVoApi:getUid()
		local retTb = {}
		for k, v in pairs(allMembers) do
			if v.uid ~= selfUid then -- 把自己剔出去
				table.insert(retTb, v)
			end
		end
		do return retTb end
	end
	return {}
end

-- 获得某个料理剩余的可以捐献的个数
function acAllianceDinnerVoApi:getMaxDonateNum(fID)
	local allTaskCfg = self:getTaskCfg()
	local canDonateNum = 0
	local getLimit = false
	for k, v in pairs(allTaskCfg) do
		if v.prop == fID then
			local taskData = self:getDonateTaskInfo(k)
			local maxDonateNum = taskData[3] * v.limit -- 可以捐献的上限
			local curDonateNum = taskData[1] -- 当前已经捐的数量
			canDonateNum = maxDonateNum - curDonateNum
			getLimit = (curDonateNum >= maxDonateNum)
		end
	end
	local ownNum = self:getDoneFoodCount(fID) -- 料理当前拥有的数量
	return math.min(ownNum, canDonateNum), getLimit
end

-- 收到碰杯申请
function acAllianceDinnerVoApi:refreshCheerApply(data)
	local vo=self:getAcVo()
	if vo and data and data.fromCheersList then
		vo.cheerNeedResponse = data.fromCheersList[1]
	end
	eventDispatcher:dispatchEvent("allianceDinner.receiveCheerReq")
end

-- 自己的碰杯申请被同意
function acAllianceDinnerVoApi:cheerSuccessHandler(data)
	local vo=self:getAcVo()
	if vo then
		vo.cheerTo = nil
	end
	if data and data.cheerRewards and data.cheerRewards.rewards then
		FormatItem2(data.cheerRewards.rewards, true, true)
	end
	-- 分享碰杯成功的消息
	eventDispatcher:dispatchEvent("allianceDinner.cheerSuccess")
end

-- 发送宴会需要广播的消息
function acAllianceDinnerVoApi:sendBroadcastMsg(msgType, data)

	local selfAlliance = allianceVoApi:getSelfAlliance()
	local aid
	if(selfAlliance ~= nil)then
		aid = selfAlliance.aid
	end

	local params={uid=playerVoApi:getUid(), username=G_getShowNameForGm(playerVoApi:getUid(), playerVoApi:getPlayerName()), aid=aid}
	if msgType == 180 then
		params.isBigReward=data.pushflag -- 是不是大奖
		params.reward=data.rd -- 奖励内容
		params.fid=data.fID

		if isBigReward == 1 then
			self:sendAllianceMsg(params)
		end
	elseif msgType == 182 then
		params.fromUid=data.fromUid -- 来自**的申请
		params.fromName=data.fromName
		params.rewardFrom=data.rewardFrom
		params.rewardAgree=data.rewardAgree -- 奖励内容
	end

	local channelType = 1
    chatVoApi:sendUpdateMessage(msgType,params,channelType)
end

-- 解析收到的广播消息
function acAllianceDinnerVoApi:receiveBroadcastMsg(msgType, params)
	local selfAlliance = allianceVoApi:getSelfAlliance()
	local selfAid
	if(selfAlliance ~= nil)then
		selfAid = selfAlliance.aid
	end

	if params and params.aid and selfAid and selfAid == params.aid then
		if msgType == 180 or msgType == 181 then
			self:addMsg({mType=msgType, params=params})
			-- 刷新消息的推送
			eventDispatcher:dispatchEvent("allianceDinner.receiveBroadcast")
		elseif msgType == 182 then -- 碰杯成功推送
			local selfUid = playerVoApi:getUid()
			local agreeUid = params.uid
			local fromUid = params.fromUid
			self:addMsg({mType=msgType, params=params})
	
			eventDispatcher:dispatchEvent("allianceDinner.otherCheerSuccess",{fromUid=fromUid, agreeUid=agreeUid})
		end
	end

end

-- 发送军团聊天消息
function acAllianceDinnerVoApi:sendAllianceMsg(params)	
	local paramTab = {}
	local foodName=self:getFoodName(params.fid)
	local rName=params.reward.name
	local rCount=params.reward.num

	local aid=playerVoApi:getPlayerAid()
	local sender=playerVoApi:getUid()
	local senderName=playerVoApi:getPlayerName()
	base.lastSendTime=base.serverTime
	local message = getlocal("activity_ADinner_msgChat_luckyFood",{senderName, foodName, rName, rCount})
	local params = playerVoApi:getPlayerDataForChatMsg(3,2,message)

    if aid then
        chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
    end
end

function acAllianceDinnerVoApi:getMsgTb()
	return self.msgTb
end

function acAllianceDinnerVoApi:addMsg(data)
	if self.msgTb and data then
		local mType = data.mType
		local params = data.params
		local msgContent = ""
		local msgVo = {mType=mType}
		local nameStr = params.username
		if mType == 180 then -- 吃到**料理
			local isBigReward = params.isBigReward
			local rd = params.reward
			local fID = params.fid

			local foodName=self:getFoodName(fID)
			msgContent = getlocal("activity_ADinner_broadcast_eatReward", {nameStr, foodName, rd.name, rd.num})
			if isBigReward == 1 then
				msgContent = getlocal("activity_ADinner_broadcast_eatLuckyReward", {nameStr, foodName, rd.name, rd.num})
			end

			msgVo.content = msgContent
			msgVo.params = params
		elseif mType == 181 then -- ***进入宴会
			msgContent = getlocal("activity_ADinner_broadcast_playerEnter", {nameStr})
		elseif mType == 182 then -- 别人碰杯成功
			local fromName=params.fromName
			local rewardAgree=params.rewardAgree -- 奖励内容
			local rewardFrom=params.rewardFrom
			if rewardAgree and rewardFrom then
				msgContent = getlocal("activity_ADinner_broadcast_otherCheerSuccess2", {nameStr, fromName, rewardAgree.name, rewardAgree.num ,rewardFrom.name, rewardFrom.num})
			elseif rewardAgree or rewardFrom then
				local rName, rCount
				if rewardAgree then
					rName, rCount = rewardAgree.name, rewardAgree.num
				else
					rName, rCount = rewardFrom.name, rewardFrom.num
				end
				msgContent = getlocal("activity_ADinner_broadcast_otherCheerSuccess1", {nameStr, fromName, rName, rCount})
			else
				msgContent = getlocal("activity_ADinner_broadcast_otherCheerSuccess", {nameStr, fromName})
			end
		end
		msgVo.content = msgContent
		table.insert(self.msgTb, msgVo)
	end
end

----------------------------------------------------------------------
-- 刷新接口
function acAllianceDinnerVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acAllianceDinnerVoApi:updateData(sData.data)
			if callback then
				callback()
			end
		end
	end
	socketHelper:allianceDinner_refresh(realSwitchSubTab)
end

-- 领每日捐献任务奖励
function acAllianceDinnerVoApi:getTaskReward(taskIndex, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if sData.data.rewards then
				FormatItem2(sData.data.rewards, true, true)	
			end
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_allianceDinner_task_"..taskIndex, 1)
		end
	end
	socketHelper:allianceDinner_task(taskIndex, requestCallBack)
end

-- 制作料理
function acAllianceDinnerVoApi:cookFood(fID, callback, cookNum)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if callback then
				callback()
			end
			-- 打点
			G_dadian2("ac_allianceDinner_cookFood_"..fID, cookNum)
		end
	end
	socketHelper:allianceDinner_cook(fID, requestCallBack)
end

-- 捐献料理
function acAllianceDinnerVoApi:donateFood(fID, callback, donateNum)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_allianceDinner_donateFood_"..fID, 1)
		end
	end
	socketHelper:allianceDinner_donateFood(fID, requestCallBack, donateNum)
end

-- 请求料理
function acAllianceDinnerVoApi:requireFood(fID, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_allianceDinner_requireFood_"..fID, 1)
		end
	end
	socketHelper:allianceDinner_requireFood(fID, requestCallBack)
end

-- 赠送料理
function acAllianceDinnerVoApi:giveFood(idx, callback, fID)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData and sData.data then
			self:updateData(sData.data)
		end
		if ret==true then
			-- 打点
			G_dadian2("ac_allianceDinner_giveFood_"..fID, 1)
		end
		if callback then
			callback()
		end
	end
	local vo = self:getAcVo()
	local helpVersion = vo.helpVersion
	socketHelper:allianceDinner_giveFood(idx, requestCallBack, helpVersion)
end

-- 撤销自己的请求
function acAllianceDinnerVoApi:cancelRequire(fID, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if callback then
				callback(sData.ret)
			end		
			-- 打点
			G_dadian2("ac_allianceDinner_cancelRequireFood_"..fID, 1)
		elseif sData and sData.ret==-33001 then
			local function reqCallFunc() -- 刷新请求数据
				if callback then
					callback(sData.ret)
				end
			end
			self:refreshHelpList(reqCallFunc)
		end
	end
	socketHelper:allianceDinner_cancelRequireFood(fID, requestCallBack)
end

-- 开启宴会
function acAllianceDinnerVoApi:openDinner(openCallBack)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if openCallBack then
				openCallBack()
			end		
			-- 打点
			G_dadian2("ac_allianceDinner_openDinner", 1)
		end
	end
	socketHelper:allianceDinner_openDinner(requestCallBack)
end

-- 设置宴会开启时间
function acAllianceDinnerVoApi:setDinnerOpenTime(time1, time2, setCallBack)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if setCallBack then
				setCallBack()
			end
			
			-- 打点
			G_dadian2("ac_allianceDinner_setTime", 1)
		end
	end
	socketHelper:allianceDinner_setOpenTime(time1.."-"..time2,requestCallBack)
end

-- 进入宴会
function acAllianceDinnerVoApi:enterDinner(enterCallBack)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if enterCallBack then
				enterCallBack()
			end		
		end
	end
	socketHelper:allianceDinner_enterDinner(reqCallBack)
end

-- 向团员发送碰杯请求
function acAllianceDinnerVoApi:sendCheerReq(uid, sendCallFunc)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if sendCallFunc then
				sendCallFunc()
			end		
		end
	end
	socketHelper:allianceDinner_sendCheerReq(uid, requestCallBack)
end

-- 同意碰杯请求
function acAllianceDinnerVoApi:agreeCheerReq(uid, sendCallFunc, fromName)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.rewards then
				FormatItem2(sData.data.rewards, true, true)
			end
			self:updateData(sData.data)
			if sendCallFunc then
				sendCallFunc()
			end

			local rewardAgree
			if sData.data.rewards then -- 自己同意碰杯获得的奖励
				rewardAgree = FormatItem(sData.data.rewards)[1]
			end
			local rewardFrom -- 申请碰杯的人获得的奖励
			if sData.data.rewards_2 then
				rewardFrom = FormatItem(sData.data.rewards_2)[1]
			end
			self:sendBroadcastMsg(182, {fromUid=uid, fromName=fromName, rewardAgree=rewardAgree, rewardFrom=rewardFrom})
		end
	end
	socketHelper:allianceDinner_agreeCheerReq(uid, requestCallBack)
end

-- 食用料理
function acAllianceDinnerVoApi:eatFood(fID, eatCallFunc)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			local rd
			if sData.data.rewards then
				rd = sData.data.rewards
			end
			self:updateData(sData.data)
			if eatCallFunc then
				eatCallFunc(rd)
			end

			local pushflag = sData.data.pushflag
			local reward = FormatItem(sData.data.rewards)[1]
			self:sendBroadcastMsg(180, {isBigReward=pushflag, rd=reward, fID=fID})
		end
	end
	socketHelper:allianceDinner_eatFood(fID, requestCallBack)
end

-- 刷新求助列表
function acAllianceDinnerVoApi:refreshHelpList(reqCallFunc)
	local function callBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if reqCallFunc then
				reqCallFunc()
			end		
		end
	end
	socketHelper:allianceDinner_helpList(callBack)
end

-- 刷新晚宴数据
function acAllianceDinnerVoApi:getDinnerInfo(reqCallFunc)
	local function callBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if reqCallFunc then
				reqCallFunc()
			end		
		end
	end
	socketHelper:allianceDinner_refresh(callBack)
end
---------------------------------------------------------------------
-- 打开主界面
function acAllianceDinnerVoApi:showDialog(layerNum, refreshCallFunc,titleKey)
	local acTitle = "activity_allianceDinner_title"
	if titleKey then
		acTitle = titleKey
	end
	local openDialog=acAllianceDinnerDialog:new()
	local tabTb ={getlocal('ac_allianceDinner_tab1'),getlocal('ac_allianceDinner_tab2'),getlocal('ac_allianceDinner_tab3')}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 请求||获得料理的记录弹板
function acAllianceDinnerVoApi:showLogSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceDinnerLogSD"
	local td = acAllianceDinnerLogSD:new()
	local titleStr = getlocal("activity_ADinner_lb_collectRecord")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 520}
	td:init(params)
end

-- 每日任务列表弹板
function acAllianceDinnerVoApi:showDailyTaskSD(layerNum, closeCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceDinnerTaskSD"
	local td = acAllianceDinnerTaskSD:new()
	local titleStr = getlocal("activity_ADinner_lb_dailyReward")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 590, dataTb={callFunc=closeCallFunc}}
	td:init(params)
end

-- 捐献、制作料理的弹板
function acAllianceDinnerVoApi:showFoodDonateDialog(fid, layerNum, callFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceDinnerDonateDialog"
	local openDialog=acAllianceDinnerDonateDialog:new(fid, callFunc)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 军团成员请求、赠送料理的弹板
function acAllianceDinnerVoApi:showGiveOrReceiveSD(fid, layerNum, callFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceDinnerRequireFoodSD"
	local td = acAllianceDinnerRequireFoodSD:new()
	local titleStr = getlocal("activity_ADinner_lb_btnContact")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 720, dataTb={fid=fid, callFunc=callFunc}}
	td:init(params)
end

-- 设置宴会开启时间的通知弹板
function acAllianceDinnerVoApi:showOpenTimeSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceDinnerOpenTimeSetSD"
	local td = acAllianceDinnerOpenTimeSetSD:new()
	local titleStr = getlocal("activity_ADinner_title_setOpenTime")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 560, height = 300}
	td:init(params)
end

-- 可以向别人申请碰杯的成员别表
function acAllianceDinnerVoApi:showOpenMembersSD(callFunc, layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceDinnerMembersSD"
	local td = acAllianceDinnerMembersSD:new()
	local titleStr = getlocal("activity_ADinner_lb_btnCheer")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 560, height = 450, dataTb={callFunc=callFunc}}
	td:init(params)
end