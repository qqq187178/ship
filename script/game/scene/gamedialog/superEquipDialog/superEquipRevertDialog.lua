--装备还原面板
superEquipRevertDialog=commonDialog:new()

function superEquipRevertDialog:new()
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.equipId = nil--选择分解的装备配置id(如果分解的是装备大师，记录装备大师的唯一ID)
    self.revertItem = nil
    self.addBtn = nil
    self.bg=nil--背景
    self.directSp = nil
    self.play = nil--播放分解动画
    self.stencilTb = nil
    self.getReward = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/superEquip_image_1.plist")--选中装备对勾
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/seMasterAcImage.plist")--还原动画
    return nc
end

--设置对话框里的tableView
function superEquipRevertDialog:initTableView()
    self.panelLineBg:setVisible(false)
end

--用户处理特殊需求,没有可以不写此方法
function superEquipRevertDialog:doUserHandler()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.bg = CCSprite:create("public/superEquip/seMaster_revert_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.bg:setAnchorPoint(ccp(0.5,1))
    self.bg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 80))
    self.bgLayer:addChild(self.bg)

    local acX,acY = self.bg:getContentSize().width/2,self.bg:getContentSize().height/2+18
    local circleNei = CCSprite:createWithSpriteFrameName("seMaster_revert_bg_circle2.png")
    circleNei:setAnchorPoint(ccp(0.5,0.5))
    circleNei:setPosition(ccp(acX,acY))
    self.bg:addChild(circleNei,3)
    circleNei:setTag(1)
    circleNei:setOpacity(0)

    local circleWai = CCSprite:createWithSpriteFrameName("seMaster_revert_bg_circle1.png")
    circleWai:setAnchorPoint(ccp(0.5,0.5))
    circleWai:setPosition(ccp(acX,acY))
    self.bg:addChild(circleWai,1)
    circleWai:setTag(2)
    circleWai:setOpacity(0)

    bgWheel = CCSprite:createWithSpriteFrameName("seMaster_revert_bg_1.png")
    bgWheel:setAnchorPoint(ccp(0.5,0.5))
    bgWheel:setPosition(ccp(acX,acY))
    self.bg:addChild(bgWheel,2)
    bgWheel:setTag(3)

    local posAndRotation = {
        {ccp(172,338),180},
        {ccp(330,226),-108},
        {ccp(273,40),-36},
        {ccp(72,40),36},
        {ccp(14,227),108},
    }
    local oneSize = CCSizeMake(45,60)
    self.stencilTb = {}
    for i=1,5 do
      local clipper=CCClippingNode:create()
      clipper:setContentSize(oneSize)
      bgWheel:addChild(clipper)
      clipper:setAnchorPoint(ccp(0.5,0))
      clipper:setPosition(posAndRotation[i][1])
      clipper:setRotation(posAndRotation[i][2])
      clipper:setTag(11)

      local lightSp = CCSprite:createWithSpriteFrameName("seMaster_revert_bg_light.png")
      lightSp:setAnchorPoint(ccp(0.5,0.5))
      lightSp:setPosition(ccp(oneSize.width/2,oneSize.height/2))
      clipper:addChild(lightSp)

      local stencil=CCDrawNode:getAPolygon(oneSize,1,1)
      stencil:setAnchorPoint(ccp(0,0))
      stencil:setPosition(0,0)
      clipper:setStencil(stencil) --遮罩
      stencil:setScaleY(0)

      self.stencilTb[i] = stencil
    end 
    
    local function afterSelectEquip(equipId)
      self.equipId = equipId
      self:updateShow()
    end

    local function clickToAdd()
      if self.play ~= nil then
        do return end
      end
      
      if self.equipId == nil then
        require "luascript/script/game/scene/gamedialog/superEquipDialog/selectEquipDialog"
        selectEquipDialog:showSelectEquipDialog(nil,self.layerNum+1,afterSelectEquip,2)
      else
        self.equipId = nil
        self:updateShow()
      end
    end
    self.addBtn = LuaCCSprite:createWithSpriteFrameName("seMaster_revert_add.png",clickToAdd)
    self.addBtn:setAnchorPoint(ccp(0.5,0.5))
    self.addBtn:setPosition(ccp(G_VisibleSizeWidth/2,self.bg:getPositionY() - 175))
    self.bgLayer:addChild(self.addBtn)
    self.addBtn:setTouchPriority(-(self.layerNum-1)*20-3)

    local equipTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    equipTitleBg:setAnchorPoint(ccp(0.5,1))
    if G_isIphoneX() == true or G_isIphone5() == true then
      equipTitleBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bg:getPositionY() - 300))
    else
      equipTitleBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bg:getPositionY() - 265))
    end
    self.bgLayer:addChild(equipTitleBg)
    equipTitleBg:setTag(22)
    equipTitleBg:setVisible(false)

    local equipTitlelb = GetTTFLabelWrap("",G_t10,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    equipTitlelb:setAnchorPoint(ccp(0.5,1))
    equipTitlelb:setPosition(ccp(equipTitleBg:getContentSize().width/2, equipTitleBg:getContentSize().height - 5))
    equipTitleBg:addChild(equipTitlelb)
    equipTitlelb:setTag(1)

    local function callFun(getReward)
      self.equipId = nil
      if self.play == nil then
        G_showRewardTip(getReward, true)
        self:updateShow()
      else
        self.getReward = getReward
      end
    end

    local function playAc()
      self:playRevertAc()
    end

    local function sureToRevert()
      if self.equipId then
        superEquipVoApi:revertEquip(self.equipId,playAc,callFun,self.layerNum+1)
      end
    end

    local function gotoRevert(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.equipId then
          smallDialog:showSureAndCancle("aD_smallBg.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(134,100,2,1),sureToRevert,getlocal("dialog_title_prompt"),getlocal("superEquip_revert_sureTip"),nil,self.layerNum+1)
        end
    end
    self.revertItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",gotoRevert,masterIndex,getlocal("superEquip_revert_btn"),25,101)
    local revertMenu=CCMenu:createWithItem(self.revertItem)
    revertMenu:setPosition(ccp(G_VisibleSizeWidth/2,40))
    revertMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(revertMenu)
    self.revertItem:setEnabled(false)
    revertMenu:setTag(23)
    

    local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp:setAnchorPoint(ccp(1,0.5))
    goldSp:setPosition(ccp(G_VisibleSizeWidth/2,100))
    self.bgLayer:addChild(goldSp)
    goldSp:setTag(24)

    local priceLb=GetTTFLabel(0,25)
    priceLb:setAnchorPoint(ccp(0,0.5))
    priceLb:setPosition(ccp(goldSp:getPositionX(),goldSp:getPositionY()))
    self.bgLayer:addChild(priceLb)
    priceLb:setTag(21)
    
    local getBgH = 130
    if G_isIphoneX() == true or G_isIphone5()==true then
      getBgH = getBgH + 40
    end

    local function cellClick(hd,fn,index)
    end
    local getBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),cellClick)
    getBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, getBgH))
    getBg:setAnchorPoint(ccp(0.5,1))
    getBg:setPosition(ccp(G_VisibleSizeWidth/2,250))
    getBg:setTag(20)
    self.bgLayer:addChild(getBg)

    local getTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    getTitleBg:setAnchorPoint(ccp(0.5,1))
    getTitleBg:setPosition(ccp(G_VisibleSizeWidth/2,getBgH))
    getBg:addChild(getTitleBg)

    local titlelb = GetTTFLabelWrap(getlocal("superEquip_revert_get"),G_t10,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    titlelb:setAnchorPoint(ccp(0.5,1))
    titlelb:setPosition(ccp(getTitleBg:getContentSize().width/2, getTitleBg:getContentSize().height - 5))
    getTitleBg:addChild(titlelb)


    self.directSp = CCSprite:createWithSpriteFrameName("acc_right_director.png")
    self.directSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2))
    self.bgLayer:addChild(self.directSp)
    self.directSp:setVisible(false)

    self:updateShow()
end

function superEquipRevertDialog:updateShow()
  for i=1,2 do
    local attBg = tolua.cast(self.bgLayer:getChildByTag(10+i),"LuaCCScale9Sprite")
    if attBg then
      attBg:removeFromParentAndCleanup(true)
      attBg = nil
    end
  end
  local equipTitleBg = tolua.cast(self.bgLayer:getChildByTag(22),"CCSprite")
  if self.equipId == nil then
    equipTitleBg:setVisible(false)
    self.revertItem:setEnabled(false)
  else
    equipTitleBg:setVisible(true)
    local equipTitlelb = tolua.cast(equipTitleBg:getChildByTag(1),"CCLabelTTF")
    equipTitlelb:setString(superEquipVoApi:getEquipName(self.equipId))
    self.revertItem:setEnabled(true)
    if superEquipVoApi:checkIfIsMasterById(self.equipId) == true then
        equipTitlelb:setColor(G_ColorWhite)
    else
        local equipCfg = superEquipVoApi:getEquipCfgById(self.equipId)
        if equipCfg then
            if  equipCfg.color then
                local color = superEquipVoApi:getEquipShowColorForName(equipCfg.color)
                if color then
                    equipTitlelb:setColor(color)
                end
            end
        end
    end
  end
  
  local curCostNum = 0
  if self.equipId then
    curCostNum = superEquipVoApi:revertEquipCost(self.equipId)
  end
  local revertMenu = tolua.cast(self.bgLayer:getChildByTag(23),"CCMenu")
  local goldSp = tolua.cast(self.bgLayer:getChildByTag(24),"CCSprite")
  local priceLb = tolua.cast(self.bgLayer:getChildByTag(21),"CCLabelTTF")
  priceLb:setString(curCostNum)
  
  local getBg = tolua.cast(self.bgLayer:getChildByTag(20),"LuaCCScale9Sprite")
  local rewardBg = tolua.cast(getBg:getChildByTag(2),"LuaCCScale9Sprite")
  if rewardBg then
    rewardBg:removeFromParentAndCleanup(true)
    rewardBg = nil
  end
  rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
  rewardBg:setOpacity(0)
  rewardBg:setAnchorPoint(ccp(0.5,0))
  rewardBg:setContentSize(CCSizeMake(getBg:getContentSize().width,getBg:getContentSize().height - 30))
  rewardBg:setPosition(ccp(getBg:getContentSize().width/2,5))
  getBg:addChild(rewardBg)
  rewardBg:setTag(2)

  local startY = self.bgLayer:getContentSize().height - 380 --getBg:getPositionY() + getBg:getContentSize().height + 10
  if G_isIphoneX() == true or G_isIphone5()==true then
    startY = startY - 100
  end
  local bgH = 0
  local framePic
  if self.equipId then
    local eType=string.sub(self.equipId,1,1)
    local getTb = superEquipVoApi:revertEquipGet(self.equipId)
    if getTb then
      local max = SizeOfTable(getTb)
      local startX = rewardBg:getContentSize().width/2 - max/2 * 90
      local index = 1
      for k,v in pairs(getTb) do
        local iconBg = CCSprite:createWithSpriteFrameName("seMaster_revert_rBg.png")
        iconBg:setAnchorPoint(ccp(0.5,0.5))
        iconBg:setPosition(ccp(startX + 45 + (index - 1) * 90,50))
        rewardBg:addChild(iconBg)

        local icon, iconScale = G_getItemIcon(v, 70, true, self.layerNum)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        icon:setPosition(getCenterPoint(iconBg))
        iconBg:addChild(icon)

        if tostring(v.name)~=getlocal("honor") then
          local numLabel=GetTTFLabel("x"..v.num,G_t11)
          numLabel:setAnchorPoint(ccp(1,0))
          numLabel:setPosition(iconBg:getContentSize().width - 5,10)
          iconBg:addChild(numLabel)
        end

        index = index + 1
      end
    end
    if eType == "e" then
      --超级装备
      bgH = self:showAttForEquip(startY)
      framePic = superEquipVoApi:getSuperEquipPicNameById(self.equipId)
    else
       --超级装备大师
      bgH = self:showAttForMaster(startY)
      local masterVo = superEquipVoApi:getSEMasterData(self.equipId)
      if masterVo and masterVo.type then
        framePic = superEquipVoApi:getSuperEquipPicNameById(masterVo.type)
      end
    end
  else
    local max = 5
    local startX = rewardBg:getContentSize().width/2 - max/2 * 90
    local index = 1
    for i=1,max do
      local iconBg = CCSprite:createWithSpriteFrameName("seMaster_revert_rBg.png")
      iconBg:setAnchorPoint(ccp(0.5,0.5))
      iconBg:setPosition(ccp(startX + 45 + (index - 1) * 90,50))
      rewardBg:addChild(iconBg)
      index = index + 1
    end

    bgH = self:showNull(startY)
    framePic = "seMaster_revert_add.png"
  end
  getBg:setPosition(G_VisibleSizeWidth/2,startY- bgH-10) 
  goldSp:setPosition(G_VisibleSizeWidth/2,getBg:getPositionY() - getBg:getContentSize().height - 20)
  priceLb:setPosition(goldSp:getPosition())
  revertMenu:setPosition(G_VisibleSizeWidth/2,goldSp:getPositionY() - 60)

  if framePic then
    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(framePic)
    if frame then
        self.addBtn:setDisplayFrame(frame)
    end
    self.addBtn:stopAllActions()
    if framePic == "seMaster_revert_add.png" then
      local fadeIn = CCFadeTo:create(1.5,255)
      local fadeOut = CCFadeTo:create(1.5,0)
      local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
      self.addBtn:runAction(CCRepeatForever:create(seq))
    else
      self.addBtn:setOpacity(255)
    end
  end
end

--装备类加成属性
function superEquipRevertDialog:showAttForEquip(startY)
  local equipCfg = superEquipVoApi:getEquipCfgById(self.equipId)
  if equipCfg == nil then
    do return 0 end
  end
  local arr=Split(self.equipId,"_")
  if arr[1] == self.equipId then --没升级的装备
    do return 0 end
  end
  local rCfg = superEquipVoApi:getEquipCfgById(arr[1])
  if rCfg == nil then
    do return 0 end
  end

  local maxNum = math.max(SizeOfTable(equipCfg.attUp),SizeOfTable(rCfg.attUp)) --加成属性的最大数量
  local bgH =  maxNum * 40 + 40
  local function cellClick(hd,fn,index)
  end
  --加成属性变化
  for i=1,2 do
    local cfg
    local attBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_revert_attBg.png",CCRect(90, 60, 2, 2),cellClick)
    attBg:setContentSize(CCSizeMake(G_VisibleSizeWidth/2 - 40, bgH))
    if i == 1 then
      attBg:setAnchorPoint(ccp(0,1))
      attBg:setPosition(ccp(10,startY))
      --当前值
      cfg = equipCfg
    else
      attBg:setAnchorPoint(ccp(1,1))
      attBg:setPosition(ccp(G_VisibleSizeWidth - 10,startY))
      cfg = rCfg
    end
    self.bgLayer:addChild(attBg)
    attBg:setTag(10+i)

    local strongLb=GetTTFLabelWrap(getlocal("superEquip_infoStrong",{""}),G_t4,CCSizeMake(attBg:getContentSize().width/2 - 10,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    strongLb:setAnchorPoint(ccp(1,0.5))
    strongLb:setPosition(ccp(attBg:getContentSize().width/2,bgH - 20))
    attBg:addChild(strongLb,3)

    local strongValueLb=GetTTFLabel(cfg.qiangdu,G_t5)
    strongValueLb:setAnchorPoint(ccp(0,0.5))
    strongValueLb:setPosition(ccp(attBg:getContentSize().width/2,bgH - 20))
    attBg:addChild(strongValueLb,3)

    local index = 1
    for k,v in pairs(cfg.attUp) do
      local addType = k
      local typeLb=GetTTFLabel(getlocal("superEquip_attUp_"..addType)..":",G_t4)
      typeLb:setAnchorPoint(ccp(0,0.5))
      typeLb:setPosition(ccp(30,bgH - 60 - (index - 1) * 40))
      attBg:addChild(typeLb)

      local showValue = cfg.attUp[addType] or 0
      
      local valueLb=GetTTFLabel(redEquipVoApi:getEffectValueStr(addType,showValue),G_t13)
      valueLb:setAnchorPoint(ccp(0,0.5))
      valueLb:setPosition(ccp(attBg:getContentSize().width/2,typeLb:getPositionY()))
      attBg:addChild(valueLb)

      index = index + 1
    end
  end
  self.directSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,startY - bgH/2))
  self.directSp:setVisible(true)
  return bgH
end

--大师类加成属性
function superEquipRevertDialog:showAttForMaster(startY)
  local masterVo = superEquipVoApi:getSEMasterData(self.equipId)
  if masterVo == nil then
    do return 0 end
  end
  local equipCfg = superEquipVoApi:getEquipCfgById(masterVo.type)
  if equipCfg == nil then
    do return 0 end 
  end
  local attCfg = superEquipVoApi:getSEMasterAttributeType()     
  local bgH =  SizeOfTable(attCfg) * 36 + 40
  local function cellClick(hd,fn,index)
  end
  --加成属性变化
  for i=1,2 do
    local strong = 0--强度
    local attBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_revert_attBg.png",CCRect(90, 60, 2, 2),cellClick)
    attBg:setContentSize(CCSizeMake(G_VisibleSizeWidth/2 - 40, bgH))
    if i == 1 then
      attBg:setAnchorPoint(ccp(0,1))
      attBg:setPosition(ccp(10,startY))
      --当前值
      strong = masterVo:getSEMasterStrong()
    else
      attBg:setAnchorPoint(ccp(1,1))
      attBg:setPosition(ccp(G_VisibleSizeWidth - 10,startY))
      strong = masterVo:getBaseStrong()
    end
    self.bgLayer:addChild(attBg)
    attBg:setTag(10+i)

    local strongLb=GetTTFLabelWrap(getlocal("superEquip_infoStrong",{""}),G_t4,CCSizeMake(attBg:getContentSize().width/2 - 10,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    strongLb:setAnchorPoint(ccp(1,0.5))
    strongLb:setPosition(ccp(attBg:getContentSize().width/2,bgH - 20))
    attBg:addChild(strongLb,3)
    
    local strongValueLb=GetTTFLabel(strong,G_t5)
    strongValueLb:setAnchorPoint(ccp(0,0.5))
    strongValueLb:setPosition(ccp(attBg:getContentSize().width/2,bgH - 20))
    attBg:addChild(strongValueLb,3)


    for j=1,SizeOfTable(attCfg) do
      local addType = attCfg[j]
      local typeLb=GetTTFLabel(getlocal("superEquip_attUp_"..addType)..":",G_t4)
      typeLb:setAnchorPoint(ccp(0,0.5))
      typeLb:setPosition(ccp(30,bgH - 58 - (j - 1) * 36))
      attBg:addChild(typeLb)

      local showValue = 0
      if i == 1 then
          showValue = masterVo:getAttValueByType(addType)
      else
          showValue = equipCfg.attUp[addType] or 0
      end

      local showStr = redEquipVoApi:getEffectValueStr(addType,showValue,true)
      local valueFont = G_t5
      if showValue > 0 then
        showStr = redEquipVoApi:getEffectValueStr(addType,showValue)
        valueFont = G_t13
      elseif showValue < 0 then
        valueFont = G_t12
      end

      local valueLb=GetTTFLabel(showStr,valueFont)
      valueLb:setAnchorPoint(ccp(0,0.5))
      valueLb:setPosition(ccp(attBg:getContentSize().width/2,typeLb:getPositionY()))
      attBg:addChild(valueLb)
    end
  end
  self.directSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,startY - bgH/2))
  self.directSp:setVisible(true)
  return bgH
end


function superEquipRevertDialog:showNull(startY)
  local attCfg = superEquipVoApi:getSEMasterBaseAttributeType()     
  local bgH =  SizeOfTable(attCfg) * 36 + 40
  local function cellClick(hd,fn,index)
  end
  --加成属性变化
  for i=1,2 do
    local strong = 0--强度
    local attBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_revert_attBg.png",CCRect(90, 60, 2, 2),cellClick)
    attBg:setContentSize(CCSizeMake(G_VisibleSizeWidth/2 - 40, bgH))
    if i == 1 then
      attBg:setAnchorPoint(ccp(0,1))
      attBg:setPosition(ccp(10,startY))
    else
      attBg:setAnchorPoint(ccp(1,1))
      attBg:setPosition(ccp(G_VisibleSizeWidth - 10,startY))
    end
    self.bgLayer:addChild(attBg)
    attBg:setTag(10+i)

    local strongLb=GetTTFLabelWrap(getlocal("superEquip_infoStrong",{""}),G_t4,CCSizeMake(attBg:getContentSize().width/2 - 10,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    strongLb:setAnchorPoint(ccp(1,0.5))
    strongLb:setPosition(ccp(attBg:getContentSize().width/2,bgH - 20))
    attBg:addChild(strongLb,3)
    
    local strongValueLb=GetTTFLabel(strong,G_t5)
    strongValueLb:setAnchorPoint(ccp(0,0.5))
    strongValueLb:setPosition(ccp(attBg:getContentSize().width/2,bgH - 20))
    attBg:addChild(strongValueLb,3)


    for j=1,SizeOfTable(attCfg) do
      local addType = attCfg[j]
      local typeLb=GetTTFLabel(getlocal("superEquip_attUp_"..addType)..":",G_t4)
      typeLb:setAnchorPoint(ccp(0,0.5))
      typeLb:setPosition(ccp(30,bgH - 58 - (j - 1) * 36))
      attBg:addChild(typeLb)

      local valueLb=GetTTFLabel("+"..0,G_t5)
      valueLb:setAnchorPoint(ccp(0,0.5))
      valueLb:setPosition(ccp(attBg:getContentSize().width/2,typeLb:getPositionY()))
      attBg:addChild(valueLb)
    end
  end
  self.directSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,startY - bgH/2))
  self.directSp:setVisible(true)
  return bgH
end


function superEquipRevertDialog:playRevertAc()
  if self.bg == nil or self.play == 1 then
    do return end
  end

  if self.play == nil then
    self.play = 1 
  end

  

  local function updateEnd()
    self.play = nil
    if self.getReward then
      G_showRewardTip(self.getReward, true)
      self.getReward = nil
      self:updateShow()
    end
  end

  local circleNei = tolua.cast(self.bg:getChildByTag(1),"CCSprite")
  local circleWai = tolua.cast(self.bg:getChildByTag(2),"CCSprite")
  local bgWheel = tolua.cast(self.bg:getChildByTag(3),"CCSprite")
  

  local function play4()--暗
    local bdSp = tolua.cast(self.bgLayer:getChildByTag(4),"CCSprite")
    if bdSp then
      bdSp:stopAllActions()
      bdSp:removeFromParentAndCleanup(true)
      bdSp = nil
    end
    updateEnd()
    self.bg:stopAllActions()
  end

  local function play3()
    bgWheel:stopAllActions()
    bgWheel:setRotation(0)

    local shanDianSp = tolua.cast(self.bgLayer:getChildByTag(5),"CCSprite")
    if shanDianSp then
      shanDianSp:stopAllActions()
      shanDianSp:removeFromParentAndCleanup(true)
      shanDianSp = nil
    end

    local bdSp=CCSprite:createWithSpriteFrameName("seMaster_revert_a1.png")
    bdSp:setAnchorPoint(ccp(0.5,0.5))
    bdSp:setPosition(ccp(G_VisibleSizeWidth/2,self.bg:getPositionY() - 170))
    self.bgLayer:addChild(bdSp,4)
    bdSp:setTag(4)

    local  bdArr=CCArray:create()
    for kk=1,16 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seMaster_revert_a"..kk..".png")
        bdArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(bdArr)
    animation:setDelayPerUnit(0.1)
    local animate1=CCAnimate:create(animation)
    bdSp:runAction(animate1)


    for i=1,SizeOfTable(self.stencilTb) do
      local scaleTo = CCScaleTo:create(2,1)
      self.stencilTb[i]:setScaleY(0)
    end

    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seMaster_revert_bg_1.png")
    if frame then
        bgWheel:setDisplayFrame(frame)
    end
    circleNei:runAction(CCFadeTo:create(0.3,0))
    circleWai:runAction(CCFadeTo:create(0.3,0))
    self.addBtn:runAction(CCFadeTo:create(0.3,0))
  end

  local function play2()--亮
    local acRotate = CCRotateBy:create(3,360*3)
    local changeSpeed = CCEaseExponentialIn:create(acRotate)--有慢到快，刚开始太慢了
    -- local changeSpeed = CCEaseSineIn:create(acRotate)
    -- local changeSpeed = CCEaseSineOut:create(acRotate)
    -- local changeSpeed = CCEaseExponentialOut:create(acRotate)
    bgWheel:runAction(changeSpeed)

    local shanDianSp=CCSprite:createWithSpriteFrameName("seMaster_revert_l6_1.png")
    shanDianSp:setAnchorPoint(ccp(0.5,0.5))
    shanDianSp:setPosition(ccp(G_VisibleSizeWidth/2,self.bg:getPositionY() - 170))
    self.bgLayer:addChild(shanDianSp)
    shanDianSp:setTag(5)
    local  shanArr=CCArray:create()
    for kk=1,34 do
        local index = kk % 17
        if index == 0 then
          index = 17
        end
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seMaster_revert_l6_"..index..".png")
        shanArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(shanArr)
    animation:setDelayPerUnit(0.1)
    local animate1=CCAnimate:create(animation)
    shanDianSp:runAction(animate1)
  end
  
  local function play1_2()
    circleNei:runAction(CCFadeTo:create(0.3,255))
    circleWai:runAction(CCFadeTo:create(0.3,255))
  end

  local function play1()
    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seMaster_revert_bg_2.png")
    if frame then
        bgWheel:setDisplayFrame(frame)
    end
    for i=1,SizeOfTable(self.stencilTb) do
      local scaleTo = CCScaleTo:create(0.5,1)
      self.stencilTb[i]:runAction(scaleTo)
    end
  end

  local acArr = CCArray:create()
  acArr:addObject(CCCallFunc:create(play1))
  acArr:addObject(CCDelayTime:create(0.4))
  acArr:addObject(CCCallFunc:create(play1_2))
  acArr:addObject(CCDelayTime:create(0.3))
  acArr:addObject(CCCallFunc:create(play2))
  acArr:addObject(CCDelayTime:create(3))
  acArr:addObject(CCCallFunc:create(play3))
  acArr:addObject(CCDelayTime:create(1.6))
  acArr:addObject(CCCallFunc:create(play4))
  local seq = CCSequence:create(acArr)
  self.bg:runAction(seq)
end

function superEquipRevertDialog:tick()
end

function superEquipRevertDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/superEquip/superEquip_image_1.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquip_image_1.pvr.ccz")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/superEquip/seMasterAcImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/seMasterAcImage.pvr.ccz")
    self.equipId = nil--选择分解的装备配置id(如果分解的是装备大师，记录装备大师的唯一ID)
    self.revertItem = nil
    self.addBtn = nil
    self.bg=nil--背景
    self.directSp = nil
    self.play = nil--播放分解动画
    self.stencilTb = nil
    self.getReward = nil
    self=nil
end




