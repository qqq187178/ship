acJscs2VoApi={
	
}

function acJscs2VoApi:getAcVo()
	return activityVoApi:getActivityVo("jscs2")
end

function acJscs2VoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJscs2VoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJscs2VoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJscs2VoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJscs2VoApi:canReward()
	local task1CanReward = self:checkTab1CanReward()
	local task2CanReward = self:checkTab2CanReward()
	local canReward = task1CanReward or task2CanReward
	return canReward
end

function acJscs2VoApi:checkTab1CanReward()
	local vo=acJscs2VoApi:getAcVo()
	if vo == nil or vo.acCfg == nil or vo.haveData == false then
		return false
	end
	local canReward = false
	local task2CurNum = vo.jscs2_p1
    local task2TotalNum = vo.acCfg.baseMaxValue
	local paramA = vo.set[1]
    local paramB = vo.set[2]
    for k, v in pairs(vo.acCfg.choiceList[1]) do
        if v.index == paramA then
            task2TotalNum = task2TotalNum + v.addValue
        end
    end
    for k, v in pairs(vo.acCfg.choiceList[2]) do
        if v.index == paramB then
            task2TotalNum = task2TotalNum + v.addValue
        end
    end
	if task2CurNum >= task2TotalNum then
        canReward = true
    end
	if vo.f < vo.acCfg.dailyFree then
        canReward = true
    end
	return canReward
end

function acJscs2VoApi:checkTab2CanReward()
	local vo=acJscs2VoApi:getAcVo()
	if vo == nil or vo.acCfg == nil or vo.haveData == false then
		return false
	end
	local canReward = false
	local curNum = vo.task[1][1][1]
    local rewardCount = vo.task[1][1][2]
    local canRewardNum = math.floor((curNum - rewardCount * vo.acCfg.taskList[1][1].value)/vo.acCfg.taskList[1][1].value)
    if canRewardNum > 0 then
        canReward = true
    end
	local canRewardMin = 7--从1开始 为任务的index
    local canRewardMax = 7--可达成的任务目标 最大为7
	local curNum2 = vo.task[1][1][1]
	if curNum2 > vo.acCfg.taskList[2][7].value then
        curNum2 = vo.acCfg.taskList[2][7].value
    end
	local btnable = false
    for k, v in pairs(vo.task[2]) do
        if v[2] == 0 then
			btnable = true
            canRewardMin = k
            break
        end
    end
    for k, v in pairs(vo.acCfg.taskList[2]) do
        if curNum2 < v.value then
            canRewardMax = k
            break
        end
    end
	if canRewardMin == canRewardMax and canRewardMin ~= 7 then --可领取的任务奖励对应未完成的任务 即当前没有可领取的奖励
        
    elseif btnable == false then
        
	elseif canRewardMin == canRewardMax and canRewardMin == 7 then
		if curNum2 == vo.acCfg.taskList[2][7].value then
			canReward = true
		end
	else
		canReward = true
    end
	return canReward
end

function acJscs2VoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


