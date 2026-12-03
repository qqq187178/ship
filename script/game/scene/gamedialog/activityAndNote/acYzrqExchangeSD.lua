-- 异种入侵 选择商品兑换数量弹板（左边消耗 右边获得）
acYzrqExchangeSD=newSmallDialog:new()

function acYzrqExchangeSD:new(selectCallBack, costProp, gainItem, price)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.callBack = selectCallBack
    nc.buyNum = 1
    nc.price = price
    nc.costProp = costProp
    nc.gainItem = gainItem

	return nc
end

function acYzrqExchangeSD:disposeOther()

end

function acYzrqExchangeSD:initOtherParams(params)
    if params.maxCanBuyNum then
        self.maxCanBuyNum = params.maxCanBuyNum
    end

    if params.exchangeType then
        self.exchangeType = params.exchangeType
    end

    if params.shopIndex then
        self.shopIndex = params.shopIndex
    end

    if params.btnStr then
        self.btnStr = params.btnStr
    end
end

function acYzrqExchangeSD:addSelectContent()
    if self.contentLayer and G_isNull(self.contentLayer) == false then
        self.slider = nil
        self.lbNum = nil
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end
    self.contentLayer = CCLayer:create()
    self.contentLayer:setAnchorPoint(ccp(0,0))
    self.contentLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.contentLayer, 2)

    self.selectMin = 1


    local ownNum
    local leftBuyNum

    if self.exchangeType == "yzrq" then
        ownNum = acYzrqVoApi:getCurPNum()
        leftBuyNum = acYzrqVoApi:getShopLeftNum(self.shopIndex)

        self.selectMax = math.min(leftBuyNum, math.floor(ownNum/self.price))
    end


    -- 滑动条    
    local sliderX, sliderY = self.dialogWidth/2, 165
    local selectNum = 0
    local priceLb

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if priceLb and self.costProp then
                local totalCost = self:getTotalPrice(math.floor(self.slider:getValue()))
                priceLb:setString(totalCost)
            end
            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..self.selectMax)
            end

            if self.lb_cost then
                self.lb_cost:setString(getlocal("fireLand_bloodNum", {self.price*selectNum}))
            end

            if self.lb_get then
                self.lb_get:setString(getlocal("fireLand_bloodNum", {self.gainItem.num*selectNum}))
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-4)
    slider:setIsSallow(true)
    slider:setMinimumValue(self.selectMin)
    self.slider=slider

    slider:setMaximumValue(self.selectMax)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(sliderX, sliderY)
    slider:setTag(99)
    self.contentLayer:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= self.selectMax then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= self.selectMin then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(0.5,0.5))
    addSp:setPosition(self.dialogWidth-80, sliderY)
    self.contentLayer:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-4)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0.5,0.5))
    minusSp:setPosition(80,addSp:getPositionY())
    self.contentLayer:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-4)

    slider:setValue(self.selectMin)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= self.selectMin and valueNum <= self.selectMax then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        -- local numLen = string.len(self.selectMax)
        -- smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(self.dialogWidth/2, sliderY + 50)
    self.contentLayer:addChild(numBg,3)

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..self.selectMax,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    -- 确定按钮
    local function exchangeHandler(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if selectNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
            do return end
        end

        if self.callBack then
            self.callBack(selectNum)
        end

        self:close()
    end

    local btnY = 55
    local btnConfirm = G_addBtn(self.contentLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), self.btnStr, "newUI_btn5.png", "newUI_btn5.png", exchangeHandler, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=3})
    if leftBuyNum then
        btnConfirm:setEnabled(leftBuyNum > 0)
    end

    -- 价格展示
    local nodew = 0
    local costNode=CCNode:create()
    costNode:setAnchorPoint(ccp(0.5, 0.5))
    costNode:setPosition(ccp(self.dialogWidth/2, btnY+40))
    self.contentLayer:addChild(costNode, 1)

    local coinIcon = G_getItemIcon(self.costProp, 40, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    coinIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    coinIcon:setAnchorPoint(ccp(nodew, 0.5))
    coinIcon:setPosition(0, 0)
    costNode:addChild(coinIcon, 1)
    nodew = nodew + 45
    
    priceLb = G_addLb(costNode, ccp(nodew, 0), self.price, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    if ownNum < self.price then
        priceLb:setColor(G_ColorRed)
        -- btnBuy:setEnabled(false)
    end
    nodew = nodew + G_getW(priceLb) 
    costNode:setContentSize(CCSizeMake(nodew,1))

end

-- 当前选中数量的商品需要消耗资源的总量
function acYzrqExchangeSD:getTotalPrice(selectNum)
    local totalCost = 0
    if self.exchangeType == "yzrq" then
        totalCost = selectNum*self.price     
    end

    return totalCost, useDisNum
end

function acYzrqExchangeSD:initContent()
    G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1), childNum=0})
    
    local iconY = self.dialogHeight-135

    -- 箭头
    G_addSp(self.bgLayer, ccp(self.dialogWidth/2, iconY), "newUI_arrow2.png", {scale=0.7, anchorCcp=ccp(0.5,0.5), childNum=1})
        
    -- 消耗物品
    local iconW = 100
    local costIcon = G_getItemIcon(self.costProp, iconW, true, self.layerNum)
    costIcon:setAnchorPoint(ccp(0.5, 0.5))
    costIcon:setPosition(125, iconY)
    costIcon:setTouchPriority(-(self.layerNum-1)*20-2);
    self.bgLayer:addChild(costIcon, 1)
    self.lb_cost = G_addLb(self.bgLayer, ccp(costIcon:getPositionX()+iconW/2-5, costIcon:getPositionY()-iconW/2+5), getlocal("fireLand_bloodNum", {self.price}), G_getLS(20, 18), {anchorCcp=ccp(1, 0), childNum=2})
    -- 获得物品
    local gainIcon = G_getItemIcon(self.gainItem, iconW, true, self.layerNum)
    gainIcon:setAnchorPoint(ccp(0.5, 0.5))
    gainIcon:setPosition(405, iconY)
    gainIcon:setTouchPriority(-(self.layerNum-1)*20-2);
    self.bgLayer:addChild(gainIcon, 1)
    self.lb_get = G_addLb(self.bgLayer, ccp(gainIcon:getPositionX()+iconW/2-5, gainIcon:getPositionY()-iconW/2+5), getlocal("fireLand_bloodNum", {self.gainItem.num}), G_getLS(20, 18), {anchorCcp=ccp(1, 0), childNum=2})

    if self.gainItem.type=="p" then
        G_showPropDetail2(self.gainItem.key,gainIcon,nil,nil,self.layerNum,88,-326,nil,-(self.layerNum-1)*20-3)
    end

    -- 分割线
    G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-230), "newUI_line.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    
    -- 选择数量的部分
    self:addSelectContent()
end