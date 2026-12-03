--公海领地选择特殊矿的刷新品质
aDPlayColorSDialog=smallDialog:new()
function aDPlayColorSDialog:new(buildId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.refreshCallBack = nil
    self.buildId = buildId
    self.firstIndex = nil--队列中最下面的颜色索引
    self.firstIndex2 = nil--队列中最下面的颜色索引
    self.dialogWidth = 530
    self.dialogHeight=400
    self.picTb = {"aD_white.png","aD_green.png","aD_blue.png","aD_purple.png","aD_orange.png"}
    self.showTb = {}
    self.showTb2 = {}
    self.posTb = {}
    self.posTb2 = {}
    self.bg = nil
    self.posJianGe = 100--两个图标之间的间隔
    self.loadTimer = nil
    self.loadTimer2 = nil
    self.turnNum = 0--转动圈数
    self.turnNum2 = 0--转动圈数
    self.refreshTimeLb = nil
    self.refreshGold = nil
    return nc
end

function aDPlayColorSDialog:init(layerNum,callBack)
  self.layerNum=layerNum
  self.refreshCallBack = callBack
  local function nilFunc()
  end

  local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
  dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
  dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
  self.bgLayer=dialogBg

  self.dialogLayer=CCLayer:create()
  self.dialogLayer:addChild(self.bgLayer,2)
  self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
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

  local titleLb=GetTTFLabel(getlocal("dailyTaskFlush"),titleFontSize)
  titleLb:setColor(titleFontColor)
  titleLb:setAnchorPoint(ccp(0.5,0.5))
  titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
  dialogBg:addChild(titleLb)

  local bgW,bgH = self.dialogWidth-4,150
  local bgY = self.dialogHeight/2+40
  self.bg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),nilFunc)
  self.bg:setContentSize(CCSize(bgW,bgH))
  self.bg:setPosition(ccp(self.dialogWidth/2,bgY))
  dialogBg:addChild(self.bg,1)
  
  --铀矿
  local buildIcon = allianceDomainVoApi:getBuildingIconByTypeAndLv(4)
  local buildSp = CCSprite:createWithSpriteFrameName(buildIcon)
  buildSp:setAnchorPoint(ccp(0.5,0.5))
  buildSp:setScale(60/math.max(buildSp:getContentSize().width,buildSp:getContentSize().height))
  buildSp:setPosition(ccp(self.dialogWidth/2 - 100,bgY))
  dialogBg:addChild(buildSp,3)

  --天然气
  buildIcon = allianceDomainVoApi:getBuildingIconByTypeAndLv(5)
  local buildSp2 = CCSprite:createWithSpriteFrameName(buildIcon)
  buildSp2:setAnchorPoint(ccp(0.5,0.5))
  buildSp2:setScale(60/math.max(buildSp2:getContentSize().width,buildSp2:getContentSize().height))
  buildSp2:setPosition(ccp(self.dialogWidth/2 + 100,bgY))
  dialogBg:addChild(buildSp2,4)

  local clipper=CCClippingNode:create()
  clipper:setContentSize(CCSize(bgW,bgH))
  dialogBg:addChild(clipper,2)
  clipper:setPosition(ccp(2,bgY-bgH/2))


  local posY = bgH/2 - self.posJianGe * 2
  local colorLen = SizeOfTable(self.picTb)
  for i=1,colorLen do
    local colorBg = CCSprite:createWithSpriteFrameName(self.picTb[i])
    colorBg:setAnchorPoint(ccp(0.5,0))
    table.insert(self.posTb,ccp(bgW/2 - 100,posY - colorBg:getContentSize().height/2))
    colorBg:setPosition(self.posTb[i])
    clipper:addChild(colorBg,i)
    table.insert(self.showTb,{i,colorBg})

    local colorBg2 = CCSprite:createWithSpriteFrameName(self.picTb[i])
    colorBg2:setAnchorPoint(ccp(0.5,0))
    table.insert(self.posTb2,ccp(bgW/2 + 100,posY - colorBg2:getContentSize().height/2))
    colorBg2:setPosition(self.posTb2[i])
    clipper:addChild(colorBg2,colorLen + i)
    table.insert(self.showTb2,{i,colorBg2})

    posY = posY + self.posJianGe
  end
  local buildVo = allianceDomainVoApi:getMaxLvBuildingVoByType(4)
  local buildVo2 = allianceDomainVoApi:getMaxLvBuildingVoByType(5)
  self.firstIndex = buildVo.color - 2
  self.firstIndex2 = buildVo2.color - 2
  if self.firstIndex < 1 then
    self.firstIndex = colorLen + self.firstIndex
  end
  if self.firstIndex2 < 1 then
    self.firstIndex2 = colorLen + self.firstIndex2
  end
  -- print("~~~~~~~~~~~buildColor1: ", buildVo.color, self.firstIndex, colorLen)
  -- print("~~~~~~~~~~~buildColor2: ", buildVo2.color, self.firstIndex2, colorLen)
  while self.showTb[1][1]~=self.firstIndex do
    local colorTb = table.remove(self.showTb,1)
    table.insert(self.showTb,colorTb)
  end

  while self.showTb2[1][1]~=self.firstIndex2 do
    local colorTb = table.remove(self.showTb2,1)
    table.insert(self.showTb2,colorTb)
  end

  for i=1,colorLen do
    -- print("铀矿： ",self.showTb[i][1])
    -- print("天然气矿： ",self.showTb2[i][1])
    self.showTb[i][2]:setPosition(self.posTb[i])
    self.showTb2[i][2]:setPosition(self.posTb2[i])
  end

  local stencil=CCDrawNode:getAPolygon(CCSize(bgW,bgH),1,1)
  stencil:setAnchorPoint(ccp(0,0))
  stencil:setPosition(0,0)
  clipper:setStencil(stencil) --遮罩

  

  local function refreshCall()
    local buildVo = allianceDomainVoApi:getMaxLvBuildingVoByType(4)
    local buildVo2 = allianceDomainVoApi:getMaxLvBuildingVoByType(5)
    self.firstIndex = buildVo.color - 2
    self.firstIndex2 = buildVo2.color - 2

    if self.firstIndex < 1 then
      self.firstIndex = colorLen + self.firstIndex
    end

    if self.firstIndex2 < 1 then
      self.firstIndex2 = colorLen + self.firstIndex2
    end
    -- print("~~~~~~~~~~~buildColor1: ", buildVo.color, self.firstIndex, colorLen)
    -- print("~~~~~~~~~~~buildColor2: ", buildVo2.color, self.firstIndex2, colorLen)
    self:moveColor()
    self:moveColor2()
    self:updateRefresh()
  end

  local btnMenu = CCMenu:create()
  local function onClick()
    allianceDomainVoApi:refreshResource(refreshCall,self.layerNum+1)
  end
  local refreshItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClick,nil,getlocal("dailyTaskFlush"),24,11)
  local lb=tolua.cast(refreshItem:getChildByTag(11),"CCLabelTTF")
  if(lb)then
      lb:setColor(ccc3(205,253,255))
  end
  btnMenu:addChild(refreshItem)

  local function sureCall()
    if self.refreshCallBack then
      self.refreshCallBack()
    end
    self:close()
  end
  
  local function sureCallBack(selectedNotTipAgain)
    if selectedNotTipAgain == true then
      local dataKey="allianceDomainResRefresh@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
      CCUserDefault:sharedUserDefault():setStringForKey(dataKey,1)
      CCUserDefault:sharedUserDefault():flush()
    end
    allianceDomainVoApi:refreshResourceSure(self.layerNum+1,sureCall)
  end
  local function onSure()
    local dataKey="allianceDomainResRefresh@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if(localData~=nil and localData~="")then
        sureCallBack(false)
    else
        smallDialog:showADResRefreshSureDialog("aD_smallBg.png",CCSizeMake(530,400),CCRect(134,100,2,1),nil,self.layerNum+1,getlocal("dialog_title_prompt"),getlocal("allianceDomain_refreshSureTip"),sureCallBack)
    end
  end

  local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onSure,nil,getlocal("ok"),24,11)
  lb=tolua.cast(sureItem:getChildByTag(11),"CCLabelTTF")
  if(lb)then
      lb:setColor(ccc3(205,253,255))
  end
  btnMenu:addChild(sureItem)

  btnMenu:alignItemsHorizontallyWithPadding(50)
  btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
  btnMenu:setAnchorPoint(ccp(0.5,0.5))
  btnMenu:setPosition(ccp(self.dialogWidth/2,60))
  self.bgLayer:addChild(btnMenu)

  self.refreshTimeLb = GetTTFLabel("",20)
  self.refreshTimeLb:setAnchorPoint(ccp(0.5,0.5))
  self.refreshTimeLb:setPosition(ccp(150, 100))
  dialogBg:addChild(self.refreshTimeLb)

  self.refreshGold=CCSprite:createWithSpriteFrameName("IconGold.png")
  self.refreshGold:setAnchorPoint(ccp(0.5,0.5))
  self.refreshGold:setPosition(ccp(150,120))
  dialogBg:addChild(self.refreshGold)
  self:updateRefresh()

  local function nilFunc()
    PlayEffect(audioCfg.mouseClick)
    return self:close()
  end
  --遮罩层
  local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
  touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
  touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
  touchDialogBg:setOpacity(180)
  touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:addChild(touchDialogBg,1)
      
  sceneGame:addChild(self.dialogLayer,layerNum)
  self.dialogLayer:setPosition(ccp(0,0))
end


function aDPlayColorSDialog:updateRefresh()
    if self.refreshTimeLb == nil then
        do return end
    end

    local freeNum = allianceDomainVoApi:getFreeRefreshTime()
    if freeNum > 0 then
        self.refreshGold:setVisible(false)
        self.refreshTimeLb:setString(getlocal("allianceDomain_refresh_num",{freeNum}))
        self.refreshTimeLb:setPosition(ccp(150,120))
    else
        local cost = allianceDomainVoApi:getRefreshCost()
        self.refreshGold:setVisible(true)
        self.refreshTimeLb:setString(tostring(cost))
        self.refreshTimeLb:setPosition(ccp(150+self.refreshTimeLb:getContentSize().width/2,120))
        self.refreshGold:setPosition(ccp(150-self.refreshGold:getContentSize().width/2,120))
    end
end

function aDPlayColorSDialog:moveColor()
  if self.loadTimer~=nil then
      CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.loadTimer)
  end

  local function loadTickHandler()
    local colorLen = SizeOfTable(self.picTb)

    local colorTb = table.remove(self.showTb,1)
    local colorBg = colorTb[2]
    colorBg:stopAllActions()
    colorBg:setPosition(self.posTb[colorLen])

    table.insert(self.showTb,colorTb)

    
    for i=1,colorLen-1 do
      local colorBg = self.showTb[i][2]
      colorBg:stopAllActions()
      colorBg:setPosition(self.posTb[i+1])
      local moveTo = CCMoveTo:create(0.2,self.posTb[i])
      colorBg:runAction(moveTo)
    end
    
    self.turnNum = self.turnNum + 1
    if self.loadTimer~=nil and self.turnNum > 2 and self.showTb[1][1] == self.firstIndex then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.loadTimer)
        self.turnNum = 0
        if self.refreshCallBack then
          self.refreshCallBack()
        end
    end
  end
  self.loadTimer=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(loadTickHandler,0.2,false)
end

function aDPlayColorSDialog:moveColor2()
  if self.loadTimer2~=nil then
      CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.loadTimer2)
  end

  local function loadTickHandler2()
    local colorLen = SizeOfTable(self.picTb)

    local colorTb = table.remove(self.showTb2,1)
    local colorBg = colorTb[2]
    colorBg:stopAllActions()
    colorBg:setPosition(self.posTb2[colorLen])

    table.insert(self.showTb2,colorTb)

    
    for i=1,colorLen-1 do
      local colorBg = self.showTb2[i][2]
      colorBg:stopAllActions()
      colorBg:setPosition(self.posTb2[i+1])
      local moveTo = CCMoveTo:create(0.2,self.posTb2[i])
      colorBg:runAction(moveTo)
    end
    
    self.turnNum2 = self.turnNum2 + 1
    if self.loadTimer2~=nil and self.turnNum2 > 2 and self.showTb2[1][1] == self.firstIndex2 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.loadTimer2)
        self.turnNum2 = 0
        if self.refreshCallBack then
          self.refreshCallBack()
        end
    end
  end
  self.loadTimer2=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(loadTickHandler2,0.2,false)
end

function aDPlayColorSDialog:dispose()
    if self.loadTimer~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.loadTimer)
    end
    
    if self.loadTimer2~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.loadTimer2)
    end
    self.refreshCallBack = nil
    self.buildId = nil
    self.firstIndex = nil--队列中最下面的颜色索引
    self.firstIndex2 = nil--队列中最下面的颜色索引
    self.dialogWidth = nil
    self.dialogHeight=nil
    self.picTb = nil
    self.showTb = nil
    self.showTb2 = nil
    self.posTb = nil
    self.posTb2 = nil
    self.bg = nil
    self.posJianGe = nil--两个图标之间的间隔
    self.loadTimer = nil
    self.loadTimer2 = nil
    self.turnNum = nil--转动圈数
    self.turnNum2 = nil--转动圈数
    self.refreshTimeLb = nil
    self.refreshGold = nil
end




