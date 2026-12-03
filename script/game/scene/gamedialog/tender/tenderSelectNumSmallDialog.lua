-- 超时空补给舰 通用面板 选择数量
tenderSelectNumSmallDialog=smallDialog:new()
function tenderSelectNumSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 540
    nc.dialogHeight = 360
    G_ap("boatImage/newUI2/newUI_tankFactory")
    return nc
end

function tenderSelectNumSmallDialog:init(layerNum,parent,maxNum,sureCallBack,showCost,titleStr)

    self.layerNum=layerNum
    self.parent = parent

    local numBgPosY = self.dialogHeight/2 + 65
    if showCost then
        self.dialogHeight = self.dialogHeight + 20
        if showCost.topDesc then
            self.dialogHeight = self.dialogHeight + 50
            numBgPosY = self.dialogHeight/2 + 35
        end
    end
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg


    local bgSprie=G_addScale9Sp(dialogBg, ccp(270,360 - 52), "newUI_bkg6.png", CCRect(10,10,1,1), CCSizeMake(524,180), {anchorCcp=ccp(0.5,1)} )

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_clost_btn.png","newUI_clost_btn_down.png","newUI_clost_btn_down.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(titleStr or getlocal("tender_select_num_title"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
    dialogBg:addChild(titleLb)

    if showCost and showCost.topDesc then
        local topDescLb = GetTTFLabelWrap(showCost.topDesc,G_getLS(22,16),CCSizeMake(self.dialogWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        topDescLb:setAnchorPoint(ccp(0.5,0.5))
        topDescLb:setPosition(self.dialogWidth/2,self.dialogHeight-55-27)
        dialogBg:addChild(topDescLb)
    end

    local numBgSp = CCSprite:createWithSpriteFrameName("newUI_lbBkg.png")
    numBgSp:setAnchorPoint(ccp(0.5,0.5))
    numBgSp:setPosition(self.dialogWidth/2,numBgPosY)
    dialogBg:addChild(numBgSp,1)

    local selectNum = maxNum
    local selectNumLb = GetTTFLabel(FormatNumber(maxNum),23)
    selectNumLb:setAnchorPoint(ccp(0.5,0.5))
    selectNumLb:setPosition(getCenterPoint(numBgSp))
    numBgSp:addChild(selectNumLb)

    local costNumLb = nil
    local function showCostHandler()
        if costNumLb~=nil then
            local cost = showCost.getPrice(selectNum)
            costNumLb:setString(cost)
            if showCost.type=="gems" then
                if cost>playerVoApi:getGems() then
                    costNumLb:setColor(G_ColorRed)
                else
                    costNumLb:setColor(G_ColorWhite)
                end
            end
        end
    end

    -- 滑动条
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        selectNum = count
        selectNumLb:setString(FormatNumber(count))
        showCostHandler()
    end

    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-3)
    slider:setIsSallow(true)
    slider:setMinimumValue(1)    
    slider:setMaximumValue(maxNum)
    slider:setValue(selectNum)
    slider:setPosition(self.dialogWidth/2,numBgSp:getPositionY()-65)
    -- slider:setScale(0.8)
    dialogBg:addChild(slider,6)

    local function maxHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()<maxNum then
            slider:setValue(slider:getValue()+1)
            selectNumLb:setString(FormatNumber(selectNum))
            showCostHandler()
        end
    end
    local maxItem=GetButtonItem("newUI_plusBtn.png","newUI_plusBtn.png","newUI_plusBtn.png",maxHandler)
    maxItem:setAnchorPoint(ccp(0,0.5))
    maxItem:setPosition(self.dialogWidth/2+180,slider:getPositionY())

    local function minHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()>1 then
            slider:setValue(slider:getValue()-1)
            selectNumLb:setString(FormatNumber(selectNum))
            showCostHandler()
        end
    end
    local minItem=GetButtonItem("newUI_minBtn.png","newUI_minBtn.png","newUI_minBtn.png",minHandler)
    minItem:setAnchorPoint(ccp(1,0.5))
    minItem:setPosition(self.dialogWidth/2-180,slider:getPositionY())

    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if sureCallBack then
            sureCallBack(selectNum)
        end
        self:close()
    end
    local sureItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",sureHandler,nil,getlocal("confirm"),26)
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    sureItem:setPosition(self.dialogWidth/2,50)
    sureItem:setScale(0.75)

    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:addChild(maxItem)
    sureMenu:addChild(minItem)
    sureMenu:setPosition(0,0)
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    dialogBg:addChild(sureMenu,1)

    if showCost then

        local costIconSp = CCSprite:createWithSpriteFrameName(showCost.icon)
        costIconSp:setAnchorPoint(ccp(1,0))
        costIconSp:setPosition(sureItem:getPositionX(),sureItem:getPositionY()+sureItem:getContentSize().height/2*0.75+4)
        costIconSp:setScale(45/costIconSp:getContentSize().height)
        dialogBg:addChild(costIconSp)

        costNumLb = GetTTFLabel(showCost.getPrice(selectNum),23)
        costNumLb:setAnchorPoint(ccp(0,0.5))
        costNumLb:setPosition(costIconSp:getPositionX(),costIconSp:getPositionY()+costIconSp:getContentSize().height*costIconSp:getScale()/2)
        dialogBg:addChild(costNumLb)
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function tenderSelectNumSmallDialog:tick()
end

function tenderSelectNumSmallDialog:dispose()
    G_rp("boatImage/newUI2/newUI_tankFactory")
    self = nil
end




