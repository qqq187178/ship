acOldPlayerBackDialog=commonDialog:new()

function acOldPlayerBackDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.getItem = nil
    self.isReward = nil--是否可以领奖
    return nc
end

--点击tab页签 idx:索引
function acOldPlayerBackDialog:initTableView()
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienTech/alien_tech_image_1.plist")
  
  local bgY = self.bgLayer:getContentSize().height-100
  local centerX = self.bgLayer:getContentSize().width/2
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local backSprie = CCSprite:create("boatImage/mainUi/activity/monthlysignFreeBg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  backSprie:setScaleY((bgY-28)/backSprie:getContentSize().height)
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(centerX,bgY)
  self.bgLayer:addChild(backSprie)


  local function showInfo()
    PlayEffect(audioCfg.mouseClick)
    local tabStr
    local vipLv = acOldPlayerBackVoApi:getNeedVipLvCfg()
    if vipLv > 0 then
      tabStr = {"\n",getlocal("activity_userreturn_info4",{vipLv}),getlocal("activity_userreturn_info3"),getlocal("activity_userreturn_info2",{acOldPlayerBackVoApi:getNeedLvCfg()}),getlocal("activity_userreturn_info1",{acOldPlayerBackVoApi:getIntervalDayCfg()}),"\n"}
    else
      tabStr = {"\n",getlocal("activity_userreturn_info3"),getlocal("activity_userreturn_info2",{acOldPlayerBackVoApi:getNeedLvCfg()}),getlocal("activity_userreturn_info1",{acOldPlayerBackVoApi:getIntervalDayCfg()}),"\n"}
    end
    local td=smallDialog:new()
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
    sceneGame:addChild(dialog,self.layerNum+1)
  end
  local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo)
  local infoBtn = CCMenu:createWithItem(infoItem)
  infoBtn:setPosition(ccp(self.bgLayer:getContentSize().width-60, bgY - 40))
  infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
  self.bgLayer:addChild(infoBtn)

  local rewards = acOldPlayerBackVoApi:getRewardCfg()
  self.isReward = acOldPlayerBackVoApi:canReward()
  
  --界面显示顺序，从下往上
  local startY = 40

  local function touchBg()
  end
  local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("alien_tech_buff_bg.png",CCRect(35,35,1,1),touchBg)
  rewardBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 60,700))
  rewardBg:setAnchorPoint(ccp(0.5, 0))
  rewardBg:setPosition(centerX,startY)
  self.bgLayer:addChild(rewardBg)

  startY = startY + 57
  local btnStr
  if self.isReward == true then
      btnStr = getlocal("daily_scene_get")
  else
      btnStr = getlocal("activity_hadReward")
  end
  local function getReward()
    self:gotoGetReward()
  end
  self.getItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",getReward,nil,btnStr,25,10)
  self.getItem:setAnchorPoint(ccp(0.5,0.5))
  local getBtn=CCMenu:createWithItem(self.getItem)
  getBtn:setTouchPriority(-(self.layerNum-1)*20-5)
  getBtn:setPosition(ccp(centerX,startY))
  self.bgLayer:addChild(getBtn)
  if self.isReward == false then
     self.getItem:setEnabled(false)
  end

  startY = startY + 53

  local lineSP=CCSprite:createWithSpriteFrameName("battle_result_line.png");
  lineSP:setScaleX((self.bgLayer:getContentSize().width - 80)/lineSP:getContentSize().width)
  lineSP:setPosition(centerX,startY)
  self.bgLayer:addChild(lineSP)


  if rewards then
    startY = startY + 300
    local lineSP2=CCSprite:createWithSpriteFrameName("battle_result_line.png");
    lineSP2:setScaleX((self.bgLayer:getContentSize().width - 80)/lineSP2:getContentSize().width)
    lineSP2:setPosition(centerX,startY)
    self.bgLayer:addChild(lineSP2)

    local rewardTitle = GetTTFLabel(getlocal("activity_userreturn_rewardTitle"),26)
    rewardTitle:setAnchorPoint(ccp(0.5,1))
    rewardTitle:setPosition(centerX,startY - 15)
    self.bgLayer:addChild(rewardTitle)
    rewardTitle:setColor(G_ColorYellowPro)

    local h = 1
    local l = 1
    local itemSize = 100
    local sY = startY - rewardTitle:getContentSize().height - 30
    local sX = centerX - (itemSize * 2 + 20 * 1.5)
    
    for i=1,SizeOfTable(rewards) do
      local item = rewards[i]
      if item then
        local itemIcon = G_getItemIcon(item,itemSize,true,self.layerNum,nil,nil,nil,nil,nil,true)
        itemIcon:setAnchorPoint(ccp(0,1))
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-7)
        itemIcon:setPosition(sX + (l - 1) * ( itemSize + 20),sY -  (h - 1) * (itemSize + 20))
        self.bgLayer:addChild(itemIcon)
        l = l + 1 
        if l > 4 then
          h = h + 1
          l = 1
        end
      end
    end
  end

  startY = startY+ 10

  local desTv, desLabel = G_LabelTableView(CCSizeMake(self.bgLayer:getContentSize().width-80, 180),getlocal("activity_userreturn_desc"),25)
  self.bgLayer:addChild(desTv)
  desTv:setAnchorPoint(ccp(0,0))
  desTv:setPosition(ccp(40,startY))
  desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
  desTv:setMaxDisToBottomOrTop(200)

  startY = startY+ 190


  local acVo = acOldPlayerBackVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local tsLabel=GetTTFLabel(timeStr,26)
  tsLabel:setColor(G_ColorYellowPro)
  tsLabel:setAnchorPoint(ccp(0.5,0))
  tsLabel:setPosition(ccp(centerX, startY))
  self.bgLayer:addChild(tsLabel)


  startY = startY + tsLabel:getContentSize().height + 10

  
  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),26)
  acLabel:setColor(G_ColorYellowPro)
  acLabel:setAnchorPoint(ccp(0.5,0))
  acLabel:setPosition(ccp(centerX, startY))
  self.bgLayer:addChild(acLabel)

end

function acOldPlayerBackDialog:gotoGetReward()
  local function callBack( ... )
    self:update()
  end
  acOldPlayerBackVoApi:getReward(callBack)
end

function acOldPlayerBackDialog:tick()

end

function acOldPlayerBackDialog:update()
  local acVo = acOldPlayerBackVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    else
      if self ~= nil and self.getItem ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local isReward = acOldPlayerBackVoApi:canReward()
          if self.isReward ~= isReward then
              self.isReward = isReward
              local lb=tolua.cast(self.getItem:getChildByTag(10),"CCLabelTTF")
              if lb then
                  if self.isReward == false then
                      lb:setString(getlocal("activity_hadReward"))
                      self.getItem:setEnabled(false)
                  else
                      lb:setString(getlocal("daily_scene_get"))
                      self.getItem:setEnabled(true)
                  end
              end
          end
      end
    end
  end
end

function acOldPlayerBackDialog:dispose()
  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienTech/alien_tech_image_1.plist")
  CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienTech/alien_tech_image_1.pvr.ccz")
  
  CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/monthlysignFreeBg.jpg")
  self.getItem = nil
  self.isReward = nil
  self=nil
end










