acJsctVoApi = {}

function acJsctVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("jsct")
    return self.vo
end

function acJsctVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acJsctVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

-- 是否是领奖时间
function acJsctVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acJsctVoApi:getTaskEndTime()
    local endTime = self:getAcVo().et or 0
    local time = endTime - (24*3600)
    return time
end


-- 1未完成 2可领取 3已领取
function acJsctVoApi:checkTaskState(id)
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

function acJsctVoApi:getSortData()
    local temp = {}
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.taskList) do
        if value.isReset == 1 then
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

function acJsctVoApi:getTsTaskData()
    local temp = {}
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.taskList) do
        if value.isReset == 2 then
            temp = value
        end
    end
    return temp
end

--是否有可领奖的
function acJsctVoApi:canReward()
    local able = false
    --任务
    local vo = self:getAcVo()
    if not vo then
        return false
    end
    for k,v in pairs(vo.acCfg.taskList) do
        local state = self:checkTaskState(v.index)
        if state == 2 then
            able = true
            break
        end
    end
    return able
end

function acJsctVoApi:getCurChooseRewardData(idx)
    local vo = self:getAcVo()
    local pool = vo.acCfg.rewardList[idx].pool
    --容错判空 有可能是nil
    if pool == nil then
        return {}
    end
    local reward = vo.acCfg[pool]
    local rd2 = FormatItem(reward,nil,true)
    local temp = {}
    local idx = 1
    local num = 1
    for key, value in pairs(rd2) do
        if not temp[num] then
            temp[num] = {}
        end
        local tData = G_clone(value)
        tData.sortId = key
        temp[num][idx] = tData
        idx = idx + 1
        if idx > 4 then
            idx = 1
            num = num + 1
        end
    end
    return temp
end

function acJsctVoApi:getChooseReward(idx,pidx)
    local vo = self:getAcVo()
    local pool = vo.acCfg.rewardList[idx].pool
    --容错判空 有可能是nil
    if pool == nil then
        return {}
    end
    local reward = vo.acCfg[pool]
    local rd = FormatItem(reward,nil,true)
    return rd[pidx]
end

function acJsctVoApi:getJsctProNum(idx)
    local idx = idx or -1
    local vo = self:getAcVo()
    if vo and vo["p" .. idx] then
        return vo["p" .. idx]
    else
        return 0
    end
end

function acJsctVoApi:costIsOk()
    local able = false
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.rewardList) do
        local rd = FormatItem(value.cost,nil,true)[1]
        local num = self:getJsctProNum(key)
        if num > 0  then
            able = true
        end
    end
    local num = 0
    for key, value in pairs(vo.rl) do
        local cfg = vo.acCfg.rewardList[key]
        if value >= cfg.times then
            num = num + 1
        end
    end
    if num >= SizeOfTable(vo.rl) then
        able = false
    end
    return able
end

function acJsctVoApi:isJsctPro()
    local able = false
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.rewardList) do
        local rd = FormatItem(value.cost,nil,true)[1]
        local num = self:getJsctProNum(key)
        if num > 0  then
            able = true
        end
    end
    return able
end

function acJsctVoApi:getCurMaxProNum()
    local num = 0
    local vo = self:getAcVo()
    for key, value in pairs(vo.rl) do
        num = num + value
    end
    return num
end

function acJsctVoApi:getStage()
    local vo = self:getAcVo()
    local value = self:getCurMaxProNum()
    local picNeed = vo.acCfg.picNeed
    for i = 1, #picNeed - 1 do
        if value >= picNeed[i] and value < picNeed[i+1] then
          return i
        end
    end
    if value >= picNeed[#picNeed] then
        return #picNeed
    end
    return 0
end

function acJsctVoApi:showDialog(layerNum, callBack)
	local acTitle="ac_jsct_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acJsctDialog")
	local openDialog=acJsctDialog:new(callBack)
	local tabTb = {getlocal("ac_jsct_tab1_title"),getlocal("ac_jsct_tab2_title")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum+1);
	sceneGame:addChild(vd,layerNum+1)
end