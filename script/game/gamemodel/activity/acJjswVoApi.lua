acJjswVoApi = {}

function acJjswVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("jjsw")
    return self.vo
end

function acJjswVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acJjswVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

--是否有可领奖的
function acJjswVoApi:canReward() 
    return self:canReward_tab1() or self:canReward_tab2() or self:canReward_tab3()
end

function acJjswVoApi:canReward_tab1() 
    return false
end

function acJjswVoApi:canReward_tab2() 
    return false
end

function acJjswVoApi:canReward_tab3()
    local vo = self:getAcVo()
    local cfg = self:getAcCfg()
    for k,v in pairs(cfg.task[1]) do
        local info = vo.task.i1 and vo.task.i1["i"..v.index]
        if info then
            if info[1] and info[1]>=v.value1 then
                return true
            end
        end
    end
    for k,v in pairs(cfg.task[2]) do
        local info = vo.task.i2 and vo.task.i2["i"..v.index]
        if info then
            if info[1] and info[1]>=v.value1 then
                return true
            end
        end
    end
    return false
end

-- 活动时间的字符串
function acJjswVoApi:getTimeStr()
    local str=""
    local vo=self:getAcVo()
    if vo then
        str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
    end
    return str
end

function acJjswVoApi:getAcCfg(key)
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

-- 根据强度获取当前增益
function acJjswVoApi:getBuff(idx, fightNum)
    local cfg = self:getAcCfg().position[idx]
    if cfg then
        local c1 = cfg[1]
        local ce = cfg[#cfg]
        if c1 and fightNum < c1.str then
            -- 第一档都未达到
            return 0
        elseif ce and fightNum >= ce.str then
            -- 超过最后一档
            return ce.value
        end
    end

    
    for k,v in pairs(cfg) do
        if fightNum < v.str then
            local preCfg = cfg[k-1]
            return preCfg.value
        end
    end
    return 0
end

function acJjswVoApi:isUsed(mid)
    local vo = self:getAcVo()
    for k,v in pairs(vo.pos) do
        if "m"..v==mid then
            return true
        end
    end
    return false
end


-- 任务状态 0=未完成 1=可领取 2=已领取完
function acJjswVoApi:getTaskStatus(idx, taskCfg)
    local vo = self:getAcVo()
    local info = vo.task["i"..idx] and vo.task["i"..idx]["i"..taskCfg.index] or {}
    local taskNum = info[2] or 0
    local taskValue = info[1] or 0
    if taskCfg.time then
        if taskNum < taskCfg.time then
            if taskValue >= taskCfg.value1 then
                return 1, taskCfg.time - taskNum, taskValue
            else
                return 0, taskCfg.time - taskNum, taskValue
            end
        else
            return 2, 0, taskValue
        end
    else
        if taskValue >= taskCfg.value1 then
            return 1, 999999, taskValue
        end
    end
    return 0, 0, taskValue
end

function acJjswVoApi:showbuffSD(layerNum,parent,idx)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJjswBuffSD"
    local td = acJjswBuffSD:new(idx)
    local params = {layerNum = layerNum+1, titleStr = getlocal("ac_jjsw_buff_title"), width = 538, height = 720}
    td:init(params)
end

