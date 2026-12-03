--活动收集海星（sjhx）Buff类型弹板
acSjhxBuffSDialog=smallDialog:new()

function acSjhxBuffSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.buffList = nil
    return nc
end

function acSjhxBuffSDialog:init(layerNum)
    self.layerNum=layerNum

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=550,660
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

    local nameLb=GetTTFLabelWrap(getlocal("ac_sjhx_buffType"),G_t4,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tvHeight = bgHeight - 86
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(bgWidth-4,tvHeight))
    tvBg:setPosition(ccp(bgWidth/2,20))
    self.bgLayer:addChild(tvBg)
    tvBg:setOpacity(120)
    
    self.buffList = acSjhxVoApi:getBuffListByQuality()
    local function tvCallBack(...)
        return self:tvEventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(bgWidth,(G_VisibleSizeHeight - bgHeight)/2 + bgHeight-46))
    topForbidSp:setTouchPriority(-(layerNum - 1) * 20 - 4)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(bgWidth/2,bgHeight - 46)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(bgWidth,(G_VisibleSizeHeight - bgHeight)/2+20))
    bottomForbidSp:setTouchPriority(-(layerNum - 1) * 20 - 4)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(bgWidth/2,20)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    local function touchLuaSpr()
        -- if self.isTouch~=nil then
        --     PlayEffect(audioCfg.mouseClick)
        --     self:close()
        -- end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function acSjhxBuffSDialog:tvEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.buffList then
            return SizeOfTable(self.buffList)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bgLayer:getContentSize().width,self:getCellHeight(idx+1))
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local buffData = self.buffList[idx+1]
        local fontSize = G_getLS(20,18)
        local titleLb=GetTTFLabel(getlocal("ac_sjhx_buffQuality_"..buffData[1]),fontSize)
        local titleH = math.max(37,titleLb:getContentSize().height+20)
        local posY = buffData[3]
        local subTitleSp=CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
        subTitleSp:setAnchorPoint(ccp(0.5,0.5))
        subTitleSp:setScaleY(titleH/subTitleSp:getContentSize().height)
        subTitleSp:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,posY - titleH * 0.5))
        cell:addChild(subTitleSp)

        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(35,subTitleSp:getPositionY())
        cell:addChild(titleLb)
        titleLb:setColor(G_AccessoryColorTb[buffData[1]])

        local sp = CCSprite:createWithSpriteFrameName("tender_cell_head_sign_"..(buffData[1]+1)..".png")
        if sp then
            sp:setAnchorPoint(ccp(0,0.5))
            sp:setPosition(ccp(10,titleLb:getPositionY()))
            cell:addChild(sp)
        end
        
        posY = buffData[3] - titleH - 10
        for i=1,SizeOfTable(buffData[2]) do
            local buffLb=GetTTFLabelWrap(G_getHxBuffName(buffData[2][i]),fontSize,CCSizeMake(self.bgLayer:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            buffLb:setAnchorPoint(ccp(0,1))
            buffLb:setPosition(ccp(20,posY))
            cell:addChild(buffLb)
            posY = posY - buffLb:getContentSize().height - 10
        end
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acSjhxBuffSDialog:getCellHeight(index)
    local buffData = self.buffList[index]
    local fontSize = G_getLS(20,18)
    local titleLb=GetTTFLabelWrap(getlocal("ac_sjhx_buffQuality_"..buffData[1]),fontSize,CCSizeMake(self.bgLayer:getContentSize().width-55,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    local cellH = math.max(37,titleLb:getContentSize().height+20) + 10--37是标题文字背景的高度,10是buff之间间隔
    for i=1,SizeOfTable(buffData[2]) do
        local buffLb=GetTTFLabelWrap(G_getHxBuffName(buffData[2][i]),fontSize,CCSizeMake(self.bgLayer:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        cellH = cellH + buffLb:getContentSize().height+10
    end
    buffData[3] = cellH
    return cellH
end

function acSjhxBuffSDialog:dispose()
    self.buffList = nil
    self.tv=nil
end


