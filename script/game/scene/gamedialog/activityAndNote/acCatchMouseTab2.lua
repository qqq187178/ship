acCatchMouseTab2=commonDialog:new()

function acCatchMouseTab2:new(gotoHandler)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.gotoHandler=gotoHandler
    return nc
end 

function acCatchMouseTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acCatchMouseTab2:updateUI()
    local acVo = acCatchMouseVoApi:getAcVo()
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

function acCatchMouseTab2:initTableView()
  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight - 200),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(30,35))
  self.tv:setMaxDisToBottomOrTop(120)
  self.bgLayer:addChild(self.tv)

  -- local tipsLb=GetTTFLabel(getlocal("ac_catchmouse_desc_tab2"),25)
  -- tipsLb:setAnchorPoint(ccp(0.5,0))
  -- tipsLb:setPosition(G_VisibleSizeWidth*0.5,35)
  -- tipsLb:setColor(G_ColorYellowPro)
  -- self.bgLayer:addChild(tipsLb)
end

function acCatchMouseTab2:eventHandler(handler,fn,idx,cel)
  self.cellHeght = 150
  local acVo=acCatchMouseVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acVo.taskList)+1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    if idx==0 then
      local bsp=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
      bsp:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght-5))
      bsp:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
      bsp:setTouchPriority(-(self.layerNum-1)*20-1)
      cell:addChild(bsp,1)

      local award = FormatItem( acVo.taskExtra )[1]
      local icon,iconScale
      local icon,iconScale=G_getItemIcon(award,100,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0.5))
      icon:setPosition(10,self.cellHeght*0.5)
      bsp:addChild(icon)
      local numLb=GetTTFLabel("x"..award.num,25)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setTag(88)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)

      local cell0Lb=GetTTFLabelWrap(getlocal("ac_catchmouse_tab2_desc",{award.name}),22,CCSizeMake(G_VisibleSizeWidth-320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
      cell0Lb:setAnchorPoint(ccp(0,0.5))
      cell0Lb:setPosition(ccp(120, self.cellHeght*0.5))
      bsp:addChild(cell0Lb)

      local function drawHandler()
          local function drawBigFun(fn,data)
              local ret,sData=base:checkServerData(data)
              if ret==true and sData.data then
                  local award = FormatItem(sData.data.reward,true)
                  for k,v in pairs(award) do
                    if v and v.key=="p4708" then
                        local shwoMessage = getlocal("ac_catchmouse_tab1_award_tips",{G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),v.name})
                        chatVoApi:sendSystemMessage(shwoMessage)
                    end
                    G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                  end
                  G_showRewardTip(award,true)

                  local function realSwitchSubTab(fn,data)
                      local ret,sData=base:checkServerData(data)
                      if ret==true and sData.data.catchmouse then
                          acCatchMouseVoApi:updata(sData.data.catchmouse)   
                          self:updateUI()
                      end  
                  end
                  socketHelper:catchMouse_getTask(realSwitchSubTab)
              end
          end
          socketHelper:catchMouse_taskreward_big(drawBigFun)
      end
      local buyItem = GetButtonItem("ac_common_btn17.png","ac_common_btn18.png","ac_common_btn17.png",drawHandler,nil,getlocal("superEquipLimit_tab1_drawBtn"),25)
      local buyBtn = CCMenu:createWithItem(buyItem)
      buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,self.cellHeght*0.5))
      buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
      bsp:addChild(buyBtn)

      if acVo.taskDrawNum and acVo.taskDrawNum>0 then
        buyItem:setEnabled(true)
      else
        buyItem:setEnabled(false)
      end

      return cell
    end

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght-5))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local acVo=acCatchMouseVoApi:getAcVo()
    local cfg=acVo.taskList[idx]
    local award = FormatItem(cfg.reward)

    local cmSize=25
    if G_isLongLanguage()==true then
      cmSize=20
    end
    local titleLb=GetTTFLabel(self:getTaskTitle(cfg),cmSize)
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setPosition(ccp(10, self.cellHeght-15))
    -- titleLb:setColor(G_ColorYellowPro)
    backSprie:addChild(titleLb)

    local proLb=GetTTFLabel(getlocal("ac_catchmouse_tab2_progress"),22)
    proLb:setAnchorPoint(ccp(1, 0))
    proLb:setPosition(ccp(backSprie:getContentSize().width-80, 75))
    backSprie:addChild(proLb)

    for i=1,cfg.maxPro do
      local picName="acCM_mouse_t1.png"
      if i<=cfg.curPro then
          picName="acCM_mouse_t2.png"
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
      icon:setPosition(10+(k-1)*90,self.cellHeght*0.5-20)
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
                  if ret==true and sData.data.catchmouse then
                      acCatchMouseVoApi:updata(sData.data.catchmouse)   
                      self:updateUI()
                  end
                end
                socketHelper:catchMouse_getTask(realSwitchSubTab)
            end
        end
        local acVo=acCatchMouseVoApi:getAcVo()
        local cfg=acVo.taskList[tag]
        socketHelper:catchMouse_taskreward(cfg.curPro,cfg.type,realSwitchSubTab)
    end

    local function gotoFun(tag,object)
        self.gotoHandler()
    end

    local function clkHandler(tag,object)
      local cfg=acVo.taskList[tag]
      if cfg.state==0 then
          gotoFun(tag,object)
      elseif cfg.state==1 then
          onClick(tag,object)
      end
    end

    local btnStr=""
    local btnSpStr1, btnSpStr2 = "ac_common_btn15.png","ac_common_btn16.png"
    if cfg.state==0 then
        btnStr=getlocal("activity_heartOfIron_goto")
    elseif cfg.state==1 then
        btnStr=getlocal("superEquipLimit_tab1_drawBtn")
        btnSpStr1, btnSpStr2 = "ac_common_btn17.png","ac_common_btn18.png"
    elseif cfg.state==2 then
        btnStr=getlocal("activity_wanshengjiedazuozhan_complete")
    end
    local buyItem = GetButtonItem(btnSpStr1, btnSpStr2,btnSpStr1,clkHandler,idx,btnStr,25)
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

function acCatchMouseTab2:getTaskTitle(cfg)
    local curNum=cfg.curNum
    local param=nil
    if cfg.type=="m1" then
      param={curNum[3].."/"..cfg.price,curNum[4].."/"..cfg.price,curNum[5].."/"..cfg.price}
    elseif cfg.type=="m2" then
      if G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="ar" or G_getCurChoseLanguage()=="en" then
        param={getlocal("color_"..cfg.price),curNum}
      else
        param={getlocal("color_"..cfg.price),curNum.."/"}
      end
    else
      param={curNum.."/"..cfg.price}
    end
    local str=getlocal("ac_catchmouse_task_title_"..cfg.type,param)
    return str
end

function acCatchMouseTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
