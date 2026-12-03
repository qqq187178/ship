acLjmxVoApi = {}

function acLjmxVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("ljmx")
    return self.vo
end

function acLjmxVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acLjmxVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acLjmxVoApi:getCurTaskData()
    if self.vo and self.vo.cd then
        return self.vo.acCfg.taskList[self.vo.cd]
    else
        return self.vo.acCfg.taskList[1]
    end
end

-- 1未完成 2可领取 3已领取
function acLjmxVoApi:checkTaskState(id,day)
    local taskData = self:getCurTaskData()
    local vo = self:getAcVo()
    if not vo.task then 
        return 1
    end
    local idx = day or vo.cd
    local max = taskData[id].value
    local cur = vo.task[idx][id][1]
    local pro = vo.task[idx][id][2]
    if pro == 1 then
        return 3
    end
    if cur < max then
        return 1
    else
        return 2
    end
end
-- 1未到时间 2可领取 3已领取 4已到时间未完成
function acLjmxVoApi:checkBigRewardState(id)
    local vo = self:getAcVo()
    if not vo.b then 
        return 1
    end

    if id > vo.cd then
        return 1
    end

    local pro = vo.b[id]
    if pro == 1 then
        return 3
    end

    local bigData = vo.acCfg.taskList[id]
    for key, value in pairs(bigData) do
        local tState = self:checkTaskState(value.index,id)
        if tState == 1 then
            return 4
        end
    end
    return 2
end

function acLjmxVoApi:getSortData()
	local cfg = self:getCurTaskData()
    local temp = {}
    for key, value in pairs(cfg) do
        temp[value.index] = value
		local state = self:checkTaskState(value.index)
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

function acLjmxVoApi:getCurAndMaxPro()
    local cur,max = 0,0
    local taskData = self:getCurTaskData()
    for key, value in pairs(taskData) do
        local tState = self:checkTaskState(value.index)
        if tState == 2 or tState == 3 then
            cur = cur + 1
        end
    end
    max = SizeOfTable(taskData)
    return cur,max
end

function acLjmxVoApi:getBigRData()
    local temp = {}
    local cfg = self.vo.acCfg.bigRList
    for key, value in pairs(cfg) do
        local rd = FormatItem(value.r, nil, true)
        temp[value.day] = rd[1]
    end
    return temp
end


--是否有可领奖的
function acLjmxVoApi:canReward()
    local able = false
    --任务
    local vo = self:getAcVo()
    if not vo then
        return false
    end
    
    local curData = self:getCurTaskData()
    for key, value in pairs(curData) do
        local state = self:checkTaskState(value.index)
        if state == 2 then
            able = true
        end
    end

    for key, value in pairs(vo.acCfg.bigRList) do
        local state = self:checkBigRewardState(value.day)
        if state == 2 then
            able = true
        end
    end
    return able
end





