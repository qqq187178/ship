acEasterGiftDialog=commonDialog:new()

function acEasterGiftDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function acEasterGiftDialog:initTableView()
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)

  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 320),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,20))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acEasterGiftDialog:doUserHandler()
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
      CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acEasterGiftNew.plist")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWarImage.plist")
  if(self.panelLineBg) then
    self.panelLineBg:setVisible(false)
  end
  -- self:resetPanelLineBgForActivity(2,G_VisibleSizeHeight - 325, nil, true)

  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local backSprie=CCSprite:create("public/activite_top_bkg7.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-80))
  self.bgLayer:addChild(backSprie)

  self.imgSp2=G_addSp(backSprie, ccp(0,0), "acEasterGiftNew_sg.png", {anchorCcp=ccp(1,0), scale=1.65, childNum=20})
  local function moveFun()
    self.imgSp2:setPosition(0,0)
  end
  local mvTo=CCMoveTo:create(3,ccp(G_SW+G_getW(self.imgSp2),0))
  local callFunc=CCCallFunc:create(moveFun)
  local seq=CCSequence:createWithTwoActions(mvTo,callFunc)
  self.imgSp2:runAction(CCRepeatForever:create(seq))
  
  local titileH = G_VisibleSizeHeight - 95
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),22)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setColor(G_ColorYellowPro)
  timeTime:setPosition(ccp(G_VisibleSizeWidth * 0.5, titileH))
  self.bgLayer:addChild(timeTime,3)
  local vo = acEasterGiftVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,22)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(G_VisibleSizeWidth * 0.5, titileH - 25)
      self.bgLayer:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellowPro)
  end

  local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-60,100),getlocal("activity_easterGift_des_ja_v2"),G_getLS(22, 16),kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,0))
  desLabel:setPosition(ccp(30, 0))
  backSprie:addChild(desLabel,10)

  G_addSp_noPlist(self.bgLayer, "public/activite_top_bkg8.jpg", ccp(10,0), {anchorCcp=ccp(0,0)})
end

function acEasterGiftDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acEasterGiftVoApi:getAcCfg())
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 60,320)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local backSprie=G_addSp(cell, ccp(0,310), "acEasterGiftNew_bkg"..(2-idx)..".png", {anchorCcp=ccp(0,1), childNum=1})
    if idx==0 then
        local sp=G_addSp(backSprie, ccp(520,110), "acEasterGiftNew_blue.png", {anchorCcp=ccp(0.5,0.5), opeacity=126})
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        sp:setBlendFunc(blendFunc)
        local actionArr = CCArray:create()
        actionArr:addObject(CCFadeTo:create(1, 255))
        actionArr:addObject(CCFadeTo:create(1, 126))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
    else
        G_addOneEff(backSprie, ccp(520,120), 8, "acEasterGiftNew_eff" ,{delay=0.12, isblend=true})
    end

    local canReward = acEasterGiftVoApi:checkIfCanRewardById(idx + 1)
    local hadReward = acEasterGiftVoApi:checkIfHadRewardById(idx + 1)

    local cfg = acEasterGiftVoApi:getCfgById(idx+1)
    
    -- local titleBg = CCSprite:createWithSpriteFrameName("localWar_headerBg.png")
    -- titleBg:setAnchorPoint(ccp(0.5,1))
    -- titleBg:setPosition((G_VisibleSizeWidth - 40)/2,263)
    -- cell:addChild(titleBg,1)

    local titleLabel = GetTTFLabel(getlocal("activity_easterGift_subTitle"..idx.."_ja_v2"),22)
    titleLabel:setAnchorPoint(ccp(0,1))
    titleLabel:setPosition(ccp(20,305))
    cell:addChild(titleLabel,10)
    -- titleLabel:setColor(G_ColorYellowPro)
    
    local costGold = cfg.rechange
    local desStr = getlocal("activity_easterGift_subDes"..idx.."_ja_v2", {costGold})
    local desLabel = GetTTFLabelWrap(desStr,G_getLS(22,16),CCSizeMake(G_VisibleSizeWidth-120,60),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(20,10))
    backSprie:addChild(desLabel)
    desLabel:setColor(idx==0 and ccc3(183,247,255) or ccc3(243,209,92))

    -- local resourceLb=GetTTFLabelWrap(getlocal("resourceRequire"),fontSize,CCSizeMake(lbX2Width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- resourceLb:setAnchorPoint(ccp(0.5,0.5))
    -- resourceLb:setPosition(ccp(lbX2,yy))
    -- container:addChild(resourceLb)
    -- resourceLb:setColor(titleColor)

    if hadReward == true then
      local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      rightIcon:setAnchorPoint(ccp(0.5,0.5))
      rightIcon:setPosition(ccp(G_SW*0.5,-50))
      backSprie:addChild(rightIcon)

      -- 显示已领取文字
      -- local hadLabel = GetTTFLabel(getlocal("activity_hadReward"),25)
      -- hadLabel:setAnchorPoint(ccp(1,0.5))
      -- hadLabel:setPosition(ccp(backSprie:getContentSize().width - 10,CenterY))
      -- backSprie:addChild(hadLabel)
    else
      local function rewardHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)
        self:getReward(tag)
      end   
      local rewardBtn=GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn4.png",rewardHandler,idx + 1,getlocal("daily_scene_get"),G_getLS(22,18))
      rewardBtn:setAnchorPoint(ccp(0.5,0.5))
      local rewardMenu=CCMenu:createWithItem(rewardBtn)
      rewardMenu:setPosition(ccp(G_SW*0.5,-50))
      rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
      backSprie:addChild(rewardMenu)
      if canReward == true then 
        rewardBtn:setEnabled(true)
      else
        rewardBtn:setEnabled(false)
      end
    end
 
    
    local award=FormatItem(cfg.r,true,true)

    if award ~= nil then
      local len = SizeOfTable(award)
      for k,v in pairs(award) do
        local icon = G_getItemIcon(v,90,true,self.layerNum,nil,nil,nil,nil,nil,true)
        icon:ignoreAnchorPointForPosition(false)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(20+(k-1)*95, 120))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(icon,1)
        icon:setTag(k)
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

function acEasterGiftDialog:getReward(id)
  if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local function getRewardCallback(fn,data)
      local ret,sData=base:checkServerData(data)
      if ret==true then
        local cfg = acEasterGiftVoApi:getCfgById(id)
        if cfg and cfg.r then
          local award=FormatItem(cfg.r,true)
          for k,v in pairs(award) do
            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
          end
          G_showRewardTip(award,true)
          -- acEasterGiftVoApi:afterGetReward(id)
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
        end
      end
    end
    socketHelper:easterEggGetReward(getRewardCallback,id)
  end
end


function acEasterGiftDialog:tick()
   -- self:updateCd()
end

function acEasterGiftDialog:update()
  local acVo = acEasterGiftVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      local recordPoint = self.tv:getRecordPoint()
      self.tv:reloadData()
      self.tv:recoverToRecordPoint(recordPoint)
    end
  end
end

function acEasterGiftDialog:dispose()
  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/localWar/localWarImage.plist")
  self=nil
end





