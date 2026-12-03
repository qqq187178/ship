-- 联合军演 结算面板
unionDrillResultSD=smallDialog:new()
function unionDrillResultSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/unionDrill/unionDrillMapImage3.plist")
    spriteController:addTexture("public/unionDrill/unionDrillMapImage3.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

function unionDrillResultSD:init(layerNum,parent,resultData)


    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = 365
    self.dialogHeight = 435

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local isWin = resultData.win

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("unionDrill_resultBg.png",CCRect(105, 160, 2, 2),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    dialogBg:setAnchorPoint(ccp(0.5,1))
    dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-305)
    self.dialogLayer:addChild(dialogBg,1)
    self.bgLayer=dialogBg

    local function leaveHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
        G_closeAllCommonDialog()
        G_closeAllSmallDialog()
        unionDrillVoApi:showMainDialog(4)
    end
    local leaveItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",leaveHandler,nil,getlocal("unionDrill_leave"),G_getLS(25,18))
    leaveItem:setAnchorPoint(ccp(0.5,1))
    leaveItem:setPosition(self.dialogWidth/2,-50)

    local btnMenu = CCMenu:createWithItem(leaveItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu)

    if G_checkIsSameNumber(isWin,0)==true then

        local loseSymbolSp = CCSprite:createWithSpriteFrameName("unionDrill_loseSymbol.png")
        loseSymbolSp:setAnchorPoint(ccp(0.5,0))
        loseSymbolSp:setPosition(self.dialogWidth/2,self.dialogHeight-50)
        dialogBg:addChild(loseSymbolSp)

        -- 标题 战斗失败
        local titleLb = GetTTFLabelWrap(getlocal("oceanExpedition_battle_result_2"),G_getLS(28,23),CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(215,85)
        loseSymbolSp:addChild(titleLb)

        local yellowBg = CCSprite:createWithSpriteFrameName("unionDrill_yellowBg.png")
        yellowBg:setAnchorPoint(ccp(0.5,1))
        yellowBg:setPosition(self.dialogWidth/2,self.dialogHeight-100)
        dialogBg:addChild(yellowBg)

        local promptLb = GetTTFLabelWrap(getlocal("unionDrill_resultPrompt"),G_getLS(23,20),CCSizeMake(yellowBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        promptLb:setAnchorPoint(ccp(0.5,0.5))
        promptLb:setPosition(getCenterPoint(yellowBg))
        yellowBg:addChild(promptLb)

        local descLb = GetTTFLabelWrap(getlocal("unionDrill_resultPrompt1"),G_getLS(23,20),CCSizeMake(280,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0.5,1))
        descLb:setPosition(yellowBg:getPositionX(),yellowBg:getPositionY()-yellowBg:getContentSize().height-40)
        dialogBg:addChild(descLb)
    else

        local mvpNameStr = resultData.mvp
        local durationTime = resultData.time
        local killNum = resultData.kill
        local score = resultData.score
        local score1 = resultData.score1

        dialogBg:setScaleY(0)
        leaveItem:setOpacity(0)

        -- 添加one one模式
        local function addOneModel(targetSp)
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_ONE
            blendFunc.dst = GL_ONE
            targetSp:setBlendFunc(blendFunc)
        end

        -- 移除自己
        local function removeSelf(target)
            target:removeFromParentAndCleanup(true)
        end

        -- 炸光
        local boomLightSp = CCSprite:createWithSpriteFrameName("unionDrill_boomLight.png")
        boomLightSp:setPosition(296,G_VisibleSizeHeight-262)
        boomLightSp:setScale(6)
        self.dialogLayer:addChild(boomLightSp,7)
        addOneModel(boomLightSp)

        -- 炎球
        local boomEffectSp = CCSprite:createWithSpriteFrameName("unionDrill_boomEffect.png")
        boomEffectSp:setPosition(320,G_VisibleSizeHeight-480)
        boomEffectSp:setScale(4.5)
        self.dialogLayer:addChild(boomEffectSp,7)
        addOneModel(boomEffectSp)

        -- 第一个v
        local vFlagSp1 = CCSprite:createWithSpriteFrameName("unionDrill_vsFlag.png")
        vFlagSp1:setPosition(320,G_VisibleSizeHeight-303)
        vFlagSp1:setScale(30)
        self.dialogLayer:addChild(vFlagSp1,4)

        -- 第二个v
        local vFlagSp2 = CCSprite:createWithSpriteFrameName("unionDrill_vsFlag.png")
        vFlagSp2:setPosition(320,G_VisibleSizeHeight-303)
        vFlagSp2:setOpacity(0)
        self.dialogLayer:addChild(vFlagSp2,7)
        addOneModel(vFlagSp2)

        -- 白色圆环
        local whiteCircleSp = CCSprite:createWithSpriteFrameName("unionDrill_whiteCircle.png")
        whiteCircleSp:setPosition(320,G_VisibleSizeHeight-291.5)
        whiteCircleSp:setScale(0)
        self.dialogLayer:addChild(whiteCircleSp,3)

        -- 红色圆环
        local redCircleSp = CCSprite:createWithSpriteFrameName("unionDrill_redCircle.png")
        redCircleSp:setPosition(320,G_VisibleSizeHeight-291.5)
        redCircleSp:setScale(0)
        self.dialogLayer:addChild(redCircleSp,3)
        addOneModel(redCircleSp)

        -- 左侧序列帧
        local leftActionSp = CCSprite:createWithSpriteFrameName("unionDrill_leftLight1.png")
        leftActionSp:setPosition(157,G_VisibleSizeHeight-195)
        self.dialogLayer:addChild(leftActionSp,2)

        -- 右侧序列帧
        local rightActionSp = CCSprite:createWithSpriteFrameName("unionDrill_leftLight1.png")
        rightActionSp:setPosition(482,G_VisibleSizeHeight-195)
        rightActionSp:setFlipX(true)
        self.dialogLayer:addChild(rightActionSp,2)

        -- 标题框
        local titleBgSp = CCSprite:createWithSpriteFrameName("unionDrill_lightBg0.png")
        titleBgSp:setPosition(320,G_VisibleSizeHeight-307.5)
        self.dialogLayer:addChild(titleBgSp,4)

        -- 标题 战斗胜利
        local titleLb = GetTTFLabelWrap(getlocal("oceanExpedition_battle_result_1"),G_getLS(28,23),CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(299,145)
        titleLb:setOpacity(0)
        titleBgSp:addChild(titleLb)

        local yellowBg = CCSprite:createWithSpriteFrameName("unionDrill_yellowBg.png")
        yellowBg:setAnchorPoint(ccp(0.5,1))
        yellowBg:setPosition(self.dialogWidth/2,self.dialogHeight-100)
        yellowBg:setOpacity(0)
        dialogBg:addChild(yellowBg)

        local mvpSp = CCSprite:createWithSpriteFrameName("unionDrill_mvpSymbol.png")
        mvpSp:setAnchorPoint(ccp(0,0.5))
        mvpSp:setPosition(35,yellowBg:getContentSize().height/2)
        mvpSp:setOpacity(0)
        yellowBg:addChild(mvpSp)

        local mvpNameLb = GetTTFLabelWrap(mvpNameStr,G_getLS(23,20),CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        mvpNameLb:setAnchorPoint(ccp(0,0.5))
        mvpNameLb:setPosition(mvpSp:getPositionX()+mvpSp:getContentSize().width+10,mvpSp:getPositionY())
        mvpNameLb:setOpacity(0)
        yellowBg:addChild(mvpNameLb)

        local timeLb = GetTTFLabelWrap(getlocal("unionDrill_resultTime",{GetTimeStrForFleetSlot(durationTime)}),G_getLS(23,20),CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        timeLb:setAnchorPoint(ccp(0,1))
        timeLb:setPosition(G_getLS(65,40),yellowBg:getPositionY()-yellowBg:getContentSize().height-45)
        timeLb:setColor(G_PropertyColor23)
        timeLb:setOpacity(0)
        dialogBg:addChild(timeLb)

        local killNumLb = GetTTFLabelWrap(getlocal("unionDrill_resultKillNum",{killNum}),G_getLS(23,20),CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        killNumLb:setAnchorPoint(ccp(0,1))
        killNumLb:setPosition(timeLb:getPositionX(),timeLb:getPositionY()-timeLb:getContentSize().height-20)
        killNumLb:setColor(G_PropertyColor23)
        killNumLb:setOpacity(0)
        dialogBg:addChild(killNumLb)

        local rewardLb = GetTTFLabelWrap(getlocal("activity_xuyuanlu_getGolds",{""}),G_getLS(23,20),CCSizeMake(85,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        rewardLb:setAnchorPoint(ccp(0,1))
        rewardLb:setPosition(timeLb:getPositionX(),killNumLb:getPositionY()-killNumLb:getContentSize().height-20)
        rewardLb:setOpacity(0)
        dialogBg:addChild(rewardLb)

        local coinIcon=CCSprite:createWithSpriteFrameName("unionDrill_coin.png")
        coinIcon:setAnchorPoint(ccp(0,0.5))
        coinIcon:setPosition(rewardLb:getPositionX()+rewardLb:getContentSize().width+5,rewardLb:getPositionY()-rewardLb:getContentSize().height/2)
        coinIcon:setScale(60/coinIcon:getContentSize().height)
        coinIcon:setOpacity(0)
        dialogBg:addChild(coinIcon)

        local rewardNumLb = GetTTFLabel("x"..score,G_getLS(23,20))
        rewardNumLb:setAnchorPoint(ccp(0,0.5))
        rewardNumLb:setPosition(coinIcon:getPositionX()+60,coinIcon:getPositionY())
        rewardNumLb:setOpacity(0)
        dialogBg:addChild(rewardNumLb)

        local coinIcon2
        local rewardNumLb2
        if score1 then
            coinIcon2=CCSprite:createWithSpriteFrameName("unionDrill_coin2.png")
            coinIcon2:setAnchorPoint(ccp(0,0.5))
            coinIcon2:setPosition(G_getPx(coinIcon), G_getPy(coinIcon)-66)
            coinIcon2:setScale(60/coinIcon2:getContentSize().height)
            coinIcon2:setOpacity(0)
            dialogBg:addChild(coinIcon2)

            rewardNumLb2 = GetTTFLabel("x"..score1,G_getLS(23,20))
            rewardNumLb2:setAnchorPoint(ccp(0,0.5))
            rewardNumLb2:setPosition(coinIcon2:getPositionX()+60,coinIcon2:getPositionY())
            rewardNumLb2:setOpacity(0)
            dialogBg:addChild(rewardNumLb2)
        end

        ----------------------------------------------
        -- 炸光动画
        local boomScaleAc = CCScaleTo:create(0.2,0,0)
        local acFunc=CCCallFuncN:create(removeSelf)
        local seq = CCSequence:createWithTwoActions(boomScaleAc,acFunc)
        boomLightSp:runAction(seq)

        -- 炎球动画
        local boomFadeAc = CCFadeOut:create(0.4)
        acFunc=CCCallFuncN:create(removeSelf)
        seq = CCSequence:createWithTwoActions(boomFadeAc,acFunc)
        boomEffectSp:runAction(seq)

        -- 第1个v动画
        local v1ScaleAc1 = CCScaleTo:create(0.15,3,3)
        local v1ScaleAc2 = CCScaleTo:create(0.16,1,1)
        local function v1EndHandler()
            -- 第2个v动画
            local v2FadeAc1 = CCFadeIn:create(0.13)
            local v2FadeAc2 = CCFadeOut:create(0.27)
            local acFuncTmp=CCCallFuncN:create(removeSelf)
            local acArrayTmp = CCArray:create()
            acArrayTmp:addObject(v2FadeAc1)
            acArrayTmp:addObject(v2FadeAc2)
            acArrayTmp:addObject(acFuncTmp)
            local seqTmp = CCSequence:create(acArrayTmp)
            vFlagSp2:runAction(seqTmp)
        end
        acFunc=CCCallFuncN:create(v1EndHandler)
        local vDelayT = CCDelayTime:create(0.03)
        local acArray = CCArray:create()
        acArray:addObject(vDelayT)
        acArray:addObject(v1ScaleAc1)
        acArray:addObject(v1ScaleAc2)
        acArray:addObject(acFunc)
        seq = CCSequence:create(acArray)
        vFlagSp1:runAction(seq)

        -- 白色圆环动画
        local whiteScaleAc1 = CCScaleTo:create(0.13,1.5,1.5)
        local whiteScaleAc2 = CCScaleTo:create(0.14,1,1)
        seq = CCSequence:createWithTwoActions(whiteScaleAc1,whiteScaleAc2)
        whiteCircleSp:runAction(seq)

        -- 红色圆环动画
        local redScaleAc1 = CCScaleTo:create(0.13,2.7,2.7)
        local redFadeIn = CCFadeIn:create(0.13)
        local redSpawn1 = CCSpawn:createWithTwoActions(redScaleAc1,redFadeIn)
        local redScaleAc2 = CCScaleTo:create(0.4,3.5,3.5)
        local redFadeOut = CCFadeOut:create(0.36)
        local redSpawn2 = CCSpawn:createWithTwoActions(redScaleAc2,redFadeOut)
        acArray = CCArray:create()
        acArray:addObject(redSpawn1)
        acArray:addObject(redSpawn2)
        acArray:addObject(acFunc)
        seq = CCSequence:create(acArray)
        redCircleSp:runAction(seq)

        local function runOrderAction(targetSp,st,et,picName,delayT)
            local acArrayTmp = CCArray:create()
            for kk=st,et do
                local nameStr = picName..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                acArrayTmp:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(acArrayTmp)
            animation:setDelayPerUnit(0.07)
            local animate=CCAnimate:create(animation)
            local delayTime = CCDelayTime:create(delayT)
            local seqTmp = CCSequence:createWithTwoActions(delayTime,animate)
            targetSp:runAction(seqTmp)
        end
        -- 左侧序列帧
        runOrderAction(leftActionSp,1,9,"unionDrill_leftLight",0.2)
        -- 右侧序列帧
        runOrderAction(rightActionSp,1,9,"unionDrill_leftLight",0.2)
        -- 标题动画
        runOrderAction(titleBgSp,0,13,"unionDrill_lightBg",0.27)

        -- 蓝色面板动画
        local blueBgDelay = CCDelayTime:create(0.2)
        local blueBgScaleAc = CCScaleTo:create(0.33,1,1)
        seq = CCSequence:createWithTwoActions(blueBgDelay,blueBgScaleAc)
        dialogBg:runAction(seq)

        -- 标题文字动画
        local titleDelay = CCDelayTime:create(0.73)
        local titleFadeIn = CCFadeIn:create(0.2)
        seq = CCSequence:createWithTwoActions(titleDelay,titleFadeIn)
        titleLb:runAction(seq)

        local function showContentAction(targetSp)
            -- 显示动画
            local delayT = CCDelayTime:create(0.47)
            local fadeIn = CCFadeIn:create(0.33)
            seq = CCSequence:createWithTwoActions(delayT,fadeIn)
            targetSp:runAction(seq)
        end

        showContentAction(leaveItem)
        showContentAction(yellowBg)
        showContentAction(mvpSp)
        showContentAction(mvpNameLb)
        showContentAction(timeLb)
        showContentAction(killNumLb)
        showContentAction(coinIcon)
        showContentAction(rewardLb)
        showContentAction(rewardNumLb)
        showContentAction(coinIcon2)
        showContentAction(rewardNumLb2)
        
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("unionDrill_blackBg.png",CCRect(1, 1, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self:show()
end

function unionDrillResultSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil
    self = nil

    spriteController:removePlist("public/unionDrill/unionDrillMapImage3.plist")
    spriteController:removeTexture("public/unionDrill/unionDrillMapImage3.png")
end




