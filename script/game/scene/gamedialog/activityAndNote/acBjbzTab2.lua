acBjbzTab2 = commonDialog:new()

function acBjbzTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.todayIdx = 1
    
    return nc
end

function acBjbzTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acBjbzTab2:initTableView()
    local acVo = acBjbzVoApi:getAcVo()
    
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160 - 10))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    backSprite:setScaleX((G_VisibleSizeWidth - 40) / backSprite:getContentSize().width)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acBjbzVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt - 24 * 3600)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195 - 10))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_bjbz_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275 - 10))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_bjbz_tab2_notice4"), " ", getlocal("activity_bjbz_tab2_notice3", {}), " ", getlocal("activity_bjbz_tab2_notice2"), " ", getlocal("activity_bjbz_tab2_notice1"), " "}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 173 - 20 - 10))
    self.bgLayer:addChild(menuDesc, 1)
    
    local ssize = G_getLS(18, 16)
    ------------------------------------------------------------------------
    local midLeftBg = LuaCCScale9Sprite:createWithSpriteFrameName("acBjbz_mid_bg.png", CCRect(7, 8, 55, 55), function()end)
    midLeftBg:setContentSize(CCSizeMake(290, 129))
    midLeftBg:setAnchorPoint(ccp(0, 1))
    midLeftBg:setPosition(ccp(20, G_VisibleSizeHeight - 270 - 25 - 5))
    self.bgLayer:addChild(midLeftBg)
    
    local leftDescLb = GetTTFLabelWrap(getlocal("activity_bjbz_tab2_send_pw"), ssize, CCSizeMake(200, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    leftDescLb:setAnchorPoint(ccp(0.5, 0.5))
    leftDescLb:setPosition(ccp(173, G_VisibleSizeHeight - 340 - 25 - 5))
    self.bgLayer:addChild(leftDescLb)
    self.leftDescLb = leftDescLb
    
    ------------------------------------------------------------------------
    local midRightBg = LuaCCScale9Sprite:createWithSpriteFrameName("acBjbz_mid_bg.png", CCRect(7, 8, 55, 55), function()end)
    midRightBg:setContentSize(CCSizeMake(290, 129))
    midRightBg:setAnchorPoint(ccp(1, 1))
    midRightBg:setPosition(ccp(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 270 - 25 - 5))
    self.bgLayer:addChild(midRightBg)
    
    local signUpLb = GetTTFLabel(getlocal("activity_bjbz_tab2_pw_num", {}), ssize)
    signUpLb:setAnchorPoint(ccp(0.5, 0.5))
    signUpLb:setPosition(ccp(G_VisibleSizeWidth - 173, G_VisibleSizeHeight - 300 - 25 - 5))
    self.bgLayer:addChild(signUpLb)
    self.signUpLb = signUpLb
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)
        if #acVo.ticket < 1 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_bjbz_no_history"), 30)
            do return end
        end
        
        local td = passwordDialog:new()
        td:init(self.layerNum + 1)
    end
    local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", btnCallback, nil, getlocal("alliance_list_check_info"), G_t8, 6)
    btnItem:setScaleX(140 / btnItem:getContentSize().width)
    btnItem:setScaleY(60 / btnItem:getContentSize().height)
    self.signBtn = btnItem
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth - 173, G_VisibleSizeHeight - 350 - 25 - 5))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
    ------------------------------------------------------------------------
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 400 - 20 - 40), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    -----------------------------------------------------
    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 400 - 20 - 40))
    maskBkg:setAnchorPoint(ccp(0, 0))
    maskBkg:setPosition(ccp(9999, 40))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg, 20)
    maskBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 15)
    maskBkg:setIsSallow(true)
    self.maskBkg = maskBkg
    
    local maskLb = GetTTFLabelWrap(getlocal("activity_bjbz_over"), G_getLS(30,22), CCSizeMake(560, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(maskBkg:getContentSize().width * 0.5, maskBkg:getContentSize().height * 0.5))
    maskBkg:addChild(maskLb)
    
    self:updateUI()
end

function acBjbzTab2:eventHandler(handler, fn, idx, cel)
    local acVo = acBjbzVoApi:getAcVo()
    self.cellHeight = 146
    if fn == "numberOfCellsInTableView" then
        return #acVo.taskList
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, 128))
        backSprie:setPosition(ccp(0, 128 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        backSprie:setOpacity(0)
        
        local cfg = acVo.taskList[idx + 1]
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.cellHeight - 5))
        itemBg:setPosition(0, 0)
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)
        
        local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
        titleBg:setPosition(0, self.cellHeight - 5)
        titleBg:setAnchorPoint(ccp(0, 1))
        backSprie:addChild(titleBg)
        
        local strDesc = getlocal("activity_fqdzz_list_"..cfg.type, {acVo.gems, cfg.num})
        if(cfg.type=="gs" and acVo.gold >= cfg.num)then
            strDesc = getlocal("activity_fqdzz_list_"..cfg.type, {cfg.num, cfg.num})
        elseif(cfg.type=="gs")then
            strDesc = getlocal("activity_fqdzz_list_"..cfg.type, {0, cfg.num})
        end
        local descLb = GetTTFLabelWrap(strDesc, G_t4, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        descLb:setPosition(20, 140 - 26 + 10)
        descLb:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb)
        -- descLb:setColor(ccc3(101, 227, 254))
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(cfg.r)
        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 65, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(15 + (j - 1) * 70, 50))
            backSprie:addChild(icon)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 18 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 0)
            icon:addChild(numLabel, 1)
        end
        
        local btnStr, btnType
        local isGet = acVo.task[idx + 1]
        btnType = 1 --1前往 2可领取 3已领取
        btnStr = getlocal("activity_heartOfIron_goto")
        if(isGet == 1)then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
            btnType = 2
        elseif(isGet == 2)then --已领取
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType == 1)then
                G_closeAllCommonDialog()
                G_goToDialog("gb", self.layerNum + 1, true)
            elseif(btnType == 2)then
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    print_r(sData, "bjbz_reward")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.bjbz)
                        FormatItem2(sData.data.bjbz.r, true, true)
                        acBjbzVoApi:daDian(idx + 1)
                        self:updateUI()
                    end
                end
                socketHelper:bjbz_reward(idx + 1, getRewardCallback)
            end
        end
        local btnItem
        if(btnType == 1)then
            btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, " ", G_t8)
        else
            btnItem = GetButtonItem("allianceshare_green.png", "allianceshare_green2.png", "allianceshare_green2.png", listBtnCallback, nil, " ", G_t8)
        end
        btnItem:setScaleX(140 / btnItem:getContentSize().width)
        btnItem:setScaleY(63 / btnItem:getContentSize().height)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(510, 45))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, 25)
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(510, 45)
        backSprie:addChild(btnLabel, 1)
        
        if(btnType == 1)then -- 前往
            btnItem:setEnabled(true)
        elseif(btnType == 2)then -- 可领取
            btnItem:setEnabled(true)
        elseif(btnType == 3)then -- 已领取
            btnItem:setEnabled(false)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        -- local recordPoint = self.tv:getRecordPoint()
        -- print (recordPoint.y)
    end
end

function acBjbzTab2:updateUI()
    local acVo = acBjbzVoApi:getAcVo()
    
    local isStop = acBjbzVoApi:isOver()
    if isStop == true then
        self.maskBkg:setPosition(ccp(0, 20))
    else
        self.maskBkg:setPosition(ccp(9999, 20))
    end
    
    self.leftDescLb:setString(getlocal("activity_bjbz_tab2_send_pw", {acVo.pwd}))
    self.signUpLb:setString(getlocal("activity_bjbz_tab2_pw_num", {#acVo.ticket}))

    self.tv:reloadData()
end

function acBjbzTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
--------------------------------------------------------------------
passwordDialog = smallDialog:new()

function passwordDialog:new(bid, level)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    nc.dialogWidth = 530
    nc.dialogHeight = 500
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage2.plist")
    
    return nc
end

function passwordDialog:init(layerNum)
    self.layerNum = layerNum
    
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local acVo = acBjbzVoApi:getAcVo()
    local titleLb = GetTTFLabel(getlocal("activity_bjbz_tab2_pw_num", {#acVo.ticket}), 26)
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    
    local function touchHander()
    end
    local exBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png", CCRect(9, 9, 2, 2), touchHander)
    exBg:setAnchorPoint(ccp(0, 0))
    exBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 100))
    exBg:setPosition(ccp(2, 30))
    dialogBg:addChild(exBg)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, self.dialogHeight - 100), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(0, 30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function passwordDialog:eventHandler(handler, fn, idx, cel)
    local acVo = acBjbzVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return #acVo.ticket
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.dialogWidth, 50)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local nameLb = GetTTFLabel(acVo.ticket[idx + 1], G_t4)
        nameLb:setAnchorPoint(ccp(0.5, 0.5))
        nameLb:setPosition(self.dialogWidth / 2, 25)
        cell:addChild(nameLb, 2)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        
    end
end

