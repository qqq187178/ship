acActiveTaskVoApi={
	
}

function acActiveTaskVoApi:getAcVo()
	return activityVoApi:getActivityVo("activeTask")
end

function acActiveTaskVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acActiveTaskVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acActiveTaskVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acActiveTaskVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acActiveTaskVoApi:canReward()
	local vo = self:getAcVo()
	local acCfg = self:getCfg()
	
	if vo then
		local task1 = vo.task1
		local task2 = vo.task2
		if task1 then
			for k,v in pairs(task1) do
				local curTaskCfg = acCfg.taskList[1][k]
				local num1 = vo.task1[curTaskCfg.index][1] - vo.task1[curTaskCfg.index][2]*curTaskCfg.value--进度
				local num2 = curTaskCfg.value--要求目标
				local taskLimit = 9999
				if curTaskCfg.limit then
					taskLimit = curTaskCfg.limit
				end
				if vo and vo.task1 and vo.task1[curTaskCfg.index][2] >= taskLimit then

				elseif num1 >= num2 then
					return true
				end
			end
		end
		if task2 then
			for k,v in pairs(task2) do
				local curTaskCfg = acCfg.taskList[2][k]
				local num1 = vo.task2[curTaskCfg.index][1] - vo.task2[curTaskCfg.index][2]*curTaskCfg.value--进度
				local num2 = curTaskCfg.value--要求目标
				local taskLimit = 9999
				if curTaskCfg.limit then
					taskLimit = curTaskCfg.limit
				end
				if vo and vo.task2 and vo.task2[curTaskCfg.index][2] >= taskLimit then
					
				elseif num1 >= num2 then
					return true
				end
			end
		end

	end
	return false
end

-- 判断某个页签是不是有可以领取的奖励
function acActiveTaskVoApi:checkHasR(tabIndex)
	local vo = self:getAcVo()
	local hasR = false
	if vo then
		local acCfg = self:getCfg()
		if vo.task1 and tabIndex == 1 then
			local task1 = vo.task1
			for k,v in pairs(task1) do
				local curTaskCfg = acCfg.taskList[1][k]
				local num1 = vo.task1[curTaskCfg.index][1] - vo.task1[curTaskCfg.index][2]*curTaskCfg.value--进度
				local num2 = curTaskCfg.value--要求目标
				local taskLimit = 9999
				if curTaskCfg.limit then
					taskLimit = curTaskCfg.limit
				end
				if vo and vo.task1 and vo.task1[curTaskCfg.index][2] >= taskLimit then

				elseif num1 >= num2 then
					return true
				end
			end
		elseif vo.task2 and tabIndex == 2 then
			local task2 = vo.task2
			for k,v in pairs(task2) do
				local curTaskCfg = acCfg.taskList[2][k]
				local num1 = vo.task2[curTaskCfg.index][1] - vo.task2[curTaskCfg.index][2]*curTaskCfg.value--进度
				local num2 = curTaskCfg.value--要求目标
				local taskLimit = 9999
				if curTaskCfg.limit then
					taskLimit = curTaskCfg.limit
				end
				if vo and vo.task2 and vo.task2[curTaskCfg.index][2] >= taskLimit then
					
				elseif num1 >= num2 then
					return true
				end
			end
		end
	end
	return hasR
end

function acActiveTaskVoApi:getAndUpdateData()
	return false
end

function acActiveTaskVoApi:getCfg()
	require "luascript/script/config/gameconfig/activeTaskCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return activeTaskCfg.cfg1
	end
end

function acActiveTaskVoApi:showDialog(layerNum, closeCallFunc, titleKey)
	local acTitle=zdyhdzVoApi:getAcNameByKey("activeTask")
	local vo=self:getAcVo()
	local openDialog=acActiveTaskDialog:new(closeCallFunc)
	local tabTb = {getlocal("ac_activeTask_tab1"),getlocal("ac_activeTask_tab2")}
	if titleKey and titleKey ~= "" then
		acTitle = titleKey
	end

	local vd
	if vo.version == 5 then
		vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true, tabDisplayType="Christmas2023"});
	else
		vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	end
	sceneGame:addChild(vd,layerNum+1)
end

function acActiveTaskVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


