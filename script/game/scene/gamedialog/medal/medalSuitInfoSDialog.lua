--指挥官勋章套装详情界面
medalSuitInfoSDialog=smallDialog:new()

function medalSuitInfoSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.suitId = nil
    self.suitData = nil
    self.suitLbTb = nil
    self.tvWidth = nil
    return nc
end

function medalSuitInfoSDialog:init(suitId,layerNum)
    self.suitId = suitId
    self.layerNum=layerNum
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=550,800
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()


    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local dialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
    dialogBg:setAnchorPoint(ccp(0.5,0))
    dialogBg:setContentSize(CCSizeMake(bgWidth-4,bgHeight- 56))
    dialogBg:setPosition(ccp(bgWidth/2,10))
    self.bgLayer:addChild(dialogBg)
    dialogBg:setOpacity(120)

    local nameStr = medalVoApi:getMedalSuitName(suitId)
    local nameLb=GetTTFLabelWrap(nameStr,G_t2,CCSizeMake(self.bgSize.width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bgLayer:addChild(nameLb)
    nameLb:setPosition(self.bgSize.width/2,self.bgSize.height-23)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local startX = bgWidth/2 - 160
    local iconX = startX
    local iconY = bgHeight - 50
    for i=1,6 do
        local iconBg = CCSprite:createWithSpriteFrameName("medal_pos_box.png")
        self.bgLayer:addChild(iconBg)
        iconBg:setAnchorPoint(ccp(0.5,1))
        iconBg:setPosition(iconX,iconY)

        local metalId = medalVoApi:getSuitMatchMetalIdByPos(suitId,i)
        if metalId then
            local metalIcon = medalVoApi:getMedalCfgIcon(metalId)
            iconBg:addChild(metalIcon)
            metalIcon:setAnchorPoint(ccp(0.5,0.5))
            metalIcon:setPosition(getCenterPoint(iconBg))
        end

        local posIcon = CCSprite:createWithSpriteFrameName("medal_pos_"..i..".png")
        posIcon:setAnchorPoint(ccp(0.5,1))
        posIcon:setPosition(ccp(iconX,iconY - iconBg:getContentSize().height - 2))
        self.bgLayer:addChild(posIcon)

        if i % 3 == 0 then
            iconX = startX
            iconY = iconY - 160
        else
            iconX = iconX + 160
        end
    end
    
    local suitCfg = medalVoApi:getMedalSuitCfgByType(self.suitId)
    local getType = 1
    if suitCfg and suitCfg.howToGet then
        getType = suitCfg.howToGet
    end
    local getDescLb=GetTTFLabelWrap(getlocal("medal_suit_getType"..getType),G_t5,CCSizeMake(bgWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    getDescLb:setAnchorPoint(ccp(0.5,0))
    self.bgLayer:addChild(getDescLb)
    getDescLb:setPosition(bgWidth/2,20)


    local getBg =CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    getBg:setAnchorPoint(ccp(0.5,0))
    getBg:setPosition(ccp(bgWidth/2,getDescLb:getPositionY() + getDescLb:getContentSize().height + 5))
    self.bgLayer:addChild(getBg)

    local getLb=GetTTFLabel(getlocal("medal_suit_get"),G_t11)
    getLb:setAnchorPoint(ccp(0.5,0.5))
    getBg:addChild(getLb)
    getLb:setPosition(getBg:getContentSize().width/2,getBg:getContentSize().height/2+5)

    local attBg =CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    attBg:setAnchorPoint(ccp(0.5,1))
    attBg:setPosition(ccp(bgWidth/2,iconY))
    self.bgLayer:addChild(attBg)

    local attLb=GetTTFLabel(getlocal("medal_suit_att"),G_t5)
    attBg:addChild(attLb)
    attLb:setPosition(attBg:getContentSize().width/2,attBg:getContentSize().height/2+5)
    
    self.tvWidth = bgWidth - 40
    self.suitData = medalVoApi:getMedalSuitInclude(suitId)

    local tvY = getBg:getPositionY() + getBg:getContentSize().height + 10
    local tvH = attBg:getPositionY() - attBg:getContentSize().height - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bgWidth, tvH), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(ccp(20, tvY))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    local function touchLuaSpr()
        -- if self.isTouch~=nil then
        --     PlayEffect(audioCfg.mouseClick)
        --     self:close()
        -- end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function medalSuitInfoSDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.suitData then
            return SizeOfTable(self.suitData)
        end
        return 0 
    elseif fn=="tableCellSizeForIndex" then
        local tvHeight = self:getSuitCellHeight(idx+1)
        return  CCSizeMake(self.tvWidth,tvHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.suitLbTb then
            local lbData = self.suitLbTb[idx+1]
            local nameLb = lbData[1]
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(ccp(20,lbData[3] - 10))
            cell:addChild(nameLb)

            local icon = CCSprite:createWithSpriteFrameName("seMaster_point.png")
            cell:addChild(icon)
            icon:setPosition(ccp(0,nameLb:getPositionY() - nameLb:getContentSize().height/2))

            local descLb = lbData[2]
            descLb:setAnchorPoint(ccp(0,0))
            descLb:setPosition(ccp(20,10))
            cell:addChild(descLb)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function medalSuitInfoSDialog:getSuitCellHeight(cellIndex)
    local cellH = 0
    local suit = self.suitData[cellIndex]
    if suit then
        local nameStr = medalVoApi:getMedalSuitName(self.suitId,suit)
        local nameLb=GetTTFLabelWrap(nameStr..":",G_t4,CCSizeMake(self.tvWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

        local descStr = medalVoApi:getMedalSuitDesc(suit)
        local descLb=GetTTFLabelWrap(descStr,G_t13,CCSizeMake(self.tvWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        
        cellH = nameLb:getContentSize().height + descLb:getContentSize().height + 30
        if self.suitLbTb == nil then
            self.suitLbTb = {}
        end
        self.suitLbTb[cellIndex] = {nameLb,descLb,cellH}
    end
    return cellH
end

function medalSuitInfoSDialog:dispose()
    self.suitId = nil
    self.suitData = nil
    self.suitLbTb = nil
    self.tvWidth = nil
end


