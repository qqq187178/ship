--奖励预览小面板
acDbzbRewardDialog=smallDialog:new()

function acDbzbRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=600
    nc.dialogHeight=700
    nc.tv = nil
    return nc
end

function acDbzbRewardDialog:init(layerNum,callBack)
    self.isTouch=nil
    self.layerNum=layerNum
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),nilFunc)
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

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-10,self.dialogHeight-closeBtnItem:getContentSize().height-10))
    self.bgLayer:addChild(closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)


    -- local function sureHandler()
    --     PlayEffect(audioCfg.mouseClick)
    --     if callBack then
    --         callBack()
    --     end
    --     self:close()
    -- end
    -- local sureItem = GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",sureHandler,nil,getlocal("ac_ryml_rewardView_btn"),G_getLS(20,16))
    -- sureItem:setAnchorPoint(ccp(0.5,0.5))
    -- local sureBtn = CCMenu:createWithItem(sureItem)
    -- sureBtn:setPosition(ccp(self.dialogWidth*0.5,50))
    -- sureBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    -- self.bgLayer:addChild(sureBtn)
  
    local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(0,0,0,0),nilFunc)
    attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,self.dialogHeight-160))
    attBg:setAnchorPoint(ccp(0.5,0))
    attBg:setPosition(ccp(self.dialogWidth/2,100))
    attBg:setOpacity(0)
    dialogBg:addChild(attBg)

    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg()
    self.rdTb1 = FormatItem(cfg.rewardShow1, true, true)
    self.rdTb2 = FormatItem(cfg.rewardShow2, true, true)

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

function acDbzbRewardDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 2
    elseif fn=="tableCellSizeForIndex" then
        local rewardTb = self["rdTb"..(idx+1)]
        local lineNum = math.ceil(SizeOfTable(rewardTb)/5)
        return  CCSizeMake(self.dialogWidth - 10,lineNum * 120 + 40)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rewardTb = self["rdTb"..(idx+1)]
        local rewardTip = getlocal("ac_dbzb_tab3_box"..(idx+1))
        local lineNum = math.ceil(SizeOfTable(rewardTb)/5)
        local cellW = self.dialogWidth - 10
        local cellH = lineNum * 120 + 30
        local oneSpace = (cellW-40)/5
        local posX,posY = 20 + oneSpace*0.5, cellH
        G_addScale9Sp(cell,ccp(cellW/2,cellH/2),"newUI_bkg6.png",CCRect(0,0,0,0),CCSizeMake(cellW,cellH-5),{anchorCcp=ccp(0.5,0.5),childNum=0})

        local titleLb=GetTTFLabelWrap(rewardTip,G_t5,CCSizeMake(cellW - 10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)

        local pic = idx > 0 and "ac_dbzb_ryreward.png" or "ac_dbzb_jpreward.png"
        local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName(pic,CCRect(0,0,0,0),function ()end)
        titleBg:setContentSize(CCSizeMake(self.bgSize.width-10,40))
        titleBg:setAnchorPoint(ccp(0, 1))
        titleBg:setPosition(0, posY)
        cell:addChild(titleBg)

        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(5,titleBg:getContentSize().height*0.5)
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
            local rewardSp,scale=G_getItemIcon(v,80,true,self.layerNum,showTip,nil,nil,nil,nil,true,80)
            rewardSp:setAnchorPoint(ccp(0.5,0.5))
            rewardSp:setPosition(ccp(posX,posY))
            cell:addChild(rewardSp)
            rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
            if index == 5 then
                posY = posY - 120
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

function acDbzbRewardDialog:dispose()
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.isTouch=nil
    self.layerNum=nil
    self.tv = nil
    self = nil
end
