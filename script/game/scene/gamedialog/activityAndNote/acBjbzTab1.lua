acBjbzTab1 = commonDialog:new()

function acBjbzTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.todayIdx = 1
    
    return nc
end

function acBjbzTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acBjbzTab1:initTableView()
    local acVo = acBjbzVoApi:getAcVo()
    
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160 - 10))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    backSprite:setScaleX((G_VisibleSizeWidth - 40) / backSprite:getContentSize().width)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acBjbzVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.acEt - 24 * 3600, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("recRewardTime").." "..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195 - 10))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_bjbz_tab1_desc", {acVo.sectionNum}), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275 - 10))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_bjbz_tab1_notice5"), " ", getlocal("activity_bjbz_tab1_notice4"), " ", getlocal("activity_bjbz_tab1_notice3", {}), " ", getlocal("activity_bjbz_tab1_notice2"), " ", getlocal("activity_bjbz_tab1_notice1"), " "}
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
    
    -----------------------------------------------------------------------------------------
    local titleBg = CCSprite:createWithSpriteFrameName("acAliencard_bkg.png")
    titleBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 290 - 25)
    titleBg:setAnchorPoint(ccp(0.5, 0.5))
    titleBg:setScaleX(600 / titleBg:getContentSize().width)
    titleBg:setScaleY(40 / titleBg:getContentSize().height)
    self.bgLayer:addChild(titleBg)
    
    local titleLb = GetTTFLabel(getlocal("activity_bjbz_tab1_mid_title", {acVo.worth}), G_t5)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 290 - 25))
    self.bgLayer:addChild(titleLb)
    
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png", CCRect(20, 20, 10, 10), function () end)
    backSprie:setContentSize(CCSizeMake(600, 272))
    backSprie:setAnchorPoint(ccp(0.5, 1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 307 - 25))
    self.bgLayer:addChild(backSprie)
    
    local idx = 1
    local award = FormatItem(acVo.gift, _, true)
    for i = 1, 2 do
        for j = 1, 4 do
            if(award[idx])then
                local icon, iconScale = G_getItemIcon(award[idx], 80, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(ccp(93 + (j - 1) * 151, G_VisibleSizeHeight - 360 - (i - 1) * 100 - 25))
                self.bgLayer:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(award[idx].num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 5)
                icon:addChild(numLabel, 1)
            end
            
            idx = idx + 1
        end
    end
    
    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        G_showReward(acVo.gift, self.layerNum, CCSizeMake(600, 600), _, _, getlocal("alliance_rewardlist_pro"))
    end
    local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, getlocal("activity_bjbz_tab1_see_more"), G_t8)
    btnItem:setScaleX(142 / btnItem:getContentSize().width)
    btnItem:setScaleY(60 / btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 532 - 35))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
    self.bgLayer:addChild(btnMenu)
    -----------------------------------------------------------------------------------------
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png", CCRect(20, 20, 10, 10), function () end)
    backSprie:setContentSize(CCSizeMake(600, G_VisibleSizeHeight - 630 - 20))
    backSprie:setAnchorPoint(ccp(0.5, 1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 580 - 25))
    self.bgLayer:addChild(backSprie)
    
    local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
    titleBg:setPosition(20, G_VisibleSizeHeight - 582 - 25)
    titleBg:setAnchorPoint(ccp(0, 1))
    self.bgLayer:addChild(titleBg)
    
    local titleLb = GetTTFLabel(getlocal("activity_bjbz_tab1_box_owner"), G_t5)
    titleLb:setAnchorPoint(ccp(0, 0.5))
    titleLb:setPosition(ccp(35, G_VisibleSizeHeight - 600 - 25))
    self.bgLayer:addChild(titleLb)
    
    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        local canGetReward = false
        for k, v in pairs(acVo.list) do
            if(v.uid == playerVoApi:getUid())then
                canGetReward = true
            end
        end
        if(canGetReward == true and acVo.get == 0)then
        else
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_bjbz_tab1_no_reward"), 30)
            return
        end
        
        if(acBjbzVoApi:isOver() == false)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage15007"), 30)
            return
        end
        
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            print_r(sData, "cztg_treward")
            if ret == true then
                acVo:updateSpecialData(sData.data.bjbz)
                FormatItem2(sData.data.bjbz.r, true, true)
                self:updateUI()
            end
        end
        socketHelper:bjbz_treasure(getRewardCallback)
    end
    local btnItem = GetButtonItem("allianceshare_green.png", "allianceshare_green2.png", "allianceshare_green2.png", listBtnCallback, nil, getlocal("activity_bjbz_tab1_get_box"), G_t8)
    btnItem:setScaleX(115 / btnItem:getContentSize().width)
    btnItem:setScaleY(56 / btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth - 86, G_VisibleSizeHeight - 610 - 25))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
    self.bgLayer:addChild(btnMenu)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 670 - 30), nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
    maskSp:setAnchorPoint(ccp(0, 0))
    maskSp:setPosition(ccp(20, 30))
    self.bgLayer:addChild(maskSp, 10)
    maskSp:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - 670 - 30 + 70))
    self.maskSp = maskSp
    
    local maskLb = GetTTFLabelWrap(getlocal("activity_bjbz_tab1_mask_desc"), 20, CCSizeMake(600, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setPosition(ccp(maskSp:getPositionX() + maskSp:getContentSize().width / 2, maskSp:getPositionY() + maskSp:getContentSize().height / 2))
    self.bgLayer:addChild(maskLb, 10)
    self.maskLb = maskLb
    
    -----------------------------------------------------------------------------------------
    self:updateUI()
end

function acBjbzTab1:eventHandler(handler, fn, idx, cel)
    local cellHeight = 140
    local acVo = acBjbzVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return math.ceil(#acVo.list / 2)
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(600, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        for i = 1, 2 do
            local listIdx = idx * 2 + i
            if(acVo.list[listIdx])then
                local cfg = acVo.list[listIdx]
                
                local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_commonBg.png", CCRect(24, 24, 54, 4), function()end)
                backSprie:setContentSize(CCSizeMake(234, 48))
                backSprie:setAnchorPoint(ccp(0.5, 0.5))
                backSprie:setPosition(ccp(140 + 308 * (i - 1), 104))
                cell:addChild(backSprie)
                
                local titleLeftLb = GetTTFLabel(getlocal("password")..cfg.id, 18)
                titleLeftLb:setAnchorPoint(ccp(0.5, 0.5))
                titleLeftLb:setPosition(ccp(140 + 308 * (i - 1), 104))
                cell:addChild(titleLeftLb)
                
                local headFrameSp = CCSprite:createWithSpriteFrameName("changePicBg.png")
                headFrameSp:setAnchorPoint(ccp(0.5, 0.5))
                headFrameSp:setPosition(ccp(64 + 308 * (i - 1), 50 - 5))
                cell:addChild(headFrameSp)
                headFrameSp:setScale(60 / headFrameSp:getContentSize().width)
                
                local headCfg = playerVoApi:getPhotoCfgById("p"..cfg.pic)
                if(cfg.pic == 0)then
                    headCfg = playerVoApi:getPhotoCfgById("p1")
                end
                if headCfg and headCfg.icon and headCfg.icon ~= "" then
                    local headFrameSp = CCSprite:createWithSpriteFrameName(headCfg.icon)
                    headFrameSp:setAnchorPoint(ccp(0.5, 0.5))
                    headFrameSp:setPosition(ccp(64 + 308 * (i - 1), 50 - 5))
                    cell:addChild(headFrameSp)
                    headFrameSp:setScale(60 / headFrameSp:getContentSize().width)
                end
                
                local serverNameLb = GetTTFLabel(getlocal("activity_xyjl_tab2_server", {cfg.zid}), 18)
                serverNameLb:setAnchorPoint(ccp(0, 0.5))
                serverNameLb:setPosition(ccp(104 + 308 * (i - 1), 70 - 5))
                cell:addChild(serverNameLb)
                
                local nameLb = GetTTFLabel(getlocal("activity_xyjl_tab2_name", {cfg.nickname}), 18)
                nameLb:setAnchorPoint(ccp(0, 0.5))
                nameLb:setPosition(ccp(104 + 308 * (i - 1), 35 - 5))
                cell:addChild(nameLb)
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acBjbzTab1:updateUI()
    local acVo = acBjbzVoApi:getAcVo()
    
    self.tv:reloadData()
    if(next(acVo.list) ~= nil or #acVo.list > 0)then
        self.maskSp:setVisible(false)
        self.maskLb:setVisible(false)
    else
        self.maskSp:setVisible(true)
        self.maskLb:setVisible(true)
    end
end

function acBjbzTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
