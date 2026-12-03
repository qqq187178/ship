acCwzjVoApi = {}

function acCwzjVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("cwzj")
    return self.vo
end

function acCwzjVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acCwzjVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

--是否有可领奖的
function acCwzjVoApi:canReward()
    local list = acCwzjVoApi:getCfg("taskList2")
    for k,v in pairs(list) do
        local taskSchedule = acCwzjVoApi:getTaskSchedule(v.type, v.value)
        local taskNeed = v.value
        local taskStatus, leftTimes = acCwzjVoApi:getTaskStatus(v.type)
        local canDrawNum = math.floor(taskSchedule/taskNeed)
        canDrawNum = math.min(canDrawNum, leftTimes or canDrawNum)
        if canDrawNum>0 then
            return true
        end
    end
    
    return false
end

function acCwzjVoApi:isEnd()
    local vo=self:getAcVo()
    if vo and base.serverTime<vo.et then
        return false
    end
    return true
end


function acCwzjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acCwzjVoApi:getAcCfg(key)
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

function acCwzjVoApi:getCfg(key)
    local vo = self:getAcVo()
    if key ~= nil then
        return vo.acCfg[key]
    else
        return vo.acCfg
    end
end

-- 当前拥有的抽奖道具数量
function acCwzjVoApi:getCostItemNum()
    return acCwzjVoApi:getAcVo().a4 or 0
end

-- 获取某个品质池子里的所有奖励
function acCwzjVoApi:getColorCfg(colorIdx)
    local cfg = self:getAcCfg()
    local colorTb={"blue", "Purple", "Orange"}
    local colorCfg=cfg[ colorTb[colorIdx] ]
    return colorCfg, colorTb[colorIdx]
end

-- 获取当前选择的物品
function acCwzjVoApi:getSelectItem(color, idx)
    local vo = self:getAcVo()
    if vo.color and vo.color[color] and vo.color[color][idx] then
        local selectIdx = vo.color[color][idx]
        local itemCfg=acCwzjVoApi:getColorCfg(color)[selectIdx]
        local lastNum
        if itemCfg.lim then
            local getNum=vo.b and vo.b[color] and vo.b[color]["i"..selectIdx] or 0 --获得过几次
            lastNum = itemCfg.lim - getNum
        end
        return itemCfg, lastNum
    end
end

-- 获取抽到的奖励的格子位置
function acCwzjVoApi:getTargetIdx(colorIdx, targetRd)
    local vo = self:getAcVo()
    local cfgTb = self:getColorCfg(colorIdx)
    if vo and vo.color and vo.color[colorIdx] then
        G_dayin(vo.color[colorIdx])
        for k,v in pairs(vo.color[colorIdx]) do
            local selectCfg = FormatItem(cfgTb[v].r)[1]
            if selectCfg.key == targetRd.key and selectCfg.num == targetRd.num then
                return k
            end
        end
    end
    return 1
end

-- 检测是否可以进行抽奖，所有位置都选择了东西，且有库存
-- state 1有未选择的 2道具不足
function acCwzjVoApi:canBuyFun()
    local vo = self:getAcVo()
    local cfg = self:getAcCfg()
    for i=1,3 do
        for j=1,3 do
            local cfg,lastNum = acCwzjVoApi:getSelectItem(i, j)
            if cfg==nil then
                return false, 1
            end
            -- 如果是nil说明不限量
            if lastNum and lastNum<1 then
                return false, 2
            end
        end
    end
    return true
end

function acCwzjVoApi:getVoData(key)
    local vo=self:getAcVo()
    if vo and vo[key] then
        return vo[key]
    end
end

--打开选择奖励界面
function acCwzjVoApi:openSelectGift(layerNum, colorIdx, refreshCellFun)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acCwzjSelectSD"
    local td = acCwzjSelectSD:new()
    td:init(layerNum, CCSizeMake(536, 585), colorIdx, refreshCellFun)
end

--打开任务选择奖励界面
function acCwzjVoApi:openTaskSelectGift(layerNum, taskIdx, poolTb, refreshCellFun)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acCwzjTaskRdSelectSD"
    local td = acCwzjTaskRdSelectSD:new()
    td:init(layerNum, CCSizeMake(536, 585), taskIdx, poolTb, refreshCellFun)
end



function acCwzjVoApi:getTaskSchedule(tkey, oneNeedNum)
    local vo=acCwzjVoApi:getAcVo()
    local list = self:getVoData("task")
    if list and list[tkey] then
        return list[tkey]- (vo.r and vo.r[tkey] and vo.r[tkey]*oneNeedNum or 0)
    end
    return 0
end

-- 任务状态 0=未完成 1=可领取 2=已领取完
function acCwzjVoApi:getTaskStatus(type)
    local list = self:getVoData("r") or {}
    local taskNum = list[type] or 0
    local taskList1 = self:getCfg("taskList1")
    local taskList2 = self:getCfg("taskList2")
    local taskCfg = nil
    for k,v in pairs(taskList1) do
        if v.type==type then
            taskCfg = v
        end
    end
    for k,v in pairs(taskList2) do
        if v.type==type then
            taskCfg = v
        end
    end
    local taskValue = acCwzjVoApi:getTaskSchedule(type, taskCfg.value)
    if taskCfg.time then
        if taskNum < taskCfg.time then
            if taskValue >= taskCfg.value then
                return 1, taskCfg.time - taskNum
            else
                return 0, taskCfg.time - taskNum
            end
        else
            return 2, 0
        end
    else
        if taskNum > 0 then
            return 2, 0
        else
            if taskValue >= taskCfg.value then
                return 1, 0
            end
        end
    end
    return 0, 0
end

