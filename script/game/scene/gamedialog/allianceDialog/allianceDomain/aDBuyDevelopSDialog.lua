--公海领地发展值补满小面板
aDBuyDevelopSDialog=smallDialog:new()
function aDBuyDevelopSDialog:new(buyCallback)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.buyCallback = buyCallback

    nc.dialogWidth = 530
    nc.dialogHeight=400

    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage2.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainMiniMap.plist")
    return nc
end

function aDBuyDevelopSDialog:init(layerNum)
  self.layerNum=layerNum
  local function nilFunc()
  end

  local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
  dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
  self.bgLayer=dialogBg

  self.dialogLayer=CCLayer:create()
  self.dialogLayer:addChild(self.bgLayer,2)
  self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
  self.dialogLayer:setBSwallowsTouches(true)
  self:show()

  local function close()
    PlayEffect(audioCfg.mouseClick)
    return self:close()
  end
  local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
  closeBtnItem:setPosition(0,0)
  closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
  self.closeBtn = CCMenu:createWithItem(closeBtnItem)
  self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
  self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
  dialogBg:addChild(self.closeBtn)

  local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

  local titleLb=GetTTFLabel(getlocal("dialog_title_prompt"),titleFontSize)
  titleLb:setColor(titleFontColor)
  titleLb:setAnchorPoint(ccp(0.5,0.5))
  titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
  dialogBg:addChild(titleLb)
  
  local fontSize = 20
  local buyNum,costGem,costPoint = allianceDomainVoApi:getBuyDevelopCost()
  local tipLb = GetTTFLabelWrap(getlocal("allianceDomain_buyDevelop",{buyNum}),fontSize,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
  tipLb:setAnchorPoint(ccp(0.5,0.5))
  self.bgLayer:addChild(tipLb)
  tipLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight/2))

  local btnMenu = CCMenu:create()
  local function onSelectLeft()
      if(playerVoApi:getGems()>=costGem)then
          local function buyCallBack()
              local func = self.buyCallback
              self:close()
              func()
          end
          allianceDomainVoApi:buyDevelopByType(buyCallBack,1,costGem)--使用钻石
      else
          GemsNotEnoughDialog(nil,nil,costGem - playerVoApi:getGems(),self.layerNum + 1,costGem)
      end
  end
  local leftItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectLeft,nil,nil,nil)
  
  local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
  gemIcon:setScale(1.2)
  gemIcon:setPosition(ccp(40,leftItem:getContentSize().height/2))
  leftItem:addChild(gemIcon)

  local gemLb = GetTTFLabelWrap(tostring(costGem),25,CCSizeMake(leftItem:getContentSize().width-40-gemIcon:getContentSize().width*1.2/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  gemLb:setAnchorPoint(ccp(0,0.5))
  gemLb:setPosition(ccp(gemIcon:getPositionX()+gemIcon:getContentSize().width*0.75/2+10,leftItem:getContentSize().height/2))
  leftItem:addChild(gemLb)

  local function onSelectRight()
    if allianceVoApi:getAlliancePoint()<costPoint then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8042"),28)
        do return end
    end
    local function buyCallBack()
        local func = self.buyCallback
        self:close()
        func()
    end
    allianceDomainVoApi:buyDevelopByType(buyCallBack,2,costPoint)--使用军团资金
  end
  local rightItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onSelectRight,nil,nil,25)

  local pointIcon=CCSprite:createWithSpriteFrameName("aD_alliancePoint.png")
  pointIcon:setScale(1.3)
  pointIcon:setPosition(ccp(40,rightItem:getContentSize().height/2))
  rightItem:addChild(pointIcon)

  local pointLb = GetTTFLabelWrap(tostring(costPoint),25,CCSizeMake(rightItem:getContentSize().width-40-pointIcon:getContentSize().width*1.3/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  pointLb:setAnchorPoint(ccp(0,0.5))
  pointLb:setPosition(ccp(pointIcon:getPositionX()+pointIcon:getContentSize().width*1.3/2+10,rightItem:getContentSize().height/2))
  rightItem:addChild(pointLb)

  btnMenu:addChild(leftItem)
  btnMenu:addChild(rightItem)
  btnMenu:alignItemsHorizontallyWithPadding(50)
  btnMenu:setTouchPriority(-(self.layerNum-1)*20-2)
  btnMenu:setAnchorPoint(ccp(0.5,0.5))
  btnMenu:setPosition(ccp(self.dialogWidth/2,60))
  self.bgLayer:addChild(btnMenu)

  local function close()
    PlayEffect(audioCfg.mouseClick)
    return self:close()
  end
  --遮罩层
  local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
  touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
  touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
  touchDialogBg:setOpacity(180)
  touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:addChild(touchDialogBg,1)
      
  sceneGame:addChild(self.dialogLayer,layerNum)
  self.dialogLayer:setPosition(ccp(0,0))
end

function aDBuyDevelopSDialog:dispose()
  self.buyCallback = nil
  -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceDomain/allianceDomainImage2.plist")
  -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/allianceDomainImage2.png")
end




