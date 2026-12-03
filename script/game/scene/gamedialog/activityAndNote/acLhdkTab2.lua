-- 联合对抗 任务
acLhdkTab2=commonDialog:new()

function acLhdkTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acLhdkTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acLhdkTab2:initTableView()
    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH - 270), {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=4, layerNum=self.layerNum, opacity=180})
    
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, G_SH-90), 8, "ac_lhdk_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {acLhdkVoApi:getAcCfg("helpReward")}, {}, {}, {}, {}, {acLhdkVoApi:getAcCfg("dailyLimit")}}})
    -- 进度条下面的背景图
    G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-130), "ac_lhdk_distriBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    -- 累计进球数量进度条
    self:refreshScoreBar()
    -- 每日任务
    local dailyTaskTitleBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-270), "ac_lhdk_battleTimeBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    local titleLb = G_addLb(dailyTaskTitleBg, getCenterPoint(dailyTaskTitleBg), getlocal("ac_flzb_lb2"), 20, {anchorCcp=ccp(0.5,0.5), childNum = 1})

    local tvY = 400
    local tvH = G_SH-320-tvY
    self.allTaskList = acLhdkVoApi:getAllTaskInfo() -- 任务数据

    local cellHeight = 125
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, tvY), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, cellHeight, #self.allTaskList, {childNum = 3, touchNum=8})

    -- 对阵奖励展示部分
    local rTitleBg = G_addSp(self.bgLayer, ccp(G_SW/2, 345), "ac_lhdk_battleTimeBg.png", {anchorCcp=ccp(0.5, 0), childNum=1})
    G_addWrapLb(rTitleBg, getCenterPoint(rTitleBg), getlocal("ac_lhdk_lbRewardTitle"), G_getLS(20,16), G_getW(rTitleBg)-20, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})
    self:addRewardShow()
end

function acLhdkTab2:tvHandler(cell,idx,cellH)
    local allInfo=self.allTaskList[idx + 1]
    local cfg=allInfo.cfg
    local info=allInfo.info
    local sIndex=allInfo.sIndex
    
    local maxNum=cfg.value -- 每次完成任务需要的进度
    local curNum=math.min(maxNum, info[1]) -- 总进度

    local taskBgStr = "newUI_bkg9.png"
    local bgRect = CCRect(14, 14, 1, 1)

    local backSprite = G_addScale9Sp(cell, ccp(G_SW/2, cellH), taskBgStr, bgRect, CCSizeMake(G_SW-20, cellH-5), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=5, layerNum=self.layerNum, opacity=180})
    -- G_addSp(backSprite, ccp(G_getW(backSprite),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=1})
    local bkgW=G_getW(backSprite)
    local bkgH=G_getH(backSprite)
    
    local bkgW=backSprite:getContentSize().width
    local bkgH=backSprite:getContentSize().height
    
    local taskName=G_getTaskName(cfg.type,{curNum,maxNum})
    if cfg.type == "dk2" or cfg.type == "dk3" or cfg.type == "dk4" or cfg.type == "dk5" then
        taskName=getlocal("ac_lhdk_lbTaskName_"..cfg.type,{curNum,maxNum})
    end
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(G_getW(backSprite)-30, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    taskNameLb:setPosition(20, G_getH(backSprite)-10)
    taskNameLb:setAnchorPoint(ccp(0, 1))
    backSprite:addChild(taskNameLb)

    local award = FormatItem(cfg.r, nil, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 60, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(20 + (j - 1) * 80, 15))
        backSprite:addChild(icon)
        if award[j].type == "p" then
            G_showPropDetail2(award[j].key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 7)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local taskStatus = acLhdkVoApi:getTaskAwardState(allInfo.originIndex) -- 0 未完成 1 可领取但是没领取 2 完成了
    local btnStr = getlocal("activity_heartOfIron_goto")
    if taskStatus == 1 then -- 可领取且未领取
        btnStr = getlocal("daily_scene_get")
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
        if taskStatus == 0 then

            if (cfg.type == "dk2" or cfg.type == "dk3" or cfg.type == "dk4" or cfg.type == "dk5") and self.parent then
                self.parent:tabClick(0)
            else
                G_goToDialog(cfg.type, self.layerNum + 1, true)
            end
        elseif taskStatus == 1 then
            local function refreshFunc()
                self:updateUI()
            end
            acLhdkVoApi:getTReward(refreshFunc, 1, sIndex)
        end
    end
    local btnPosX = G_getW(backSprite) - 95
    local btnPosY = 55
    local btnItem
    local btnPic1,btnDownPic1 = "newUI_btn5.png", "newUI_btn5.png"
    local btnPic2,btnDownPic2 = "newUI_btn6.png","newUI_btn6.png"

    if taskStatus == 0 then
        btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
    else
        btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
    end
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(btnPosX, btnPosY))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6);
    backSprite:addChild(btnMenu, 1)
    
    local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(btnPosX, btnPosY)
    backSprite:addChild(btnLabel, 2)
    
    if taskStatus == 2 then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end
end

-- 顶上的进度条
function acLhdkTab2:refreshScoreBar()
    if self.barBg and tolua.cast(self.barBg, "LuaCCScale9Sprite") then
        self.barBg:removeFromParentAndCleanup(true)
        self.barBg = nil
    end
    local barBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 130), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 245), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, touchNum=4, opacity=0})
    self.barBg = barBg

    -- 标题
    local shotNumTotal = acLhdkVoApi:getTotalShotNum() -- 累计进球数
    local titleLb = G_addWrapLb(barBg, ccp(G_getW(barBg)/2, G_getH(barBg)-5), getlocal("ac_lhdk_lbShotNum", {shotNumTotal}), G_getLS(20,16), G_getW(barBg)-20, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center"})

    -- 进度条
    local taskAllCfg = acLhdkVoApi:getAcCfg("sTaskList")
    local stageNum = #taskAllCfg
    local minNum,maxNum = 0, taskAllCfg[stageNum].value
    local taskAllInfo = acLhdkVoApi:getTotalTaskData()

    local function gerNexNum(i)
        if i < 1 then
            return 0
        end
        return taskAllCfg[i].value
    end
     
    local function getPer()
        local pW=100/stageNum
        local per=0
        for i=1,stageNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if shotNumTotal>=curNum then
                per=per+pW
            else
                per=per+(shotNumTotal-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local percent = getPer()
    if shotNumTotal >= maxNum then
        percent = 1
    elseif shotNumTotal > minNum then
        percent = percent/100
    end

    local barW = 590
    local barX,barY = G_getW(barBg)/2, G_getH(barBg)-103

    local barBkg = G_addScale9Sp(barBg, ccp(barX, barY), "ac_lhdk_process2.png", CCRect(15,7,1,1), CCSizeMake(barW,14), {anchorCcp=ccp(0.5, 0.5), chilNum=1, opacity=255})
    local barSp = CCSprite:createWithSpriteFrameName("ac_lhdk_process1.png")
    barSp:setAnchorPoint(ccp(0,0.5))
    barSp:setScaleX(percent*barW/G_getW(barSp))
    barSp:setPosition(0, G_getH(barBkg)/2)
    barBkg:addChild(barSp, 0)

    local selfGoalNum = acLhdkVoApi:getSelfTotalShotNum()

    local function showRewardFun(p1, p2, tag)
        local botDesc = getlocal("ac_lhdk_lbTipsDesc", {math.min(taskAllCfg[tag].pLimit, selfGoalNum), taskAllCfg[tag].pLimit})
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {taskAllCfg[tag].r}, getlocal("ac_lhdk_lbRewardTitle1", {taskAllCfg[tag].value}), nil, nil, nil, "ac_lhdkSD_bkg.png", CCRect(270, 70, 1, 1), "ac_lhdkSD_closeBtn.png", "ac_lhdk_darkBg.png", ccc3(34, 43, 61), botDesc)
    end
    
    -- 领取进度奖励
    local function drawFun(p1, p2, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local selfGoal = acLhdkVoApi:getSelfTotalShotNum() -- 个人进球次数的限制
        if selfGoal < taskAllCfg[tag].pLimit then
            G_showTipsDialog(getlocal("ac_lhdk_lbRLimit", {taskAllCfg[tag].pLimit}))
            do return end
        end

        local function refreshFunc(fn, data)
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                self:refreshScoreBar()
            end
        end

        acLhdkVoApi:getTReward(refreshFunc, 2, taskAllCfg[tag].index)
    end
    
    local eachBoxInterval = G_getW(barBkg)/stageNum
    for i=1, stageNum do -- 关键进度节点
        local singleCfg = taskAllCfg[i]
        local need = singleCfg.value
        local bx = (i - 1) * eachBoxInterval + eachBoxInterval - 40
        local boxY = G_getH(barBkg)/2 + 37
        local taskInfo = taskAllInfo and taskAllInfo[i] or {0, 0}
     
        local boxPic="ac_lhdk_box1.png"
        if taskInfo[2] > 0 then
            boxPic="ac_lhdk_box2.png" 
        end
     
        local btn = nil
        if need > taskInfo[1] or (taskInfo[2] > 0) or selfGoalNum < taskAllCfg[i].pLimit then
            btn = G_addSp(barBkg, ccp(bx, boxY), boxPic, {anchorCcp=ccp(0.5, 0.5), callFun = showRewardFun, childNum=1, tag = i, layerNum = self.layerNum,touchNum=5})
        else
            btn = G_addSp(barBkg, ccp(bx, boxY), boxPic, {anchorCcp=ccp(0.5, 0.5), callFun = drawFun, childNum=1, tag = i, layerNum = self.layerNum,touchNum=5})
            
            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	        lightSp:setAnchorPoint(ccp(0.5,0.5))
	        lightSp:setPosition(ccp(btn:getContentSize().width / 2,btn:getContentSize().height/2))
	        btn:addChild(lightSp, -2)
            lightSp:setScale(0.3)

            local lightSp2 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	        lightSp2:setAnchorPoint(ccp(0.5,0.5))
	        lightSp2:setPosition(ccp(btn:getContentSize().width / 2,btn:getContentSize().height/2))
	        btn:addChild(lightSp2, -1)
            lightSp2:setScale(0.3)
            local rotate = CCRotateBy:create(2, 360)
            lightSp2:runAction(CCRepeatForever:create(rotate))
        end

        -- 需要数量
        G_addLb(barBkg, ccp(bx, G_getH(barBkg)/2 - 22), need, 20, {anchorCcp=ccp(0.5,0.5), childNum = 1})
        if need > taskInfo[1] then 
            -- btn:setColor(G_ColorGray)
        end
    end
end

function acLhdkTab2:addRewardShow()
    local iconW = 80
    local iconInterval = 15
    local rY = 20 + iconW/2

    local botBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 345), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, touchNum=5, opacity=0})

    -- 胜利奖励
    local winBg = G_addSp(botBg, ccp(G_getW(botBg)/2, 187), "ac_lhdk_winBg.png", {anchorCcp=ccp(0.5, 0), childNum=1})
    local winTitle = G_addLb(winBg, ccp(G_getW(winBg)/2, G_getH(winBg) - 10), getlocal("ac_lhdk_lbWinReward"), G_getLS(20, 18), {anchorCcp=ccp(0.5,1), childNum = 1})
    local winRCfg = acLhdkVoApi:getAcCfg("winReward")
    local winReward = FormatItem(winRCfg, nil, true)
    local rX_win = (G_getW(winBg) - iconW*(#winReward) - iconInterval*(#winReward-1))/2
    for k, v in pairs(winReward) do
        local icon, iconScale = G_getItemIcon(v, iconW, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(rX_win + (k - 1) * (iconW+iconInterval), 15))
        winBg:addChild(icon)
        if v.type == "p" then
            G_showPropDetail2(v.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 7)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(v.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end
    -- 连胜奖励
    local function showAllWinR()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local titleStr = getlocal("ac_lhdk_lbWinAll")
        local rCfgData = acLhdkVoApi:getAcCfg("extraRewardList")
        local botDesc = getlocal("ac_lhdk_lbWinAllDesc")
        acLhdkVoApi:showRewardSD(self.layerNum+1, rCfgData, titleStr, 540, 570, botDesc, "ac_lhdkSD_bkg.png", CCRect(270, 70, 1, 1), 145, "ac_lhdkSD_closeBtn.png", 545)
    end
    local redSp = G_addSp(winBg, ccp(G_getW(winBg), G_getH(winBg)-10), "ac_lhdk_allWinBg.png", {anchorCcp=ccp(1, 1), childNum=2, layerNum=self.layerNum, touchNum=6, callFun=showAllWinR})
    G_addWrapLb(redSp, ccp(G_getW(redSp)-10, G_getH(redSp)/2), getlocal("ac_lhdk_lbWinAll"), G_getLS(20,16), G_getW(redSp)-20, {anchorCcp=ccp(1, 0.5), childNum=1, lbType="right"})
    -- 失败奖励
    local loseBg = G_addSp(botBg, ccp(G_getW(botBg)/2, 30), "ac_lhdk_loseBg.png", {anchorCcp=ccp(0.5, 0), childNum=1})
    local loseTitle = G_addLb(loseBg, ccp(G_getW(loseBg)/2, G_getH(loseBg) - 10), getlocal("ac_lhdk_lbLoseReward"), G_getLS(20, 18), {anchorCcp=ccp(0.5,1), childNum = 1})
    local loseRCfg = acLhdkVoApi:getAcCfg("failReward")
    local loseReward = FormatItem(loseRCfg, nil, true)
    local rX_lose = (G_getW(loseBg) - iconW*(#loseReward) - iconInterval*(#loseReward-1))/2
    for k, v in pairs(loseReward) do
        local icon, iconScale = G_getItemIcon(v, iconW, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(rX_lose + (k - 1) * (iconW+iconInterval), 15))
        loseBg:addChild(icon)
        if v.type == "p" then
            G_showPropDetail2(v.key,icon, nil, nil, self.layerNum, nil, -326, nil, - - 7)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(v.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end
end

function acLhdkTab2:updateUI()
    local acVo = acLhdkVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if self ~= nil and self.tv ~= nil then
            self.allTaskList = acLhdkVoApi:getAllTaskInfo()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)

            self:refreshScoreBar()
        end
    end
end

function acLhdkTab2:dispose()
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
