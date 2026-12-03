-- 远洋出征 选择数量
oceanExpeditionSelectNumSD=smallDialog:new()
function oceanExpeditionSelectNumSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 500
    nc.dialogHeight = 350

    return nc
end

function oceanExpeditionSelectNumSD:init(layerNum,parent,maxNum,sureCallBack,price,coinPic,coinNum)

    self.layerNum=layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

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
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("tender_select_num_title"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
    dialogBg:addChild(titleLb)

    local numBgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png")
    numBgSp:setAnchorPoint(ccp(0.5,0.5))
    numBgSp:setPosition(self.dialogWidth/2,self.dialogHeight/2+65)
    dialogBg:addChild(numBgSp,1)

    local selectNum = coinPic==nil and maxNum or 1
    local selectNumLb = GetTTFLabel(FormatNumber(maxNum),23)
    selectNumLb:setAnchorPoint(ccp(0.5,0.5))
    selectNumLb:setPosition(getCenterPoint(numBgSp))
    numBgSp:addChild(selectNumLb)

    local needGemsLb = nil
    local function selectHandler(num)
        if selectNumLb then
            selectNumLb:setString(FormatNumber(num))
        end
        if needGemsLb then
            needGemsLb:setString(num*price)
            if coinNum<(num*price) then
                needGemsLb:setColor(G_ColorRed)
            end
        end
    end

    -- 滑动条
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        selectNum = count
        selectHandler(selectNum)
    end

    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-3)
    slider:setIsSallow(true)
    slider:setMinimumValue(1)    
    slider:setMaximumValue(maxNum)
    if coinPic==nil then
        slider:setValue(math.min(math.floor(coinNum/price),maxNum))
    else
        slider:setValue(1)
    end
    slider:setPosition(self.dialogWidth/2,self.dialogHeight/2)
    slider:setScale(0.8)
    dialogBg:addChild(slider,6)

    local function maxHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()<maxNum then
            slider:setValue(slider:getValue()+1)
            selectHandler(selectNum)
        end
    end
    local maxItem=GetButtonItem("newUI_moreBtn.png","newUI_moreBtn_Down.png","newUI_moreBtn_Down.png",maxHandler)
    maxItem:setAnchorPoint(ccp(0,0.5))
    maxItem:setPosition(self.dialogWidth/2+160,self.dialogHeight/2)

    local function minHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()>1 then
            slider:setValue(slider:getValue()-1)
            selectHandler(selectNum)
        end
    end
    local minItem=GetButtonItem("newUI_lessBtn.png","newUI_lessBtn_Down.png","newUI_lessBtn_Down.png",minHandler)
    minItem:setAnchorPoint(ccp(1,0.5))
    minItem:setPosition(self.dialogWidth/2-160,self.dialogHeight/2)

    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        local hasGems = coinNum
        local costGems = selectNum*price
        if hasGems<costGems then
            if coinPic==nil then
                local function gotoCallBack()
                    self:close()
                end
                GemsNotEnoughDialog(nil,nil,costGems-hasGems,layerNum+1,costGems,gotoCallBack)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_shop_prompt_1"),28)
                do return end
            end
        else
            if sureCallBack then
                sureCallBack(selectNum)
            end
            self:close()
        end
    end
    local sureItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",sureHandler,nil,getlocal("confirm"),26)
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    sureItem:setPosition(self.dialogWidth/2,55)
    sureItem:setScale(0.75)

    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:addChild(maxItem)
    sureMenu:addChild(minItem)
    sureMenu:setPosition(0,0)
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    dialogBg:addChild(sureMenu)

    local iconPic = "IconGold.png"
    if coinPic then
        iconPic = coinPic
    end
    local gemIcon=CCSprite:createWithSpriteFrameName(iconPic)
    gemIcon:setAnchorPoint(ccp(1,0.5))
    gemIcon:setPosition(dialogBg:getContentSize().width/2-10,115)
    gemIcon:setScale(40/gemIcon:getContentSize().height)
    dialogBg:addChild(gemIcon)

    needGemsLb=GetTTFLabel(FormatNumber(price*selectNum),25)
    needGemsLb:setAnchorPoint(ccp(0,0.5))
    needGemsLb:setPosition(dialogBg:getContentSize().width/2-7,gemIcon:getPositionY())
    dialogBg:addChild(needGemsLb)

    if coinNum<(price*selectNum) then
        needGemsLb:setColor(G_ColorRed)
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

function oceanExpeditionSelectNumSD:tick()
end

function oceanExpeditionSelectNumSD:dispose()

    self = nil
end




