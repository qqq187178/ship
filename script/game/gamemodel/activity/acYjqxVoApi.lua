acYjqxVoApi = {}

function acYjqxVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("yjqx")
    return self.vo
end

function acYjqxVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acYjqxVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

-- 是否是领奖时间
function acYjqxVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acYjqxVoApi:getTaskEndTime()
    local endTime = self:getAcVo().et or 0
    local time = endTime - (24*3600)
    return time
end


-- 1未完成 2可领取 3已领取
function acYjqxVoApi:checkTaskState(id)
    local vo = self:getAcVo()
    if not vo.task then 
        return 1
    end
    local cfg = vo.acCfg.taskList[id]
    local max = cfg.value
    if not vo.task[id] then 
        return 1
    end
    local cur = vo.task[id][1]
    local pro = vo.task[id][2]
    if pro >= cfg.limit then    --大于可完成次数
        return 3
    end
    if cur < max then
        return 1          
    else
        return 2
    end
end

function acYjqxVoApi:getSortData()
    local temp = {}
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.taskList) do
        local tempData = G_clone(value)
        tempData.sortIndex = value.index
        local state = self:checkTaskState(value.index)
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

function acYjqxVoApi:getShopSortData()
    local idx = 1
    local sub = 1
    local temp = {}
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.shopList) do
        local tempData = G_clone(value)
        tempData.sortIndex = value.index
        local state = self:checkShopListState(value.index)
        if state == 1 then
            tempData.sort = 200
        elseif state == 2 then
            tempData.sort = 100
        end
        if not temp[idx] then
            temp[idx] = {}
        end
        temp[idx][sub] = tempData
        sub = sub + 1
        if sub > 3 then
            sub = 1
            idx = idx + 1
        end
    end
    -- for key, value in pairs(temp) do
	-- 	table.sort(value, function(t1, t2)
    --         if t1.sort > t2.sort then
    --             return t1.sort > t2.sort
    --         elseif t1.sort == t2.sort then
    --             return t1.sortIndex < t2.sortIndex
    --         end
    --     end)
	-- end
    return temp
end

--  1未售馨 2 已售馨 
function acYjqxVoApi:checkShopListState(id)
    local vo = self:getAcVo()
    if not vo.shop then 
        return 1
    end
    local cfg = vo.acCfg.shopList[id]
    if not cfg.buyLimit  then
        return 1
    end
    local max = cfg.buyLimit 
    if not vo.shop[id] then 
        return 1
    end
    local cur = vo.shop[id]
    if cur >= max then    
        return 2
    else
        return 1   
    end
end

--是否有可领奖的
function acYjqxVoApi:canReward()
    local able = false
    --任务
    local vo = self:getAcVo()
    if not vo then
        return false
    end
    
    local taskRed = self:checkTaskPoint()
    if taskRed then
        able = true
    end
    
    local r1Red = self:checkR1Point()
    if r1Red then
        able = true
    end

    local r2Red = self:checkR2Point()
    if r2Red then
        able = true
    end
    
    return able
end

function acYjqxVoApi:checkTaskPoint()
    local able = false
    local vo = self:getAcVo()
    for k,v in pairs(vo.acCfg.taskList) do
        local state = self:checkTaskState(v.index)
        if state == 2 then
            able = true
            break
        end
    end
    return able
end

function acYjqxVoApi:checkR1Point()
    local able = false
    local vo = self:getAcVo()
    local item = FormatItem(self.vo.acCfg.activeProp,nil,true)[2] 
    local num = acYjqxVoApi:getYjqxProNum(item.key)
    for k,v in pairs(vo.acCfg.reward1) do
        if num >= v.need and self.vo.r1[v.index] == 0 then
            able = true
            break
        end
    end
    return able
end

function acYjqxVoApi:checkR2Point()
    local able = false
    local vo = self:getAcVo()
    local pn = self.vo.pn or 0
    for k,v in pairs(vo.acCfg.reward2) do
        if pn >= v.need and self.vo.r2[v.index] == 0 then
            able = true
            break
        end
    end
    return able
end

function acYjqxVoApi:getYjqxProNum(key)
    local idx = key or -1
    local vo = self:getAcVo()
    if vo and vo[key] then
        return vo[key]
    else
        return 0
    end
end

function acYjqxVoApi:getItemCanLotteryNums(idx)
    local vo = self:getAcVo()
    local maxNum = vo.acCfg.getLimit[idx]
    local curNum = vo.p[idx]
    local num = maxNum - curNum
    if num < 0 then
        num = 0
    end
    return num
end

function acYjqxVoApi:checkLottery()
    local num = 0
    local vo = self:getAcVo()
    local poolList = FormatItem(vo.acCfg.pool,nil,true)
    for key, value in pairs(poolList) do
        num = num + self:getItemCanLotteryNums(key)
    end
    return num
end











