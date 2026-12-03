medalListView={} -- 普通任务页签

function medalListView:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.selectIndex = nil
    self.listBkg = nil
    self.direct = 1--弹框方向 1 向上 2 向下
    self.bgLayer = nil
    return nc;

end

function medalListView:create(callFun,layerNum,defaultIdx,idTb,listPriority,direct)
    self.selectIndex = defaultIdx
    local bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.callFun=callFun
    self.idTb=idTb
    if direct then
        self.direct = direct
    end

    local sx=0

    local function touchHandler()
        self.tv:setVisible(false)
        self.tvBg:setPosition(ccp(9999,0))
        self.topSp:setPosition(ccp(9999,0))
        self.bottomSp:setPosition(ccp(9999,0))
        self.touchMask:setPosition(ccp(9999,0))  
    end
    local touchMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchHandler)
    touchMask:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchMask:setAnchorPoint(ccp(0,0))
    touchMask:setPosition(ccp(9999,0))
    touchMask:setOpacity(0)
    sceneGame:addChild(touchMask,self.layerNum)
    touchMask:setTouchPriority(-(self.layerNum-1)*20-12)
    touchMask:setIsSallow(true)
    self.touchMask=touchMask

    local function clkHandler(tag,object)
        local posTb
        if self.direct == 1 then
            posTb = bgLayer:convertToWorldSpace(ccp(sx-4,self.listBkg:getContentSize().height+2))
        else
            posTb = bgLayer:convertToWorldSpace(ccp(sx-4,-self.tvBg:getContentSize().height-2))
        end
        print("localToGlobal............",posTb.x,posTb.y)
        if self.tvBg:getPositionX()==9999 then
            self.tvBg:setPosition(posTb)
            self.topSp:setPosition(ccp(0,posTb.y+self.tvH))
            self.bottomSp:setPosition(ccp(0,posTb.y))
            self.touchMask:setPosition(ccp(0,0))
            self.tv:setVisible(true)
        else
            self.tv:setVisible(false)
            self.tvBg:setPosition(ccp(9999,0))
            self.topSp:setPosition(ccp(9999,0))
            self.bottomSp:setPosition(ccp(9999,0))
            self.touchMask:setPosition(ccp(9999,0))  
        end
    end
    self.listBkg=LuaCCSprite:createWithSpriteFrameName("medal_fuben_selected.png",clkHandler)
    self.listBkg:setPosition(ccp(sx,0))
    self.listBkg:setAnchorPoint(ccp(0,0))
    self.listBkg:setTouchPriority(listPriority)
    self.listBkg:setTag(10)
    bgLayer:addChild(self.listBkg)

    self.tvW=self.listBkg:getContentSize().width
    local selectLb = GetTTFLabelWrap(getlocal("check_point_title",{self.selectIndex}),G_getLS(20,16),CCSizeMake(self.tvW*0.4,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    selectLb:setAnchorPoint(ccp(0,0.5))
    selectLb:setPosition(ccp(10,self.listBkg:getContentSize().height/2))
    self.listBkg:addChild(selectLb)
    selectLb:setTag(2)

    self:updateSelected()

    local btn,menu,lb=G_getBtn("medal_fuben_triangle.png","medal_fuben_triangle.png",clkHandler,"",25,layerNum,self.listBkg)
    btn:setAnchorPoint(ccp(1,0.5))
    menu:setPosition(ccp(self.listBkg:getContentSize().width-6,self.listBkg:getContentSize().height/2))

    self.cellLen=SizeOfTable(self.idTb)
    self.tvH=math.min(40*self.cellLen,400)

    self.tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("medal_fuben_box.png",CCRect(24,24,2,2),function ()end)
    self.tvBg:setTouchPriority(-(layerNum-1)*20-1)
    self.tvBg:setContentSize(CCSizeMake(self.tvW+8,self.tvH+8))
    self.tvBg:setAnchorPoint(ccp(0,0))
    self.tvBg:setPosition(ccp(9999,0))
    -- tvBg:setIsSallow(true)
    sceneGame:addChild(self.tvBg,self.layerNum+1)
    
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-13)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setPosition(ccp(4,4))
    self.tvBg:addChild(self.tv)
    self.tv:setVisible(false)

    local touchMask_top = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchHandler)
    touchMask_top:setContentSize(CCSizeMake(G_VisibleSizeWidth,300))
    touchMask_top:setAnchorPoint(ccp(0,0))
    touchMask_top:setPosition(ccp(9999,0))
    touchMask_top:setOpacity(0)
    sceneGame:addChild(touchMask_top,self.layerNum)
    touchMask_top:setTouchPriority(-(self.layerNum-1)*20-13)
    touchMask_top:setIsSallow(true)
    self.topSp=touchMask_top

    local touchMask_bottom = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchHandler)
    touchMask_bottom:setContentSize(CCSizeMake(G_VisibleSizeWidth,300))
    touchMask_bottom:setAnchorPoint(ccp(0,1))
    touchMask_bottom:setPosition(ccp(9999,0))
    touchMask_bottom:setOpacity(0)
    sceneGame:addChild(touchMask_bottom,self.layerNum)
    touchMask_bottom:setTouchPriority(-(self.layerNum-1)*20-13)
    touchMask_bottom:setIsSallow(true)
    self.bottomSp=touchMask_bottom

    self.bgLayer = bgLayer
    return bgLayer
end

function medalListView:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.tvW,40)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local chapterIndex = idx+1
    local bgName
    if chapterIndex == self.selectIndex then
        bgName = "medal_fuben_selected.png"
    else
        bgName = "medal_fuben_unselected.png"
    end
    local function clkFun()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if self.idTb and self.idTb[chapterIndex] and self.idTb[idx+1]>=0 then
                local flag = true
                if self.callFun then
                    local returnFlag = self.callFun(chapterIndex)
                    if returnFlag and returnFlag == -1 then
                        flag = false
                    end
                end
                if flag == true then
                    self.selectIndex = chapterIndex
                    if self.tv then
                        self.tv:reloadData()
                    end
                    self:updateSelected()
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage12013"),30)
            end
            self.tv:setVisible(false)
            self.tvBg:setPosition(ccp(9999,0))
            self.topSp:setPosition(ccp(9999,0))
            self.bottomSp:setPosition(ccp(9999,0))
            self.touchMask:setPosition(ccp(9999,0)) 
        end
    end
    local itemBkg=LuaCCScale9Sprite:createWithSpriteFrameName(bgName,CCRect(144, 19, 2, 2),clkFun)
    itemBkg:setContentSize(CCSizeMake(self.tvW,40))
    itemBkg:setPosition(ccp(0,0))
    itemBkg:setAnchorPoint(ccp(0,0))
    itemBkg:setTouchPriority(-(self.layerNum-1)*20-12)
    cell:addChild(itemBkg)
    
    
    if self.idTb and self.idTb[chapterIndex] then
        local posY = itemBkg:getContentSize().height/2
        local descLb = GetTTFLabelWrap(getlocal("check_point_title",{chapterIndex}),G_getLS(20,16),CCSizeMake(self.tvW*0.4,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(ccp(10,posY))
        itemBkg:addChild(descLb)
        local passNum = self.idTb[idx+1]
        if passNum == -1 then
            local lockSp = CCSprite:createWithSpriteFrameName("medal_lock.png")
            lockSp:setAnchorPoint(ccp(0.5,0.5))
            lockSp:setPosition(self.tvW - 100,posY)
            itemBkg:addChild(lockSp)
        else
            local startX = self.tvW - 140
            for i=1,3 do
                local starSp
                if i <= passNum then
                    starSp = CCSprite:createWithSpriteFrameName("medal_star_2.png")
                else
                    starSp = CCSprite:createWithSpriteFrameName("medal_star_1.png")
                end
                starSp:setAnchorPoint(ccp(0.5,0.5))
                starSp:setPosition(startX + (i - 1) * 40,posY)
                itemBkg:addChild(starSp)
            end
        end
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


function medalListView:updateSelected()
    if self.idTb and self.idTb[self.selectIndex] and self.listBkg then
        local contentBg = tolua.cast(self.listBkg:getChildByTag(1),"CCSprite")
        local selectLb = tolua.cast(self.listBkg:getChildByTag(2),"CCLabelTTF")
        if selectLb then
            selectLb:setString(getlocal("check_point_title",{self.selectIndex}))
        end
        
        if contentBg then
            contentBg:removeFromParentAndCleanup(true)
            contentBg = nil
        end
        contentBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        contentBg:setAnchorPoint(ccp(0.5,0.5))
        contentBg:setContentSize(self.listBkg:getContentSize())
        contentBg:setPosition(getCenterPoint(self.listBkg))
        self.listBkg:addChild(contentBg)
        contentBg:setTag(1)
        contentBg:setOpacity(0)

        local posY = contentBg:getContentSize().height/2
        local passNum = self.idTb[self.selectIndex]
        if passNum == -1 then
            local lockSp = CCSprite:createWithSpriteFrameName("medal_lock.png")
            lockSp:setAnchorPoint(ccp(0.5,0.5))
            lockSp:setPosition(contentBg:getContentSize().width - 100,posY)
            contentBg:addChild(lockSp)
        else
            local startX = contentBg:getContentSize().width - 140
            for i=1,3 do
                local starSp
                if i <= passNum then
                    starSp = CCSprite:createWithSpriteFrameName("medal_star_2.png")
                else
                    starSp = CCSprite:createWithSpriteFrameName("medal_star_1.png")
                end
                starSp:setAnchorPoint(ccp(0.5,0.5))
                starSp:setPosition(startX + (i - 1) * 40,posY)
                contentBg:addChild(starSp)
            end
        end
    end 
end

function medalListView:dispose()
    if self.touchMask then
        self.touchMask:removeFromParentAndCleanup(true)
        self.touchMask = nil
    end
    if self.tvBg then
        self.tvBg:removeAllChildrenWithCleanup(true)
        self.tvBg:removeFromParentAndCleanup(true)
        self.tvBg = nil
    end

    if self.topSp then
        self.topSp:removeFromParentAndCleanup(true)
        self.topSp = nil
    end

    if self.bottomSp then
        self.bottomSp:removeFromParentAndCleanup(true)
        self.bottomSp = nil
    end
    if self.listBkg then
        self.listBkg:removeAllChildrenWithCleanup(true)
        self.listBkg:removeFromParentAndCleanup(true)
        self.listBkg = nil
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self.tv = nil
    self.selectIndex = nil
    self.direct = nil
end
