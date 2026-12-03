acNlgcTab2=commonDialog:new()

function acNlgcTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    G_ap("public/supplyShop/supplyShopImages")
    return nc
end 

function acNlgcTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acNlgcTab2:updateUI()
    local acVo = acNlgcVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv2 ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          
          local recordPoint2 = self.tv2:getRecordPoint()
          self.tv2:reloadData()
          self.tv2:recoverToRecordPoint(recordPoint2)

          self.eneryLb:setString(acVo.enery)
        end
    end
end

function acNlgcTab2:initTableView()
    local vo=acNlgcVoApi:getAcVo()
    local acVo=acNlgcVoApi:getAcVo()
    local cfg=vo.acCfg

    local backSprite = G_addSp_noPlist(self.bgLayer, "public/acNlgc/acNlgc_bkg_2.jpg", ccp(G_SW/2,G_SH-85), {anchorCcp=ccp(0.5,1), childNum=0})

    local bkgW=backSprite:getContentSize().width
    local bkgH=backSprite:getContentSize().height

    local vo = acNlgcVoApi:getAcVo()

    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-180), getlocal("activity_timeLabel"), G_getLS(22,18), 450, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb),G_SH-180-2), activityVoApi:getActivityTimeStr(vo.st, vo.et), G_getLS(22,18), G_getW(activeTimeLb), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top", isBold=true})

    local desLabel = G_LabelTableView(CCSizeMake(400,70),getlocal("ac_nlgc_tab2_desc",{cfg.discountLimit*100}),G_getLS(20,16),kCCTextAlignmentLeft,ccc3(211,199,92),nil,kCCVerticalTextAlignmentCenter)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    desLabel:setMaxDisToBottomOrTop(50)
    desLabel:setAnchorPoint(ccp(0, 0))
    desLabel:setPosition(ccp(15, 0))
    backSprite:addChild(desLabel,1)

    local propBgSp = G_addScale9Sp(backSprite, ccp(G_getW(backSprite)-10, 10), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(110, 30), {anchorCcp=ccp(1, 0), opacity=255})

    local propIconSp = G_addSp(propBgSp, ccp(0, G_getH(propBgSp)/2), "ac_nlgc_item_icon.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.5})

    local eneryLb = G_addLb(propBgSp, ccp(60, G_getH(propBgSp)/2), vo.enery, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, isBold=true})
    self.eneryLb = eneryLb

    local paramTb = {{cfg.discountLimit*100}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-15, G_SH-180), 4, "ac_nlgc_tab2_info", {touchNum=7,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    self.tvLen2=SizeOfTable(cfg.shop)
    self.tvW2=160
    self.tvH2=180
    local function callBack2(...)
      return self:eventHandler2(...)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(G_SW,G_SH-410-10),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(0,10)
    self.bgLayer:addChild(self.tv2)
    self.tv2:setMaxDisToBottomOrTop(50)

    self:updateUI()
end

function acNlgcTab2:eventHandler2(handler,fn,idx,cel)
  local acVo=acNlgcVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return math.ceil(self.tvLen2/4)
  elseif fn=="tableCellSizeForIndex" then
    return CCSizeMake(G_SW,self.tvH2)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local tw=G_VisibleSizeWidth-20
    local posTb={0,self.tvW2,self.tvW2*2,self.tvW2*3}
    for i=1,4 do
      local ixs=idx*4+i-1
      if ixs<self.tvLen2 then
      else
        return cell
      end

      local cellSp = G_addSp(cell, ccp(posTb[i],self.tvH2/2), "supplyShop_itemBg.png", {anchorCcp=ccp(0, 0.5)})
      self:initCell(cellSp,ixs)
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

function acNlgcTab2:initCell(cell,idx)
    local vo=acNlgcVoApi:getAcVo()
    local cfg=vo.acCfg.shop[idx+1]
    local itemInfo=FormatItem(cfg.r,true,true)[1]
    local buiesNum=vo.times[idx+1]
    local canBuyNum=cfg.limit-buiesNum
    local zheNum=(1-cfg.discount)*100
    local curPrice=math.ceil(cfg.price*cfg.discount)

    local function touch(tag,object)
        if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then

            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.nlgc and self and self.bgLayer then
                    G_dadian2("ac_nlgc_tab2_"..cfg.index,1)
                    acNlgcVoApi:updateData(sData.data.nlgc)
                    FormatItem2(sData.data.nlgc.r,true,true)

                    local costNum=curPrice-self.dkNum
                    playerVoApi:setGems(playerVoApi:getGems()-costNum)

                    self:updateUI()
                end
            end

            local function sureFun(eneryNum,dkNum)
                self.dkNum=dkNum
                socketHelper:nlgc_shop(cfg.index,eneryNum,realSwitchSubTab)
            end
            local minNum=0
            local diamondRatio=vo.acCfg.diamondRatio
            local maxDK=math.ceil(curPrice*vo.acCfg.discountLimit)
            local maxNum=math.min(math.ceil(maxDK/diamondRatio),vo.enery)
            acNlgcVoApi:showBuySD(self.layerNum+1, sureFun, minNum, maxNum, curPrice, diamondRatio, maxDK, itemInfo)
        end
    end

    local icon = G_addItem(cell, self.layerNum, ccp(G_getW(cell)*0.5,G_getH(cell)-80), 90, itemInfo, {anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true})

    local lastNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{canBuyNum,cfg.limit}),20)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(G_getW(cell)*0.5,G_getH(cell)-20)
    cell:addChild(lastNumLb)

    local btnItem1=GetButtonItem6("supplyShop_btn_itemBuy.png",touch)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    btnItem1:setTag(idx+1)
    btnItem1:setPosition(ccp(G_getW(cell)*0.5,0))

    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(0,0)
    cell:addChild(btn1)

    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setScale(1.2)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(0,G_getH(btnItem1)/2)
    btnItem1:addChild(goldIcon,1)

    local costStr2 = GetTTFLabel(curPrice,20)
    costStr2:setAnchorPoint(ccp(0.5,0.5))
    costStr2:setPosition(85,goldIcon:getPositionY())
    btnItem1:addChild(costStr2,1)
    costStr2:setColor(G_ColorGreen)

    if canBuyNum<1 then
        btnItem1:setEnabled(false)
    end

    if zheNum>0 then
        local costStr = GetTTFLabel(cfg.price,18)
        costStr:setAnchorPoint(ccp(0,0.5))
        costStr:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY())
        btnItem1:addChild(costStr,1)
        costStr:setColor(G_ColorRed)

        costStr2:setPosition(G_getPx(costStr)+G_getW(costStr)+2+G_getW(costStr2)/2, goldIcon:getPositionY())

        local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
        rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
        rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
        rline:setAnchorPoint(ccp(0,0.5))
        btnItem1:addChild(rline)

        local sellIcon = CCSprite:createWithSpriteFrameName("ac_double112018_zhe.png")
        sellIcon:setPosition(0,G_getH(cell))
        sellIcon:setScale(0.8)
        sellIcon:ignoreAnchorPointForPosition(false)
        sellIcon:setAnchorPoint(ccp(0,1))
        cell:addChild(sellIcon,10)

        local saleNumStr = GetTTFLabel("-"..zheNum.."%",20)
        saleNumStr:setAnchorPoint(ccp(0.5,0.5))
        saleNumStr:setPosition(sellIcon:getContentSize().width-55,sellIcon:getContentSize().height-20)
        saleNumStr:setRotation(-45)
        sellIcon:addChild(saleNumStr)
    end
end

function acNlgcTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rp("public/supplyShop/supplyShopImages")
end
