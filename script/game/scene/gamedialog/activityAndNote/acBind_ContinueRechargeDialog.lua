acBind_ContinueRechargeDialog=commonDialog:new()

function acBind_ContinueRechargeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.currentDay = nil -- 当前是第几天
    self.continueDay = nil--当前连续充值天数
    self.spriteBg = nil --大奖的显示信息背景
    self.bigBtnType = nil --大奖的按钮状态
    -- 引力失常的plist
    G_ap("boatImage/mainUi/activity/speedupDiscImage")
    -- 新军团战的plist
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")

    G_addFlickerPlist()

    return nc
end

function acBind_ContinueRechargeDialog:initTableView()
  self.currentDay = acBind_ContinueRechargeVoApi:getCurrentDay()

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-30, G_VisibleSizeHeight - 110))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 25))
 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 540),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,30))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(20)

  self.topforbidSp:setPosition(ccp(0,G_VisibleSizeHeight - 510))
  self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, G_VisibleSizeHeight-570))
  self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 30))
end

function acBind_ContinueRechargeDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return acBind_ContinueRechargeVoApi:getTotalDays()
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 20,200)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local totalW = 595
    local barH = 190

    local btnType,btnStr

    local dayIndex = idx+1
    local need=acBind_ContinueRechargeVoApi:getNeedMoneyByDay(dayIndex)--领奖需要的充值数量
    local had=acBind_ContinueRechargeVoApi:getRechargeByDay(dayIndex)--已充值数量

    local showReward = acBind_ContinueRechargeVoApi:getDayReward(dayIndex)
    if showReward then
        showReward = FormatItem(showReward,true,true)
    end
    
    local function nilFunc( ... )
        -- body
    end
    local sprieBg=LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(110, 67, 1, 1),nilFunc)
    sprieBg:setContentSize(CCSizeMake(totalW,barH))
    sprieBg:setAnchorPoint(ccp(0.5,0))
    sprieBg:setPosition(ccp((G_VisibleSizeWidth - 20)/2,10))
    cell:addChild(sprieBg)

    local subTitleSp=LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_sub_title_bg.png",CCRect(30, 22, 1, 1),nilFunc)
    local titleSpWidth = 260
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="ja" then
        titleSpWidth = 350
    end
    subTitleSp:setContentSize(CCSizeMake(titleSpWidth,44))
    subTitleSp:setAnchorPoint(ccp(0,1))
    subTitleSp:setPosition(ccp(-1,barH))
    sprieBg:addChild(subTitleSp,2)

    local getLb=GetTTFLabel(getlocal("activity_rechargeDouble_get"),20)
    getLb:setAnchorPoint(ccp(0,0.5))
    getLb:setPosition(ccp(16,barH - 64))
    sprieBg:addChild(getLb)

    local rechargeLabel = GetTTFLabel(getlocal("activity_bindcontinueRecharge_dayNeed",{dayIndex}),24)
    rechargeLabel:setAnchorPoint(ccp(0,0.5))
    rechargeLabel:setPosition(ccp(16,25))
    subTitleSp:addChild(rechargeLabel,3)
    
    local moneyLabel = GetTTFLabel(tostring(need),30)
    moneyLabel:setAnchorPoint(ccp(0,0.5))
    moneyLabel:setPosition(ccp(16+rechargeLabel:getContentSize().width,25))
    moneyLabel:setColor(G_ColorYellowPro)
    subTitleSp:addChild(moneyLabel,4)
    
    local iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
    iconGold:setAnchorPoint(ccp(0,0.5))
    iconGold:setPosition(ccp(moneyLabel:getPositionX() + moneyLabel:getContentSize().width,25))
    subTitleSp:addChild(iconGold,5)

    if had < need then
      if dayIndex < self.currentDay then 
          btnType = 1 -- 当前已过，未充值完成
      elseif dayIndex == self.currentDay then
          btnType = 2 -- 当前未过，未充值完成
          btnStr = getlocal("activity_bindcontinueRecharge_recharge")
      else
          btnType = 5 --当前未到日期
          btnStr = getlocal("activity_bindcontinueRecharge_recharge")
      end
    else
      local isGetReward = acBind_ContinueRechargeVoApi:checkIfHadRewardByDay(dayIndex)
      if isGetReward == true then
        btnType = 4
      else
        btnType = 3--当前已充值完成,未领取奖励
      end
    end
    
    if btnType == 1 then
        local overLabel = GetTTFLabel(getlocal("activity_bindcontinueRecharge_over"), 24)
        overLabel:setAnchorPoint(ccp(0.5,0.5))
        overLabel:setPosition(ccp(totalW - 95,60))
        sprieBg:addChild(overLabel)
    else
        local continueLabel = GetTTFLabel("("..getlocal("scheduleChapter",{had,need})..")",24)
        continueLabel:setAnchorPoint(ccp(0.5,0))
        continueLabel:setPosition(ccp(totalW - 95,sprieBg:getContentSize().height/2+10))
        sprieBg:addChild(continueLabel)

        if btnType == 4 then
          local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
          rightIcon:setAnchorPoint(ccp(0.5,0.5))
          rightIcon:setPosition(ccp(totalW - 95,60))
          sprieBg:addChild(rightIcon,1)
        else
          local function touch(tag,object)
            PlayEffect(audioCfg.mouseClick)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              if G_checkClickEnable()==false then
                  do
                      return
                  end
              else
                  base.setWaitTime=G_getCurDeviceMillTime()
              end
              if tag == 2 then--充值
                activityAndNoteDialog:closeAllDialog()
                vipVoApi:showRechargeDialog(self.layerNum+1)
              elseif tag == 3 then--领奖
                self:getReward(dayIndex)
              end
            end
          end

          local menuItemDesc
          if btnType == 3 then
            menuItemDesc=GetButtonItem("newUI_reward_btn.png","newUI_reward_btn_down.png","newUI_reward_btn_down.png",touch,btnType,"",28)
          else
            menuItemDesc=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",touch,btnType,btnStr,28)
          end
          menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
          menuItemDesc:setScale(0.8)
          local menuDesc=CCMenu:createWithItem(menuItemDesc)
          menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
          menuDesc:setPosition(ccp(totalW - 95, 60))
          sprieBg:addChild(menuDesc,7)
          if btnType == 5 then
              menuItemDesc:setEnabled(false)
          end
        end
    end

    if showReward then
      local function showTip()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          return true
        else
          return false
        end
      end
      local rIndex = 0
      
      local addFlickerTable = acBind_ContinueRechargeVoApi:getAddFlickerPIDbyDay(dayIndex)
      for k,v in pairs(showReward) do
        local icon = G_getItemIcon(v,80,true,self.layerNum,showTip,nil,nil,nil,nil,true,100)
        icon:setPosition(ccp(rIndex * 100 + 55,60))
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        sprieBg:addChild(icon,8+rIndex)
        if addFlickerTable and addFlickerTable[v.type] and addFlickerTable[v.type][v.key] then
              local typeIndex = tonumber(addFlickerTable[v.type][v.key])--1,黄色,2紫色,3蓝色
              if typeIndex == 1 then
                G_addRectFlicker2(sprieBg,1.1,1.1,rIndex,"y",ccp(rIndex * 100 + 55,60),10+rIndex)
              elseif typeIndex == 2 then
                G_addRectFlicker2(sprieBg,1.1,1.1,rIndex,"p",ccp(rIndex * 100 + 55,60),10+rIndex)
              else
                G_addRectFlicker2(sprieBg,1.1,1.1,rIndex,"b",ccp(rIndex * 100 + 55,60),10+rIndex)
              end
        end
        rIndex = rIndex + 1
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

function acBind_ContinueRechargeDialog:getReward(dayIndex)
  if acBind_ContinueRechargeVoApi:canReward() == true then
    local function getRawardCallback(fn,data)
      if base:checkServerData(data)==true then
          if self==nil or self.tv==nil then
              do return end
          end
          local reward
          if dayIndex ~= nil then
            local dayReward = acBind_ContinueRechargeVoApi:getDayReward(dayIndex)
            reward = FormatItem(dayReward, true)
          else
            local bigRe = acBind_ContinueRechargeVoApi:getBigReward()
            reward = FormatItem(bigRe, true)
          end
          for k,v in pairs(reward) do
            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
          end
          G_showRewardTip(reward,true)

          acBind_ContinueRechargeVoApi:afterGetReward(dayIndex)
          self:update()
      end
    end
    socketHelper:getBindContinueRechargeReward(getRawardCallback,dayIndex)
  end
end


function acBind_ContinueRechargeDialog:doUserHandler()  
  local function cellClick(hd,fn,index)
  end

  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local backSprie = CCSprite:create("boatImage/mainUi/activity/acBindcontinueRecharge_bg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  backSprie:setAnchorPoint(ccp(0.5,0))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 310))
  self.bgLayer:addChild(backSprie)
  
  local acVo = acBind_ContinueRechargeVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,24)
  messageLabel:setColor(G_ColorYellowPro)
  messageLabel:setAnchorPoint(ccp(0,0))
  messageLabel:setPosition(ccp(12, 80))
  backSprie:addChild(messageLabel)

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),24)
  acLabel:setColor(G_ColorYellowPro)
  acLabel:setAnchorPoint(ccp(0,0))
  acLabel:setPosition(ccp(12, 85 + messageLabel:getContentSize().height))
  backSprie:addChild(acLabel)

  local desTv, desLabel = G_LabelTableView(CCSizeMake(backSprie:getContentSize().width-100, 60),getlocal("activity_bindcontinueRecharge_desc",{acBind_ContinueRechargeVoApi:getContinueNeedDay()}),24,kCCTextAlignmentLeft)
  backSprie:addChild(desTv)
  desTv:setPosition(ccp(12,10))
  desTv:setAnchorPoint(ccp(0,0))
  desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
  desTv:setMaxDisToBottomOrTop(100)

  local w = 595 -- 背景框的宽度
  local function nilFunc( ... )
      -- body
  end
  self.spriteBg=LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 20, 1, 1),nilFunc)--(40, 20, 1, 1)--CCRect(110, 67, 1, 1)
  self.spriteBg:setContentSize(CCSizeMake(w,190))
  self.spriteBg:setAnchorPoint(ccp(0.5,0))
  self.spriteBg:setPosition(ccp(G_VisibleSizeWidth/2,backSprie:getPositionY() - 190))
  self.bgLayer:addChild(self.spriteBg)

  local subTitleSp=LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_sub_title_bg.png",CCRect(30, 22, 1, 1),nilFunc)
  subTitleSp:setContentSize(CCSizeMake(400,44))
  subTitleSp:setAnchorPoint(ccp(0,1))
  subTitleSp:setPosition(ccp(-1,190))
  self.spriteBg:addChild(subTitleSp)


  local getLb=GetTTFLabel(getlocal("activity_rechargeDouble_get"),20)
  getLb:setAnchorPoint(ccp(0,0.5))
  getLb:setPosition(ccp(16,126))
  self.spriteBg:addChild(getLb)

  local continueNeedDay = acBind_ContinueRechargeVoApi:getContinueNeedDay()
  self.continueDay = acBind_ContinueRechargeVoApi:getContinueDay()

  local continueNeedLabel = GetTTFLabel(getlocal("activity_bindcontinueRecharge_continueNeed",{continueNeedDay}),24)
  continueNeedLabel:setAnchorPoint(ccp(0,0.5))
  continueNeedLabel:setPosition(ccp(16,25))
  subTitleSp:addChild(continueNeedLabel)
  
  local continueLabel = GetTTFLabel(getlocal("activity_bindcontinueRecharge_continueDay",{self.continueDay}),24)
  continueLabel:setAnchorPoint(ccp(1,0))
  continueLabel:setPosition(ccp(self.spriteBg:getContentSize().width - 10,self.spriteBg:getContentSize().height/2+10))
  self.spriteBg:addChild(continueLabel)
  continueLabel:setTag(11)

  local bigRe = acBind_ContinueRechargeVoApi:getBigReward()
  showReward = FormatItem(bigRe,true,true)
  if showReward then
    local rIndex = 0
    local addFlickerTable = acBind_ContinueRechargeVoApi:getAddFlickerPIDbyDay(dayIndex)
    for k,v in pairs(showReward) do
      local icon = G_getItemIcon(v,80,true,self.layerNum,nil,nil,nil,nil,nil,true,100)
      icon:setPosition(ccp(rIndex * 100 + 55,60))
      icon:setTouchPriority(-(self.layerNum-1)*20-5)
      self.spriteBg:addChild(icon)
      if addFlickerTable and addFlickerTable[v.type] and addFlickerTable[v.type][v.key] then
          local typeIndex = tonumber(addFlickerTable[v.type][v.key])--1,黄色,2紫色,3蓝色
          if typeIndex == 1 then
            G_addRectFlicker2(self.spriteBg,1.1,1.1,rIndex,"y",ccp(rIndex * 100 + 55,60),10+rIndex)
          elseif typeIndex == 2 then
            G_addRectFlicker2(self.spriteBg,1.1,1.1,rIndex,"p",ccp(rIndex * 100 + 55,60),10+rIndex)
          else
            G_addRectFlicker2(self.spriteBg,1.1,1.1,rIndex,"b",ccp(rIndex * 100 + 55,60),10+rIndex)
          end
      end
      rIndex = rIndex + 1
    end
  end
  
  local btnStr
  if self.continueDay < continueNeedDay then
    self.bigBtnType = 2 -- 当前未过，未充值完成
    btnStr = getlocal("activity_bindcontinueRecharge_recharge")
  elseif acBind_ContinueRechargeVoApi:checkIfHadReward() == false then
    self.bigBtnType = 5 -- 领取大奖
  else
    self.bigBtnType = 4 -- 已领取大奖
  end


  if self.bigBtnType == 4 then
    local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
    rightIcon:setAnchorPoint(ccp(0.5,0.5))
    rightIcon:setPosition(ccp(w - 95,60))
    self.spriteBg:addChild(rightIcon)
    rightIcon:setTag(22)
  elseif self.bigBtnType then
    local function touch(tag,object)
      PlayEffect(audioCfg.mouseClick)
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      if tag == 2 then--充值
        activityAndNoteDialog:closeAllDialog()
        vipVoApi:showRechargeDialog(self.layerNum+1)
      elseif tag == 5 then--领取大奖
        self:getReward()
      end
    end

    local menuItemDesc
    if self.bigBtnType == 5 then
      menuItemDesc=GetButtonItem("newUI_reward_btn.png","newUI_reward_btn_down.png","newUI_reward_btn_down.png",touch,self.bigBtnType,"",28)
    else
      menuItemDesc=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",touch,self.bigBtnType,btnStr,28)
    end
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-4)
    menuDesc:setPosition(ccp(w - 95, 60))
    self.spriteBg:addChild(menuDesc)
    menuDesc:setTag(33)
  end

  local bottomLine=CCSprite:createWithSpriteFrameName("battle_result_line.png")
  bottomLine:setAnchorPoint(ccp(0.5,0.5))
  bottomLine:setScaleX(w/bottomLine:getContentSize().width)
  bottomLine:setPosition(ccp(G_VisibleSizeWidth/2,self.spriteBg:getPositionY() -5))
  self.bgLayer:addChild(bottomLine)
end

--更新最终大奖的显示
function acBind_ContinueRechargeDialog:updateBigReward()
  if self.spriteBg == nil then
      do return end
  end
  
  local continueNeedDay = acBind_ContinueRechargeVoApi:getContinueNeedDay()
  local continueDay = acBind_ContinueRechargeVoApi:getContinueDay()
  if continueDay ~= self.continueDay then
    self.continueDay = continueDay
    local continueLabel = tolua.cast(self.spriteBg:getChildByTag(11),"CCLabelTTF")
    if continueLabel then
      continueLabel:setString(getlocal("activity_bindcontinueRecharge_continueDay",{continueDay}))
    end
  end

  local btnType,btnStr
  if self.continueDay < continueNeedDay then
    btnType = 2 -- 当前未过，未充值完成
    btnStr = getlocal("activity_bindcontinueRecharge_recharge")
  elseif acBind_ContinueRechargeVoApi:checkIfHadReward() == false then
    btnType = 5 -- 领取大奖
  else
    btnType = 4 -- 已领取大奖
  end
  if btnType ~= self.bigBtnType then
    self.bigBtnType = btnType
    local rightIcon = tolua.cast(self.spriteBg:getChildByTag(22),"CCSprite")
    local menuDesc = tolua.cast(self.spriteBg:getChildByTag(33),"CCSprite")
    local w = 595 -- 背景框的宽度

    if menuDesc then
      menuDesc:removeAllChildrenWithCleanup(true)
      menuDesc:removeFromParentAndCleanup(true)
      menuDesc = nil
    end
    if self.bigBtnType == 4 then
      if rightIcon == nil then
        local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
        rightIcon:setAnchorPoint(ccp(0.5,0.5))
        rightIcon:setPosition(ccp(w - 95,60))
        self.spriteBg:addChild(rightIcon)
        rightIcon:setTag(22)
      end
    elseif self.bigBtnType then
      if rightIcon then
        rightIcon:removeAllChildrenWithCleanup(true)
        rightIcon:removeFromParentAndCleanup(true)
        rightIcon = nil
      end
      local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if tag == 2 then--充值
          activityAndNoteDialog:closeAllDialog()
          vipVoApi:showRechargeDialog(self.layerNum+1)
        elseif tag == 5 then--领取大奖
          self:getReward()
        end
      end

      local menuItemDesc
      if self.bigBtnType == 5 then
        menuItemDesc=GetButtonItem("newUI_reward_btn.png","newUI_reward_btn_down.png","newUI_reward_btn_down.png",touch,self.bigBtnType,"",28)
      else
        menuItemDesc=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",touch,self.bigBtnType,btnStr,28)
      end
      menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
      menuItemDesc:setScale(0.8)
      local menuDesc=CCMenu:createWithItem(menuItemDesc)
      menuDesc:setTouchPriority(-(self.layerNum-1)*20-4)
      menuDesc:setPosition(ccp(w - 95, 60))
      self.spriteBg:addChild(menuDesc)
      menuDesc:setTag(33)
    end
  end
end

function acBind_ContinueRechargeDialog:tick()
  local day = acBind_ContinueRechargeVoApi:getCurrentDay()
  if self.currentDay ~= day then
    self.currentDay = day
    self:update()
  end
end

function acBind_ContinueRechargeDialog:update()
  local acVo = acBind_ContinueRechargeVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false or base.bindActive == 0 then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    else
      if self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
      end
      self:updateBigReward()
    end
  end
end

function acBind_ContinueRechargeDialog:dispose()
  G_rp("boatImage/mainUi/activity/speedupDiscImage")
  
  G_removeFlickerPlist()
  self.currentDay = nil -- 当前是第几天
  self.continueDay = nil--当前连续充值天数
  self.spriteBg = nil --大奖的显示信息背景
  self.bigBtnType = nil --大奖的按钮状态
  self=nil
end





