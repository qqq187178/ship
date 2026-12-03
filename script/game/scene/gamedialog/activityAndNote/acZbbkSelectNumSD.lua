-- 装扮宝库 选择商品购买数量
acZbbkSelectNumSD=newSmallDialog:new()

function acZbbkSelectNumSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.usePropFlag = 1

    G_ap("boatImage/newUI2/newUI_tankFactory")
	return nc
end

function acZbbkSelectNumSD:initContent()
    self.usePropFlag = self.dataTb.usePropFlag or acZbbkVoApi:getCoinUseFlag()
    local checkStr = self.dataTb.checkStr or getlocal("ac_zbbk_lbUseShopProp")
    local shopCfg = self.dataTb.shopCfg
    self.selectNum = self.dataTb.selectMin
    local shopPropInfo = FormatItem(shopCfg.r)[1]
    local price = shopCfg.price

    local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-45),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1), childNum=0})
    -- 可以获得的道具
    local topIconW = 100
    local propIcon = G_getItemIcon(shopPropInfo, topIconW, true, self.layerNum)
    propIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    propIcon:setAnchorPoint(ccp(0.5, 1))
    propIcon:setPosition(ccp(self.dialogWidth/2, self.dialogHeight-70))
    self.bgLayer:addChild(propIcon, 1)
    if shopPropInfo.type == "p" then
        G_showPropDetail2(shopPropInfo.key,propIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
    end

    local numLb = G_addLb(self.bgLayer, ccp(propIcon:getPositionX()+topIconW/2-5, propIcon:getPositionY()-topIconW+5), "x"..shopPropInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
    local nameLb = G_addLb(self.bgLayer, ccp(propIcon:getPositionX(), propIcon:getPositionY()-topIconW-10), shopPropInfo.name, G_getLS(20, 16), {anchorCcp=ccp(0.5, 1), childNum=2})

    local sliderBgPosY = self.dialogHeight-215
    if self.dataTb.shopProp ~= nil then
        sliderBgPosY = sliderBgPosY - 65
    end
    -- slider下面的背景
    local sliderBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, sliderBgPosY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, 125), {anchorCcp=ccp(0.5, 0.5), childNum=2})

    local numBgY = self.dialogHeight - 150
    local sliderY = G_getH(sliderBg)/2

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_lbBkg.png",function()end)
    numBg:setAnchorPoint(ccp(0, 0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(10, sliderY)
    sliderBg:addChild(numBg, 2)

    -- 上部居中显示道具图标 图标下方显示道具名称
    local shopCostProp = self.dataTb.shopProp or acZbbkVoApi:getShopPropInfo()
    local iconSize = 40
    local iconY = 132
    local ownShopItemNum = self.dataTb.shopPropNum or acZbbkVoApi:getAcItemNum(shopCostProp.key)

    -- 礼券的剩余数量
    local itemIcon = G_getItemIcon(shopCostProp, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    itemIcon:setAnchorPoint(ccp(0.5, 0.5))
    itemIcon:setPosition(ccp(330, iconY))
    self.bgLayer:addChild(itemIcon, 1)

    local ownNumLb = G_addLb(self.bgLayer, ccp(itemIcon:getPositionX()+iconSize/2+15, iconY), "x"..ownShopItemNum, 20, {anchorCcp=ccp(0, 0.5), childNum=1})
    
    -- 消耗钻石数量
    -- 钻石图标
    local botIconY = 87
    local gemSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, botIconY), "IconGold.png", {anchorCcp=ccp(1, 0.5), childNum=1})
    gemSp:setScale(40/G_getW(gemSp))

    -- 需要最多的数量
    self.needNumLb = G_addLb(self.bgLayer, ccp(gemSp:getPositionX(), botIconY), self.selectNum*price, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    self.redline = G_addSp(self.needNumLb, ccp(0, G_getH(self.needNumLb)/2-3), "redline.jpg", {anchorCcp=ccp(0, 0.5), scaleX=G_getW(self.needNumLb)/4, scaleY=0.35, tag=51})
    local realCostNum = math.max(0, self.selectNum*price - ownShopItemNum)
    self.realCostLb = G_addLb(self.bgLayer, ccp(self.needNumLb:getPositionX()+G_getW(self.needNumLb)+10, botIconY), realCostNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    -- 选中框
    local function refreshCostShow()
        if self.usePropFlag == 0 then -- 没有礼券
            self.selSp:setOpacity(0)
            self.redline:setOpacity(0)
            self.realCostLb:setVisible(false)
        elseif self.usePropFlag == 1 then
            self.selSp:setOpacity(255)
            self.redline:setOpacity(255)
            self.realCostLb:setVisible(true)
        end
    end
    local checkX = 120
    local function selectFun()
        -- 刷新消耗节点的展示
        if self.usePropFlag == 0 then -- 没有礼券
            self.usePropFlag = 1
        elseif self.usePropFlag == 1 then
            self.usePropFlag = 0
        end
        refreshCostShow()
    end
    self.checkBg = G_addSp(self.bgLayer, ccp(checkX, iconY), "newUI_select2.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.selSp = G_addSp(self.bgLayer, ccp(checkX, iconY), "newUI_select1.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=selectFun, touchNum=3, childNum=2})
    refreshCostShow()
    G_addWrapLb(self.bgLayer, ccp(checkX+G_getW(self.selSp)/2+15, iconY), checkStr, G_getLS(20, 18), 140, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=2})


    -- 购买按钮
    local btnItem
    local btnPic = "newUI_btn5.png"
    local btnStr = getlocal("ac_zzft_lb_btnSet")
    if self.dataTb.btn.pic then
        btnPic = self.dataTb.btn.pic
    end
    if self.dataTb.btn.str then
        btnStr = self.dataTb.btn.str
    end
    if self.dataTb.btn then
        local function confirm()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.selectNum <= 0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
                do return end
            end
            if self.dataTb.confirmFunc then
                self.dataTb.confirmFunc(self.selectNum, self.usePropFlag)
            end
            self:close()
        end
        btnItem = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 20), btnStr, btnPic, btnPic, confirm, {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=6})
    end

    if shopCfg.isBulk == 0 then
        sliderBg:setOpacity(0)
        numBg:setOpacity(0)
        do return end
    end

    -- 选择数量
    local function sliderTouch(handler,object)
        if self.slider then
            self.selectNum = math.floor(self.slider:getValue())

            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..self.dataTb.selectMax)
            end

            -- 消耗数量刷新
            if self.needNumLb and self.realCostLb then
                self.needNumLb:setString(self.selectNum*price)
                self.redline:setScaleX(G_getW(self.needNumLb)/4)

                local realCostNum = math.max(0, self.selectNum*price - ownShopItemNum)
                self.realCostLb:setString(realCostNum)
                self.realCostLb:setPositionX(self.needNumLb:getPositionX()+G_getW(self.needNumLb)+10)
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg3.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro33.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum+1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(self.dataTb.selectMin)
    self.slider=slider

    slider:setMaximumValue(self.dataTb.selectMax)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(315, sliderY)
    slider:setTag(99)
    sliderBg:addChild(slider, 1)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= self.dataTb.selectMax then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= self.dataTb.selectMin then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(1,0.5))
    addSp:setPosition(G_getW(sliderBg)-15,sliderY)
    sliderBg:addChild(addSp, 2)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0,0.5))
    minusSp:setPosition(125, sliderY)
    sliderBg:addChild(minusSp, 2)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)

    slider:setValue(self.dataTb.selectMin)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= self.dataTb.selectMin and valueNum <= self.dataTb.selectMax then
            slider:setValue(valueNum)
        end
    end

    -- 选择数量的展示
    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..self.dataTb.selectMax,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)
end

function acZbbkSelectNumSD:dispose()
    G_rp("boatImage/newUI2/newUI_tankFactory")
    self.layerNum = nil
    self.selectNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end