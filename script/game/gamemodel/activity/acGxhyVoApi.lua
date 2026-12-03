acGxhyVoApi={
	
}

function acGxhyVoApi:getAcVo()
	return activityVoApi:getActivityVo("gxhy")
end

function acGxhyVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acGxhyVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.l then
		isToday=G_isToday(vo.l)
	end
	return isToday
end

function acGxhyVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acGxhyVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acGxhyVoApi:canReward()
	return false
end

function acGxhyVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动时间
function acGxhyVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

-- 距离下次刷新的剩余时间
function acGxhyVoApi:getNextRefreshTime()
	local vo=self:getAcVo()
	local lastRefreshTime -- 上次刷新时间
	local nextRefreshTime-- 下次刷新时间
	local leftTime -- 剩余时间
	if vo.l then
		lastRefreshTime = G_getWeeTs(vo.l)
		nextRefreshTime = lastRefreshTime + 86400
	end
	if nextRefreshTime then
		leftTime = nextRefreshTime - base.serverTime
	end
	return leftTime
end

-- 积分达到奖励领取要求的宝箱个数
function acGxhyVoApi:getDailyBoxPro()
	local vo = self:getAcVo()
	local boxNum = 0
	for i = 1, #vo.acCfg.scoreRewardList do
		local scoreRewardCfg = vo.acCfg.scoreRewardList[i]
		if scoreRewardCfg and vo.s and scoreRewardCfg.score <= vo.s then
			boxNum = boxNum + 1
		end
	end
	return boxNum
end

-- 当前的积分值
function acGxhyVoApi:getCurScore()
	local vo = self:getAcVo()
	local score = 0
	if vo.s then
		score = vo.s
	end
	return score
end

-- 积分宝箱是否可领取
function acGxhyVoApi:checkCanGetBoxReward(boxIndex)
	local vo = self:getAcVo()
	local canGet = false
	local scoreRewardCfg = vo.acCfg.scoreRewardList[boxIndex]
	if vo.s and scoreRewardCfg.score <= vo.s and self:isDrawn(boxIndex) == false then
		canGet = true
	end
	return canGet
end

-- 判断某个宝箱是否领取过
function acGxhyVoApi:isDrawn(boxIndex)
	local vo=self:getAcVo()
	local hasDrawn = false;
	if vo and vo.r and vo.r[boxIndex] == 1  then
		hasDrawn = true;
	end
	return hasDrawn
end

-- 获取任务数据
function acGxhyVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg=v
		local info=vo.task[k] or {}
		local sortIdx=cfg.index
		local originIndex=k
		local taskAwardState = self:getTaskAwardState(k)
		if taskAwardState == 2 then  -- 完成的
			sortIdx=cfg.index+1000
		elseif taskAwardState == 1 then -- 可领奖的
			sortIdx=cfg.index+10
		else -- 其他的
			sortIdx=cfg.index+100
		end
		table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx, originIndex=originIndex})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

-- 判断任务奖励是否可领取 0 未完成 1 可领取但是没领取 2 完成了
function acGxhyVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local vo=self:getAcVo()
	if vo and vo.task and vo.task[k] then
		local taskData = vo.task[k]
		local taskCfg = vo.acCfg.taskList[k]

		local taskSchedual = taskData[1]%taskCfg.value -- 进度
		local taskFinishNum = math.floor(taskData[1]/taskCfg.value) -- 任务完成次数
		local canGet = taskData[2] < taskFinishNum -- 领取状态
		if taskCfg.limit then
			canGet = taskData[2] < math.min(taskFinishNum, taskCfg.limit)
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
	return state
end

-- 初始化活动数据
function acGxhyVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.gxhy then
            self:updateData(sData.data.gxhy)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:gxhy_refresh(requestCallBack)
end

-- 领取每日宝箱奖励
function acGxhyVoApi:getBoxReward(i, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.aitroop then
				AITroopsFleetVoApi:updateVo(sData.data)
			end
			self:updateData(sData.data.gxhy)
			G_dadian2("ac_gxhy_getBoxReward_"..i, 1) -- 打点
			if sData.data.gxhy.reward then
				local reward = FormatItem(sData.data.gxhy.reward)
				for m,n in pairs(reward) do
					if n.type == "at" then
					else
						G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
					end
				end
				G_showRewardTip(reward,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:gxhy_getBoxReward(i, requestCallBack)
end

-- 领任务奖励
function acGxhyVoApi:getTaskReward(taskIndex, canGetNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.aitroop then
				AITroopsFleetVoApi:updateVo(sData.data)
			end
			self:updateData(sData.data.gxhy)
			if sData.data.gxhy.reward then
				local reward = FormatItem(sData.data.gxhy.reward)
				for m,n in pairs(reward) do
					if n.type == "at" then
					else
						G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
					end
				end
				G_showRewardTip(reward,true)
			end
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_gxhy_task_"..taskIndex, canGetNum)
		end
	end
	-- 领任务奖励
	socketHelper:gxhy_task(taskIndex, requestCallBack)
end
