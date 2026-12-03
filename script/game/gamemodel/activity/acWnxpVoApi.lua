acWnxpVoApi={
	TASK_TYPE_LC="lc",
	TASK_TYPE_MB="mb",
	TASK_TYPE_CJ2="cj2",
	TASK_TYPE_PP="pp",
	TASK_TYPE_SC="sc",
}

function acWnxpVoApi:getAcVo()
	-- local vo = activityVoApi:getActivityVo("wnxp")
	-- vo.appear = 8--test
	-- return vo
	return activityVoApi:getActivityVo("wnxp")
end

function acWnxpVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acWnxpVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWnxpVoApi:canReward()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et and vo.acCfg then
		for k,v in pairs(vo.acCfg.rechargeList) do
			if v and v.rechargeNum <= vo.gems and (vo.rechargeTb == nil or vo.rechargeTb[v.index] == nil or vo.rechargeTb[v.index] ~= 1) then
				return true
			end
		end

		for i=1,SizeOfTable(vo.acCfg.eachScore) do
			if i == 1 or (i > 1 and vo.progress > vo.acCfg.eachScore[i-1]) then
				for k,v in pairs(vo.acCfg.giftList[i]) do
					if v and v.scoreNeed <= vo.progress and (vo.proReTb == nil or vo.proReTb[i] == nil or  vo.proReTb[i][k] == nil or vo.proReTb[i][k] ~= 1) then
						return true
					end
				end
			end
		end

        if vo.taskTs == 0 or (vo.taskTs > 0 and G_isToday(vo.taskTs)) == true then
			for k,v in pairs(vo.acCfg.taskList) do
				if v and vo.taskTb and vo.taskTb[v.index] and v.num <= vo.taskTb[v.index][1] and vo.taskTb[v.index][2] ~= 1 then
					return true
				end
			end
		end
	end
	return false
end

function acWnxpVoApi:getCurTurn()
	local vo = self:getAcVo()
	local turn = 1
	for i=2,SizeOfTable(vo.acCfg.eachScore) do
        if vo.progress >= vo.acCfg.eachScore[i-1] then
            local gone = true--已过
            for k,v in pairs(vo.acCfg.giftList[i-1]) do
                if v then
                    if v.scoreNeed > vo.progress then
                        gone = false
                    elseif vo.proReTb == nil or vo.proReTb[i-1] == nil or  vo.proReTb[i-1][k] == nil or vo.proReTb[i-1][k] ~= 1 then
                        gone = false
                    end
                end
            end
            if gone == true then
                turn = turn + 1
            else
                break
            end
        end
    end
    return turn
end

function acWnxpVoApi:updateTaskProgressByType(tType,addValue)
    if addValue and addValue > 0 then
    	local vo = self:getAcVo()
        if vo and base.serverTime < vo.et then
	    	if tType == acWnxpVoApi.TASK_TYPE_LC then
		        self.gems = self.gems + addValue
		    end
	        if self.acCfg and self.acCfg.taskList then
	            for k,v in pairs(self.acCfg.taskList) do
	                if v and v.type == tType and self.taskTb[v.index][2] == 0 and self.taskTb[v.index][1] < v.num then
	                    self.taskTb[v.index][1] = self.taskTb[v.index][1] + addValue
	                end
	            end
	        end
        	vo.stateChanged = true
        end
    end
end

function acWnxpVoApi:getSelectedIndex()
	local vo = self:getAcVo()
	if vo and vo.selectRewardTb and vo.selectRewardTb[1] then
		return tonumber(vo.selectRewardTb[1])
	end
	return nil
end

function acWnxpVoApi:getSelectedIndexV3()
	local vo = self:getAcVo()
	local indexTb = {1,2,3}
	if vo and vo.selectRewardTb and vo.selectRewardTb[1] then
		local num = SizeOfTable(vo.selectRewardTb)
		local indexNum = indexTb[1]
		if num<SizeOfTable(indexTb) and vo.selectRewardTb[1] then
			for k,v in pairs(indexTb) do
				local sortNum = 0
				for kk,vv in pairs(vo.selectRewardTb) do
					if vv ~= v then
						sortNum = sortNum + 1
						if sortNum == num then
							return v
						end
					else
						break
					end
				end
				
			end
		end
		return indexNum
	end
	return indexTb[1]
end

function acWnxpVoApi:getSelectedIndexV4(size)
	local vo = self:getAcVo()
	local indexTb = {}
	for i = 1, size do
		table.insert(indexTb, i)
	end
	if vo and vo.selectRewardTb and vo.selectRewardTb[1] then
		local num = SizeOfTable(vo.selectRewardTb)
		local indexNum = indexTb[1]
		if num<SizeOfTable(indexTb) and vo.selectRewardTb[1] then
			for k,v in pairs(indexTb) do
				local sortNum = 0
				for kk,vv in pairs(vo.selectRewardTb) do
					if vv ~= v then
						sortNum = sortNum + 1
						if sortNum == num then
							return v
						end
					else
						break
					end
				end
				
			end
		end
		return indexNum
	end
	return indexTb[1]
end

--任务状态 1未完成 2 已完成未领取 3已领取
function acWnxpVoApi:getTaskState(id)
    local vo = self:getAcVo()
    if not vo.taskTb then 
        return 1
    end
    local cfg = vo.acCfg.taskList[id]
    if not cfg then
        return 1
    end
	if not vo.taskTb[id] then
		return 1
	end
    local max = cfg.num
    local cur = vo.taskTb[id][1]
    local pro = vo.taskTb[id][2]
    if pro > 0 then
        return 3
    end
    if cur < max then
        return 1
    else
        return 2
    end
end

--充值任务状态 1未完成 2 已完成未领取 3已领取
function acWnxpVoApi:getRechargeState(id)
    local vo = self:getAcVo()
    if not vo.rechargeTb then 
        return 1
    end
    local cfg =  vo.acCfg.rechargeList[id]
    if not cfg then
        return 1
    end
    local max = cfg.rechargeNum
    local cur = vo.gems
    local pro = vo.rechargeTb[id]
    if pro > 0 then
        return 3
    end
    if cur < max then
        return 1
    else
        return 2
    end
end

--进度奖励状态 1未完成 2 已完成未领取 3已领取
function acWnxpVoApi:getProRewardState(idx)
	local vo = self:getAcVo()
	local turn = self:getCurTurn()
    if not vo.proReTb then 
        return 1
    end
    local cfg = vo.acCfg.giftList[turn]
    if not cfg then
        return 1
    end
    local max = cfg[idx].scoreNeed
    local cur = vo.progress
    local pro = vo.proReTb[turn][idx]
    if pro > 0 then
        return 3
    end
    if cur < max then
        return 1
    else
        return 2
    end
end

--获得排序后的数据列表 
--type task 任务  recharge 累计充值
function acWnxpVoApi:getSortData(type)
	local cfg = {}
	local vo = self:getAcVo()
	local checkfunc
	if type == "task" then
		cfg = vo.acCfg.taskList
		checkfunc = function (idx)
			return self:getTaskState(idx)
		end
	elseif type == "recharge" then
		cfg = vo.acCfg.rechargeList
		checkfunc = function (idx)
			return self:getRechargeState(idx)
		end
	end
    local temp = {}
    for key, value in pairs(cfg) do
        temp[value.index] = value
		local state = checkfunc(value.index)
        if state == 1 then
            temp[value.index].sort = 200
        elseif state == 2 then
            temp[value.index].sort = 300
        elseif state == 3 then
            temp[value.index].sort = 100
        end
    end
    table.sort(temp,function(t1,t2)
        if t1.sort > t2.sort then
            return t1.sort > t2.sort
        elseif t1.sort == t2.sort then
            return t1.index < t2.index
        end
    end)
    return temp
end
--获得百分比
function acWnxpVoApi:getPercentage(idx)
	local vo = self:getAcVo()
	local turn = self:getCurTurn()
    local cfg = vo.acCfg.giftList[turn]
    if not cfg then
        return 
    end
	local pro
	local msx = vo.acCfg.denominator
	local sco = cfg[idx].scoreNeed
	if turn == 1 then
		pro = sco / msx * 100
	elseif turn == 2 then
		pro = (sco - msx)  / msx * 100
	end
	return pro
end

function acWnxpVoApi:getMinOkIndex()
	local vo = self:getAcVo()
	local turn = self:getCurTurn()
	local cfg = vo.acCfg.giftList[turn]
	if not cfg then
		return false
	end
	local able = false
	local num = 99
	for key, value in pairs(cfg) do
		local state = self:getProRewardState(key)
		if state == 2 then
			if value.index < num then
				num = key
				able = true
			end
		end
	end
	return able,num
end

function acWnxpVoApi:daDian(type,num)
	if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="ac_wnxp_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end



