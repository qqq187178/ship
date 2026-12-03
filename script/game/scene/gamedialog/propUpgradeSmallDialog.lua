-- 道具宝箱升级小面板
propUpgradeSmallDialog=newSmallDialog:new()

function propUpgradeSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/propUpgradeActionImage")
    return nc
end

function propUpgradeSmallDialog:initContent()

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

    self.useCallBack = self.dataTb.useCallBack
    local selfPropKey = self.dataTb.propKey
    local selfItem = {p={[selfPropKey]=1}}
    selfItem = FormatItem(selfItem)[1]
    local selfPropCfg = propCfg[selfPropKey]
    local needItem = FormatItem(selfPropCfg.needP)[1]
    local targetItem = FormatItem(selfPropCfg.tarGetP)[1]

    local iconSp,iconScale = G_getItemIcon(selfItem,80,true,self.layerNum,nil,nil,nil,nil,nil,false,80)
    iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
    iconSp:setAnchorPoint(ccp(0,0.5))
    iconSp:setPosition(30, bgHeight - 70)
    self.contentBg:addChild(iconSp)

    local nameLb = GetTTFLabelWrap(selfItem.name,G_getLS(22,18),CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale+15,iconSp:getPositionY()+iconSp:getContentSize().height/2*iconScale+5)
    nameLb:setColor(G_tabTitleColorSelected)
    self.contentBg:addChild(nameLb)

    local descLb = GetTTFLabelWrap(getlocal(selfItem.name),G_getLS(20,16),CCSizeMake(nameLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY())
    self.contentBg:addChild(descLb)

    local selfPropHasNum = bagVoApi:getItemNumId(selfItem.id)
    local ownNumLb = GetTTFLabelWrap(getlocal("ownedPropNum",{selfPropHasNum}),G_getLS(20,16),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    ownNumLb:setAnchorPoint(ccp(0.5,1))
    ownNumLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2,iconSp:getPositionY()-iconSp:getContentSize().height/2*iconScale-5)
    self.contentBg:addChild(ownNumLb)

    local upgradeNeedBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
    upgradeNeedBg:setContentSize(CCSize(bgWidth,200))
    upgradeNeedBg:setAnchorPoint(ccp(0.5, 1))
    upgradeNeedBg:setPosition(bgWidth/2, ownNumLb:getPositionY()-40)
    upgradeNeedBg:setOpacity(200)
    self.contentBg:addChild(upgradeNeedBg)

    local needTitleLb = GetTTFLabelWrap(getlocal("propUpgradeNeedDesc",{needItem.name,targetItem.name}),G_getLS(20,16),CCSizeMake(bgWidth-25,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    needTitleLb:setAnchorPoint(ccp(0.5,1))
    needTitleLb:setPosition(bgWidth/2,upgradeNeedBg:getContentSize().height - G_getLS(15,10))
    needTitleLb:setColor(G_tabTitleColorSelected)
    upgradeNeedBg:addChild(needTitleLb)

    local needIconSp,needScale = G_getItemIcon(needItem,80,true,self.layerNum,nil,nil,nil,nil,nil,false,80)
    needIconSp:setTouchPriority(-(self.layerNum-1)*20-3)
    needIconSp:setAnchorPoint(ccp(0,0.5))
    needIconSp:setPosition(93, (needTitleLb:getPositionY()-needTitleLb:getContentSize().height)/2)
    upgradeNeedBg:addChild(needIconSp)

    local costFontLb = GetTTFLabelWrap(getlocal("activity_tankjianianhua_Consume"),G_getLS(20,16),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    costFontLb:setAnchorPoint(ccp(0.5,1))
    costFontLb:setPosition(needIconSp:getPositionX()+needIconSp:getContentSize().width/2*needScale,needIconSp:getPositionY()-needIconSp:getContentSize().height/2*needScale-7)
    costFontLb:setColor(G_tabTitleColorSelected)
    upgradeNeedBg:addChild(costFontLb)

    local needNumLb=GetTTFLabelWrap("x"..needItem.num,20,CCSizeMake(80,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
    needNumLb:setAnchorPoint(ccp(1,0))
    needNumLb:setPosition(needIconSp:getContentSize().width-5,5)
    needIconSp:addChild(needNumLb)
    needNumLb:setScale(1/needScale)

    local arrowSp = CCSprite:createWithSpriteFrameName("newUI_arrow2.png")
    arrowSp:setPosition(upgradeNeedBg:getContentSize().width/2,needIconSp:getPositionY())
    upgradeNeedBg:addChild(arrowSp)

    local targetIconSp,targetScale = G_getItemIcon(targetItem,80,true,self.layerNum,nil,nil,nil,nil,nil,false,80)
    targetIconSp:setTouchPriority(-(self.layerNum-1)*20-3)
    targetIconSp:setAnchorPoint(ccp(1,0.5))
    targetIconSp:setPosition(bgWidth-93,needIconSp:getPositionY())
    upgradeNeedBg:addChild(targetIconSp)

    local targetNumLb=GetTTFLabelWrap("x"..targetItem.num,20,CCSizeMake(80,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
    targetNumLb:setAnchorPoint(ccp(1,0))
    targetNumLb:setPosition(targetIconSp:getContentSize().width-5,5)
    targetIconSp:addChild(targetNumLb)
    targetNumLb:setScale(1/targetScale)

    local needPropHasNum = bagVoApi:getItemNumId(needItem.id)
    local targetPropHasNum = bagVoApi:getItemNumId(targetItem.id)
    self.minNum = 1
    self.maxNum = selfPropHasNum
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
    slider:setPosition(self.dialogWidth/2+55,upgradeNeedBg:getPositionY()-upgradeNeedBg:getContentSize().height-30)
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

    local function showUpgradeAction(endCallBack)
        local actionSp = CCSprite:createWithSpriteFrameName("propUpgrade_action1.png")
        actionSp:setAnchorPoint(ccp(0,0.5))
        actionSp:setPosition(needIconSp:getPositionX()-25,needIconSp:getPositionY()-2)
        actionSp:setOpacity(0)
        upgradeNeedBg:addChild(actionSp)

        local fadeIn = CCFadeIn:create(0.07)
        local animate = G_getImageSequenceAnimate("propUpgrade_action",1,10,0.07)
        local fadeOut = CCFadeIn:create(0.07)
        local endFunc = CCCallFunc:create(endCallBack)
        local seq = G_getActionSequence({fadeIn,animate,fadeOut,endFunc})
        actionSp:runAction(seq)
    end

    local function upgradeHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if (needPropHasNum/needItem.num) < self.selectNum then 
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_upgradePrompt"),28)
            do return end
        end
        local function requestCallBack(fn,data)
            local func = self.useCallBack
            func(fn,data)
            local function closeCallBack()
                local reward = FormatItem(selfPropCfg.tarGetP)
                for k, v in pairs(reward) do
                    v.num = v.num * self.selectNum
                end
                G_showRewardTip(reward)
                self:close()
            end
            showUpgradeAction(closeCallBack)
        end
        socketHelper:propUpgrade(requestCallBack,selfItem.key,self.selectNum)
    end

    local function useHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        socketHelper:useProc(selfItem.id,nil,self.useCallBack,nil,nil,self.selectNum)
        self:close()
    end
    
    local upgradeItem=GetButtonItem6("newUI_btn4.png",upgradeHandler,getlocal("upgradeBuild"),G_getLS(20,16))
    upgradeItem:setPosition(self.dialogWidth/4, 35)

    local useItem=GetButtonItem6("newUI_btn5.png",useHandler,getlocal("propUpgradeUseBtnName"),G_getLS(20,16))
    useItem:setPosition(self.dialogWidth*3/4, 35)

    local buyMenu=CCMenu:createWithItem(upgradeItem)
    buyMenu:addChild(useItem)
    buyMenu:setPosition(0,0)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.contentBg:addChild(buyMenu)
end

function propUpgradeSmallDialog:removePlistOrJpg()
    G_rp("public/propUpgradeActionImage")
end
