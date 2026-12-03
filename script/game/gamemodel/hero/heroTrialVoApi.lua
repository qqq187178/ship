
heroTrialVoApi={
    helpRefreshNum = nil,-- 当天友善值刷新次数
    goldRefreshNum = nil,--当天钻石刷新次数

    lastFreeRefreshTs = nil,--上一次免费刷新时间

	taskList=nil,--任务池
	selectedTask = nil,--玩家所选择的任务
    helpList = nil,--帮助列表
	helpValue = nil,--玩家获得的友善值
    todayHelpValue = nil,--玩家当天所得友善值{时间戳,友善值}
    finish=0,--将领试炼完成次数
    require "luascript/script/config/gameconfig/heroAnnealCfg"
}
function heroTrialVoApi:clear()
    self.helpRefreshNum = 0
    self.goldRefreshNum = 0

    self.lastFreeRefreshTs = 0

    self.taskList={}
    self.selectedTask = nil
    self.helpValue = 0
    self.todayHelpValue = {base.serverTime,0}
end

function heroTrialVoApi:formatData(heroTaskData,clearOldData)
    if clearOldData == true then
        self:clear()
    end
    if heroTaskData.l then
    	self.taskList = {}
        local idIndex = 1
    	for k,v in pairs(heroTaskData.l) do
    		local taskVo = heroTrialVo:new()
    		taskVo:initWithData(idIndex,v,nil)
    		table.insert(self.taskList,taskVo)
            idIndex = idIndex + 1
    	end 
    end

    if heroTaskData.t then
        self.selectedTask = heroTrialVo:new()
        self.selectedTask:initWithData(nil,heroTaskData.t.task,heroTaskData.t)
    end
    
    --友善值
    if heroTaskData.fly then
    	self.helpValue = heroTaskData.fly
    end
    if heroTaskData.tfly then
        self.todayHelpValue = heroTaskData.tfly
    end  
    

    if heroTaskData.s then
        if heroTaskData.s.gemcnt then
            self.goldRefreshNum = heroTaskData.s.gemcnt
        end

        if heroTaskData.s.ts then
            self.lastFreeRefreshTs = heroTaskData.s.ts
        end

        if heroTaskData.s.finish then
            self.finish = heroTaskData.s.finish
        end

        if heroTaskData.s.fcnt then
            self.helpRefreshNum = heroTaskData.s.fcnt
        end
    end
end

-- 将领试炼今天你是否都做完了，内政官开启会变成每天两次机会
function heroTrialVoApi:isTrialOver(startTs)
    if base.minister==0 then
        return G_isToday(startTs)==true
    else
        return G_isToday(startTs)==true and self.finish==2
    end
end

function heroTrialVoApi:getLeftNum()
    local maxNum = heroAnneal.taskLimit
    local leftNum = maxNum - (self.finish or 0)
    return leftNum, maxNum
end

function heroTrialVoApi:updateHelpList(listData)
    if self.selectedTask then
        self.helpList = listData
    end
end

function heroTrialVoApi:clearHelpList()
    self.helpList = nil
end

function heroTrialVoApi:getHelpList()
    return self.helpList
end

function heroTrialVoApi:checkIfFreeRefresh()
    if self.lastFreeRefreshTs == 0  or G_isToday(self.lastFreeRefreshTs) == false then
        return true
    end
    return false
end

function heroTrialVoApi:getHelpRefreshCost()
    if self.lastFreeRefreshTs == 0 then
        return 0
    end
    --友善值刷新
    local friendlyCost=heroAnneal.friendlyCost
    if G_isToday(self.lastFreeRefreshTs)==true then
        if self.helpRefreshNum < SizeOfTable(friendlyCost) then
            return friendlyCost[self.helpRefreshNum + 1]
        else
            return friendlyCost[SizeOfTable(friendlyCost)]
        end
    elseif base.serverTime >= G_getWeeTs(self.lastFreeRefreshTs) then
        return 0
    end
    return 999999
end

function heroTrialVoApi:getGemRefreshCost()
    if self.lastFreeRefreshTs == 0 then
        return 0
    end
    --钻石刷新
    local goldCost=heroAnneal.goldCost
    if G_isToday(self.lastFreeRefreshTs)==true then
        if self.goldRefreshNum < SizeOfTable(goldCost) then
            return goldCost[self.goldRefreshNum + 1]
        else
            return goldCost[SizeOfTable(goldCost)]
        end
    elseif base.serverTime >= G_getWeeTs(self.lastFreeRefreshTs) then
        return 0
    end
    return 999999
end

function heroTrialVoApi:getTaskList()
	if self.taskList then
		return self.taskList
	end
	return nil
end

function heroTrialVoApi:getSelectedTask()
	if self.selectedTask then
		return self.selectedTask
	end
	return nil
end

function heroTrialVoApi:getSelectedTaskState()
    if self.selectedTask then
        if self.selectedTask.tState == 1 and base.serverTime >= self.selectedTask.endTs then
            self.selectedTask.tState = 3
        end
        return self.selectedTask.tState
    end
    return nil
end

function heroTrialVoApi:getSelectedTaskRewardNum()
    return 3
end

--根据索引返回奖励配置以及获取奖励需要花费的钻石
function heroTrialVoApi:getTaskRewardCfg(index,rewardColor,taskHid)
    local rewardCfg,cost,otherRdCfg

    local color
    if rewardColor then
        color = rewardColor
    elseif self.selectedTask and self.selectedTask.color then
        color = self.selectedTask.color
    else
        color = 1
    end

    if index == 1 then
        rewardCfg = heroAnneal.rewardCfg[1][color]
        otherRdCfg=heroAnneal.extraRewardCfg[1][color]
        cost = 0
    else
        rewardCfg = heroAnneal.rewardCfg[2][1]
        otherRdCfg=heroAnneal.extraRewardCfg[2][1]
        cost = heroAnneal.boxCost[index-1]
    end
    if taskHid == nil then
        taskHid = self.selectedTask.hid
    end
    if taskHid == nil then
        return nil
    end
    local formatReward = {}
    local hid = tonumber(taskHid) or tonumber(RemoveFirstChar(taskHid))
    for k,v in pairs(rewardCfg) do
        if k == "h" then
            formatReward[k] = {} 
            for k1,v1 in pairs(v) do
                if v1.s and v1.index then--具体哪个将领动态生成
                    formatReward[k][k1]={index = v1.index}
                    formatReward[k][k1]["s"..hid] = v1.s
                else
                    formatReward[k][k1] = v1
                end
            end
        else
            formatReward[k] = v
        end
    end

    return formatReward,cost, otherRdCfg
end

function heroTrialVoApi:getAllTaskRewardCfg(rewardColor,taskHid)
    local hid = tonumber(taskHid) or tonumber(RemoveFirstChar(taskHid))
    local rewardCfg1 = heroAnneal.rewardCfg[1][rewardColor]
    local rewardCfg2 = heroAnneal.rewardCfg[2][1]
    local formatReward = {}
    for k,v in pairs(rewardCfg2) do
        if k == "h" then
            formatReward[k] = {} 
            for k1,v1 in pairs(v) do
                if v1.s and v1.index then--具体哪个将领动态生成
                    formatReward[k][k1]={index = v1.index}
                    local snum = v1.s
                    ------------------------------------
                    for k2,v2 in pairs(rewardCfg1) do
                        if k2 == "h" then
                            for k3,v3 in pairs(v2) do
                                if v3.s then--具体哪个将领动态生成
                                    if type(v3.s) == "table" then
                                        if type(v1.s) == "table"then
                                            snum = {0,0}
                                            if v1.s[1] > v3.s[1] then
                                                snum[1] = v3.s[1]
                                            else
                                                snum[1] = v1.s[1]
                                            end

                                            if v1.s[2] > v3.s[2] then
                                                snum[2] = v1.s[2]
                                            else
                                                snum[2] = v3.s[2]
                                            end
                                        elseif type(v1.s) == "number" then
                                            if v1.s >= v3.s[1] and   v1.s <= v3.s[2] then
                                                snum = v3.s
                                            elseif v1.s < v3.s[1] then
                                                snum = {v1.s,v3.s[2]}
                                            elseif v1.s > v3.s[2] then
                                                snum = {v3.s[1],v1.s}
                                            end
                                        end
                                    elseif type(v3.s) == "number" then
                                        if type(v1.s) == "table"then
                                            if v3.s >= v1.s[1] and   v3.s <= v1.s[2] then
                                                snum = v1.s
                                            elseif v3.s < v1.s[1] then
                                                snum = {v3.s,v1.s[2]}
                                            elseif v3.s > v1.s[2] then
                                                snum = {v1.s[1],v3.s}
                                            end
                                        elseif type(v1.s) == "number" then
                                            snum = v3.s + v1.s
                                        end
                                    end
                                end
                            end
                        end
                    end
                    ------------------------------------
                    formatReward[k][k1]["s"..hid] = snum
                else
                    formatReward[k][k1] = v1
                end
            end
        else
            formatReward[k] = v
        end
    end
    local otherRdCfg=heroAnneal.extraRewardCfg[2][1]
    return formatReward,otherRdCfg
end

--是否已经领取了奖励
function heroTrialVoApi:checkIfHadReward(index)
    if self:getSelectedTaskState() ~= 2 then
        return false
    end

    if self.selectedTask and self.selectedTask.rewardGet and self.selectedTask.rewardGet[index] == 1 then
        return true
    end
    return false
end

--奖励是否可以免费领取
function heroTrialVoApi:checkIfFree(index)
    if index == 1 then
        return true
    else
        local cost = heroAnneal.boxCost[index-1]
        if cost == 0 then
            return true
        end
    end
    return false
end


--奖励是否可以领取
function heroTrialVoApi:checkIfCanGetRewardByIndex(index)
    if self:getSelectedTaskState() == 2 and self:checkIfHadReward(index) == false and self:checkIfFree(index) == true then
        return true
    end
    return false
end


--是否有奖励可领取
function heroTrialVoApi:checkIfCanGetReward()
    if self:getSelectedTaskState() == 2 then
        local rewardNum = self:getSelectedTaskRewardNum()
        for i=1,rewardNum do
            if self:checkIfHadReward(i) == false and self:checkIfFree(i) == true then
                return true
            end
        end
    end
    return false
end


function heroTrialVoApi:getHelpValue()
	if self.helpValue then
		return self.helpValue
	end
	return 0
end


function heroTrialVoApi:getTodayHelpValue()
    if self.todayHelpValue then
        local ts = self.todayHelpValue[1]
        if G_getWeeTs(base.serverTime) > G_getWeeTs(ts) then
            self.todayHelpValue = {base.serverTime,0}
        end
        return tonumber(self.todayHelpValue[2])

    end
    return 0
end

function heroTrialVoApi:getMaxHelpValue()
    return heroAnneal.friendlyMax
end

--返回将领试炼开启的等级限制
function heroTrialVoApi:getLevelLimit()
    return heroAnneal.heroAnnealLeve
end

function heroTrialVoApi:getSameAllianceAdd()
    return heroAnneal.sameAlliance
end

function heroTrialVoApi:getTrialPointIcon(level)
    local cfg = heroAnneal.troops[level]
    if cfg then
        return "heroTrial_worldIcon"..cfg.icon..".png"
    end
    return nil
end


function heroTrialVoApi:getTrialPointTroop(level,color)
    local cfg = heroAnneal.troops[level]
    if cfg then
        local tXiShu = cfg.modulusTank[color]
        if tXiShu == nil then
            tXiShu = 1
        end
        local troops = {}
        for k,v in pairs(cfg.tank) do
            troops[k] = {v[1],math.ceil(tonumber(v[2]) * tXiShu)}
        end
        return troops
    end
    return nil
end

--行军部队显示名字
function heroTrialVoApi:getAttackSoltName(level,addLv)
    local cfg = heroAnneal.troops[level]
    if cfg then
        if addLv then
            return getlocal("heroTrial_attackSoltName"..cfg.icon)..G_LV()..level
        else
            return getlocal("heroTrial_attackSoltName"..cfg.icon)
        end
    end
    return ""
end

--获得玩家击杀目标点可以获取的友善度
function heroTrialVoApi:getTrialPointHelp(level,color)
    local cfg = heroAnneal.troops[level]
    if cfg then
        return cfg.friendly[color]
    end
    return 0
end

function heroTrialVoApi:getHeroColor(hid)
    local heroVo = heroVoApi:getHeroByHid(hid)
    if heroVo then
        return heroVo.productOrder
    end
    return 1
end

