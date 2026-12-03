--公海领地控制台面板
aDControlDialog=smallDialog:new()
function aDControlDialog:new(bid,data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogWidth = 530
    self.dialogHeight = allianceDomainVoApi:checkIsDomainWarStart()==true and 710 or 670

    self.buildId=bid -- 建筑ID
    self.buildType = 3--建筑类型

    self.gemIcon = nil
    self.costLb = nil
    self.btnItem = nil
    self.crackCD = nil
    self.icon = nil
    self.energyLb = nil
    self.titleLb = nil
    self.dmgValueLb = nil
    self.hpValueLb = nil
    self.data = data
    G_ap("public/allianceDomain/allianceDomainImage2")
    --地形图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")
    return nc
end

function aDControlDialog:init(layerNum)
  self.layerNum=layerNum
  local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
  local bLevel = 0
  if buildVo then
    bLevel = buildVo.level
    self.buildType = buildVo.type
  end

  if self.buildType == nil then
    do return end
  end
  
  local function nilFunc()
  end

  local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
  dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
  dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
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

  self.titleLb=GetTTFLabel(allianceDomainVoApi:getBuildingNameByType(self.buildType,bLevel),titleFontSize)
  self.titleLb:setColor(titleFontColor)
  self.titleLb:setAnchorPoint(ccp(0.5,0.5))
  self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
  dialogBg:addChild(self.titleLb)


  local buildCfg = allianceDomainVoApi:getBuildingCfgByType(self.buildType)

  local function showInfo()
      PlayEffect(audioCfg.mouseClick)
      local tabStr={"\n",getlocal("allianceDomain_type3_info3"),"\n",getlocal("allianceDomain_type3_info2"),"\n",getlocal("allianceDomain_type3_info1"),"\n"}
      local tabColor={}--{nil,G_ColorYellowPro,nil}
      local td=smallDialog:new()
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22,tabColor,nil,nil,true)
      sceneGame:addChild(dialog,self.layerNum+1) 
  end
  local infoItem = GetButtonItem("aD_infoBtn.png","aD_infoBtnDown.png","aD_infoBtnDown.png",showInfo,11,nil,nil)
  local infoBtn = CCMenu:createWithItem(infoItem)
  infoBtn:setPosition(ccp(50,self.dialogHeight - 46 - 50))
  infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
  self.bgLayer:addChild(infoBtn)

  local buildIcon = allianceDomainVoApi:getBuildingIconByTypeAndLv(self.buildType,buildVo.level)
  local buildSp = CCSprite:createWithSpriteFrameName(buildIcon)
  buildSp:setAnchorPoint(ccp(0.5,0.5))
  -- buildSp:setScale(200/math.max(buildSp:getContentSize().width,buildSp:getContentSize().height))
  buildSp:setPosition(ccp(150,self.dialogHeight - 46 -90))
  self.bgLayer:addChild(buildSp)


  local fontSize,fontColor = 20,ccc3(101,227,254)
  local posX = 250--G_VisibleSizeWidth/2
  local posY = self.dialogHeight - 46 - 40

  --命中
  local icon = CCSprite:createWithSpriteFrameName("aD_icon1.png")
  icon:setPosition(ccp(posX,posY))
  self.bgLayer:addChild(icon)
  local addAccuracy,addEvade = allianceDomainVoApi:getAddAccuracyAndEvade()
  local name,pic = allianceDomainVoApi:getAddValueInfo("accuracy")
  local dmgLb = GetTTFLabel(getlocal(name)..":",fontSize)
  dmgLb:setAnchorPoint(ccp(0,0.5))
  dmgLb:setPosition(posX + icon:getContentSize().width/2,posY)
  self.bgLayer:addChild(dmgLb)
  dmgLb:setColor(fontColor)

  self.dmgValueLb = GetTTFLabel("+"..(string.format("%.2f",addAccuracy * 100)).."%",fontSize)
  self.dmgValueLb:setAnchorPoint(ccp(0,0.5))
  self.dmgValueLb:setPosition(dmgLb:getPositionX() + dmgLb:getContentSize().width,posY)
  self.bgLayer:addChild(self.dmgValueLb)
  self.dmgValueLb:setColor(ccc3(75,226,125))

  posY = posY - 40

  --机动
  icon = CCSprite:createWithSpriteFrameName("aD_icon1.png")
  icon:setPosition(ccp(posX,posY))
  self.bgLayer:addChild(icon)
  local name,pic = allianceDomainVoApi:getAddValueInfo("evade")
  local hpLb = GetTTFLabel(getlocal(name)..":",fontSize)
  hpLb:setAnchorPoint(ccp(0,0.5))
  hpLb:setPosition(posX + icon:getContentSize().width/2,posY)
  self.bgLayer:addChild(hpLb)
  hpLb:setColor(fontColor)

  self.hpValueLb = GetTTFLabel("+"..(string.format("%.2f",addEvade * 100)).."%",fontSize)
  self.hpValueLb:setAnchorPoint(ccp(0,0.5))
  self.hpValueLb:setPosition(hpLb:getPositionX() + hpLb:getContentSize().width,posY)
  self.bgLayer:addChild(self.hpValueLb)
  self.hpValueLb:setColor(ccc3(75,226,125))

  -- 基地坐标
  if self.data then
      posY = posY - 40
      
      icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
      icon:setPosition(ccp(posX,posY))
      self.bgLayer:addChild(icon)
      
      local posNameLb = GetTTFLabel(getlocal("city_info_coordinate")..":",fontSize)
      posNameLb:setAnchorPoint(ccp(0,0.5))
      posNameLb:setPosition(posX + icon:getContentSize().width/2,posY)
      self.bgLayer:addChild(posNameLb)
      posNameLb:setColor(fontColor)

      local posLb = GetTTFLabel("("..self.data.x..","..self.data.y..")",fontSize)
      posLb:setAnchorPoint(ccp(0,0.5))
      posLb:setPosition(posNameLb:getPositionX() + posNameLb:getContentSize().width,posY)
      self.bgLayer:addChild(posLb)
      posLb:setColor(ccc3(75,226,125))
  end

  if allianceDomainVoApi:checkIsDomainWarStart()==true then

      posY = posY - 40
      -- 基地耐久
      icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
      icon:setPosition(ccp(posX,posY))
      self.bgLayer:addChild(icon)
      
      local durableLb = GetTTFLabel(getlocal("allianceDomain_hp")..":",fontSize)
      durableLb:setAnchorPoint(ccp(0,0.5))
      durableLb:setPosition(posX + icon:getContentSize().width/2,posY)
      self.bgLayer:addChild(durableLb)
      durableLb:setColor(fontColor)

      self.durableValueLb = GetTTFLabel("",fontSize)
      self.durableValueLb:setAnchorPoint(ccp(0,0.5))
      self.durableValueLb:setPosition(durableLb:getPositionX() + durableLb:getContentSize().width,posY)
      self.bgLayer:addChild(self.durableValueLb)
      self.durableValueLb:setColor(ccc3(75,226,125))

      if self.data then
          posY = posY - 40
          -- 地形
          icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
          icon:setPosition(ccp(posX,posY))
          self.bgLayer:addChild(icon)
          
          local landType=worldBaseVoApi:getGroundType(self.data.x,self.data.y)
          local seaTypeLb = GetTTFLabel(getlocal("BossBattle_ground"),fontSize)
          seaTypeLb:setAnchorPoint(ccp(0,0.5))
          seaTypeLb:setPosition(posX + icon:getContentSize().width/2,posY)
          self.bgLayer:addChild(seaTypeLb)
          seaTypeLb:setColor(fontColor)

          local seaTypeValueLb = GetTTFLabel(": "..getlocal("world_ground_name_"..landType),fontSize)
          seaTypeValueLb:setAnchorPoint(ccp(0,0.5))
          seaTypeValueLb:setPosition(seaTypeLb:getPositionX() + seaTypeLb:getContentSize().width,posY)
          self.bgLayer:addChild(seaTypeValueLb)
          seaTypeValueLb:setColor(ccc3(75,226,125))

          local function onShowLandType()
              G_showLandType(self.layerNum+1,self.data.x,self.data.y)
          end
          local landTypeInfoItem=GetButtonItem("rebel_desBtn.png","rebel_desBtn_down.png","rebel_desBtn_down.png",onShowLandType)
          landTypeInfoItem:setScale(0.6)
          landTypeInfoItem:setAnchorPoint(ccp(0,0.5))
          landTypeInfoItem:setPosition(seaTypeValueLb:getPositionX() + seaTypeValueLb:getContentSize().width+5,posY)
          local landTypeInfoBtn=CCMenu:createWithItem(landTypeInfoItem)
          landTypeInfoBtn:setPosition(0,0)
          landTypeInfoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
          self.bgLayer:addChild(landTypeInfoBtn)
      end
  end

  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local bottomBg = CCSprite:create("public/allianceDomain/aD_controlBg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  bottomBg:setAnchorPoint(ccp(0.5,0))
  bottomBg:setPosition(ccp(self.dialogWidth/2, 120))
  self.bgLayer:addChild(bottomBg)

  local energyTitle = GetTTFLabel(getlocal("energy"),20)
  energyTitle:setAnchorPoint(ccp(0.5,0))
  energyTitle:setPosition(ccp(bottomBg:getContentSize().width/2,bottomBg:getContentSize().height-38))
  bottomBg:addChild(energyTitle)

  -- local tipLb = GetTTFLabelWrap(getlocal("allianceDomain_eneryTip"),18,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
  -- tipLb:setAnchorPoint(ccp(0.5,1))
  -- tipLb:setPosition(ccp(bottomBg:getContentSize().width/2,bottomBg:getContentSize().height-45))
  -- bottomBg:addChild(tipLb)
  -- tipLb:setColor(ccc3(211,211,211))

  self.icon = CCSprite:createWithSpriteFrameName("aD_enery.png")
  self.icon:setAnchorPoint(ccp(0.5,0.5))
  self.icon:setPosition(ccp(bottomBg:getContentSize().width/2,bottomBg:getContentSize().height/2))
  bottomBg:addChild(self.icon)
  
  
  local maxEnery = allianceDomainVoApi:getMaxEnery(bLevel)
  self.energyLb = GetTTFLabel(getlocal("scheduleChapter",{allianceDomainVoApi:getEnery(),maxEnery}),22)
  self.energyLb:setAnchorPoint(ccp(0.5,0.5))
  self.energyLb:setPosition(ccp(bottomBg:getContentSize().width/2,30))
  bottomBg:addChild(self.energyLb)

  self:update()

  local function addEnery()
      PlayEffect(audioCfg.mouseClick)
      local function addEnerySuccess()
        self:update()
        self:tick(true)--强制刷新
      end
      allianceDomainVoApi:controlCrack(addEnerySuccess)
  end
  self.btnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",addEnery,nil,getlocal("allianceDomain_addEnery"),24,11)
  self.btnItem:setPosition(ccp(self.dialogWidth/2,40))
  local lb = tolua.cast(self.btnItem:getChildByTag(11),"CCLabelTTF")
  if lb then
    lb:setColor(ccc3(205,253,255))
  end
  local btnMenu = CCMenu:createWithItem(self.btnItem)

  if allianceDomainVoApi:checkIsDomainWarStart()==true and self.data then
      self.btnItem:setPosition(ccp(self.dialogWidth/4,40))
      -- 驻防部队按钮
      local function onHelpTroopShop()
          PlayEffect(audioCfg.mouseClick)
          allianceDomainVoApi:ShowTroopListSmallDialog(layerNum+1,self,self.data)
      end
      local helpTroopItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onHelpTroopShop,2,getlocal("alliance_list_check_info"),24,11)
      helpTroopItem:setScale(0.95)
      helpTroopItem:setPosition(ccp(self.dialogWidth*3/4,40))
      btnLb = tolua.cast(helpTroopItem:getChildByTag(11),"CCLabelTTF")
      if btnLb then
          btnLb:setColor(ccc3(205,253,255))
      end 
      btnMenu:addChild(helpTroopItem)
  end

  btnMenu:setPosition(0,0)
  btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
  self.bgLayer:addChild(btnMenu)

  self.gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
  self.gemIcon:setAnchorPoint(ccp(1,0.5))
  self.gemIcon:setPosition(ccp(self.btnItem:getPositionX(),100))
  self.bgLayer:addChild(self.gemIcon)
  self.gemIcon:setVisible(false)

  self.costLb = GetTTFLabel("",20)
  self.costLb:setAnchorPoint(ccp(0,0.5))
  self.costLb:setPosition(ccp(self.btnItem:getPositionX(),100))
  self.bgLayer:addChild(self.costLb)

  self:tick()

  --遮罩层
  local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
  touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
  touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
  touchDialogBg:setOpacity(180)
  touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:addChild(touchDialogBg,1)
      
  sceneGame:addChild(self.dialogLayer,layerNum)
  self.dialogLayer:setPosition(ccp(0,0))

    local function refreshDurableLb(nowDura)
        if self.durableValueLb then
            local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
            local maxDura = allianceDomainVoApi:getBuildMaxDurable(allianceBuid.btype[self.buildId],buildVo.level)
            local showDura = maxDura-nowDura
            self.durableValueLb:setString(showDura.."/"..maxDura)
            if showDura<=0 then
                self.durableValueLb:setColor(G_ColorRed)
            end
        end
    end
    allianceDomainVoApi:requestBuildDurable(refreshDurableLb,self.buildId)
end

function aDControlDialog:update()
  local clipper = tolua.cast(self.icon:getChildByTag(1),"CCClippingNode")
  if clipper then
    clipper:removeFromParentAndCleanup(true)
    clipper = nil
  end
  local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
  local bLevel = 0
  if buildVo then
    bLevel = buildVo.level
  end
  self.titleLb:setString(allianceDomainVoApi:getBuildingNameByType(self.buildType,bLevel))
  
  local addAccuracy,addEvade = allianceDomainVoApi:getAddAccuracyAndEvade()
  self.dmgValueLb:setString("+"..(string.format("%.2f",addAccuracy * 100)).."%")
  self.hpValueLb:setString("+"..(string.format("%.2f",addEvade * 100)).."%")

  local maxEnery = allianceDomainVoApi:getMaxEnery(bLevel)
  self.energyLb:setString(getlocal("scheduleChapter",{allianceDomainVoApi:getEnery(),maxEnery}))


  local per = allianceDomainVoApi:getEnery()/allianceDomainVoApi:getMaxEnery(bLevel)
  local clipper=CCClippingNode:create()
  local clipperSize = CCSizeMake(self.icon:getContentSize().width,self.icon:getContentSize().height * per) 
  clipper:setContentSize(clipperSize)

  local icon2 = CCSprite:createWithSpriteFrameName("aD_enery2.png")
  icon2:setAnchorPoint(ccp(0.5,0))

  local stencil=CCDrawNode:getAPolygon(clipperSize,1,1)
  clipper:addChild(icon2) --被遮罩
  icon2:setPosition(ccp(clipperSize.width/2,0))
  clipper:setStencil(stencil) --遮罩
  self.icon:addChild(clipper)
  clipper:setPosition(ccp(0,0))
  clipper:setTag(1) 
end

--doFresh 强制刷新
function aDControlDialog:tick(doFresh)
  local crackCD,isFree = allianceDomainVoApi:getCrackState()
  if self.costLb and (self.crackCD ~= crackCD or doFresh) then
    self.crackCD = crackCD
    if crackCD > 0 then
      self.gemIcon:setVisible(false)
      self.costLb:setString(GetTimeStr(crackCD))
      self.costLb:setAnchorPoint(ccp(0.5,0.5))
      self.costLb:setPosition(self.costLb:getPosition())
      self.costLb:setColor(G_ColorWhite)
      self.btnItem:setEnabled(false)
    elseif crackCD == 0 then
      self.btnItem:setEnabled(true)
      if isFree == 1 then --免费
        self.gemIcon:setVisible(false)
        self.costLb:setString(getlocal("daily_lotto_tip_2"))
        self.costLb:setAnchorPoint(ccp(0.5,0.5))
        self.costLb:setPosition(self.costLb:getPosition())
        self.costLb:setColor(ccc3(75,226,125))
      else
        self.gemIcon:setVisible(true)
        local cost = allianceDomainVoApi:getCrackCost()
        self.costLb:setString(tostring(cost))
        self.costLb:setAnchorPoint(ccp(0,0.5))
        self.costLb:setPosition(self.costLb:getPosition())
        self.costLb:setColor(G_ColorWhite)
      end
    elseif crackCD == -1 then
      self.gemIcon:setVisible(false)
      self.costLb:setString(getlocal("allianceDomain_crackOver"))
      self.costLb:setAnchorPoint(ccp(0.5,0.5))
      self.costLb:setPosition(self.costLb:getPosition())
      self.costLb:setColor(G_ColorRed)
      self.btnItem:setEnabled(false)
    end
  end
end

function aDControlDialog:dispose()
  allianceDomainVoApi.controlSD = nil
  G_rp("public/allianceDomain/allianceDomainImage2")
  CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/aD_controlBg.jpg")
  self.dialogWidth = nil
  self.dialogHeight=nil    

  self.buildId=nil -- 建筑ID
  self.buildType = nil--建筑类型
  self.gemIcon = nil
  self.costLb = nil
  self.btnItem = nil
  self.crackCD = nil
  self.energyLb = nil
  self.titleLb = nil
  self.dmgValueLb = nil
  self.hpValueLb = nil
  self.data = nil
  self = nil

  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
  CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/worldMap/richMineAndLandForm.png")
end




