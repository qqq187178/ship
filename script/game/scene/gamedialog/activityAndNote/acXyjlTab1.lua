acXyjlTab1 = commonDialog:new()

function acXyjlTab1:new(gotoTab2Func)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    self.gotoTab2Func = gotoTab2Func
    self.todayIdx = 1
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    return nc
end

function acXyjlTab1:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acXyjlTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acXyjlVoApi:getAcVo()
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acXyjlTab1:initView()
    local acVo = acXyjlVoApi:getAcVo()
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg = CCSprite:create("public/acXyjl_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5, 1))
    xxBkg:setScaleY((G_VisibleSizeHeight - 155 - 5) / xxBkg:getContentSize().height)
    xxBkg:setPosition(ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight - 155 - 5))
    self.bgLayer:addChild(xxBkg, -1)
    
    local acVo = acXyjlVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabelWrap(getlocal("activity_xyjl_tab1_desc1", {acVo.rechargeNeed,FormatNumber(acVo.worth)}), 18, CCSizeMake(580, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160 - 15-5))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(G_PropertyColor22)
    
    local descLb = GetTTFLabelWrap(getlocal("activity_xyjl_tab1_desc2"), 18, CCSizeMake(580, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5, 0.5))
    descLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 196 - 20))
    self.bgLayer:addChild(descLb)
    descLb:setColor(G_PropertyColor23)
    
    -- local function touch(tag, object)
    --     local sd = smallDialog:new()
    --     local tabStr = {" ", getlocal("activity_xyjl_tab1_notice5"), " ", getlocal("activity_xyjl_tab1_notice4"), " ", getlocal("activity_xyjl_tab1_notice3", {acVo.tokenPro}), " ", getlocal("activity_xyjl_tab1_notice2"), " ", getlocal("activity_xyjl_tab1_notice1"), " "}
    --     local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
    --     sceneGame:addChild(dialogLayer, self.layerNum + 1)
    --     dialogLayer:setPosition(ccp(0, 0))
    -- end
    -- local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    -- menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- local menuDesc = CCMenu:createWithItem(menuItemDesc)
    -- menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 173 - 20))
    -- self.bgLayer:addChild(menuDesc, 1)
    
    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        self.gotoTab2Func()
    end
    
    local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, getlocal("activity_xyjl_tab1_btn"), G_t8)
    btnItem:setScaleX(150 / btnItem:getContentSize().width)
    btnItem:setScaleY(70 / btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(560, 42))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
    
    self.todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    if(self.todayIdx > #acVo.carpList)then
        self.todayIdx = #acVo.carpList
    end
end

function acXyjlTab1:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 72 - 83, G_VisibleSizeHeight - 210 - 10 - 115), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(72, 100))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    -- self.tvOriginPoint = self.tv:getRecordPoint()
    self:updateUI()
end

function acXyjlTab1:eventHandler(handler, fn, idx, cel)
    local acVo = acXyjlVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return #acVo.carpList[self.todayIdx]
    elseif fn == "tableCellSizeForIndex" then
        local data = acVo.carpList[self.todayIdx][idx + 1]
        local award = FormatItem(data.r)
        local cellHeight = 10 + 50 + math.ceil(#FormatItem(data.r) / 4) * 90
        return CCSizeMake(G_VisibleSizeWidth - 72 - 83, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local data = acVo.carpList[self.todayIdx][idx + 1]
        local award = FormatItem(data.r,_,true)
        local cellHeight = 10 + 50 + math.ceil(#award / 4) * 90
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 72 - 83, cellHeight - 5))
        itemBg:setPosition(0, 0)
        itemBg:setAnchorPoint(ccp(0, 0))
        cell:addChild(itemBg)
        
        local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
        titleBg:setPosition(0, cellHeight - 5)
        titleBg:setAnchorPoint(ccp(0, 1))
        cell:addChild(titleBg)
        
        local descLb = GetTTFLabel(getlocal("activity_xyjl_"..data.caption), 20)
        descLb:setPosition(20, cellHeight - 5 - 20)
        descLb:setAnchorPoint(ccp(0, 0.5))
        cell:addChild(descLb)
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local index = 1
        for i = 1, math.ceil(#award / 4) do
            for j = 1, 4 do
                local icon, iconScale, iconBg = G_getItemIcon(award[index], 83, true, self.layerNum, checkTvScroll)
                if(icon)then
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                    icon:setAnchorPoint(ccp(0, 1))
                    icon:setPosition(ccp(35 + (j - 1) * 110, cellHeight - 5 - 50 - (i - 1) * 90))
                    cell:addChild(icon)
                    
                    local numLabel = GetTTFLabel("x"..FormatNumber(award[index].num), 18 / iconScale)
                    numLabel:setAnchorPoint(ccp(1, 0))
                    numLabel:setPosition(icon:getContentSize().width - 10, 0)
                    icon:addChild(numLabel, 1)
                else
                    break
                end
                
                index = index + 1
            end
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

function acXyjlTab1:updateUI()
    local acVo = acXyjlVoApi:getAcVo()
end

function acXyjlTab1:dispose()
    if self.bgLayer then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/expeditionImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/expeditionImage.png")
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
