acXyjlTab2 = commonDialog:new()

function acXyjlTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.todayIdx = 1
    
    return nc
end

function acXyjlTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acXyjlTab2:initTableView()
    local acVo = acXyjlVoApi:getAcVo()
    
    local backSprite = CCSprite:createWithSpriteFrameName("acXyjl_bg1.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acXyjlVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_getLS(20,18))
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 158 - 15))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(G_PropertyColor23)

    local timeStr = activityVoApi:getActivityTimeStr(acVo.st+24*3600, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_xyjl_17")..timeStr, G_getLS(20,18))
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 158 - 36))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(G_PropertyColor23)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(500, 66), getlocal("activity_xyjl_tab2_desc", {acVo.activeTime}), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(72, G_VisibleSizeHeight - 257 - 25))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_xyjl_tab1_notice7")," ", getlocal("activity_xyjl_tab1_notice6"), " ", getlocal("activity_xyjl_tab1_notice5"), " ", getlocal("activity_xyjl_tab1_notice4", {acVo.activeTime}), " ", getlocal("activity_xyjl_tab1_notice3", {acVo.activeTime}), " ", getlocal("activity_xyjl_tab1_notice2"), " ", getlocal("activity_xyjl_tab1_notice1", {acVo.rechargeNeed}), " "}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 36, G_VisibleSizeHeight - 193 - 35))
    self.bgLayer:addChild(menuDesc, 1)
    
    ------------------------------------------------------------------------
    local midLeftBg = CCSprite:createWithSpriteFrameName("acXyjl_bg2.png")
    midLeftBg:setAnchorPoint(ccp(1, 1))
    midLeftBg:setPosition(ccp(312, G_VisibleSizeHeight - 270 - 15))
    self.bgLayer:addChild(midLeftBg)
    
    local titleLeftLb = GetTTFLabel(getlocal("activity_xyjl_tab2_title1_1",{}), 18)
    titleLeftLb:setAnchorPoint(ccp(0, 0.5))
    titleLeftLb:setPosition(ccp(22, G_VisibleSizeHeight - 288 - 15))
    self.bgLayer:addChild(titleLeftLb)
    self.titleLeftLb = titleLeftLb
    
    local headFrameSp = CCSprite:createWithSpriteFrameName("changePicBg.png")
    headFrameSp:setAnchorPoint(ccp(0.5, 0.5))
    headFrameSp:setPosition(ccp(65, G_VisibleSizeHeight - 350 - 15))
    self.bgLayer:addChild(headFrameSp)
    headFrameSp:setScale(80 / headFrameSp:getContentSize().width)
    
    local serverNameLb = GetTTFLabel(getlocal("activity_xyjl_tab2_server", {getlocal("alliance_info_content")}), 18)
    serverNameLb:setAnchorPoint(ccp(0, 0.5))
    serverNameLb:setPosition(ccp(112, G_VisibleSizeHeight - 327 - 15))
    self.bgLayer:addChild(serverNameLb)
    self.serverNameLb = serverNameLb
    
    local nameLb = GetTTFLabel(getlocal("activity_xyjl_tab2_name", {getlocal("alliance_info_content")}), 18)
    nameLb:setAnchorPoint(ccp(0, 0.5))
    nameLb:setPosition(ccp(112, G_VisibleSizeHeight - 372 - 15))
    self.bgLayer:addChild(nameLb)
    self.nameLb = nameLb
    
    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
    maskSp:setAnchorPoint(ccp(1, 1))
    maskSp:setPosition(ccp(312, G_VisibleSizeHeight - 270 - 15))
    self.bgLayer:addChild(maskSp,10)
    maskSp:setContentSize(midLeftBg:getContentSize())
    self.maskSp = maskSp
    
    local maskLb = GetTTFLabelWrap(getlocal("activity_xyjl_tab2_mask", {acVo.activeTime}), 20, CCSizeMake(280, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setPosition(ccp(160, G_VisibleSizeHeight - 340 - 15))
    self.bgLayer:addChild(maskLb,10)
    self.maskLb = maskLb
    ------------------------------------------------------------------------
    local midRightBg = CCSprite:createWithSpriteFrameName("acXyjl_bg2.png")
    midRightBg:setAnchorPoint(ccp(0, 1))
    midRightBg:setPosition(ccp(328, G_VisibleSizeHeight - 270 - 15))
    self.bgLayer:addChild(midRightBg)
    
    local t = {name = getlocal("activity_xyjl_a1_name"), desc = "activity_xyjl_a1_desc", pic = "acXyjl_xyjl_a1.png", iconbg = "Icon_BG.png"}
    local picIcon = G_getItemIcon(t, 80, true, self.layerNum)
    picIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    picIcon:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(picIcon)
    picIcon:setPosition(ccp(381, G_VisibleSizeHeight - 350 - 15))
    
    local numLabel = GetTTFLabel("x"..acVo.xyjl_a1, 20)
    numLabel:setAnchorPoint(ccp(1, 0))
    numLabel:setPosition(picIcon:getContentSize().width, 0)
    picIcon:addChild(numLabel, 1)
    self.numLabel = numLabel
    
    local picLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
    picLbBg:setAnchorPoint(ccp(1, 0))
    picLbBg:setPosition(ccp(picIcon:getContentSize().width, 0))
    picIcon:addChild(picLbBg)
    picLbBg:setContentSize(CCSizeMake(numLabel:getContentSize().width + 5, 18))
    
    local isExpired = false
    self.todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    if(self.todayIdx > #acVo.carpList)then
        self.todayIdx = #acVo.carpList
        isExpired = true
    end
    
    local titleRightLb = GetTTFLabel(getlocal("activity_xyjl_tab2_title2", {self.todayIdx}), 18)
    titleRightLb:setAnchorPoint(ccp(0, 0.5))
    titleRightLb:setPosition(ccp(340, G_VisibleSizeHeight - 288 - 15))
    self.bgLayer:addChild(titleRightLb)
    self.titleRightLb = titleRightLb
    
    local signUpLb = GetTTFLabelWrap(getlocal("activity_xyjl_tab2_signup_time", {acVo.activeTime}), 16, CCSizeMake(150, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    signUpLb:setAnchorPoint(ccp(0.5, 0.5))
    signUpLb:setPosition(ccp(G_VisibleSizeWidth - 110, G_VisibleSizeHeight - 380 - 15+10))
    self.bgLayer:addChild(signUpLb)
    self.signUpLb=signUpLb
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)
        
        if(os.date("*t", base.serverTime).hour >= acVo.activeTime)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_xyjl_tab2_expired"), 30)
            do return end
        end
        
        if acVo.xyjl_a1 < 1 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughNow"), 30)
            do return end
        end
        
        if(isExpired)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage1986"), 30)
            do return end
        end
        
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            print_r(sData, "xyjl_join")
            if ret == true then
                acVo:updateSpecialData(sData.data.xyjl)
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_xyjl_tab2_signup_success"), 30)
                self:updateUI()
                acXyjlVoApi:daDian(#acVo.taskList + self.todayIdx)
            end
        end
        socketHelper:xyjl_join(getRewardCallback)
    end
    local btnItem = GetButtonItem("acZjbjd_btn1.png", "acZjbjd_btn2.png", "acZjbjd_btn1.png", btnCallback, nil, getlocal("allianceWar_sign"), 18, 6)
    btnItem:setScale(1)
    self.signBtn = btnItem
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth - 110, G_VisibleSizeHeight - 342 - 15 + 10))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
    ------------------------------------------------------------------------
    local tvH=G_VisibleSizeHeight - 400 - 20 - 20
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 20, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local overMaskSp = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
    overMaskSp:setAnchorPoint(ccp(0, 0))
    overMaskSp:setPosition(9999,20)
    overMaskSp:setTouchPriority(-(self.layerNum - 1) * 20 - 20)
    overMaskSp:setContentSize(CCSizeMake(640,tvH))
    self.bgLayer:addChild(overMaskSp,10)
    self.overMaskSp = overMaskSp
    
    local overMaskLb = GetTTFLabelWrap(getlocal("activity_xyjl_16"), 25, CCSizeMake(580, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    overMaskLb:setAnchorPoint(ccp(0.5, 0.5))
    overMaskLb:setPosition(overMaskSp:getContentSize().width*0.5,overMaskSp:getContentSize().height*0.5)
    overMaskSp:addChild(overMaskLb)
    overMaskLb:setColor(G_ColorRed)
    
    self:updateUI()
end

function acXyjlTab2:eventHandler(handler, fn, idx, cel)
    self.cellHeight = 136
    if fn == "numberOfCellsInTableView" then
        local acVo = acXyjlVoApi:getAcVo()
        return #acVo.taskList
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 20, self.cellHeight)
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
        
        local acVo = acXyjlVoApi:getAcVo()
        local data = acVo.taskList[idx + 1]
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.cellHeight - 5))
        itemBg:setPosition(0, 0)
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)
        
        local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
        titleBg:setPosition(0, self.cellHeight - 5)
        titleBg:setAnchorPoint(ccp(0, 1))
        backSprie:addChild(titleBg)
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(data.r)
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
        
        local isGet = acVo.task[idx + 1] -- 0未完成 1可领取 2已领取
        local btnType = 1 --1前往 2可领取 3已领取
        local btnStr = getlocal("activity_heartOfIron_goto")
        if(isGet == 1)then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
            btnType = 2
        elseif(isGet == 2)then --已领取
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end
        
        local strDesc = getlocal("activity_xyjl_"..data.type, {0, data.num})
        if(data.type == "gb")then
            strDesc = getlocal("activity_xyjl_"..data.type, {acVo.td, data.num})
        elseif(data.type == "gs" and isGet == 1)or (data.type == "gs" and isGet == 2) then
            strDesc = getlocal("activity_xyjl_"..data.type, {data.num, data.num})
        end
        local descLb = GetTTFLabelWrap(strDesc, 20, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        descLb:setPosition(20, self.cellHeight - 22)
        descLb:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb)
        -- descLb:setColor(ccc3(101, 227, 254))
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType == 1)then
                G_closeAllCommonDialog()
                G_goToDialog("gb", self.layerNum + 1, true)
            elseif(btnType == 2)then
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    print_r(sData, "listBtnCallback")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.xyjl)
                        FormatItem2(sData.data.xyjl.reward, true, true)
                        self:updateUI()
                        acXyjlVoApi:daDian(idx + 1)
                    end
                end
                socketHelper:xyjl_treward(idx + 1, getRewardCallback)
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
        btnMenu:setPosition(ccp(510, (self.cellHeight - 5) / 2))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, 25)
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(510, (self.cellHeight - 5) / 2)
        backSprie:addChild(btnLabel, 1)
        
        if(btnType == 3 or os.date("*t", base.serverTime).hour >= acVo.activeTime)then --已领取
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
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

function acXyjlTab2:updateUI()
    local acVo = acXyjlVoApi:getAcVo()
    self.tv:reloadData()
    
    local signBtnLb = tolua.cast(self.signBtn:getChildByTag(6), "CCLabelTTF")
    if(G_isToday(acVo.jt))then
        self.signBtn:setEnabled(false)
        signBtnLb:setString(getlocal("dimensionalWar_has_signup"))
    else
        self.signBtn:setEnabled(true)
        signBtnLb:setString(getlocal("allianceWar_sign"))
    end
    
    if(self.todayIdx < 2 and os.date("*t", base.serverTime).hour < acVo.activeTime)then
        self.maskLb:setVisible(true)
        self.maskSp:setVisible(true)
    else
        self.maskLb:setVisible(false)
        self.maskSp:setVisible(false)
    end
    
    self.numLabel:setString("x"..acVo.xyjl_a1)
    
    if(acVo.lastuid and acVo.lastuid > 0)then
        self.serverNameLb:setString(getlocal("activity_xyjl_tab2_server", {acVo.lastserver}))
        self.nameLb:setString(getlocal("activity_xyjl_tab2_name", {acVo.lastuname}))
        
        local sp = tolua.cast(self.bgLayer:getChildByTag(50000), "CCSprite")
        if(sp)then
            sp:removeFromParentAndCleanup(true)
        end
        
        local headCfg = playerVoApi:getPhotoCfgById("p"..acVo.lastpic)
        if headCfg and headCfg.icon and headCfg.icon ~= "" then
            local headSp = CCSprite:createWithSpriteFrameName(headCfg.icon)
            headSp:setAnchorPoint(ccp(0.5, 0.5))
            headSp:setPosition(ccp(65, G_VisibleSizeHeight - 350 - 15))
            self.bgLayer:addChild(headSp, 1)
            headSp:setScale(80 / headSp:getContentSize().width)
            headSp:setTag(50000)
        end
    end

    if(os.date("*t", base.serverTime).hour < acVo.activeTime)then
        self.titleLeftLb:setString(getlocal("activity_xyjl_tab2_title1_1"))
    else
        self.titleLeftLb:setString(getlocal("activity_xyjl_tab2_title1_2"))
    end
    self.titleRightLb:setString(getlocal("activity_xyjl_tab2_title2", {self.todayIdx}))

    self:checkIsOver()
end

function acXyjlTab2:tick()
    local vo = acXyjlVoApi:getAcVo()
    if not G_isToday(vo.t) then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.xyjl then
                acXyjlVoApi:updateData(sData.data.xyjl)
                self:updateUI()
            end
        end
        socketHelper:xyjl_refresh(realSwitchSubTab)
    end
end

function acXyjlTab2:checkIsOver()
    local vo=acXyjlVoApi:getAcVo()
    if acXyjlVoApi:isOver()==true then
        self.overMaskSp:setPosition(0,20)
        self.signBtn:setEnabled(false)
        self.signUpLb:setVisible(false)
    else
        self.overMaskSp:setPosition(9999,20)
        self.signBtn:setEnabled(true)
        self.signUpLb:setVisible(true)
    end
end

function acXyjlTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
