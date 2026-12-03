-- 组装飞艇 选择道具使用数量
acZzftSelectNumSD=newSmallDialog:new()

function acZzftSelectNumSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.selectNum = nil

    G_ap("boatImage/newUI2/newUI_tankFactory")
	return nc
end

function acZzftSelectNumSD:initContent()

    -- slider下面的背景
    local sliderBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-115), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, 110), {anchorCcp=ccp(0.5, 0.5), childNum=1})

    local drawItemInfo = self.dataTb.drawItemInfo

    local numBgY = self.dialogHeight - 150
    local sliderY = G_getH(sliderBg)/2

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_lbBkg.png",function()end)
    numBg:setAnchorPoint(ccp(0, 0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(10, sliderY)
    sliderBg:addChild(numBg, 2)

    -- 上部居中显示道具图标 图标下方显示道具名称
    local iconSize = 40
    local iconY = 92
    local ownItemNum = acZzftVoApi:getAcItemNum(drawItemInfo.key)

    -- 道具的剩余数量
    local itemIcon = G_getItemIcon(drawItemInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    itemIcon:setAnchorPoint(ccp(1, 0.5))
    itemIcon:setPosition(ccp(self.dialogWidth/2 - 5, iconY))
    self.bgLayer:addChild(itemIcon, 1)

    local ownNumLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2 + 5, iconY), "x"..ownItemNum, 20, {anchorCcp=ccp(0, 0.5), childNum=1})

    -- 选择数量
    local selectNum = 0

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())

            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..self.dataTb.selectMax)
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
    minusSp:setPosition(130, sliderY)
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
            if selectNum <= 0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
                do return end
            end
            if self.dataTb.confirmFunc then
                self.dataTb.confirmFunc(selectNum)
            end
            self:close()
        end
        btnItem = GetButtonItem6(btnPic,confirm,btnStr,G_getLS(20,16))
        btnItem:setAnchorPoint(ccp(0.5,0))
        btnItem:setPosition(self.dialogWidth/2, 25)
        local btnMenu = CCMenu:createWithItem(btnItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        self.bgLayer:addChild(btnMenu)
    end

end

function acZzftSelectNumSD:dispose()
    G_rp("boatImage/newUI2/newUI_tankFactory")
    self.layerNum = nil
    self.selectNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end