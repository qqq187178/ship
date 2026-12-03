accessoryExchangeDialog=commonDialog:new()

function accessoryExchangeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.curTab = 1
    nc.subTabs = nil
    nc.tabNum = 0
    nc.shopData = nil

    return nc
end

function accessoryExchangeDialog:resetTab()

    self.subTabs = {}
    local itemArr = CCArray:create()
    local tabStr = {}
    if(accessoryCfg.unLockPart<5)then
        table.insert(tabStr,"accessoryP8_1.png")
        self.tabNum = 1
    elseif(accessoryCfg.unLockPart<7)then
        table.insert(tabStr,"accessoryP8_1.png")
        table.insert(tabStr,"accessoryP9_1.png")
        self.tabNum = 2
    else
        table.insert(tabStr,"accessoryP8_1.png")
        table.insert(tabStr,"accessoryP9_1.png")
        table.insert(tabStr,"accessoryP10_1.png")
        self.tabNum = 3
    end
    for k,v in pairs(tabStr) do
        local function tabSubClick(tag)
            return self:switchSubTab(tag)
        end
        local tabBtnItem = GetButtonItem4("ladder_tab_btn.png","ladder_tab_btn_down.png",v,tabSubClick,0.5)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:registerScriptTapHandler(tabSubClick)
        tabBtnItem:setTag(k)
        tabBtnItem:setPosition(ccp(tabBtnItem:getContentSize().width*(0.5+(k-1)),56.5))
        self.subTabs[k]=tabBtnItem

        itemArr:addObject(tabBtnItem)
    end
    local tabBtn = CCMenu:createWithArray(itemArr)
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tabBtn:setPosition(0,0)
    self.bgLayer:addChild(tabBtn,3)

    self:switchSubTab(1)

    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-95-2-95-250))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,100))

    local function closeCallBack()
        self:close()
    end
    G_addBottomBackBtn(self.bgLayer,closeCallBack,2,-(self.layerNum-1)*20-5)
end

function accessoryExchangeDialog:doUserHandler()
    self:initBackground()
end

function accessoryExchangeDialog:initBackground()

    local girlSp = CCSprite:createWithSpriteFrameName("acc_shop_girl.png")
    girlSp:setAnchorPoint(ccp(0,1))
    girlSp:setPosition(ccp(20,G_VisibleSizeHeight-90))
    self.bgLayer:addChild(girlSp,2)

    local blueBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_shop_blue_bg.png",CCRect(155,45,1,1),function()end)
    blueBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40-girlSp:getContentSize().width+30,195))
    blueBg:setAnchorPoint(ccp(1,1))
    blueBg:setPosition(ccp(G_VisibleSizeWidth-20,G_VisibleSizeHeight-90-15))
    self.bgLayer:addChild(blueBg,1)

    local aedSize=22
    if G_isLongLanguage() or G_getCurChoseLanguage()=="ja" or G_getCurChoseLanguage()=="ko" then
        aedSize=18
    end
    if G_getCurChoseLanguage()=="ru" then
        aedSize=22
    end
    local descStrTb = {getlocal("accessory_shop_desc_1"),getlocal("accessory_shop_desc_2"),getlocal("accessory_shop_desc_3"),getlocal("accessory_shop_desc_4")}
    local descColorTb = {G_ColorWhite,G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple}
    local desLabel = G_LabelTableView(CCSizeMake(blueBg:getContentSize().width-70,blueBg:getContentSize().height-16),descStrTb,aedSize,kCCTextAlignmentLeft,descColorTb)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(40,8))
    blueBg:addChild(desLabel,5)

    -- local lbMake=CCSizeMake(blueBg:getContentSize().width-70,0)
    -- local lb1=GetTTFLabelWrap(getlocal("accessory_shop_desc_1"),aedSize,lbMake,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- lb1:setAnchorPoint(ccp(0,0))
    -- lb1:setPosition(ccp(40,100))
    -- blueBg:addChild(lb1)
    -- lb1:setColor(G_ColorWhite)

    -- local lb2=GetTTFLabelWrap(getlocal("accessory_shop_desc_2"),aedSize,lbMake,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- lb2:setAnchorPoint(ccp(0,0))
    -- lb2:setPosition(ccp(40,lb1:getPositionY()-lb1:getContentSize().height-5))
    -- blueBg:addChild(lb2)
    -- lb2:setColor(G_ColorEquipGreen)

    -- local lb3=GetTTFLabelWrap(getlocal("accessory_shop_desc_3"),aedSize,lbMake,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- lb3:setAnchorPoint(ccp(0,0))
    -- lb3:setPosition(ccp(40,lb2:getPositionY()-lb2:getContentSize().height-5))
    -- blueBg:addChild(lb3)
    -- lb3:setColor(G_ColorEquipBlue)

    -- local lb4=GetTTFLabelWrap(getlocal("accessory_shop_desc_4"),aedSize,lbMake,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- lb4:setAnchorPoint(ccp(0,0))
    -- lb4:setPosition(ccp(40,lb3:getPositionY()-lb3:getContentSize().height-5))
    -- blueBg:addChild(lb4)
    -- lb4:setColor(G_ColorEquipPurple)

    local posX = G_VisibleSizeWidth-20
    local posY = blueBg:getPositionY()-blueBg:getContentSize().height

    local propNum=accessoryVoApi:getShopPropNum()
    local crystalTypeNum = 0
    if(accessoryCfg.unLockPart<5)then
        crystalTypeNum=1
    elseif(accessoryCfg.unLockPart<7)then
        crystalTypeNum=2
    else
        crystalTypeNum=3
    end
    for i=1,crystalTypeNum do
        local numStr
        local iconName
        local lbTag
        if(i==1)then
            numStr=FormatNumber(propNum["p8"])
            iconName="accessoryP8_1.png"
            lbTag=108
        elseif(i==2)then
            numStr=FormatNumber(propNum["p9"])
            iconName="accessoryP9_1.png"
            lbTag=109
        else
            numStr=FormatNumber(propNum["p10"])
            iconName="accessoryP10_1.png"
            lbTag=110
        end

        local icon=CCSprite:createWithSpriteFrameName(iconName)
        icon:setScale(45/icon:getContentSize().width)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(posX-(crystalTypeNum-i+1)*130,posY-20))
        self.bgLayer:addChild(icon)

        local propLb=GetTTFLabel(numStr,23)
        propLb:setAnchorPoint(ccp(0,0.5))
        propLb:setPosition(ccp(icon:getPositionX()+48,posY-20))
        propLb:setTag(lbTag)
        self.bgLayer:addChild(propLb)
    end

end

function accessoryExchangeDialog:initTableView()
   self.shopData={}
    for i=1,self.tabNum do
        self.shopData[i]={}
    end
    local shopCfg=accessoryCfg.shopItems
    for k,v in pairs(shopCfg) do
        if(v.type==4)then
            if(self.shopData[1])then
                table.insert(self.shopData[1],v)
            end
        elseif(v.type==6)then
            if(self.shopData[2])then
                table.insert(self.shopData[2],v)
            end
        else
            if(self.shopData[3])then
                table.insert(self.shopData[3],v)
            end
        end
    end

    for i=1,self.tabNum do
        local function sortFunc(a,b)
            return a.index<b.index
        end
        table.sort(self.shopData[i],sortFunc)
    end
    local function callback(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callback)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 40,G_VisibleSizeHeight-95-2-95-250-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(20,105)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
end

function accessoryExchangeDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #(self.shopData[self.curTab])
    elseif fn=="tableCellSizeForIndex" then
       self.cellHight = 290
       if G_getCurChoseLanguage() == "cn" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage()=="ja" then
           self.cellHight = 180
       end
        return  CCSizeMake(G_VisibleSizeWidth - 40,self.cellHight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = G_VisibleSizeWidth - 40
        local cellHeight = self.cellHight

        local background=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function () end)
        background:setContentSize(CCSizeMake(cellWidth-10,self.cellHight-6))
        background:setAnchorPoint(ccp(0,0))
        background:setPosition(ccp(5,3))
        cell:addChild(background)

        local fontSize = 23
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ru" then
            fontSize = 20
        end

        local item=self.shopData[self.curTab][idx+1]
        local rewardTb=FormatItem(item.reward)
        if(rewardTb and rewardTb[1])then
            local reward=rewardTb[1]
            local icon=G_getItemIcon(reward,100)
            icon:setPosition(70,self.cellHight/2)
            cell:addChild(icon)

            local nameBg = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
            nameBg:setAnchorPoint(ccp(0,1))
            nameBg:setPosition(icon:getPositionX()+50+10,icon:getPositionY()+50)
            cell:addChild(nameBg)

            local nameLb=GetTTFLabel(reward.name,fontSize)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(10,nameBg:getContentSize().height/2)
            nameLb:setColor(ccc3(205,253,255))
            nameBg:addChild(nameLb)
            if(reward.num>1)then
                local numLb=GetTTFLabel("x"..FormatNumber(reward.num),fontSize)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(icon:getPositionX()+50-7,icon:getPositionY()-50+3))
                numLb:setColor(ccc3(205,253,255))
                cell:addChild(numLb)
            end
            local descLb=GetTTFLabelWrap(getlocal(reward.desc),fontSize-2,CCSizeMake(cellWidth-10-40-230,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0,0.5))
            descLb:setPosition(nameBg:getPositionX(),icon:getPositionY()-35)
            descLb:setColor(ccc3(211,211,211))
            cell:addChild(descLb)
        end
        local iconName
        local price
        local costProp
        for k,v in pairs(item.price) do
            if(k=="p8")then
                iconName="accessoryP8_1.png"
            elseif(k=="p9")then
                iconName="accessoryP9_1.png"
            else
                iconName="accessoryP10_1.png"
            end
            costProp=k
            price=v
        end
        local priceIcon=CCSprite:createWithSpriteFrameName(iconName)
        priceIcon:setScale(40/priceIcon:getContentSize().width)
        priceIcon:setPosition(ccp(cellWidth-130,140))
        cell:addChild(priceIcon)
        local priceLb=GetTTFLabel(FormatNumber(price),fontSize)
        local selfProp=accessoryVoApi:getShopPropNum()
        if(selfProp[costProp]<price)then
            priceLb:setColor(G_ColorRed)
        end
        priceLb:setAnchorPoint(ccp(0,0.5))
        priceLb:setPosition(ccp(priceIcon:getPositionX()+20+5,140))
        cell:addChild(priceLb)
        if(item.gems>0)then
            local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
            gemIcon:setPosition(ccp(priceIcon:getPositionX(),100))
            cell:addChild(gemIcon)
            local gemLb=GetTTFLabel(item.gems,fontSize)
            if(playerVoApi:getGems()<item.gems)then
                gemLb:setColor(G_ColorRed)
            end
            gemLb:setAnchorPoint(ccp(0,0.5))
            gemLb:setPosition(ccp(gemIcon:getPositionX()+20+5,100))
            cell:addChild(gemLb)
        else
            priceIcon:setPositionY(110)
            priceLb:setPositionY(110)
        end
        local function onClickBuy(tag,object)
            if self.tv:getIsScrolled()==true then
                do return end
            end
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            local tab=math.floor(tag/100)
            local index=tag%100
            self:buyItem(tab,index)
        end
        local buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickBuy,self.curTab*100 + idx + 1,getlocal("code_gift"),25)
        buyItem:setScale(0.8)
        local buyBtn=CCMenu:createWithItem(buyItem)
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        buyBtn:setPosition(ccp(cellWidth-80,50))
        cell:addChild(buyBtn)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function accessoryExchangeDialog:refresh()
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    local propNum=accessoryVoApi:getShopPropNum()
    for i=8,10 do
        local lb=tolua.cast(self.bgLayer:getChildByTag(100+i),"CCLabelTTF")
        if(lb)then
            lb:setString(FormatNumber(propNum["p"..i]))
        end
    end
end

function accessoryExchangeDialog:switchSubTab(tabIdx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.subTabs) do
        if k==tabIdx then
            v:setEnabled(false)
            self.curTab=tabIdx
        else
            v:setEnabled(true)
        end
    end
    if self.tv then
        self.tv:reloadData()
    end
end

function accessoryExchangeDialog:tick()
    
end

function accessoryExchangeDialog:buyItem(tab,index)
    local item=self.shopData[tab][index]
    if(item)then
        local price
        local costProp
        local maxBuyNum
        for k,v in pairs(item.price) do
            price=v
            costProp=k
        end
        local costGem=item.gems
        if(costGem>playerVoApi:getGems())then
            GemsNotEnoughDialog(nil,nil,costGem - playerVoApi:getGems(),self.layerNum+1,costGem)
            do return end
        elseif costGem > 0 then
            maxBuyNum = math.floor(playerVoApi:getGems()/costGem)
        end
        local selfProp=accessoryVoApi:getShopPropNum()
        if(selfProp[costProp]<price)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_not_enough_prop_buy",{getlocal("accessory_smelt_"..costProp)}),30)
            do return end
        elseif price > 0 then
            local canBuyNum = math.floor(selfProp[costProp]/price)
            if maxBuyNum == nil or (maxBuyNum and maxBuyNum > canBuyNum) then
                maxBuyNum = canBuyNum
            end
        end

        if maxBuyNum == nil then
            maxBuyNum = 0
        end
        
        if maxBuyNum > 0 then
            
            local function requestCallback()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceShop_buySuccess",{getlocal("accessory_smelt_"..costProp)}),30)
                self:refresh()
            end
            
            local function sureToBuy(buyNum)
                local function onConfirm()
                    accessoryVoApi:buy(item.id,requestCallback,buyNum)
                end
                local costStr=getlocal("accessory_smelt_"..costProp).." x"..FormatNumber(price * buyNum)
                if(costGem>0)then
                    costStr=costStr..","..getlocal("gem").." x"..FormatNumber(costGem * buyNum)
                end
                local rewardTb=FormatItem(item.reward)
                local str=getlocal("accessory_buy_confirm",{costStr,rewardTb[1].name.." x"..FormatNumber(rewardTb[1].num * buyNum)})
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
            end
            local costTb = {}
            costTb["accessoryI_"..costProp]=price
            if costGem > 0 then
                costTb["gem"] = costGem
            end
            local rewardTb=FormatItem(item.reward)
            smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,rewardTb[1],costTb,sureToBuy,maxBuyNum)
        end
    end
end

function accessoryExchangeDialog:dispose()
    self.subTabs = nil
    self.curTab = nil
    self.tabNum = nil
    self.shopData = nil
end
