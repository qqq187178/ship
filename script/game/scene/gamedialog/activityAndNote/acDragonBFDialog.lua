acDragonBFDialog=commonDialog:new()

function acDragonBFDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.infoBg = nil
    self.tvHeight = nil
    self.addJPG = nil
    return nc
end

function acDragonBFDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end


--点击tab页签 idx:索引
function acDragonBFDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:doOtherHandler() 
            self:update()           
         else
            v:setEnabled(true)
         end
    end
end

function acDragonBFDialog:initTableView()

  self:doOtherHandler()

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 50,self.tvHeight),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(25,30))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acDragonBFDialog:doOtherHandler()
  if self.infoBg then
    self.infoBg:removeFromParentAndCleanup(true)
    self.infoBg = nil
  end

  local titleW
  local titileH
  if self.selectedTabIndex == 0 then
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.infoBg=CCSprite:create("boatImage/mainUi/activity/acDragonBF_titleBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.addJPG = true
    titleW = self.infoBg:getContentSize().width
    titileH = self.infoBg:getContentSize().height
  else
    titleW = G_VisibleSizeWidth-50
    titileH = 160

    self.infoBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function() end)
    self.infoBg:setContentSize(CCSizeMake(titleW,titileH))  
  end
  self.infoBg:setAnchorPoint(ccp(0.5,1))
  self.infoBg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 160))
  self.bgLayer:addChild(self.infoBg)

  self.tvHeight = self.infoBg:getPositionY() - titileH - 35

  

  local function touch(tag,object)
    local sd=smallDialog:new()
    local labelTab={"\n",getlocal("activity_dragonBF_tip3"),"",getlocal("activity_dragonBF_tip2"),"",getlocal("activity_dragonBF_tip1"),"\n"}
    local dialogLayer=sd:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25)
    sceneGame:addChild(dialogLayer,self.layerNum+1)
  end

  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(1,1))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(titleW - 5, titileH - 5))
  self.infoBg:addChild(menuDesc)
  
  local desTvW,desTvH = self.infoBg:getContentSize().width-100, titileH - 32

  local desStr = getlocal("activity_dragonBF_des"..(self.selectedTabIndex + 1))
  if self.selectedTabIndex == 0 then
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),24)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setPosition(ccp(titleW/2, titileH -10))
    self.infoBg:addChild(acLabel)

    local acVo = acDragonBFVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,24)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(titleW/2, acLabel:getPositionY() - acLabel:getContentSize().height - 5))
    self.infoBg:addChild(messageLabel)

    desTvW = self.infoBg:getContentSize().width-40
    desTvH = 110
  end

  local desTv, desLabel = G_LabelTableView(CCSizeMake(desTvW, desTvH),desStr,24,kCCTextAlignmentLeft)
  desTv:setAnchorPoint(ccp(0,0))
  desTv:setPosition(ccp(20, 16))
  self.infoBg:addChild(desTv)
  desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
  desTv:setMaxDisToBottomOrTop(50)

  if self.selectedTabIndex == 1 then
    self.infoBg:setOpacity(0)
  end
end

function acDragonBFDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    if self.selectedTabIndex == 0 then
      local showCfg = acDragonBFVoApi:getMaterialShowCfg()
      if showCfg then
        return SizeOfTable(showCfg)
      end
    elseif self.selectedTabIndex == 1 then
      local makeCfg = acDragonBFVoApi:getMakePropCfg()
      if makeCfg then
        return SizeOfTable(makeCfg)
      end
    end
    return  0
  elseif fn=="tableCellSizeForIndex" then
    if self.selectedTabIndex == 0 then
      return  CCSizeMake(G_VisibleSizeWidth - 50,190)
    end
    return CCSizeMake(G_VisibleSizeWidth - 50,300)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local fontSize = 22
    local itemH = 300
    if self.selectedTabIndex == 0 then
      itemH = 190
    end
    local itemW = G_VisibleSizeWidth - 50
    local function nilFunc( ... )
        -- body
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(295, 59, 1, 1),nilFunc)
    backSprie:setContentSize(CCSizeMake(itemW, itemH - 10))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(itemW/2,itemH))
    cell:addChild(backSprie)

    if self.selectedTabIndex == 0 then
      local sType = acDragonBFVoApi:getMaterialShowCfg()[idx+1]
      local cfg = acDragonBFVoApi:getMaterialCfgById(sType)
      if cfg == nil then
        return cell
      end
      local iconSize = 100
      local getItem = cfg.get
      local hadNum = acDragonBFVoApi:getMaterialNumByName(getItem[1])
      local ownLb = GetTTFLabelWrap(getlocal("superEquip_infoOwn",{hadNum}),fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      ownLb:setAnchorPoint(ccp(0.5,0.5))
      ownLb:setPosition(ccp(60, 45))
      cell:addChild(ownLb)

      local m_pic = "acDragonBF_"..getItem[1]..".png"
      local m_itemIcon = CCSprite:createWithSpriteFrameName(m_pic)
      m_itemIcon:setAnchorPoint(ccp(0.5,0.5))
      m_itemIcon:setPosition(60,55+(itemH - 55)/2)
      m_itemIcon:setScale(iconSize/m_itemIcon:getContentSize().width)
      cell:addChild(m_itemIcon)

      --描述信息和按钮，默认居中显示
      local descStr
      if sType == "a" or sType == "b" then
        descStr = getlocal("activity_dragonBF_mDes"..sType,{cfg.num,getItem[2]})
      else
        descStr = getlocal("activity_dragonBF_mDes"..sType)
      end
      local m_descLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(itemW - 290,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
      m_descLb:setAnchorPoint(ccp(0,1))
      m_descLb:setPosition(ccp(115,10+(itemH - 10)/2 + m_descLb:getContentSize().height/2))
      cell:addChild(m_descLb)
      m_descLb:setColor(ccc3(33,191,225))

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
              local showType = acDragonBFVoApi:getMaterialShowCfg()[tag]
              if showType == "a" then--充值
                vipVoApi:showRechargeDialog(self.layerNum+1)
              elseif showType == "b" then--消费
                shopVoApi:showPropDialog(self.layerNum+1,nil,1)
              elseif showType == "c" then--攻打矿点
                G_goToDialog("pp",nil,true)
              elseif showType == "d" then--打关卡
                G_goToDialog("cn",self.layerNum+1,true)
              end
          end
      end   
      local getBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",getHandler,idx+1,getlocal("activity_heartOfIron_goto"),fontSize + 3)
      getBtn:setAnchorPoint(ccp(0.5,0.5))
      local getMenu=CCMenu:createWithItem(getBtn)
      getMenu:setPosition(ccp(itemW - 90,10+(itemH - 10)/2))
      getMenu:setTouchPriority(-(self.layerNum-1)*20-2)
      cell:addChild(getMenu)

      
      if sType == "a" or sType == "b" then
        m_descLb:setPosition(ccp(115,m_itemIcon:getPositionY() + iconSize/2))
        getMenu:setPosition(ccp(itemW - 90,m_itemIcon:getPositionY()))

        local doNum = acDragonBFVoApi:getUserDoNum(sType)--充值或消费数量

        local scheduleStr = getlocal("schedule_count",{doNum,cfg.num})
        local schedule = doNum/cfg.num
        if schedule > 1 then
          schedule = 1
        end

        local scheduleTitle = GetTTFLabel(scheduleStr,fontSize)
        scheduleTitle:setAnchorPoint(ccp(0.5,0))
        scheduleTitle:setPosition(ccp(110+m_descLb:getContentSize().width/2,55))
        cell:addChild(scheduleTitle)

        AddProgramTimer(cell,ccp(scheduleTitle:getPositionX(),45),24,nil,nil,"acDragonBF_barBg.png","acDragonBF_bar.png",26)
        local timerSpriteEnergy = cell:getChildByTag(24)
        timerSpriteEnergy=tolua.cast(timerSpriteEnergy,"CCProgressTimer")
        timerSpriteEnergy:setPercentage(schedule*100)
      end      
    else
      local cfg = acDragonBFVoApi:getMakePropCfg()[idx+1]
      if cfg == nil then
        return cell
      end
      local pId = cfg.reward
      local getItem = {p = {}}
      getItem.p[pId]= 1
      local pItem = FormatItem(getItem)[1]
      local hadNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pId)))
      local rewardTb = cfg.n

      local iconSize = 100

      local p_itemIcon = G_getItemIcon(pItem,iconSize,true,self.layerNum)
      p_itemIcon:setAnchorPoint(ccp(0.5,0.5))
      p_itemIcon:setPosition(60,140 + (itemH - 140)/2)
      cell:addChild(p_itemIcon,1)

      local btnTb={}
      table.insert(btnTb,{name=getlocal("confirm"),tag=idx+1,callback=nil})
      local function isShow()
        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        end
        return false
      end
      local touchSp = G_showPropDetail(pId,btnTb,isShow,self.layerNum + 1)
      if touchSp then
        touchSp:setTouchPriority(-(self.layerNum-1)*20-2)
        touchSp:setScale(iconSize/touchSp:getContentSize().width)
        touchSp:setAnchorPoint(ccp(0,0.5))
        touchSp:setPosition(10,140 + (itemH - 140)/2)
        cell:addChild(touchSp,2)
        touchSp:setOpacity(0)
      else
        p_itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
      end


      local nameLb = GetTTFLabelWrap(pItem.name,fontSize+3,CCSizeMake(itemW - 250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
      nameLb:setAnchorPoint(ccp(0,1))
      nameLb:setPosition(ccp(120, p_itemIcon:getPositionY() + iconSize/2))
      cell:addChild(nameLb)

      local ownLb = GetTTFLabelWrap(getlocal("superEquip_infoOwn",{hadNum}),fontSize,CCSizeMake(150,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
      ownLb:setAnchorPoint(ccp(1,0.5))
      ownLb:setPosition(ccp(itemW - 20, nameLb:getPositionY() - nameLb:getContentSize().height/2))
      cell:addChild(ownLb)


      local m_descLb = GetTTFLabelWrap(getlocal(pItem.desc),fontSize,CCSizeMake(itemW - 250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
      m_descLb:setAnchorPoint(ccp(0,1))
      m_descLb:setPosition(ccp(120,nameLb:getPositionY() - nameLb:getContentSize().height - 10))
      cell:addChild(m_descLb)
      m_descLb:setColor(ccc3(33,191,225))
      
      local lineSp = CCSprite:createWithSpriteFrameName("battle_result_line.png")
      lineSp:setAnchorPoint(ccp(0.5,0.5))
      lineSp:setScale(itemW/lineSp:getContentSize().width)
      lineSp:setPosition(itemW/2, 140)
      cell:addChild(lineSp)

      local costIconY = 65
      local makeFlag = true --是否可以制作
      local rLen = SizeOfTable(rewardTb)
      for i=1,rLen do
          local z_Cfg = rewardTb[i]
          local hadNum = acDragonBFVoApi:getMaterialNumByName(z_Cfg[1])
          local needNum = tonumber(z_Cfg[2])
          local enought = false
          if hadNum >= needNum then
            enought = true
          end

          if i > 1 then
            local addIcon = CCSprite:createWithSpriteFrameName("acDragonBF_add.png")
            addIcon:setAnchorPoint(ccp(0.5,0.5))
            addIcon:setPosition(ccp(75+(i-1)*120-60,costIconY))
            backSprie:addChild(addIcon)
          end

          local icon
          if enought == false then
            if makeFlag == true then
               makeFlag = false
            end
            icon = GraySprite:createWithSpriteFrameName("acDragonBF_"..z_Cfg[1]..".png")
          else
            icon = CCSprite:createWithSpriteFrameName("acDragonBF_"..z_Cfg[1]..".png")
          end
          icon:setScale(90/icon:getContentSize().width)
          icon:setAnchorPoint(ccp(0.5,0.5))
          icon:setPosition(ccp(75+(i-1)*120,costIconY))
          backSprie:addChild(icon)

          
          local numLb = GetTTFLabel(getlocal("scheduleChapter",{hadNum,needNum}),fontSize)
          numLb:setAnchorPoint(ccp(0.5,0))
          numLb:setPosition(icon:getPositionX(),costIconY - 45)
          backSprie:addChild(numLb)

          if enought == false then
            icon:setColor(G_ColorGray)
            numLb:setColor(G_ColorRed)
          end
      end

      local function makeHandler(tag,object)
          PlayEffect(audioCfg.mouseClick)
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              if G_checkClickEnable()==false then
                  do
                      return
                  end
              else
                  base.setWaitTime=G_getCurDeviceMillTime()
              end
              local pCfg = acDragonBFVoApi:getMakePropCfgByIndex(tag)
              local maxNum = acDragonBFVoApi:getMaxMakeNumByIndex(tag)
              if pCfg and maxNum > 0 then
                local function updateCallBack()
                  self:update()
                end
                local function useNumProps(num)
                    acDragonBFVoApi:makeProp(tag,num,updateCallBack)
                end
                smallDialog:showMakePropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,pCfg.reward,useNumProps,maxNum)
              end
          end
      end   
      local makeBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",makeHandler,idx+1,getlocal("activity_dragonBF_make"),fontSize+3)
      makeBtn:setAnchorPoint(ccp(0.5,0.5))
      local makeMenu=CCMenu:createWithItem(makeBtn)
      makeMenu:setPosition(ccp(backSprie:getContentSize().width - 90,costIconY))
      makeMenu:setTouchPriority(-(self.layerNum-1)*20-2)
      backSprie:addChild(makeMenu)
      if makeFlag == false then
        makeBtn:setEnabled(false)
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

function acDragonBFDialog:resetForbidLayer()
   if(self.tv~=nil)then
     local tvX,tvY=self.tv:getPosition()
     local topY=tvY+self.tv:getViewSize().height
     local topHeight=self.bgSize.height-topY
     self.topforbidSp:setContentSize(CCSize(self.bgSize.width,topHeight))
     self.topforbidSp:setPosition(0,topY)
     
     self.bottomforbidSp:setContentSize(CCSizeMake(self.bgSize.width,tvY))

     -- self.topforbidSp:setVisible(true)
     -- self.bottomforbidSp:setVisible(true)
   end
end

function acDragonBFDialog:tick()
end

function acDragonBFDialog:update()
  local acVo = acDragonBFVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      self.tv:setViewSize(CCSizeMake(G_VisibleSizeWidth - 20,self.tvHeight))
      self.tv:reloadData()
      self:resetForbidLayer()
    end
  end
end


function acDragonBFDialog:dispose()
  if self.addJPG ~= nil then
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/acDragonBF_titleBg.jpg")
  end
  self.infoBg = nil
  self.tvHeight = nil
  self.addJPG = nil
  self=nil
end





