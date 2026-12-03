acDouble112019SpDialog=smallDialog:new()

function acDouble112019SpDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index= self
    self.layerNum=layerNum
    self.isOpened = nil
    self.isCloseing1=nil
    return nc
end

function acDouble112019SpDialog:init(giftTb,price1,price2,shopId,parentDialog)
    self.giftTb = giftTb
    self.price1 = price1
    self.price2 = price2
    self.shopId = shopId
    self.parentDialog = parentDialog

    self.isUseAmi = nil
    self.closeUseAmi = nil

    self.dialogLayer=CCLayer:create()

    local vo=acDouble112019VoApi:getAcVo()
    local showIndex = (self.shopId % 4) + 1
    local fontSize=G_getLS(20,18)

    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE

    local bgLayerX,bgLayerY = G_VisibleSizeWidth*0.5 + 40, G_VisibleSizeHeight*0.5
    local boxPosX,boxPosY = G_VisibleSizeWidth-75,120
    if acDouble112019VoApi:isVer2021() == true then
        self.bgLayer = CCSprite:createWithSpriteFrameName("ac_double112021_spBg1.png")
        bgLayerX = G_VisibleSizeWidth*0.5
    elseif vo and vo.appear == 3 then
        self.bgLayer = LuaCCSprite:createWithFileName("public/acDouble112022/acDouble112022_roleBg.png", function()end)
        bgLayerX = G_VisibleSizeWidth*0.5
        G_addSp(self.bgLayer, getCenterPoint(self.bgLayer), "acDouble112022_giftBg.png", {anchorCcp=ccp(0.5,0.5), childNum=-1, scale=1.7})
    else
        self.bgLayer = LuaCCSprite:createWithFileName("public/ac_double112019_spBg.jpg",function()end)
    end
    
    local bkgW=self.bgLayer:getContentSize().width
    local bkgH=self.bgLayer:getContentSize().height

    local titleBg = CCSprite:createWithSpriteFrameName("ac_double112019_spTitleBg.png")
    titleBg:setAnchorPoint(ccp(0.5,0.5))
    titleBg:setScale(2)
    titleBg:setPosition(ccp(bkgW*0.5,bkgH+20))
    self.bgLayer:addChild(titleBg,1)

    local titleBarL = CCSprite:createWithSpriteFrameName("ac_double112019_spTitleBar.png")
    titleBarL:setAnchorPoint(ccp(0.5,0.5))
    titleBarL:setPosition(ccp(titleBg:getPositionX() - 90 - titleBarL:getContentSize().width * 0.5,titleBg:getPositionY()))
    self.bgLayer:addChild(titleBarL,1)

    local titleBarL2 = CCSprite:createWithSpriteFrameName("ac_double112019_spTitleBar.png")
    titleBarL2:setAnchorPoint(ccp(0.5,0.5))
    titleBarL2:setPosition(ccp(titleBarL:getPositionX(),titleBg:getPositionY()))
    self.bgLayer:addChild(titleBarL2,2)

    local titleBarR = CCSprite:createWithSpriteFrameName("ac_double112019_spTitleBar.png")
    titleBarR:setAnchorPoint(ccp(0.5,0.5))
    titleBarR:setPosition(ccp(titleBg:getPositionX() + 90 + titleBarL:getContentSize().width * 0.5,titleBg:getPositionY()))
    self.bgLayer:addChild(titleBarR,1)
    titleBarR:setFlipX(true)

    local titleBarR2 = CCSprite:createWithSpriteFrameName("ac_double112019_spTitleBar.png")
    titleBarR2:setAnchorPoint(ccp(0.5,0.5))
    titleBarR2:setPosition(ccp(titleBarR:getPositionX(),titleBg:getPositionY()))
    self.bgLayer:addChild(titleBarR2,2)
    titleBarR2:setFlipX(true)

    titleBarL:setScaleX(0)
    titleBarL2:setOpacity(0)
    titleBarR:setScaleX(0)
    titleBarR2:setOpacity(0)

    local titleLb=GetTTFLabelWrap(getlocal("ac_double112019_spGift"),G_getLS(30,24),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setColor(G_ColorYellow)
    titleLb:setPosition(ccp(bkgW*0.5, titleBg:getPositionY()))
    self.bgLayer:addChild(titleLb,3)
    titleLb:setVisible(false)
    if vo and vo.appear == 3 then
        titleBg:setPosition(ccp(410,bkgH-173))
        titleBg:setOpacity(0)
        titleLb:setPosition(ccp(titleBg:getPositionX(), titleBg:getPositionY()))
        titleLb:setColor(ccc3(227, 139, 105))
        titleBarL:setOpacity(0)
        titleBarL2:setOpacity(0)
        titleBarR:setOpacity(0)
        titleBarR2:setOpacity(0)
    end

    local barLSp = CCSprite:createWithSpriteFrameName("ac_double112019_spBar.png")
    barLSp:setAnchorPoint(ccp(1,0))
    barLSp:setPosition(ccp(bkgW*0.5,bkgH))
    self.bgLayer:addChild(barLSp,4)
    barLSp:setScaleX(0)
    barLSp:setBlendFunc(blendFunc)

    local barRSp = CCSprite:createWithSpriteFrameName("ac_double112019_spBar.png")
    barRSp:setAnchorPoint(ccp(1,0))
    barRSp:setPosition(ccp(bkgW*0.5,bkgH))
    self.bgLayer:addChild(barRSp,4)
    barRSp:setScaleX(0)
    barRSp:setFlipX(true)
    barRSp:setBlendFunc(blendFunc)
    
    -- 描述
    local descLb =GetTTFLabelWrap(getlocal("ac_double112019_spGift_desc"..math.max(math.min(showIndex,4),1)),fontSize,CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,0))
    descLb:setPosition(323,350)
    self.bgLayer:addChild(descLb, 2)
    descLb:setColor(G_ColorYellow)

    if vo and vo.appear == 3 then
        descLb:setAnchorPoint(ccp(0.5, 0.5))
        descLb:setPosition(395,bkgH-250)
        descLb:setColor(ccc3(163, 95, 15))
        G_addSp(self.bgLayer, ccp(descLb:getPositionX(), descLb:getPositionY()), "ac_double112022_lbFrame.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})
    end

    -- 剩余时间
    self.cdLb=GetTTFLabelWrap("",fontSize,CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.cdLb:setAnchorPoint(ccp(0.5,0))
    self.cdLb:setPosition(323,310)
    self.bgLayer:addChild(self.cdLb)
    if acDouble112019VoApi:isVer2021() == true then
        self.cdLb:setColor(ccc3(0,0,0))
    elseif vo and vo.appear == 3 then
        self.cdLb:setColor(ccc3(0, 0, 0))
        self.cdLb:setPosition(490, bkgH-366)
    else
        self.cdLb:setColor(G_ColorYellow)
    end
    
    local originalPriceX = 400
    --原价
    local lbX = 495
    local jiange = 5
    local originalPriceY = 100
    if acDouble112019VoApi:isVer2021() == true then
        descLb:setPosition(400,550)
        self.cdLb:setPosition(400,510)
        originalPriceX = 450
        originalPriceY = 250
    end
    local originalPriceTitleLb = GetTTFLabel(getlocal("ac_double112019_spGift_price1"), fontSize)
    originalPriceTitleLb:setAnchorPoint(ccp(1,0.5))
    originalPriceTitleLb:setPosition(ccp(originalPriceX,originalPriceY))
    self.bgLayer:addChild(originalPriceTitleLb,1)
    originalPriceTitleLb:setColor(G_weakWarningColor)

    local originalPriceLb=GetTTFLabel(self.price1,fontSize)
    originalPriceLb:setAnchorPoint(ccp(0,0.5))
    originalPriceLb:setPosition(originalPriceX + jiange,originalPriceY)
    self.bgLayer:addChild(originalPriceLb,1)
    originalPriceLb:setColor(G_weakWarningColor)

    local lineW = originalPriceTitleLb:getContentSize().width+jiange+originalPriceLb:getContentSize().width+50
    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setAnchorPoint(ccp(0.5,0.5))
    line:setScaleX(lineW/line:getContentSize().width)
    line:setPosition(ccp(originalPriceX-originalPriceTitleLb:getContentSize().width-5+lineW*0.5+20,originalPriceY))
    self.bgLayer:addChild(line,2)

    --现价
    local priceX = originalPriceX
    local priceY = originalPriceY-30
    local priceTitleLb = GetTTFLabel(getlocal("ac_double112019_spGift_price2"), fontSize+2)
    priceTitleLb:setAnchorPoint(ccp(1,0.5))
    priceTitleLb:setPosition(ccp(priceX,priceY))
    self.bgLayer:addChild(priceTitleLb,1)
    priceTitleLb:setColor(G_ColorYellow2)

    local priceLb=GetTTFLabel(self.price2,fontSize+2)
    priceLb:setAnchorPoint(ccp(0,0.5))
    priceLb:setPosition(priceX + jiange,priceY)
    self.bgLayer:addChild(priceLb,1)
    priceLb:setColor(G_ColorYellow2)

    -- 钻石图标
    local goldSp=G_addSp(self.bgLayer, ccp(priceLb:getPositionX()+G_getW(priceLb)+2, priceY), "IconGold.png", {anchorCcp=ccp(0,0.5), childNum=1})

    if vo and vo.appear == 3 then
        originalPriceTitleLb:setString(getlocal("ac_double112019_spGift_price1").." "..self.price1)
        originalPriceLb:setString("")
        originalPriceTitleLb:setAnchorPoint(ccp(0.5, 1))
        originalPriceTitleLb:setPosition(ccp(lbX, bkgH-530))
        line:setPosition(lbX, originalPriceTitleLb:getPositionY()-G_getH(originalPriceTitleLb)/2)
        local goldSp1 = G_addSp(self.bgLayer, ccp(lbX+G_getW(originalPriceTitleLb)/2+2, originalPriceTitleLb:getPositionY()-G_getH(originalPriceTitleLb)/2), "IconGold.png", {anchorCcp=ccp(0,0.5), childNum=1})

        priceTitleLb:setAnchorPoint(ccp(0.5, 0.5))
        priceTitleLb:setString(getlocal("ac_double112019_spGift_price2").." "..self.price2)
        priceTitleLb:setPosition(lbX, originalPriceTitleLb:getPositionY()-36)
        priceTitleLb:setColor(G_ColorWhite)
        priceLb:setString("")

        goldSp:setPosition(ccp(priceTitleLb:getPositionX()+G_getW(priceTitleLb)/2+2, priceTitleLb:getPositionY()))
    end

    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_double112019_spRewardBg.png",CCRect(27,20,2,1),function ()end)
    tvBg:setContentSize(CCSizeMake(254+10,172+10))
    tvBg:setAnchorPoint(ccp(0,0))
    tvBg:setPosition(ccp(196-5,124-5))
    self.bgLayer:addChild(tvBg,1)
    tvBg:setScaleY(0)
    if acDouble112019VoApi:isVer2021() == true then
        tvBg:setPosition(ccp(196+40,320-5))
    elseif vo and vo.appear == 3 then
        if tvBg and tolua.cast(tvBg, "LuaCCScale9Sprite") then
            tvBg:removeFromParentAndCleanup(true)
            tvBg = nil
        end
        tvBg = G_addSp(self.bgLayer, ccp(365, bkgH-500), "ac_double112022_iconBg.png", {anchorCcp=ccp(0,0), childNum=1})
    end

    if self.giftTb then
        local len = SizeOfTable(self.giftTb)
        local pox,poy = tvBg:getContentSize().width*0.5 - 60,tvBg:getContentSize().height*0.5
        for i=1,len do
            local reward = self.giftTb[i]
            if reward then
                local rewardSp,scale=G_getItemIcon(reward,100,true,self.layerNum,nil,nil,nil,nil,nil,true)
                rewardSp:setAnchorPoint(ccp(0.5,0.5))
                rewardSp:setPosition(ccp(pox,poy))
                rewardSp:setTouchPriority(-(self.layerNum-1)*20-3)
                tvBg:addChild(rewardSp)
                pox = pox + 120
            end
        end
    end

    self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
    if acDouble112019VoApi:isVer2021() == true then
    else
        self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
        self.bgLayer:setIsSallow(true)

    end
    
    self.dialogLayer:addChild(self.bgLayer,4)
    self.bgLayer:setPosition(ccp(boxPosX,boxPosY))
    self.bgLayer:setScale(0.1)
    self.bgLayer:setVisible(false)

    --横光上
    local lightTSp = CCSprite:createWithSpriteFrameName("ac_double112019_spLight.png")
    lightTSp:setAnchorPoint(ccp(0.5,0.5))
    -- lightTSp:setPosition(ccp(bgLayerX,bgLayerY))
    -- self.dialogLayer:addChild(lightTSp,5)
    lightTSp:setPosition(bkgW*0.5,bkgH*0.5)
    self.bgLayer:addChild(lightTSp,5)
    lightTSp:setBlendFunc(blendFunc)
    lightTSp:setVisible(false)

    --横光下
    local lightBSp = CCSprite:createWithSpriteFrameName("ac_double112019_spLight.png")
    lightBSp:setAnchorPoint(ccp(0.5,0.5))
    -- lightBSp:setPosition(ccp(bgLayerX,bgLayerY))
    -- self.dialogLayer:addChild(lightBSp,6)
    lightBSp:setPosition(bkgW*0.5,bkgH*0.5)
    self.bgLayer:addChild(lightBSp,6)
    lightBSp:setBlendFunc(blendFunc)
    lightBSp:setVisible(false)

    local girlSp = CCSprite:createWithSpriteFrameName("ac_double112019_girl_"..math.max(math.min(showIndex,4),1)..".png")
    girlSp:setAnchorPoint(ccp(0.5,0))
    -- self.dialogLayer:addChild(girlSp,7)
    -- girlSp:setPosition(ccp(bgLayerX-bkgW*0.5+50+100,bgLayerY-bkgH*0.5))
    self.bgLayer:addChild(girlSp,8)
    girlSp:setPosition(ccp(50+100,0))
    girlSp:setOpacity(0)


    local function playSpGiftIconAc()
        if self.parentDialog then
            self.parentDialog:playSpGiftIconAc()
        end
    end

    local function closeDialog()
        self:close()
    end
    
    local function closeFun1()
        --横光
        local lightSpForClose = CCSprite:createWithSpriteFrameName("ac_double112019_spLight.png")
        lightSpForClose:setAnchorPoint(ccp(0.5,0.5))
        lightSpForClose:setPosition(ccp(G_VisibleSizeWidth*0.5,bgLayerY))
        self.dialogLayer:addChild(lightSpForClose,5)
        lightSpForClose:setBlendFunc(blendFunc)

        local acArr = CCArray:create()
        acArr:addObject(CCScaleTo:create(0.07,4,8))
        acArr:addObject(CCScaleTo:create(0.3,1.2,1.6))
        acArr:addObject(CCScaleTo:create(0.33,0.4,0))
        lightSpForClose:runAction(CCSequence:create(acArr))

        --消失扩散方块1
        local rect1Sp = CCSprite:createWithSpriteFrameName("ac_double112019_spRect3.png")
        rect1Sp:setAnchorPoint(ccp(0.5,0.5))
        rect1Sp:setPosition(ccp(G_VisibleSizeWidth*0.5,bgLayerY))
        self.dialogLayer:addChild(rect1Sp,8)
        rect1Sp:setBlendFunc(blendFunc)
        rect1Sp:setScale(0)
        rect1Sp:runAction(CCSpawn:createWithTwoActions(CCScaleTo:create(0.4,1),CCFadeTo:create(0.4,0)))

        --消失扩散方块3
        local rect3Sp = CCSprite:createWithSpriteFrameName("ac_double112019_spRect3.png")
        rect3Sp:setAnchorPoint(ccp(0.5,0.5))
        rect3Sp:setPosition(ccp(G_VisibleSizeWidth*0.5,bgLayerY))
        self.dialogLayer:addChild(rect3Sp,9)
        rect3Sp:setBlendFunc(blendFunc)
        rect3Sp:setScale(0)
        rect3Sp:setRotation(45)
        rect3Sp:runAction(CCSpawn:createWithTwoActions(CCScaleTo:create(0.4,1.7),CCFadeTo:create(0.4,0)))
    end

    local function closeFun2()
        --消失扩散方块2
        local rect2Sp = CCSprite:createWithSpriteFrameName("ac_double112019_spRect3.png")
        rect2Sp:setAnchorPoint(ccp(0.5,0.5))
        rect2Sp:setPosition(ccp(G_VisibleSizeWidth*0.5,bgLayerY))
        self.dialogLayer:addChild(rect2Sp,10)
        rect2Sp:setBlendFunc(blendFunc)
        rect2Sp:setScale(0)
        rect2Sp:runAction(CCSpawn:createWithTwoActions(CCScaleTo:create(0.4,1),CCFadeTo:create(0.4,0)))

        --消失扩散方块4
        local rect4Sp = CCSprite:createWithSpriteFrameName("ac_double112019_spRect3.png")
        rect4Sp:setAnchorPoint(ccp(0.5,0.5))
        rect4Sp:setPosition(ccp(G_VisibleSizeWidth*0.5,bgLayerY))
        self.dialogLayer:addChild(rect4Sp,11)
        rect4Sp:setBlendFunc(blendFunc)
        rect4Sp:setScale(0)
        rect4Sp:setRotation(45)
        rect4Sp:runAction(CCSpawn:createWithTwoActions(CCScaleTo:create(0.4,1.7),CCFadeTo:create(0.4,0)))
    end

    local function closeFun3()
        local rectSp = CCSprite:createWithSpriteFrameName("ac_double112019_spRect2.png")
        rectSp:setAnchorPoint(ccp(0.5,0.5))
        rectSp:setPosition(ccp(G_VisibleSizeWidth*0.5,bgLayerY))
        self.dialogLayer:addChild(rectSp,12)
        rectSp:setBlendFunc(blendFunc)
        rectSp:setScale(0)
        local acArr1 = CCArray:create()
        acArr1:addObject(CCMoveTo:create(0.5,ccp(boxPosX,boxPosY)))
        acArr1:addObject(CCScaleTo:create(0.5,0.65))
        acArr1:addObject(CCRotateBy:create(0.5,360))

        local acArr = CCArray:create()
        acArr:addObject(CCScaleTo:create(0.3,1.35))
        acArr:addObject(CCScaleTo:create(0.26,1))
        acArr:addObject(CCSpawn:create(acArr1))
        acArr:addObject(CCCallFuncN:create(playSpGiftIconAc))
        acArr:addObject(CCFadeTo:create(0.3,0))
        acArr:addObject(CCCallFuncN:create(closeDialog))
        rectSp:runAction(CCSequence:create(acArr))
    end
    
    local function startClose()
        if self.isCloseing1 ~= true and self.isOpened == true then
            self.isCloseing1 = true
            self.bgLayer:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.2,1,0.02),CCScaleTo:create(0.2,1,0)))
            local acArr=CCArray:create()
            acArr:addObject(CCDelayTime:create(0.13))
            acArr:addObject(CCCallFuncN:create(closeFun1))
            acArr:addObject(CCDelayTime:create(0.1))
            acArr:addObject(CCCallFuncN:create(closeFun2))
            acArr:addObject(CCDelayTime:create(0.07))
            acArr:addObject(CCCallFuncN:create(closeFun3))
            self.dialogLayer:runAction(CCSequence:create(acArr))
        end
    end
    

    local function buyHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        local diffGems,realPrice,costG0
        if acDouble112019VoApi:isVer2021() == true then
            local temp = self.price2 - acDouble112019VoApi:getG0Num()
            if temp < 0 then
                temp = 0
            end
            realPrice = temp
            costG0 = self.price2 - realPrice
        end
        local function buyRequest(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.double112019 then
                startClose()
                acDouble112019VoApi:updateData(sData.data.double112019)
                
                if acDouble112019VoApi:isVer2021() == true then
                    diffGems = playerVoApi:getGems()-realPrice
                else
                    diffGems = playerVoApi:getGems()-self.price2
                end
                playerVoApi:setValue("gems",diffGems)
                if sData.data.double112019.r then
                    local reward=FormatItem(sData.data.double112019.r)
                    for k,v in pairs(reward) do
                        if v.type == "h" then
                            heroVoApi:addSoul(v.key, tonumber(v.num))
                        else
                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                        end
                    end
                    G_showRewardTip(reward,true)
                end
            end
        end
        local function sureFun()
            socketHelper:double112019SpGiftBuy(buyRequest,self.shopId,self.price2)
        end
        if acDouble112019VoApi:isVer2021() == true then
            G_checkGem(self.price2,getlocal("ac_double112021_gemTips",{costG0,realPrice}),self.layerNum,sureFun)
        else
            G_checkGem(self.price2,getlocal("ac_double112019_buySpGift",{self.price2}),self.layerNum,sureFun)
        end
    end

    local btnPic1, btnPic2 = "ac_germancard_btn2.png","ac_germancard_btn22.png"
    if vo and vo.appear == 3 then
        btnPic1, btnPic2 = "newUI_btn8.png","newUI_btn8.png"
    end
    local buyBtn=GetButtonItem(btnPic1,btnPic2,btnPic1,buyHandler,1,getlocal("ac_double112019_spGift_buy"),G_t29,31)
    buyBtn:setAnchorPoint(ccp(1,0))
    local buyMenu=CCMenu:createWithItem(buyBtn);
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    buyMenu:setPosition(ccp(bkgW-20-80,10))
    if acDouble112019VoApi:isVer2021() == true then
        buyMenu:setPosition(ccp(bkgW-180,160))
    elseif vo and vo.appear == 3 then
        local btnScale = 225/G_getW(buyBtn)
        buyBtn:setScale(btnScale)
        buyMenu:setPosition(ccp(bkgW-145, 140))
        local tabBtnLabel=tolua.cast(buyBtn:getChildByTag(31),"CCLabelTTF")
        tabBtnLabel:setColor(G_ColorWhite)
        tabBtnLabel:setFontSize(G_getLS(22, 18)/btnScale)
    end
    self.bgLayer:addChild(buyMenu,1)
    buyMenu:setOpacity(0)

    --ui面板
    local function showBgLayer()
        self.bgLayer:setVisible(true)
        local ccEaseOutMove=CCEaseOut:create(CCMoveTo:create(0.5,ccp(bgLayerX,bgLayerY)),3)
        local ccEaseOutScale=CCEaseOut:create(CCScaleTo:create(0.33, 0.3),3)

        local acArr=CCArray:create()
        acArr:addObject(ccEaseOutScale)
        acArr:addObject(CCScaleTo:create(0.17, 1.035))
        acArr:addObject(CCScaleTo:create(0.83, 1))

        local acArr2 = CCArray:create()
        acArr2:addObject(ccEaseOutMove)
        acArr2:addObject(CCSequence:create(acArr))
        acArr2:addObject(CCRotateBy:create(0.33, 360))

        self.bgLayer:runAction(CCSpawn:create(acArr2))


        --ui面板亮光
        local rect1Sp = CCSprite:createWithSpriteFrameName("ac_double112019_spRect1.png")
        rect1Sp:setAnchorPoint(ccp(0.5,0.5))
        rect1Sp:setPosition(ccp(bkgW*0.5,bkgH*0.5))
        self.bgLayer:addChild(rect1Sp,5)
        rect1Sp:setScale(4)
        rect1Sp:setBlendFunc(blendFunc)

        local acArr=CCArray:create()
        acArr:addObject(CCFadeTo:create(0.43, 0))
        acArr:addObject(CCFadeTo:create(0.07, 255))
        acArr:addObject(CCFadeTo:create(0.5, 0))
        rect1Sp:runAction(CCSequence:create(acArr))
    end
    
    --面板后拖尾(拖尾1，拖尾2 一样)
    local function showRect1()
        local rect1Sp = CCSprite:createWithSpriteFrameName("ac_double112019_spRect1.png")
        rect1Sp:setAnchorPoint(ccp(0.5,0.5))
        rect1Sp:setPosition(ccp(boxPosX,boxPosY))
        self.dialogLayer:addChild(rect1Sp,3)
        rect1Sp:setScale(0.4)
        rect1Sp:setRotation(180)
        rect1Sp:setBlendFunc(blendFunc)

        local ccEaseOutMove=CCEaseOut:create(CCMoveTo:create(0.5,ccp(bgLayerX,bgLayerY)),3)
        local ccEaseOutScale=CCEaseOut:create(CCScaleTo:create(0.33, 1.2),3)

        local acArr = CCArray:create()
        acArr:addObject(ccEaseOutMove)
        acArr:addObject(CCSequence:createWithTwoActions(ccEaseOutScale,CCScaleTo:create(0.17, 4.12)))
        acArr:addObject(CCRotateTo:create(0.5, 0))
        acArr:addObject(CCSequence:createWithTwoActions(CCDelayTime:create(0.1),CCFadeTo:create(0.4, 0)))

        rect1Sp:runAction(CCSpawn:create(acArr))
    end

    local function showBuyBtn( ... ) 
        buyMenu:runAction(CCSpawn:createWithTwoActions(CCEaseOut:create(CCMoveTo:create(0.85, ccp(buyMenu:getPositionX()+80,buyMenu:getPositionY())),3),CCFadeTo:create(0.1, 255)))
        if acDouble112019VoApi:isVer2021() == true or (vo and vo.appear == 3) then
        else
            girlSp:runAction(CCSpawn:createWithTwoActions(CCEaseOut:create(CCMoveTo:create(0.83, ccp(girlSp:getPositionX()-100,girlSp:getPositionY())),3),CCFadeTo:create(0.1, 255)))
        end
    end
    
    --窗口和窗口外发光
    local function showWindow()
        tvBg:runAction(CCScaleTo:create(0.2,1,1))

        local windowSp = CCSprite:createWithSpriteFrameName("ac_double112019_spWindow.png")
        windowSp:setAnchorPoint(ccp(0.5,0.5))
        windowSp:setScaleX((tvBg:getContentSize().width+ 40)/windowSp:getContentSize().width)
        windowSp:setScaleY((tvBg:getContentSize().height+40)/windowSp:getContentSize().height)
        windowSp:setPosition(ccp(tvBg:getPositionX() + tvBg:getContentSize().width*0.5,tvBg:getPositionY() + tvBg:getContentSize().height*0.5))
        self.bgLayer:addChild(windowSp,2)
        windowSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.5),CCFadeTo:create(0.5,0)))
        windowSp:setBlendFunc(blendFunc)

        lightTSp:setVisible(true)
        local acArr1 = CCArray:create()
        acArr1:addObject(CCScaleTo:create(0.23, 4, 6))
        acArr1:addObject(CCScaleTo:create(0.2, 3, 3))
        acArr1:addObject(CCScaleTo:create(0.27, 2.4, 0.8))
        acArr1:addObject(CCScaleTo:create(0.6, 1.2, 0))

        local acArr=CCArray:create()
        -- acArr:addObject(CCMoveTo:create(0.23,ccp(bgLayerX,bgLayerY+bkgH*0.5)))
        acArr:addObject(CCMoveTo:create(0.23,ccp(bkgW*0.5,bkgH)))
        acArr:addObject(CCSequence:create(acArr1))
        acArr:addObject(CCSequence:createWithTwoActions(CCDelayTime:create(1.3),CCFadeTo:create(0.65, 0)))

        lightTSp:runAction(CCSpawn:create(acArr))


        lightBSp:setVisible(true)
        local acArr1 = CCArray:create()
        acArr1:addObject(CCScaleTo:create(0.23, 4, 6))
        acArr1:addObject(CCScaleTo:create(0.2, 3, 3))
        acArr1:addObject(CCScaleTo:create(0.27, 2.4, 0.8))
        acArr1:addObject(CCScaleTo:create(0.6, 1.2, 0))

        local acArr=CCArray:create()
        -- acArr:addObject(CCMoveTo:create(0.23,ccp(bgLayerX,bgLayerY-bkgH*0.5)))
        acArr:addObject(CCMoveTo:create(0.23,ccp(bkgW*0.5,0)))
        acArr:addObject(CCSequence:create(acArr1))
        acArr:addObject(CCSequence:createWithTwoActions(CCDelayTime:create(1.3),CCFadeTo:create(0.65, 0)))

        lightBSp:runAction(CCSpawn:create(acArr))
    end

    local function showTitleBar()
        titleBarL:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.23, 1.15,1),CCScaleTo:create(0.65, 1, 1)))
        titleBarL2:runAction(CCSequence:createWithTwoActions(CCFadeTo:create(0.23,1),CCFadeTo:create(0.65,0)))
        titleBarR:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.23, 1.15,1),CCScaleTo:create(0.65, 1, 1)))
        titleBarR2:runAction(CCSequence:createWithTwoActions(CCFadeTo:create(0.23,1),CCFadeTo:create(0.65,0)))
    end

    local function showBigSp()
        local bigSp = CCSprite:createWithSpriteFrameName("ac_double112019_spBig.png")
        bigSp:setAnchorPoint(ccp(0.5,0.5))
        bigSp:setPosition(ccp(bgLayerX,bgLayerY))
        self.dialogLayer:addChild(bigSp,2)
        bigSp:setBlendFunc(blendFunc)
        bigSp:setScale(6)
        bigSp:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.1, 2.4),CCScaleTo:create(0.75, 0)))

        local redTSp = CCSprite:createWithSpriteFrameName("ac_double112019_spRed.png")
        redTSp:setAnchorPoint(ccp(0.5,1))
        redTSp:setPosition(ccp(bkgW*0.5,bkgH))
        self.bgLayer:addChild(redTSp,7)
        redTSp:setBlendFunc(blendFunc)
        redTSp:setScaleX(2)
        redTSp:setScaleY(6)
        redTSp:setOpacity(0)
        local seq = CCSequence:createWithTwoActions(CCScaleTo:create(0.4, 2, 1.6),CCScaleTo:create(0.5, 2, 0))
        redTSp:runAction(CCSpawn:createWithTwoActions(seq,CCFadeTo:create(0.1, 255)))


        local redBSp = CCSprite:createWithSpriteFrameName("ac_double112019_spRed.png")
        redBSp:setAnchorPoint(ccp(0.5,0))
        redBSp:setPosition(ccp(bkgW*0.5,0))
        self.bgLayer:addChild(redBSp,7)
        redBSp:setBlendFunc(blendFunc)
        redBSp:setScaleX(2)
        redBSp:setScaleY(6)
        redBSp:setOpacity(0)
        local seq = CCSequence:createWithTwoActions(CCScaleTo:create(0.4, 2, 1.6),CCScaleTo:create(0.5, 2, 0))
        redBSp:runAction(CCSpawn:createWithTwoActions(seq,CCFadeTo:create(0.1, 255)))
        
    end

    local function showTitle()
        titleLb:setVisible(true)
        titleLb:setScale(5)
        titleLb:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.2, 0.9),CCScaleTo:create(0.15, 1)))

        local seq = CCSequence:createWithTwoActions(CCDelayTime:create(0.07),CCFadeTo:create(0.13,0))
        barLSp:runAction(CCSpawn:createWithTwoActions(seq,CCScaleTo:create(0.2, 1.1)))

        local seq = CCSequence:createWithTwoActions(CCDelayTime:create(0.07),CCFadeTo:create(0.13,0))
        barRSp:runAction(CCSpawn:createWithTwoActions(seq,CCScaleTo:create(0.2, 1.1)))

        self.isOpened = true
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),startClose);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    self.dialogLayer:setBSwallowsTouches(true)

    local acArr=CCArray:create()
    acArr:addObject(CCFadeTo:create(0.33,255))
    acArr:addObject(CCCallFuncN:create(showBgLayer))--ui面板/ui面板亮光
    acArr:addObject(CCDelayTime:create(0.1))
    acArr:addObject(CCCallFuncN:create(showRect1))--面板后拖尾1，延迟0.1秒
    acArr:addObject(CCDelayTime:create(0.1))
    acArr:addObject(CCCallFuncN:create(showRect1))--面板后拖尾2，延迟0.2秒
    acArr:addObject(CCDelayTime:create(0.13))--购买按钮/角色，延时0.33秒
    acArr:addObject(CCCallFuncN:create(showBuyBtn))
    acArr:addObject(CCDelayTime:create(0.03))
    acArr:addObject(CCCallFuncN:create(showWindow))--图标和窗口/窗口外发光/横光，延迟0.36秒
    acArr:addObject(CCDelayTime:create(0.07))--标题两边花纹 延时0.43秒
    if vo and vo.appear == 3 then
    else
        acArr:addObject(CCCallFuncN:create(showTitleBar))
    end
    acArr:addObject(CCDelayTime:create(0.07))
    acArr:addObject(CCCallFuncN:create(showBigSp))--背后大光/红条，延时0.5秒
    acArr:addObject(CCDelayTime:create(0.1))
    acArr:addObject(CCCallFuncN:create(showTitle))--标题/长条，延时0.6秒
    touchDialogBg:runAction(CCSequence:create(acArr))

    return self.dialogLayer
end

function acDouble112019SpDialog:tick()
    if self.isOpened == true and self.isCloseing1 ~= true then
        local endTs=acDouble112019VoApi:getSpGiftData()
        if endTs and endTs > 0 then
            if self.cdLb then
                self.cdLb:setString(getlocal("costTime1",{GetTimeStrForFleetSlot(endTs)}))
            end
        end
    end
end

function acDouble112019SpDialog:dispose()
    if self.parentDialog then
        self.parentDialog:removeSpSmallDialog()
        self.parentDialog = nil
    end
    self.giftTb = nil
    self.price1 = nil
    self.price2 = nil
    self.shopId = nil
    self.cdLb = nil
    
    self.isOpened = nil
end

