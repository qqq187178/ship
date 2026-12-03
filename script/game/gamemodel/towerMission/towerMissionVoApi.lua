-- 爬塔关卡 (前期吸量修改)
require "luascript/script/config/gameconfig/towerMissionCfg"
require "luascript/script/game/gamemodel/chapterTask/chapterTaskVo"
require "luascript/script/game/gamemodel/chapterTask/chapterTaskVoApi"
towerMissionVoApi=
{   
    oceanReward = nil, -- 章节宝箱奖励领取标识
    chapterSchedule = nil, -- 章节内关卡通过个数
    taskSchedule = nil, -- 任务进度及领奖标识
}

-- 清理数据
function towerMissionVoApi:clear()
    self.oceanReward = nil
    self.chapterSchedule = nil
    self.taskSchedule = nil
end

function towerMissionVoApi:initData(sData)
    if sData and sData.data and sData.data.towerMission then
        local data = sData.data.towerMission

        if data.oceanr then
            self.oceanReward = data.oceanr
        end

        if data.info then
            self.chapterSchedule = data.info or {}
            if self.chapterSchedule[1] == nil then
                self.chapterSchedule[1] = 0
            end
        end

        if data.taskinfo then
            self:initTaskData(data.taskinfo)
        end
    end
end

-- 请求初始化数据
function towerMissionVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:initData(sData)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:towerMissionRefresh(requestCallBack)
end

-- 关卡完成
function towerMissionVoApi:requestFinish(callBack,eid,chapterId,stageId)
    if self:getStageStatus(chapterId, stageId) == 2 then -- 已通关的不再给后端发请求
        if callBack then
            callBack(true)
        end
    else
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self:initData(sData)
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:towerMissionFinish(requestCallBack,eid)
    end
end

-- 章节奖励
function towerMissionVoApi:requestChapterBoxReward(callBack,o,idx)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:initData(sData)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:towerMissionBoxReward(requestCallBack,o,idx)
end

function towerMissionVoApi:showMainDialog(layerNum)
    -- if playerVoApi:getPlayerLevel()<boatRaceCfg.main.level then
    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{boatRaceCfg.main.level}),30)
    --     do return end
    -- end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/towerMission/towerMissionDialog"
        local td=towerMissionDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("towerMission_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    towerMissionVoApi:requestInitData(showDialog)
end

function towerMissionVoApi:showStageDialog(layerNum, chapterId, parent)
    -- if playerVoApi:getPlayerLevel()<boatRaceCfg.main.level then
    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{boatRaceCfg.main.level}),30)
    --     do return end
    -- end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/towerMission/towerMissionStageDialog"
        local td=towerMissionStageDialog:new(chapterId, parent)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,self:getChapterName(chapterId),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

function towerMissionVoApi:showBattleDialog(layerNum,chapterId,stageId,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/towerMission/towerMissionBattleDialog"
        local td=towerMissionBattleDialog:new()
        local params = {layerNum=layerNum,chapter=chapterId,stage=stageId,parent=parent}
        local dialog=td:init(params)
        sceneGame:addChild(dialog,layerNum)
    end
    local status = self:getStageStatus(chapterId, stageId)
    if status > 0 then
        showDialog()
    else
        if status == 0 then
            self:showTaskLimitSmallDialog(layerNum,parent,self:getStageIdByChapter(chapterId,stageId,true))
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("towerMission_passPreStage"),28)
        end
    end
end

-- 结算小面板
function towerMissionVoApi:showResultSmallDialog(layerNum,parent,resultData)
    require "luascript/script/game/scene/gamedialog/towerMission/towerMissionResultSD"
    local td=towerMissionResultSD:new()
    td:init(layerNum,parent,resultData)
end

-- 任务限制小面板
function towerMissionVoApi:showTaskLimitSmallDialog(layerNum,parent,eid)
    require "luascript/script/game/scene/gamedialog/towerMission/towerMissionTaskLimitSD"
    local td=towerMissionTaskLimitSD:new()
    td:init(layerNum,parent,self:getStageDeblockTid(eid))
end

function towerMissionVoApi:getConfig(key)
    return towerMissionCfg[key]
end

function towerMissionVoApi:getMissionCfg(id, key)
    local cfg = self:getConfig("mergeNum")
    if key and cfg[id] then
        return cfg[id][key]
    else
        return cfg[id]
    end
end

function towerMissionVoApi:getNpcCfg(id)
    local cfg = self:getConfig("npc")
    return cfg[id]
end

function towerMissionVoApi:getStageIdByChapter(chapter, index, needKey)
    if needKey then
        return "e"..(chapter * 100 + index)
    else
        return chapter * 100 + index
    end
end

function towerMissionVoApi:getMissionCfgByChapter(chapter, index, key)
    return self:getMissionCfg(self:getStageIdByChapter(chapter, index, true), key)
end

function towerMissionVoApi:getColumnCfg(id)
    return self:getMissionCfg(id, "column")
end

function towerMissionVoApi:getMaxChapterNum()
    return self:getConfig("maxTower")
end

function towerMissionVoApi:getMaxStageNum()
    return 20
end

-- 一层最多几个格子位
function towerMissionVoApi:getMaxCellNum()
    return 3
end

function towerMissionVoApi:getHeroInitNum(id)
    return self:getMissionCfg(id, "user")
end

function towerMissionVoApi:checkIsNpc(key)
    local firstChar = string.sub(key, 1, 1)
    return G_checkIsSameString(firstChar, "a")
end

function towerMissionVoApi:checkIsPropBuff(key)
    local firstChar = string.sub(key, 1, 1)
    return G_checkIsSameString(firstChar, "i")
end

function towerMissionVoApi:getPropPic(key)
    return "towerMission_buff_"..key..".png"
end

-- 检测章节是否通关
function towerMissionVoApi:checkChapterPass(chapterId)
    if self.chapterSchedule and self.chapterSchedule[chapterId] and self.chapterSchedule[chapterId] >= self:getMaxStageNum() then
        return true
    else
        return false
    end
end

-- 章节状态 0=未解锁 1=解锁
function towerMissionVoApi:getChapterStatus(chapterId)
    if self.chapterSchedule and self.chapterSchedule[chapterId] then
        return 1
    else
        if chapterId == 1 then -- 第一章默认解锁
            return 1
        end
        if chapterId > 1 and self:checkChapterPass(chapterId - 1) then 
            return 1
        end
        return 0
    end
end

function towerMissionVoApi:getMaxUnlockChapterId()
    local bRet = 0
    if self.chapterSchedule == nil then
        do return bRet end
    end
    local max = self:getMaxChapterNum()
    for cid = 1, max, 1 do
        if self:getChapterStatus(cid) == 1 then
            bRet = cid
        else
            do break end
        end
    end
    return bRet
end

function towerMissionVoApi:getChapterStageOkNum(chapterId)
    local bRet = 0
    if self.chapterSchedule and self.chapterSchedule[chapterId] then
        bRet = self.chapterSchedule[chapterId]
    end
    return bRet
end

function towerMissionVoApi:getChapterStageBoxNeed(chapterId,boxId)
    local cfg = self:getChapterCfg(chapterId)
    local need = 20
    if cfg and cfg.point then
        need = cfg.point[boxId]
    end
    return need
end

function towerMissionVoApi:checkChapterStageBoxGet(chapterId,boxId)
    if self.oceanReward and self.oceanReward["o"..chapterId] and self.oceanReward["o"..chapterId][boxId] == 1 then
        return true
    else
        return false
    end
end

function towerMissionVoApi:getChapterName(chapterId)
    return getlocal("towerMission_chapterName"..chapterId)
end

function towerMissionVoApi:getChapterCfg(chapterId)
    return self:getConfig("oceanR")["o"..chapterId]
end

function towerMissionVoApi:getChapterBoxReward(chapterId, boxId)
    local cfg = self:getChapterCfg(chapterId)
    local tb = FormatItem(cfg["r"..boxId])
    return tb
end

function towerMissionVoApi:addChapterScheduleContent(parent, parentSelf, layerNum, posX, posY, yDiff)

    local stageOkNumLb = GetTTFLabelWrap(getlocal("towerMission_stageOkNum",{self:getChapterStageOkNum(parentSelf.chapterId)}),G_t4,CCSizeMake(G_VisibleSizeWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stageOkNumLb:setAnchorPoint(ccp(0.5,1))
    stageOkNumLb:setPosition(posX, posY)
    parent:addChild(stageOkNumLb)

    local okScheduleBar = AddProgramTimer(parent,ccp(stageOkNumLb:getPositionX(),stageOkNumLb:getPositionY()-stageOkNumLb:getContentSize().height-yDiff),11,12,nil,"towerMission_bar_bg.png","towerMission_bar.png",13,1,1)
    
    G_addLb(parent, ccp(okScheduleBar:getPositionX() - okScheduleBar:getContentSize().width/2, okScheduleBar:getPositionY() - okScheduleBar:getContentSize().height/2 - 35), 0, 24, {anchorCcp=ccp(0.5,0.5)})
    G_addLb(parent, ccp(okScheduleBar:getPositionX(), okScheduleBar:getPositionY() - okScheduleBar:getContentSize().height/2 - 35), 10, 24, {anchorCcp=ccp(0.5,0.5)})
    G_addLb(parent, ccp(okScheduleBar:getPositionX() + okScheduleBar:getContentSize().width/2, okScheduleBar:getPositionY() - okScheduleBar:getContentSize().height/2 - 35), 20, 24, {anchorCcp=ccp(0.5,0.5)})

    local function clickBoxHandler(p1, p2, p3)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tag = p3 - 1000
        local rewardTb = towerMissionVoApi:getChapterBoxReward(parentSelf.chapterId, tag)
        local function getRewardFunc()
            if self:getChapterRewardBoxStatus(parentSelf.chapterId,tag) == 1 then
                local function getCallBack()
                    G_showRewardTip(rewardTb,true,nil,nil,nil,self.bgLayer)
                    if parentSelf and parentSelf.refreshBottomContent then
                        parentSelf:refreshBottomContent()
                    end
                end
                self:requestChapterBoxReward(getCallBack,parentSelf.chapterId,tag)
            end
        end

        local boxStatus = self:getChapterRewardBoxStatus(parentSelf.chapterId,tag)
        local btnTb = {}
        btnTb.handler = getRewardFunc
        btnTb.name =  getlocal("daily_scene_get")
        if boxStatus == 0 then
            btnTb.name =  getlocal("confirm")
        elseif boxStatus == 2 then
            btnTb.name =  getlocal("activity_hadReward")
            btnTb.click = false
        end
        G_showRewardSmallDialog(layerNum + 1, rewardTb, {btnTb}, getlocal("towerMission_chapterBoxReward"))--, nil, nil, 420, {})
    end

    for k = 1, 2 do
        local stageNumRewardBox = LuaCCSprite:createWithSpriteFrameName("towerMission_box"..k.."_"..self:getChapterRewardBoxStatus(parentSelf.chapterId,k)..".png", clickBoxHandler)
        stageNumRewardBox:setPosition(okScheduleBar:getPositionX() + (k-1)*okScheduleBar:getContentSize().width/2, okScheduleBar:getPositionY())
        stageNumRewardBox:setTag(1000 + k)
        stageNumRewardBox:setTouchPriority(-(layerNum-1)*20-6)
        parent:addChild(stageNumRewardBox, 3)
    end

    return stageOkNumLb, okScheduleBar
end

function towerMissionVoApi:getChapterRewardBoxStatus(chapterId,boxIdx)
    local status = 0
    if self:getChapterStageOkNum(chapterId) >= self:getChapterStageBoxNeed(chapterId,boxIdx) then
        status = 1
    end
    if self:checkChapterStageBoxGet(chapterId,boxIdx) == true then
        status = 2
    end
    return status
end

-- 小关卡状态 0=未解锁 1=解锁 2=通关
function towerMissionVoApi:getStageStatus(chapterId, stageId)
    local chapterOkNum = self:getChapterStageOkNum(chapterId)
    if stageId <= chapterOkNum then --通关
        return 2
    elseif stageId == (chapterOkNum + 1) then
        local eid = self:getStageIdByChapter(chapterId, stageId, true)
        if self:checkStageIsDeblock(eid) == true then -- 卡任务限制了
            return 0
        else
            return 1
        end
    else
        return -1
    end
end

function towerMissionVoApi:getStagePic(chapterId, stageId)
    local eid = self:getStageIdByChapter(chapterId, stageId, true)
    local picNameId = self:getMissionCfg(eid, "pic")
    if picNameId > 100 then -- 大于5是宝箱
        local boxPicId = 1
        if self:getStageStatus(chapterId, stageId) == 2 then
            boxPicId = 2
        end
        return "towerMission_box"..(picNameId-98).."_"..boxPicId..".png"
    else
        return "towerMission_ship"..picNameId..".png"
    end
end

function towerMissionVoApi:getStageFlagPic(chapterId, stageId)
    local stageStatus = self:getStageStatus(chapterId, stageId)
    if stageStatus < 0 then
        stageStatus = 0
    end
    return "towerMission_stageStatus"..stageStatus..".png"
end

function towerMissionVoApi:getStageReward(eid)
    local rewardCfg = self:getMissionCfg(eid, "r")
    local bRet = FormatItem(rewardCfg)
    return bRet
end

-- 初始化任务进度vo
function towerMissionVoApi:initTaskData(taskData)
    self.taskSchedule = {}
    for tid, v in pairs(taskData) do
        self.taskSchedule[tid] = {}
        for idx, vv in pairs(v) do
            local taskVo = chapterTaskVo:new()
            taskVo:initWithData(vv)
            table.insert(self.taskSchedule[tid], taskVo)
        end
    end
end

-- 获取任务进度vo
function towerMissionVoApi:getTaskVo(tid, idx)
    if self.taskSchedule and self.taskSchedule[tid] and self.taskSchedule[tid][idx] then
        return self.taskSchedule[tid][idx]
    end
end

function towerMissionVoApi:getTaskCfg(tid, idx)
    if idx then
        return self:getConfig("task")[tid][idx]
    else
        return self:getConfig("task")[tid]
    end
end

function towerMissionVoApi:getTaskSchedule(tid, idx)
    local taskCfg = self:getTaskCfg(tid, idx)
    local taskVo = self:getTaskVo(tid, idx)
    return taskVo:getProgress(), chapterTaskVoApi:getTaskMaxProgressByCfg(taskCfg)
end

function towerMissionVoApi:getTaskNameStr(tid, idx)
    local taskCfg = self:getTaskCfg(tid, idx)
    local taskVo = self:getTaskVo(tid, idx)
    return chapterTaskVoApi:getChapterTaskNameStr(taskCfg, taskVo, true)
end

function towerMissionVoApi:getStageDeblockTid(eid)
    local cfg = self:getMissionCfg(eid,"deblock")
    if cfg then
        return cfg[1]
    end
end

-- 该关卡是否卡任务限制
function towerMissionVoApi:checkStageIsDeblock(eid)
    local tid = self:getStageDeblockTid(eid)
    if tid then
        local cfg = self:getTaskCfg(tid)
        for idx, v in pairs(cfg) do
            local curNum, taskNum = self:getTaskSchedule(tid, idx)
            if curNum < taskNum then
                return true
            end
        end
        return false
    else
        return false
    end
end

function towerMissionVoApi:checkOpen()
    return G_checkSwitchOpen("towerMission")
end

function towerMissionVoApi:getLineStatus(chapterId, stageId)
    if self:getStageStatus(chapterId, stageId - 1) == 2 then
        return 1
    else
        return 0
    end
end


