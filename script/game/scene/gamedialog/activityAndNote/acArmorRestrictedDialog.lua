acArmorRestrictedDialog=commonDialog:new()

function acArmorRestrictedDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.lastTime = 0

    return nc
end


function acArmorRestrictedDialog:initTableView()
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)

  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 290),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,30))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  self.tv:setMaxDisToBottomOrTop(120)

  local labBkg=LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(42, 26, 10, 10),function()end)
  labBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,170))
  labBkg:setAnchorPoint(ccp(0,1))
  labBkg:setPosition(ccp(20,G_VisibleSizeHeight-85))
  self.bgLayer:addChild(labBkg)

  -- local function showInfo()
  --   local tabStr={"\n",getlocal("activity_jinjiezhuangbei_5"),getlocal("activity_jinjiezhuangbei_4"),getlocal("activity_jinjiezhuangbei_3"),"\n"};
  --   local tabColor={nil,nil,nil,nil,nil}
  --   PlayEffect(audioCfg.mouseClick)
  --   local td=smallDialog:new()
  --   local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
  --   sceneGame:addChild(dialog,self.layerNum+1)
  -- end
  -- local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,nil,nil,0)
  -- menuItemDesc:setScale(0.9)
  -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
  -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
  -- menuDesc:setPosition(ccp(G_VisibleSizeWidth - 100, G_VisibleSizeHeight-160))
  -- self.bgLayer:addChild(menuDesc)

  -- local girlImg=CCSprite:createWithSpriteFrameName("GuideCharacter.png")
  -- girlImg:setAnchorPoint(ccp(0,1))
  -- girlImg:setPosition(ccp(-20,G_VisibleSizeHeight-80))
  -- girlImg:setScale(0.9)
  -- self.bgLayer:addChild(girlImg)


end

function acArmorRestrictedDialog:doUserHandler()
  self:showActivityBg(100)

  -- if(self.panelLineBg) then
  --   self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
  --   self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-120))
  -- end
  -- self:resetPanelLineBgForActivity(2,G_VisibleSizeHeight - 325, nil, true)
  
  local titileH = G_VisibleSizeHeight - 100
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),25)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setPosition(ccp(G_VisibleSizeWidth*0.5, titileH+10))
  self.bgLayer:addChild(timeTime,3)
  local vo = acArmorRestrictedVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      self.timeLb=GetTTFLabel(timeStr,25)
      self.timeLb:setAnchorPoint(ccp(0.5,1))
      self.timeLb:setPosition(G_VisibleSizeWidth*0.5, titileH - 20)
      self.bgLayer:addChild(self.timeLb,3)
      self.timeLb:setColor(G_ColorYellowPro)
  end

  local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-60,90),getlocal("activity_armorRestricted_desc"),25,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setPosition(ccp(30, titileH-140))
  self.bgLayer:addChild(desLabel,5)
end

function acArmorRestrictedDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acArmorRestrictedVoApi:getAcCfg())
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 60,190)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 70, 10, 10),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,180))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(20,10))
    cell:addChild(backSprie)

    local canReward = acArmorRestrictedVoApi:canDraw(idx + 1)
    
    local cellW = G_VisibleSizeWidth - 60
    local sy = backSprie:getContentSize().height-37

    local gsize = 25
    if G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ar" then
        gsize = 20
    elseif G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="fr" then
      gsize = 18
    end

    local priceNum1 = acArmorRestrictedVoApi:getPrice_yuanjia(idx+1)
    local priceLab1=GetTTFLabel(getlocal("activity_armorRestricted_title_price1",{priceNum1}),gsize)
    priceLab1:setAnchorPoint(ccp(0,0.5))
    priceLab1:setPosition(150, 100)
    cell:addChild(priceLab1)
    priceLab1:setColor(G_ColorRed)

    local goldSp1 =CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp1:setAnchorPoint(ccp(0,0.5))
    goldSp1:setPosition(ccp(150+priceLab1:getContentSize().width+10,100))
    -- goldSp1:setScale(1.5)
    cell:addChild(goldSp1)

    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((priceLab1:getContentSize().width  + 30) / line:getContentSize().width)
    line:setAnchorPoint(ccp(0, 0))
    line:setPosition(ccp(135,100))
    cell:addChild(line,2)

    local priceNum2 = acArmorRestrictedVoApi:getPrice_zhekou(idx+1)
    local priceLab2=GetTTFLabel(getlocal("activity_armorRestricted_title_price2",{priceNum2}),gsize)
    priceLab2:setAnchorPoint(ccp(0,0.5))
    priceLab2:setPosition(150, 60)
    cell:addChild(priceLab2)
    priceLab2:setColor(G_ColorGreenNew)

    local goldSp2 =CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp2:setAnchorPoint(ccp(0,0.5))
    goldSp2:setPosition(ccp(150+priceLab2:getContentSize().width+10,60))
    -- goldSp1:setScale(1.5)
    cell:addChild(goldSp2)

    local cy = sy + 22
    local expNum=acArmorRestrictedVoApi:getExpNum(idx+1)
    local titleLabel = GetTTFLabel(getlocal("activity_armorRestricted_title_small",{expNum}),gsize)
    titleLabel:setAnchorPoint(ccp(0,0.5))
    titleLabel:setPosition(ccp(35,cy+2))
    cell:addChild(titleLabel)

    local curN = acArmorRestrictedVoApi:getCurNum(idx+1)
    local maxN = acArmorRestrictedVoApi:getMaxNum(idx+1)
    local labC
    if(curN >= maxN) then
      labC = G_ColorRed
    else
      labC = G_ColorGreenNew
    end

    local proLab2=GetTTFLabel(curN.."/"..maxN,25)
    proLab2:setAnchorPoint(ccp(0,0.5))
    proLab2:setPosition(cellW-proLab2:getContentSize().width-20, cy-40)
    cell:addChild(proLab2)
    proLab2:setColor(labC)

    local proLab3=GetTTFLabel(getlocal("activity_armorRestricted_title_small2"),gsize)
    proLab3:setAnchorPoint(ccp(1,0.5))
    proLab3:setPosition(cellW-proLab2:getContentSize().width - 30, cy-40)
    cell:addChild(proLab3)
    
    
    -- local costGold = cfg.rechange
    -- local desStr = getlocal("activity_easterGift_subDes"..idx.."_ja", {costGold})
    -- local desLabel = GetTTFLabelWrap(desStr,24,CCSizeMake(G_VisibleSizeWidth-120,60),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- desLabel:setAnchorPoint(ccp(0,0))
    -- desLabel:setPosition(ccp(20,10))
    -- backSprie:addChild(desLabel)


    local endY = 20
    local function rewardHandler(tag,object)
      self:getReward(tag)
    end   
    self.rewardBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardHandler,idx + 1,getlocal("buy"),25)
    self.rewardBtn:setAnchorPoint(ccp(0.5,0))
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    backSprie:addChild(rewardMenu)

    if canReward == true then 
      self.rewardBtn:setEnabled(true)
    else
      self.rewardBtn:setEnabled(false)
    end

    local iconSize=100
    local awards = {am={exp=expNum}}
    local rewardItem = FormatItem(awards)
    local iconSp,iconSl= G_getItemIcon(rewardItem[1],nil,true,self.layerNum,showTip)
    iconSp:setAnchorPoint(ccp(0,0))
    iconSp:setPosition(ccp(30,30))
    iconSp:setTouchPriority(-(self.layerNum-1)*20-4)
    cell:addChild(iconSp)
    iconSp:setScale(iconSize/iconSp:getContentSize().width)

    local numBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end);
    local rect=CCSizeMake(iconSp:getContentSize().width-10,25)
    numBkg:setContentSize(rect)
    numBkg:setAnchorPoint(ccp(0,0))
    numBkg:setOpacity(180)
    numBkg:setPosition(5,5)
    iconSp:addChild(numBkg)

    local numLb=GetTTFLabel("x"..rewardItem[1].num,20)
    numLb:setPosition(ccp(iconSp:getContentSize().width-8,4));
    numLb:setAnchorPoint(ccp(1,0));
    numLb:setScale(1/iconSl*1.2)
    iconSp:addChild(numLb)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acArmorRestrictedDialog:getReward(idx)
  local smallD=smallDialog:new()
  local priceNum = acArmorRestrictedVoApi:getPrice_zhekou(idx)
  local expNum=acArmorRestrictedVoApi:getExpNum(idx)
  if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local function touchBuyBoom()
      if playerVoApi:getGems()<priceNum then
        local function buyGems()
          vipVoApi:showRechargeDialog(self.layerNum+1)
        end
        local num=priceNum-playerVoApi:getGems()
        local smallD=smallDialog:new()
        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{priceNum,playerVoApi:getGems(),num}),nil,self.layerNum+1)
        do return end
      end

      local function getRewardCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
          local expNum=acArmorRestrictedVoApi:getExpNum(idx)
          local awards = {am={exp=expNum}}
          if awards and awards then
            local award=FormatItem(awards,true)
            for k,v in pairs(award) do
              G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
            end
            G_showRewardTip(award,true)
            acArmorRestrictedVoApi:afterGetReward(idx)
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
          end
        end
      end
      socketHelper:armorRestricted(idx,getRewardCallback)
    end
    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuyBoom,getlocal("dialog_title_prompt"),getlocal("activity_armorRestricted_cost_lab",{priceNum,expNum}),nil,self.layerNum+1)
  end
end


function acArmorRestrictedDialog:tick()
  -- self.lastTime = self.lastTime + 1
  -- self.timeLb:setString(self.lastTime)
end

function acArmorRestrictedDialog:update()
  local acVo = acArmorRestrictedVoApi:getAcVo()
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

function acArmorRestrictedDialog:dispose()
  -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acArmorRestricted.plist")
  self=nil
end





