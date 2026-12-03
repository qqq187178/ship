-- 通用的选择舰队的面板
giveGiftSmallDialog = smallDialog:new()
function giveGiftSmallDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    return nc
end

function giveGiftSmallDialog:init(layerNum,params)
    
    self.layerNum = layerNum
    local selectOkCallBack = params.callBack
    self.maxNum = params.maxNum
    self.minNum = params.minNum
    self.dialogWidth = params.dialogWidth
    self.dialogHeight = params.dialogHeight
    self.idx = params.idx
    self.title2Params = params.title2Params

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("ac_fgql_tab1_lb7"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local descLb = GetTTFLabelWrap(getlocal("ac_fgql_tab1_lb8"),G_getLS(22,18),CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(20, self.dialogHeight - 60)
    descLb:setColor(G_ColorEquipOrange)
    self.bgLayer:addChild(descLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-60-100 - descLb:getContentSize().height - 70))
    contentBg:setPosition(ccp(self.dialogWidth / 2, 150))
    self.bgLayer:addChild(contentBg)

    

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.dialogWidth - 3, self.dialogHeight+2)

    local function sureHandler1()
        PlayEffect(audioCfg.mouseClick)
        if self.idx == nil then
            self:close()
            do return end
        end
        local valueNum = tonumber(string.format("%.2f", self.slider:getValue()))
        local num = math.ceil(valueNum)

        acFgqlVoApi:giveSocket( self.idx,num,selectOkCallBack )

        self:close()
    end

    local function sureHandler2()
        PlayEffect(audioCfg.mouseClick)
        if self.idx == nil then
            self:close()
            do return end
        end

        if self.title2Params>self.maxNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
            do return end
        end
        acFgqlVoApi:giveSocket( self.idx,self.maxNum,selectOkCallBack )

        self:close()
    end
    local giveItem = GetButtonItem("ac_common_btn7.png", "ac_common_btn8.png", "ac_common_btn8.png", sureHandler1, 2, getlocal("alien_tech_send"), G_getLS(23,18))
    giveItem:setAnchorPoint(ccp(0.5, 0.5))
    local giveBtn = CCMenu:createWithItem(giveItem)
    giveBtn:setPosition(self.dialogWidth/4, 50)
    giveBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    self.bgLayer:addChild(giveBtn)

    local allGiveItem = GetButtonItem("ac_common_btn5.png", "ac_common_btn6.png", "ac_common_btn6.png", sureHandler2, 2, getlocal("ac_fgql_tab1_lb9"), G_getLS(23,18)) 
    allGiveItem:setAnchorPoint(ccp(0.5, 0.5))
    -- allGiveItem:setPosition(self.dialogWidth/3*2, 50)
    local allGiveBtn = CCMenu:createWithItem(allGiveItem)
    allGiveBtn:setPosition(self.dialogWidth/4*3, 50)
    allGiveBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    self.bgLayer:addChild(allGiveBtn)

    local descLb2 = GetTTFLabelWrap(getlocal("ac_fgql_tab1_lb10",{self.title2Params}),G_getLS(22,18),CCSizeMake(self.dialogWidth/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb2:setAnchorPoint(ccp(0.5,0))
    descLb2:setPosition(self.dialogWidth/4*3, allGiveBtn:getPositionY()+allGiveItem:getContentSize().height/2)
    descLb2:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(descLb2, 2)

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= 0 and self.slider then
            self.slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object, name, tag)
        local numLen = string.len(self.maxNum)
        smallDialog:showSetNumDialog("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(168, 86, 10, 10), true, self.layerNum + 1, numLen, resetSliderValue,getlocal("ac_fgql_tab1_lb11"),getlocal("ac_fgql_tab1_lb12"))
    end
    -- 当前选择数量的背景
    local selectNumBg = LuaCCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png", touchNumBg)
    selectNumBg:setAnchorPoint(ccp(0.5, 0))
    selectNumBg:setPosition(self.dialogWidth/2, contentBg:getPositionY()+contentBg:getContentSize().height/2+30)
    selectNumBg:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.bgLayer:addChild(selectNumBg, 1)

    -- 当前选择数量的label
    local selectNumLb = GetTTFLabel("", G_textSize)
    selectNumBg:setAnchorPoint(ccp(0.5, 0.5))
    selectNumLb:setPosition(self.dialogWidth/2, selectNumBg:getPositionY())
    self.bgLayer:addChild(selectNumLb, 2)

    local function sliderTouch(handler, object)
        local valueNum = tonumber(string.format("%.2f", object:getValue()))
        local count = math.ceil(valueNum)
        if count > 0 then
            selectNumLb:setString(count)
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    local spPr = CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png")
    self.slider = LuaCCControlSlider:create(spBg, spPr, spPr1, sliderTouch)
    self.slider:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.slider:setIsSallow(true)
    
    if self.maxNum > 0 then
        self.slider:setMinimumValue(1.0)
        self.slider:setMaximumValue(self.maxNum)
    else
        self.slider:setMinimumValue(1)
        self.slider:setMaximumValue(0)
    end
    self.slider:setAnchorPoint(ccp(0.5,1))
    self.slider:setValue(1)
    self.slider:setPosition(self.dialogWidth/2, contentBg:getPositionY()+contentBg:getContentSize().height/2-10)
    self.slider:setTag(99)
    self.bgLayer:addChild(self.slider, 2)
    selectNumLb:setString(math.ceil(self.slider:getValue()))

    local function touchAdd()
        if self.slider then
            self.slider:setValue(self.slider:getValue() + 1)
        end
    end
    
    local function touchMinus()
        if self.slider and self.slider:getValue() - 1 > 0 then
            self.slider:setValue(self.slider:getValue() - 1)
        end
    end
    
    local addSp = LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png", touchAdd)
    -- addSp:setAnchorPoint(ccp(0,1))
    addSp:setPosition(ccp(self.dialogWidth - 90, self.slider:getPositionY()-self.slider:getContentSize().height/2))
    self.bgLayer:addChild(addSp, 1)
    addSp:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    
    local minusSp = LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png", touchMinus)
    -- addSp:setAnchorPoint(ccp(1,1))
    minusSp:setPosition(ccp(90, self.slider:getPositionY()-self.slider:getContentSize().height/2))
    self.bgLayer:addChild(minusSp, 1)
    minusSp:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    
    -- self:initTableView()

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(self.dialogWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.dialogWidth/2,self.dialogHeight-75)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(self.dialogWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(self.dialogWidth/2,185)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    self.dialogLayer:setPosition(ccp(0, 0))

    return self.dialogLayer
end


function giveGiftSmallDialog:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil
    
    self.maxNum = nil
    self.minNum = nil
    self.idx = nil
    self.title2Params = nil
end
