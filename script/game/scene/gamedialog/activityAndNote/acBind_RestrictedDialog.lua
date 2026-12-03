acBind_RestrictedDialog=commonDialog:new()

function acBind_RestrictedDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.props = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acsuperEquipOff.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acDouble11.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    G_addFlickerPlist()
    return nc
end

--点击tab页签 idx:索引
function acBind_RestrictedDialog:initTableView()
  self.props = acBind_RestrictedVoApi:getDiscountProp()

  local function cellClick(hd,fn,index)
  end
  
  local w = G_VisibleSizeWidth - 20 -- 背景框的宽度
  local backSprie = CCSprite:createWithSpriteFrameName("acsuperEquipOff_bkg.jpg")
  backSprie:setAnchorPoint(ccp(0.5,0))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 325))
  self.bgLayer:addChild(backSprie)


  local girlImg=CCSprite:createWithSpriteFrameName("GuideCharacter.png")
  girlImg:setAnchorPoint(ccp(0,0))
  girlImg:setPosition(ccp(0,0))
  girlImg:setScale(0.9)
  backSprie:addChild(girlImg)

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),28)
  acLabel:setColor(G_ColorYellowPro)
  acLabel:setAnchorPoint(ccp(0.5,1))
  acLabel:setPosition(ccp(backSprie:getContentSize().width-160, 220))
  backSprie:addChild(acLabel)

  local acVo = acBind_RestrictedVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,28)
  messageLabel:setColor(G_ColorYellowPro)
  messageLabel:setAnchorPoint(ccp(0.5,1))
  messageLabel:setPosition(ccp(backSprie:getContentSize().width-160, 170))
  backSprie:addChild(messageLabel)

  local desTv, desLabel = G_LabelTableView(CCSizeMake(300, 120),getlocal("activity_bindrestricted_desc"),25)

  backSprie:addChild(desTv)
  desTv:setPosition(ccp(backSprie:getContentSize().width-310,10))
  desTv:setAnchorPoint(ccp(0.5,0))
  desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
  desTv:setMaxDisToBottomOrTop(100)

  local bottomLb = GetTTFLabelWrap(getlocal("activity_bindrestricted_tip"),24,CCSizeMake(w, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
  bottomLb:setPosition(ccp(G_VisibleSizeWidth/2, 30 + bottomLb:getContentSize().height/2))
  self.bgLayer:addChild(bottomLb)

  local bottomLine=CCSprite:createWithSpriteFrameName("battle_result_line.png")
  bottomLine:setAnchorPoint(ccp(0.5,0.5))
  bottomLine:setScaleX(w/bottomLine:getContentSize().width)
  bottomLine:setPosition(ccp(G_VisibleSizeWidth/2,bottomLb:getPositionY() + bottomLb:getContentSize().height/2 + 25))
  self.bgLayer:addChild(bottomLine)

  local tvH = backSprie:getPositionY() - 5
  local tvY = bottomLine:getPositionY()
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setContentSize(CCSizeMake(backSprie:getContentSize().width, tvH))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 10))
 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,tvH - tvY),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,tvY))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
  
  self.topforbidSp:setPosition(ccp(0,tvH))
  self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, G_VisibleSizeHeight-tvH))
  self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, tvY))
end

function acBind_RestrictedDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    if self.props ~= nil then
      return SizeOfTable(self.props)
    else
      return 1
    end
    
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 20,180)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width - 10, 176))
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setPosition((G_VisibleSizeWidth - 20)/2,4)
    cell:addChild(backSprie,1)

    local backSpriteCenterY = backSprie:getContentSize().height/2
    local propDiscount = self.props[idx + 1]
    local prop=propCfg[propDiscount.id]
    local maxCount = acBind_RestrictedVoApi:getDiscountMaxCountById(propDiscount.id)
    local count = acBind_RestrictedVoApi:getDiscountCountById(propDiscount.id)

    if count > maxCount then
      count = maxCount
    end
    
    if prop == nil then 
      do
        return cell
      end
    end

    -- 点击奖励图标，弹出奖励具体信息框
    local function showInfoHandler(hd,fn,idx)
      if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        local item={name=getlocal(prop.name), pic=prop.icon, num=1, desc=prop.description,iconbg=prop.iconbg}
        if item and item.name and item.pic and item.num and item.desc then
          propInfoDialog:create(sceneGame,item,self.layerNum+1)
        end
      end
    end

    local acIconBg = G_addSp(backSprie,ccp(10, backSpriteCenterY),prop.iconbg,{anchorCcp=ccp(0,0.5)})
    local acIcon = LuaCCSprite:createWithSpriteFrameName(prop.icon,showInfoHandler)
    acIcon:setAnchorPoint(ccp(0,0.5))
    acIcon:setPosition(ccp(10, backSpriteCenterY))
    acIcon:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(acIcon,1)

    local typeIndex = tonumber(acBind_RestrictedVoApi:getAddFlickerPID(propDiscount.id,"p"))
    if typeIndex == 1 then
      G_addRectFlicker2(acIcon,1.4,1.4,3,"y",nil,10)
    elseif typeIndex == 2 then
      G_addRectFlicker2(acIcon,1.4,1.4,2,"p",nil,10)
    else
      G_addRectFlicker2(acIcon,1.4,1.4,2,"b",nil,10)
    end

    local sellIcon = CCSprite:createWithSpriteFrameName("double11_bkg_price.png")
    sellIcon:setAnchorPoint(ccp(0,0.5))
    sellIcon:setPosition(ccp(-10,backSprie:getContentSize().height - 40))
    backSprie:addChild(sellIcon,2)

    local saleNumStr = GetTTFLabel("-"..math.floor(100 - propDiscount.dis*100).."%",25)
    saleNumStr:setAnchorPoint(ccp(0.5,0.5))
    saleNumStr:setPosition(getCenterPoint(sellIcon))
    sellIcon:addChild(saleNumStr)

    local brdSize=25
    if G_isLongLanguage()==true then
        brdSize=20
    end

    local title = GetTTFLabel(getlocal(prop.name),brdSize)
    title:setAnchorPoint(ccp(0,0.5))
    title:setPosition(ccp(120, backSprie:getContentSize().height - 40))
    title:setColor(G_ColorEquipOrange)
    backSprie:addChild(title,2)

    local schedule = GetTTFLabel("("..getlocal("scheduleChapter",{count,maxCount})..")",brdSize)
    schedule:setAnchorPoint(ccp(0,0.5))
    schedule:setPosition(ccp(120 + title:getContentSize().width, title:getPositionY()))
    backSprie:addChild(schedule,3)

    local propDescLb = GetTTFLabelWrap(getlocal(prop.description),brdSize,CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    propDescLb:setAnchorPoint(ccp(0,1))
    propDescLb:setPosition(ccp(120, title:getPositionY() - title:getContentSize().height/2 - 10))
    backSprie:addChild(propDescLb,4)

    local priceX = backSprie:getContentSize().width - 110
    local priceY = 90
    -- 金币图标
    local pricelIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
    pricelIcon:setAnchorPoint(ccp(1,0))
    pricelIcon:setPosition(ccp(priceX,priceY))
    backSprie:addChild(pricelIcon,8)

   
    local propCurrentPrice = math.ceil(prop.gemCost * propDiscount.dis)
    -- 现价
    local priceLabel = GetTTFLabel(tostring(propCurrentPrice),34)
    priceLabel:setAnchorPoint(ccp(0,0))
    priceLabel:setColor(G_ColorYellowPro)
    priceLabel:setPosition(ccp(priceX, priceY))
    backSprie:addChild(priceLabel,9)
    
    priceY = priceY + 40
    -- 金币图标
    local originalIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
    originalIcon:setAnchorPoint(ccp(1,0))
    originalIcon:setPosition(ccp(priceX,priceY))
    backSprie:addChild(originalIcon,5)

    -- 原价
    local originalPriceLabel = GetTTFLabel(tostring(prop.gemCost),26)
    originalPriceLabel:setColor(G_ColorRed)
    originalPriceLabel:setAnchorPoint(ccp(0,0))
    originalPriceLabel:setPosition(ccp(priceX,priceY))
    backSprie:addChild(originalPriceLabel,6)


    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((originalPriceLabel:getContentSize().width  + originalIcon:getContentSize().width + 10) / line:getContentSize().width)
    line:setAnchorPoint(ccp(0, 0))
    line:setPosition(ccp(priceX - originalIcon:getContentSize().width - 5,priceY + 12))
    backSprie:addChild(line,7)

    local function touch1(tag,object)
      if self.tv:getIsScrolled()==true then
        return
      end
      PlayEffect(audioCfg.mouseClick)
      if count >= maxCount then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_bindrestricted_maxNum"),30)
        do return end
      end
      local function touchBuy()
        local function callbackBuyprop(fn,data)
          if base:checkServerData(data)==true then
            --统计购买物品
            statisticsHelper:buyItem(propDiscount.id,propCurrentPrice,1,propCurrentPrice)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{getlocal(prop.name)}),28)
            acBind_RestrictedVoApi:addBuyNum(propDiscount.id, 1)
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
          end              
        end
        socketHelper:buyProc(tag,callbackBuyprop,1, "bindrestricted")
      end
                 
      local function buyGems()
        if G_checkClickEnable()==false then
          do
            return
          end
        end
        activityAndNoteDialog:closeAllDialog()
        vipVoApi:showRechargeDialog(self.layerNum+1)
      end
      if playerVo.gems<tonumber(propCurrentPrice) then
        local num=tonumber(propCurrentPrice)-playerVo.gems
        local smallD=smallDialog:new()
        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(propCurrentPrice),playerVo.gems,num}),nil,self.layerNum+1)
      else
        local smallD=smallDialog:new()
        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("prop_buy_tip",{propCurrentPrice,getlocal(prop.name)}),nil,self.layerNum+1)
      end      
    end

    local menuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touch1,tonumber(prop.sid),getlocal("buy"),30)
    menuItem:setEnabled(true)
    menuItem:setAnchorPoint(ccp(1, 0))
    local menu3=CCMenu:createWithItem(menuItem)
    menu3:setPosition(ccp(backSprie:getContentSize().width - 10, 10))
    menu3:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(menu3,10)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acBind_RestrictedDialog:tick()
end

function acBind_RestrictedDialog:update()
  local acVo = acBind_RestrictedVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false or base.bindActive == 0 then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    else
      if self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
      end
    end
  end
end

function acBind_RestrictedDialog:dispose()
  G_removeFlickerPlist()

  self.props = nil
  self=nil
end





