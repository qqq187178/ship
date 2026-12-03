-- 平台战 声势比拼
platWarMomentumDialog = commonDialog:new()

function platWarMomentumDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acCpem.plist")
    spriteController:addTexture("public/acCpem.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    return nc
end

function platWarMomentumDialog:initTableView()
    
    self.panelLineBg:setVisible(false)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_momentum.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 83)
    self.bgLayer:addChild(jpgBgSp)
    
    self:refreshScheduler()
    
    local startPosY = G_VisibleSizeHeight - 83 - 225
    
    for k, v in pairs(platWarVoApi:getPlatWarCfg("platRankReward")) do
        
        local rankSp = CCSprite:createWithSpriteFrameName("top"..v.rank..".png")
        if rankSp then
            rankSp:setAnchorPoint(ccp(0.5, 0.5))
            rankSp:setPosition(90, startPosY)
            self.bgLayer:addChild(rankSp)
        end
        
        local posX = rankSp:getPositionX() + rankSp:getContentSize().width / 2 + G_getLS(20, 10)
        
        for kk, vv in pairs(v.attr) do
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..kk), G_getLS(20, 16), CCSizeMake(G_getLS(120, 100), 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            attNameLb:setAnchorPoint(ccp(0, 0.5))
            attNameLb:setPosition(posX, rankSp:getPositionY())
            attNameLb:setColor(G_subTitleColor)
            self.bgLayer:addChild(attNameLb)
            
            local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(kk, vv), G_getLS(20, 16))
            attValueLb:setAnchorPoint(ccp(0, 0.5))
            attValueLb:setPosition(attNameLb:getPositionX() + attNameLb:getContentSize().width / 2 + 5, attNameLb:getPositionY())
            self.bgLayer:addChild(attValueLb)
            
            posX = attValueLb:getPositionX() + attValueLb:getContentSize().width + G_getLS(20, 10)
        end
        
        startPosY = startPosY - 50
    end
    
    local taskHeaderBg = CCSprite:createWithSpriteFrameName("platWar_headerBg.png")
    taskHeaderBg:setAnchorPoint(ccp(0.5, 1))
    taskHeaderBg:setPosition(G_VisibleSizeWidth / 2, jpgBgSp:getPositionY() - jpgBgSp:getContentSize().height)
    self.bgLayer:addChild(taskHeaderBg)
    
    self.taskHeaderLb = GetTTFLabelWrap(" ", G_getLS(22, 18), CCSizeMake(350, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.taskHeaderLb:setAnchorPoint(ccp(0.5, 0.5))
    self.taskHeaderLb:setPosition(taskHeaderBg:getContentSize().width / 2, taskHeaderBg:getContentSize().height / 2)
    taskHeaderBg:addChild(self.taskHeaderLb)
    
    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {"\n", getlocal("platWar_momentumInfo3"), "\n", getlocal("platWar_momentumInfo2"), "\n", getlocal("platWar_momentumInfo1"), "\n"}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, G_t5)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local infoItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfo, 11, nil, nil)
    infoItem:setPosition(taskHeaderBg:getContentSize().width - 40, taskHeaderBg:getContentSize().height / 2)
    infoItem:setScale(0.85)
    
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(0, 0)
    infoBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    taskHeaderBg:addChild(infoBtn)
    
    if platWarVoApi:checkIsTMatch() == true then
        local blackBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function ()end)
        blackBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, taskHeaderBg:getPositionY() - taskHeaderBg:getContentSize().height))
        blackBgSp:setAnchorPoint(ccp(0, 0))
        blackBgSp:setPosition(0, 0)
        blackBgSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.bgLayer:addChild(blackBgSp)
        
        local startPosY = blackBgSp:getContentSize().height - 75
        
        for k, v in pairs(platWarVoApi:getPlatListByMomentum()) do
            
            local rankSp = CCSprite:createWithSpriteFrameName("top"..k..".png")
            rankSp:setAnchorPoint(ccp(0, 1))
            rankSp:setPosition(blackBgSp:getContentSize().width / 2 - 150, startPosY)
            blackBgSp:addChild(rankSp)
            
            local rankCellBg = CCSprite:createWithSpriteFrameName("platWar_topCell"..k..".png")
            rankCellBg:setAnchorPoint(ccp(0, 0.5))
            rankCellBg:setPosition(rankSp:getPositionX() + rankSp:getContentSize().width + 10, rankSp:getPositionY() - rankSp:getContentSize().height / 2)
            blackBgSp:addChild(rankCellBg)
            
            local platNameLb = GetTTFLabelWrap(platWarVoApi:getPlatNameStr(v), 24, CCSizeMake(rankCellBg:getContentSize().width - 20, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            platNameLb:setAnchorPoint(ccp(0.5, 0.5))
            platNameLb:setPosition(rankCellBg:getContentSize().width / 2, rankCellBg:getContentSize().height / 2)
            rankCellBg:addChild(platNameLb)

            startPosY = startPosY - 115
        end
        
    else
        self.cellWidth = G_VisibleSizeWidth - 40
        self.cellHeight = 170
        self.dataList = platWarVoApi:getMomentumTaskList()
        self.tvNum = SizeOfTable(self.dataList)
        
        local function callBack3(...)
            return self:eventHandler3(...)
        end
        local hd3 = LuaEventHandler:createHandler(callBack3)
        local tvHeight = taskHeaderBg:getPositionY() - taskHeaderBg:getContentSize().height - 105
        self.tv = LuaCCTableView:createWithEventHandler(hd3, CCSizeMake(self.cellWidth, tvHeight), nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.tv:setPosition(ccp(20, 100))
        self.bgLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(50)
        
        local bottomDescLb = GetTTFLabelWrap(getlocal("platWar_momentumBottomDesc"), G_getLS(22, 18), CCSizeMake(G_VisibleSizeWidth - 60, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        bottomDescLb:setAnchorPoint(ccp(0.5, 0.5))
        bottomDescLb:setPosition(G_VisibleSizeWidth / 2, 40)
        bottomDescLb:setColor(G_weakWarningColor)
        self.bgLayer:addChild(bottomDescLb)
    end
end

function platWarMomentumDialog:tick()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if self.taskHeaderLb then
        local endStr = getlocal("platWar_momentumEnd")
        local time = platWarVoApi:getMomentumEndTime() - base.serverTime
        if time > 0 then
            endStr = getlocal("platWar_momentumLeftTime", {GetTimeStr(time)})
        end
        self.taskHeaderLb:setString(endStr)
    end
end

function platWarMomentumDialog:refreshScheduler()
    
    if self.progressBg then
        self.progressBg:removeFromParentAndCleanup(true)
        self.progressBg = nil
    end
    
    self.progressBg = LuaCCScale9Sprite:createWithSpriteFrameName("warDirect_skillContentBg.png", CCRect(163, 49, 2, 2), function()end)
    self.progressBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 100, 162))
    self.progressBg:setAnchorPoint(ccp(0.5, 1))
    self.progressBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 100)
    self.progressBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer:addChild(self.progressBg)
    
    local myDonateLb = GetTTFLabelWrap(getlocal("platWar_myDonate", {FormatNumber(platWarVoApi:getMyDonateMomentum())}), G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    myDonateLb:setAnchorPoint(ccp(0.5, 0.5))
    myDonateLb:setPosition(self.progressBg:getContentSize().width / 2, -5)
    self.progressBg:addChild(myDonateLb)
    
    local titleLb = GetTTFLabelWrap(getlocal("platWar_momentum"), G_getLS(20, 16), CCSizeMake(165, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.progressBg:getContentSize().width / 2, self.progressBg:getContentSize().height - 15)
    self.progressBg:addChild(titleLb)
    
    local startPosY = self.progressBg:getContentSize().height - 55
    
    for k, v in pairs(platWarVoApi:getServerList()) do
        
        local platNameLb = GetTTFLabelWrap(v[2], G_getLS(20, 16), CCSizeMake(90, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentCenter)
        platNameLb:setAnchorPoint(ccp(0, 0.5))
        platNameLb:setPosition(15, startPosY)
        self.progressBg:addChild(platNameLb)
        
        local platTimer = AddProgramTimer(self.progressBg, ccp(platNameLb:getPositionX() + platNameLb:getContentSize().width + 165, platNameLb:getPositionY()), 11, 12, " ", "platWar_bar1_bg.png", "platWar_bar1.png", 13, 1, 1, nil, 18, 2)
        platTimer:setPercentage((platWarVoApi:getMomentumData(v[1]) / platWarVoApi:getMomentumMaxValue()) * 100)
        
        local platMomentumLb = GetTTFLabelWrap(FormatNumber(platWarVoApi:getMomentumData(v[1])), G_getLS(20, 16), CCSizeMake(80, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        platMomentumLb:setAnchorPoint(ccp(0, 0.5))
        platMomentumLb:setPosition(platTimer:getPositionX() + platTimer:getContentSize().width / 2 + 20, platTimer:getPositionY())
        self.progressBg:addChild(platMomentumLb)
        
        startPosY = startPosY - platNameLb:getContentSize().height / 2 - 25
        
    end
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function platWarMomentumDialog:eventHandler3(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellData = self.dataList[idx + 1]
        
        local taskCfg = platWarVoApi:getMomentumTaskCfg(cellData.group, cellData.index)
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png", CCRect(25, 25, 5, 5), function()end)
        backSprie:setContentSize(CCSizeMake(self.cellWidth - 4, self.cellHeight - 8))
        backSprie:setAnchorPoint(ccp(0.5, 0.5))
        backSprie:setPosition(self.cellWidth / 2, self.cellHeight / 2)
        cell:addChild(backSprie)
        
        local taskNameStr = G_getTaskName(taskCfg.type, {tonumber(platWarVoApi:getMomentumTaskNow(cellData.group, cellData.index)), tonumber(taskCfg.value)})
        local taskNameLb = GetTTFLabelWrap(taskNameStr, G_getLS(20, 16), CCSizeMake(backSprie:getContentSize().width - 50, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        taskNameLb:setAnchorPoint(ccp(0, 1))
        taskNameLb:setPosition(20, backSprie:getContentSize().height - 10)
        backSprie:addChild(taskNameLb)
        
        local rewardTb = FormatItem(taskCfg.reward)
        for k, v in pairs(rewardTb) do
            local function checkTvScroll()
                if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            local iconSp = G_getItemIcon(v, 100, true, self.layerNum + 1, checkTvScroll, nil, nil, nil, nil, true, 100, 20, true, true)
            iconSp:setPosition(taskNameLb:getPositionX() - 10 + 125 / 2 + (k - 1) * 125, (taskNameLb:getPositionY() - taskNameLb:getContentSize().height - 10) / 2)
            iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            backSprie:addChild(iconSp)
        end
        
        local function operateHandler()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if platWarVoApi:checkMomentumTaskRewardComplete(cellData.group, cellData.index) == true then
                do return end
            elseif platWarVoApi:getMomentumTaskRewardNum(cellData.group, cellData.index) > 0 then
                -- 领奖
                local function operateCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        if G_checkCanRrefreshAfterRequest(self) then
                            platWarVoApi:initWarInfoData(sData)
                            platWarVoApi:initMomentumData(sData.data.platWar_momentum)
                            
                            if sData.data.reward then
                                local rewardTmp = FormatItem(sData.data.reward)
                                for k, v in pairs(rewardTmp) do
                                    G_addPlayerAward(v.type, v.key, v.id, tonumber(v.num), false, true)
                                end
                                G_showRewardTip(rewardTmp, true)
                            end
                            
                            self:refreshScheduler()
                            
                            local recordPoint = self.tv:getRecordPoint()
                            self.tv:reloadData()
                            self.tv:recoverToRecordPoint(recordPoint)
                            
                            eventDispatcher:dispatchEvent("platWar.momentum.refresh")
                        end
                    end
                end
                socketHelper:platWarMomentumReward(operateCallBack, cellData.group, cellData.index)
            else
                G_closeAllCommonDialog()
                -- 前往
                G_goToDialog(taskCfg.type, 3)
            end
        end
        
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnEnabled = true
        local btnPic = {"ac_common_btn15.png", "ac_common_btn16.png"}
        if platWarVoApi:checkMomentumTaskRewardComplete(cellData.group, cellData.index) == true then
            btnStr = getlocal("backstage30005")
            btnEnabled = false
        else
            local num = platWarVoApi:getMomentumTaskRewardNum(cellData.group, cellData.index)
            if num > 0 then
                btnStr = getlocal("ac_redbagback_lb5", {num})
                btnPic = {"platWar_greenBtn1.png", "platWar_greenBtn2.png"}
            end
        end
        
        local operateItem = GetButtonItem(btnPic[1], btnPic[2], btnPic[2], operateHandler, nil, btnStr, G_getLS(20, 16))
        operateItem:setAnchorPoint(ccp(1, 0.5))
        operateItem:setPosition(backSprie:getContentSize().width - 20, backSprie:getContentSize().height / 3)
        operateItem:setEnabled(btnEnabled)
        
        local operatorBtn = CCMenu:createWithItem(operateItem)
        operatorBtn:setPosition(0, 0)
        operatorBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        backSprie:addChild(operatorBtn)
        
        -- 显示剩余领取次数
        local leftNumLb = GetTTFLabelWrap(getlocal("platWar_leftNum", {taskCfg.limit - platWarVoApi:getMomentumTaskRewardGetNum(cellData.group, cellData.index), taskCfg.limit}), G_getLS(20, 16), CCSizeMake(120, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
        leftNumLb:setAnchorPoint(ccp(0.5, 0))
        leftNumLb:setPosition(operateItem:getPositionX() - operateItem:getContentSize().width / 2, operateItem:getPositionY() + operateItem:getContentSize().height / 2 + 10)
        backSprie:addChild(leftNumLb)
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    elseif fn == "ccScrollEnable" then
    end
end

function platWarMomentumDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function platWarMomentumDialog:dispose()
    eventDispatcher:removeEventListener("platWar.momentum.refresh", self.refreshListener)
    
    G_displayAllCommonDialog()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    
    spriteController:removeTexture("public/platWar/platWar_momentum.jpg")
    
    spriteController:removePlist("public/acCpem.plist")
    spriteController:removeTexture("public/acCpem.png")
end
