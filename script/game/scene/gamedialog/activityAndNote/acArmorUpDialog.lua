acArmorUpDialog=commonDialog:new()

function acArmorUpDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function acArmorUpDialog:initTableView()
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 110))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 20))

  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 290),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,25))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acArmorUpDialog:doUserHandler()
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local theBg = CCSprite:create("boatImage/mainUi/activity/activeBgBig.jpg")
  local backSprie=CCSprite:create("public/acArmorStrengTitleBkg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  theBg:setScaleX((G_VisibleSizeWidth-20)/theBg:getContentSize().width)
  theBg:setScaleY((G_VisibleSizeHeight-110)/theBg:getContentSize().height) 
  theBg:setAnchorPoint(ccp(0.5,0))
  theBg:setPosition(ccp(G_VisibleSizeWidth/2, 22))
  self.bgLayer:addChild(theBg)

  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 90))
  self.bgLayer:addChild(backSprie)

  local titleW = backSprie:getContentSize().width
  local titileH = backSprie:getContentSize().height


  local bottomLine=CCSprite:createWithSpriteFrameName("battle_result_line.png")
  bottomLine:setAnchorPoint(ccp(0.5,0.5))
  bottomLine:setScaleX(titleW/bottomLine:getContentSize().width)
  bottomLine:setPosition(ccp(G_VisibleSizeWidth/2,0))
  backSprie:addChild(bottomLine)



  local function touch(tag,object)
    local sd=smallDialog:new()
    local labelTab={"\n",getlocal("activity_armorUp_info2"),"",getlocal("activity_armorUp_info1"),"\n"}
    local dialogLayer=sd:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25)
    sceneGame:addChild(dialogLayer,self.layerNum+1)
  end

  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(1,1))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(titleW - 10, titileH -10))
  backSprie:addChild(menuDesc)
  

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel")..":",24)
  acLabel:setAnchorPoint(ccp(0.5,0.5))
  acLabel:setPosition(ccp(math.floor(backSprie:getContentSize().width * 0.5), titileH-20))
  acLabel:setColor(G_ColorYellow2)
  backSprie:addChild(acLabel)

  local acVo = acArmorUpVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,24)
  messageLabel:setAnchorPoint(ccp(0.5,0.5))
  messageLabel:setPosition(ccp(acLabel:getPositionX(), acLabel:getPositionY()-30))
  backSprie:addChild(messageLabel)
  messageLabel:setColor(G_ColorYellow2)

  local desTv, desLabel = G_LabelTableView(CCSizeMake(backSprie:getContentSize().width-40, titileH - 80),getlocal("activity_armorUp_desc"),24,kCCTextAlignmentLeft)
  desTv:setAnchorPoint(ccp(0,0))
  desTv:setPosition(ccp(20, 10))
  backSprie:addChild(desTv)
  desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
  desTv:setMaxDisToBottomOrTop(50)
end

function acArmorUpDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acArmorUpVoApi:getAcCfg())
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 40,220)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local cfg = acArmorUpVoApi:getCfgByIndex(idx + 1)
    if cfg == nil then
      return cell
    end
    local rewardTb = FormatItem(cfg.r)
    local needTb = cfg.t--领奖条件

    local itemH = 220
    local itemW = G_VisibleSizeWidth - 40
    local function nilFunc( ... )
        -- body
    end

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(116, 67, 1, 1),nilFunc)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, itemH - 10))
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setPosition(ccp(10,itemH))
    cell:addChild(backSprie)


    local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),nilFunc)
    mask:setContentSize(CCSizeMake(backSprie:getContentSize().width-2,44))
    mask:setAnchorPoint(ccp(0,1))
    mask:setPosition(ccp(1,backSprie:getContentSize().height))
    backSprie:addChild(mask)

    local titleSpWidth=310
    local sbSize=25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" then
      titleSpWidth=400
      sbSize=20
    end
    local subTitleSp=LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_sub_title_bg.png",CCRect(30, 22, 1, 1),nilFunc)
    subTitleSp:setContentSize(CCSizeMake(titleSpWidth,46))
    subTitleSp:setAnchorPoint(ccp(0,0))
    subTitleSp:setPosition(ccp(-1,backSprie:getContentSize().height-subTitleSp:getContentSize().height))
    backSprie:addChild(subTitleSp)

    local descLabel = GetTTFLabel(getlocal("activity_armorUp",{getlocal("armorMatrix_color_"..needTb.q),needTb.lv}),sbSize)
    descLabel:setAnchorPoint(ccp(0,0.5))
    descLabel:setPosition(20, 25)
    subTitleSp:addChild(descLabel)

    
    local count,rewardState = acArmorUpVoApi:getUpData(idx + 1)
    local needCount = needTb.lv
    local scheduleStr,scheduleColor,addScheduleStr

    local centerY = backSprie:getContentSize().height/2 - 10
    local canReward,hadReward = false,false
    if rewardState == 2 then
      hadReward = true
    elseif count >= needCount then
      canReward = true
    end
    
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
        local rewardMenu=CCMenu:createWithItem(rewardBtn)
        rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 100,centerY))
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
                    end
                    armorMatrixVoApi:armorGetData(showCallback)
                end
              end
          end
        end   
        local getBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",getHandler,idx+1,getlocal("activity_heartOfIron_goto"),26)
        getBtn:setAnchorPoint(ccp(0.5,0.5))
        local getMenu=CCMenu:createWithItem(getBtn)
        getMenu:setPosition(ccp(backSprie:getContentSize().width - 100,centerY))
        getMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(getMenu)
      end
    else
      scheduleColor =  G_ColorEquipGreen
      scheduleStr = getlocal("activity_jinjiezhuangbei_2")
      local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      rightIcon:setAnchorPoint(ccp(0.5,0.5))
      rightIcon:setPosition(ccp(backSprie:getContentSize().width - 100,centerY))
      backSprie:addChild(rightIcon)
    end


    local schedule = GetTTFLabel(scheduleStr,sbSize)
    schedule:setAnchorPoint(ccp(1,0.5))
    schedule:setPosition(ccp(mask:getContentSize().width - 20,mask:getContentSize().height/2))
    mask:addChild(schedule)
    if scheduleColor then
      schedule:setColor(scheduleColor)
    end

    if addScheduleStr then
      local addSchedule = GetTTFLabel(addScheduleStr,sbSize)
      addSchedule:setAnchorPoint(ccp(1,0.5))
      addSchedule:setPosition(ccp(schedule:getPositionX() - schedule:getContentSize().width - 5,schedule:getPositionY()))
      mask:addChild(addSchedule)
    end
    
    local function showInfo()
      if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        return true
      end
      return false
    end

    for k,v in pairs(rewardTb) do
        local icon, iconScale = G_getItemIcon(v, 100, true, self.layerNum,showInfo)
        icon:ignoreAnchorPointForPosition(false)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setPosition(ccp(75+(k-1)*120,centerY))
        backSprie:addChild(icon)

        local numLb = GetTTFLabel("x"..v.num,24)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(icon:getPositionX(),centerY - 53)
        backSprie:addChild(numLb)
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

function acArmorUpDialog:getReward(id)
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

        acArmorUpVoApi:afterGetReward(id)

        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
      end
    end
  end
  if acArmorUpVoApi:checkIfCanRewardByIndex(id) == true then
    socketHelper:getArmorUpReward(id, getRawardCallback)
  end
end


function acArmorUpDialog:tick()
end

function acArmorUpDialog:update()
  local acVo = acArmorUpVoApi:getAcVo()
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


function acArmorUpDialog:dispose()
  CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/activeBgBig.jpg")
  CCTextureCache:sharedTextureCache():removeTextureForKey("public/acArmorStrengTitleBkg.jpg")
  self=nil
end





