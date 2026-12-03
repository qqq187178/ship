--公海领地建筑升级
aDUpgradeDialog=smallDialog:new()
function aDUpgradeDialog:new(bid,btype)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogWidth = 530
    self.dialogHeight=800 


    self.progressTag=100
    self.upgradeTextTag=105
    self.bgSpriteTag=106   

    self.buildId=bid -- 建筑ID
    self.buildType = btype--建筑类型
    self.arriveMaxLevel=false
    self.lastLv = nil --建筑上次显示的等级
    self.isUpgrade = false --是否正在升级中

    self.tmLb = nil--时间文字
    self.exBg = nil

    self.upgradeBtnItem = nil --升级按钮
    self.cancelBtnItem = nil--取消按钮
    self.speedUpBtnItem = nil -- 加速按钮

    self.iconAndName={}--需求图标和名字
    self.require4={} --需求
    self.pp4={} --对号
    self.titleLb = nil
    G_ap("public/allianceDomain/allianceDomainImage2")

    return nc
end

function aDUpgradeDialog:init(layerNum)
  self.layerNum=layerNum
  local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
  self.lastLv = 0
  if buildVo then
    self.lastLv = buildVo.level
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

  self.titleLb=GetTTFLabel(allianceDomainVoApi:getBuildingNameByType(tonumber(RemoveFirstChar(self.buildId)),self.lastLv),titleFontSize)
  self.titleLb:setColor(titleFontColor)
  self.titleLb:setAnchorPoint(ccp(0.5,0.5))
  self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
  dialogBg:addChild(self.titleLb)

  
  local buildCfg = allianceDomainVoApi:getBuildingCfgByType(self.buildType)
  local maxLevel = allianceDomainVoApi:getBuildingMaxLvByType(self.buildType)
  if self.lastLv >= maxLevel then
    self.arriveMaxLevel = true
  end

  --上部分
  local function touchHander()
  end
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local upBg = CCSprite:create("public/allianceDomain/aD_smallContentBg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  upBg:setAnchorPoint(ccp(0.5,1))
  upBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
  self.bgLayer:addChild(upBg)

  local buildStr = allianceDomainVoApi:getBuildingIconByTypeAndLv(self.buildType,self.lastLv)
  local buildIcon = CCSprite:createWithSpriteFrameName(buildStr)
  buildIcon:setPosition(ccp(self.dialogWidth/2, upBg:getPositionY() - upBg:getContentSize().height/2))
  self.bgLayer:addChild(buildIcon)

  --下部分
  self.exBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),touchHander)
  self.exBg:setAnchorPoint(ccp(0.5,0))
  self.exBg:setContentSize(CCSize(self.dialogWidth-4,350))
  self.exBg:setPosition(ccp(self.dialogWidth/2,200))
  self.bgLayer:addChild(self.exBg)

  local btnStr = getlocal("build")
  if self.lastLv > 0 then
    btnStr = getlocal("upgradeBuild")
  end
  local function upgradeSuccess()
    self:tick(true)
  end

  local function cancelSuccess()
    self:tick()
  end

  local function upgradeFun()
      PlayEffect(audioCfg.mouseClick)
      if allianceDomainVoApi:checkIfCanPublieTask()==false then
          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_allot_prompt"),30)
          do return end
      end
      if self.buildType==6 and allianceDomainSlotVoApi:checkPaoTaCanUpgrade()==false then
          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_has_another_upgrade"),30)
          do return end
      end
      if self.isUpgrade == false then
        allianceDomainVoApi:buildUpgrade(self.buildId,self.buildType,upgradeSuccess)
      end
  end

  local function cancelFun()
      PlayEffect(audioCfg.mouseClick)
      if self.isUpgrade == true then
          if allianceDomainVoApi:checkIfCanPublieTask()==false then
              smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_allot_prompt"),30)
              do return end
          end
          local function callBack( ... )
              allianceDomainVoApi:cancelUpgrade(self.buildId,cancelSuccess)
          end
          smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("allianceDomain_upgrade_cancel"),nil,self.layerNum+1)
      end
  end
  self.upgradeBtnItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",upgradeFun,11,btnStr,24,12)
  self.upgradeBtnItem:setScale(0.8)
  self.upgradeBtnItem:setPosition(self.exBg:getContentSize().width/2,60) 
  local btnLb = tolua.cast(self.upgradeBtnItem:getChildByTag(12),"CCLabelTTF")
  if btnLb then
    btnLb:setColor(ccc3(205,253,255))
  end

  self.cancelBtnItem=GetButtonItem("BtnGraySmall.png","BtnGraySmall_Down.png","BtnGraySmall_Down.png",cancelFun,11,getlocal("cancel"),24,12)
  self.cancelBtnItem:setScale(0.8)
  self.cancelBtnItem:setPosition(self.exBg:getContentSize().width/2-80,60) 

  local function speedUpHandler()
      allianceDomainVoApi:showSpeedUpSmallDialog(self.layerNum+1,5,self.buildId,function()end)
  end
  self.speedUpBtnItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",speedUpHandler,11,getlocal("accelerateBuild"),24,12)
  self.speedUpBtnItem:setScale(0.8)
  self.speedUpBtnItem:setPosition(self.exBg:getContentSize().width/2+80,60)

  local upgradeMenu=CCMenu:create()
  upgradeMenu:addChild(self.upgradeBtnItem)
  upgradeMenu:addChild(self.cancelBtnItem)
  upgradeMenu:addChild(self.speedUpBtnItem)
  upgradeMenu:setPosition(0,0)
  upgradeMenu:setTouchPriority(-(self.layerNum-1)*20-4)
  self.bgLayer:addChild(upgradeMenu)

  --建造条件
  if self.arriveMaxLevel==false then
      local requireBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
      requireBg:setAnchorPoint(ccp(0.5,1))
      requireBg:setPosition(ccp(self.exBg:getContentSize().width/2,self.exBg:getContentSize().height-10))
      self.exBg:addChild(requireBg)

      local requireTitle = GetTTFLabel(getlocal("allianceDomain_upgrade_need"),20)
      requireTitle:setAnchorPoint(ccp(0.5,0.5))
      requireTitle:setPosition(getCenterPoint(requireBg))
      requireBg:addChild(requireTitle)

      self.result=self:initUpgradeRequire()
      
      self.tmLb = GetTTFLabel("",20)
      self.tmLb:setAnchorPoint(ccp(0.5,0))
      self.tmLb:setPosition(ccp(self.exBg:getContentSize().width/2,110))
      self.bgLayer:addChild(self.tmLb) 


      AddProgramTimer(self.bgLayer,ccp(self.bgLayer:getContentSize().width/2,160),self.progressTag,self.upgradeTextTag,"","PanelBuildUpBarBg.png","PanelBuildUpBar.png",self.bgSpriteTag)
      local progress= tolua.cast(self.bgLayer:getChildByTag(self.progressTag),"CCProgressTimer")
      local leftTime = allianceDomainVoApi:getUpgradeLeftTime(self.buildId)
      local totalTime = allianceDomainVoApi:getBuildingTime(self.buildType,self.lastLv + 1)
      if leftTime > 0 then
        self.isUpgrade = true
        self.tmLb:setVisible(false)
        self.cancelBtnItem:setVisible(true)
        self.speedUpBtnItem:setVisible(true)
        self.upgradeBtnItem:setVisible(false)
        progress:setPercentage((1-leftTime/totalTime)*100)
        local progressLb = tolua.cast(progress:getChildByTag(self.upgradeTextTag),"CCLabelTTF")
        if progressLb then
          progressLb:setString(GetTimeStr(leftTime))
        end
      else
        self.tmLb:setString(getlocal("allianceDomain_upgrade_costTime",{GetTimeStr(totalTime)}))
        self.cancelBtnItem:setVisible(false)
        self.speedUpBtnItem:setVisible(false)
        self.upgradeBtnItem:setVisible(true)
        if self.result == true then
          self.upgradeBtnItem:setEnabled(true)
        else
          self.upgradeBtnItem:setEnabled(false)
        end
        tolua.cast(self.bgLayer:getChildByTag(self.bgSpriteTag),"CCSprite"):setVisible(false)
      end
           
  else
      local arriveMaxLevelLb=GetTTFLabelWrap(getlocal("maxBuildLevel"),30,CCSize(self.exBg:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      arriveMaxLevelLb:setAnchorPoint(ccp(0.5,0.5))
      arriveMaxLevelLb:setPosition(self.exBg:getContentSize().width/2,self.exBg:getContentSize().height/2)
      self.exBg:addChild(arriveMaxLevelLb)

      self.cancelBtnItem:setVisible(false)

      self.speedUpBtnItem:setVisible(false)

      self.upgradeBtnItem:setVisible(true)
      self.upgradeBtnItem:setEnabled(false)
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


function aDUpgradeDialog:initUpgradeRequire()
  self.iconAndName = {}
  self.require4 = {}
  self.pp4 = {}
  local requireResult=false
  local startY = self.exBg:getContentSize().height - 10
  --四个需求
  local reTb,result,results,have=allianceDomainVoApi:checkUpgradeRequireById(self.buildId,self.buildType)
  if reTb then
      -- print("~~~~~~~~需求数量： ", SizeOfTable(reTb))
      local posY
      for i=1,SizeOfTable(reTb) do
          local costTb = reTb[i]
          local costType = costTb[1]
          local costName,costPic
          if costType == "upLimit" then --建筑等级
              costName = allianceDomainVoApi:getBuildingNameByType(reTb[i][3])
              costPic = nil--todo
          else
            costName,costPic = allianceDomainVoApi:getResourceNameByType(costType)
          end

          posY = startY - 50*i

          print("~~~~~~~~: ", costType, costName, costPic)

          local costSp
          if costPic then
            costSp=CCSprite:createWithSpriteFrameName(costPic)
            costSp:setAnchorPoint(ccp(0.5,0.5))
            costSp:setPosition(ccp(50,posY))
            self.exBg:addChild(costSp)
          end
 
          local costLb=GetTTFLabelWrap(costName,20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
          costLb:setAnchorPoint(ccp(0.5,0.5))
          costLb:setPosition(ccp(self.dialogWidth/2-120,posY))
          self.exBg:addChild(costLb)
          self.iconAndName[i]={costLb,costSp}


          local valueLb
          if costType=="upLimit" then
            valueLb=GetTTFLabel("LV"..tostring(have[i]).." / ".."LV"..tostring(costTb[2]),20)
          else
            valueLb=GetTTFLabel(FormatNumber(have[i]).." / "..FormatNumber(costTb[2]),20)
          end
          valueLb:setAnchorPoint(ccp(0.5,0.5))
          valueLb:setPosition(ccp(self.dialogWidth/2,posY))
          self.exBg:addChild(valueLb)
          self.require4[i]={valueLb}

          local p1Sp
          if results[i]==true then
              valueLb:setColor(ccc3(75,226,125))
              p1Sp=CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
          else
              valueLb:setColor(ccc3(249,78,65))
              p1Sp=CCSprite:createWithSpriteFrameName("aD_iconFault.png")
          end
          p1Sp:setAnchorPoint(ccp(0.5,0.5))
          p1Sp:setPosition(ccp(self.dialogWidth/2 + 120,posY))
          
          self.exBg:addChild(p1Sp)
          self.pp4[i]={results[i],p1Sp} 
      end
      requireResult=result
  end
  return requireResult
end

function aDUpgradeDialog:updateUpgradeRequire()
    local startY = self.exBg:getContentSize().height
    local needTb,result,results,have = allianceDomainVoApi:checkUpgradeRequire(self.buildType,self.lastLv+1)
    for i=1,SizeOfTable(needTb) do
      local costTb = needTb[i]
      local costType = costTb[1]
      local costName,costPic
      posY = startY - 50*i
      -- print("~~~~~~~costType: ", costType,costTb[2],have[i])
      if costType == "upLimit" then --建筑等级
        self.require4[i][1]:setString("LV"..tostring(have[i]).." / ".."LV"..tostring(costTb[2]))
      else
        self.require4[i][1]:setString(FormatNumber(have[i]).." / "..FormatNumber(costTb[2]))
      end

      if results[i]~=self.pp4[i][1] then
        local p1Sp
        if results[i]==true then
           self.require4[i][1]:setColor(ccc3(75,226,125))
           p1Sp=CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
        else
          self.require4[i][1]:setColor(ccc3(249,78,65))
          p1Sp=CCSprite:createWithSpriteFrameName("aD_iconFault.png")
        end
        p1Sp:setAnchorPoint(ccp(0.5,0.5))
        p1Sp:setPosition(ccp(self.dialogWidth/2 + 120,posY))
        self.exBg:addChild(p1Sp)
        self.pp4[i][2]:removeFromParentAndCleanup(true)
        self.pp4[i]=nil
        self.pp4[i]={results[i],p1Sp}
      end
    end
    return result
end

function aDUpgradeDialog:clearUpgradeRequire()
  for k,v in pairs(self.iconAndName) do
    local costSp = v[2]
    local costLb = v[1]
    if costLb then
      costLb:removeFromParentAndCleanup(true)
    end
    if costSp then
      costSp:removeFromParentAndCleanup(true)
    end
    costLb = nil
    costSp = nil
    v = nil
  end
  self.iconAndName = nil

  for k,v in pairs(self.require4) do
    local valueLb = v[1]
    if valueLb then
      valueLb:removeFromParentAndCleanup(true)
    end
    valueLb = nil
    v = nil
  end
  self.require4 = nil


  for k,v in pairs(self.pp4) do
    local p1Sp = v[2]
    if p1Sp then
      p1Sp:removeFromParentAndCleanup(true)
    end
    p1Sp = nil
    v = nil
  end
  self.pp4 = nil
end

function aDUpgradeDialog:resetBuildId(bid)
  if self.buildId == nil then
    self.buildId=bid -- 建筑ID
    self:tick()
  end
end

function aDUpgradeDialog:tick(needUpdate)
    if self == nil then
      do return end
    end

    if self.arriveMaxLevel==true then
        do
            return
        end
    end

    if self.buildType == nil or self.buildId == nil then
      do return end
    end

    if self.isUpgrade == false and needUpdate == nil then
      local result = self:updateUpgradeRequire()
      if self.result ~= result then
        self.result = result
        self.upgradeBtnItem:setEnabled(self.result)
      end
      do return end
    end

    local leftTime = allianceDomainVoApi:getUpgradeLeftTime(self.buildId)
    
    if self.isUpgrade == false and leftTime > 0 then--不升级变成升级
      self.isUpgrade = true
      self.upgradeBtnItem:setVisible(false)
      self.cancelBtnItem:setVisible(true)
      self.speedUpBtnItem:setVisible(true)
      self.tmLb:setVisible(false)
      tolua.cast(self.bgLayer:getChildByTag(self.bgSpriteTag),"CCSprite"):setVisible(true)
      tolua.cast(self.bgLayer:getChildByTag(self.progressTag),"CCProgressTimer"):setVisible(true)
    elseif self.isUpgrade == true and leftTime <= 0 then--升级完成
      self.upgradeBtnItem:setVisible(true)
      self.cancelBtnItem:setVisible(false)
      self.speedUpBtnItem:setVisible(false)
      tolua.cast(self.bgLayer:getChildByTag(self.bgSpriteTag),"CCSprite"):setVisible(false)
      tolua.cast(self.bgLayer:getChildByTag(self.progressTag),"CCProgressTimer"):setVisible(false)

      self:clearUpgradeRequire()

      local btnLb = tolua.cast(self.upgradeBtnItem:getChildByTag(12),"CCLabelTTF")
      local bvo=allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
      if bvo and bvo.level > self.lastLv then--升级了
         self.lastLv = bvo.level
      end
      if self.lastLv > 0 then
        btnLb:setString(getlocal("upgradeBuild"))
      end

      local maxLevel = allianceDomainVoApi:getBuildingMaxLvByType(self.buildType)
      if self.lastLv>=maxLevel then --已经达到最大等级
          self.arriveMaxLevel=true
          if self.tmLb~=nil then
            self.tmLb:setVisible(false)
          end
          self.upgradeBtnItem:setEnabled(false)

          self.exBg:removeAllChildrenWithCleanup(false)

          local arriveMaxLevelLb=GetTTFLabelWrap(getlocal("maxBuildLevel"),30,CCSize(420,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
          arriveMaxLevelLb:setAnchorPoint(ccp(0.5,0.5))
          arriveMaxLevelLb:setPosition(exBg:getContentSize().width/2,exBg:getContentSize().height/2)
          self.exBg:addChild(arriveMaxLevelLb)

          self.isUpgrade = false
          do
             return
          end
      end
      local totalTime = allianceDomainVoApi:getBuildingTime(self.buildType,self.lastLv+1)
      self.tmLb:setVisible(true)
      self.tmLb:setString(getlocal("allianceDomain_upgrade_costTime",{GetTimeStr(totalTime)}))      
      local result = self:initUpgradeRequire()
      self.upgradeBtnItem:setEnabled(result)
      if self.result ~= result then
        self.result = result
        self.upgradeBtnItem:setEnabled(self.result)
      end
      self.isUpgrade = false
    end

    if leftTime > 0 then --升级中
      local result = self:updateUpgradeRequire()
      local progress= tolua.cast(self.bgLayer:getChildByTag(self.progressTag),"CCProgressTimer")
      local totalTime = allianceDomainVoApi:getBuildingTime(self.buildType,self.lastLv + 1)
      progress:setPercentage((1-leftTime/totalTime)*100)
      local progressLb = tolua.cast(progress:getChildByTag(self.upgradeTextTag),"CCLabelTTF")
      if progressLb then
        progressLb:setString(GetTimeStr(leftTime))
      end
    end

    if self.titleLb then
        self.titleLb:setString(allianceDomainVoApi:getBuildingNameByType(tonumber(RemoveFirstChar(self.buildId)),self.lastLv))
    end
end

function aDUpgradeDialog:dispose()
  allianceDomainVoApi.upgradeTd = nil
  G_rp("public/allianceDomain/allianceDomainImage2")

  CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/aD_smallContentBg.jpg")

  self.dialogWidth = nil
  self.dialogHeight=nil 

  self.progressTag=nil
  self.upgradeTextTag=nil
  self.bgSpriteTag=nil    

  self.buildId=nil -- 建筑ID
  self.buildType = nil--建筑类型
  self.arriveMaxLevel=nil
  self.lastLv = nil --建筑上次显示的等级
  self.isUpgrade = nil --是否正在升级中

  self.tmLb = nil--时间文字
  self.exBg = nil

  self.upgradeBtnItem = nil --升级按钮
  self.cancelBtnItem = nil--取消按钮
  self.speedUpBtnItem = nil -- 加速按钮
  self.speedUpSmallDialog = nil

  self.iconAndName=nil--需求图标和名字
  self.require4=nil --4个需求
  self.pp4=nil --4个对号
  self.titleLb = nil
  self = nil
end




