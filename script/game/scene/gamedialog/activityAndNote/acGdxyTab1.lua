-- 孤岛巡游 任务
acGdxyTab1=commonDialog:new()

function acGdxyTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acGdxyTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent


    self.refreshWt = G_getWeeTs(base.serverTime)

    -- 背景
    G_addSp_noPlist(self.bgLayer, "public/acGdxy/acGdxy_banner1.png", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 活动时间
    local fontSize = G_getLS(20, 16)
    local timeStr1, timeStr2 = acGdxyVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-170), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=4, fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, G_getPy(timeLabel1)-G_getH(timeLabel1)-3), timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=4})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-180), 2, "ac_gdxy_tab1Info_", {childNum=5, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}}})

    self:initTableView()

    return self.bgLayer
end

function acGdxyTab1:getPercentage()
    local cfg = acGdxyVoApi:getAcCfg()
    local schCfg = cfg.progList
    local stageNum = #schCfg
    local curScore = acGdxyVoApi:getCurScore()
    local minValue,maxValue = 0, schCfg[stageNum].n

    local function gerNexNum(i)
        if i < 1 then
            return 0
        end
        return schCfg[i].n
    end
     
    local function getPer()
        local pW=100/stageNum
        local per=0
        for i=1,stageNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if curScore>=curNum then
                per=per+pW
            else
                per=per+(curScore-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local percent = getPer()
    if curScore >= maxValue then
        percent = 1
    elseif curScore > minValue then
        percent = percent/100
    end
    return percent
end

function acGdxyTab1:refreshSpReward()
    if self.topNode and G_isNull(self.topNode) == false then
        self.topNode:removeFromParentAndCleanup(true)
        self.topNode = nil
    end
    local topNode = CCNode:create()
    topNode:setAnchorPoint(ccp(0.5, 0.5))
    topNode:setPosition(ccp(G_SW/2, G_SH/2))
    topNode:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(topNode, 4)

    self.topNode = topNode
    
    local cfg = acGdxyVoApi:getAcCfg()
    local curScore = acGdxyVoApi:getCurScore()
    local rIdx = #cfg.progList
    local status = acGdxyVoApi:getSchRewardStatus(rIdx) -- 0 进度不够 1 可领取 2 已领取
    local nodeCfg = cfg.progList[rIdx]
    local need = nodeCfg.n
    -- 大奖
    local iconW = 80
    local rd = FormatItem(nodeCfg.r)[1]
    local rBg = G_addSp(self.topNode, ccp(G_SW, G_SH-357), "ac_gdxy_rBg.png", {touchNum=5, layerNum=self.layerNum, anchorCcp=ccp(1,0), childNum=5})
    local icon = G_addItem(rBg, self.layerNum, ccp(G_getW(rBg)-50, 90), 80, rd, {anchorCcp=ccp(0.5, 0.5), touchNum=1, isShowNum=false, isNoBg=false, childNum=1})
    G_addLb(rBg, ccp(71, 33), need, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1})

    local function drawFun(p1, p2, tag)
        local function getCallback(fn, data)
            if G_checkCanRrefreshAfterRequest(self) == true then
                if refreshFunc then
                    refreshFunc()
                end
                self:updateUI()
            end
        end
        acGdxyVoApi:scoreReward(tag, getCallback)
    end
    local function showInfo()
        self:showInfo(getlocal("ac_gdxy_lb_unlock2"))
    end
    G_addScale9Sp(rBg, ccp(G_getPx(icon), G_getPy(icon)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), callFun = showInfo, childNum=2, opacity=0, layerNum = self.layerNum,touchNum=6})
    if need > curScore then -- 进度不够
    elseif status == 2 then -- 领过了
        local maskSp = G_addScale9Sp(rBg, ccp(G_getPx(icon), G_getPy(icon)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=3})
        G_addSp(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), "newUI_check1_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    else -- 可领取
        local btn = G_addScale9Sp(rBg, ccp(G_getPx(icon), G_getPy(icon)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), callFun = drawFun, childNum=2, opacity=0, tag = rIdx, layerNum = self.layerNum,touchNum=7})
        local effSp = G_addOneEff(rBg, ccp(G_getPx(icon), G_getPy(icon)), 9, "ac_gdxy_rEff", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), startIdx = 0, childNum=3})
        G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
    end
end

function acGdxyTab1:initTableView()
    local cfg = acGdxyVoApi:getAcCfg()
    self.selectedTabIndex = 1


    -- 积分值
    local proItem = FormatItem(cfg.pp)[1]
    local scoreBg = G_addSp(self.bgLayer, ccp(42, G_SH-275), "ac_gdxy_scoreBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
    local sp = G_addItem(scoreBg, self.layerNum, getCenterPoint(scoreBg), 60, proItem, {anchorCcp=ccp(0.5, 0.5), touchNum=3, isShowNum=false, childNum=1, isNoBg=true})
    local lbBg = G_addSp(scoreBg, ccp(G_getW(scoreBg)/2, -5), "ac_gdxy_lbBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=4})
    local curScore = acGdxyVoApi:getCurScore()
    self.pNumLb = G_addLb(lbBg, getCenterPoint(lbBg), curScore, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1})

    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(540, 125)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            -- 进度条
            local barX,barY = 270, 38
            local barScaleX = 1.0
            local barName1 = "ac_gdxy_barBg.png"
            local barName2 = "ac_gdxy_bar.png"
            AddProgramTimer(cell,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
            local bar = tolua.cast(cell:getChildByTag(11),"CCProgressTimer")
            local percent = self:getPercentage()
            bar:setPercentage(percent*100)
            self.proBar = bar

            self.barBkg = cell:getChildByTag(13)

            -- 进度奖励
            self.boxNodeTb = {}
            local schCfg = cfg.progList
            local stageNum = #schCfg
            for i=1, stageNum-1 do -- 充值进度
                self:refreshBoxNode(i)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved=true
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local hd1 = LuaEventHandler:createHandler(cb1)
    local hTv = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(440, 125),nil)
    hTv:setAnchorPoint(ccp(0,0))
    hTv:setPosition(85, G_SH-348)
    hTv:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.bgLayer:addChild(hTv,3)

    -- 页签按钮
    local tabNum = #cfg.taskList
    local tabTb = {}
    local lbTb = {}
    local btnY = G_SH - 383
    local tabBg = G_addSp(self.bgLayer, ccp(G_SW/2, btnY), "ac_gdxy_tabBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
    local function tabTouch(a, b, tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == self.selectedTabIndex then
        elseif acGdxyVoApi:checkTaskUnlock(tag) == false then
            G_showTipsDialog(getlocal("alien_tech_used_status_3"))
        else
            for i = 1, tabNum, 1 do
                if i == tag then
                    G_changeSprite(tabTb[i], "ac_gdxy_tabDown.png")
                    lbTb[i]:setColor(ccc3(255, 255,255))
                    self.selectedTabIndex = i
                else
                    G_changeSprite(tabTb[i], "ac_gdxy_tab.png")
                    lbTb[i]:setColor(ccc3(129,148,162))
                end
            end

            self:updateUI()
        end
    end
    
    for i = 1, tabNum, 1 do
        local btnPic = i==self.selectedTabIndex and "ac_gdxy_tabDown.png" or "ac_gdxy_tab.png"
        local btnSp = G_addSp(self.bgLayer, ccp(7+(i-1)*210, btnY), btnPic, {layerNum=self.layerNum, touchNum=6, callFun=tabTouch, tag=i, anchorCcp=ccp(0,0.5), childNum=4})
        local btnLb = G_addLb(btnSp, ccp(G_getW(btnSp)/2, G_getH(btnSp)/2 + 2), getlocal("activity_sevendays_dayCount", {i}), G_getLS(22, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1})
        btnLb:setColor(i==self.selectedTabIndex and ccc3(255,255,255) or ccc3(129,148,162))
        tabTb[i] = btnSp
        lbTb[i] = btnLb

        self["rp"..i] = G_addSp(btnSp, ccp(G_getW(btnSp) - 10, G_getH(btnSp) - 10), "newNumBg.png",{scale=1, noTouch=true})
        self["rp"..i]:setVisible(false)

        local isUnlock = acGdxyVoApi:checkTaskUnlock(i)
        if isUnlock == false then
            self["lockSp"..i] = G_addSp(btnSp, ccp(G_getW(btnSp)-30, G_getH(btnSp)/2), "newUI_lock2.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
        end
    end

    self:updateUI()
end

function acGdxyTab1:refreshBoxNode(i)
    if self.boxNodeTb[i] and G_isNull(self.boxNodeTb[i]) == false then
        self.boxNodeTb[i]:removeFromParentAndCleanup(true)
        self.boxNodeTb[i] = nil
    end
    local schCfg = acGdxyVoApi:getAcCfg("progList")
    local stageNum = #schCfg
    local curScore = acGdxyVoApi:getCurScore()
    
    local eachBoxInterval = G_getW(self.barBkg)/stageNum
    local nodeY = 7

    local nodeX = (i - 1) * eachBoxInterval + eachBoxInterval
    local nodeW = 50

    local tempNode = CCNode:create()
    tempNode:setAnchorPoint(ccp(0.5, 0.5))
    tempNode:setPosition(ccp(nodeX, nodeY))
    tempNode:setContentSize(CCSizeMake(nodeW, 1))

    local singleCfg = schCfg[i]
    local need = singleCfg.n
    -- 某个进度奖励的领取状态 
    local status = acGdxyVoApi:getSchRewardStatus(i) -- 0 进度不够 1 可领取 2 已领取
    -- 领进度奖励
    local function drawFun(p1, p2, tag)
        local function getCallback(fn, data)
            if G_checkCanRrefreshAfterRequest(self) == true then
                if refreshFunc then
                    refreshFunc()
                end
                self:updateUI()
            end
        end
        acGdxyVoApi:scoreReward(tag, getCallback)
    end
    
    local iconW = 50
    local r = FormatItem(singleCfg.r)[1]
    local showNum = true
    local noBg = false
    local touchNum = 3
    if r.type == "gdxy" and (r.key == "p4") then
        touchNum = 1
        showNum = false
        -- noBg = true
    end
    local icon = G_addItem(tempNode, self.layerNum, ccp(nodeW/2, 35), iconW, r, {anchorCcp=ccp(0.5, 0.5), touchNum=touchNum, isShowNum=showNum, isNoBg = noBg, childNum=3, showFdj=true})
    if r.type == "gdxy" and (r.key == "p4") then
        local function showInfo()
            self:showInfo(getlocal("ac_gdxy_lb_unlock1"))
        end
        G_addScale9Sp(tempNode, ccp(G_getPx(icon), G_getPy(icon)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), callFun = showInfo, childNum=2, opacity=0, layerNum = self.layerNum,touchNum=3})
    end
    if need > curScore then -- 进度不够

    elseif status == 2 then -- 领过了
        local maskSp = G_addScale9Sp(tempNode, ccp(G_getPx(icon), G_getPy(icon)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=3})
        G_addSp(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), "newUI_check1_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    else -- 可领取
        local btn = G_addScale9Sp(tempNode, ccp(G_getPx(icon), G_getPy(icon)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), callFun = drawFun, childNum=2, opacity=0, tag = i, layerNum = self.layerNum,touchNum=4})
        local effSp = G_addOneEff(tempNode, ccp(G_getPx(icon), G_getPy(icon)), 9, "ac_gdxy_rEff", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), startIdx = 0, childNum=4, scale=0.63})
        G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
    end

    -- 需要数量
    local numLb = G_addLb(tempNode, ccp(nodeW/2, G_getPy(icon)-55), need, 18, {anchorCcp=ccp(0.5,0.5), childNum = 6})
    -- numLb:setColor(need > curScore and ccc3(145, 142, 137) or ccc3(251, 231, 126))
    -- dot
    G_addSp(tempNode, ccp(nodeW/2, G_getPy(icon)-36), "ac_gdxy_node.png", {anchorCcp=ccp(0.5, 0.5)})

    self.proBar:addChild(tempNode, 2)
    self.boxNodeTb[i] = tempNode
end

function acGdxyTab1:showInfo(descStr)
    if self ~= nil and self.infoNode ~= nil then
        self.infoNode:stopAllActions()
		self.infoNode:removeFromParentAndCleanup(true)
		self.infoNode = nil
	end
    local cfg = acGdxyVoApi:getAcCfg()
    local newLayerNum = self.layerNum + 2

	self.infoNode = CCNode:create()
    self.infoNode:setAnchorPoint(ccp(0.5, 0.5))
	self.infoNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.infoNode:setContentSize(CCSizeMake(G_SW, G_SH))
	sceneGame:addChild(self.infoNode, newLayerNum)

    local function close()
        if self ~= nil and self.infoNode ~= nil then
            self.infoNode:stopAllActions()
            self.infoNode:removeFromParentAndCleanup(true)
            self.infoNode = nil
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(newLayerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(100)
    touchDialogBg:setPosition(ccp(0,0))
    touchDialogBg:setAnchorPoint(ccp(0,0))
    self.infoNode:addChild(touchDialogBg,1)

    local function touchFunc()
        
    end
    local infoBg = G_addSp(self.infoNode, ccp(400, G_SH-243), "ac_gdxy_InfoBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, callFun=touchFunc,layerNum=newLayerNum, touchNum=3})
    G_addWrapLb(infoBg, getCenterPoint(infoBg), descStr, G_getLS(18,16), G_getW(infoBg)-5, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})
end

function acGdxyTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        -- 进度条
        if self.proBar and G_isNull(self.proBar) == false then
            local bar = tolua.cast(self.proBar,"CCProgressTimer")
            local per = self:getPercentage()
            bar:setPercentage(per*100)
            local progressFromTo = CCProgressFromTo:create(0.5, bar:getPercentage(), per*100)
            local progressCallFunc = CCCallFunc:create(function()    
                -- 积分值
                local curScore = acGdxyVoApi:getCurScore()
                if self.pNumLb and G_isNull(self.pNumLb) == false then
                    self.pNumLb:setString(curScore)
                end
            end)
            bar:runAction(G_getActionSequence({progressFromTo, progressCallFunc}))

            -- 进度奖励
            local schCfg = acGdxyVoApi:getAcCfg("progList")
            local stageNum = #schCfg
            for ii=1, stageNum-1 do
                self:refreshBoxNode(ii)
            end

            self:refreshSpReward()
        end
        -- tv
        self.taskList = acGdxyVoApi:getAcTaskInfo(self.selectedTabIndex)
        if self.tv == nil then
            local function tvCallBack(...)
                return self:eventHandler(...)
            end
            local hd = LuaEventHandler:createHandler(tvCallBack)
            self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH - 410 - 20),nil)
            self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            self.tv:setPosition(ccp(0, 20))
            self.bgLayer:addChild(self.tv,5)
        else
            self.tv:reloadData()
        end
        
        self:refreshRedPoint()

    end
end


function acGdxyTab1:eventHandler(handler,fn,idx,cel)
    local cellHeight = 165
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.taskList)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local allInfo=self.taskList[idx + 1]
        local cfg=allInfo.tCfg
        local taskSchedule=allInfo.finishNum or 0
        
        local maxNum=cfg.p -- 每次完成任务需要的进度
        local curNum=math.min(maxNum, taskSchedule) -- 总进度

        local backSprite = G_addScale9Sp(cell, ccp(G_SW/2, cellHeight), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, cellHeight-5), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
        local bkgW=G_getW(backSprite)
        local bkgH=G_getH(backSprite)
        
        local taskTitleBkg = G_addSp(backSprite, ccp(2, bkgH-3), "newUI_titleBkg5.png", {anchorCcp=ccp(0, 1), childNum=2})
        local taskName=G_getTaskName(cfg.k,{curNum,maxNum})

        local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(20,18), CCSizeMake(600, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        taskNameLb:setPosition(15, G_getH(taskTitleBkg)/2)
        taskNameLb:setAnchorPoint(ccp(0, 0.5))
        taskTitleBkg:addChild(taskNameLb)

        local award = FormatItem(cfg.r, nil, true)
        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 100, true, self.layerNum)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(18 + (j - 1) * 105, 58))
            backSprite:addChild(icon)
            if award[j].k == "p" then
                G_showPropDetail2(award[j].key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
            end
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20/iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)
        end

        local taskStatus = acGdxyVoApi:getTaskStatus(self.selectedTabIndex, allInfo.tIndex) -- 0  可领奖  1  未完成   2  已领取
        local btnStr = getlocal("activity_heartOfIron_goto")
        if taskStatus == 0 then -- 可领取且未领取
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
            if taskStatus == 1 then
                G_goToDialog(cfg.k, self.layerNum + 1, true)
            elseif taskStatus == 0 then
                local function refreshFunc()
                    self:updateUI()
                end
                acGdxyVoApi:getTaskReward(self.selectedTabIndex ,allInfo.tIndex, refreshFunc)
            end
        
        end
        local btnPosX = 530
        local btnPosY = 55
        local btnItem
        local btnPic1,btnDownPic1 = "newUI_btn5.png", "newUI_btn5.png"
        local btnPic2,btnDownPic2 = "newUI_btn6.png","newUI_btn6.png"

        if taskStatus == 1 then
            btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
        else
            btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
        end
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(btnPosX, btnPosY))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
        backSprite:addChild(btnMenu, 2)
        
        local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(btnPosX, btnPosY)
        backSprite:addChild(btnLabel, 3)
        
        if taskStatus == 2 then
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acGdxyTab1:refreshRedPoint()
    local cfg = acGdxyVoApi:getAcCfg()
    for i = 1, #cfg.taskList, 1 do
        local taskData, hasR = acGdxyVoApi:getAcTaskInfo(i)
        if self["rp"..i] and G_isNull(self["rp"..i]) == false then
            local rp = tolua.cast(self["rp"..i], "CCSprite")
            rp:setVisible(hasR)
        end
    end
end

function acGdxyTab1:refreshTask()
end

function acGdxyTab1:tick()
    -- 处理跨天刷新
    local nowWT = G_getWeeTs(base.serverTime)
    if self.refreshWt ~= nowWT then
        local function refreshReward()
            -- 刷新领奖按钮
            -- self:refreshTask()
        end

        -- 页签上的锁
        local tabNum = #acGdxyVoApi:getAcCfg("taskList")
        for i = 1, tabNum, 1 do
            if acGdxyVoApi:checkTaskUnlock(i) and self["lockSp"..i] and G_isNull(self["lockSp"..i]) == false then
                self["lockSp"..i]:removeFromParentAndCleanup(true)
                self["lockSp"..i] = nil
            end
        end

        self.refreshWt = nowWT
    end
end

function acGdxyTab1:dispose()
    G_rj("public/acGdxy/acGdxy_banner1.png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end