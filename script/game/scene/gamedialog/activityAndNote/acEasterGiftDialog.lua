acEasterGiftDialog=commonDialog:new()

function acEasterGiftDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function acEasterGiftDialog:initTableView()
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWarImage.plist")
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)

  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 350),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,20))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acEasterGiftDialog:doUserHandler()
  self:resetPanelLineBgForActivity(2,G_VisibleSizeHeight - 325)
  local titleW = G_VisibleSizeWidth - 20

  local backSprie =CCSprite:createWithSpriteFrameName("searchEasterEgg_titleBg.jpg")
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 90))
  self.bgLayer:addChild(backSprie)
  local titileH = backSprie:getContentSize().height
  
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setColor(G_ColorYellowPro)
  timeTime:setPosition(ccp(titleW * 0.7, titileH -10))
  backSprie:addChild(timeTime,3)
  local vo = acEasterGiftVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,25)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(titleW * 0.7, titileH - 50)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellowPro)
  end

  local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-350,140),getlocal("activity_easterGift_des"),24,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,0.5))
  desLabel:setPosition(ccp(300, titileH/2-100))
  backSprie:addChild(desLabel,5)

end

function acEasterGiftDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acEasterGiftVoApi:getAcCfg())
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 40,290)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local CenterY = 60
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 70, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 196))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(10,4))
    cell:addChild(backSprie,1)

    local canReward = acEasterGiftVoApi:checkIfCanRewardById(idx + 1)
    local hadReward = acEasterGiftVoApi:checkIfHadRewardById(idx + 1)

    local cfg = acEasterGiftVoApi:getCfgById(idx+1)
    
    local titleBg = CCSprite:createWithSpriteFrameName("localWar_headerBg.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition((G_VisibleSizeWidth - 40)/2,263)
    cell:addChild(titleBg,1)

    local titleLabel = GetTTFLabel(getlocal("activity_easterGift_subTitle"..idx),30)
    titleLabel:setAnchorPoint(ccp(0.5,0.5))
    titleLabel:setPosition(getCenterPoint(titleBg))
    titleBg:addChild(titleLabel)
    titleLabel:setColor(G_ColorYellowPro)
    
    
    local desLabel = GetTTFLabel(getlocal("activity_easterGift_subDes"..idx),G_getLS(24,20))
    desLabel:setAnchorPoint(ccp(0,1))
    desLabel:setPosition(ccp(20,backSprie:getContentSize().height - 8))
    backSprie:addChild(desLabel)
    desLabel:setColor(G_ColorGreen)

    if hadReward == true then
      local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      rightIcon:setAnchorPoint(ccp(0.5,0.5))
      rightIcon:setPosition(ccp(backSprie:getContentSize().width - 100,CenterY))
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
      local rewardBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardHandler,idx + 1,getlocal("daily_scene_get"),25)
      rewardBtn:setAnchorPoint(ccp(0.5,0.5))
      local rewardMenu=CCMenu:createWithItem(rewardBtn)
      rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 100,CenterY))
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
        icon:setPosition(ccp(20+(k-1)*95 ,CenterY))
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





