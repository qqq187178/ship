-- 活动 军团总动员
acJtzdyVoApi = {
    vo = nil,
    scoreLv = nil, -- 积分等级
}

function acJtzdyVoApi:clearAll()
    self.vo = nil
    self.scoreLv = nil
end

function acJtzdyVoApi:getVo()
    if not self.vo then
        self.vo = activityVoApi:getActivityVo("jtzdy")
    end
    return self.vo
end

function acJtzdyVoApi:getAcVo(key)
    local vo = self:getVo()
    if vo then
        if key then
            return vo[key]
        else
            return vo
        end
    end
end

function acJtzdyVoApi:getCfg(key)
    local vo = self:getVo()
    local cfg = nil
    if vo and vo.acCfg then
        cfg = vo.acCfg
    end
    if key then
        return cfg[key]
    else
        return cfg
    end
end

function acJtzdyVoApi:getVersion()
    local vo = self:getVo()
    if vo and vo.version then
        return vo.version
    end
    return 1
end

function acJtzdyVoApi:canReward()
    local vo = self:getVo()
    if (not vo) or (not vo.acCfg) then
        return false
    end
    if self:checkHasTaskCanRewrad() == true then
        return true
    end
    if self:checkHasLvCanReward() == true then
        return true
    end
    return false
end

function acJtzdyVoApi:updateSpecialData(data)
    local vo = self:getVo()
    if vo then
        self.scoreLv = nil
        vo:updateSpecialData(data)
    end
end

function acJtzdyVoApi:updateData(data)
    if not data or not next(data) then
        do return end
    end

end

function acJtzdyVoApi:isEnd()
    local vo = self:getVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

-- 是否是领奖时间
function acJtzdyVoApi:acIsStop()
    local vo = self:getVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acJtzdyVoApi:getTaskEndTime()
    local endTime = self:getAcVo("et") or 0
    local time = endTime - (24*3600)
    return time
end

-- 是否还可以做任务
function acJtzdyVoApi:checkCanTask()
    local time = self:getTaskEndTime()
    if base.serverTime < time then
        return true
    else
        return false
    end
end

function acJtzdyVoApi:requestInit(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.jtzdy)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acJtzdy_init(requestCallBack)
end

function acJtzdyVoApi:requestTaskOperate(callBack,taskStatus,taskIdx)
    if self:checkCanTask() == false then
        G_showTipsDialog(getlocal("ac_zlhk_endToReward_v2"))
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("ac_jtzdy_taskOperatePrompt"..taskStatus))
            self:updateSpecialData(sData.data.jtzdy)
            if sData.data.reward then
                FormatItem2(sData.data.reward,true,true)
            end
            if callBack then
                callBack()
            end
        elseif sData.ret == -36201 or sData.ret == -36202 then
            self:updateSpecialData(sData.data.jtzdy)
            if callBack then
                callBack()
            end
        end
    end
    if taskStatus == 0 then
        socketHelper:acJtzdy_accept(requestCallBack,taskIdx)
    elseif taskStatus == 1 then
        local function confirm()
            socketHelper:acJtzdy_cancel(requestCallBack,taskIdx)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("ac_jtzdy_taskCancelPrompt"),nil,99)
    elseif taskStatus == 2 then
        socketHelper:acJtzdy_reward(requestCallBack,taskIdx)
    end
end

function acJtzdyVoApi:requestRankList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.jtzdy)
            if callBack then
                callBack()
            end
        end
    end
    if self:getRankList() == nil then
        socketHelper:acJtzdy_rankList(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

function acJtzdyVoApi:requestRewardLv(callBack,idx,rType)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.jtzdy)
            if sData.data.jtzdy.reward then
                FormatItem2(sData.data.jtzdy.reward,true,true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acJtzdy_rewardLv(requestCallBack,idx,rType)
end


--打开排行榜奖励
function acJtzdyVoApi:openRewardShow(layerNum,parent,rankType)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJtzdyRankRewardSD"
    local td = acJtzdyRankRewardSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("ac_pjjl_rewardDisplay"), width = 530, height = 650, rankType = rankType}
    td:init(initData)
end

-- 显示任务详情
function acJtzdyVoApi:showTaskDetail(layerNum,parent,taskData,taskIdx,operateCallBack)
    if self:checkCanTask() == false then
        G_showTipsDialog(getlocal("ac_zlhk_endToReward_v2"))
        do return end
    end
    local taskStatus = acJtzdyVoApi:getTaskStatus(taskData)
    if taskStatus and taskStatus>=0 and taskStatus<=2 then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJtzdyTaskDetailSD"
        local td = acJtzdyTaskDetailSD:new()
        local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("ac_jtzdy_taskType"..taskData[1]), width = 530, height = 360, taskData=taskData, taskIdx=taskIdx, operateCallBack=operateCallBack}
        td:init(initData)
    end
end

-- 购买任务次数
function acJtzdyVoApi:showBuyTaskTimes(layerNum,parent,operateCallBack)
    if self:checkCanTask() == false then
        G_showTipsDialog(getlocal("ac_zlhk_endToReward_v2"))
        do return end
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJtzdyBuyTaskTimesSD"
    local td = acJtzdyBuyTaskTimesSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("ac_jtzdy_buyTimesTitle"), width = 530, height = 375, operateCallBack=operateCallBack}
    td:init(initData)
end

-- 段位展示
function acJtzdyVoApi:showStageInfo(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJtzdyStageInfoSD"
    local td = acJtzdyStageInfoSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("ac_jtzdy_stageTitle"), width = 530, height = 400}
    td:init(initData)
end

-- 段位
function acJtzdyVoApi:getStage()
    return self:getAcVo("stage") or 1
end

-- 积分等级（军团）
function acJtzdyVoApi:getLevel()
    if self.scoreLv == nil then
        self.scoreLv = 0
        local pScore = self:getScoreA()
        local cfg = self:getCfg("lvList")[self:getStage()]
        if cfg then
            for k,v in pairs(cfg) do
                if pScore >= v.score then
                    self.scoreLv = v.lv
                end
            end
        end
    end
    return self.scoreLv
end

-- 个人积分
function acJtzdyVoApi:getScoreP()
    return self:getAcVo("pScore") or 0
end

-- 当前等级经验（军团积分）
function acJtzdyVoApi:getLvExp()
    local curLv = self:getLevel()
    local exp = self:getScoreA()
    local stage = self:getStage()
    local cfg = self:getCfg("lvList")[stage][curLv + 1]
    local curLvMaxExp = cfg == nil and 0 or cfg.score
    return exp, curLvMaxExp
end

-- 个人排名
function acJtzdyVoApi:getRankP()
    local rank = self:getAcVo("rank")
    if rank and rank[2] then
        return rank[2]
    else
        return -1
    end
end

function acJtzdyVoApi:getRankPStr()
    local rank = self:getRankP()
    return rank > 0 and rank or getlocal("ac_qcbs_wsb")
end

-- 军团积分
function acJtzdyVoApi:getScoreA()
    return self:getAcVo("aScore") or 0
end

-- 军团排名
function acJtzdyVoApi:getRankA()
    local rank = self:getAcVo("rank")
    if rank and rank[1] then
        return rank[1]
    else
        return -1
    end
end

function acJtzdyVoApi:getRankAStr()
    local rank = self:getRankA()
    local str = getlocal("ac_qcbs_wsb")
    if rank > 0 then
        str = getlocal("ac_redbagback_lb3",{rank, self:getStageHasAllianceNum()})
    end
    return getlocal("ac_jtzdy_aRankDesc",{str})
end

function acJtzdyVoApi:getTaskPropNum()
    return self:getAcVo("taskPropNum") or 0
end

function acJtzdyVoApi:getTaskList(taskIdx)
    local vo = self:getVo()
    if vo and vo.taskList then
        if taskIdx then
            return vo.taskList[taskIdx]
        else
            return vo.taskList
        end
    end
end

function acJtzdyVoApi:getTaskCfg(taskKey)
    return self:getCfg("taskList")[taskKey]
end

function acJtzdyVoApi:checkStatusComplete(taskData)
    local reciveTime = taskData[4] or 0
    local schdule = taskData[5] or 0
    local cfg = self:getTaskCfg(taskData[2])
    if base.serverTime < (reciveTime + cfg.tTime) and schdule >= cfg.value then
        return true
    end
    return false
end

function acJtzdyVoApi:getLeftTime(taskData)
    local status = self:getTaskStatus(taskData)
    if status == 1 then
        local cfg = self:getTaskCfg(taskData[2])
        local endTime = taskData[4] + cfg.tTime
        local taskEt = self:getTaskEndTime()
        if endTime > taskEt then
            endTime = taskEt
        end
        return endTime - base.serverTime, cfg.tTime
    elseif status == 3 then
        if taskData[1] == 1 then
            local time = self:getSelfTaskCdTime()
            return (taskData[4] + time) - base.serverTime, time
        else
            local time = self:getCfg("publicRefreshCD")
            return (taskData[4] + time) - base.serverTime, time
        end
    end
end

-- 任务状态 0=任务未领取 1=自己领取 2=自己完成 3=冷却中 4=别人领取
function acJtzdyVoApi:getTaskStatus(taskData)
    -- if taskData[3] == 1 then
    --     if taskData[1] ~= 1 and taskData[6] ~= playerVoApi:getUid() then
    --         return 4
    --     else
    --         if self:checkStatusComplete(taskData) == true then
    --             return 2
    --         else
    --             return 1
    --         end
    --     end
    -- else
        return taskData[3] or 0
    -- end
end

function acJtzdyVoApi:getRankList()
    return self:getAcVo("rankList")
end

function acJtzdyVoApi:getRankListP()
    local list = self:getRankList()
    if list and list[2] and list[2][2] then
        return list[2][2]
    else
        return {}
    end
end

function acJtzdyVoApi:getRankListA()
    local list = self:getRankList()
    if list and list[1] and list[1][2] then
        return list[1][2]
    else
        return {}
    end
end

function acJtzdyVoApi:getRankRewardCfg(rankType)
    if rankType == 1 then
        return self:getCfg("pRankList")
    else
        return self:getCfg("aRankList")[self:getStage()]
    end
end

function acJtzdyVoApi:getTaskDesc(taskData)
    local taskKey = taskData[2]
    local taskCfg = self:getTaskCfg(taskKey)
    local params = {taskCfg.value}
    if taskCfg.type == "cj3" then
        local str = ""
        if taskCfg.rValue == "r1" then
            str = getlocal("award_1")
        elseif taskCfg.rValue == "r2" then
            str = getlocal("award_2")
        elseif taskCfg.rValue == "r3" then
            str = getlocal("award_3")
        elseif taskCfg.rValue == "r4" then
            str = getlocal("award_4")
        elseif taskCfg.rValue == "gold" then
            str = getlocal("award_5")
        end
        table.insert(params,str)
    elseif taskCfg.type == "sz" then
        table.insert(params,getlocal("alienArms_shipColor"..taskCfg.qValue))
        table.insert(params,getlocal("alienArms_ship_name"..taskCfg.sValue))
    end
    local bRet = getlocal("ac_jtzdy_taskDesc_"..taskCfg.type,params)
    return bRet
end

function acJtzdyVoApi:getBuyTimes()
    return acJtzdyVoApi:getAcVo("buyTaskNum") or 0
end

function acJtzdyVoApi:getBuyTimesCost()
    local buyTimes = self:getBuyTimes()
    local cfg = self:getCfg("buyGem")
    return cfg[buyTimes+1] or cfg[#cfg]
end

function acJtzdyVoApi:clearRankList()
    local vo = self:getVo()
    if vo then
        vo:clearRankList()
    end
end

function acJtzdyVoApi:getStageStr(stage)
    return getlocal("ac_jtzdy_stage"..stage)
end

-- 里程碑奖励领取标识
-- rType 1=军团 2=个人
function acJtzdyVoApi:checkLvRewardFlag(lv,rType)
    local bRet = 0 -- 0未领取 1已领取
    local data = self:getAcVo("rewardFlag")
    if data and data[lv] and data[lv][rType] then
        bRet = data[lv][rType]
    end
    return bRet
end

-- 里程碑奖励状态 0未达成 1可领取 2已领取
-- rType 1=军团 2=个人
function acJtzdyVoApi:checkLvRewardStatus(lv,rType,noCheck)
    if noCheck~=true and self:checkLvRewardFlag(lv,rType) == 1 then
        return 2
    end
    local cfg = self:getCfg("lvList")[self:getStage()][lv]
    local need = rType == 1 and cfg.score or cfg.pScore
    local cur = rType == 1 and self:getScoreA() or self:getScoreP()
    if self:getLevel() >= cfg.lv and cur >= need then
        return 1
    else
        return 0
    end

end

function acJtzdyVoApi:getTaskCellPic(taskData)
    local taskStatus = self:getTaskStatus(taskData)
    local taskCfg = self:getTaskCfg(taskData[2])
    local tmp = taskCfg.quality
    if taskStatus == 3 then
        tmp = 0
    end
    return "acJtzdy_task"..(1+taskData[1]).."Cell"..tmp..".png"
end

function acJtzdyVoApi:getTaskIconPic(taskData)
    local taskCfg = self:getTaskCfg(taskData[2])
    local taskStatus = self:getTaskStatus(taskData)
    if taskStatus == 3 then
        return "acJtzdy_taskStatus0.png"
    end
    if taskCfg.type == "sz" then
        return "acJtzdy_taskIcon_"..taskCfg.type.."_"..taskCfg.sValue..".png"
    elseif taskCfg.type == "cj3" then
        return "acJtzdy_taskIcon_"..taskCfg.type.."_"..taskCfg.rValue..".png"
    else
        return "acJtzdy_taskIcon_"..taskCfg.type..".png"
    end
end

function acJtzdyVoApi:getTaskOkTimes()
    return self:getAcVo("taskOkTimes") or 0
end

function acJtzdyVoApi:getSelfTaskCdTime()
    local times = self:getTaskOkTimes()
    local cfg = self:getCfg("singleRefreshCD")
    return cfg[times+1] or cfg[#cfg]
end

-- 是否有正在进行中的任务
function acJtzdyVoApi:checkHasTasking()
    local list = self:getTaskList()
    if list then
        for k,v in pairs(list) do
            if self:getTaskStatus(v) == 1 or self:getTaskStatus(v) == 2 then
                return true
            end
        end
    end
    return false
end

-- 是否有可以领奖的任务
function acJtzdyVoApi:checkHasTaskCanRewrad()
    local list = self:getTaskList()
    if list then
        for k,v in pairs(list) do
            if self:getTaskStatus(v) == 2 then
                return true
            end
        end
    end
    return false
end

-- 里程碑是否有可领取的奖励
function acJtzdyVoApi:checkHasLvCanReward()
    local list = self:getCfg("lvList")[self:getStage()]
    if list then
        for k,v in pairs(list) do
            if self:checkLvRewardStatus(v.lv, 1) == 1 then
                return true
            end
            if self:checkLvRewardStatus(v.lv, 2) == 1 then
                return true
            end
        end
    end
    return false
end

function acJtzdyVoApi:getStageDesc(stage)
    local cfg = self:getCfg("stageList")[stage]
    local str1, str2
    if cfg.upRank and cfg.upScore then
        str1 = getlocal("ac_jtzdy_stageupInfo",{cfg.upRank,cfg.upScore})
    end
    if stage == 5 then
        str2 = getlocal("ac_jtzdy_stagedownInfo2",{cfg.downScore})
    elseif stage > 1 then
        str2 = getlocal("ac_jtzdy_stagedownInfo1",{cfg.downRank,cfg.downScore})
    end
    local bRet = ""
    if str1 then
        bRet = str1
    end
    if str2 then
        if bRet == "" then
            bRet = str2
        else
            bRet = bRet.."\n"..str2
        end
    end
    return bRet
end

function acJtzdyVoApi:getBuyFreeTimes()
    local cfg = self:getCfg("buyGem")
    local num = 0
    for k,v in pairs(cfg) do
        if v<=0 then
            num = num + 1
        else
            do break end
        end
    end
    return num
end

function acJtzdyVoApi:getStagePredict(rank,stage,score)
    local cfg = self:getCfg("stageList")[stage]
    local allianceNum = self:getStageHasAllianceNum()
    local nextStage = stage
    local bRet = 2 -- 持平
    -- 上榜数量超过
    if allianceNum >= cfg.stageCorpsNums then
        if cfg.upRank and cfg.upScore then
            if rank <= cfg.upRank and score >= cfg.upScore then
                bRet = 1
                nextStage = stage + 1
            end
        end
        if bRet == 2 then -- 没上升，判断是否下降
            if cfg.downScore and score < cfg.downScore then
                bRet = 3
                nextStage = stage - 1
            end
            if cfg.downRank and rank > (allianceNum - cfg.downRank) then
                bRet = 3
                nextStage = stage - 1
            end
        end
    else
        if cfg.upRank and cfg.upScore then
            if rank <= cfg.upRank and score >= cfg.upScore then
                bRet = 1
                nextStage = stage + 1
            end
        end
    end
    return bRet, nextStage
end

function acJtzdyVoApi:getStageHasAllianceNum()
    return self:getAcVo("stageHasNum") or 0
end





