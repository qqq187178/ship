acSlotMachineCommonDialog=commonDialog:new()

function acSlotMachineCommonDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.costLabel = nil
    self.rewardBtn = nil

    self.selectMul = false -- 是否勾选10倍收益
    self.mulSp = nil -- 10倍收益图标
    self.mulDesc = nil -- 10倍收益说明文字
    self.selectBtn = nil -- 10倍收益按钮

    self.bar = nil -- 右侧把手
    self.bgLayer = nil -- 下方的背景
    
    self.turnSingleAreaH = 90 -- 转动区域每个图标占的高度
    self.turnNum = 5 -- 转动区域个数

    self.particleS = nil -- 粒子效果
    self.addParticlesTs = nil -- 添加粒子效果的时间
    self.playIds = nil -- 播放动画最终停止的位置

    self.state = 0 -- 0 正常 1 点击抽取 2 后台返回结果 3 动画播放结束

    self.spTb1={}
    self.spTb2={}
    self.spTb3={}
    self.selectPositionY=0
    self.spTb1Speed=nil
    self.spTb2Speed=nil
    self.spTb3Speed=nil
    self.moveDis=0
    self.isStop1=nil
    self.isStop2=nil
    self.isStop3=nil
    self.moveDisNum=200

    self.desTv = nil -- 面板上的说明信息
    self.metalSpTable = {} -- 边框动画效果
    self.touchDialogBg = nil

    self.currentCanGetReward = nil
    self.lastMul = nil -- 抽取后后台返回的模式

    return nc
end

function acSlotMachineCommonDialog:initTableView()
  local tbP = {}
  tbP[5]=30+self.turnSingleAreaH
  tbP[4]=tbP[5]+self.turnSingleAreaH
  tbP[3]=tbP[4]+self.turnSingleAreaH
  tbP[2]=tbP[3]+self.turnSingleAreaH
  tbP[1]=tbP[2]+self.turnSingleAreaH
  self.tbP=tbP
  self.selectPositionY=tbP[3]

  if self.panelLineBg then
    self.panelLineBg:setVisible(false)
  end

  local function touchDialog()
      if self.state == 2 then
        PlayEffect(audioCfg.mouseClick)
        self.state = 3
        -- 暂停动画
        -- self:close()
      end
  end
  self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
  self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
  local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
  self.touchDialogBg:setContentSize(rect)
  self.touchDialogBg:setOpacity(0)
  self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
  self.touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:addChild(self.touchDialogBg,1)

  G_addSp_noPlist(self.bgLayer, "public/acSlotMachine_bkg.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1)})

  local descStr=getlocal("activity_slotMachine2_desc")
  local version = acSlotMachineCommonVoApi:getCfgVersion()
  if version and version==8 then
      descStr=getlocal("activity_slotMachine_desc")
  end
  local descLb=GetTTFLabelWrap(descStr,22,CCSizeMake(600,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  descLb:setPosition(ccp(20,G_SH-220))
  descLb:setAnchorPoint(ccp(0,0))
  self.bgLayer:addChild(descLb)

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  
  local tvBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5,G_SH-560), "acSlotMachine_bkg.png", {anchorCcp=ccp(0.5,0.5)})
  local mix=G_getW(tvBkg)*0.5
  local miy=G_getH(tvBkg)-40
  local mixTb={mix-125, mix, mix+125}
  local mixTb2={mix-176, mix-56, mix+70, mix+190}
  for i=1,3 do
      G_addSp(tvBkg, ccp(mixTb[i],miy), "acSlotMachine_mask1.png", {anchorCcp=ccp(0.5,1), childNum=1})
  end
  self.lightTb={}
  for i=1,4 do
      self.lightTb[i]=G_addSp(tvBkg, ccp(mixTb2[i],miy-150), "acSlotMachine_lightEff1.png", {scale=1, anchorCcp=ccp(0.5,1), childNum=30})
      self.lightTb[i]:setVisible(false)
  end

  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBkg:getContentSize().width,280),nil)
  tvBkg:addChild(self.tv,2)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(30,200))
  
  for i=1,3 do
      G_addSp(tvBkg, ccp(mixTb[i],miy), "acSlotMachine_mask2.png", {anchorCcp=ccp(0.5,1), childNum=10})
  end

  local function startFun()
      self:getReward()
  end
  local btnItem,barMenu=G_addBtn(self.bgLayer, self.layerNum, ccp(G_getPx(tvBkg)+mix-20,G_getPy(tvBkg)), "", "acSlotMachine_eff1.png", "acSlotMachine_eff1.png", startFun, {touchNum=5, anchorCcp=ccp(0,0)})
  self.bar=barMenu

  local tableX = G_SW - 180
  local function rewardFun()
    local exchangeDialog= acSlotMachineExchangeCommonDialog:new()
    local infoBg = exchangeDialog:init(self.layerNum+1)
  end
--兑奖表图标
  local tableItem=GetButtonItem("acSlotMachine_btn1.png","acSlotMachine_btn1.png","acSlotMachine_btn1.png",rewardFun,3,nil,0)
  tableItem:setAnchorPoint(ccp(0.5,0))
  local tableBtn=CCMenu:createWithItem(tableItem)
  tableBtn:setTouchPriority(-(self.layerNum-1)*20-5)
  tableBtn:setPosition(ccp(tableX, 55))
  self.bgLayer:addChild(tableBtn)
--兑奖表TTF
  local tableLb = GetTTFLabelWrap(getlocal("activity_slotMachine_tableLb"), 22,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
  tableLb:setAnchorPoint(ccp(0.5,1))
  tableLb:setColor(G_ColorYellowPro)
  tableLb:setPosition(ccp(tableX, 60))
  self.bgLayer:addChild(tableLb)

  local ssx=G_VisibleSizeWidth-80
  local ssy=80
  local lbTb={self.btnLab1,self.btnLab11}
  G_addHistoryBtn2(3,self.bgLayer,self.layerNum,ssx,ssy,lbTb,"acSlotMachine_btn2.png")

  local costX = 250
  local costY = 110
  self.costLabel = GetTTFLabel(tostring(0), 30)
  self.costLabel:setAnchorPoint(ccp(1,0))
  self.costLabel:setPosition(ccp(costX, costY))
  self.costLabel:setColor(G_ColorYellowPro)
  tvBkg:addChild(self.costLabel)

  local gemIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
  gemIcon:setAnchorPoint(ccp(0,0))
  gemIcon:setPosition(ccp(costX, costY))
  tvBkg:addChild(gemIcon)
  
  self.shBtn1=G_getShenHe_btn1(3,self.btnLab1,self.btnLab11,0,startFun)
  self.shBtn1.btn:setAnchorPoint(ccp(0.5,0))
  self.menuDesc1=CCMenu:createWithItem(self.shBtn1.btn)
  self.menuDesc1:setTouchPriority(-(self.layerNum-1)*20-4)
  self.menuDesc1:setPosition(ccp(mix,30))
  tvBkg:addChild(self.menuDesc1,1)

  self.rewardBtn=GetButtonItem("acSlotMachine_btn.png","acSlotMachine_btn.png","acSlotMachine_btn.png",startFun,2,getlocal("activity_slotMachine_free"),22,11)
  self.rewardBtn:setAnchorPoint(ccp(0.5, 0))
  local menuAward=CCMenu:createWithItem(self.rewardBtn)
  menuAward:setPosition(ccp(mix, 10))
  menuAward:setTouchPriority(-(self.layerNum-1)*20-4)
  tvBkg:addChild(menuAward,1) 

  self:updateBySelectMul()
  self:updateRewardBtn()
end

function acSlotMachineCommonDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(380,self.turnSingleAreaH * self.turnNum)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local pic = nil
    local picX = nil
    local totalH = self.turnSingleAreaH * self.turnNum
    local picY = totalH - self.turnSingleAreaH * 3 + 20

    for i=1,3 do
        local startId = acSlotMachineCommonVoApi:getLastResultByLine(i)
        if startId == 1 then
          startId = 5
        else
          startId = startId - 1
        end

        for id=1,self.turnNum do
          picY = self.tbP[id]--fuwei()中tbP中的坐标值直接打印这里的picY就可以获得了
          if startId == self.turnNum then
            pic = acSlotMachineCommonVoApi:getPicById(1)
          else
            pic = acSlotMachineCommonVoApi:getPicById(startId)
          end
          local icon = CCSprite:createWithSpriteFrameName(pic)
          icon:setScale(0.8)
          picX = 35 + (i-1) * 125
          icon:setAnchorPoint(ccp(0,0))
          icon:setPosition(ccp(picX, picY))
          cell:addChild(icon)
          -- if id==3 then
          --   self.selectPositionY=icon:getPositionY()
          -- end
          
          self["spTb"..i][startId]={}
          self["spTb"..i][startId].id=startId
          self["spTb"..i][startId].sp=icon
          
          -- local numLabel=GetTTFLabel(id.."-"..startId,66)
          -- numLabel:setAnchorPoint(ccp(1,0))
          -- numLabel:setPosition(icon:getContentSize().width-20,10)
          -- icon:addChild(numLabel,1)

          startId = startId + 1
          if startId > self.turnNum then
            startId = 1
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

function acSlotMachineCommonDialog:iconFlicker(icon)
  if newGuidMgr:isNewGuiding() then
    do return end
  end
  -- local m_iconScaleX,m_iconScaleY=1.65,0.95
  local m_iconScaleX,m_iconScaleY=1.2,1.2
  local pzFrameName="RotatingEffect1.png"
  local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
  local pzArr=CCArray:create()
  for kk=1,20 do
      local nameStr="RotatingEffect"..kk..".png"
      local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
      pzArr:addObject(frame)
  end
  local animation=CCAnimation:createWithSpriteFrames(pzArr)
  animation:setDelayPerUnit(0.1)
  local animate=CCAnimate:create(animation)
  metalSp:setAnchorPoint(ccp(0.5,0.5))
  if m_iconScaleX~=nil then
    metalSp:setScaleX(m_iconScaleX)
  end
  if m_iconScaleY~=nil then
    metalSp:setScaleY(m_iconScaleY)
  end
  metalSp:setPosition(getCenterPoint(icon))
  icon:addChild(metalSp)
  local repeatForever=CCRepeatForever:create(animate)
  metalSp:runAction(repeatForever)
  table.insert(self.metalSpTable,metalSp)
end

-- 删除所有的边框效果
function acSlotMachineCommonDialog:resetMetalSps()
  for k,v in pairs(self.metalSpTable) do
    if v ~= nil then
      v:stopAllActions()
      v:removeFromParentAndCleanup(true)
    end
  end
  self.metalSpTable = {}
end

function acSlotMachineCommonDialog:moveSp(tb)
  self.moveDis=self.moveDis+1
  for i=1,3 do
    if self.moveDis>self.moveDisNum and self["isStop"..i]==false then
      if self.moveDis%50==0 then
            self["spTb"..i.."Speed"]=self["spTb"..i.."Speed"]-1        
        if self["spTb"..i.."Speed"]<=1 then
            self["spTb"..i.."Speed"]=1
        end
      end
    end
  end
  
  
  for i=1,4 do
      local isx=self.moveDis%14
      if isx==0 then
        isx=14
      end
      
      self.lightTb[i]:setVisible(true)
      self.lightTb[i]:initWithSpriteFrameName("acSlotMachine_lightEff"..(isx)..".png")
  end

  if self["spTb1Speed"]==0 then
      self.lightTb[1]:setVisible(false)
  end
  if self["spTb3Speed"]==0 then
      self.lightTb[4]:setVisible(false)
  end
  if self["spTb2Speed"]==0 then
      if self["spTb1Speed"]==0 then
          self.lightTb[2]:setVisible(false)
      elseif self["spTb3Speed"]==0 then
          self.lightTb[3]:setVisible(false)
      end
  end
  

  for i=1,3 do
    for k,v in pairs(self["spTb"..i]) do
        v.sp:setPosition(ccp(v.sp:getPositionX(),v.sp:getPositionY()-self["spTb"..i.."Speed"]))
        if v.sp:getPositionY()<=-self.turnSingleAreaH then -- 位置到最下面隐藏的位置后，需要把位置调到最上面
          local key = k+1
          if key==6 then
            key=1
          end
          v.sp:setPosition(ccp(v.sp:getPositionX(),self["spTb"..i][key].sp:getPositionY()+self.turnSingleAreaH))

          -- v.sp:setPosition(ccp(v.sp:getPositionX(),v.sp:getPositionY() + self.turnSingleAreaH * (self.turnNum - 1)))
        end
        if self.moveDis>self.moveDisNum and v.id==tb[i] and v.sp:getPositionY()==self.selectPositionY and self["isStop"..i]== false then
           self["spTb"..i.."Speed"]=0
           self["isStop"..i]=true
           self:fuwei(v.id,self["spTb"..i])
        end
    end
  end

  if self["isStop1"]==true and self["isStop2"]==true and self["isStop3"]==true then
    self.state = 3
    print("动画播放结束： ", self.state)
    self:playEff1()
  end
end

function acSlotMachineCommonDialog:playEff1()
    G_addOneEff(self.bgLayer, ccp(G_SW*0.5+5, G_SH-450), 9, "acSlotMachine_lEff",{delay=0.07,isblend=true,isOne=true})
end

function acSlotMachineCommonDialog:playEff2()
    self.bar:setVisible(false)
    G_addOneEff(self.bgLayer, ccp(G_SW-78, G_SH-472), 10, "acSlotMachine_eff",{delay=0.05,isblend=false,isOne=true})

    local function callFun()
        self.bar:setVisible(true)
    end
    E_dealyFun(self.bar, 0.5, callFun)
end

function acSlotMachineCommonDialog:fuwei(key,tb)
  print("sjdfldsjf", key, tb)
  local tbP = self.tbP
  local sp1Key = key+1
  if sp1Key==6 then
    sp1Key=1
  end

  local sp1 = tolua.cast(tb[sp1Key].sp,"CCNode")
  sp1:setPosition(ccp(sp1:getPositionX(),tbP[4]))

  local sp2Key = key+2
  if sp2Key==6 then
    sp2Key=1
  end
  local sp2 = tolua.cast(tb[sp2Key].sp,"CCNode")
  sp2:setPosition(ccp(sp2:getPositionX(),tbP[5]))


  local sp3Key = key-1
  if sp3Key==0 then
    sp3Key=5
  end
  local sp3 = tolua.cast(tb[sp3Key].sp,"CCNode")
  sp3:setPosition(ccp(sp3:getPositionX(),tbP[2]))

  local sp4Key = key-2
  if sp4Key==0 then
    sp4Key=5
  end
  if sp4Key==-1 then
    sp4Key=4
  end
  local sp4 = tolua.cast(tb[sp4Key].sp,"CCNode")
  sp4:setPosition(ccp(sp4:getPositionX(),tbP[1]))
end

function acSlotMachineCommonDialog:result(tb)
  self.spTb1Speed=0
  self.spTb2Speed=0
  self.spTb3Speed=0
  self.isStop1=true
  self.isStop2=true
  self.isStop3=true
  for i=1,3 do
    for k,v in pairs(self["spTb"..i]) do
      if v.id==tb[i] then
         v.sp:setPositionY(self.selectPositionY)
         self:fuwei(v.id, self["spTb"..i])
      end
    end
  end
end


function acSlotMachineCommonDialog:fastTick()
  if self.state == 2 then
    -- print("动画播放中： ", self.state)
        if self.playIds ~= nil then
          self:moveSp(self.playIds)
        end
  elseif self.state == 3 then
    -- print("动画播放结束： ", self.state)
    self:result(self.playIds)
    self:stopPlayAnimation()
  end
end


function acSlotMachineCommonDialog:tick()
  if self and self.particleS ~= nil and self.addParticlesTs and base.serverTime - self.addParticlesTs > 10 then
    self:removeParticles()
  end
end

function acSlotMachineCommonDialog:startPalyAnimation()
  self.spTb1Speed=math.random(5,10) 
  self.spTb2Speed=math.random(7,15)
  self.spTb3Speed=math.random(10,20)
  self.moveDis=0
  self.isStop1=false
  self.isStop2=false
  self.isStop3=false
  self.state = 2
  self.touchDialogBg:setIsSallow(true) -- 点击事件透下去
  
  self.rewardBtn:setEnabled(false)
  self.shBtn1:setEnabled(false)
  self.bar:setEnabled(false)
  self:resetMetalSps()
end

function acSlotMachineCommonDialog:stopPlayAnimation()
  print("正常~")
  self.state = 0
  self.rewardBtn:setEnabled(true)
  self.shBtn1:setEnabled(true)
  self.bar:setEnabled(true)
  local getTable= self:resetData(self.playIds)
  self:aftetGetReward(getTable)
  acSlotMachineCommonVoApi:afterGameOver()
  self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
  for i=1,4 do
      self.lightTb[i]:setVisible(false)
  end
end


-- 抽取奖励
function acSlotMachineCommonDialog:getReward()
  self.state = 1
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
              self:startPalyAnimation()
            end

            self.addReward=nil
            if base.harmonyversion==1 and sData.data.slotMachineCommon and sData.data.slotMachineCommon.hReward then
                self.addReward=FormatItem(sData.data.slotMachineCommon.hReward[1])[1]
                local rd=self.addReward
                G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
            end
        end
      end
      self:playEff2()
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
      smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),self:getTipStr(),nil,self.layerNum+1)
  elseif tonumber(cost) == 0 then
      touchBuy()
  end

end

-- 后台返回结果之后马上扣除金币并且给予奖励
function acSlotMachineCommonDialog:addRewardAndCostMoney(free,num)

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
        -- table.insert(self.currentCanGetReward.o,cfg.reward.o[1])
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

  -- local reward = FormatItem(self.currentCanGetReward, true)
  -- for k,v in pairs(reward) do
  --   G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
  -- end
end
-- 根据后台返回的结果{2，3，3}得到个数累加的格式
function acSlotMachineCommonDialog:resetData(data)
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
function acSlotMachineCommonDialog:aftetGetReward(getTable)
  
  -- 遍历得到所有可获得的奖励并整合
  for k,v in pairs(getTable) do
    if v ~= nil and v > 0 then
      local cfg = acSlotMachineCommonVoApi:getCfgConversionTableByIdAndNum(tonumber(k),tonumber(v))
      if cfg ~= nil then
        -- 根据最终获得奖励的特效处理
        if tonumber(v) == 3 then
          local tank, tankNum = acSlotMachineCommonVoApi:getTankCfgAndNumByCfg(cfg.reward.o[1])
          self:playParticles()
          local message={key="activity_slotMachine_noteMsg",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal(tank.name),tankNum * self.lastMul}}
          chatVoApi:sendSystemMessage(message)
        elseif tonumber(v) == 2 then
          -- 抽中2个一样的图标，该两个图标有金框特效。
          for kId,vId in pairs(self.playIds) do
            if tonumber(vId) == tonumber(k) then
               local lines = self["spTb"..kId]
               for ksp, vsp in pairs(lines) do
                  if vsp.id == vId then
                    local icon = vsp.sp
                    self:iconFlicker(icon)
                  end
               end
            end
          end

        end

      end

    end
  end

  local reward = FormatItem(self.currentCanGetReward, true)

  if reward and self.addReward~=nil then
    local rrrrd=G_clone(self.addReward)
    self.addReward=nil
    rrrrd.index=9999
    table.insert(reward,rrrrd)
    
    local function sortFunc(a,b)
        return a.index>b.index
    end
    table.sort(reward,sortFunc)
  end
  G_showRewardTip(reward,true)
end

function acSlotMachineCommonDialog:playParticles()
    --粒子效果
  self.particleS = {}
  local pX = nil
  local PY = nil
  for i=1,3 do
    pX = self.bgLayer:getContentSize().width/2 + (i - 2) * 200
    PY = self.bgLayer:getContentSize().height/2
    if i ~= 2 then
      PY = PY + 200
    end
    local p = CCParticleSystemQuad:create("public/SMOKE.plist")
    p.positionType = kCCPositionTypeFree
    p:setPosition(ccp(pX,PY))
    self.bgLayer:addChild(p,10)
    table.insert(self.particleS,p)
  end
  self.addParticlesTs = base.serverTime
end

function acSlotMachineCommonDialog:removeParticles()
  for k,v in pairs(self.particleS) do
    v:removeFromParentAndCleanup(true)
  end
  self.particleS = nil
  self.addParticlesTs = nil
end

function acSlotMachineCommonDialog:doUserHandler()
  self:initShenHe()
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
    elseif tag == 2 or tag == 4 then
      self:getReward()
    elseif tag == 3 then
      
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

  local w = nil
  local h = G_SH - 330

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
  acLabel:setAnchorPoint(ccp(0.5,1))
  acLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_SH-88))
  acLabel:setColor(G_ColorGreen)
  self.bgLayer:addChild(acLabel,1)
  
  w = G_VisibleSizeWidth - 20
  local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,1,nil,0)
  menuItemDesc:setAnchorPoint(ccp(1,1))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(w, G_SH-90))
  self.bgLayer:addChild(menuDesc,2)

  local acVo = acSlotMachineCommonVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,22)
  messageLabel:setAnchorPoint(ccp(0.5,1))
  messageLabel:setPosition(ccp(G_VisibleSizeWidth/2+20, G_SH-110))
  self.bgLayer:addChild(messageLabel,3)
  
  -- 10倍模式显示
  local mulX = 100
  local mulY = 80

  -- local bgSp=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",touch2)
  local bgSp = GetButtonItem("LegionCheckBtnUn.png","LegionCheckBtnUn.png","LegionCheckBtnUn.png",touch,5,nil)
  bgSp:setAnchorPoint(ccp(0,0.5))
  self.selectBtn=CCMenu:createWithItem(bgSp)
  self.selectBtn:setTouchPriority(-(self.layerNum-1)*20-4)
  self.selectBtn:setPosition(mulX-80,mulY)
  self.bgLayer:addChild(self.selectBtn,6)


  -- 选中状态
  self.mulSp=CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")
  self.mulSp:setAnchorPoint(ccp(0,0.5))
  self.mulSp:setPosition(mulX-80,mulY)
  self.bgLayer:addChild(self.mulSp,6)
  
  mulX = mulX + bgSp:getContentSize().width + 10
  self.mulDesc=GetTTFLabelWrap(getlocal("activity_slotMachine_selectLb",{acSlotMachineCommonVoApi:getCfgMul()}),25,CCSizeMake(G_VisibleSizeWidth - mulX-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  self.mulDesc:setAnchorPoint(ccp(0,0.5))
  self.mulDesc:setPosition(mulX-80,mulY)
  self.bgLayer:addChild(self.mulDesc,6)

  

  

end

-- 选择或取消收益倍数后相关ui刷新
function acSlotMachineCommonDialog:updateBySelectMul()
  if self.costLabel ~= nil then
    local cost = 99999
    if acSlotMachineCommonVoApi:checkIfFreeGame() == true then
      cost = 0
      self.shBtn1:updata(true,0)
    else
      if self.selectMul == true then
        -- self.shBtn1:updataLab(self.btnLab2,self.btnLab22)
        cost = acSlotMachineCommonVoApi:getMulCost()
      else
        -- self.shBtn1:updataLab(self.btnLab1,self.btnLab11)
        cost = acSlotMachineCommonVoApi:getCfgCost()
      end
      self.shBtn1:updata(false,0)
    end  
    self.costLabel:setString(tostring(cost))
  end
end

-- 刷新领奖按钮
function acSlotMachineCommonDialog:updateRewardBtn()
  print("刷新领奖按钮")
  if self.rewardBtn ~= nil then
    local txt = nil
    if acSlotMachineCommonVoApi:checkIfFreeGame() == true then
      txt = getlocal("activity_slotMachine_free")
      self.selectBtn:setVisible(false)
      self.mulSp:setVisible(false)
      self.mulDesc:setVisible(false)
      self:updataShenHe(true)
    else
      self:updataShenHe(false)
      txt = getlocal("daily_lotto_tip_5")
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

function acSlotMachineCommonDialog:openInfo()
  local td=smallDialog:new()
  
  local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,28,nil,nil,nil,true)
  sceneGame:addChild(dialog,self.layerNum+1)
end

function acSlotMachineCommonDialog:update()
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

function acSlotMachineCommonDialog:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acSlotMachineCommonVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_feixutansuo_btn_lb0",{reward.name,1})
        self.btnLab11=getlocal("sh_active_slotMachine_btnLab_down",{1})
        -- self.btnLab2=getlocal("sh_feixutansuo_btn_lb0",{reward.name,10})
        -- self.btnLab22=getlocal("sh_active_slotMachine_btnLab_down",{10})

        
        self.tabStr = {"\n",getlocal("sh_activity_slotMachine_rule6"),"\n",getlocal("sh_activity_slotMachine_rule5",{reward.name}),"\n",getlocal("sh_activity_slotMachine_rule4"),"\n",getlocal("sh_activity_slotMachine_rule3",{reward.name}),"\n",getlocal("sh_activity_slotMachine_rule2",{reward.name}),"\n", getlocal("sh_activity_slotMachine_rule1",{reward.name}),"\n"}
    else
        self.btnLab1=""
        self.btnLab11=""
        -- self.btnLab2=""
        -- self.btnLab22=""
        self.tabStr = {"\n",getlocal("activity_slotMachineCommon_rule4",{acSlotMachineCommonVoApi:getCfgMul(),acSlotMachineCommonVoApi:getCfgMulCost(),acSlotMachineCommonVoApi:getCfgMul()}),"\n",getlocal("activity_slotMachine_rule3"),"\n",getlocal("activity_slotMachine_rule2"),"\n", getlocal("activity_slotMachine_rule1",{acSlotMachineCommonVoApi:getCfgFree()}),"\n"}
    end
end

function acSlotMachineCommonDialog:getTipStr()
  local cost = 0
  if self.selectMul == true then
    cost = acSlotMachineCommonVoApi:getMulCost()
  else
    cost = acSlotMachineCommonVoApi:getCfgCost()
  end
  local tipStr=getlocal("activity_slotMachine_getTip",{cost})
  
  if base.harmonyversion==1 then
    local rewardData = G_getShenHeAward(acSlotMachineCommonVoApi.name)
    local reward = FormatItem(rewardData)[1]
    
    tipStr=getlocal("sh_activity_slotMachine_getTip",{cost,reward.name})
  end
  return tipStr
end

function acSlotMachineCommonDialog:updataShenHe(isFree)
    if base.harmonyversion==1 then
        self.rewardBtn:setVisible(false)
        self.menuDesc1:setVisible(true)

        self.shBtn1:updata(isFree,0)
    else
        self.rewardBtn:setVisible(true)
        self.menuDesc1:setVisible(false)
    end
end

function acSlotMachineCommonDialog:dispose()
  self.costLabel = nil
  self.rewardBtn = nil

  self.selectMul = nil
  self.mulSp = nil
  self.mulDesc = nil
  self.selectBtn = nil

  self.bar = nil -- 右侧把手
  self.bgLayer = nil -- 下方的背景

  self.turnSingleAreaH = nil
  self.turnNum = nil
  
  self.particleS = nil -- 粒子效果
  self.addParticlesTs = nil -- 添加粒子效果的时间
  self.state = nil

  self.spTb1=nil
  self.spTb2=nil
  self.spTb3=nil
  self.selectPositionY=nil
  self.spTb1Speed=nil
  self.spTb2Speed=nil
  self.spTb3Speed=nil
  self.moveDis=nil
  self.isStop1=nil
  self.isStop2=nil
  self.isStop3=nil
  self.moveDisNum=nil

  self.desTv = nil -- 面板上的说明信息
  self.metalSpTable = nil
  self.touchDialogBg = nil

  self.currentCanGetReward = nil
  self.lastMul = nil

  self=nil
end






