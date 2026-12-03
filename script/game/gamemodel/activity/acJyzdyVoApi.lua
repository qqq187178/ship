acJyzdyVoApi = {}

function acJyzdyVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("jyzdy")
    return self.vo
end

function acJyzdyVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acJyzdyVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

--是否有可领奖的
function acJyzdyVoApi:canReward()
    local able = false
    local extraAble = self:extraCanReward()  --进度奖励
    if extraAble then
        able = true
    end

    local taskAble = self:getTaskRedPoint()   --任务奖励
    if taskAble then
        able = true
    end
    return able
end

function acJyzdyVoApi:getCfg(key)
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

function acJyzdyVoApi:getTaskData(day)
    local temp = {}
    local taskData = {}
    local cfg = self:getCfg()
    if cfg and cfg.taskList and cfg.taskList[day] then
        taskData =  cfg.taskList[day]
    end
    local data = G_clone(taskData)
    for k, value in pairs(data) do
        temp[value.index] = value
        local state = self:getTaskState(day,value.index)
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

--1 未解锁  2已解锁
function acJyzdyVoApi:getCurDayState(key)
    local state = 1
    local day = self:getCurDay()
    if day >= key then
        state = 2
    end
    return state
end

--当前第几天
function acJyzdyVoApi:getCurDay()
    return SizeOfTable(self.vo.task) or 1
end


--任务状态 1未完成 2 已完成未领取 3已领取
function acJyzdyVoApi:getTaskState(tab,id)
    local vo = self:getAcVo()
    if not vo.task then 
        return 1
    end
    local cfg =  vo.acCfg.taskList[tab]
    if not cfg then
        return 1
    end
    if not vo.task[tab] or not vo.task[tab]["i" ..id] then
        return 1
    end
    local max = cfg[id].value
    local stask = vo.task[tab]["i" ..id]
    local cur = stask[1]
    local pro = stask[2]
    if pro > 0 then
        return 3
    end
    if cur < max then
        return 1
    else
        return 2
    end
end

function acJyzdyVoApi:getScore()
    local prop = acJyzdyVoApi:getScorePro()
    if self.vo and self.vo[prop.key] then
        return self.vo[prop.key]
    else
        return 0
    end
end

--1未完成 2 可领取 3 已经领取
function acJyzdyVoApi:getBoxState(idx)
    local p = self:getScore()
    local cfg = acJyzdyVoApi:getCfg("scoreRList")
    local score = cfg and cfg[idx].score or 0

    if self.vo and self.vo.r and G_contains_value(self.vo.r,idx) then
        return 3
    end

    if p >= score then
        return 2
    end

    return 1
end

function acJyzdyVoApi:getScorePro()
    local acProp = acJyzdyVoApi:getCfg("acProp")
    if acProp then
        return FormatItem(acProp,nil,true)[1]
    end
end

-- 选择大奖弹板
function acJyzdyVoApi:showSelectRSD(layerNum, rPos, reqCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXzzzRewardSelectSD"
	local titleStr = getlocal("ac_concharge_lab2")
	local rTb, curSelectIndex = self:getRewardCanSelect(rPos)
	local td = acXzzzRewardSelectSD:new()
	local function confirmCallBack(tag)
            if reqCallBack then
                reqCallBack(tag)
            end
	end
    local okBtnStr =  getlocal("superEquipLimit_tab1_drawBtn")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 525, dataTb={okBtnStr = okBtnStr,tipsText = getlocal("ac_jyzdy_tips3"),confirmFun=confirmCallBack, curIdx=nil, rTb=rTb, curIdx=curSelectIndex}}
	td:init(params)
end

function acJyzdyVoApi:getRewardCanSelect(rPos)
    local scoreRList = self:getCfg("scoreRList")
    local rTb = FormatItem(scoreRList[rPos].r, nil, true)
    local retTable = {}
	for k, v in pairs(rTb) do -- 所有的奖励
		table.insert(retTable, {itemInfo=v, index=k})
	end
	return retTable, 1
end


function acJyzdyVoApi:getTaskRedByKey(tkey)
    local able = false
    local cfg = self.vo.acCfg.taskList[tkey]
    for key, value in pairs(cfg) do
        local state = self:getTaskState(tkey,value.index)
        if state == 2 then
            able = true
        end
    end
    return able
end

function acJyzdyVoApi:getTaskRedPoint()
    local able = false
    if self.vo then
        for k,v in pairs(self.vo.acCfg.taskList) do
            for key, value in pairs(v) do
                local state = self:getTaskState(k,value.index)
                if state == 2 then
                    able = true
                end
            end
        end
    end   
    return able
end

function acJyzdyVoApi:extraCanReward()
    local able = false
    if self.vo then
        for k,v in pairs(self.vo.acCfg.scoreRList) do
            local state = self:getBoxState(v.index)
            if state == 2 then
                able = true
            end
        end
    end   
    return able
end

-- 活动主界面
function acJyzdyVoApi:showDialog(layerNum, closeCallback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJyzdyDialog"
    local acTitle = "acGroup_title_jyzdy"
    local openDialog=acJyzdyDialog:new(closeCallback)
    local tabTb ={}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
    sceneGame:addChild(vd,layerNum)
end