acJzgfVoApi={
	
}

function acJzgfVoApi:getAcVo()
	return activityVoApi:getActivityVo("jzgf")
end

function acJzgfVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJzgfVoApi:canReward()
	local vo=self:getAcVo()
    if vo.task ~= nil then 
        for k,v in pairs(vo.acCfg.taskList[2]) do
            local cfg = v
            local info = vo.task[2][cfg.index]
            if info[1] >= cfg.value  and info[2] <= 0 then
                return true
            end
        end
		local cfg = vo.acCfg
		local canDraw = vo.task[1][1][1] >= cfg.taskList[1][1].value * (vo.task[1][1][2] + 1)
		if canDraw then
			return true
		end
    end
	return false
end

function acJzgfVoApi:isEnd()
	local vo = self:getAcVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end

function acJzgfVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJzgfVoApi:getTaskInfo()
	local vo = self:getAcVo()

	local tb = {}
	for k,v in pairs(vo.acCfg.taskList[2]) do
		local cfg = v
		local info = vo.task[2][cfg.index]
		local sortIdx = cfg.index
		if info[2] > 0 then
			sortIdx = cfg.index + 1000
		elseif info[1] >= cfg.value then
			sortIdx = cfg.index + 10
		else
			sortIdx = cfg.index + 100
		end
		table.insert(tb, {cfg = cfg, info = info, sortIdx = sortIdx})
	end
    
    local function sortFun(a,b)
		return a.sortIdx < b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end


