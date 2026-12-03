acFirstRechargeDialog=smallDialog:new()

function acFirstRechargeDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index= self
    self.layerNum=layerNum
    self.isOpened = nil
    self.isCloseing1=nil

    G_ap("public/ac_scshl")
    G_ap("public/acDouble112019")
    G_ap("public/acDouble112019Ac")
    return nc
end

function acFirstRechargeDialog:init(globalPosTb, acVo)
    self.acVo = acVo
    self.price1 = 11111
    self.price2 = 11
    self.shopId = 1
    self.globalPosTb=globalPosTb
    self.giftTb = FormatItem(self.acVo.reward,true)

    self.isUseAmi = nil
    self.closeUseAmi = nil

    self.dialogLayer=CCLayer:create()

    local showIndex = (self.shopId % 4) + 1
    local fontSize=G_getLS(20,16)

    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE

    local bgLayerX,bgLayerY = G_VisibleSizeWidth*0.5, G_VisibleSizeHeight*0.5
    local boxPosX,boxPosY = G_SW-50, G_SH-235
    if mainUiQuickBtn then
        local globalPos = mainUiQuickBtn:getBtnGlobalPos("firstRecharge")
        if globalPos then
            boxPosX = globalPos.x
            boxPosY = globalPos.y
        end
    end
    self.bgLayer = G_addSp(self.dialogLayer, ccp(boxPosX,boxPosY), "ac_scshl_bkg.png", {anchorCcp=ccp(0.5,0.5), childNum=20})
    self.bgLayer:setVisible(false)
    local bkgW=self.bgLayer:getContentSize().width
    local bkgH=self.bgLayer:getContentSize().height

    local titleBg = CCSprite:createWithSpriteFrameName("ac_scshl_title.png")
    titleBg:setAnchorPoint(ccp(0.5,0.5))
    titleBg:setPosition(ccp(bkgW*0.5,bkgH+15))
    self.bgLayer:addChild(titleBg,1)

    local titleLb=GetTTFLabelWrap(getlocal("ac_double112019_spGift"),G_getLS(30,24),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setColor(G_ColorYellow)
    titleLb:setPosition(ccp(bkgW*0.5, titleBg:getPositionY()))
    self.bgLayer:addChild(titleLb,3)
    titleLb:setVisible(false)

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
    
    local descStr=getlocal("activity_"..self.acVo.type.."_des",{acFirstRechargeVoApi:getMulGems()+1})
    local descLb =GetTTFLabelWrap(descStr,fontSize,CCSizeMake(450,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,0))
    descLb:setPosition(330,345)
    self.bgLayer:addChild(descLb)
    -- descLb:setColor(G_ColorYellow)

    self.cdLb=GetTTFLabelWrap("",fontSize,CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.cdLb:setAnchorPoint(ccp(0.5,0))
    self.cdLb:setPosition(323,310)
    self.bgLayer:addChild(self.cdLb)
    self.cdLb:setColor(G_ColorYellow)

    local originalPriceX = 500

    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_scshl_iconnBkg.png",CCRect(20,20,2,1),function ()end)
    tvBg:setContentSize(CCSizeMake(280,172+10))
    tvBg:setAnchorPoint(ccp(0,0))
    tvBg:setPosition(ccp(280,150))
    self.bgLayer:addChild(tvBg,1)
    tvBg:setScaleY(0)

    if self.giftTb then
        local len = SizeOfTable(self.giftTb)
        local pox,poy = tvBg:getContentSize().width*0.5 - 80,tvBg:getContentSize().height-50
        for i=1,len do
            local reward = self.giftTb[len-i+1]
            if reward then
                if i==4 then
                  pox=pox-160
                  poy=poy-90
                end

                print("fjdslfjdsljf", reward)
                G_dayin(reward)

                if reward.key == "gems" then
                  name = getlocal("doubleGems")
                  if acFirstRechargeVoApi:getMulGems() and acFirstRechargeVoApi:getMulGems()>1 then

                    if G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
                        name=tostring(acFirstRechargeVoApi:getMulGems()*100).."% Бонус"
                    else
                        name = getlocal("firstRechargeGems2",{acFirstRechargeVoApi:getMulGems()+1})
                    end
                  end

                  reward.num=name
                end

                local rewardSp,scale=G_getItemIcon(reward,68,true,self.layerNum,nil,nil,nil,nil,nil,true)
                rewardSp:setAnchorPoint(ccp(0.5,0.5))
                rewardSp:setPosition(ccp(pox,poy))
                rewardSp:setTouchPriority(-(self.layerNum-1)*20-3)
                tvBg:addChild(rewardSp)
                pox = pox + 80
            end
        end
    end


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


    local function playSpGiftIconAc()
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
    

    local function hadReward(tag,object)
    end

    local function getReward(tag,object)
      self:getFirstRechargeReward()
    end

    local function gotoCharge(tag,object)
      G_goToDialog("gb", self.layerNum+1, true)
    end

    self.flag = tonumber(self.acVo.c)
    local buyBtn
    if self.flag >= tonumber(self.acVo.v) then
        buyBtn =GetButtonItem("ac_scshl_btn2.png","ac_scshl_btn1.png","ac_scshl_btn1.png",getReward,nil,getlocal("newGiftsReward"),28, 111)
    else
      if self.flag < 0 then
        buyBtn =GetButtonItem("ac_scshl_btn2.png","ac_scshl_btn1.png","ac_scshl_btn1.png",hadReward,nil,getlocal("activity_hadReward"),28, 111)
        buyBtn:setEnabled(false)
      else
        buyBtn =GetButtonItem("ac_scshl_btn2.png","ac_scshl_btn1.png","ac_scshl_btn1.png",gotoCharge,nil,getlocal("recharge"),28, 111);
        -- buyBtn:setScale(0.8)
      end
    end

    local tabBtnLabel=tolua.cast(buyBtn:getChildByTag(111),"CCLabelTTF")
    tabBtnLabel:setColor(G_weakWarningColor)
    -- local buyBtn=GetButtonItem("ac_scshl_btn2.png","ac_scshl_btn1.png","ac_scshl_btn1.png",buyHandler,1,getlocal("ac_double112019_spGift_buy"),G_t29)
    buyBtn:setAnchorPoint(ccp(1,0))
    local buyMenu=CCMenu:createWithItem(buyBtn);
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    buyMenu:setPosition(ccp(bkgW-135,35))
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
        -- girlSp:runAction(CCSpawn:createWithTwoActions(CCEaseOut:create(CCMoveTo:create(0.83, ccp(girlSp:getPositionX()-100,girlSp:getPositionY())),3),CCFadeTo:create(0.1, 255)))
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
        -- titleBarL:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.23, 1.15,1),CCScaleTo:create(0.65, 1, 1)))
        -- titleBarL2:runAction(CCSequence:createWithTwoActions(CCFadeTo:create(0.23,1),CCFadeTo:create(0.65,0)))
        -- titleBarR:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.23, 1.15,1),CCScaleTo:create(0.65, 1, 1)))
        -- titleBarR2:runAction(CCSequence:createWithTwoActions(CCFadeTo:create(0.23,1),CCFadeTo:create(0.65,0)))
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
    acArr:addObject(CCCallFuncN:create(showTitleBar))
    acArr:addObject(CCDelayTime:create(0.07))
    acArr:addObject(CCCallFuncN:create(showBigSp))--背后大光/红条，延时0.5秒
    acArr:addObject(CCDelayTime:create(0.1))
    acArr:addObject(CCCallFuncN:create(showTitle))--标题/长条，延时0.6秒
    touchDialogBg:runAction(CCSequence:create(acArr))

    return self.dialogLayer
end

function acFirstRechargeDialog:getFirstRechargeReward()

  local function getRewardSuccess(fn,data)

    local ret,sData=base:checkServerData(data)
    if ret==true then

        PlayEffect(audioCfg.mouseClick)
        
        local awardTab=FormatItem(self.acVo.reward,true)
        -- 添加奖励
        for k,v in pairs(awardTab) do
            print("数值是",k,v.key)
            if v.key=="gem" or v.key=="gems" then
                awardTab[k].num=tonumber(self.acVo.c)
            end
            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
        end

        self.acVo.c = -1
        self.acVo.over = true
        self.acVo.hasData=false
        eventDispatcher:dispatchEvent("activity.firstRechargeComplete")
        eventDispatcher:dispatchEvent("activity.firstRechargeComplete2")
        -- self.tick()
        G_showRewardTip(awardTab)
        self:close()
        -- smallDialog:showRewardDialog("TankInforPanel.png",CCSizeMake(500,600),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("activity_getReward")},25,awardTab)  
    end
  end
  socketHelper:activityFinished("firstRecharge", getRewardSuccess)
end

-- function acFirstRechargeDialog:tick()
--   if self ~= nil and self.acVo ~= nil then
--     local flag = tonumber(self.acVo.c)
--     if flag ~= self.flag then
--       activityVoApi:updateShowState(self.acVo)
--       self:doSomething()
--     end
--   end 
-- end

function acFirstRechargeDialog:dispose()
    G_rp("public/ac_scshl")
    G_rp("public/acDouble112019")
    G_rp("public/acDouble112019Ac")
    self.giftTb = nil
    self.price1 = nil
    self.price2 = nil
    self.shopId = nil
    self.cdLb = nil
    
    self.isOpened = nil
end
