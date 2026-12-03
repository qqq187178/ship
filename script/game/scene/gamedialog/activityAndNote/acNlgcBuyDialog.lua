acNlgcBuyDialog = newSmallDialog:new()

function acNlgcBuyDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acNlgcBuyDialog:initContent()

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local itemNameLb = nil
    if self.dataTb.item then
        local showFangDaJing, touchPriority = G_checkItemIsShowFdj(self.dataTb.item)
        -- 上部居中显示道具图标 图标下方显示道具名称
        local isNoBg = false
        local isShowNum = true
        local itemIconSp,itemIconScale = G_addItem(self.contentBg, self.layerNum, ccp(bgWidth/2,bgHeight-30), 80, self.dataTb.item, {anchorCcp=ccp(0.5,1),touchNum=touchPriority, isNoBg=isNoBg, isShowNum=isShowNum,showFdj=showFangDaJing})
    end

    local minNum, maxNum, price, diamondRatio, maxDK = self.dataTb.selectMin, self.dataTb.selectMax, self.dataTb.price, self.dataTb.diamondRatio, self.dataTb.maxDK

    self.curBuyNum = minNum
    self.dkNum = 0

    self.eLb = G_addWrapLb(self.contentBg, ccp(bgWidth/2, bgHeight-130), getlocal("ac_nlgc_lab7",{minNum,minNum*diamondRatio}), G_getLS(20,16), bgWidth-20, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", lbTypeV="top"})

    local dkLb = G_addWrapLb(self.contentBg, ccp(bgWidth/2, G_getPy(self.eLb)-G_getH(self.eLb)-10), getlocal("ac_nlgc_lab9",{maxDK}), G_getLS(20,16), bgWidth-20, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})

    local costItemLb = nil -- 消耗道具1的数量
    local sliderPosY = G_getPy(dkLb) - G_getH(dkLb)

    local function sliderTouch(handler,object)
        if self.slider then
            self.curBuyNum = math.floor(self.slider:getValue())

            if self and self.eLb then
                self.dkNum=math.min(maxDK,self.curBuyNum*diamondRatio)
                self.eLb:setString(getlocal("ac_nlgc_lab7",{self.curBuyNum,self.dkNum}))
            end

            if costItemLb then
                costItemLb:setString(price - self.dkNum)
            end

            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..self.dataTb.selectMax)
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(self.dataTb.selectMin)
    self.slider=slider

    slider:setMaximumValue(self.dataTb.selectMax)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(bgWidth/2, sliderPosY-90)
    slider:setTag(99)
    self.contentBg:addChild(slider,2)
  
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
    addSp:setPosition(bgWidth-35,slider:getPositionY())
    self.contentBg:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0,0.5))
    minusSp:setPosition(35,addSp:getPositionY())
    self.contentBg:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)

    slider:setValue(self.curBuyNum)
    self.curBuyNum = math.floor(self.slider:getValue())

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= self.dataTb.selectMin and valueNum <= self.dataTb.selectMax then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        local numLen = string.len(self.dataTb.selectMax)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_bkg14.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(bgWidth/2,slider:getPositionY()+50)
    self.contentBg:addChild(numBg,3)

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..self.dataTb.selectMax,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    local function confirm()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.dataTb.selectCallBack then
            self.dataTb.selectCallBack(self.curBuyNum,self.dkNum)
        end
        self:close()
    end
    local btnItem = GetButtonItem6("newUI_btn5.png",confirm,getlocal("buy"),G_getLS(20,16))
    btnItem:setAnchorPoint(ccp(0.5,0.5))
    btnItem:setPosition(bgWidth/2,45)
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(btnMenu)

    local costItem = G_addSp(self.contentBg, ccp(btnItem:getPositionX()-7,btnItem:getPositionY()+btnItem:getContentSize().height/2+20), "IconGold.png", {noTouch=true,anchorCcp=ccp(1,0.5)})
    costItemLb = G_addLb(self.contentBg, ccp(costItem:getPositionX(),costItem:getPositionY()), price - self.curBuyNum*diamondRatio, 20, {anchorCcp=ccp(0,0.5)})
end
