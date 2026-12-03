-- 军旅兑换 兑换小界面
acJldhExchangeSD=newSmallDialog:new()

function acJldhExchangeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/propUpgradeActionImage")
    return nc
end

-- 同步其它参数 重写此方法就行
function acJldhExchangeSD:initOtherParams(params)
    if params.needProp then
        self.needProp = params.needProp 
    end
    if params.targetProp then
        self.targetProp = params.targetProp 
    end
    if params.shopIdx then
        self.shopIdx = params.shopIdx
    end
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function acJldhExchangeSD:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if tolua.cast(self.contentBg, "CCSprite") == nil then
        do return end
    end

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local bgSp =CCSprite:createWithSpriteFrameName("newUI_bkg10.png")
    bgSp:setAnchorPoint(ccp(0.5, 1))
    bgSp:setPosition(bgWidth/2, bgHeight)
    self.contentBg:addChild(bgSp)

    local needItem = self.needProp
    local targetItem = self.targetProp

    local upgradeNeedBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
    upgradeNeedBg:setContentSize(CCSize(bgWidth,200))
    upgradeNeedBg:setAnchorPoint(ccp(0.5, 1))
    upgradeNeedBg:setPosition(bgWidth/2, self.conH)
    upgradeNeedBg:setOpacity(200)
    self.contentBg:addChild(upgradeNeedBg)

    local iconHeight = 100
    local needIconSp,needScale = G_getItemIcon(needItem,iconHeight,true,self.layerNum,nil,nil,nil,nil,nil,false,iconHeight)
    needIconSp:setTouchPriority(-(self.layerNum-1)*20-3)
    needIconSp:setAnchorPoint(ccp(0,0.5))
    needIconSp:setPosition(93, (G_getH(upgradeNeedBg)-35-iconHeight/2))
    upgradeNeedBg:addChild(needIconSp)

    local costFontLb = GetTTFLabelWrap(getlocal("activity_tankjianianhua_Consume"),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    costFontLb:setAnchorPoint(ccp(0.5,1))
    costFontLb:setPosition(needIconSp:getPositionX()+needIconSp:getContentSize().width/2*needScale,needIconSp:getPositionY()-needIconSp:getContentSize().height/2*needScale-7)
    costFontLb:setColor(G_tabTitleColorSelected)
    upgradeNeedBg:addChild(costFontLb)

    local needNumLb=GetTTFLabelWrap("x"..needItem.num,20,CCSizeMake(iconHeight,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
    needNumLb:setAnchorPoint(ccp(1,0))
    needNumLb:setPosition(needIconSp:getContentSize().width-5,5)
    needIconSp:addChild(needNumLb)
    needNumLb:setScale(1/needScale)

    local arrowSp = CCSprite:createWithSpriteFrameName("newUI_arrow2.png")
    arrowSp:setPosition(upgradeNeedBg:getContentSize().width/2,needIconSp:getPositionY())
    arrowSp:setScale(0.8)
    upgradeNeedBg:addChild(arrowSp)

    local targetIconSp,targetScale = G_getItemIcon(targetItem,iconHeight,true,self.layerNum,nil,nil,nil,nil,nil,false,iconHeight)
    targetIconSp:setTouchPriority(-(self.layerNum-1)*20-3)
    targetIconSp:setAnchorPoint(ccp(1,0.5))
    targetIconSp:setPosition(bgWidth-93,needIconSp:getPositionY())
    upgradeNeedBg:addChild(targetIconSp)

    local targetNumLb=GetTTFLabelWrap("x"..targetItem.num,20,CCSizeMake(120,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
    targetNumLb:setAnchorPoint(ccp(1,0))
    targetNumLb:setPosition(targetIconSp:getContentSize().width-5,5)
    targetIconSp:addChild(targetNumLb)
    targetNumLb:setScale(1/targetScale)

    local needPropHasNum = acJldhVoApi:getNeedPropOwnNum(needItem)
    self.minNum = 1
    self.maxNum = math.floor(needPropHasNum/needItem.num)
    if self.maxNum > acJldhVoApi:getPropLeftTimes(self.shopIdx) then
        self.maxNum = acJldhVoApi:getPropLeftTimes(self.shopIdx)
    end
    self.selectNum = self.minNum

    local function sliderTouch(handler,object) 
        local count = math.floor(object:getValue())  
        self.selectNum = count            
        if self.numLb then
            self.numLb:setString(count)
        end
        if needNumLb and needItem.num then
            local needNum = needItem.num*count
            needNumLb:setString("x"..needNum)
            if needNum > needPropHasNum then
                needNumLb:setColor(G_ColorRed)
            else
                needNumLb:setColor(G_ColorWhite)
            end
        end
        if targetNumLb and targetItem.num then
            targetNumLb:setString("x"..(targetItem.num*count))
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setScale(1)
    slider:setTouchPriority(-(self.layerNum-1)*20-3)
    slider:setIsSallow(true)
    slider:setMinimumValue(self.minNum)
    slider:setMaximumValue(self.maxNum)
    slider:setValue(self.minNum)
    slider:setPosition(self.conW/2+55,upgradeNeedBg:getPositionY()-upgradeNeedBg:getContentSize().height-30)
    self.contentBg:addChild(slider)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= self.minNum and valueNum <= self.maxNum then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        if self.maxNum then
            local numLen = string.len(self.maxNum)
            smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("dailyAnswer_tab1_btn"),getlocal("youhua_setPropNum"))
        end
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_bkg14.png",touchNumBg)
    numBg:setAnchorPoint(ccp(1,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-4)
    numBg:setPosition(-65,slider:getContentSize().height/2)
    slider:addChild(numBg)
    
    self.numLb=GetTTFLabel(math.floor(slider:getValue()),20)
    self.numLb:setAnchorPoint(ccp(0.5,0.5))
    self.numLb:setPosition(getCenterPoint(numBg))
    numBg:addChild(self.numLb)
    
    local function touchAdd()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        slider:setValue(slider:getValue()+1);
    end
    
    local function touchMinus()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end

    G_addBtn(slider, self.layerNum, ccp(slider:getContentSize().width+20,slider:getContentSize().height/2), "", "newUI_plusBtn.png", "newUI_plusBtn.png", touchAdd, {anchorCcp=ccp(0,0.5)})
    G_addBtn(slider, self.layerNum, ccp(-15,slider:getContentSize().height/2), "", "newUI_minBtn.png", "newUI_minBtn.png", touchMinus, {anchorCcp=ccp(1,0.5)})

    local function upgradeHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function requestCallBack()
            if self.operateCallBack then
                self.operateCallBack(self.selectNum)
            end
            self:close()
        end
        acJldhVoApi:requestExchange(requestCallBack,self.shopIdx,self.selectNum)
    end

    local upgradeItem=GetButtonItem6("newUI_btn5.png",upgradeHandler,getlocal("code_gift"),G_getLS(20,16))
    upgradeItem:setPosition(self.dialogWidth/2, 40)

    local buyMenu=CCMenu:createWithItem(upgradeItem)
    buyMenu:setPosition(0,0)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(buyMenu)
end

function acJldhExchangeSD:removePlistOrJpg()
    G_rp("public/propUpgradeActionImage")
end
