-- 补给科技进化 任务
acBjkjjhTab2=commonDialog:new()

function acBjkjjhTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acBjkjjhTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acBjkjjhTab2:initTableView()
    -- banner
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/acBjkjjh/ac_bjjh_banner2.png", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 累充任务信息
    self:refreshChargeBar()
    -- 其他任务
    local tvY = 10
    local tvH = G_SH-380-tvY
    self.allTaskList = acBjkjjhVoApi:getAllTaskInfo() -- 任务数据

    local cellHeight = 155
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, tvY), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, cellHeight, #self.allTaskList, {childNum = 3})
end

function acBjkjjhTab2:tvHandler(cell,idx,cellH)
    local allInfo=self.allTaskList[idx + 1]
    local cfg=allInfo.cfg
    local info=allInfo.info
    
    local maxNum=cfg.value -- 每次完成任务需要的进度
    local curNum=math.min(maxNum, info[1]) -- 总进度

    local bkgPic="newUI_taskBg2.png" -- 奖励内容的背景
    if cfg.type == "ta1" then
        bkgPic="ac_kjjh_taskBg1.png"
    end

    local backSprite = G_addSp(cell, ccp(G_SW/2, cellH), bkgPic, {anchorCcp=ccp(0.5, 1), childNum=1})

    local bkgW=backSprite:getContentSize().width
    local bkgH=backSprite:getContentSize().height
    
    local taskName=G_getTaskName(cfg.type,{curNum,maxNum})
    if cfg.type == "ta1" then
        taskName=getlocal("ac_kjjh_lb_taskDesc_"..cfg.type, {curNum,maxNum})
    end
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(G_getW(backSprite)-20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    taskNameLb:setPosition(10, bkgH-5)
    taskNameLb:setAnchorPoint(ccp(0, 1))
    
    backSprite:addChild(taskNameLb)

    local award = FormatItem(cfg.r, nil, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(15 + (j - 1) * 90, 15))
        backSprite:addChild(icon)
        if award[j].type == "p" then
            G_showPropDetail2(award[j].key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local taskStatus = acBjkjjhVoApi:getTaskAwardState(allInfo.originIndex) -- 0 未完成 1 可领取但是没领取 2 完成了
    local btnStr = getlocal("activity_heartOfIron_goto")
    if taskStatus == 1 then -- 可领取且未领取
        btnStr = getlocal("daily_scene_get")
    elseif taskStatus == 2 then --已领取
        btnStr = getlocal("activity_hadReward")
    end

    if cfg.type == "ta1" and (taskStatus == 0 or taskStatus == 1) then
        G_addOneEff(backSprite, getCenterPoint(backSprite), 9, "ac_kjjh_taskBgEff", {startIdx=0,delay=0.1, childNum=3, anchorCcp=ccp(0.5, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}, scale=2.0})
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
            if cfg.type == "ta1" then
                if self.parent and self.parent.tabClick then
                    self.parent:tabClick(0)
                end
            else
                G_goToDialog(cfg.type, self.layerNum + 1, true)
            end
        elseif taskStatus == 1 then
            local function refreshFunc()
                self:updateUI()
            end
            acBjkjjhVoApi:getTaskReward(allInfo.originIndex, 0, refreshFunc)
        end
    
    end
    local btnPosX = 530
    local btnPosY = 45
    local btnItem
    local btnPic1,btnDownPic1 = "newUI_btn1.png", "newUI_btn1.png"
    local btnPic2,btnDownPic2 = "newUI_btn3.png","newUI_btn3.png"

    if taskStatus == 0 then
        btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
    else
        btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
    end
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(btnPosX, btnPosY))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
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

function acBjkjjhTab2:updateUI()
    local acVo = acBjkjjhVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if self ~= nil and self.tv ~= nil then
            self.allTaskList = acBjkjjhVoApi:getAllTaskInfo()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

-- 累计充值的进度条
function acBjkjjhTab2:refreshChargeBar()
    if self.barBg and tolua.cast(self.barBg, "LuaCCScale9Sprite") then
        self.barBg:removeFromParentAndCleanup(true)
        self.barBg = nil
    end
    local barBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH - 208), "ac_kjjh_proBkg.png", {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=4})
    self.barBg = barBg

    -- 标题
    local titleLb = G_addLb(barBg, ccp(20, G_getH(barBg)-5), getlocal("ac_kjjh_lb_chargeTitle"), G_getLS(20, 18), {anchorCcp=ccp(0, 1), childNum=1})

    -- 进度条
    local chargeCfg = acBjkjjhVoApi:getAcCfg("chargeList")
    local stageNum = #chargeCfg
    local rechargeValue = acBjkjjhVoApi:getTotalChargeValue()
    local minGems,maxGems = 0, chargeCfg[stageNum].value
    local chargeInfo = acBjkjjhVoApi:getChargeInfo()

    local function gerNexNum(i)
        if i < 1 then
            return 0
        end
        return chargeCfg[i].value
    end
     
    local function getPer()
        local pW=100/stageNum
        local per=0
        for i=1,stageNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if rechargeValue>=curNum then
                per=per+pW
            else
                per=per+(rechargeValue-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local percent = getPer()
    if rechargeValue >= maxGems then
        percent = 1
    elseif rechargeValue > minGems then
        percent = percent/100
    end
     
    local barX,barY = G_getW(barBg)/2, G_getH(barBg) - 98
    local barScaleX = 1.0
    local barName1 = "ac_kjjh_proBg.png"
    local barName2 = "ac_kjjh_pro.png"
    AddProgramTimer(barBg,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
    local rechargeBar = tolua.cast(barBg:getChildByTag(11),"CCProgressTimer")
    rechargeBar:setPercentage(percent*100)

    local barBkg = barBg:getChildByTag(13)
     
    local function showRewardFun(p1, p2, tag)
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {chargeCfg[tag].r}, getlocal("ac_jjhd_award"))
    end
    
    -- 领取充值进度奖励
    local function drawFun(p1, p2, tag)
        local function rechargeCallback(fn, data)
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshChargeBar()
            end
        end

        acBjkjjhVoApi:getTaskReward(tag, 1, rechargeCallback)
    end
    
    local eachBoxInterval = G_getW(barBkg)/stageNum
    for i=1, stageNum do -- 充值进度
        local singleCfg = chargeCfg[i]
        local need = singleCfg.value
        local bx = (i - 1) * eachBoxInterval + eachBoxInterval
        local boxY = G_getH(barBg)/2 - 13
     
        local boxPic="ac_kjjh_box.png"
        if chargeInfo[i] and chargeInfo[i][2] > 0 then
            boxPic="ac_kjjh_boxOpen.png" 
        end
     
        local btn = nil
        if need > rechargeValue or (chargeInfo[i] and chargeInfo[i][2] > 0) then
            btn = G_addSp(barBg, ccp(bx, boxY), boxPic, {anchorCcp=ccp(0.5, 0.5), callFun = showRewardFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum=5, scale=0.65})
        else
            btn = G_addSp(barBg, ccp(bx, boxY), boxPic, {anchorCcp=ccp(0.5, 0.5), callFun = drawFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum=5, scale=0.65})
            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	        lightSp:setAnchorPoint(ccp(0.5,0.5))
	        lightSp:setPosition(ccp(btn:getContentSize().width / 2,btn:getContentSize().height/2))
	        btn:addChild(lightSp, -2)
            lightSp:setScale(0.5)

            local lightSp2 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	        lightSp2:setAnchorPoint(ccp(0.5,0.5))
	        lightSp2:setPosition(ccp(btn:getContentSize().width / 2,btn:getContentSize().height/2))
	        btn:addChild(lightSp2, -1)
            lightSp2:setScale(0.5)
            local rotate = CCRotateBy:create(2, 360)
            lightSp2:runAction(CCRepeatForever:create(rotate))
        end
        -- 气泡
        if singleCfg.isBubble == 1 then
            local bubbleSp = G_addSp(btn, ccp(G_getW(btn)/2, G_getH(btn)+3), "ac_kjjh_bubble.png", {anchorCcp=ccp(0.5, 0), childNum=2, scale=1.5})
            local bubbleInfo = Split(singleCfg.Bubble, "_")
            local itemData = {}
            itemData[bubbleInfo[1]]={}
            itemData[bubbleInfo[1]][bubbleInfo[2]]=1
            local showR = FormatItem(itemData)[1]
            local icon = G_getItemIcon(showR, 40, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            -- local icon = G_getItemIcon(showR, 40, true, self.layerNum)
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(ccp(G_getW(bubbleSp)/2, G_getH(bubbleSp)/2+5))
            icon:setTouchPriority(-(self.layerNum-1)*20-6)
            bubbleSp:addChild(icon,1)

            if showR.type == "p" then
                G_showPropDetail2(showR.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 7)
            end
        end

        -- 需要数量
        G_addLb(barBg, ccp(bx, boxY - 30), need, 20, {fColor=fColor, anchorCcp=ccp(0.5,0.5), childNum = 6})
        if need > rechargeValue  then 
            -- btn:setColor(G_ColorGray)
        end
    end

    -- 当前充值进度
    G_addLb(barBg, ccp(G_getW(barBg)/2, 5), getlocal("ac_aiyf_lb2", {rechargeValue}), G_getLS(18,16), {fColor=ccc3(229, 139, 105), anchorCcp=ccp(0.5, 0), childNum = 1})

    do return end
    --充值按钮
    local function callBackRe()
        --去充值界面
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        G_closeAllCommonDialog()

        G_goToDialog("gb",self.layerNum+1,true)
    end
    if rechargeValue < maxGems then
        G_addBtn(barBg, self.layerNum, ccp(G_getW(barBg) - 10, 5), getlocal("recharge"), "newUI_btn2.png", "newUI_btn2.png", callBackRe, {anchorCcp=ccp(1, 0), tag=0, childNum=2, touchNum = 15})
    end

end

function acBjkjjhTab2:dispose()
    G_rj("public/acBjkjjh/ac_bjjh_banner2.png")
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
