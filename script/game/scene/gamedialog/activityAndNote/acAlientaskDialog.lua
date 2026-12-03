acAlientaskDialog=commonDialog:new()

function acAlientaskDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acAlientaskDialog:updateUI()
    local acVo = acAlientaskVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)

          if acVo.taskDrawNum and acVo.taskDrawNum>0 then
            self.buyItem:setEnabled(true)
          else
            self.buyItem:setEnabled(false)
          end
        end
    end
end

function acAlientaskDialog:initTableView()
  local function callFun()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie =CCSprite:create("public/acArmorStrengTitleBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 90))
    self.bgLayer:addChild(backSprie)

    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp:setScale(backSprie:getContentSize().width/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(backSprie:getContentSize().width/2,0))
    backSprie:addChild(lineSp)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(backSprie:getContentSize().width*0.5, backSprie:getContentSize().height-10))
    backSprie:addChild(timeTime,3)
    local vo = acAlientaskVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), backSprie:getContentSize().height-30)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local acVo=acAlientaskVoApi:getAcVo()
    local function showAward()
      G_showReward(acVo.showList,self.layerNum+1,CCSizeMake(600,550),true)
    end
    local iconBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",showAward,nil,"",25,11)
    iconBtn:setAnchorPoint(ccp(0,0.5))
    iconBtn:setScale(0.8)
    local iconMenu=CCMenu:createWithItem(iconBtn)
    iconMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    iconMenu:setPosition(ccp(20,backSprie:getContentSize().height*0.5))
    backSprie:addChild(iconMenu,2)

    local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-330,100),getlocal("ac_Alientask_tab2_desc"),22,kCCTextAlignmentLeft,ccc3(254,246,206))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(130, 5))
    backSprie:addChild(desLabel,5)

    local function drawHandler()
        local function drawBigFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                local award = FormatItem(sData.data.reward,true)
                for k,v in pairs(award) do
                  G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                end
                G_showRewardTip(award,true)

                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.alientask then
                        acAlientaskVoApi:updata(sData.data.alientask)   
                        self:updateUI()
                    end  
                end
                socketHelper:heroelection_tasklist(realSwitchSubTab)
            end
        end
        socketHelper:heroelection_extrareward(drawBigFun)
    end
    local buyItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",drawHandler,nil,getlocal("superEquipLimit_tab1_drawBtn"),25)
    buyItem:setScale(0.8)
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-125,backSprie:getContentSize().height*0.5))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if acVo.taskDrawNum and acVo.taskDrawNum>0 then
      buyItem:setEnabled(true)
    else
      buyItem:setEnabled(false)
    end
    self.buyItem=buyItem

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,backSprie:getPositionY()-backSprie:getContentSize().height-35),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
  end

  local function realSwitchSubTab(fn,data)
      local ret,sData=base:checkServerData(data)
      if ret==true and sData.data.alientask then
          acAlientaskVoApi:updata(sData.data.alientask)   
          callFun()
      end
  end
  socketHelper:heroelection_tasklist(realSwitchSubTab)
end

function acAlientaskDialog:eventHandler(handler,fn,idx,cel)
  local cellHeght = 150
  local acVo=acAlientaskVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acVo.taskList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cellHeght-5))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,cellHeght/2))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local acVo=acAlientaskVoApi:getAcVo()
    local cfg=acVo.taskList[idx+1]
    local award = FormatItem(cfg.reward)

    local cmSize=25
    if G_isLongLanguage()==true then
      cmSize=20
    end
    
    local paramTb={}
    if SizeOfTable(cfg.priceTb)>1 then
      paramTb={getlocal("color_"..(cfg.priceTb[1]+1)), cfg.curNum, cfg.priceTb[2]}
    else
      paramTb={cfg.curNum,cfg.priceTb[1]}
    end
    local titleLb=GetTTFLabel(getlocal("ac_Alientask_task_lb_"..cfg.type,paramTb),cmSize)
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setPosition(ccp(10, cellHeght-15))
    -- titleLb:setColor(G_ColorYellowPro)
    backSprie:addChild(titleLb)

    local proLb=GetTTFLabel(getlocal("ac_catchmouse_tab2_progress"),22)
    proLb:setAnchorPoint(ccp(1, 0))
    proLb:setPosition(ccp(backSprie:getContentSize().width-80, 75))
    backSprie:addChild(proLb)

    for i=1,cfg.maxPro do
      local picName="acAlientask_dot1.png"
      if i<=cfg.curPro then
          picName="acAlientask_dot2.png"
      end
      local picSp=CCSprite:createWithSpriteFrameName(picName)
      backSprie:addChild(picSp)
      picSp:setAnchorPoint(ccp(0,0))
      picSp:setPosition(ccp(proLb:getPositionX()+5+(i-1)*(picSp:getContentSize().width+2),proLb:getPositionY()+6))
    end

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    for k,v in pairs(award) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v,80,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0.5))
      icon:setPosition(10+(k-1)*90,cellHeght*0.5-20)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setTag(88)
      numLb:setScale(1/iconScale)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
      -- G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88)
    end

    local function onClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
        end

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                local award = FormatItem(sData.data.reward,true)
                for k,v in pairs(award) do
                  if v.type=="h" then
                     heroVoApi:addSoul(v.key,v.num)
                  else
                     G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                  end
                end
                G_showRewardTip(award,true)
                local function realSwitchSubTab(fn,data)
                  local ret,sData=base:checkServerData(data)
                  if ret==true and sData.data.alientask then
                      acAlientaskVoApi:updata(sData.data.alientask)   
                      self:updateUI()
                  end
                end
                socketHelper:heroelection_tasklist(realSwitchSubTab)
            end
        end
        local acVo=acAlientaskVoApi:getAcVo()
        local cfg=acVo.taskList[tag]
        socketHelper:heroelection_taskreward(cfg.curPro,cfg.type,realSwitchSubTab)
    end

    local function gotoFun(tag,object)
        local cfg=acVo.taskList[idx+1]
        if cfg.type=="y1" or cfg.type=="y4" then
          G_goToDialog("trade",self.layerNum+1,true)
        elseif cfg.type=="y2" or cfg.type=="y5" or cfg.type=="y6" then
          G_goToDialog("rob",self.layerNum+1,true)
        else
          G_goToDialog("explore",self.layerNum+1,true)
        end
    end

    local function clkHandler(tag,object)
      local cfg=acVo.taskList[tag]
      if cfg.state==0 then
          gotoFun(tag,object)
      elseif cfg.state==1 then
          onClick(tag,object)
      end
    end

    local buyItem
    if cfg.state==1 then
        buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",clkHandler,idx+1,getlocal("superEquipLimit_tab1_drawBtn"),25)
        buyItem:setScale(0.8)
    else
        local btnStr=""
        if cfg.state==0 then
            btnStr=getlocal("activity_heartOfIron_goto")
        elseif cfg.state==2 then
            btnStr=getlocal("activity_wanshengjiedazuozhan_complete")
        end
        buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",clkHandler,idx+1,btnStr,25)
        buyItem:setScale(0.8)
    end

    buyItem:setAnchorPoint(ccp(0.5,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,15))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if cfg.state==2 then
      buyItem:setEnabled(false)
    else
      buyItem:setEnabled(true)
    end

    cell:addChild(backSprie,1)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acAlientaskDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
