aiShowRewardDialog = smallDialog:new()

function aiShowRewardDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.heroIconTb = {}
    return nc
end

function aiShowRewardDialog:init(layerNum,rdTb,desc)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.rdTb=rdTb

    local sizeH=#self.rdTb<3 and 300 or 550
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, sizeH)

    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    local maskH=(G_SH-self.bgSize.height)*0.5
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(self.bgSize.width,maskH))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.bgSize.width/2,self.bgSize.height)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(self.bgSize.width,maskH))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(self.bgSize.width/2,0)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_jjhd_award"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    local function close()
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.bgSize.width - 3, self.bgSize.height+2)
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local addH=0
    if desc then
        local descLb = GetTTFLabelWrap(desc,G_getLS(22,18),CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(10,self.bgSize.height-80)
        self.bgLayer:addChild(descLb)
        descLb:setColor(G_subTitleColor)
        addH=-35
    end

    self.tvH=math.ceil(#self.rdTb/2)*100
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(visibleSizeWidth,self.bgSize.height-90+addH-80),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)


    local function sureFun()
        self:close()
    end
    local btnItem2=GetButtonItem("ac_common_btn7.png","ac_common_btn8.png","ac_common_btn8.png",sureFun,2,getlocal("confirm"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    -- btnItem2:setScale(0.8)
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.5,5))
    self.bgLayer:addChild(btn2)
end

function aiShowRewardDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bgSize.width,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    for k,v in pairs(self.rdTb) do
        local iconW = 80
        local sx=10+iconW*0.5 +((k-1)%2)*(self.bgSize.width*0.5 - 5)
        local sy=self.tvH-(math.ceil(k/2)-1)*100 - iconW*0.5

        local icon = G_getItemIcon(v,iconW-10,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,nil,iconW)
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(icon)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(sx, sy)

        aiTroopsVoApi:checkIcon(icon, v.key)

        local fontSize=G_getLS(22,16)
        local lbw = self.bgSize.width*0.5 - iconW - 15
        local nameLb = GetTTFLabelWrap(v.name,fontSize,CCSizeMake(lbw,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setPosition(ccp(sx+iconW*0.5+5,sy+iconW*0.5))
        cell:addChild(nameLb)

        local numLb = GetTTFLabelWrap("x"..v.num,fontSize,CCSizeMake(lbw,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        numLb:setAnchorPoint(ccp(0,1))
        numLb:setPosition(ccp(nameLb:getPositionX(),nameLb:getPositionY()-math.max(iconW-numLb:getContentSize().height,nameLb:getContentSize().height+5)))
        cell:addChild(numLb)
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

