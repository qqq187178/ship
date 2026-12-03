acBaijiTab2={}

function acBaijiTab2:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil   
    self.itemLbTb = nil 
    return nc;

end

function acBaijiTab2:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.itemLbTb = {}
    for i=1,2 do
        local count --道具数量
        local typeSp=CCSprite:createWithSpriteFrameName("acBaiji_item"..i..".png")
        if i == 1 then
            count = acBaijiVoApi:getCouponCount()
            typeSp:setPosition(100,G_VisibleSizeHeight - 350)
        else
            count = acBaijiVoApi:getPointCount()
            typeSp:setPosition(G_VisibleSizeWidth/2+50,G_VisibleSizeHeight - 350)
        end
        self.bgLayer:addChild(typeSp)
        typeSp:setScale(40/typeSp:getContentSize().width)

        local size=G_t5
        if G_isLongLanguage() then
            size=17
        end

        local typeLb = GetTTFLabelWrap(getlocal("activity_baiji_item"..i,{count}),size,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        typeLb:setAnchorPoint(ccp(0,0.5))
        typeLb:setPosition(ccp(typeSp:getPositionX() + 30,typeSp:getPositionY()))
        self.bgLayer:addChild(typeLb)
        self.itemLbTb[i] = typeLb
    end
    self:initTableView()
    return self.bgLayer
end

function acBaijiTab2:initTableView()
  local function callBack(...)
     return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-60,G_VisibleSizeHeight-350 - 30 - 30),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setPosition(ccp(30,30))
  self.bgLayer:addChild(self.tv)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acBaijiTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    local taskData = acBaijiVoApi:getTaskData()
    if taskData then
      return SizeOfTable(taskData)
    end
    return 0
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth-60,140)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local function nilFun(...)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),nilFun)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 135))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(0,5))
    cell:addChild(backSprie,1)

    local taskType = "f"..(idx+1)
    local taskItem = acBaijiVoApi:getTaskData()[taskType]
    if taskItem then
      local taskCfg = acBaijiVoApi:getTaskCfg()[taskType][taskItem.index]
      if taskCfg then
        local fontSize = 20
        local cfgNum = 1
        if taskType == "f2" then
          cfgNum = taskCfg.pa
        end
        local taskName = getlocal("activity_baiji_task_"..taskType,{taskCfg.pa}).."(".. taskItem.cur .."/".. cfgNum ..")"

        local taskNameLb = GetTTFLabelWrap(taskName,fontSize,CCSizeMake(backSprie:getContentSize().width-140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        taskNameLb:setAnchorPoint(ccp(0,0.5))
        taskNameLb:setPosition(ccp(10,backSprie:getContentSize().height - 30))
        backSprie:addChild(taskNameLb)
        taskNameLb:setColor(G_subTitleColor)

        local function canShowIconInfo()
          if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              return true
          end
          return false
        end

        local showAward=FormatItem(taskCfg.reward,nil,true)
        local len = SizeOfTable(showAward)
        local startX = 10
        local space = 75--一个奖励图标所占的空间
        for i=1,len do
            local iconSp,iconScale = G_getItemIcon(showAward[i],space-5,true,self.layerNum,canShowIconInfo,nil,nil,nil,nil,true,nil,18,nil,true)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(ccp(startX+(i-1)*space,40))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(iconSp,1)

            local numBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end)
            numBkg:setContentSize(CCSizeMake(iconSp:getContentSize().width-10,25))
            numBkg:setAnchorPoint(ccp(0,0))
            numBkg:setOpacity(180)
            numBkg:setPosition(5,5)
            iconSp:addChild(numBkg)
        end

        local btnMenu = CCMenu:create()
        if acBaijiVoApi:checkIfInRankTime() == false and acBaijiVoApi:checkIfOneTaskCanGetReward(taskType) == false and acBaijiVoApi:getHighTaskIndex(taskType) > taskItem.index  then
          local function upgradeHandler(tag,object)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              if G_checkClickEnable()==false then
                  do return end
              else
                  base.setWaitTime=G_getCurDeviceMillTime()
              end
              PlayEffect(audioCfg.mouseClick)
              acBaijiVoApi:doUpgradeTask("f"..tag)
            end
          end
          local upItem=GetButtonItem("ac_germancard_btn2.png","ac_germancard_btn22.png","ac_germancard_btn22.png",upgradeHandler,idx+1,getlocal("activity_baiji_task_upgrade"),G_t8)
          local upgradeMenu=CCMenu:createWithItem(upItem)
          upgradeMenu:setTouchPriority(-(self.layerNum-1)*20-2)
          upgradeMenu:setPosition(ccp(backSprie:getContentSize().width - 80,backSprie:getContentSize().height - 40))
          upgradeMenu:setBSwallowsTouches(true)
          backSprie:addChild(upgradeMenu)
        end

        local function getHandler(tag,object)
          if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if acBaijiVoApi:checkIfOneTaskCanGetReward("f"..tag) == true then
              acBaijiVoApi:doGetTaskReward("f"..tag)
            else
              if tag == 1 then
                  activityAndNoteDialog:gotoByTag(6, 4)
              elseif tag == 2 then
                  G_goToDialog("cn",4,true)
              elseif tag == 3 then
                  activityAndNoteDialog:gotoByTag(10, self.layerNum)
              elseif tag == 4 then
                  G_goToDialog("cn",4,true)
              elseif tag == 5 then
                  activityAndNoteDialog:gotoByTag(1, self.layerNum)
              elseif tag == 6 then
                  G_goToDialog("du", 4, true)
              end
            end
          end
        end
        local getItem
        if acBaijiVoApi:checkIfOneTaskCanGetReward(taskType) == true then
            getItem = GetButtonItem("ac_germancard_btn1.png","ac_germancard_btn11.png","ac_germancard_btn11.png",getHandler,idx+1,getlocal("daily_scene_get"),G_t8)
        else
            getItem = GetButtonItem("acBaiji_btn.png","acBaiji_btnDown.png","acBaiji_btnDown.png",getHandler,idx+1,getlocal("activity_heartOfIron_goto"),G_t8)
        end
        local getMenu=CCMenu:createWithItem(getItem)
        getMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        getMenu:setPosition(ccp(backSprie:getContentSize().width - 80,40))
        getMenu:setBSwallowsTouches(true)
        backSprie:addChild(getMenu)
        if acBaijiVoApi:checkIfInRankTime() == true then
          getItem:setEnabled(false)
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

function acBaijiTab2:update()
  if self and self.bgLayer then
    if self.itemLbTb then
      for k,v in pairs(self.itemLbTb) do
        local count
        if k == 1 then
            count = acBaijiVoApi:getCouponCount()
        else
            count = acBaijiVoApi:getPointCount()
        end
        tolua.cast(v,"CCLabelTTF"):setString(getlocal("activity_baiji_item"..k,{count}))
      end
    end
    if self.tv then
      self.tv:reloadData()
    end
  end
end

function acBaijiTab2:dispose()
  self.bgLayer:removeFromParentAndCleanup(true)
  self.bgLayer=nil
  self.tv=nil
  self.layerNum=nil
  self.itemLbTb = nil
  self = nil 
end
