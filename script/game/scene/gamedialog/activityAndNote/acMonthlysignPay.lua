acMonthlysignPay={

}

function acMonthlysignPay:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.showFestival = nil -- 显示的节日气氛标题背景框
    self.titleBg = nil
    self.titleIcon = nil
    return nc
end

function acMonthlysignPay:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self:initTableView()
    self:updateTitleBg()
    if self.tv then
        local payCfg = acMonthlysignVoApi:getPayCfg()
        if payCfg then
            local maxLen = SizeOfTable(payCfg)
            local todayCfgIndex = acMonthlysignVoApi:getPayCanRewardCfg()
            if todayCfgIndex == nil then
              todayCfgIndex = acMonthlysignVoApi:getCurrentPayCfg()
            end
            if todayCfgIndex then
              local hang = -150 * (maxLen - todayCfgIndex)+(G_VisibleSizeHeight-305) - 150-- tv 自动跑到当天所在行
              if hang > 0 then
                if 150 * maxLen < (G_VisibleSizeHeight-305) then
                  hang = -150 * maxLen + (G_VisibleSizeHeight-305)
                else
                  hang = 0
                end
              end
              local recordPoint = self.tv:getRecordPoint()
              recordPoint.y = hang
              self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end

    local function forbidClick()
    end
    local capInSet1 = CCRect(20, 20, 10, 10);
    local topForbidHeight = self.bgLayer:getContentSize().height*0.2
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet1,forbidClick)
    self.topforbidSp:setTouchPriority(-(layerNum-1)*20-3)
    self.topforbidSp:setAnchorPoint(ccp(0.5,1))
    self.topforbidSp:setContentSize(CCSize(self.bgLayer:getContentSize().width,270))
    self.topforbidSp:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height)
    self.bgLayer:addChild(self.topforbidSp)
    self.topforbidSp:setVisible(false)
    return self.bgLayer
end



function acMonthlysignPay:initTableView()
  local paySubTitle
  local version = acMonthlysignVoApi:getVersion()
  if version == nil or version == 1 or version == 2  then
    if G_isArab() == true then
      CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
      CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
      self.titleBg = CCSprite:create("ar/monthlysignPayTitleBg_ar.jpg")
      CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
      CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    else
      self.titleBg = CCSprite:createWithSpriteFrameName("monthlysignPayTitleBg.jpg")
    end
    paySubTitle=GetTTFLabelWrap(getlocal("activity_monthlysign_desc_pay"),28,CCSizeMake(self.titleBg:getContentSize().width-140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    paySubTitle:setAnchorPoint(ccp(0,0.5))
    paySubTitle:setPosition(ccp(10,self.titleBg:getContentSize().height/2))
  else
    self.titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",CCRect(65,25,1,1),function () do return end end)
    self.titleBg:setContentSize(CCSizeMake(588,116))
    paySubTitle=GetTTFLabelWrap(getlocal("activity_monthlysign_desc_pay"),28,CCSizeMake(self.titleBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    paySubTitle:setAnchorPoint(ccp(0.5,0.5))
    paySubTitle:setPosition(ccp(self.titleBg:getContentSize().width/2,self.titleBg:getContentSize().height/2))
  end
  self.titleBg:setAnchorPoint(ccp(0.5,1))
  self.titleBg:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-160)
  self.bgLayer:addChild(self.titleBg,1)

  self.titleBg:addChild(paySubTitle,3)
  -- paySubTitle:setColor(G_ColorYellowPro)

  local function callBack(...)
     return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-305),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(20,28))
  self.bgLayer:addChild(self.tv)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acMonthlysignPay:update()
    if self then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
      end
      self:updateTitleBg()
    end
end

function acMonthlysignPay:updateTitleBg()
  local festival = acMonthlysignVoApi:getCurrentFestivalPayCfg()
  if festival == nil or festival < 0 then
    festival = 0
  end

  if self.showFestival ~= festival and self.titleBg then
    if self.titleIcon then
        self.titleIcon:removeFromParentAndCleanup(true)
        self.titleIcon = nil 
    end
    self.showFestival = festival
    if festival > 0 then
      self.titleIcon = CCSprite:createWithSpriteFrameName("monthlysignPayTitle"..festival..".png")
      self.titleIcon:setAnchorPoint(ccp(1,1))
      self.titleIcon:setPosition(self.titleBg:getContentSize().width,self.titleBg:getContentSize().height)
      self.titleBg:addChild(self.titleIcon,2)
    end
  end
end

function acMonthlysignPay:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    local payCfg = acMonthlysignVoApi:getPayCfg()
    if payCfg then
      return SizeOfTable(payCfg)
    end
    return 0 
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth-40,150)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    --此条活动配置
    local cfgIndex = idx+1
    local cfg= acMonthlysignVoApi:getPayCfgByIndex(cfgIndex)
    local day  -- 某天
    local month -- 某月
    local flag = 0
    if cfg then
        if cfg.d then
          day = cfg.d
        end
        if cfg.m then
          month = cfg.m
        end
        if cfg.f then
          flag = cfg.f
        end
    end

    -- local bgImage = "7daysBg.png"
    local dayIconImage = "dayIconBlue.png"
    if flag > 0 then
      -- bgImage= "7daysLight.png"
      dayIconImage = "dayIconGreen.png"
    end 
    local bgImage
    local version = acMonthlysignVoApi:getVersion()
    if version == nil or version == 1 or version == 2  then
      bgImage = "7daysLight.png"
    else
      bgImage = "7daysBg.png"
    end
    local sprieBg=CCSprite:createWithSpriteFrameName(bgImage)
    sprieBg:setAnchorPoint(ccp(0.5,0))
    sprieBg:setScaleX(0.98)
    sprieBg:setPosition(ccp((G_VisibleSizeWidth-40)/2,10))
    cell:addChild(sprieBg)

    local  centerY = 10 + sprieBg:getContentSize().height/2

    local dayIcon = CCSprite:createWithSpriteFrameName(dayIconImage)
    dayIcon:setAnchorPoint(ccp(0.5,0.5))
    dayIcon:setPosition(10+dayIcon:getContentSize().width/2,10+sprieBg:getContentSize().height-dayIcon:getContentSize().height/2)
    cell:addChild(dayIcon)

    local onDayIconY = dayIcon:getContentSize().height-50
    local dayIconW = dayIcon:getContentSize().width
    
    local loginStr
    if month and day then
      if G_isArab() == true then
        local monthStr
        if tonumber(month) > 9 then
          monthStr = month
        else
          monthStr = "0"..month
        end
        local dayStr
        if tonumber(day) > 9 then
          dayStr = day
        else
          dayStr = "0"..day
        end
        loginStr = getlocal("scheduleChapter",{monthStr,dayStr})
      else
        loginStr = getlocal("activity_equipSearch_data",{month,day})
      end
    else
      loginStr = getlocal("activity_continueRecharge_dayDes",{cfgIndex})
    end
      
    local loginLabel = GetTTFLabelWrap(loginStr,24,CCSizeMake(dayIconW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)--GetTTFLabel(getlocal("activity_equipSearch_data",{month,day}),20)
    loginLabel:setAnchorPoint(ccp(0.5,0.5))
    loginLabel:setPosition(dayIconW/2,onDayIconY)
    dayIcon:addChild(loginLabel)

    local iconStartX = 20+dayIcon:getContentSize().width
    local cfgReward = cfg.r
    if cfgReward then
      local reward = FormatItem(cfgReward)
      local iconSize = 85
      local function clickIcon(...)
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              return true
          end
          return false
      end
      for k,v in pairs(reward) do
        local icon,scale = G_getItemIcon(v,iconSize,true,self.layerNum,clickIcon,self.tv)
        icon:ignoreAnchorPointForPosition(false)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setPosition(iconStartX+iconSize/2+(k-1)*(iconSize+5),centerY)
        cell:addChild(icon)

        local numLb = GetTTFLabel("x"..v.num,30)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getPositionX()+iconSize/2,icon:getPositionY()-iconSize/2)
        cell:addChild(numLb)
        numLb:setColor(G_ColorYellow)

      end
    end

    local stateX = self.bgLayer:getContentSize().width-150
    --显示状态
    local payState
    if month and day then
      payState = acMonthlysignVoApi:getPayRewardState(cfgIndex,month,day)
    else
      payState = acMonthlysignVoApi:getPayRewardState(cfgIndex)
    end
    if payState == acMonthlysignVoApi.payStateEnd then -- 已结束
      local endLb=GetTTFLabelWrap(getlocal("activity_heartOfIron_over"),25,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      endLb:setAnchorPoint(ccp(0.5,0.5))
      endLb:setPosition(stateX,centerY)
      -- endLb:setColor(G_ColorYellowPro)
      cell:addChild(endLb)
    elseif payState == acMonthlysignVoApi.payStateHadReward then--已领取显示对号
        local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
        rightIcon:setAnchorPoint(ccp(0.5,0.5))
        rightIcon:setPosition(stateX,centerY)
        cell:addChild(rightIcon)
    elseif payState == acMonthlysignVoApi.payStateHadRecharge then--已充值，未领取显示领取按钮
        local function rewardHandler(tag,object)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                  if G_checkClickEnable()==false then
                      do
                          return
                      end
                  else
                      base.setWaitTime=G_getCurDeviceMillTime()
                  end
                  PlayEffect(audioCfg.mouseClick)
                  self:getPayReward(tag)
            end
        end
        local rewardItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardHandler,cfgIndex,getlocal("newGiftsReward"),25)
        local rewardBtn=CCMenu:createWithItem(rewardItem)
        rewardBtn:setAnchorPoint(ccp(0.5,0.5))
        rewardBtn:setPosition(stateX,centerY)
        rewardBtn:setTouchPriority(-(self.layerNum-1)*20-1)
        cell:addChild(rewardBtn)
    else
        local function rechargeHandler(tag,object)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                  if G_checkClickEnable()==false then
                      do
                          return
                      end
                  else
                      base.setWaitTime=G_getCurDeviceMillTime()
                  end
                  PlayEffect(audioCfg.mouseClick)
                  activityAndNoteDialog:closeAllDialog()
                  vipVoApi:showRechargeDialog(3)
            end
        end
        local rechargeItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",rechargeHandler,idx+1,getlocal("recharge"),25)
        local rechargeBtn=CCMenu:createWithItem(rechargeItem)
        rechargeBtn:setAnchorPoint(ccp(0.5,0.5))
        rechargeBtn:setPosition(stateX,centerY)
        rechargeBtn:setTouchPriority(-(self.layerNum-1)*20-1)
        cell:addChild(rechargeBtn)
        if payState == acMonthlysignVoApi.payStateNotRecharge then--未充值显示充值按钮
           rechargeItem:setEnabled(true)
        elseif payState == acMonthlysignVoApi.payStateNotOpen then -- 时间未到，未开启
           rechargeItem:setEnabled(false)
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

function acMonthlysignPay:getPayReward(cfgIndex)
    local cfg = acMonthlysignVoApi:getPayCfgByIndex(cfgIndex)
    local day  -- 某天
    local month -- 某月
    if cfg then
        if cfg.d then
          day = cfg.d
        end
        if cfg.m then
          month = cfg.m
        end
    end
    local payState
    if month and day then
      payState = acMonthlysignVoApi:getPayRewardState(cfgIndex,month,day)
    else
      payState = acMonthlysignVoApi:getPayRewardState(cfgIndex)
    end
    if payState == acMonthlysignVoApi.payStateHadRecharge then

        local function getRawardCallback(fn,data)
          local ret,sData=base:checkServerData(data)
          if ret==true then
                local rewardTb
                if sData.data and sData.data.reward then
                   rewardTb = FormatItem(sData.data.reward)
                elseif cfg and cfg.r then
                   rewardTb = FormatItem(cfg.r)
                end
                if rewardTb then
                    for k,v in pairs(rewardTb) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end 
                    G_showRewardTip(rewardTb,true)
                end
                acMonthlysignVoApi:afterGetReward()
          end
        end
        socketHelper:monthlysignGetReward(1,cfgIndex,getRawardCallback)
    end
end

function acMonthlysignPay:dispose()
    if G_isArab() == true then 
        CCTextureCache:sharedTextureCache():removeTextureForKey("ar/monthlysignPayTitleBg_ar.jpg")
    end
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.tv=nil
    self.layerNum=nil
    self.showFestival = nil
    self.titleBg = nil
    self.titleIcon = nil
    self = nil
end
