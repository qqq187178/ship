acGxzjVoApi={
	
}

function acGxzjVoApi:getAcVo()
	return activityVoApi:getActivityVo("gxzj")
end

function acGxzjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acGxzjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acGxzjVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acGxzjVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acGxzjVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	if vo == nil or vo.chargeGem == nil or vo.task == nil then
		return false
	end
	-------进度条奖励--------
	for k, v in pairs(cfg.chargeList) do
		if vo.chargeList and vo.chargeList[k] and vo.chargeList[k] == 0 and vo.chargeGem > v.value then
			return true
		end
	end
	-------进度条奖励--------
	-------积分奖励--------
	local totalScore = 0
    local curState = 1
	for k, v in pairs(cfg.rewardList) do
        if vo.score > totalScore then
            curState = k
        end
        totalScore = totalScore + v.needScore
    end
    if vo.score > totalScore then
        curState = #cfg.rewardList + 1
    end
	for k, v in pairs(cfg.rewardList) do
		if curState > k and vo.rewardList[k] == 0 then
			return true
		end
	end
	-------积分奖励--------
	-------任务奖励--------
	for k, v in pairs(cfg.taskList) do
		if vo.task[k] == nil then
			return false
		end
		local taskProgress = vo.task[k][1] - vo.task[k][2]*v.value
		local rewardNum = math.floor(taskProgress/v.value)*v.score
		if vo.score > totalScore then
			return false
		end
		if rewardNum > 0 then
			return true
		end
	end
	-------任务奖励--------
	return false
end

function acGxzjVoApi:getAndUpdateData()
	return false
end

function acGxzjVoApi:getCfg()
	require "luascript/script/config/gameconfig/gxzjCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return gxzjCfg.cfg1
	end
end

function acGxzjVoApi:showDialog()
	return false
end

function acGxzjVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acGxzjVoApi:showDialog(layerNum, refreshCallFunc)
	local vo=self:getAcVo()
	local acTitle="activity_gxzj_title"
	local openDialog=acGxzjDialog:new(refreshCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end
