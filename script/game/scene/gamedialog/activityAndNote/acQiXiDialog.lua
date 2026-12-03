acQiXiDialog=commonDialog:new()

function acQiXiDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.titileH = nil
    return nc
end


function acQiXiDialog:initTableView()
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 95))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 10))
 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - self.titileH - 120),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,20))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(10)
end

function acQiXiDialog:doUserHandler()

  self.titileH = 300

  local titleW = G_VisibleSizeWidth - 40
  -- local titileH = 320  
  
  local topH = 90 --标题高度
  
  local titleBY = G_VisibleSizeHeight - self.titileH - topH -- 活动上下两部分分界位置


  local function cellClick(hd,fn,idx)
  end
  

  local spBg=CCSprite:createWithSpriteFrameName("qixiBg.jpg")

  local scX = (titleW * 0.4)/spBg:getContentSize().width
  local scY = (self.titileH + 10)/spBg:getContentSize().height
  spBg:setScaleY(scY)
  spBg:setScaleX(scX)

  spBg:setAnchorPoint(ccp(0,0))
  spBg:setPosition(ccp(20,titleBY-10))
  self.bgLayer:addChild(spBg)

  local sp=CCSprite:createWithSpriteFrameName("guideHelperGirl.png")--GuideCharacter.png
  sp:setScale((spBg:getContentSize().height)/sp:getContentSize().height)
  sp:setPosition(getCenterPoint(spBg))
  spBg:addChild(sp)
  
  local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",CCRect(65, 25, 1, 1),cellClick)
  backSprie:setAnchorPoint(ccp(0,0))
  backSprie:setContentSize(CCSizeMake(titleW * 0.6, self.titileH))
  backSprie:setPosition(ccp(20 + titleW * 0.4, titleBY));
  self.bgLayer:addChild(backSprie)

  local function nilFunc(hd,fn,idx)
  end

  local titleBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
  titleBg:setAnchorPoint(ccp(0.5,0.5))
  titleBg:setPosition(backSprie:getContentSize().width/2, backSprie:getContentSize().height - 35)
  backSprie:addChild(titleBg)
  titleBg:setScale(0.8)
  
  local titleLb=GetTTFLabel(getlocal("activity_qixi_desT"),28)
  titleLb:setAnchorPoint(ccp(0.5,0.5))
  titleLb:setPosition(backSprie:getContentSize().width/2, backSprie:getContentSize().height - 35)
  backSprie:addChild(titleLb)
  titleLb:setColor(G_ColorYellowPro)
  
  local vo = acQiXiVoApi:getAcVo()
  if vo then
    local timeSize=28
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        timeSize=20
    end
      self.timeLb=GetTTFLabel(getlocal("activity_qixi_CD",{G_getTimeStr(vo.et-base.serverTime)}),timeSize)
      self.timeLb:setAnchorPoint(ccp(0.5,1))
      self.timeLb:setPosition(backSprie:getContentSize().width/2, backSprie:getContentSize().height - 65)
      backSprie:addChild(self.timeLb,3)
      self.timeLb:setColor(G_ColorYellowPro)
  end


  local descStr=""
  descStr=getlocal("activity_qixi_des1")

  local desTv, desLabel = G_LabelTableView(CCSizeMake(backSprie:getContentSize().width-20, backSprie:getContentSize().height - 100 - 35),descStr,25,kCCTextAlignmentLeft)
  desTv:setAnchorPoint(ccp(0,0))
  desTv:setPosition(ccp(10, 35))
  backSprie:addChild(desTv,5)
  desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
  desTv:setMaxDisToBottomOrTop(50)


  self.totalLabel = GetTTFLabel(getlocal("activity_qixi_total",{acQiXiVoApi:getTotalMoney()}),25)
  self.totalLabel:setAnchorPoint(ccp(0.5,0))
  self.totalLabel:setPosition(backSprie:getContentSize().width/2-5,5)
  self.totalLabel:setColor(G_ColorYellowPro)
  backSprie:addChild(self.totalLabel)
  
  self.gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
  self.gemIcon:setAnchorPoint(ccp(0,0))
  self.gemIcon:setPosition(ccp(self.totalLabel:getPositionX() + self.totalLabel:getContentSize().width/2,5))
  backSprie:addChild(self.gemIcon)  
end


function acQiXiDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return acQiXiVoApi:getCfgLen()
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 40,140)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local reward = acQiXiVoApi:getRewardById(idx + 1)
    local CenterY = 70
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 136))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(10,4))
    cell:addChild(backSprie,1)

    local canReward = acQiXiVoApi:checkIfCanRewardById(idx + 1)
    local hadReward = acQiXiVoApi:checkIfHadRewardById(idx + 1)
    local needMoney = acQiXiVoApi:getNeedMoneyById(idx + 1)

    local lbSize=25
    local btnScale=0.8
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        lbSize=20
        btnScale=0.7
    end

    local conLabel = GetTTFLabelWrap(getlocal("activity_qixi_con",{needMoney}),lbSize,CCSizeMake(280,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
    conLabel:setAnchorPoint(ccp(1,0.5))
    local conLabelX = backSprie:getContentSize().width - 15 - conLabel:getContentSize().width/2
    conLabel:setPosition(ccp(backSprie:getContentSize().width-15,backSprie:getContentSize().height - 30))
    backSprie:addChild(conLabel,2)
    conLabel:setColor(G_ColorGreen)

    if hadReward == true then
      local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      rightIcon:setAnchorPoint(ccp(1,0))
      rightIcon:setPosition(ccp(backSprie:getContentSize().width-15,20))
      backSprie:addChild(rightIcon)
    else
      local function rewardHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)
        self:getReward(tag)
      end   
      local rewardBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardHandler,idx+1,getlocal("newGiftsReward"),25)
      rewardBtn:setAnchorPoint(ccp(1,0))
      local rewardMenu=CCMenu:createWithItem(rewardBtn)
      rewardMenu:setPosition(ccp(backSprie:getContentSize().width-15,20))
      rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
      backSprie:addChild(rewardMenu)
      rewardBtn:setScaleX(btnScale)
      rewardBtn:setScaleY(btnScale)
      if canReward == true then
        rewardBtn:setEnabled(true)
      else
        rewardBtn:setEnabled(false)
      end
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
        local icon
        local pic=v.pic
        local icon, iconScale = G_getItemIcon(v, 85, true, self.layerNum)
        icon:ignoreAnchorPointForPosition(false)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(10+(k-1)*90 ,CenterY))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(icon)
        icon:setTag(k)

        if tostring(v.name)~=getlocal("honor") then
          local numLabel=GetTTFLabel("x"..v.num,25)
          numLabel:setAnchorPoint(ccp(1,0))
          numLabel:setPosition(icon:getPositionX() + 80,icon:getPositionY()- 40)
          backSprie:addChild(numLabel)
        end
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

function acQiXiDialog:getReward(index)
  if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local reward = acQiXiVoApi:getRewardById(index)
    local function getRawardCallback(fn,data)
      if base:checkServerData(data)==true then
        local award=FormatItem(reward,true)
        G_showRewardTip(award,true)
        acQiXiVoApi:afterGetReward(index)
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
      end
    end
    socketHelper:getQiXiReward(index, getRawardCallback)
  end
end

function acQiXiDialog:update()
  local acVo = acQiXiVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    elseif self ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      if self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
      end
      if self.totalLabel then
        self.totalLabel:setString(getlocal("activity_qixi_total",{acQiXiVoApi:getTotalMoney()}))
      end
      if self.gemIcon then
        self.gemIcon:setPosition(ccp(self.totalLabel:getPositionX() + self.totalLabel:getContentSize().width/2,5))
      end
    end
  end
end

function acQiXiDialog:tick()
  local vo = acQiXiVoApi:getAcVo()
  if vo  and vo.et >= base.serverTime then
     self.timeLb:setString(getlocal("activity_qixi_CD",{G_getTimeStr(vo.et-base.serverTime)}))
  end
end

function acQiXiDialog:dispose()
    self.bgLayer=nil
    self.tv=nil
    self.timeLb = nil
    self.totalLabel = nil
    self.gemIcon = nil
    self.titileH = nil
    self = nil
end

