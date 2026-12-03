acArmorStrengDialog=commonDialog:new()

function acArmorStrengDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.goldLab = nil
    self.tuLab = nil
    return nc
end


function acArmorStrengDialog:initTableView()
    local sy = G_VisibleSizeHeight - 360

    local girlSp =CCSprite:createWithSpriteFrameName("GuideCharacter.png")
    girlSp:setAnchorPoint(ccp(0,0.5))
    girlSp:setScale(0.8)
    girlSp:setPosition(ccp(10, sy))
    self.bgLayer:addChild(girlSp)

    local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-260,120),getlocal("activity_armorStreng_desc2"),24,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0.5))
    desLabel:setPosition(ccp(200, sy-60))
    self.bgLayer:addChild(desLabel,5)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 40,sy-220),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setPosition(ccp(20,110))
    self.tv:setAnchorPoint(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)

    local function goBtnHandler(...)
      G_goToDialog("jq",self.layerNum,true)
    end
    local goBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",goBtnHandler,"110",getlocal("activity_armorStreng_btn"),25)
    goBtn:setAnchorPoint(ccp(0.5,0))
    local goMenu=CCMenu:createWithItem(goBtn)
    goMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,20))
    goMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(goMenu)
end

function acArmorStrengDialog:doUserHandler()
  self:showActivityBg(100)
  local titleW = G_VisibleSizeWidth - 20
  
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

  local titileH = backSprie:getContentSize().height
  -- local function touch(tag,object)
  --   self:openInfo()
  -- end
  -- local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  -- menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
  -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  -- menuDesc:setPosition(ccp(titleW - 50, titileH - 20))
  -- backSprie:addChild(menuDesc,1)
  
  
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setColor(G_ColorYellowPro)
  timeTime:setPosition(ccp(titleW * 0.5, titileH -10))
  backSprie:addChild(timeTime,3)
  local vo = acArmorStrengVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(titleW * 0.5, titileH - 50)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
  end

  local desLabel = G_LabelTableView(CCSizeMake(titleW-60,80),getlocal("activity_armorStreng_desc"),25,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,0))
  desLabel:setPosition(ccp(30, titileH-165))
  backSprie:addChild(desLabel,5)

end

-- function acArmorStrengDialog:openInfo()
--   local sd=smallDialog:new()
--   local labelTab={"",getlocal("activity_superEquipOff_info3"),"\n",getlocal("activity_superEquipOff_info2"),"\n",getlocal("activity_superEquipOff_info1")}
--   local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25,nil,getlocal("activity_baseLeveling_ruleTitle"))
--   sceneGame:addChild(dialogLayer,self.layerNum+1)
--   dialogLayer:setPosition(ccp(0,0))

-- end

function acArmorStrengDialog:eventHandler(handler,fn,idx,cel)
  local cellW = G_VisibleSizeWidth - 40
  local cellH = 190
  if fn=="numberOfCellsInTableView" then
    return 2
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(cellW, cellH)--120
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(42, 26, 10, 10),function()end)
    backSprie:setContentSize(CCSizeMake(cellW, 180))--116
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setPosition(ccp(cellW*0.5,10))
    cell:addChild(backSprie)

    local sy = backSprie:getContentSize().height*0.5

    local iconStr = "acArmorStreng_icon.png"
    local goldSp =CCSprite:createWithSpriteFrameName(iconStr)
    goldSp:setAnchorPoint(ccp(0,0.5))
    goldSp:setPosition(ccp(10, sy))
    cell:addChild(goldSp)

    local lab1=GetTTFLabelWrap(getlocal("activity_armorStreng_desc_tv"..(idx+1)),25,CCSize(G_VisibleSizeWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lab1:setAnchorPoint(ccp(0, 0))
    lab1:setPosition(ccp(goldSp:getPositionX()+goldSp:getContentSize().width+10, sy))
    cell:addChild(lab1)

    local addNum = 0
    if idx==0 then
      addNum = acArmorStrengVoApi:getAddNum()
    else
      addNum = acArmorStrengVoApi:getAddExp()*100
    end
    local lab2=GetTTFLabel(getlocal("activity_armorStreng_desc_tv"..(idx+1).."_2",{addNum}),25)
    lab2:setAnchorPoint(ccp(0, 0))
    lab2:setPosition(ccp(lab1:getPositionX(), sy-50))
    lab2:setColor(G_ColorGreenNew)
    cell:addChild(lab2)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acArmorStrengDialog:update()
  local acVo = acArmorStrengVoApi:getAcVo()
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


function acArmorStrengDialog:dispose()
  self=nil
end





