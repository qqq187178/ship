

acDiscountDialog=activityDialog:new()

function acDiscountDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.props = nil
    return nc
end

function acDiscountDialog:initVo(acVo)
  self.acVo = acVo
  self.props = acDiscountVoApi:getDiscountProp()
end

function acDiscountDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    if self.props ~= nil then
      return SizeOfTable(self.props)
    else
      return 1
    end
    
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 40,150)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 146))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(10,4))
    cell:addChild(backSprie,1)

    local backSpriteCenterY = backSprie:getContentSize().height/2
    local propDiscount = self.props[idx + 1]
    local prop=propCfg[propDiscount.id]
    local maxCount = acDiscountVoApi:getDiscountMaxCountById(propDiscount.id)
    local count = acDiscountVoApi:getDiscountCountById(propDiscount.id)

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
      local isShow=prop.isShow
      if isShow and isShow==1 then
          do return end
      end
      if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        local item={name=getlocal(prop.name), pic=prop.icon, num=1, desc=prop.description,iconbg = prop.iconbg}
        if item and item.name and item.pic and item.num and item.desc then
              propInfoDialog:create(sceneGame,item,self.layerNum+1)
        end
      end
    end

    local acIcon
    --local acIcon = LuaCCSprite:createWithSpriteFrameName(prop.icon,showInfoHandler)
    local name,pic,desc,id,index,eType,equipId,bgname=getItem(propDiscount.id,"p")
    local reward={name=name,num=1,pic=pic,desc=desc,id=id,type="p",index=index,key=propDiscount.id,eType=eType,equipId=equipId,iconbg =prop.iconbg}
    local acIcon = G_getItemIcon(reward,100,true,self.layerNum+1)
    acIcon:setAnchorPoint(ccp(0,0.5))
    acIcon:setScale(90/acIcon:getContentSize().width)
    acIcon:setPosition(ccp(10, backSpriteCenterY + 10))
    backSprie:addChild(acIcon,1)
    -- 判断图标是否需要背景
    if prop.iconbg and prop.iconbg~="" then
        local iconBg = CCSprite:createWithSpriteFrameName(prop.iconbg)
        iconBg:setScale(acIcon:getContentSize().width/iconBg:getContentSize().width)
        iconBg:setPosition(getCenterPoint(acIcon))
        acIcon:addChild(iconBg,-1)
    end

    local schedule = GetTTFLabel(getlocal("scheduleChapter",{count,maxCount}),26)
    schedule:setAnchorPoint(ccp(0.5,0))
    schedule:setPosition(ccp(55, 7))
    backSprie:addChild(schedule,4)

    local ddSize=25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        ddSize=20
    end
    local title = GetTTFLabelWrap(getlocal(prop.name),ddSize,CCSizeMake(backSprie:getContentSize().width - 300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    title:setAnchorPoint(ccp(0,1))
    title:setPosition(ccp(120, 126))
    title:setColor(G_ColorGreen)
    backSprie:addChild(title,2)
    
    local bottomY = 30
    -- 金币图标
    local originalIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
    originalIcon:setAnchorPoint(ccp(0,0))
    originalIcon:setPosition(ccp(120,bottomY));
    backSprie:addChild(originalIcon,5)

    -- 原价
    local originalPriceLabel = GetTTFLabel(tostring(prop.gemCost),26)
    originalPriceLabel:setAnchorPoint(ccp(0,0))
    originalPriceLabel:setPosition(ccp(150, bottomY))
    backSprie:addChild(originalPriceLabel,6)


    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((originalPriceLabel:getContentSize().width  + 40) / line:getContentSize().width)
    line:setAnchorPoint(ccp(0, 0))
    line:setPosition(ccp(115,bottomY + 12))
    backSprie:addChild(line,7)

    local priceIconX = 170 + originalPriceLabel:getContentSize().width
    -- 金币图标
    local pricelIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
    pricelIcon:setAnchorPoint(ccp(0,0))
    -- pricelIcon:setPosition(ccp(priceIconX,bottomY));
    pricelIcon:setPosition(ccp(240,bottomY));
    backSprie:addChild(pricelIcon,8)

   
    local propCurrentPrice = math.ceil(prop.gemCost * propDiscount.dis)
    -- 现价
    local priceLabel = GetTTFLabel(tostring(propCurrentPrice),34)
    priceLabel:setAnchorPoint(ccp(0,0))
    -- priceLabel:setPosition(ccp(priceIconX + 30, bottomY - 4))
    priceLabel:setPosition(ccp(240+pricelIcon:getContentSize().width, bottomY - 4))
    backSprie:addChild(priceLabel,9)

    local function sureToBuy(tag)
      if self.tv:getIsScrolled()==true then
        return
      end
                 
      PlayEffect(audioCfg.mouseClick)
      if count >= maxCount then
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("activity_discount_maxNum")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,tabColor)
        sceneGame:addChild(dialog,self.layerNum+1)
        do return end
      end
      local function touchBuy()
        local function callbackBuyprop(fn,data)
          if base:checkServerData(data)==true then
            --统计购买物品
            statisticsHelper:buyItem(propDiscount.id,propCurrentPrice,1,propCurrentPrice)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{getlocal(prop.name)}),28)
            acDiscountVoApi:addBuyNum(propDiscount.id, 1)
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
          end              

        end
        socketHelper:buyProc(tag,callbackBuyprop,1, "discount")
      end
                 
      local function buyGems()
        if G_checkClickEnable()==false then
          do
            return
          end
        end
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


    local function touch1(tag,object)
      sureToBuy(tag)
    end

    local menuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touch1,tonumber(prop.sid),getlocal("buy"),30)
    menuItem:setEnabled(true)
    menuItem:setAnchorPoint(ccp(1, 0))
    local menu3=CCMenu:createWithItem(menuItem)
    menu3:setPosition(ccp(backSprie:getContentSize().width - 10, 10))
    menu3:setTouchPriority(-(self.layerNum-1)*20-2);
    backSprie:addChild(menu3,10)
    
    local discountLabel = GetTTFLabel(getlocal("activity_discount_buyGemsDiscount",{math.floor(100 - propDiscount.dis*100)}),ddSize)
    discountLabel:setColor(G_ColorYellowPro)
    discountLabel:setAnchorPoint(ccp(1,1))
    -- discountLabel:setPosition(ccp(backSprie:getContentSize().width - 10 - menuItem:getContentSize().width, 126))
    discountLabel:setPosition(ccp(backSprie:getContentSize().width - 20, 126))
    backSprie:addChild(discountLabel,3)


    local btnTb={}
    table.insert(btnTb,{name=getlocal("buy"),tag=tonumber(prop.sid),callback=sureToBuy})
    local function isShow()
      if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          return true
      end
      return false
    end
    local touchSp = G_showPropDetail(propDiscount.id,btnTb,isShow,self.layerNum + 1)
    if touchSp then
      touchSp:setTouchPriority(-(self.layerNum-1)*20-2)
      touchSp:setScale(90/touchSp:getContentSize().width)
      touchSp:setAnchorPoint(ccp(0,0.5))
      touchSp:setPosition(10,backSpriteCenterY + 10)
      backSprie:addChild(touchSp,2)
    else
      acIcon:setTouchPriority(-(self.layerNum-1)*20-2)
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

function acDiscountDialog:tick()

end

function acDiscountDialog:update()
  local acVo = acDiscountVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    end
  end
end

function acDiscountDialog:dispose()
  self.acVo = nil
  self=nil
end





