acSuperEquipEventDialog=commonDialog:new()

function acSuperEquipEventDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.lastTime = 0

    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSuperEquipEvent.plist")
    return nc
end


function acSuperEquipEventDialog:initTableView()
  -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWarImage.plist")
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)

  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 360),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,30))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  self.tv:setMaxDisToBottomOrTop(120)

  local function nilFunc()
  end
  local labBkg=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20, 20, 10, 10),nilFunc)
  labBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,220))
  labBkg:setAnchorPoint(ccp(0,0))
  labBkg:setPosition(ccp(30,G_VisibleSizeHeight-330))
  self.bgLayer:addChild(labBkg)

  local function showInfo()
    local tabStr={"\n",getlocal("activity_jinjiezhuangbei_5"),getlocal("activity_jinjiezhuangbei_4"),getlocal("activity_jinjiezhuangbei_3"),"\n"};
    local tabColor={nil,nil,nil,nil,nil}
    PlayEffect(audioCfg.mouseClick)
    local td=smallDialog:new()
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
    sceneGame:addChild(dialog,self.layerNum+1)
  end
  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,nil,nil,0)
  menuItemDesc:setScale(0.9)
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
  menuDesc:setPosition(ccp(G_VisibleSizeWidth - 100, G_VisibleSizeHeight-160))
  self.bgLayer:addChild(menuDesc)

  local girlImg=CCSprite:createWithSpriteFrameName("GuideCharacter.png")
  girlImg:setAnchorPoint(ccp(0,1))
  girlImg:setPosition(ccp(-20,G_VisibleSizeHeight-80))
  girlImg:setScale(0.9)
  self.bgLayer:addChild(girlImg)


end

function acSuperEquipEventDialog:doUserHandler()
  if(self.panelLineBg) then
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
    self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-120))
  end
  -- self:resetPanelLineBgForActivity(2,G_VisibleSizeHeight - 325, nil, true)
  
  local titileH = G_VisibleSizeHeight - 100
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),30)
  timeTime:setAnchorPoint(ccp(0,1))
  timeTime:setPosition(ccp(280, titileH - 20))
  self.bgLayer:addChild(timeTime,3)
  local vo = acSuperEquipEventVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      self.timeLb=GetTTFLabel(timeStr,25)
      self.timeLb:setAnchorPoint(ccp(0,1))
      self.timeLb:setPosition(200, titileH - 60)
      self.bgLayer:addChild(self.timeLb,3)
      self.timeLb:setColor(G_ColorYellowPro)
  end

  local desLabel = G_LabelTableView(CCSizeMake(400,60),getlocal("activity_jinjiezhuangbei_6"),25,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,1))
  desLabel:setPosition(ccp(200, titileH-160))
  self.bgLayer:addChild(desLabel,5)

  local desLabel2 = G_LabelTableView(CCSizeMake(400,30),getlocal("activity_jinjiezhuangbei_7"),25,kCCTextAlignmentLeft,G_ColorRed)
  desLabel2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel2:setMaxDisToBottomOrTop(70)
  desLabel2:setAnchorPoint(ccp(0,1))
  desLabel2:setPosition(ccp(200, titileH-210))
  self.bgLayer:addChild(desLabel2,5)

end

function acSuperEquipEventDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acSuperEquipEventVoApi:getAcCfg())
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 60,200)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,180))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(20,10))
    cell:addChild(backSprie)

    local canReward = acSuperEquipEventVoApi:canDraw(idx + 1)
    local hadReward = acSuperEquipEventVoApi:isDrawed(idx + 1)
    local cfg = acSuperEquipEventVoApi:getCfgById(idx+1)
    
    local cellW = G_VisibleSizeWidth - 60
    local sy = backSprie:getContentSize().height-37
    local function nilFunc( ... )
    end
    local subTitleSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(30, 22, 1, 1),nilFunc)
    subTitleSp:setContentSize(CCSizeMake(380,44))
    subTitleSp:setAnchorPoint(ccp(0,0))
    subTitleSp:setPosition(ccp(20,sy))
    cell:addChild(subTitleSp)
    subTitleSp:setVisible(false)

    local gsize = G_getLS(25,16)
    local cy = sy + subTitleSp:getContentSize().height*0.5
    local targetNum = acSuperEquipEventVoApi:getTargetNumByIdx(idx+1)
    local titleLabel = GetTTFLabel(getlocal("activity_jinjiezhuangbei_0",{targetNum}),gsize)
    titleLabel:setAnchorPoint(ccp(0,0.5))
    titleLabel:setPosition(ccp(35,cy))
    cell:addChild(titleLabel)

    local titleLabel2 = acSuperEquipEventVoApi:getTitleStrByIdx(idx+1)
    titleLabel2:setAnchorPoint(ccp(0,0.5))
    titleLabel2:setPosition(ccp(titleLabel:getContentSize().width+35,cy))
    cell:addChild(titleLabel2)

    local curN = acSuperEquipEventVoApi:getNumByIdx(idx+1)
    local maxN = targetNum
    local labC
    if(curN >= maxN) then
      labC = G_ColorGreenNew
    else
      labC = G_ColorRed
    end

    local proLab=GetTTFLabel(getlocal("activity_jinjiezhuangbei_2"),gsize)
    proLab:setAnchorPoint(ccp(0,0.5))
    proLab:setPosition(cellW-proLab:getContentSize().width, cy)
    cell:addChild(proLab)
    proLab:setColor(labC)

    local proLab2=GetTTFLabel(curN.."/"..maxN,25)
    proLab2:setAnchorPoint(ccp(0,0.5))
    proLab2:setPosition(cellW-proLab2:getContentSize().width, cy)
    cell:addChild(proLab2)
    proLab2:setColor(labC)

    local proLab3=GetTTFLabel(getlocal("activity_jinjiezhuangbei_1"),gsize)
    proLab3:setAnchorPoint(ccp(1,0.5))
    proLab3:setPosition(cellW-proLab2:getContentSize().width - 10, cy)
    cell:addChild(proLab3)
    
    
    -- local costGold = cfg.rechange
    -- local desStr = getlocal("activity_easterGift_subDes"..idx.."_ja", {costGold})
    -- local desLabel = GetTTFLabelWrap(desStr,24,CCSizeMake(G_VisibleSizeWidth-120,60),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- desLabel:setAnchorPoint(ccp(0,0))
    -- desLabel:setPosition(ccp(20,10))
    -- backSprie:addChild(desLabel)


    local endY = 20
    if hadReward == true then
      local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      rightIcon:setAnchorPoint(ccp(0.5,0))
      rightIcon:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
      backSprie:addChild(rightIcon)
      proLab:setVisible(true)
      proLab2:setVisible(false)
      proLab3:setVisible(false)
    else
      proLab:setVisible(false)
      proLab2:setVisible(true)
      proLab3:setVisible(true)
      if canReward == true then 
        local function rewardHandler(tag,object)
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          else
            return false
          end
          PlayEffect(audioCfg.mouseClick)
          self:getReward(tag)
        end   
        self.rewardBtn=GetButtonItem("TaskBtnGet.png","TaskBtnGet_Down.png","TaskBtnGet_Down.png",rewardHandler,idx + 1,nil,nil)
        self.rewardBtn:setAnchorPoint(ccp(0.5,0))
        local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
        rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
        rewardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(rewardMenu)
      else
        local function goHandler(tag,object)
          if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            G_goToDialog2New("superEquip",self.layerNum+1)
          end
        end   
        self.goBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",goHandler,idx + 1,getlocal("activity_heartOfIron_goto"),25)
        self.goBtn:setAnchorPoint(ccp(0.5,0))
        local goMenu=CCMenu:createWithItem(self.goBtn)
        goMenu:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
        goMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(goMenu)
      end
    end

    local curRewardList = FormatItem(cfg,true)
    local rewardVd = self:initRewarListDialog(curRewardList,idx+1);
    rewardVd:setAnchorPoint(ccp(0,0))
    rewardVd:setPosition(ccp(20,20))
    cell:addChild(rewardVd)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acSuperEquipEventDialog:initRewarListDialog(curRewardList,index)
    local function touch()
        
    end
    local sw = 380
    local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(42, 26, 10, 10),touch)
    rewardBg:setContentSize(CCSizeMake(sw,110))
    -- rewardBg:setVisible(false)
    rewardBg:setPosition(ccp(0,0))
    rewardBg:setAnchorPoint(ccp(0,0))
    local function callBack2(handler,fn,idx,cell)
        return self:eventHandler2(handler,fn,idx,cell,curRewardList,index)
    end
    -- self.layerNum=self.layerNum+1
    local hd2= LuaEventHandler:createHandler(callBack2)
    local tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(sw-20,125),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    tv:setAnchorPoint(ccp(0,1))
    tv:setPosition(ccp(8,-5))
    rewardBg:addChild(tv,self.layerNum)
    -- self.layerNum=self.layerNum+1
    return rewardBg
end

function acSuperEquipEventDialog:eventHandler2(handler,fn,idx,cel,curRewardList,index)

    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(curRewardList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(110,120)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rewardItem = curRewardList[idx+1]
        if rewardItem then 
            local function showTip()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                  return true
                else
                  return false
                end
            end
            local iconSize=90
            local iconSp,iconSl= G_getItemIcon(rewardItem,nil,true,self.layerNum,showTip)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(ccp(10,10))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-4)
            cell:addChild(iconSp)
            iconSp:setScale(iconSize/iconSp:getContentSize().width)

            local numLb=GetTTFLabel("x"..FormatNumber(rewardItem.num),20)
            numLb:setPosition(ccp(iconSp:getContentSize().width-8,4));
            numLb:setAnchorPoint(ccp(1,0));
            numLb:setScale(1/iconSl*1.2)
            iconSp:addChild(numLb)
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

function acSuperEquipEventDialog:getReward(idx)
  if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local function getRewardCallback(fn,data)
      local ret,sData=base:checkServerData(data)
      if ret==true then
        local cfg = acSuperEquipEventVoApi:getCfgById(idx)
        if cfg and cfg then
          local award=FormatItem(cfg,true)
          for k,v in pairs(award) do
            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
          end
          G_showRewardTip(award,true)
          -- acEasterGiftVoApi:afterGetReward(id)
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
        end
      end
    end
    socketHelper:acSuperEquip(idx,getRewardCallback)
  end
end


function acSuperEquipEventDialog:tick()
  -- self.lastTime = self.lastTime + 1
  -- self.timeLb:setString(self.lastTime)
end

function acSuperEquipEventDialog:update()
  local acVo = acSuperEquipEventVoApi:getAcVo()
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

function acSuperEquipEventDialog:dispose()
  -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acSuperEquipEvent.plist")
  self=nil
end





