acGoodGiftLigatureVoApi = {}

function acGoodGiftLigatureVoApi:getAcVo()
    return activityVoApi:getActivityVo("hllx")
end

function acGoodGiftLigatureVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acGoodGiftLigatureVoApi:showRewardDialog(params)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acGoodGiftLigatureRewardDialog"
    local td = acGoodGiftLigatureRewardDialog:new()
    local initData = {
        layerNum = params.layerNum,
        titleStr = params.titleStr,
        dataTb = params.dataTb,
        noTouch=true
    }
    td:init(initData)
end

-- 1未完成 2 已完成未领奖 3已经领奖
function acGoodGiftLigatureVoApi:checkTaskState(id)
    local vo = self:getAcVo()
    if not vo.task then 
        return 1
    end
    local isReward = vo.task[id][2]
    if isReward == 1 then
        return 3
    end
    local max = vo.acCfg.taskList[id].value
    local cur = vo.task[id][1]
    if cur < max then
        return 1
    else
        return 2
    end
end

function acGoodGiftLigatureVoApi:checkLineState(row, id)
    local able = true
    local vo = self:getAcVo()
    local tempData = vo.lineTask[row][id]
    for key, value in pairs(tempData) do
        if self:checkTaskState(value) == 1 then
            able = false
        end
    end
    return able
end

-- 1未完成 2 已完成未领奖 3已经领奖
function acGoodGiftLigatureVoApi:checkRewardState(id)
    local able = true
    local vo = self:getAcVo()
    if not vo.rl then
        return 1
    end
    if vo.acCfg.rewardList[id] then
        local task = vo.acCfg.rewardList[id].task
        local isReward = vo.rl[id]
        if isReward == 1 then
            return 3
        end
        for key, value in pairs(task) do
            if self:checkTaskState(value) == 1 then
                able = false
            end
        end
        if able then
            return 2
        else
            return 1
        end
    end
end

-- 大奖 1未完成 2 已完成未领奖 3已经领奖
function acGoodGiftLigatureVoApi:checkBigRewardState()
    local vo = self:getAcVo()
    if not vo.b then
        return 1
    end
    if vo.b == 1 then
        return 3
    end
    local able = true
    for key, value in pairs(vo.acCfg.taskList) do
        local state = self:checkTaskState(value.index)
        if state == 1 then
            able = false
        end
    end
    if able then
        return 2
    else
        return 1
    end
   
end

function acGoodGiftLigatureVoApi:canReward()
    local able = false
    --任务
    local vo = self:getAcVo()
    if vo==nil or vo.acCfg==nil then
        return false
    end
    for key, value in pairs(vo.acCfg.taskList) do
        local state = self:checkTaskState(value.index)
        if state == 2 then
            able = true
        end
    end
    --奖励格子
    for key, value in pairs(vo.acCfg.rewardList) do
        local state = self:checkRewardState(value.index)
        if state == 2 then
            able = true
        end
    end
    --大奖
    local state = self:checkBigRewardState()
    if state == 2 then
        able = true
    end
    return able
end

function acGoodGiftLigatureVoApi:showDialog(layerNum,callFun,titleKey)
	local  vo = self:getAcVo()

    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end
    
	local acTitle = "ac_hllx_title"
    if titleKey then
		acTitle = titleKey
	end
	local openDialog = acGoodGiftLigatureDialog:new()
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end