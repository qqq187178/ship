-- 军团宴会 制作料理 tab1
acAllianceDinnerTab1=commonDialog:new()

function acAllianceDinnerTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acAllianceDinnerTab1:dispose()
    G_rj("public/acAllianceDinner/ac_ADinner_bkg1.jpg")
    self.dishSpTb = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acAllianceDinnerTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.dishSpTb={}

    self:initTableView()
    
    return self.bgLayer
end

function acAllianceDinnerTab1:initTableView()
    -- 背景图
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acAllianceDinner/ac_ADinner_bkg1.jpg", ccp(G_SW/2, G_SH-75), {anchorCcp=ccp(0.5, 1), childNum=1})
    self.contentBkg = contentBkg
    -- 活动时间、i、活动描述
    self:addInfoAndTimeLb()

    local btnY = G_SH-370
    local btnX = G_SW-50

    -- 每日料理任务
    local function showDailyTaskList()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function closeCallFunc()
            -- self:refreshRedPoint_task()
        end

        acAllianceDinnerVoApi:showDailyTaskSD(self.layerNum+1, closeCallFunc)
    end
    local btnTask = G_addBtn(self.bgLayer, self.layerNum, ccp(btnX, btnY), "", "ac_ADinner_donateTaskEnter.png", "ac_ADinner_donateTaskEnter.png", showDailyTaskList, {anchorCcp=ccp(0.5, 0.5), childNum=4, touchNum=4})
    self.redPointTask = G_addSp(btnTask, ccp(G_getW(btnTask), G_getH(btnTask)), "newNumBg.png", {anchorCcp=ccp(1, 1), scale=1})
    self:refreshRedPoint_task()

    -- 赠送记录
    local function showGiveOrReceiveLog()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        acAllianceDinnerVoApi:showLogSD(self.layerNum+1)
    end
    local btnRecord =  G_addBtn(self.bgLayer, self.layerNum, ccp(G_is5x(btnX, btnX - 80), G_is5x(btnY - G_getH(btnTask)/2 - 10, btnY) ), "", "adj_icon_record.png", "adj_icon_record.png", showGiveOrReceiveLog, {anchorCcp=ccp(0.5, G_is5x(1, 0.5)), childNum=4, touchNum=4})
end

function acAllianceDinnerTab1:addInfoAndTimeLb()
    local descBgW = G_SW-10
    local descBgH = 180
    local topDescBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 145), "ac_ADinner_descBg.png", CCRect(7, 160, 1, 1), CCSizeMake(descBgW, descBgH), {anchorCcp=ccp(0.5, 1), childNum=2})
    
    local fontSize = G_getLS(20, 18)
    local timeStr1 = acAllianceDinnerVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(topDescBg, ccp(descBgW/2, descBgH-35), getlocal("activity_timeLabel").."\n"..timeStr1, fontSize, descBgW - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 1})
    
    G_addInfoBtn(topDescBg, self.layerNum, ccp(descBgW - 25, timeLabel1:getPositionY()), 8, "ac_ADinner_tab1_info", {childNum=2, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {}, {}, {}, {acAllianceDinnerVoApi:getAcCfg("sendLimit")}, {acAllianceDinnerVoApi:getAcCfg("getLimit")}}})
    local descLbTv = G_addLabelView(topDescBg, self.layerNum, ccp(10, 5), CCSizeMake(descBgW-20, 100), getlocal("activity_ADinner_tab1_desc"), {fontsize=fontSize, touchNum=4, verticalTextAlignment=kCCVerticalTextAlignmentTop})
end

-- 刷新捐献任务红点
function acAllianceDinnerTab1:refreshRedPoint_task()
    if self.redPointTask and tolua.cast(self.redPointTask, "LuaCCSprite") then
        if acAllianceDinnerVoApi:canReward_donateTask() == true then
            self.redPointTask:setVisible(true)
        else
            self.redPointTask:setVisible(false)
        end
    end
end

-- 刷新晚宴制作进度
function acAllianceDinnerTab1:refreshDinnerSchedule()
    if self.scheduleBg and tolua.cast(self.scheduleBg, "LuaCCScale9Sprite") then
        self.scheduleBg:removeFromParentAndCleanup(true)
        self.scheduleBg = nil
    end
    self.scheduleBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=3, opacity=0})
    -- 四种菜
    local dishPosTb = {
        ccp(200, G_SH-G_is5x(600, 470)),
        ccp(495, G_SH-G_is5x(572, 462)),
        ccp(167, G_SH-G_is5x(805, 675)),
        ccp(470, G_SH-G_is5x(815, 685))
    }
    local lbPosTb = {
        ccp(200, G_SH-G_is5x(600, 490)),
        ccp(495, G_SH-G_is5x(600, 490)),
        ccp(167, G_SH-G_is5x(805, 675)),
        ccp(470, G_SH-G_is5x(805, 675))
    }
    local function dishTouch(object, name, tag)
        local dishIndex = tag-100
        local function closeCallBack()
            self:updateUI()
        end
        local fid = "f"..dishIndex
        acAllianceDinnerVoApi:showFoodDonateDialog(fid, self.layerNum+1, closeCallBack)
    end

    local foodsCfg = acAllianceDinnerVoApi:getDishCfg()
    local dishNum = 4
    for k=1, 4, 1 do
        local fID = "f"..k
        -- 菜的数量
        local dishCfgData = foodsCfg[fID].prop
        local formatData = FormatItem(dishCfgData)[1]
        local dishCount = acAllianceDinnerVoApi:getDoneFoodCount(fID)

        local dishPic = acAllianceDinnerVoApi:getFoodPic(fID)
        local dishSp = G_addSp(self.scheduleBg, dishPosTb[k], dishPic, {anchorCcp=ccp(0.5,0.5), scale=1, childNum=1, layerNum=self.layerNum, touchNum=3, callFun=dishTouch, tag=100+k})
        -- 可制作的状态显示
        local dishNeedInfo, canMake = acAllianceDinnerVoApi:getDishNeedCfg(fID, true)
        local maxDishNum, getLimit = acAllianceDinnerVoApi:getMaxDonateNum(fID)
        if dishCount > 0 and getLimit == false then -- 可捐赠（有料理并且捐献任务未完成）
            local lbBg = G_addSp(self.scheduleBg, lbPosTb[k], "ac_ADinner_canMakeBg.png", {anchorCcp=ccp(0.5,0.5), scale=1, childNum=2})
            G_addLb(lbBg, getCenterPoint(lbBg), getlocal("activity_ADinner_lb_canDonate"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorGreenNew})
        elseif canMake == true then -- 可制作
            local lbBg = G_addSp(self.scheduleBg, lbPosTb[k], "ac_ADinner_canMakeBg.png", {anchorCcp=ccp(0.5,0.5), scale=1, childNum=2})
            G_addLb(lbBg, getCenterPoint(lbBg), getlocal("activity_ADinner_lb_canMake"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(243, 209, 92)})
        end

        local numLb = G_addLb(dishSp, ccp(G_getW(dishSp)/2, 0), "x"..dishCount, G_getLS(20,18), {anchorCcp=ccp(0.5, 0)})
    end

    -- 筹备进度
    local lbX = 20
    local scheduleValue = acAllianceDinnerVoApi:getDinnerSchedule()
    local maxSchedule = acAllianceDinnerVoApi:getAcCfg("maxProgress")
    local proBg = G_addSp(self.scheduleBg, ccp(0, 0), "ac_ADinner_botBg.png", {anchorCcp=ccp(0,0), childNum=1})
    
    -- 军团总进度
    local schStr = getlocal("activity_ADinner_lb_prepareSchedule", {math.min(scheduleValue, maxSchedule), maxSchedule})
    local schDescLb = G_addWrapLb(proBg, ccp(10, G_getH(proBg)-10), schStr, G_getLS(20,18), G_getW(proBg) - 20, {anchorCcp=ccp(0, 1), lbType="left", childNum = 1})
    -- 个人进度
    local selfScheduleValue = acAllianceDinnerVoApi:getSelfDonateSchedule()
    local selfScheduleLb = G_addLb(proBg, ccp(schDescLb:getPositionX(), schDescLb:getPositionY() - G_getH(schDescLb) - 5), getlocal("activity_ADinner_lb_personalSchedule", {selfScheduleValue}), G_getLS(20,18), {anchorCcp=ccp(0, 1)})

    -- 进度条
    local proY=selfScheduleLb:getPositionY() - G_getH(selfScheduleLb) - 20
    local proX = G_getW(proBg)/2
    -- 宝箱
    local proList = acAllianceDinnerVoApi:getAcCfg("progressList")
    local stageNum = #proList

	local curValue= math.min(scheduleValue, maxSchedule)
    local function gerNexNum(i)
        if i<1 then
            return 0
        end
        return proList[i].progress
    end

    local function getPer()
        local pW=100/stageNum
        local per=0
        for i=1,stageNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if curValue>=curNum then
                per=per+pW
            else
                per=per+(curValue-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local per = getPer()
    -- 进度条
    local loadingBg = CCSprite:createWithSpriteFrameName("ac_ADinner_barBg.png");
    loadingBg:setAnchorPoint(ccp(0.5, 0.5));

    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_ADinner_bar.png"));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0.5,0.5));
    loadingProgress:setPercentage(per);


    loadingBg:setPosition(proX, proY);
    loadingProgress:setPosition(proX, proY);
    proBg:addChild(loadingBg, 2);
    proBg:addChild(loadingProgress, 3)

    -- 三个进度节点
    local tagY = G_getH(loadingBg)/2
    for i = 1, stageNum, 1 do
        local tagX = G_getW(loadingBg)/stageNum * i - 10
        local tagPic = "ac_aDinner_achieveTag1.png"
        local fontColor = G_ColorWhite
        if scheduleValue >= proList[i].progress then -- 已经达成的进度标识
            tagPic = "ac_aDinner_achieveTag.png"
            -- fontColor = ccc3(254, 246, 206)
        end
        local stagePointSp = G_addSp(loadingProgress, ccp(tagX, tagY), tagPic, {anchorCcp=ccp(0.5, 0.5), childNum=1})
        local addChallengeLb = G_addLb(loadingBg, ccp(tagX, tagY - 55), G_LV()..proList[i].lv.."\n"..proList[i].progress, 18, {anchorCcp=ccp(0.5, 0.5), fColor=fontColor})
    end
end

function acAllianceDinnerTab1:tick()
    local acVo = acAllianceDinnerVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        self:refreshRedPoint_task()
    end
end

function acAllianceDinnerTab1:updateUI()
    local acVo = acAllianceDinnerVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
        else
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                -- 刷新制作进度
                self:refreshDinnerSchedule()
            end
        end
    end
end