-- 沙滩小店 选择出售数量
acStxdSelectSellNumSD=newSmallDialog:new()

function acStxdSelectSellNumSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.selectNum = nil

    G_ap("boatImage/newUI2/newUI_tankFactory")
	return nc
end

function acStxdSelectSellNumSD:initContent()
    local topBkg = G_addSp_noPlist(self.bgLayer, "public/acAllianceDinner/ac_ADinner_topBkg.png", ccp(self.dialogWidth*0.5,self.dialogHeight-50), {anchorCcp=ccp(0.5,1), childNum=1})
    -- 线
    G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-243), "newUI_line.png", {anchorCcp=ccp(0.5,0.5), childNum=3})

    local appear = acStxdVoApi:getAppear()
    local isSelfShop = self.dataTb.isSelfShop

    -- 上部居中显示道具图标 图标下方显示道具名称
    local iconSize = 100
    local itemIconSp = G_getItemIcon(self.dataTb.sellItem, iconSize, true, self.layerNum)
    itemIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    itemIconSp:setAnchorPoint(ccp(0.5, 1))
    itemIconSp:setPosition(ccp(self.dialogWidth/2, self.dialogHeight-85))
    self.bgLayer:addChild(itemIconSp, 2)

    -- 出售价格展示
    local price = self.dataTb.sellPrice
    
    -- 出售上限数量提示
    if isSelfShop == false and self.dataTb.shopInfo and self.dataTb.shopInfo.selln then
        local sellLimit = acStxdVoApi:getAcCfg("sellLimit")
        local ln = math.max(0, sellLimit-self.dataTb.shopInfo.selln)
        G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-225), getlocal("ac_stxd_sellMax", {ln}), G_getLS(20, 18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = ccc3(244, 135, 57)})
    end

    -- 选择数量
    local getItemLbTb = {}
    local selectNum = 0

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())

            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..self.dataTb.selectMax)
            end
            if getItemLbTb then
                for k, v in pairs(getItemLbTb) do
                    if v.lb and v.eachNum then
                        v.lb:setString(selectNum*v.eachNum)
                    end
                end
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
    slider:setPosition(self.dialogWidth/2, self.dialogHeight-343)
    slider:setTag(99)
    self.bgLayer:addChild(slider, 1)
  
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
    addSp:setPosition(self.dialogWidth-65,slider:getPositionY())
    self.bgLayer:addChild(addSp, 2)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0,0.5))
    minusSp:setPosition(65,addSp:getPositionY())
    self.bgLayer:addChild(minusSp, 2)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)

    slider:setValue(self.dataTb.selectMin)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= self.dataTb.selectMin and valueNum <= self.dataTb.selectMax then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        -- local numLen = string.len(self.dataTb.selectMax)
        -- smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end


    -- 选择数量的描述
    local numBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, slider:getPositionY() + 48), "newUI_lbBkg.png", CCRect(40,10,2,2), CCSizeMake(200, 34), {anchorCcp=ccp(0.5, 0.5), chilNum=3})

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..self.dataTb.selectMax,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    local btnItem
    local btnPic = "newUI_btn4.png"
    local btnStr = getlocal("confirm")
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
            if selectNum <= 0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
                do return end
            end
            if self.closeCallBack then
                self.closeCallBack(selectNum)
            end
            self:close()
            G_rp("boatImage/newUI2/newUI_tankFactory")
        end
        btnItem = GetButtonItem6(btnPic,confirm,btnStr,G_getLS(20,16))
        btnItem:setAnchorPoint(ccp(0.5,0))
        btnItem:setPosition(self.dialogWidth/2, 30)
        local btnMenu = CCMenu:createWithItem(btnItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        self.bgLayer:addChild(btnMenu)
    end

    -- 可以获得的东西
    if self.dataTb.getItem and btnItem then
        local itemNode=CCNode:create()
        itemNode:setAnchorPoint(ccp(0.5, 0.5))
        itemNode:setPosition(ccp(self.dialogWidth/2, 100))
        self.bgLayer:addChild(itemNode, 4)
        local nodeW = 0

        local iconSize = 40
        for k, v in pairs(self.dataTb.getItem) do
            local itemIcon = G_getItemIcon(v, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            itemIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            itemIcon:setAnchorPoint(ccp(0, 0.5))
            itemIcon:setPosition(ccp(nodeW, 0))
            itemNode:addChild(itemIcon, 1)
            if v.type == "p" then
                G_showPropDetail2(v.key, itemIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
            end

            nodeW = nodeW + iconSize + 5

            local getLb = G_addLb(itemNode, ccp(nodeW, 0), v.num, 20, {anchorCcp=ccp(0,0.5)})
            nodeW = nodeW + G_getW(getLb)

            table.insert(getItemLbTb, {lb=getLb, eachNum=v.num})

            if k < #self.dataTb.getItem then
                nodeW = nodeW + 30
            end
        end
        
        itemNode:setContentSize(CCSizeMake(nodeW,1))
    end
end

function acStxdSelectSellNumSD:dispose()
    self.layerNum = nil
    self.selectNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end