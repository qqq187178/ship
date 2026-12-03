-- 机甲芯片改造 程式分解数量选择弹板
mechaProTransSD=newSmallDialog:new()

function mechaProTransSD:new(proId, callBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.proId = proId
    nc.callBack = callBack

	return nc
end

function mechaProTransSD:disposeOther()

end

function mechaProTransSD:addSelectContent()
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
    local maxExchangeNum = mechaVoApi:getPrLeftCount(self.proId)
    self.selectMax = math.max(1, maxExchangeNum)

    -- 滑动条    
    local bgH = 130
    local sliderX, sliderY = self.dialogWidth/2, self.dialogHeight-325
    local selectNum = 0
    local priceLb

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if priceLb and self.getProp then
                priceLb:setString(self.getProp.num * selectNum)
            end

            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..self.selectMax)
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
    addSp:setPosition(self.dialogWidth/2+185, sliderY)
    self.contentLayer:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-4)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0.5,0.5))
    minusSp:setPosition(self.dialogWidth/2-185, sliderY)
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
    numBg:setPosition(self.dialogWidth/2, sliderY + 35)
    self.contentLayer:addChild(numBg,3)

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..self.selectMax,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    self.lbNum:setColor(ccc3(200, 217, 233))
    numBg:addChild(self.lbNum,2)

    -- 分解按钮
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

        local function refreshFunc(sData)
            if G_checkCanRrefreshAfterRequest(self) == true then
                if self.callBack then
                    self.callBack()
                end
                self:addSelectContent()

                if G_isNull(self.numLb) == false then
                    self.numLb:setString("x"..FormatNumber(self.selectMax))
                end
            end
        end

        if true then -- 分解确认提示
            local function confirm()
                local temp = {}
                temp[self.proId] = selectNum
                mechaVoApi:destoryPr(temp, refreshFunc)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("mechaCR_tip_destroyGet",{selectNum, self.getProp.name, self.getProp.num*selectNum}),nil,self.layerNum+1)
        end
    end

    local btnY = 45
    local btnBuy = G_addBtn(self.contentLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("decompose"), "newUI_btn5.png", "newUI_btn5.png", exchangeHandler, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=3})
    if btnBuy then
        btnBuy:setEnabled(maxExchangeNum > 0)
    end

    -- 固定获得展示
    local nodew = 0
    local getNode=CCNode:create()
    getNode:setAnchorPoint(ccp(0.5, 0.5))
    getNode:setPosition(ccp(self.dialogWidth/2, btnY+47))
    self.contentLayer:addChild(getNode, 1)

    local coinIcon = G_getItemIcon(self.getProp, 40, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    coinIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    coinIcon:setAnchorPoint(ccp(nodew, 0.5))
    coinIcon:setPosition(0, 0)
    getNode:addChild(coinIcon, 1)
    nodew = nodew + 45
    
    priceLb = G_addLb(getNode, ccp(nodew, 0), self.getProp.num, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})

    nodew = nodew + G_getW(priceLb) 
    getNode:setContentSize(CCSizeMake(nodew,1))

end


function mechaProTransSD:initContent()
    local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2, self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),childNum=0})

    local getProp = mechaVoApi:getTransProp(self.proId, 1) -- 分解获得的道具信息
    self.getProp = getProp

    -- 程式信息展示
    local ownNum = mechaVoApi:getPrLeftCount(self.proId)
    local itemCfg = {mecha={}}
    itemCfg.mecha[self.proId] = ownNum
    local itemW = 100
    local iconX = 27
    local itemFormat = FormatItem(itemCfg)[1]
    local icon,iconScale = G_getItemIcon(itemFormat,itemW) -- 图标
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    icon:setAnchorPoint(ccp(0, 1))
    icon:setPosition(iconX, self.dialogHeight-60)
    self.bgLayer:addChild(icon, 2)

    local numLabel = GetTTFLabel("x"..FormatNumber(ownNum),20/iconScale)
    numLabel:setAnchorPoint(ccp(1, 0))
    numLabel:setPosition(G_getW(icon)-5, 5)
    icon:addChild(numLabel, 1)

    self.numLb = numLabel

    local lbW = 380
    local lbX = iconX+itemW+20
    -- 名字
    local nameLb = G_addWrapLb(self.bgLayer, ccp(lbX, icon:getPositionY()), itemFormat.name, G_getLS(20,16), lbW, {anchorCcp=ccp(0, 1), childNum=2, lbType="left"})

    -- 描述
    local descLb = G_addWrapLb(self.bgLayer, ccp(lbX, nameLb:getPositionY()-G_getH(nameLb)-15), itemFormat.desc, G_getLS(20,16), lbW, {anchorCcp=ccp(0, 1), childNum=2, lbType="left", fColor=ccc3(179, 227, 255)})

    -- 一条线
    G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-213), "mechaCR_line.png", {anchorCcp=ccp(0.5,0.5), childNum=2, noTouch=true})

    -- 选择数量的部分
    self:addSelectContent()
end