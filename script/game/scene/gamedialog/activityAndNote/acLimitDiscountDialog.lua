acLimitDiscountDialog=commonDialog:new()

function acLimitDiscountDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.props = nil
    self.buySmallDialog = nil
    return nc
end

--点击tab页签 idx:索引
function acLimitDiscountDialog:initTableView()
  self.props = acLimitDiscountVoApi:getDiscountProp()

  local function cellClick(hd,fn,index)
  end
  
  local w = G_VisibleSizeWidth - 20 -- 背景框的宽度
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local backSprie = CCSprite:create("boatImage/mainUi/activity/acLimitDiscount_topBg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  backSprie:setAnchorPoint(ccp(0.5,0))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - backSprie:getContentSize().height - 100))
  self.bgLayer:addChild(backSprie)

  local function cellClick(hd,fn,idx)
  end
  local bgLine = LuaCCScale9Sprite:createWithSpriteFrameName("limitDiscountBoxLine.png",CCRect(54, 54, 2, 2),cellClick)
  bgLine:setAnchorPoint(ccp(0.5,0.5))
  bgLine:setContentSize(CCSizeMake(backSprie:getContentSize().width + 12,backSprie:getContentSize().height + 12))
  bgLine:setPosition(getCenterPoint(backSprie))
  backSprie:addChild(bgLine)

  local function showInfo()
    local tabStr={"\n",getlocal("activity_limitdiscount_info2"),getlocal("activity_limitdiscount_info1"),"\n"}
    local tabColor={}
    PlayEffect(audioCfg.mouseClick)
    local td=smallDialog:new()
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
    sceneGame:addChild(dialog,self.layerNum+1)
  end
  local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
  local infoBtn = CCMenu:createWithItem(infoItem)
  infoBtn:setPosition(ccp(backSprie:getContentSize().width-30, backSprie:getContentSize().height-30))
  infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
  backSprie:addChild(infoBtn)

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),26)
  acLabel:setColor(G_ColorYellowPro)
  acLabel:setAnchorPoint(ccp(0.5,1))
  acLabel:setPosition(ccp(backSprie:getContentSize().width/2, backSprie:getContentSize().height-10))
  backSprie:addChild(acLabel)

  local acVo = acLimitDiscountVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,26)
  messageLabel:setColor(G_ColorYellowPro)
  messageLabel:setAnchorPoint(ccp(0.5,1))
  messageLabel:setPosition(ccp(backSprie:getContentSize().width/2, acLabel:getPositionY() - acLabel:getContentSize().height - 5))
  backSprie:addChild(messageLabel)

  local desTv, desLabel = G_LabelTableView(CCSizeMake(backSprie:getContentSize().width-40, messageLabel:getPositionY() - messageLabel:getContentSize().height - 15),getlocal("activity_limitdiscount_desc"),25)
  -- desLabel:setColor(G_ColorYellowPro)
  backSprie:addChild(desTv)
  desTv:setPosition(ccp(20,10))
  desTv:setAnchorPoint(ccp(0,0))
  desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
  desTv:setMaxDisToBottomOrTop(100)

  local tvH = backSprie:getPositionY() - 23
  if(G_isIphone5()==false and G_isIphoneX() == false)then
    tvH = backSprie:getPositionY() - 13
  end
  local tvY = 30
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, G_VisibleSizeHeight - 105))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 20))
 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,tvH - tvY),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,tvY))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
end

function acLimitDiscountDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    if self.props ~= nil then
      local num = SizeOfTable(self.props)
      return math.ceil(num/2)
    else
      return 1
    end
  elseif fn=="tableCellSizeForIndex" then
    if(G_isIphone5()==false and G_isIphoneX() == false )then
      return  CCSizeMake(G_VisibleSizeWidth - 20,320)
    else
      return  CCSizeMake(G_VisibleSizeWidth - 20,330)
    end
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local cellW = G_VisibleSizeWidth - 20
    local cellH = 330
    if(G_isIphone5()==false and G_isIphoneX() == false)then
      cellH = 320
    end
    local pIndex
    for i=1,2 do
        pIndex = idx * 2 + i
        if pIndex <= SizeOfTable(self.props) then 
          local function cellClick(hd,fn,idx)
          end
          CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
          CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
          local backSprie = CCSprite:create("boatImage/mainUi/activity/acLimitDiscount_itemBg.jpg")
          CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
          CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
          if i == 1 then
            backSprie:setAnchorPoint(ccp(1,1))
            backSprie:setPosition(ccp(cellW/2 - 10,cellH))
          else
            backSprie:setAnchorPoint(ccp(0,1))
            backSprie:setPosition(ccp(cellW/2 + 10,cellH))
          end
          cell:addChild(backSprie,1)
          
          local backSpriteCenterX = backSprie:getContentSize().width/2
          local backSpriteCenterY = backSprie:getContentSize().height/2
          local propDiscount = self.props[pIndex]
          local prop=propCfg[propDiscount.id]
          local maxCount = acLimitDiscountVoApi:getDiscountMaxCountById(propDiscount.id)
          local count = acLimitDiscountVoApi:getDiscountCountById(propDiscount.id)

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

          local acIcon = LuaCCSprite:createWithSpriteFrameName(prop.icon,showInfoHandler)
          acIcon:setAnchorPoint(ccp(0.5,0.5))
          acIcon:setScale(0.8)
          acIcon:setPosition(ccp(backSpriteCenterX, backSpriteCenterY + 50))
          acIcon:setTouchPriority(-(self.layerNum-1)*20-2)
          backSprie:addChild(acIcon,1)

          local title = GetTTFLabelWrap(getlocal(prop.name),24,CCSizeMake(backSprie:getContentSize().width, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
          title:setAnchorPoint(ccp(0.5,1))
          title:setPosition(ccp(backSpriteCenterX, backSprie:getContentSize().height - 6))
          if prop.sid == 1288 then
            title:setColor(G_ColorEquipGreen)
          elseif prop.sid == 1289 then
            title:setColor(G_ColorEquipBlue)
          elseif prop.sid == 1290 then
            title:setColor(G_ColorEquipPurple)
          elseif prop.sid == 1291 then
            title:setColor(G_ColorEquipOrange)
          end
          
          backSprie:addChild(title,2)

          local bottomY = 83

          local schedule = GetTTFLabel(getlocal("activity_limitdiscount_buyLimit",{count,maxCount}),24)
          schedule:setAnchorPoint(ccp(0.5,0))
          schedule:setPosition(ccp(backSpriteCenterX, bottomY + 20))
          backSprie:addChild(schedule)
          schedule:setColor(G_ColorBlue)

          
          
          -- 金币图标
          local originalIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
          originalIcon:setAnchorPoint(ccp(0,0.5))
          originalIcon:setPosition(ccp(55,bottomY));
          backSprie:addChild(originalIcon,5)

          -- 原价
          local originalPriceLabel = GetTTFLabel(tostring(prop.gemCost),22)
          originalPriceLabel:setAnchorPoint(ccp(0,0.5))
          originalPriceLabel:setPosition(ccp(55+originalIcon:getContentSize().width, bottomY))
          backSprie:addChild(originalPriceLabel,6)
          originalPriceLabel:setColor(G_ColorRed)


          local line = CCSprite:createWithSpriteFrameName("redline.jpg")
          line:setScaleX((originalPriceLabel:getContentSize().width  + 10) / line:getContentSize().width)
          line:setAnchorPoint(ccp(0, 0.5))
          line:setPosition(ccp(originalPriceLabel:getPositionX() -5,bottomY))
          backSprie:addChild(line,7)

          local priceIconX = originalPriceLabel:getPositionX() + originalPriceLabel:getContentSize().width+10
          if priceIconX < backSpriteCenterX then
             priceIconX = backSpriteCenterX
          end
          local propCurrentPrice = math.floor(prop.gemCost * propDiscount.dis)
          -- 现价
          local priceLabel = GetTTFLabel(tostring(propCurrentPrice),24)
          priceLabel:setAnchorPoint(ccp(0,0.5))
          priceLabel:setPosition(ccp(priceIconX, bottomY))
          backSprie:addChild(priceLabel,9)

          local function touch1(tag,num)
            if num <= 0 then
              do return end
            end

            local propDiscount2 = self.props[tag]
            local prop2=propCfg[propDiscount2.id]
            local maxCount2 = acLimitDiscountVoApi:getDiscountMaxCountById(propDiscount2.id)
            local count2 = acLimitDiscountVoApi:getDiscountCountById(propDiscount2.id)
            local propCurrentPrice2 = math.floor(prop2.gemCost * propDiscount2.dis)
            local costGem = tonumber(propCurrentPrice2 * num)

            if count2 > maxCount2 then
              count2 = maxCount2
            end

            if count2 >= maxCount2 then
              smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_discount_maxNum"),28)
              do return end
            end

            if count2 + num > maxCount2 then 
              smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_limitdiscount_upMax"),28)
              do return end
            end

            local function touchBuy()
              local function callbackBuyprop(fn,data)
                if base:checkServerData(data)==true then
                  --统计购买物品
                  statisticsHelper:buyItem(prop2.sid,propCurrentPrice2,num,costGem)
                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{getlocal(prop.name)}),28)
                  acLimitDiscountVoApi:addBuyNum(propDiscount2.id, num)
                  local recordPoint = self.tv:getRecordPoint()
                  self.tv:reloadData()
                  self.tv:recoverToRecordPoint(recordPoint)
                end              

              end
              socketHelper:buyProc(prop2.sid,callbackBuyprop,num, "limitdiscount")
            end
                       
            local function buyGems()
              activityAndNoteDialog:closeAllDialog()
              vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            
            if playerVo.gems<costGem then
              local need=costGem-playerVo.gems
              local smallD=smallDialog:new()
              smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{costGem,playerVo.gems,need}),nil,self.layerNum+1)
            else
              local smallD=smallDialog:new()
              smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_limitdiscount_buyPropTip",{costGem,num,getlocal(prop.name)}),nil,self.layerNum+1)
            end      
          end

          local function buyProp(tag,object)
            if self.tv:getIsScrolled()==true then
              return
            end
            PlayEffect(audioCfg.mouseClick)

            local function buyNumProps(num)
                touch1(tag,num)
            end
            local propDiscount1 = self.props[tag]
            local count1 = acLimitDiscountVoApi:getDiscountCountById(propDiscount1.id)
            local maxCount1 = acLimitDiscountVoApi:getDiscountMaxCountById(propDiscount1.id)
            local canBuyNum = maxCount1 - count1
            if canBuyNum > 1 then
              local prop1=propCfg[propDiscount1.id]
              local propCurrentPrice1 = math.floor(prop1.gemCost * propDiscount1.dis)
              local itemData={p={}}
              itemData.p[propDiscount1.id]=1
              local itemTb=FormatItem(itemData,false)
              local costTb = {}
              costTb["gem"] =propCurrentPrice1
              self.buySmallDialog = smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,itemTb[1],costTb,buyNumProps,canBuyNum)
            elseif canBuyNum == 1 then
              buyNumProps(1)
            else
              smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_discount_maxNum"),28)
            end
          end

          local menuItem=GetButtonItem("newBtnRecharge.png","newBtnRecharge.png","newBtnRecharge_Down.png",buyProp,pIndex,getlocal("buy"),34,11)
          menuItem:setEnabled(true)
          menuItem:setAnchorPoint(ccp(0.5, 0.5))
          menuItem:setScale(0.8)

          local menu3=CCMenu:createWithItem(menuItem)
          menu3:setPosition(ccp(backSpriteCenterX, 35))
          menu3:setTouchPriority(-(self.layerNum-1)*20-2)
          backSprie:addChild(menu3,10)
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

function acLimitDiscountDialog:tick()

end

function acLimitDiscountDialog:update()
  local acVo = acLimitDiscountVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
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

function acLimitDiscountDialog:dispose()
  if self.buySmallDialog then
    self.buySmallDialog:close()
    self.buySmallDialog = nil
  end
  CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/acLimitDiscount_topBg.jpg")
  CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/acLimitDiscount_itemBg.jpg")
  self.props = nil
  self=nil
end





