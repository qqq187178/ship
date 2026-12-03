--荣耀密令奖励预览小面板
kingBattleOrderRewardViewSDialog=smallDialog:new()

function kingBattleOrderRewardViewSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=600
    nc.dialogHeight=700
    nc.tv = nil
    return nc
end

function kingBattleOrderRewardViewSDialog:init(layerNum,callBack)
    self.isTouch=nil
    self.layerNum=layerNum
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("kingBattle_smallBg.png", CCRect(7,70,524,10),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local titleLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),G_t4)
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 23))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)

    local closeBtnItem = GetButtonItem("kingBattle_btnClose.png", "kingBattle_btnClose.png", "kingBattle_btnClose.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(self.dialogWidth-30,self.dialogHeight-23))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    closeBtn:setPosition(0,0)
    self.bgLayer:addChild(closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)


    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if callBack then
            callBack()
        end
        self:close()
    end
    local sureItem = GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",sureHandler,nil,getlocal("ac_ryml_rewardView_btn"),G_getLS(20,16))
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    local sureBtn = CCMenu:createWithItem(sureItem)
    sureBtn:setPosition(ccp(self.dialogWidth*0.5,50))
    sureBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(sureBtn)
  
    local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("kingBattle_order_rwdCell.png",CCRect(0,0,0,0),nilFunc)
    attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,self.dialogHeight-160))
    attBg:setAnchorPoint(ccp(0.5,0))
    attBg:setPosition(ccp(self.dialogWidth/2,100))
    attBg:setOpacity(0)
    dialogBg:addChild(attBg)

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth - 10,attBg:getContentSize().height),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.tv:setPosition(ccp(5,attBg:getPositionY()))
    dialogBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    --以下代码处理上下遮挡层
    local function forbidClick()
        
    end
    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
    topforbidSp:setTouchPriority(-(layerNum-1)*20-3)

    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
    bottomforbidSp:setTouchPriority(-(layerNum-1)*20-3)

    local tvY=self.tv:getPositionY()
    local topHeight=self.bgSize.height-tvY-self.tv:getViewSize().height

    topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,(G_VisibleSizeHeight-self.bgSize.height)/2+topHeight))
    topforbidSp:setAnchorPoint(ccp(0,1))
    topforbidSp:setPosition(0,G_VisibleSizeHeight)
    self.dialogLayer:addChild(topforbidSp,3)

    bottomforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,(G_VisibleSizeHeight- self.bgSize.height)/2 + tvY))
    bottomforbidSp:setAnchorPoint(ccp(0,0))
    bottomforbidSp:setPosition(0,0)
    self.dialogLayer:addChild(bottomforbidSp,4)
    topforbidSp:setVisible(false)
    bottomforbidSp:setVisible(false)
    --以上代码处理上下遮挡层

    sceneGame:addChild(self.dialogLayer,layerNum)
    self:show()
    return self.dialogLayer
end

function kingBattleOrderRewardViewSDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 2
    elseif fn=="tableCellSizeForIndex" then
        local rewardTb = kingBattleVoApi:getShowList(idx+1)
        local lineNum = math.ceil(SizeOfTable(rewardTb)/5)
        return  CCSizeMake(self.dialogWidth - 10,lineNum * 120 + 40)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rewardTb = kingBattleVoApi:getShowList(idx+1)
        local rewardTip = getlocal("ac_ryml_rewardView_"..(idx+1))
        local lineNum = math.ceil(SizeOfTable(rewardTb)/5)
        local cellW = self.dialogWidth - 10
        local cellH = lineNum * 120 + 30
        local oneSpace = (cellW-40)/5
        local posX,posY = 20 + oneSpace*0.5, cellH
        G_addScale9Sp(cell,ccp(cellW/2,cellH/2),"kingBattle_order_rwdCell.png",CCRect(0,0,0,0),CCSizeMake(cellW-10,cellH-5),{anchorCcp=ccp(0.5,0.5),childNum=0})

        local titleLb=GetTTFLabelWrap(rewardTip,G_t5,CCSizeMake(cellW - 10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)

        local pic = idx > 0 and "kingBattle_order_rwdTitle2.png" or "kingBattle_order_rwdTitle1.png"
        local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName(pic,CCRect(0,0,0,0),function ()end)
        titleBg:setContentSize(CCSizeMake(cellW-10,40))
        titleBg:setAnchorPoint(ccp(0.5, 1))
        titleBg:setPosition(cellW/2, posY)
        cell:addChild(titleBg)

        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(15,titleBg:getContentSize().height*0.5)
        titleBg:addChild(titleLb)
        -- if idx > 0 then
        --     titleLb:setColor(G_ColorYellow2)
        -- end

        posY = posY - 30 - 60
        local function showTip()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
                return true
            end
            return false
        end
        
        local index = 1
        for k,v in pairs(rewardTb) do
            G_addItem(cell, self.layerNum, ccp(posX,posY), 80, v, {showFdj=v.type=="p", callFun=showTip, isShowNum=true, touchNum=2,anchorCcp=ccp(0.5,0.5)})
            if index == 5 then
                posY = posY - 110
                posX = 20 + oneSpace*0.5
                index = 1
            else
                posX = posX + oneSpace
                index = index + 1
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function kingBattleOrderRewardViewSDialog:initTableView()
    
end

function kingBattleOrderRewardViewSDialog:dispose()
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.isTouch=nil
    self.layerNum=nil
    self.tv = nil
    self = nil
end
