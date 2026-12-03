acSearchEasterEggDialog=commonDialog:new()

function acSearchEasterEggDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.numLabel = nil
    self.eggTable = nil
    return nc
end


function acSearchEasterEggDialog:initTableView()
  self.numLabel = {}
  self.eggTable = {}
  local centerX = self.bgLayer:getContentSize().width/2
  local eggY = G_VisibleSizeHeight - 460
  local nameY
  local eggX
  local minHeight
  local nameColor
  local function showInfoHandler(hd,fn,idx)
    if self then
      local eggNum =  acSearchEasterEggVoApi:getEggNumByType(idx)
      item = {name = getlocal("activity_searchEasterEgg_egg"..idx), pic = "searchEasterEgg"..idx..".png", num = eggNum, desc="activity_searchEasterEgg_eggDes"..idx}
      propInfoDialog:create(sceneGame,item,self.layerNum+1)
    end
  end
  
  for i=1,3 do
    local egg=LuaCCSprite:createWithSpriteFrameName("searchEasterEgg"..i..".png",showInfoHandler)
    egg:setAnchorPoint(ccp(0.5,0))
    egg:setTouchPriority(-(self.layerNum-1)*20-5)
    egg:setTag(i)

    if i == 1 then
      eggX = centerX-200
      nameColor= ccc3(33,191,225)
    elseif i == 2 then
       eggX = centerX
       nameColor= ccc3(94,204,15)
    else
       eggX = centerX+200
       nameColor= ccc3(255,0,0)
    end
    egg:setPosition(ccp(eggX, eggY-10))
    self.bgLayer:addChild(egg,11)

    if G_isArab() == false then
        local eggShadow = CCSprite:createWithSpriteFrameName("searchEasterEgg_shadow.png")
        eggShadow:setAnchorPoint(ccp(0.5,0))
        eggShadow:setPosition(eggX,eggY)
        self.bgLayer:addChild(eggShadow,10)
    end
    

    -- --彩蛋扭一扭
    -- local time = 0.1
    -- local rotate1=CCRotateTo:create(time, 30)
    -- local rotate2=CCRotateTo:create(time, -30)
    -- local rotate3=CCRotateTo:create(time, 20)
    -- local rotate4=CCRotateTo:create(time, -20)
    -- local rotate5=CCRotateTo:create(time, 0)
    
    -- local delay=CCDelayTime:create(5)
    -- local acArr=CCArray:create()
    -- acArr:addObject(rotate1)
    -- acArr:addObject(rotate2)
    -- acArr:addObject(rotate3)
    -- acArr:addObject(rotate4)
    -- acArr:addObject(rotate5)
    -- acArr:addObject(delay)
    -- local seq=CCSequence:create(acArr)
    -- local repeatForever=CCRepeatForever:create(seq)
    -- egg:runAction(repeatForever)

    nameY = eggY - 20

    local eggName = GetTTFLabelWrap(getlocal("activity_searchEasterEgg_egg"..i),24,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    eggName:setAnchorPoint(ccp(0.5,1))
    eggName:setPosition(eggX, nameY)
    self.bgLayer:addChild(eggName,12)
    eggName:setColor(nameColor)
    
    local num = acSearchEasterEggVoApi:getEggNumByType(i)
    local eggNum = GetTTFLabelWrap(getlocal("propInfoNum",{num}),24,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    eggNum:setAnchorPoint(ccp(0.5,1))
    eggNum:setPosition(eggX, nameY - eggName:getContentSize().height - 10)
    self.bgLayer:addChild(eggNum,13)

    self.numLabel[i] = eggNum
    self.eggTable[i] = egg

    
    
    local totalHeight = eggY - 20 - eggName:getContentSize().height - eggNum:getContentSize().height - 20--名字和数量之间相差10，数量和tv之前相差10
    if minHeight == nil or totalHeight < minHeight then
       minHeight = totalHeight
    end
  end

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,minHeight-20),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,20))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acSearchEasterEggDialog:doUserHandler()
  self:resetPanelLineBgForActivity(1,G_VisibleSizeHeight - 325)
  local titleW = G_VisibleSizeWidth - 20
  
  local backSprie =CCSprite:createWithSpriteFrameName("searchEasterEgg_titleBg.jpg")
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 90))
  self.bgLayer:addChild(backSprie)

  local titileH = backSprie:getContentSize().height

  local function touch(tag,object)
    self:openInfo()
  end

  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(titleW - 50, titileH - 20))
  backSprie:addChild(menuDesc,1)
  
  
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setColor(G_ColorYellowPro)
  timeTime:setPosition(ccp(titleW * 0.7, titileH -10))
  backSprie:addChild(timeTime,3)
  local vo = acSearchEasterEggVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(titleW * 0.7, titileH - 50)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
  end

  local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-350,140),getlocal("activity_searchEasterEgg_des"),24,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,0.5))
  desLabel:setPosition(ccp(300, titileH/2-100))
  backSprie:addChild(desLabel,5)
end

function acSearchEasterEggDialog:openInfo()
  local sd=smallDialog:new()
  local labelTab={"",getlocal("activity_searchEasterEgg_rule3"),"\n",getlocal("activity_searchEasterEgg_rule2"),"\n",getlocal("activity_searchEasterEgg_rule1")}
  local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25,nil,getlocal("activity_baseLeveling_ruleTitle"))
  sceneGame:addChild(dialogLayer,self.layerNum+1)
  dialogLayer:setPosition(ccp(0,0))

end

function acSearchEasterEggDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acSearchEasterEggVoApi:getAcCfg())
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 40,200)--120
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local CenterY = 60
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 70, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 196))--116
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(10,4))
    cell:addChild(backSprie,1)

    local canReward = acSearchEasterEggVoApi:checkIfCanRewardById(idx + 1)
    local cfg = acSearchEasterEggVoApi:getCfgById(idx+1)
    
    local firstX
    local offX=0
    local titileY = backSprie:getContentSize().height - 8
    local titleSize=24
    if G_getCurChoseLanguage()=="en" then
        titleSize=20
    elseif G_getCurChoseLanguage()=="ru" then
        titleSize=15
        offX=5
    end
    for i=1,3 do
      if cfg.egg["egg"..i] and cfg.egg["egg"..i] > 0 then

        local eggStr = getlocal("activity_searchEasterEgg_egg"..i)
        local eggLabel = GetTTFLabel(eggStr,titleSize)
        eggLabel:setAnchorPoint(ccp(0,1))
        backSprie:addChild(eggLabel)
        if i == 1 then
          nameColor= ccc3(33,191,225)
        elseif i == 2 then
           nameColor= ccc3(94,204,15)
        else
           nameColor= ccc3(255,0,0)
        end
        eggLabel:setColor(nameColor)
        if firstX ~= nil then
          local addLabel = GetTTFLabel("+",titleSize)
          addLabel:setAnchorPoint(ccp(0,1))
          addLabel:setPosition(firstX,titileY)
          backSprie:addChild(addLabel)
          firstX = firstX + addLabel:getContentSize().width
          eggLabel:setPosition(firstX,titileY)
          firstX = firstX + eggLabel:getContentSize().width
        else
          eggLabel:setPosition(ccp(10-offX,backSprie:getContentSize().height - 10))
          firstX = 10 + eggLabel:getContentSize().width-offX
        end
      end
    end
    local exchangeLabel = GetTTFLabel(getlocal("activity_searchEasterEgg_exchangeLabel"),titleSize)
    exchangeLabel:setAnchorPoint(ccp(0,1))
    exchangeLabel:setPosition(firstX+5,titileY)
    backSprie:addChild(exchangeLabel)
    
    

    local function exchangeHandler(tag,object)
      PlayEffect(audioCfg.mouseClick)
      self:exchange(tag)
    end   
    local exchangeBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",exchangeHandler,idx + 1,getlocal("code_gift"),25)
    exchangeBtn:setAnchorPoint(ccp(1,0.5))
    local exchangeMenu=CCMenu:createWithItem(exchangeBtn)
    exchangeMenu:setPosition(ccp(backSprie:getContentSize().width - 10,CenterY))
    exchangeMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(exchangeMenu)
    if canReward == true then 
      exchangeBtn:setEnabled(true)
    else
      exchangeBtn:setEnabled(false)
    end
    
    local award=FormatItem(cfg.r,true,true)
    if award ~= nil then
      for k,v in pairs(award) do
        local icon = G_getItemIcon(v,100,true,self.layerNum,nil,nil,nil,nil,nil,true)
        icon:ignoreAnchorPointForPosition(false)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(20+(k-1)*110 ,CenterY))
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

function acSearchEasterEggDialog:exchange(id)
  if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local function exchangeCallback(fn,data)
      local ret,sData=base:checkServerData(data)
      if ret==true then
        local cfg = acSearchEasterEggVoApi:getCfgById(id)
        if cfg and cfg.r then
          local award=FormatItem(cfg.r,true)
          for k,v in pairs(award) do
            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
          end
          G_showRewardTip(award,true)
          -- acSearchEasterEggVoApi:afterGetReward(id)
          self:updateNumLabels()
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
        end
      else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_searchEasterEgg_error"),30)
      end
    end
    socketHelper:searchEasterEggExchange(exchangeCallback,id)
    local cfg = acSearchEasterEggVoApi:getCfgById(id)
    if cfg.egg and type(cfg.egg) == "table" then
      for k,v in pairs(cfg.egg) do
          local eggId = tonumber(string.sub(k,-1))
          if self.eggTable and self.eggTable[eggId] then
              local egg = self.eggTable[eggId]
              egg:stopAllActions()
              --彩蛋扭一扭
              local time = 0.1
              local rotate1=CCRotateTo:create(time, 30)
              local rotate2=CCRotateTo:create(time, -30)
              local rotate3=CCRotateTo:create(time, 20)
              local rotate4=CCRotateTo:create(time, -20)
              local rotate5=CCRotateTo:create(time, 0)
              
              local delay=CCDelayTime:create(5)
              local acArr=CCArray:create()
              acArr:addObject(rotate1)
              acArr:addObject(rotate2)
              acArr:addObject(rotate3)
              acArr:addObject(rotate4)
              acArr:addObject(rotate5)
              acArr:addObject(delay)
              local seq=CCSequence:create(acArr)
              egg:runAction(seq)
          end
      end
    end
    
  end
end


function acSearchEasterEggDialog:tick()
   -- self:updateCd()
end

function acSearchEasterEggDialog:update()
  local acVo = acSearchEasterEggVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      self:updateNumLabels()
      local recordPoint = self.tv:getRecordPoint()
      self.tv:reloadData()
      self.tv:recoverToRecordPoint(recordPoint)
    end
  end
end

function acSearchEasterEggDialog:updateNumLabels()
  for k,v in pairs(self.numLabel) do
    local num = acSearchEasterEggVoApi:getEggNumByType(k)
    local numLabel = tolua.cast(v,"CCLabelTTF")
    numLabel:setString(getlocal("propInfoNum",{num}))
  end
end

function acSearchEasterEggDialog:dispose()
  for k,v in pairs(self.eggTable) do
    if v then
      v:stopAllActions()
    end
    v = nil
  end
  self.numLabel = nil
  self.eggTable = nil
  self=nil
end





