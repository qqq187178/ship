acFgtxVoApi={
	
}

function acFgtxVoApi:getAcVo()
	return activityVoApi:getActivityVo("fgtx")
end

function acFgtxVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFgtxVoApi:getTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg=v
		local info=vo.task[cfg.order]
		local sortIdx=cfg.order
		if info[2]>0 then
			sortIdx=cfg.order+1000
		elseif info[1]>=cfg.value then
			sortIdx=cfg.order+10
		else
			sortIdx=cfg.order+100
		end
		table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

function acFgtxVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acFgtxVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acFgtxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFgtxVoApi:canReward()
	return false
end

function acFgtxVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


