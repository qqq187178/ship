-- 军装 选择形象
acLshgDisplayRewardSD = smallDialog:new()

function acLshgDisplayRewardSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 530
    
    return nc
end

function acLshgDisplayRewardSD:dispose()
    
    self.bgLayer = nil
    self = nil
    
    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")
end

function acLshgDisplayRewardSD:init(layerNum, parent)
    
    self.layerNum = layerNum
    self.parent = parent
    self.isTouch = false
    self.isUseAmi = true
    
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), touchHander)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(550, 700)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self:show()
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    local titleFontSize, titleFontColor = 26, ccc3(183, 247, 255)
    
    local titleLb = GetTTFLabel(getlocal("ac_lshg_reward_display"), G_t5)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.bgSize.width / 2, self.bgSize.height - 23))
    dialogBg:addChild(titleLb)
    
    self:initContent()
    
    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil);
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.closeBtn:setPosition(ccp(self.bgSize.width - closeBtnItem:getContentSize().width, self.bgSize.height - closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)
end

function acLshgDisplayRewardSD:initContent()
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSizeMake(self.bgSize.width - 4, self.bgSize.height - 60))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(self.bgSize.width / 2, self.bgSize.height - 50)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local rewardList = FormatItem(acLshgVoApi:getCfg()["pool2"], nil, true)
    
    local posX, posY = bgWidth / 2, bgHeight - 70
    
    local posTb = {
        {x = posX, y = posY - 20},
        {x = posX - 125, y = posY - 120},
        {x = posX - 215, y = posY - 240},
        {x = posX - 125, y = posY - 360},
        {x = posX, y = posY - 480 + 20},
        {x = posX + 125, y = posY - 360},
        {x = posX + 215, y = posY - 240},
        {x = posX + 125, y = posY - 120},
    }
    
    local function callBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(bgWidth, bgHeight)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            local bottomBg = CCSprite:create("public/acLshg/ac_lshg_boss2.jpg")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            bottomBg:setAnchorPoint(ccp(0.5, 1))
            bottomBg:setPosition(bgWidth / 2 + 10, bgHeight)
            cell:addChild(bottomBg)
            
            for k, v in pairs(rewardList) do
                
                local bgSp = CCSprite:createWithSpriteFrameName("ac_lshg_card_2.png")
                bgSp:setPosition(posTb[k].x, posTb[k].y)
                bgSp:setScale(0.9)
                cell:addChild(bgSp)
                
                local iconSp = G_getItemIcon(v, 50, true, self.layerNum + 1, nil, nil, nil, nil, nil, true, 50, 16)
                iconSp:setPosition(bgSp:getContentSize().width / 2, bgSp:getContentSize().height - 53)
                iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
                bgSp:addChild(iconSp)
                
            end
            
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(callBack)
    local pageTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bgWidth, bgHeight), nil)
    pageTv:setPosition(0, 0)
    pageTv:setMaxDisToBottomOrTop(0)
    self.contentBg:addChild(pageTv, 1)
end
