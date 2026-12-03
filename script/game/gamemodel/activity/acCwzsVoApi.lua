acCwzsVoApi={
	
}

function acCwzsVoApi:getAcVo()
	self.vo = activityVoApi:getActivityVo("cwzs")
	return self.vo 
end

function acCwzsVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCwzsVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCwzsVoApi:canReward()
	local able = false
	for i = 1,2 do
		local list = self:getSortData(1)
		for k, v in pairs(list) do
			local state = self:getTaskState(i,v.index)
			if state == 2 then
				able = true
				break
			end
		end
	end
	return able
end

function acCwzsVoApi:getAcCfg(key)
    local vo = self:getAcVo()
    if vo and vo.acCfg then
        if key then
            return vo.acCfg[key]
        else
            return vo.acCfg
        end
    end
    return nil
end

--任务状态 1未完成 2 已完成未领取 3已领取
function acCwzsVoApi:getTaskState(tab,id)
    local vo = self:getAcVo()
	local task = tab == 1 and vo.task or vo.list
	local cfg = tab == 1 and vo.acCfg.shopList[id] or vo.acCfg.rankList[id]
    
    if not cfg then
        return 1,0,0,0,0
    end

	local limit = cfg.limit

    local max = tab == 1 and cfg.para1 or cfg.para2

	if not task or SizeOfTable(task) == 0 then 
        return 1,0,max,0,limit
    end

	if not task[id] then
		return 1,0,max,0,limit
	end

    local cur = task[id][1]  --任务进度
    local pro = task[id][2]	 --领取次数

	if limit == -1 or limit > 1  then			--不限次数
		cur = math.floor((cur - pro * max))
	end

    if limit ~= -1 and pro >= limit then
        return 3,cur,max,pro,limit
    end
   
    if cur < max then
        return 1,cur,max,pro,limit
    else
        return 2,cur,max,pro,limit
    end
end

--获得排序后的数据列表 
function acCwzsVoApi:getSortData(tab)
	local tab = tab or 1
    local temp = {}
    local vo = self:getAcVo()
	local tcfg = tab == 1 and vo.acCfg.shopList or vo.acCfg.rankList
    for key, value in pairs(tcfg) do
        local tempData = G_clone(value)
        tempData.sortIndex = value.index
        local state = self:getTaskState(tab,value.index)
        if state == 1 then
            tempData.sort = 200
        elseif state == 2 then
            tempData.sort = 300
        elseif state == 3 then
            tempData.sort = 100
        end
        temp[#temp+ 1] = tempData
    end
    table.sort(temp,function(t1,t2)
        if t1.sort > t2.sort then
            return t1.sort > t2.sort
        elseif t1.sort == t2.sort then
            return t1.sortIndex < t2.sortIndex
        end
    end)
    return temp
end

function acCwzsVoApi:getProNum(key)
    local num = 0 
    if self.vo[key] then
        num = self.vo[key]
    end
    return num
end


