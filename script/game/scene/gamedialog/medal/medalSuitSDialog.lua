--指挥官勋章套装图鉴界面
medalSuitSDialog=smallDialog:new()

function medalSuitSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.medalSuitIds = nil
    self.medalSuitMaxQuality = nil
    self.singleNum = 4
    self.lineH = 150
    return nc
end

function medalSuitSDialog:init(layerNum)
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

    local nameLb=GetTTFLabelWrap(getlocal("medal_suit"),G_t2,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

    local tvHeight = bgHeight - 66
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(bgWidth-4,tvHeight))
    tvBg:setPosition(ccp(bgWidth/2,20))
    self.bgLayer:addChild(tvBg)
    tvBg:setOpacity(120)

    self.medalSuitIds,self.medalSuitMaxQuality = medalVoApi:getMedalSuitListForShow()

    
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

function medalSuitSDialog:tvEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.medalSuitMaxQuality then
            return self.medalSuitMaxQuality
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local showQuality = self.medalSuitMaxQuality -  idx
        local colorTb = self.medalSuitIds[showQuality]
        if colorTb and SizeOfTable(colorTb) > 0 then
            local lines = math.ceil(SizeOfTable(colorTb)/self.singleNum)
            return CCSizeMake(self.bgLayer:getContentSize().width,self.lineH*lines)
        end
        return  CCSizeMake(self.bgLayer:getContentSize().width,0)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local showQuality = self.medalSuitMaxQuality -  idx
        local colorTb = self.medalSuitIds[showQuality]
        if colorTb and SizeOfTable(colorTb) > 0 then
            local len = SizeOfTable(colorTb)
            local lines = math.ceil(len/self.singleNum)
            local cellH = self.lineH * lines
            local function clickIconCallBack(index)
                -- print("~~~~~~~`clickIconCallBack: ", index, self.tv:getScrollEnable(), self.tv:getIsScrolled())
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    PlayEffect(audioCfg.mouseClick)
                    local colorIndex = math.floor(index / 100)
                    local suitIndex = math.floor(index % 100)
                    -- print("~~~~~~~~colorIndex: ", colorIndex, suitIndex, self.medalSuitIds[colorIndex])
                    if self.medalSuitIds[colorIndex] then
                        local suit=self.medalSuitIds[colorIndex][suitIndex]
                        -- print("~~~~~~~`suit: ", suit[1])
                        if suit then
                            medalVoApi:showMedalSuitInfoDialog(suit[1],self.layerNum + 1)
                        end
                    end
                end
            end
            local startX,startY = (self.bgLayer:getContentSize().width - 120 * self.singleNum)/2 + 60,cellH - self.lineH/2
            local iconX,iconY = startX,startY
            for i=1,len do
                local suitId = colorTb[i][1]
                local medalCfgId = colorTb[i][2]
                local suitIcon = medalVoApi:getMedalCfgIcon(medalCfgId,clickIconCallBack)
                suitIcon:setTag(100 * showQuality + i)
                suitIcon:setPosition(ccp(iconX,iconY + 20))
                cell:addChild(suitIcon)
                suitIcon:setTouchPriority(-(self.layerNum-1)*20-2)

                local nameLb=GetTTFLabelWrap(medalVoApi:getMedalSuitName(suitId),G_t5,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                cell:addChild(nameLb)
                nameLb:setPosition(iconX,suitIcon:getPositionY() - suitIcon:getContentSize().height/2 - 20)

                if i % self.singleNum == 0 then
                    iconX = startX
                    iconY = iconY - self.lineH
                    -- local lineSp2=CCSprite:createWithSpriteFrameName("battle_result_line.png")
                    -- lineSp2:setAnchorPoint(ccp(0.5,0.5))
                    -- lineSp2:setScaleX(600/lineSp2:getContentSize().width)
                    -- lineSp2:setPosition(ccp(320,iconY+self.lineH/2))
                    -- cell:addChild(lineSp2,1)
                else
                    iconX = iconX + 120
                end
            end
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

function medalSuitSDialog:dispose()
    self.medalSuitIds = nil
    self.medalSuitMaxQuality = nil
    self.tv=nil
    self.singleNum = nil
    self.lineH = nil
end


