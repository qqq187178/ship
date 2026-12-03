-- 战舰清理 页签二：任务
acZjqlTab2=commonDialog:new()

function acZjqlTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    G_ap("public/acZzft/acZzftImages")
    nc.refreshTs = base.serverTime

    return nc
end

function acZjqlTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acZjqlTab2:initTableView()
    -- 时间、i
    local sy=G_SH-185
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = ""
    local vo=acZjqlVoApi:getAcVo()
	if vo then
		timeStr1=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
    G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..": "..timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5),childNum=1})
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 31, sy), 3, "ac_zjql_info", {childNum=1, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}, {}}})

    -- 任务
    local tvY = 10
    local tvH = G_SH-215-tvY
    
    self.allTaskList = acZjqlVoApi:getAllTaskInfo() -- 任务数据

    local cellHeight = 165
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, tvY), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, cellHeight, #self.allTaskList, {childNum = 3})
end

function acZjqlTab2:tvHandler(cell,idx,cellH)
    local allInfo=self.allTaskList[idx + 1]
    local cfg=allInfo.cfg
    local info=allInfo.info
    local taskStatus = acZjqlVoApi:getTaskAwardState(allInfo.tIndex) -- 0  可领奖  1  未完成   2  已领取
    local limit = cfg.lim -- 任务完成次数上限

    local maxNum=cfg.para1 -- 每次完成任务需要的进度
    local taskSch = info[1]
    local showNum = info[1] or 0 -- 当前进度
    local getRTime = info[2] or 0 -- 领奖次数
    local leftRTime = 0 -- 剩余可领奖次数
    local leftTaskTime
    if limit and limit > 0 then
        leftTaskTime = limit-getRTime
    end
    if taskStatus == 2 then
        showNum = maxNum
    elseif taskStatus == 0 then
        showNum = taskSch - (getRTime*maxNum)
        if limit and limit > 0 then
            leftRTime = math.min(leftTaskTime, math.floor(showNum/maxNum))
        else
            leftRTime = math.floor(showNum/maxNum)
        end
    else
        showNum = taskSch - (getRTime*maxNum)
    end

    local titleBgStr = "newUI_taskTitleBg.png"
    local taskBgStr = "bagItemBg2.png"
    local bgRect = CCRect(285, 100, 10, 5)

    if cfg.key == "gb" then
        titleBgStr = "ac_zzft_taskTitleBg.png"
        taskBgStr = "ac_zzft_taskBg.png"
        bgRect = CCRect(23, 15, 1, 1)
    end

    local backSprite = G_addScale9Sp(cell, ccp(G_SW/2, cellH), taskBgStr, bgRect, CCSizeMake(G_SW-20, cellH-5), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
    -- G_addSp(backSprite, ccp(G_getW(backSprite),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=1})
    local bkgW=G_getW(backSprite)
    local bkgH=G_getH(backSprite)
    local taskTitleBkg = G_addSp(backSprite, ccp(2, bkgH-3), titleBgStr, {anchorCcp=ccp(0, 1), childNum=2})

    local bkgW=backSprite:getContentSize().width
    local bkgH=backSprite:getContentSize().height
    
    local taskName=G_getTaskName(cfg.key,{showNum,maxNum})
    if cfg.key == "gb" then
        taskName=getlocal("activity_chunjiepansheng_gb_title_ver4",{showNum,maxNum})
    elseif cfg.key == "sz" then
        local quality = cfg.para2
        local shipType = cfg.para3
        local shipNameStr = shipType == 0 and getlocal("ac_rcxl1_taskLb1") or getlocal("ac_hllx_ship_name"..shipType)
        taskName=getlocal("activity_chunjiepansheng_sz_title", {maxNum, getlocal("alienArms_shipColor"..quality), shipNameStr, showNum})
    end
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(G_getW(backSprite)-20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    taskNameLb:setPosition(15, G_getH(taskTitleBkg)/2)
    taskNameLb:setAnchorPoint(ccp(0, 0.5))
    taskTitleBkg:addChild(taskNameLb)

    -- 生效船类型
    local effType = cfg.retyoe
    local rewardCfg = {zjql={}}
    local addNum = cfg.num
    rewardCfg.zjql["r"..effType] = addNum

    local award = FormatItem(rewardCfg, nil, true)

    if cfg.reward then
        local tempTb = FormatItem(cfg.reward, nil, true)
        for k, v in pairs(tempTb) do
            table.insert(award, v)
        end
    end

    for j = 1, #award do
        G_addItem(backSprite,self.layerNum,ccp(15 + (j - 1) * 105, 15),100,award[j],{anchorCcp=ccp(0, 0),isShowNum=true, childNum=1, touchNum=2})
    end

    local btnStr = getlocal("activity_heartOfIron_goto")
    if taskStatus == 0 then -- 可领取且未领取
        btnStr = getlocal("ac_redbagback_lb5", {leftRTime})
    elseif taskStatus == 2 then --已领取
        btnStr = getlocal("activity_hadReward")
    end

    local function listBtnCallback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if taskStatus == 1 then
            G_goToDialog(cfg.key, self.layerNum + 1, true)
        elseif taskStatus == 0 then
            local function refreshFunc()
                self:updateUI()
            end
            acZjqlVoApi:task(allInfo.tIndex, refreshFunc)
        end
    
    end
    local btnPosX = G_getW(backSprite) - 92
    local btnPosY = 55
    local btnPic1,btnDownPic1 = "newUI_btn5.png", "newUI_btn5.png"
    if taskStatus == 0 then
        btnPic1,btnDownPic1 = "newUI_btn6.png","newUI_btn6.png"
    end
    local btnItem = G_addBtn(backSprite, self.layerNum, ccp(btnPosX, btnPosY), btnStr, btnPic1,btnDownPic1, listBtnCallback, {anchorCcp=ccp(0.5, 0.5), touchNum=5, childNum=2})
    
    if taskStatus == 2 then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end
    -- 剩余完成次数
    if limit and limit > 0 then
        G_addWrapLb(btnItem, ccp(G_getW(btnItem)/2, G_getH(btnItem)+15), getlocal("activity_jjzz_lb5", {leftTaskTime, limit}), G_getLS(20,18), G_getW(btnItem)+20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=1})
    end
end

function acZjqlTab2:updateUI()
    local acVo = acZjqlVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if self ~= nil and self.tv ~= nil then
            self.allTaskList = acZjqlVoApi:getAllTaskInfo()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acZjqlTab2:tick()
    local acVo=activityVoApi:getActivityVo("zjql")
    if acVo == nil or activityVoApi:isStart(acVo) == false then
        do return end
    end

    -- 跨天刷新
    if G_isToday(acVo.c) == false then
        acZjqlVoApi:resetTask()
        self:updateUI()
    end
end

function acZjqlTab2:dispose()
    G_rp("public/acZzft/acZzftImages")

    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
