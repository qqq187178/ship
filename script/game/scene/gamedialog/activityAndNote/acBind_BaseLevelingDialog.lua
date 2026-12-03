acBind_BaseLevelingDialog=commonDialog:new()

function acBind_BaseLevelingDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function acBind_BaseLevelingDialog:initTableView()
  if self.panelLineBg then
    self.panelLineBg:setVisible(false)
  end

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  -- self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  -- self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 360))
  -- self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 10))
 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 360),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,20))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acBind_BaseLevelingDialog:doUserHandler()
  local backSprie = G_addSp_noPlist(self.bgLayer, "public/acBaseLevelingBkg.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1)})
  local titileH=G_getH(backSprie)

  G_addOneEff(backSprie, ccp(310,125), 10, "acBindBaseLeveling_eff" ,{delay=0.1, scale=1.25})

  local sp=CCSprite:createWithSpriteFrameName("zhu_ji_di_building.png")
  sp:setScale(0.8)
  sp:setAnchorPoint(ccp(0, 0.5))
  sp:setPosition(ccp(5, titileH/2))
  backSprie:addChild(sp,5)

  self.imgSp2=G_addSp(backSprie, ccp(0,0), "acBindBaseLeveling_sg.png", {anchorCcp=ccp(1,0), scale=2, childNum=20})
  local function moveFun()
      self.imgSp2:setPosition(0,0)
  end
  local mvTo=CCMoveTo:create(3,ccp(G_SW+G_getW(self.imgSp2),0))
  local callFunc=CCCallFunc:create(moveFun)
  local seq=CCSequence:createWithTwoActions(mvTo,callFunc)
  self.imgSp2:runAction(CCRepeatForever:create(seq))

  local function touch(tag,object)
    self:openInfo()
  end

  local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(1,1))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(G_getW(backSprie)-15, titileH-5))
  backSprie:addChild(menuDesc,1)
  
  
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),22)
    timeTime:setAnchorPoint(ccp(0.5,1))
    -- timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(400, titileH -15))
    backSprie:addChild(timeTime,3)
local vo = acBind_BaseLevelingVoApi:getAcVo()
if vo then
    local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
    local timeLb=GetTTFLabel(timeStr,20)
    timeLb:setAnchorPoint(ccp(0.5,1))
    timeLb:setPosition(400, titileH - 40)
    backSprie:addChild(timeLb,3)
end

  local descBkg=G_addScale9Sp(backSprie, ccp(280, 5), "acPersonnalCzheckPoint_descBkg.png", CCRect(100, 60, 1, 1), CCSizeMake(353, 136), {anchorCcp=ccp(0,0)} )

  local desLabel = GetTTFLabelWrap(getlocal("activity_baseLeveling_des"),20,CCSizeMake(G_getW(descBkg)-10, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  desLabel:setAnchorPoint(ccp(0,0.5))
  desLabel:setPosition(ccp(5, G_getH(descBkg)*0.5))
  descBkg:addChild(desLabel)


  
end

function acBind_BaseLevelingDialog:openInfo()
  local sd=smallDialog:new()
  local labelTab={"",getlocal("activity_baseLeveling_ruleTip"),"\n",getlocal("activity_baseLeveling_rule_bind")}
  local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25,nil,getlocal("activity_baseLeveling_ruleTitle"))
  sceneGame:addChild(dialogLayer,self.layerNum+1)
  dialogLayer:setPosition(ccp(0,0))

end

function acBind_BaseLevelingDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acBind_BaseLevelingVoApi:getAcCfg())
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 40,125)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local len = SizeOfTable(acBind_BaseLevelingVoApi:getAcCfg())
    local CenterY = 60
    -- local function cellClick(hd,fn,idx)
    -- end
    -- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
    -- backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 116))
    -- backSprie:setAnchorPoint(ccp(0,0))
    -- backSprie:setPosition(ccp(10,4))
    -- cell:addChild(backSprie,1)

    local backSprie = G_addSp(cell, ccp(10,6), "acBindBaseLeveling_cellBkg.png", {anchorCcp=ccp(0,0)})

    local canReward = acBind_BaseLevelingVoApi:checkIfCanRewardById(idx + 1)
    local hadReward = acBind_BaseLevelingVoApi:checkIfHadRewardById(idx + 1)
    

    local needLv = acBind_BaseLevelingVoApi:getNeedCenterLevById(idx + 1)
    G_addSp(backSprie, ccp(40,CenterY), "acBindBaseLeveling_lbBkg.png", {anchorCcp=ccp(0.5,0.5)})

    local lvLabel = GetTTFLabel(getlocal("fightLevel",{needLv}),20)
    lvLabel:setAnchorPoint(ccp(0.5,0.5))
    lvLabel:setPosition(ccp(40,CenterY))
    backSprie:addChild(lvLabel,2)

    if hadReward == true then
      local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      rightIcon:setAnchorPoint(ccp(1,0.5))
      rightIcon:setPosition(ccp(backSprie:getContentSize().width - 10,CenterY))
      backSprie:addChild(rightIcon)
    else
      local function rewardHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)
        self:getReward(tag)
      end   
      local rewardBtn=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",rewardHandler,idx + 1,getlocal("daily_scene_get"),25)
      rewardBtn:setAnchorPoint(ccp(1,0.5))
      local rewardMenu=CCMenu:createWithItem(rewardBtn)
      rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 10,CenterY))
      rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
      backSprie:addChild(rewardMenu)
      if canReward == true then 
        rewardBtn:setEnabled(true)
      else
        rewardBtn:setEnabled(false)
      end
    end
 
    
    local award=FormatItem(acBind_BaseLevelingVoApi:getRewardById(idx+1),true)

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
        local iconScaleX=1
        local iconScaleY=1
        icon = LuaCCSprite:createWithSpriteFrameName(pic,showInfoHandler)
        if icon:getContentSize().width>100 then
          iconScaleX=0.78*100/150
          iconScaleY=0.78*100/150
        else
          iconScaleX=0.78
          iconScaleY=0.78
        end
        G_addSp(backSprie, ccp(100+(k-1)*85 ,CenterY), "blueBg.png", {scale=iconScaleX, anchorCcp=ccp(0,0.5)})
        
        icon:setScaleX(iconScaleX)
        icon:setScaleY(iconScaleY)
        icon:ignoreAnchorPointForPosition(false)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(100+(k-1)*85 ,CenterY))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(icon,1)
        icon:setTag(k)

        if tostring(v.name)~=getlocal("honor") then
          local numLabel=GetTTFLabel("x"..v.num,25)
          numLabel:setAnchorPoint(ccp(1,0))
          numLabel:setPosition(icon:getContentSize().width-10,0)
          icon:addChild(numLabel,1)
          numLabel:setScaleX(1/iconScaleX)
          numLabel:setScaleY(1/iconScaleY)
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

function acBind_BaseLevelingDialog:getReward(id)
  if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local function getRawardCallback(fn,data)
      if base:checkServerData(data)==true then
        if G_checkCanRrefreshAfterRequest(self) then
          local award=FormatItem(acBind_BaseLevelingVoApi:getRewardById(id),true)
          for k,v in pairs(award) do
            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
          end
          G_showRewardTip(award,true)
          acBind_BaseLevelingVoApi:afterGetReward(id)
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
        end
      end
    end
    socketHelper:getBind_baselevelReward(acBind_BaseLevelingVoApi:getNeedCenterLevById(id), getRawardCallback)
  end
end


function acBind_BaseLevelingDialog:tick()
   
end

function acBind_BaseLevelingDialog:update()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
  local acVo = acBind_BaseLevelingVoApi:getAcVo()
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


function acBind_BaseLevelingDialog:dispose()
  self=nil
end





