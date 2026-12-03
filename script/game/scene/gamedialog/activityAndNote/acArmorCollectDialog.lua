
acArmorCollectDialog=commonDialog:new()

function acArmorCollectDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function acArmorCollectDialog:initTableView()
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  -- self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  -- self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 370))
  -- self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 20))
  if self.panelLineBg then
      self.panelLineBg:setVisible(false)
  end
 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 370),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,25))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acArmorCollectDialog:doUserHandler()
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acArmorCollect.plist")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  
  local titleW = G_VisibleSizeWidth - 20
  local titileH = 260

  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local backSprie = CCSprite:create("public/activite_top_bkg6.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-80))
  self.bgLayer:addChild(backSprie)

  G_addOneEff(backSprie, ccp(G_getW(backSprie)-376*0.5, 256*0.5), 8, "acArmorCollect_fire" ,{delay=0.12, scale=1, isblend=true})

  self.imgSp2=G_addSp(backSprie, ccp(0,0), "acArmorCollect_sg.png", {anchorCcp=ccp(1,0), scale=2.3, childNum=20})
  local function moveFun()
    self.imgSp2:setPosition(0,0)
  end
  local mvTo=CCMoveTo:create(3,ccp(G_SW+G_getW(self.imgSp2),0))
  local callFunc=CCCallFunc:create(moveFun)
  local seq=CCSequence:createWithTwoActions(mvTo,callFunc)
  self.imgSp2:runAction(CCRepeatForever:create(seq))
  
  local function touch(tag,object)
    local sd=smallDialog:new()
    local labelTab={"\n",getlocal("activity_armorCollect_info2"),"",getlocal("activity_armorCollect_info1"),"\n"}
    local dialogLayer=sd:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25)
    sceneGame:addChild(dialogLayer,self.layerNum+1)
  end

  local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(titleW - 40, titileH -40))
  backSprie:addChild(menuDesc,1)
  

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),24)
  acLabel:setAnchorPoint(ccp(0.5,1))
  acLabel:setPosition(ccp(180 + (titleW - 180)/2, titileH -20))
  acLabel:setColor(G_ColorYellow2)
  backSprie:addChild(acLabel)

  local acVo = acArmorCollectVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,24)
  messageLabel:setAnchorPoint(ccp(0.5,1))
  messageLabel:setPosition(ccp(acLabel:getPositionX(), acLabel:getPositionY() - acLabel:getContentSize().height - 10))
  backSprie:addChild(messageLabel)
  messageLabel:setColor(G_ColorYellow2)

  local desTv, desLabel = G_LabelTableView(CCSizeMake(backSprie:getContentSize().width-260, backSprie:getContentSize().height - 100),getlocal("activity_armorCollect_desc"),22,kCCTextAlignmentLeft)
  desTv:setAnchorPoint(ccp(0,0))
  desTv:setPosition(ccp(250, 10))
  backSprie:addChild(desTv,5)
  desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
  desTv:setMaxDisToBottomOrTop(50)

  -- local girlSp=CCSprite:createWithSpriteFrameName("guideHelperGirl.png")
  -- girlSp:setAnchorPoint(ccp(0.5,0))
  -- girlSp:setScale(0.7)
  -- girlSp:setPosition(ccp(100, 4))
  -- backSprie:addChild(girlSp)
end


function acArmorCollectDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acArmorCollectVoApi:getAcCfg())
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 40,160)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local cfg = acArmorCollectVoApi:getCfgByIndex(idx + 1)
    if cfg == nil then
      return cell
    end
    local rewardTb = FormatItem(cfg.r,true,true)
    local needTb = cfg.t--领奖条件

    local itemH = 160
    local itemW = G_VisibleSizeWidth - 40
    local CenterY = itemH/2
    local function cellClick()
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acPersonnalCzheckPoint_cellBkg4.png",CCRect(40, 70, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, itemH - 4))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(0,4))
    cell:addChild(backSprie,1)

    G_addSp(backSprie, ccp(0,153), "acSevendays_titleBkg.png", {anchorCcp=ccp(0,1), childNum=1})
    
    local count,rewardState = acArmorCollectVoApi:getCollectData(idx + 1)
    local needCount = needTb.n

    local canReward,hadReward = false,false
    if rewardState == 2 then
      hadReward = true
    elseif count >= needCount then
      canReward = true
    end

    local scheduleStr,scheduleColor,addScheduleStr
    
    if hadReward == false then
      addScheduleStr = getlocal("activity_jinjiezhuangbei_1")
      scheduleStr = getlocal("scheduleChapter",{count,needCount})
      if canReward == true then 
        scheduleColor =  G_ColorEquipGreen
        local function rewardHandler(tag,object)
          PlayEffect(audioCfg.mouseClick)
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              if G_checkClickEnable()==false then
                  do
                      return
                  end
              else
                  base.setWaitTime=G_getCurDeviceMillTime()
              end
              self:getReward(tag)
          end
        end   
        local rewardBtn=GetButtonItem("newUI_reward_btn.png","newUI_reward_btn_down.png","newUI_reward_btn_down.png",rewardHandler,idx+1)
        rewardBtn:setAnchorPoint(ccp(0.5,0.5))
        rewardBtn:setScale(0.8)
        local rewardMenu=CCMenu:createWithItem(rewardBtn)
        rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 97,CenterY - 30))
        rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(rewardMenu)
      else
        scheduleColor =  G_ColorRed
        local function getHandler(tag,object)
          PlayEffect(audioCfg.mouseClick)
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              if G_checkClickEnable()==false then
                  do
                      return
                  end
              else
                  base.setWaitTime=G_getCurDeviceMillTime()
              end
              self:close()
              activityAndNoteDialog:closeAllDialog()
              if armorMatrixVoApi then
                local isCan=armorMatrixVoApi:canOpenArmorMatrixDialog(true)
                if isCan==true then
                    local function showCallback()
                        armorMatrixVoApi:showArmorMatrixDialog(4)--打开主界面
                        armorMatrixVoApi:showRecruitDialog(5)--打开招募面板
                    end
                    armorMatrixVoApi:armorGetData(showCallback)
                end
              end
          end
        end   
        local getBtn=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",getHandler,idx+1,getlocal("activity_heartOfIron_goto"),26)
        getBtn:setAnchorPoint(ccp(0.5,0.5))
        local getMenu=CCMenu:createWithItem(getBtn)
        getMenu:setPosition(ccp(backSprie:getContentSize().width - 97,CenterY - 30))
        getMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(getMenu)
      end
    else
      scheduleColor =  G_ColorEquipGreen
      scheduleStr = getlocal("activity_jinjiezhuangbei_2")
      local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      rightIcon:setAnchorPoint(ccp(0.5,0.5))
      rightIcon:setPosition(ccp(backSprie:getContentSize().width - 97,CenterY-30))
      backSprie:addChild(rightIcon)
    end


    local schedule = GetTTFLabel(scheduleStr,24)
    schedule:setAnchorPoint(ccp(0.5,0.5))
    schedule:setPosition(ccp(backSprie:getContentSize().width - 97,CenterY + 30))
    backSprie:addChild(schedule)
    if scheduleColor then
      schedule:setColor(scheduleColor)
    end

    if addScheduleStr then
      schedule:setAnchorPoint(ccp(0,0.5))
      schedule:setPosition(ccp(backSprie:getContentSize().width - 97,CenterY + 30))

      local addSchedule = GetTTFLabel(addScheduleStr,24)
      addSchedule:setAnchorPoint(ccp(1,0.5))
      addSchedule:setPosition(ccp(schedule:getPositionX()-5,schedule:getPositionY()))
      backSprie:addChild(addSchedule)
    end

    local function showInfo()
      if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        return true
      end
      return false
    end
    
    for k,v in pairs(rewardTb) do
        local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum,showInfo)
        icon:ignoreAnchorPointForPosition(false)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setPosition(ccp(60+(k-1)*100,50))
        backSprie:addChild(icon)

        local numLb = GetTTFLabel("x"..v.num,24)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getPositionX()+35,8)
        backSprie:addChild(numLb)
    end

    local descLabel1 = GetTTFLabel(getlocal("activity_armorCollect_task1",{needTb.n}),20)
    descLabel1:setAnchorPoint(ccp(0,0.5))
    descLabel1:setPosition(20, backSprie:getContentSize().height-20)
    backSprie:addChild(descLabel1,5)

    local descLabel2 = GetTTFLabel(getlocal("activity_armorCollect_task2",{getlocal("armorMatrix_color_"..needTb.q)}),20)
    descLabel2:setAnchorPoint(ccp(0,0.5))
    descLabel2:setPosition(20+descLabel1:getContentSize().width, backSprie:getContentSize().height-20)
    backSprie:addChild(descLabel2,5)
    if needTb.q == 2 then
      descLabel2:setColor(G_ColorEquipGreen)
    elseif needTb.q == 3 then
      descLabel2:setColor(G_ColorEquipBlue)
    elseif needTb.q == 4 then
      descLabel2:setColor(G_ColorEquipPurple)
    elseif needTb.q == 5 then
      descLabel2:setColor(G_ColorEquipOrange)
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

function acArmorCollectDialog:getReward(id)
  local function getRawardCallback(fn,data)
    local ret,sData=base:checkServerData(data)
    if ret==true then
      if sData and sData.data and sData.data.reward then
        local awardCfg = sData.data.reward
        local award=FormatItem(awardCfg,true)
        for k,v in pairs(award) do
          G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
        end
        G_showRewardTip(award,true)

        acArmorCollectVoApi:afterGetReward(id)

        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
      end
    end
  end
  if acArmorCollectVoApi:checkIfCanRewardByIndex(id) == true then
    socketHelper:getArmorCollectReward(id, getRawardCallback)
  end
end


function acArmorCollectDialog:tick()
end

function acArmorCollectDialog:update()
  local acVo = acArmorCollectVoApi:getAcVo()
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


function acArmorCollectDialog:dispose()
  CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/activeBgBig.jpg")
  self=nil
end





