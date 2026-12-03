acJjzbExchangeSD=newSmallDialog:new()

function acJjzbExchangeSD:new(item,callBack,sliderMax,costItem,sliderMin,itemInfo)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.item = item
    nc.callBack = callBack
    nc.sliderMax = sliderMax
    nc.sliderMin = sliderMin
    nc.costItem = costItem
    nc.itemInfo = itemInfo

    G_ap("public/acRcxl3/acRcxl3")
    return nc
end

function acJjzbExchangeSD:initContent()

    local itemBg=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-285), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.dialogWidth-20, 230), {anchorCcp=ccp(0.5, 0), chilNum=1})

    local costItemBg = G_addSp(itemBg, ccp(40,G_getH(itemBg)/2), "acRcxl3_itemBg.png", {anchorCcp=ccp(0,0.5)})
    local buyItemBg = G_addSp(itemBg, ccp(G_getW(itemBg)-40,G_getH(itemBg)/2), "acRcxl3_itemBg.png", {anchorCcp=ccp(1,0.5)})
    G_addSp(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), "acRcxl3_arrow2.png", {anchorCcp=ccp(0.5,0.5)})

    local coinNum1,coinNum2,buyNum
    local costItem = self.costItem
    local buyItem = self.item
    buyNum = buyItem.num
    self.buyNum = 1

    -- 消耗的物品
    coinNum1 = costItem.num
    local a,b,c = G_addItem(costItemBg, self.layerNum+1, ccp(G_getW(costItemBg)/2,G_getH(costItemBg)/2), 100, self.costItem, {anchorCcp=ccp(0.5,0.5),isShowNum=true,isHideHasNum=true})
    self.coinNumLb1 = c
    
    -- 兑换获得的物品
    local d,e,f = G_addItem(buyItemBg, self.layerNum+1, ccp(G_getW(buyItemBg)/2,G_getH(buyItemBg)/2), 100, self.item, {anchorCcp=ccp(0.5,0.5),isShowNum=true})
    self.buyNumLb = f

    local descLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-50-G_getH(itemBg)-25), getlocal("tender_select_num_title"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    -- 按钮
    local function buyHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.callBack then
            self.callBack(self.buyNum)
        end
        self:close()
    end
    local btnStr = getlocal("daily_lotto_tip_2")
    local btnPic = "newUI_btn6.png"

    local num = acJjzbVoApi:getResolveTimesById(self.itemInfo.index)
    if num >= self.itemInfo.count then -- 免费次数用完了
        btnStr =  getlocal("decompose")
        btnPic = "newUI_btn4.png"
    end

    local buyItem, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2,60), btnStr, btnPic, btnPic, buyHandler, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=3})
    self.buyItem = buyItem
    -- self.btnLb = G_addLb(buyItem, getCenterPoint(buyItem), btnStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})
    -- 消耗的钻石数量
    local nodeW, nodeH = self.dialogWidth, 40
    local costNode = CCNode:create()
    costNode:setAnchorPoint(ccp(0.5, 0.5))
    costNode:setPosition(ccp(self.dialogWidth/2, G_getPy(btnMenu) + G_getH(buyItem)/2 + 20))
    costNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.bgLayer:addChild(costNode, 2)
    self.costNode = costNode

    self.costNode:setVisible(false)


    G_addSp(costNode, ccp(nodeW/2, 20), "IconGold.png", {anchorCcp=ccp(1,0.5), scale=1, childNum=2})
    self.costLb = G_addLb(costNode, ccp(nodeW/2+5, 20), "", G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})
    
    self:refreshCost()

    -- 滑动条
    local function sliderTouch(handler,object) 
        local count = math.floor(object:getValue())  
        self.buyNum = count            
        if self.numLb then
            self.numLb:setString(count)
        end

        if self.coinNumLb1 and coinNum1 then
            self.coinNumLb1:setString("x"..(coinNum1*count))
        end
        if self.buyNumLb and buyNum then
            self.buyNumLb:setString("x"..(buyNum*count))
        end
        
        self:refreshCost()
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setScale(1.1)
    slider:setTouchPriority(-(self.layerNum-1)*20-3)
    slider:setIsSallow(true)
    
    slider:setMinimumValue(self.sliderMin)
    
    slider:setMaximumValue(self.sliderMax)
    
    slider:setValue(self.sliderMin)
    slider:setPosition(ccp(self.dialogWidth/2+70,descLb:getPositionY()-60))
    self.bgLayer:addChild(slider)


    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= self.sliderMin and valueNum <= self.sliderMax then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(1,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-4)
    numBg:setPosition(-55,slider:getContentSize().height/2)
    slider:addChild(numBg)
    
    self.numLb=GetTTFLabel(math.floor(slider:getValue()),G_t5)
    self.numLb:setAnchorPoint(ccp(0.5,0.5))
    self.numLb:setPosition(getCenterPoint(numBg))
    numBg:addChild(self.numLb)
    
    local function touchAdd()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        slider:setValue(slider:getValue()+1);
    end
    
    local function touchMinus()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end

    G_addBtn(slider, self.layerNum, ccp(slider:getContentSize().width+20,slider:getContentSize().height/2), "", "newUI_plusBtn.png", "newUI_plusBtn.png", touchAdd, {anchorCcp=ccp(0,0.5)})
    G_addBtn(slider, self.layerNum, ccp(-15,slider:getContentSize().height/2), "", "newUI_minBtn.png", "newUI_minBtn.png", touchMinus, {anchorCcp=ccp(1,0.5)})

end

function acJjzbExchangeSD:refreshCost()
    local info = self.itemInfo
    local cost = 0
    local num = acJjzbVoApi:getResolveTimesById(info.index)
    if num >= info.count then -- 免费次数用完了
        cost = info.cost * self.buyNum
    elseif self.buyNum <= (info.count-num) then
    else
        local freeTime = math.max(0, info.count-num)
        cost = info.cost * (self.buyNum - freeTime)
    end

    self.costNode:setVisible(cost>0)
    self.costLb:setString("x"..cost)
    self.costLb:setColor(playerVoApi:getGems() >= cost and G_ColorWhite or G_ColorRed)
    self.buyItem:setEnabled(playerVoApi:getGems() >= cost)
end

function acJjzbExchangeSD:disposeOther()
    G_rp("public/acRcxl3/acRcxl3")
end
