acBaijiTab1={}

function acBaijiTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.signBgSprite = nil
    self.exchangeItem = nil
    self.progress = nil
    return nc;
end

function acBaijiTab1:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum
    self:initSign()
    self:initExchange()
    return self.bgLayer
end

--初始化签到领奖面板
function acBaijiTab1:initSign()
  local bgPosY = G_VisibleSizeHeight/2 - 20
  if G_isIphone5()==true then
    bgPosY = G_VisibleSizeHeight/2 + 10
  elseif G_isIphoneX() == true then
    bgPosY = G_VisibleSizeHeight/2 + 80
  end
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local bgSprie=CCSprite:create("public/player/playerPhoto_titleBg.png")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  bgSprie:setPosition(ccp(G_VisibleSizeWidth/2,bgPosY))
  self.bgLayer:addChild(bgSprie,1)
  self.signBgSprite = bgSprie
  
  local subTitleBg = CCSprite:createWithSpriteFrameName("ad_activity_boss_header.png")
  subTitleBg:setAnchorPoint(ccp(0.5,1))
  subTitleBg:setPosition(bgSprie:getContentSize().width/2,bgSprie:getContentSize().height+20)
  bgSprie:addChild(subTitleBg,1)

  local fontSize = G_getLS(24,16)
  local subTitle=GetTTFLabelWrap(getlocal("activity_baiji_tab1_sign"),fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
  subTitle:setAnchorPoint(ccp(0.5,0.5))
  subTitle:setPosition(ccp(bgSprie:getContentSize().width/2,bgSprie:getContentSize().height+1))
  bgSprie:addChild(subTitle,2)

  local dayCfg,dayRewardCfg = acBaijiVoApi:getSignIndexAndCfg()
  local dayLabel=GetTTFLabel(getlocal("ac_anniversary2_day",{dayCfg}),fontSize)
  dayLabel:setAnchorPoint(ccp(0.5,0.5))
  dayLabel:setPosition(ccp(bgSprie:getContentSize().width/2,bgSprie:getContentSize().height - 40))
  bgSprie:addChild(dayLabel)
  dayLabel:setColor(G_PropertyColor26)

  local showAward=FormatItem(dayRewardCfg,nil,true)
  if showAward then
    local len = SizeOfTable(showAward)
    local space = 90--一个奖励图标所占的空间
    local startX = bgSprie:getContentSize().width/2 - (space * len)/2
    if len<6 then
        for i=1,len do
            local iconSp,iconScale = G_getItemIcon(showAward[i],space-10,true,self.layerNum,nil,nil,nil,nil,nil,true,nil,nil,nil,true)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(ccp(startX+(i-1)*space + space/2,130))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            bgSprie:addChild(iconSp,1)

            local numBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end)
            numBkg:setContentSize(CCSizeMake(iconSp:getContentSize().width-10,25))
            numBkg:setAnchorPoint(ccp(0,0))
            numBkg:setOpacity(180)
            numBkg:setPosition(5,5)
            iconSp:addChild(numBkg)
        end
    else
        local tv
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return len
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(space,space)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local award = showAward[idx+1]
                local function checkIsScrolled()
                    if tv and tv:getIsScrolled()==true then
                        return false
                    end
                end
                local iconSp,iconScale = G_getItemIcon(award,space-10,true,self.layerNum,checkIsScrolled,nil,nil,nil,nil,true,nil,nil,nil,true)
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(ccp(space/2,space/2))
                iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(iconSp,1)

                local numBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end)
                numBkg:setContentSize(CCSizeMake(iconSp:getContentSize().width-10,25))
                numBkg:setAnchorPoint(ccp(0,0))
                numBkg:setOpacity(180)
                numBkg:setPosition(5,5)
                iconSp:addChild(numBkg)
                return cell
            elseif fn=="ccTouchBegan" then
                isMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                isMoved=true
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(bgSprie:getContentSize().width-80,space),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        tv:setPosition(ccp(40,130-space/2))
        tv:setMaxDisToBottomOrTop(120)
        bgSprie:addChild(tv,1)
    end
  end  

  local function signHandler()
      if G_checkClickEnable()==false then
          do return end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      local function updateAfterSign()
        self:updateSign()
      end
      acBaijiVoApi:doSign(updateAfterSign)
  end
  local canSign = acBaijiVoApi:checkIfCanSign()
  local signItemStr
  if canSign == true then
    signItemStr = getlocal("daily_scene_get")
  else
    if acBaijiVoApi:checkIfInRankTime() == true then
      signItemStr = getlocal("activity_bindcontinueRecharge_over")
    else
      signItemStr = getlocal("activity_hadReward")
    end
  end

  local signItem=GetButtonItem("ac_germancard_btn1.png","ac_germancard_btn11.png","ac_germancard_btn11.png",signHandler,2,signItemStr,G_t8,11)
  local getMenu=CCMenu:createWithItem(signItem)
  getMenu:setPosition(ccp(bgSprie:getContentSize().width/2,40))
  getMenu:setTouchPriority(-(self.layerNum-1)*20-3)
  bgSprie:addChild(getMenu)

  if canSign == true then
    signItem:setEnabled(true)
  else
    signItem:setEnabled(false)
  end
end

--初始化兑换面板
function acBaijiTab1:initExchange()
  local bgPosY = 30
  if G_isIphone5()==true then
    bgPosY = 100
  elseif G_isIphoneX() == true then
    bgPosY = 230
  end
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local bgSprie=CCSprite:create("public/player/playerPhoto_titleBg.png")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  bgSprie:setAnchorPoint(ccp(0.5,0))
  bgSprie:setPosition(ccp(G_VisibleSizeWidth/2,bgPosY))
  self.bgLayer:addChild(bgSprie,2)

  local subTitleBg = CCSprite:createWithSpriteFrameName("ad_activity_boss_header.png")
  subTitleBg:setAnchorPoint(ccp(0.5,1))
  subTitleBg:setPosition(bgSprie:getContentSize().width/2,bgSprie:getContentSize().height+20)
  bgSprie:addChild(subTitleBg,1)

  local fontSize = G_getLS(24,16)
  local subTitle=GetTTFLabelWrap(getlocal("activity_baiji_tab1_exchange"),fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
  subTitle:setAnchorPoint(ccp(0.5,0.5))
  subTitle:setPosition(ccp(bgSprie:getContentSize().width/2,bgSprie:getContentSize().height+1))
  bgSprie:addChild(subTitle,2)


  local cost = acBaijiVoApi:getCostCoupons()
  local tipLb=GetTTFLabelWrap(getlocal("activity_baiji_tab1_exchange_tip",{cost}),fontSize,CCSizeMake(bgSprie:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
  tipLb:setAnchorPoint(ccp(0.5,0.5))
  tipLb:setPosition(ccp(bgSprie:getContentSize().width/2,bgSprie:getContentSize().height - 40))
  bgSprie:addChild(tipLb)
  tipLb:setColor(G_PropertyColor26)



  local curNum = acBaijiVoApi:getCouponCount()
  local cost = acBaijiVoApi:getCostCoupons()

  --225 前面图片 226 数字 227 背景图片  -203
  AddProgramTimer(bgSprie,ccp(bgSprie:getContentSize().width/2,180),225,226,curNum.."/"..cost,"ac_germancard_pro2.png","ac_germancard_pro1.png",227,0.7,0.7,nil,16)
  
  self.progress =tolua.cast(bgSprie:getChildByTag(225),"CCProgressTimer")
  self.progress:setPercentage(math.min(1,curNum/cost) * 100)


  local rewardCfg = acBaijiVoApi:getCouponRewardCfg()
  local showAward=FormatItem(rewardCfg,nil,true)
  if showAward then
    local len = SizeOfTable(showAward)
    local space = 90--一个奖励图标所占的空间
    local startX = bgSprie:getContentSize().width/2 - (space * len)/2
    if len<6 then
        for i=1,len do
            local iconSp,iconScale = G_getItemIcon(showAward[i],space-10,true,self.layerNum,nil,nil,nil,nil,nil,true,nil,nil,nil,true)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(ccp(startX+(i-1)*space + space/2,115))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            bgSprie:addChild(iconSp,1)

            local numBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end)
            numBkg:setContentSize(CCSizeMake(iconSp:getContentSize().width-10,25))
            numBkg:setAnchorPoint(ccp(0,0))
            numBkg:setOpacity(180)
            numBkg:setPosition(5,5)
            iconSp:addChild(numBkg)
        end
    else
        local tv
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return len
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(space,space)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local award = showAward[idx+1]
                local function checkIsScrolled()
                    if tv and tv:getIsScrolled()==true then
                        return false
                    end
                end
                local iconSp,iconScale = G_getItemIcon(award,space-10,true,self.layerNum,checkIsScrolled,nil,nil,nil,nil,true,nil,nil,nil,true)
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(ccp(space/2,space/2))
                iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(iconSp,1)

                local numBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end)
                numBkg:setContentSize(CCSizeMake(iconSp:getContentSize().width-10,25))
                numBkg:setAnchorPoint(ccp(0,0))
                numBkg:setOpacity(180)
                numBkg:setPosition(5,5)
                iconSp:addChild(numBkg)
                return cell
            elseif fn=="ccTouchBegan" then
                isMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                isMoved=true
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(bgSprie:getContentSize().width-80,space),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        tv:setPosition(ccp(40,115-space/2))
        tv:setMaxDisToBottomOrTop(120)
        bgSprie:addChild(tv,1)
    end
  end

  local function exchangeHandler()
      if G_checkClickEnable()==false then
          do return end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      local function updateAfterExchange()
        self:updateExchange()
      end
      acBaijiVoApi:doExchange(updateAfterExchange)
  end
  self.exchangeItem=GetButtonItem("ac_germancard_btn1.png","ac_germancard_btn11.png","ac_germancard_btn11.png",exchangeHandler,2,getlocal("daily_scene_get"),G_t8)
  local getMenu=CCMenu:createWithItem(self.exchangeItem)
  getMenu:setPosition(ccp(bgSprie:getContentSize().width/2,40))
  getMenu:setTouchPriority(-(self.layerNum-1)*20-3)
  bgSprie:addChild(getMenu)

  self:updateExchange()
end

--跨零点刷新
function acBaijiTab1:update()
  if self then
    self:updateSign()
    self:updateExchange()
  end
end

function acBaijiTab1:updateSign()
  if self.signBgSprite then
    self.signBgSprite:removeFromParentAndCleanup(true)
    self.signBgSprite = nil
  end
  if self.bgLayer then
    self:initSign()
  end
end

function acBaijiTab1:updateExchange()
  if self.exchangeItem then
    if acBaijiVoApi:getCanExchangeNum() == 0 then
      self.exchangeItem:setEnabled(false)
    else
      self.exchangeItem:setEnabled(true)
    end
  end
  if self.progress then
    local curNum = acBaijiVoApi:getCouponCount()
    local cost = acBaijiVoApi:getCostCoupons()
    self.progress:setPercentage(math.min(1,curNum/cost) * 100)
    tolua.cast(self.progress:getChildByTag(226),"CCLabelTTF"):setString(curNum.."/"..cost)
  end
end

function acBaijiTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.layerNum=nil
    self.signBgSprite = nil
    self.exchangeItem = nil
    self.progress = nil
    self = nil
end
