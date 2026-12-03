acBattleRoadDialog=commonDialog:new()

function acBattleRoadDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.titileH = nil
    return nc
end


function acBattleRoadDialog:initTableView()
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 95))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 10))
 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - self.titileH - 140),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,20))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acBattleRoadDialog:doUserHandler()

  if G_isIphone5()==true or G_isIphoneX() == true then
    self.titileH = 360
  else
    self.titileH = 250
  end

  local titleW = G_VisibleSizeWidth - 40
  -- local titileH = 320  
  
  local topH = 110 --标题高度
  
  local titleBY = G_VisibleSizeHeight - self.titileH - topH -- 活动上下两部分分界位置


  local function cellClick(hd,fn,idx)
  end
  
  local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",CCRect(65, 25, 1, 1),cellClick)
  backSprie:setAnchorPoint(ccp(0,0))
  backSprie:setContentSize(CCSizeMake(titleW * 0.7, self.titileH))
  backSprie:setPosition(ccp(20 + titleW * 0.3, titleBY));
  self.bgLayer:addChild(backSprie)

  -- local function nilFunc(hd,fn,idx)
  -- end

  -- local titleBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
  -- titleBg:setAnchorPoint(ccp(0.5,0.5))
  -- titleBg:setPosition(backSprie:getContentSize().width/2, backSprie:getContentSize().height - 35)
  -- backSprie:addChild(titleBg)
  -- titleBg:setScale(0.8)
  
  -- local titleLb=GetTTFLabel(getlocal("activity_battleRoad_desT"),28)
  -- titleLb:setAnchorPoint(ccp(0.5,0.5))
  -- titleLb:setPosition(backSprie:getContentSize().width/2, backSprie:getContentSize().height - 35)
  -- backSprie:addChild(titleLb)

  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),28)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setColor(G_ColorYellowPro)
  timeTime:setPosition(ccp(backSprie:getContentSize().width/2, backSprie:getContentSize().height - 20))
  backSprie:addChild(timeTime,3)
  local vo = acBattleRoadVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et)
      local timeLb=GetTTFLabel(timeStr,25)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(backSprie:getContentSize().width/2, backSprie:getContentSize().height - 60)
      backSprie:addChild(timeLb,3)
      
      -- local capInSet = CCRect(20, 20, 10, 10)
      local function cellClick(hd,fn,idx)
      end
      local dayBg=LuaCCScale9Sprite:createWithSpriteFrameName("mail_input_bg.png",CCRect(10,10,5,5),cellClick)
      dayBg:setContentSize(CCSizeMake(titleW * 0.28, 40))
      dayBg:setAnchorPoint(ccp(0,0))
      dayBg:setPosition(20,titleBY + 65)
      self.bgLayer:addChild(dayBg)

      local fontSize = 25
      if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="in" then
          fontSize = 19
      end

      local dayLabel = GetTTFLabel(getlocal("activity_battleRoad_day",{acBattleRoadVoApi:getDayCount()}),fontSize)
      dayLabel:setAnchorPoint(ccp(0.5,0.5))
      dayLabel:setPosition(getCenterPoint(dayBg))
      dayBg:addChild(dayLabel)
      dayLabel:setColor(G_ColorYellowPro)
      
      local totalBg=LuaCCScale9Sprite:createWithSpriteFrameName("mail_input_bg.png",CCRect(10,10,5,5),cellClick)
      totalBg:setContentSize(CCSizeMake(titleW * 0.28, 40))
      totalBg:setAnchorPoint(ccp(0,0))
      totalBg:setPosition(20,titleBY + 20)
      self.bgLayer:addChild(totalBg)

      local totalLabel = GetTTFLabel(getlocal("activity_battleRoad_total",{acBattleRoadVoApi:getTotalCount()}),fontSize)
      totalLabel:setAnchorPoint(ccp(0.5,0.5))
      totalLabel:setPosition(getCenterPoint(totalBg))
      totalBg:addChild(totalLabel)
      totalLabel:setColor(G_ColorYellowPro)
  end

  local sp=CCSprite:createWithSpriteFrameName("info_TankLv3.png")
  sp:setScale(0.55)
  sp:setPosition(ccp(110, G_VisibleSizeHeight - topH - self.titileH/2 + 40))
  self.bgLayer:addChild(sp)

  local fontSize = 25
  local posY = 40
  if G_getCurChoseLanguage() == "fr" or G_getCurChoseLanguage() == "de" or G_getCurChoseLanguage() == "in" then
      fontSize = 21
  end
  local descStr=""
  descStr=getlocal("activity_battleRoad_des1")
  local desTv, desLabel = G_LabelTableView(CCSizeMake(backSprie:getContentSize().width-20, backSprie:getContentSize().height - 120),descStr,fontSize,kCCTextAlignmentLeft)
  desTv:setAnchorPoint(ccp(0,0))
  desTv:setPosition(ccp(10, posY))
  backSprie:addChild(desTv,5)
  desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
  desTv:setMaxDisToBottomOrTop(50)

  fontSize = 25
  local xPos = backSprie:getContentSize().width/2
  local yPos = 20
  local des2
  if G_getCurChoseLanguage() == "fr" or G_getCurChoseLanguage() == "de" or G_getCurChoseLanguage() == "ru" or G_getCurChoseLanguage() == "en" or G_getCurChoseLanguage() == "in" or G_getCurChoseLanguage() == "ar" then
      fontSize = 19
      yPos = 10
  end
  des2 = GetTTFLabelWrap(getlocal("activity_battleRoad_des2"),fontSize,CCSizeMake(fontSize*22,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)

  --else
     -- des2 = GetTTFLabel(getlocal("activity_battleRoad_des2"),fontSize)
  --end
  des2:setAnchorPoint(ccp(0.5,0))
  des2:setPosition(xPos,yPos)
  des2:setColor(G_ColorYellowPro)
  backSprie:addChild(des2)



  
end


function acBattleRoadDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return acBattleRoadVoApi:getCfgLen()
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 40,120)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local id,num,reward = acBattleRoadVoApi:getCfgByIndex(idx + 1)
    local CenterY = 60
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 116))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(10,4))
    cell:addChild(backSprie,1)

    local canReward = acBattleRoadVoApi:canRewardById(id)
    local hadReward = acBattleRoadVoApi:hadReward(id)
    
    local conLabel = GetTTFLabel(getlocal("activity_battleRoad_con",{num}),25)
    conLabel:setAnchorPoint(ccp(0.5,0.5))
    conLabel:setPosition(ccp(backSprie:getContentSize().width/2 + 50,CenterY))
    backSprie:addChild(conLabel,2)
    conLabel:setColor(G_ColorGreen)

    if hadReward == true then
      local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      rightIcon:setAnchorPoint(ccp(1,0.5))
      rightIcon:setPosition(ccp(backSprie:getContentSize().width - 10,CenterY))
      backSprie:addChild(rightIcon)

      -- 显示已领取文字
      -- local hadLabel = GetTTFLabel(getlocal("activity_hadReward"),25)
      -- hadLabel:setAnchorPoint(ccp(1,0.5))
      -- hadLabel:setPosition(ccp(backSprie:getContentSize().width - 10,CenterY))
      -- backSprie:addChild(hadLabel)
    elseif canReward == true then
      local function rewardHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)
        self:getReward(tag)
      end   
      local rewardBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardHandler,idx+1,getlocal("newGiftsReward"),25)
      rewardBtn:setAnchorPoint(ccp(1,0.5))
      local rewardMenu=CCMenu:createWithItem(rewardBtn)
      rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 10,CenterY))
      rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
      backSprie:addChild(rewardMenu)
      rewardBtn:setScaleX(0.8)
      rewardBtn:setScaleY(0.8)
    else
      local function gotoHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)
        activityAndNoteDialog:closeAllDialog()
        mainUI:changeToWorld()
      end   
      local gotoBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoHandler,idx+1,getlocal("activity_heartOfIron_goto"),25)
      gotoBtn:setAnchorPoint(ccp(1,0.5))
      local gotoMenu=CCMenu:createWithItem(gotoBtn)
      gotoMenu:setPosition(ccp(backSprie:getContentSize().width - 10,CenterY))
      gotoMenu:setTouchPriority(-(self.layerNum-1)*20-2)
      backSprie:addChild(gotoMenu)
      gotoBtn:setScaleX(0.8)
      gotoBtn:setScaleY(0.8)
    end
 
    
    local award=FormatItem(reward,true)

    local function showInfoHandler(hd,fn,idx)
      if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        local item=award[idx]
        if item and item.name and item.pic and item.num and item.desc then
          propInfoDialog:create(sceneGame,item,self.layerNum+1)
        end
      end
    end
    
    if award ~= nil then
       for k,v in pairs(award) do
        -- local icon
        -- local pic=v.pic
        -- local iconScaleX=1
        -- local iconScaleY=1
        -- icon = LuaCCSprite:createWithSpriteFrameName(pic,showInfoHandler)
        -- if icon:getContentSize().width>100 then
        --   iconScaleX=0.78*100/150
        --   iconScaleY=0.78*100/150
        -- else
        --   iconScaleX=0.78
        --   iconScaleY=0.78
        -- end
        -- icon:setScaleX(iconScaleX)
        -- icon:setScaleY(iconScaleY)
        -- icon:ignoreAnchorPointForPosition(false)
        -- icon:setAnchorPoint(ccp(0,0.5))
        -- icon:setPosition(ccp(10+(k-1)*85 ,CenterY))
        -- icon:setIsSallow(false)
        -- icon:setTouchPriority(-(self.layerNum-1)*20-2)
        -- backSprie:addChild(icon,1)
        -- icon:setTag(k)

        -- if tostring(v.name)~=getlocal("honor") then
        --   local numLabel=GetTTFLabel("x"..v.num,25)
        --   numLabel:setAnchorPoint(ccp(1,0))
        --   numLabel:setPosition(icon:getContentSize().width-10,0)
        --   icon:addChild(numLabel,1)
        --   numLabel:setScaleX(1/iconScaleX)
        --   numLabel:setScaleY(1/iconScaleY)
        -- end
        G_addItem(backSprie,self.layerNum,ccp(10+(k-1)*85,CenterY),78,v,{anchorCcp=ccp(0,0.5),isShowNum=true,isShowTip=true})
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

function acBattleRoadDialog:getReward(index)
  if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local id,num,reward = acBattleRoadVoApi:getCfgByIndex(index)
    local function getRawardCallback(fn,data)
      if base:checkServerData(data)==true then
        local award=FormatItem(reward,true)
        for k,v in pairs(award) do
          G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
        end
        G_showRewardTip(award,true)
        acBattleRoadVoApi:afterGetReward(id)
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
      end
    end
    socketHelper:getBattleRoadReward(id, getRawardCallback)
  end
end

function acBattleRoadDialog:update()
  local acVo = acBattleRoadVoApi:getAcVo()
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
