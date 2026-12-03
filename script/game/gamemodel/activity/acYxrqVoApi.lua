acYxrqVoApi={
	
}

function acYxrqVoApi:getAcVo()
	return activityVoApi:getActivityVo("yxrq")
end

function acYxrqVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end


function acYxrqVoApi:canReward()
    local vo=self:getAcVo()
    if vo.task ~= nil then 
        for k,v in pairs(vo.acCfg.taskList) do
            local cfg = v
            local info = vo.task[cfg.index]
            if info[1] >= cfg.para1  and info[2] <= 0 then
                return true
            end
        end
    end
	return false
end

function acYxrqVoApi:getTaskInfo()
	local vo = self:getAcVo()

	local tb = {}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg = v
		local info = vo.task[cfg.index]
		local sortIdx = cfg.index
		if info[2] > 0 then
			sortIdx = cfg.index + 1000
		elseif info[1] >= cfg.para1 then
			sortIdx = cfg.index + 10
		else
			sortIdx = cfg.index + 100
		end
		table.insert(tb, {cfg = cfg, info = info, sortIdx = sortIdx})
	end
    
    local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end
