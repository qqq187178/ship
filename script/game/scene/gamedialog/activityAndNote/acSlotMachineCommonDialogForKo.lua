acSlotMachineCommonDialogForKo=commonDialog:new()

function acSlotMachineCommonDialogForKo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.costLabel = nil
    self.rewardBtn = nil

    self.selectMul = false -- 是否勾选10倍收益
    self.mulSp = nil -- 10倍收益图标
    self.mulDesc = nil -- 10倍收益说明文字
    self.selectBtn = nil -- 10倍收益按钮

    self.backSprie = nil -- 下方的背景

    self.playIds = nil -- 播放动画最终停止的位置

    self.currentCanGetReward = nil
    self.lastMul = nil -- 抽取后后台返回的模式
    self.selectedBg = nil
    self.shipOnWay = nil-- 3条道上的船的集合（格式为{{{shipId, icon},ship2,ship3,ship4},{},{}}）
    self.shipOnWayClone=nil-- 3条道上的船的集合
    self.wayBg = nil
    self.actionIsStart = nil -- 动画是否已经开始
    self.getWay = nil -- 某条道上是否已锁定捕获的船只（0 未锁定  1 锁定 2 锁定）--锁定之后该条路上其他非捕获船只移动到目的地后不再添加新的船只
    self.moveSp = nil
    self.shipLayer = nil
    self.stopNow = nil -- 是否立即停止动画
    self.selecterX=nil -- 被捕获的船的x坐标
    self.shipyTb = nil--3条到上的船坐标
    -- print("acSlotMachineCommonDialogForKo:new()")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/slotMachineCommonForKo.plist")
    return nc
end

function acSlotMachineCommonDialogForKo:initTableView()
  local function touchDialog()
    if self.actionIsStart == true and self.playIds then
        if self.shipOnWay then
            for k,v in pairs(self.shipOnWay) do
                if v and type(v) == "table" then
                    for k2,v2 in pairs(v) do
                        local ship = tolua.cast(v2[2],"CCSprite")
                        if ship then
                          ship:stopAllActions()
                          if v2[3] == false then
                              ship:removeFromParentAndCleanup(true)
                              ship = nil
                          else
                              ship:setPosition(self.wayBg:getContentSize().width/2 - ship:getContentSize().width * 0.7 * 0.5, self.shipyTb[k])
                              self.getWay[k] = 2 -- 捕获该条路上的船
                          end
                        end  
                    end
                end
            end
        end
        self.stopNow = true
        self:tick()
    end
  end
  local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
  touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
  local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
  touchDialogBg:setContentSize(rect)
  touchDialogBg:setOpacity(0)
  touchDialogBg:setIsSallow(false) -- 点击事件透下去
  touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:addChild(touchDialogBg,1)

  local wayBgY = self.bgLayer:getContentSize().height - 325
  self.wayBg = CCSprite:createWithSpriteFrameName("slotMachineCommonBg.jpg")
  self.wayBg:setAnchorPoint(ccp(0.5,1))
  self.wayBg:setPosition(self.bgLayer:getContentSize().width/2,wayBgY)
  self.bgLayer:addChild(self.wayBg,10)
  
  self.shipyTb = {}
  local oneY = self.wayBg:getContentSize().height/3
  local jianGe = (self.wayBg:getContentSize().width + 100)/5
  for i=1,3 do
    local line = CCSprite:createWithSpriteFrameName("slotMachineCommonLine.png")
    line:setAnchorPoint(ccp(0.5,0.5))
    line:setPosition(self.wayBg:getContentSize().width/2, oneY * (i-1))
    self.wayBg:addChild(line,i)
    self.shipyTb[i] = (i - 1) * oneY + oneY/2
  end
  self.selecterX = self.wayBg:getContentSize().width/2 - 150 * 0.7 * 0.5

  self.selectedBg = CCSprite:createWithSpriteFrameName("slotMachineCommonSelected.png")
  self.selectedBg:setAnchorPoint(ccp(0.5,0.5))
  self.selectedBg:setPosition(getCenterPoint(self.wayBg))
  self.wayBg:addChild(self.selectedBg,4)
  self:selectedBgRunAction()

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.wayBg:getContentSize().width,self.wayBg:getContentSize().height),nil)
  self.wayBg:addChild(self.tv,5)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(0,0))
  self.tv:setMaxDisToBottomOrTop(20)
end

function acSlotMachineCommonDialogForKo:selectedBgRunAction()
  if self.selectedBg then
    self.selectedBg:stopAllActions()
    local scaleTo = CCScaleTo:create(0.5,1.2,1)
    local scaleBack = CCScaleTo:create(0.5,1,1)
    local seq1 = CCSequence:createWithTwoActions(scaleTo,scaleBack)
    self.selectedBg:runAction(CCRepeatForever:create(seq1))
  end
end

function acSlotMachineCommonDialogForKo:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.wayBg:getContentSize().width,self.wayBg:getContentSize().height)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()   
    
    self.shipLayer = CCLayer:create()
    self.shipLayer:setContentSize(CCSizeMake(self.wayBg:getContentSize().width,self.wayBg:getContentSize().height))
    self.shipLayer:setPosition(ccp(0,0))
    cell:addChild(self.shipLayer)

    local moveSpY = self.wayBg:getContentSize().height/2
    self.moveSp = CCSprite:createWithSpriteFrameName("slotMachineCommonMove.png")
    self.moveSp:setAnchorPoint(ccp(1,0.5))
    self.moveSp:setPosition(-80, moveSpY)
    cell:addChild(self.moveSp)
    self:resetActionForMoveSp(true)

    self:startAnimation()
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

--isStop true 停止动画  false 开始动画
function acSlotMachineCommonDialogForKo:resetActionForMoveSp(isStop)
    if self.moveSp then
      if isStop == true then
          self.moveSp:stopAllActions()
          self.moveSp:setVisible(false)
      else
          local moveSpY = self.wayBg:getContentSize().height/2
          self.moveSp:setVisible(true)
          local moveTo = CCMoveTo:create(3,CCPointMake(self.wayBg:getContentSize().width + 80, moveSpY))
          local moveBack = CCMoveTo:create(3,CCPointMake(-80, moveSpY))
          local function setRotation()
              self.moveSp:setRotation(180)
          end
          local function setRotationBack()
              self.moveSp:setRotation(0)
          end
          local setRotationFun=CCCallFunc:create(setRotation)
          local setRotationBackFun=CCCallFunc:create(setRotationBack)
          local acArr = CCArray:create()
          acArr:addObject(moveTo)
          acArr:addObject(setRotationFun)
          acArr:addObject(moveBack)
          acArr:addObject(setRotationBackFun)
          local seq = CCSequence:create(acArr)
          self.moveSp:runAction(CCRepeatForever:create(seq))
      end
    end
end

function acSlotMachineCommonDialogForKo:startAnimation()
  --每次开始动画前都要清理下面的数据
  self:clearShipOnWay()
  self.shipOnWay = {}
  self.shipOnWayClone={}
  self.actionIsStart = true
  self.getWay = {}

  
  local jianGe = (self.wayBg:getContentSize().width + 100)/3
  for i=1,3 do
    self.shipOnWay[i] = {}
    self.shipOnWayClone[i]={}
    self.getWay[i] = 0
    local moveSpeed = 0.001 * math.ceil(2+(deviceHelper:getRandom()/100)*4) -- 移动1需要的时间
    local startX
    for i2=1,3 do
      startX = -100 + jianGe * (3 - i2)
      self:addShipForWay(i,self.shipyTb[i], startX, moveSpeed,self.shipLayer)
    end
  end
end
--为某道上添加新船
function acSlotMachineCommonDialogForKo:addShipForWay(way, shipY, startX, moveSpeed,theParent)
  local endX = self.wayBg:getContentSize().width

  local selectShipId = 1
  local num = SizeOfTable(self.shipOnWay[way])
  local lastId = 0
  if self.shipOnWay[way][num] then
    lastId = self.shipOnWay[way][num][1]
  end

  --一共4艘船，轮流出现
  if lastId < 4 then
    selectShipId = lastId + 1
  else
    selectShipId = 1
  end
  
  local scale = 0.7
  local ship
  if self.shipOnWayClone[way] and  SizeOfTable(self.shipOnWayClone[way]) > 0 and self.shipOnWayClone[way][1] and self.shipOnWayClone[way][1][1] == selectShipId then
    ship = tolua.cast(self.shipOnWayClone[way][1][2],"CCSprite")
    table.remove(self.shipOnWayClone[way],1)
  else
    local pic = acSlotMachineCommonVoApi:getPicById(selectShipId)
    ship = CCSprite:createWithSpriteFrameName(pic)
    ship:setScale(scale)
    ship:setAnchorPoint(ccp(0,0.5))
    theParent:addChild(ship)
  end
  ship:setPosition(startX, shipY)
  
  
  local get = false -- 这条船是否被捕获
  if self.playIds and self.playIds[way] then
      if tonumber(self.playIds[way]) == selectShipId then
          endX = self.selecterX
          get = true
          self.getWay[way] = 1-- 锁定该条路上待捕获的船
      end
  end
  table.insert(self.shipOnWay[way],{selectShipId,ship,get})

  local moveTime = moveSpeed * (endX - startX)
  local moveTo = CCMoveTo:create(moveTime,CCPointMake(endX,shipY))
  local function next()
    for k,v in pairs(self.shipOnWay[way]) do
      if v and v[2] == ship then
          ship:stopAllActions()
          if v[3] == false then
            --将需要移出屏幕的船存到另外的table中
            ship:setPosition(-150,shipY)
          else
            self.getWay[way] = 2 -- 捕获该条路上的船
          end
          table.insert(self.shipOnWayClone[way],table.remove(self.shipOnWay[way],k))
      end
    end

    if self.getWay[way] == 0 and get == false then -- 只有当前道上没有船只被捕获才会走
      self:addShipForWay(way, shipY, -100,moveSpeed,theParent)
    end
  end
  local ccfun = CCCallFuncN:create(next)
  local seq = CCSequence:createWithTwoActions(moveTo,ccfun)
  ship:runAction(seq)
end


function acSlotMachineCommonDialogForKo:clearShipOnWay()
  local num = 0
  if self.shipOnWay then
    for k,v in pairs(self.shipOnWay) do
        if v and type(v) == "table" then
            for k2,v2 in pairs(v) do
                local ship = tolua.cast(v2[2],"CCSprite")
                if ship then
                  ship:stopAllActions()
                  ship:removeFromParentAndCleanup(true)
                  ship = nil
                  num = num + 1
                end  
            end
        end
    end
    self.shipOnWay = nil
  end

  if self.shipOnWayClone then
      for k3,v3 in pairs(self.shipOnWayClone) do
        if v3 and type(v3) == "table" then
           for k4,v4 in pairs(v3) do
              local ship = tolua.cast(v4[2],"CCSprite")
              if ship then
                  ship:stopAllActions()
                  ship:removeFromParentAndCleanup(true)
                  ship = nil
                  num = num + 1
              end  
           end
        end
    end
    self.shipOnWayClone = nil
  end
  print("clearShipOnWay: ", num)
end

function acSlotMachineCommonDialogForKo:tick()
    if self.actionIsStart == true then
        if self.stopNow == true then
            for k,v in pairs(self.getWay) do
                if v ~= 2 then -- 哪条路上的船未被捕获就直接显示捕获船只
                    local selectShipId = self.playIds[k]
                    local scale = 0.7
                    local ship
                    if self.shipOnWayClone[k] and  SizeOfTable(self.shipOnWayClone[k]) > 0 and self.shipOnWayClone[k][1] and self.shipOnWayClone[k][1][1] == selectShipId then
                      ship = tolua.cast(self.shipOnWayClone[k][1][2],"CCSprite")
                    end
                    if ship == nil then
                      local pic = acSlotMachineCommonVoApi:getPicById(selectShipId)
                      ship = CCSprite:createWithSpriteFrameName(pic)
                      ship:setScale(scale)
                      ship:setAnchorPoint(ccp(0,0.5))
                      self.shipLayer:addChild(ship)

                      self.getWay[k] = 2 --标识本条路已捕获
                      table.insert(self.shipOnWayClone[k], {selectShipId, ship}) -- 加到table中是为了重新捕获时移除
                    end
                    ship:setPosition(self.selecterX, self.shipyTb[k])

                end
            end
        else
          for k,v in pairs(self.getWay) do
              if v ~= 2 then -- 只要有一条路上的船未被捕获就不弹出奖励面板
                  do
                    return
                  end
              end
          end
        end
        local function showReward()
            self:resetActionForMoveSp(true)
            if self.playIds then
              local getTable= self:resetData(self.playIds)
              self:aftetGetReward(getTable)
              acSlotMachineCommonVoApi:afterGameOver()
            end
        end
        local fun = CCCallFuncN:create(showReward)

        local function selectedBgRun()
          self.playIds = nil
          self:selectedBgRunAction()
        end
        local fun2 = CCCallFuncN:create(selectedBgRun)
        local fadeTo = CCFadeTo:create(0.2, 120)
        local fadeBack = CCFadeTo:create(0.2, 225)
        local delayTime = CCDelayTime:create(0.18)
        local acArr = CCArray:create()
        acArr:addObject(fadeTo)
        acArr:addObject(fadeBack)
        acArr:addObject(fadeTo)
        acArr:addObject(fadeBack)
        acArr:addObject(fun)
        acArr:addObject(delayTime)
        acArr:addObject(fun2)
        local seq = CCSequence:create(acArr)
        self.selectedBg:runAction(CCRepeatForever:create(seq))

        self.actionIsStart = false -- 动画播放完成
        self.stopNow = nil
    end
end

-- 抽取奖励
function acSlotMachineCommonDialogForKo:getReward()
  local free = nil
  local num = nil
  local cost = nil
  if acSlotMachineCommonVoApi:checkIfFreeGame() == true then
    free = 0
    num = 1
    cost = 0
  else
    free = 1
    if self.selectMul == true then
      num = acSlotMachineCommonVoApi:getCfgMul()
      cost = acSlotMachineCommonVoApi:getMulCost()
    else
      num = 1
      cost = acSlotMachineCommonVoApi:getCfgCost()
    end
  end
  
  local function touchBuy()
    if free ~= nil and num ~= nil then
      local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
          -- 这里数据包了slotMachine和show两层，是为了防止每次后台返回数据，前台自动通过
          --base:formatPlayerData(data)这个方法同步数据时有不同数据用了同一个标识的情况
            if sData.data ~= nil and sData.data.slotMachineCommon ~= nil and sData.data.slotMachineCommon.show ~= nil and sData.data.slotMachineCommon.free ~= nil and sData.data.slotMachineCommon.num ~= nil then
              self.playIds = sData.data.slotMachineCommon.show
              acSlotMachineCommonVoApi:updateLastResult(self.playIds)
              self:addRewardAndCostMoney(sData.data.slotMachineCommon.free,sData.data.slotMachineCommon.num)
            end
        end
      end
      if self.actionIsStart ~= true then
          self:startAnimation()
      end
      self:resetActionForMoveSp(false)
      socketHelper:getSlotMachineCommonReward(free,num,getRawardCallback)
    end
  end

  local function buyGems()
      if G_checkClickEnable()==false then
          do
              return
          end
      end
      vipVoApi:showRechargeDialog(self.layerNum+1)
  end

  if playerVo.gems<tonumber(cost) then
      local num=tonumber(cost)-playerVo.gems
      local smallD=smallDialog:new()
      smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(cost),playerVo.gems,num}),nil,self.layerNum+1)
  elseif tonumber(cost) > 0 then
      local smallD=smallDialog:new()
      smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_slotMachine_getTipForKo",{tonumber(cost)}),nil,self.layerNum+1)
  elseif tonumber(cost) == 0 then
      touchBuy()
  end

end

-- 后台返回结果之后马上扣除金币并且给予奖励
function acSlotMachineCommonDialogForKo:addRewardAndCostMoney(free,num)

  local aNum = 10 -- 是否加倍模式
  local aCost = 1 -- 花费的金币

  if free == 0 then -- 免费的
    aNum = 1
    aCost = 0
  else
    if  num > 1 then
      aNum = acSlotMachineCommonVoApi:getCfgMul()
      aCost = acSlotMachineCommonVoApi:getMulCost()
    else
      aNum = 1
      aCost = acSlotMachineCommonVoApi:getCfgCost()
    end
  end
  self.lastMul = aNum

  if self.playIds == nil then
    do
      return
    end
  end
  
  local getTable= self:resetData(self.playIds)

  local playerGem=playerVoApi:getGems()
  playerGem=playerGem - aCost
  playerVoApi:setGems(playerGem)

  self.currentCanGetReward = {o={}}

  -- 遍历得到所有可获得的奖励并整合
  for k,v in pairs(getTable) do
    if v ~= nil and v > 0 then
      local cfg = acSlotMachineCommonVoApi:getCfgConversionTableByIdAndNum(tonumber(k),tonumber(v))

      if cfg ~= nil then
        for k4,v4 in pairs(cfg.reward.o[1]) do
          local tb = {}
          tb[tostring(k4)] = tonumber(v4)
          table.insert(self.currentCanGetReward.o,tb)
        end
      end

    end
  end

  if aNum > 1 then
     for k2,v2 in pairs(self.currentCanGetReward.o) do
      for k3,v3 in pairs(v2) do
        if k3 ~= "index" then
          self.currentCanGetReward.o[k2][k3] = v3 * aNum
        end
      end
    end
  end
end
-- 根据后台返回的结果{2，3，3}得到个数累加的格式
function acSlotMachineCommonDialogForKo:resetData(data)
  local getTable = {}
  for k,v in pairs(data) do
    if getTable[tonumber(v)] == nil then
      getTable[tonumber(v)] = 1
    else
      getTable[tonumber(v)] = getTable[tonumber(v)] + 1
    end
  end
  return getTable
end

-- 处理后台得到返回抽取结构后前台的处理
function acSlotMachineCommonDialogForKo:aftetGetReward(getTable)
  -- 遍历得到所有可获得的奖励并整合
  for k,v in pairs(getTable) do
    if v ~= nil and v > 0 then
      local cfg = acSlotMachineCommonVoApi:getCfgConversionTableByIdAndNum(tonumber(k),tonumber(v))
      if cfg ~= nil then
        -- 根据最终获得奖励的特效处理
        if tonumber(v) == 3 then
          local tank, tankNum = acSlotMachineCommonVoApi:getTankCfgAndNumByCfg(cfg.reward.o[1])
          -- self:playParticles()
          local message={key="activity_slotMachine_noteMsgForKo",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal(tank.name),tankNum * self.lastMul}}
          chatVoApi:sendSystemMessage(message)
        elseif tonumber(v) == 2 then

        end

      end

    end
  end

  local reward = FormatItem(self.currentCanGetReward, true)
  G_showRewardTip(reward,true)
end

function acSlotMachineCommonDialogForKo:doUserHandler()
  self:resetPanelLineBgForActivity(1,G_VisibleSizeHeight - 325)
  local function touch(tag,object)
    if G_checkClickEnable()==false then
        do
            return
        end
    else
        base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
    end

    PlayEffect(audioCfg.mouseClick)
    if tag == 1 then
      self:openInfo()
    elseif tag == 2 then
      if self.playIds == nil then
        self:getReward()
      end
    elseif tag == 3 then
      local exchangeDialog= acSlotMachineExchangeCommonDialog:new()
      local infoBg = exchangeDialog:init(self.layerNum+1)
    elseif tag == 5 then
      if self.selectMul == true then
         self.selectMul = false
         self.mulSp:setVisible(false)
      else
          self.selectMul = true
          self.mulSp:setVisible(true)
      end
      self:updateBySelectMul()
    end
  end
  
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local titleBg = CCSprite:create("boatImage/mainUi/activity/activeTitleBg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  titleBg:setAnchorPoint(ccp(0.5,1))
  titleBg:setPosition(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 90)
  self.bgLayer:addChild(titleBg)
  local titileH = titleBg:getContentSize().height
  local titileW = G_VisibleSizeWidth - 20

  local titleIcon = CCSprite:createWithSpriteFrameName("slotMachineCommonTitle.jpg")
  titleIcon:setAnchorPoint(ccp(0,0.5))
  titleBg:addChild(titleIcon)
  titleIcon:setPosition(0,titleBg:getContentSize().height/2)

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),24)
  acLabel:setAnchorPoint(ccp(0.5,1))
  acLabel:setPosition(ccp(titileW * 0.7, titileH -10))
  acLabel:setColor(G_ColorYellowPro)
 titleBg:addChild(acLabel)

  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,1,nil,0)
  menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(titileW - 50, titileH - 20))
  titleBg:addChild(menuDesc,1)
 
  local acVo = acSlotMachineCommonVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,24)
  messageLabel:setAnchorPoint(ccp(0.5,1))
  messageLabel:setPosition(titileW * 0.7, titileH - 50)
  messageLabel:setColor(G_ColorYellow)
  titleBg:addChild(messageLabel)

  local descStr 
  local version = acSlotMachineCommonVoApi:getCfgVersion()
  if version then
    if version==8 then
      descStr=getlocal("activity_slotMachine_desc")
    else
      descStr=getlocal("activity_slotMachine2_descForKo")
    end
  end
  local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-350,140),descStr,24,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,0.5))
  desLabel:setPosition(ccp(300, titileH/2-100))
  titleBg:addChild(desLabel,5)

  -- 10倍模式显示
  local mulX = 100
  local mulY = 180

  -- local bgSp=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",touch2)
  local bgSp = GetButtonItem("LegionCheckBtnUn.png","LegionCheckBtnUn.png","LegionCheckBtnUn.png",touch,5,nil)
  bgSp:setAnchorPoint(ccp(0,0.5))
  self.selectBtn=CCMenu:createWithItem(bgSp)
  self.selectBtn:setTouchPriority(-(self.layerNum-1)*20-4)
  self.selectBtn:setPosition(mulX-80,mulY)
  self.bgLayer:addChild(self.selectBtn)


  -- 选中状态
  self.mulSp=CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")
  self.mulSp:setAnchorPoint(ccp(0,0.5))
  self.mulSp:setPosition(mulX-80,mulY)
  self.bgLayer:addChild(self.mulSp)
  
  mulX = mulX + bgSp:getContentSize().width + 10
  self.mulDesc=GetTTFLabelWrap(getlocal("activity_slotMachine_selectLb",{acSlotMachineCommonVoApi:getCfgMul()}),25,CCSizeMake(G_VisibleSizeWidth - mulX-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  self.mulDesc:setAnchorPoint(ccp(0,0.5))
  self.mulDesc:setPosition(mulX-80,mulY)
  self.bgLayer:addChild(self.mulDesc)
  
  local costX = 200
  local costY = 110
  self.costLabel = GetTTFLabel(tostring(0), 30)
  self.costLabel:setAnchorPoint(ccp(1,0))
  self.costLabel:setPosition(ccp(costX, costY))
  self.costLabel:setColor(G_ColorYellowPro)
  self.bgLayer:addChild(self.costLabel)
  self:updateBySelectMul()

  gemIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
  gemIcon:setAnchorPoint(ccp(0,0))
  gemIcon:setPosition(ccp(costX, costY))
  self.bgLayer:addChild(gemIcon)
  
  self.rewardBtn=GetButtonItem("BtnRecharge.png","BtnRecharge.png","BtnRecharge.png",touch,2,getlocal("activity_slotMachine_btnfreeForKo"),28,11)
  self.rewardBtn:setAnchorPoint(ccp(0.5, 0))
  local menuAward=CCMenu:createWithItem(self.rewardBtn)
  menuAward:setPosition(ccp(costX,30))
  menuAward:setTouchPriority(-(self.layerNum-1)*20-4)
  self:updateRewardBtn()
  self.bgLayer:addChild(menuAward) 

  local tableX = self.bgLayer:getContentSize().width - 100
  --兑奖表图标
  local tableItem=GetButtonItem("SlotInfor.png","SlotInfor.png","SlotInfor.png",touch,3,nil,0)
  tableItem:setAnchorPoint(ccp(0.5,0))
  local tableBtn=CCMenu:createWithItem(tableItem)
  tableBtn:setTouchPriority(-(self.layerNum-1)*20-5)
  tableBtn:setPosition(ccp(tableX-30, 30))
  self.bgLayer:addChild(tableBtn)
  --兑奖表TTF
  local tableLb = GetTTFLabelWrap(getlocal("activity_slotMachine_tableLb"), 27,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
  tableLb:setAnchorPoint(ccp(0.5,0))
  tableLb:setColor(G_ColorYellowPro)
  tableLb:setPosition(ccp(tableX-30, 30 + tableItem:getContentSize().height))
  self.bgLayer:addChild(tableLb)
end

-- 选择或取消收益倍数后相关ui刷新
function acSlotMachineCommonDialogForKo:updateBySelectMul()
  if self.costLabel ~= nil then
    local cost = 99999
    if acSlotMachineCommonVoApi:checkIfFreeGame() == true then
      cost = 0
    else
      if self.selectMul == true then
        cost = acSlotMachineCommonVoApi:getMulCost()
      else
        cost = acSlotMachineCommonVoApi:getCfgCost()
      end
    end  
    self.costLabel:setString(tostring(cost))
  end
end

-- 刷新领奖按钮
function acSlotMachineCommonDialogForKo:updateRewardBtn()
  if self.rewardBtn ~= nil then
    local txt = nil
    if acSlotMachineCommonVoApi:checkIfFreeGame() == true then
      txt = getlocal("activity_slotMachine_btnfreeForKo")
      self.selectBtn:setVisible(false)
      self.mulSp:setVisible(false)
      self.mulDesc:setVisible(false)
    else
      txt = getlocal("activity_slotMachine_btnForKo")
      self.selectBtn:setVisible(true)
      if self.selectMul == true then
         self.mulSp:setVisible(true)
      else
          self.mulSp:setVisible(false)
      end
      self.mulDesc:setVisible(true)
    end  
    tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(txt)
  end
end

function acSlotMachineCommonDialogForKo:openInfo()
  local td=smallDialog:new()
  local tabStr = {"\n",getlocal("activity_slotMachineCommon_rule4ForKo",{acSlotMachineCommonVoApi:getCfgMul(),acSlotMachineCommonVoApi:getCfgMulCost(),acSlotMachineCommonVoApi:getCfgMul()}),"\n",getlocal("activity_slotMachineCommon_rule3ForKo"),"\n",getlocal("activity_slotMachineCommon_rule2ForKo"),"\n", getlocal("activity_slotMachineCommon_rule1ForKo",{acSlotMachineCommonVoApi:getCfgFree()}),"\n"}
  local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,nil)
  sceneGame:addChild(dialog,self.layerNum+1)
end

function acSlotMachineCommonDialogForKo:update()
  local acVo = acSlotMachineCommonVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      self:updateBySelectMul()
      self:updateRewardBtn()
    end
  end
end

function acSlotMachineCommonDialogForKo:dispose()
  -- print("acSlotMachineCommonDialogForKo:dispose()")
  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/activity/slotMachineCommonForKo.plist")
  CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/slotMachineCommonForKo.plist")
  self:clearShipOnWay()
  self.costLabel = nil
  self.rewardBtn = nil

  self.selectMul = nil
  self.mulSp = nil
  self.mulDesc = nil
  self.selectBtn = nil

  self.backSprie = nil -- 下方的背景

  self.currentCanGetReward = nil
  self.lastMul = nil
  self.selectedBg = nil
  self.wayBg = nil
  self.actionIsStart = nil -- 动画是否已经开始
  self.getWay = nil -- 已经捕获的道的集合（0 未捕获  1锁定  2 捕获）
  self.moveSp:stopAllActions()
  self.moveSp = nil
  self.shipLayer = nil
  self=nil
end






