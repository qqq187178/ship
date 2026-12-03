xxlFightSceneResultDialog=smallDialog:new()
function xxlFightSceneResultDialog:new()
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

function xxlFightSceneResultDialog:init(layerNum,parent,resultData)


    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = 365
    self.dialogHeight = 435

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local isWin = resultData.isWin
    local rd=resultData.reward or {}
    local isHasRd=false
    for k,v in pairs(rd) do
        isHasRd=true
    end
    local addY=0
    if isHasRd==false then
        addY=-200
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("unionDrill_resultBg.png",CCRect(105, 160, 2, 2),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    dialogBg:setAnchorPoint(ccp(0.5,1))
    dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-305)
    self.dialogLayer:addChild(dialogBg,1)
    self.bgLayer=dialogBg

    local leaveItem
    if isWin==false then
        dialogBg:setOpacity(0)

        local loseSymbolSp = CCSprite:createWithSpriteFrameName("unionDrill_loseSymbol.png")
        loseSymbolSp:setAnchorPoint(ccp(0.5,0))
        loseSymbolSp:setPosition(320,600)
        self.dialogLayer:addChild(loseSymbolSp,2)

        -- 标题 战斗失败
        local titleLb = GetTTFLabelWrap(getlocal("oceanExpedition_battle_result_2"),G_getLS(28,23),CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(215,85)
        loseSymbolSp:addChild(titleLb)

        local fhNum=xxlMag:ins().fhNum
        local costNum=sxrpgCfg.resurgenceCost[fhNum+1]
        local function goOnHandler()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.sxrpg then
                    xxlMag:ins():updateData(sData.data.sxrpg)

                    local diffGems = playerVoApi:getGems()-costNum
                    playerVoApi:setValue("gems",diffGems)

                    xxlMag:ins().fhNum=xxlMag:ins().fhNum+1
                    -- 复活
                    xxlFightSceneVoApi:fhSolider()

                    self:close()
                end
            end
            local function goOnFun()
                socketHelper:sxrpg_revive(fhNum+1, costNum, realSwitchSubTab)
            end
            if costNum and costNum>0 then
                G_checkGem(costNum, getlocal("ac_jhxg_lb4",{costNum}),self.layerNum,goOnFun)
            else
                fightFun()
            end
        end
        if fhNum<sxrpgCfg.resurgenceLimit then
            local cx=self.dialogWidth/2
            local sy=135
            XXL_getSp(self.dialogLayer, ccp(320,520), "IconGold.png", {anchorCcp=ccp(1,0.5)})
            XXL_getLb(self.dialogLayer, ccp(320,520), costNum, 22, {anchorCcp=ccp(0,0.5)})
            XXL_getBtn(self.dialogLayer, self.layerNum, ccp(320,500), getlocal("xxl_fight_lb17"), "ac_common_btn3.png","ac_common_btn4.png", goOnHandler, {anchorCcp=ccp(0.5,1), touchNum=6, childNum=2})
        end

        local function overHandler()
            self:close()
            G_closeAllCommonDialog()
            xxlDialog:showDialog(4)
        end
        XXL_getBtn(self.dialogLayer, self.layerNum, ccp(320,420), getlocal("xxl_fight_lb18"), "ac_common_btn3.png","ac_common_btn4.png", overHandler, {anchorCcp=ccp(0.5,1), touchNum=6, childNum=2})

    else
        dialogBg:setScaleY(0)
        local function nextHandler()
            self:close()
            eventDispatcher:dispatchEvent("Event_xxl_fight_nextChapter")
        end
        local function sureHandler()
            self:close()
            G_closeAllCommonDialog()
            xxlDialog:showDialog(4)
        end
        local chapterId=xxlMag:ins():getCurChapter()
        local posY=G_is5x(500,320)
        if (isWin==true and chapterId==0) or chapterId==sxrpgCfg.maxChapter then
            leaveItem=XXL_getBtn(self.dialogLayer, self.layerNum, ccp(320,posY), getlocal("xxl_fight_lb18"), "ac_common_btn3.png","ac_common_btn4.png", sureHandler, {anchorCcp=ccp(0.5,1), touchNum=6, childNum=2, opacity=0})
        else
            leaveItem=XXL_getBtn(self.dialogLayer, self.layerNum, ccp(320,posY), getlocal("xxl_fight_lb16"), "ac_common_btn3.png","ac_common_btn4.png", nextHandler, {anchorCcp=ccp(0.5,1), touchNum=6, childNum=2, opacity=0})
        end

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
        boomLightSp:setPosition(296,G_VisibleSizeHeight-262+addY)
        boomLightSp:setScale(6)
        self.dialogLayer:addChild(boomLightSp,7)
        addOneModel(boomLightSp)

        -- 炎球
        local boomEffectSp = CCSprite:createWithSpriteFrameName("unionDrill_boomEffect.png")
        boomEffectSp:setPosition(320,G_VisibleSizeHeight-480+addY)
        boomEffectSp:setScale(4.5)
        self.dialogLayer:addChild(boomEffectSp,7)
        addOneModel(boomEffectSp)

        -- 第一个v
        local vFlagSp1 = CCSprite:createWithSpriteFrameName("unionDrill_vsFlag.png")
        vFlagSp1:setPosition(320,G_VisibleSizeHeight-303+addY)
        vFlagSp1:setScale(30)
        self.dialogLayer:addChild(vFlagSp1,4)

        -- 第二个v
        local vFlagSp2 = CCSprite:createWithSpriteFrameName("unionDrill_vsFlag.png")
        vFlagSp2:setPosition(320,G_VisibleSizeHeight-303+addY)
        vFlagSp2:setOpacity(0)
        self.dialogLayer:addChild(vFlagSp2,7)
        addOneModel(vFlagSp2)

        -- 白色圆环
        local whiteCircleSp = CCSprite:createWithSpriteFrameName("unionDrill_whiteCircle.png")
        whiteCircleSp:setPosition(320,G_VisibleSizeHeight-291.5+addY)
        whiteCircleSp:setScale(0)
        self.dialogLayer:addChild(whiteCircleSp,3)

        -- 红色圆环
        local redCircleSp = CCSprite:createWithSpriteFrameName("unionDrill_redCircle.png")
        redCircleSp:setPosition(320,G_VisibleSizeHeight-291.5+addY)
        redCircleSp:setScale(0)
        self.dialogLayer:addChild(redCircleSp,3)
        addOneModel(redCircleSp)

        -- 左侧序列帧
        local leftActionSp = CCSprite:createWithSpriteFrameName("unionDrill_leftLight1.png")
        leftActionSp:setPosition(157,G_VisibleSizeHeight-195+addY)
        self.dialogLayer:addChild(leftActionSp,2)

        -- 右侧序列帧
        local rightActionSp = CCSprite:createWithSpriteFrameName("unionDrill_leftLight1.png")
        rightActionSp:setPosition(482,G_VisibleSizeHeight-195+addY)
        rightActionSp:setFlipX(true)
        self.dialogLayer:addChild(rightActionSp,2)

        -- 标题框
        local titleBgSp = CCSprite:createWithSpriteFrameName("unionDrill_lightBg0.png")
        titleBgSp:setPosition(320,G_VisibleSizeHeight-307.5+addY)
        self.dialogLayer:addChild(titleBgSp,4)

        -- 标题 战斗胜利
        local titleLb = GetTTFLabelWrap(getlocal("oceanExpedition_battle_result_1"),G_getLS(28,23),CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(299,145)
        titleLb:setOpacity(0)
        titleBgSp:addChild(titleLb)

        local rewardLb,rewardNumLb,coinIcon,yellowBg
       if isHasRd==true then
            -- yellowBg = CCSprite:createWithSpriteFrameName("unionDrill_yellowBg.png")
            -- yellowBg:setAnchorPoint(ccp(0.5,1))
            -- yellowBg:setPosition(self.dialogWidth/2,self.dialogHeight-100)
            -- yellowBg:setOpacity(0)
            -- dialogBg:addChild(yellowBg)

            -- XXL_getLb(yellowBg, XXL_getCenterP(yellowBg), getlocal("xxl_fight_lb14",{999}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
            
            rewardLb = XXL_getLb(dialogBg, ccp(65,250), getlocal("activity_xuyuanlu_getGolds",{""}), G_getLS(22,18), {anchorCcp=ccp(0,1)})
            
            local ccpTb=ccp(rewardLb:getPositionX()+rewardLb:getContentSize().width+5,rewardLb:getPositionY()-rewardLb:getContentSize().height/2)
        
            local item=FormatItem(rd)[1]
            coinIcon=G_addItem(dialogBg, self.layerNum+1, ccpTb, 60, item, {anchorCcp=ccp(0,0.5), touchNum=5, opacity=0})

            rewardNumLb = GetTTFLabel("x"..item.num,G_getLS(23,20))
            rewardNumLb:setAnchorPoint(ccp(0,0.5))
            rewardNumLb:setPosition(coinIcon:getPositionX()+62,coinIcon:getPositionY())
            rewardNumLb:setOpacity(0)
            dialogBg:addChild(rewardNumLb)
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

        -- 标题文字动画
        local titleDelay = CCDelayTime:create(0.73)
        local titleFadeIn = CCFadeIn:create(0.2)
        seq = CCSequence:createWithTwoActions(titleDelay,titleFadeIn)
        titleLb:runAction(seq)

        local function showContentAction(targetSp,idx)
            print("........x.....", idx)
            -- 显示动画
            local delayT = CCDelayTime:create(0.47)
            local fadeIn = CCFadeIn:create(0.33)
            seq = CCSequence:createWithTwoActions(delayT,fadeIn)
            targetSp:runAction(seq)
        end

        showContentAction(leaveItem,1)
        if isHasRd==true then
            -- 蓝色面板动画
            local blueBgDelay = CCDelayTime:create(0.2)
            local blueBgScaleAc = CCScaleTo:create(0.33,1,1)
            seq = CCSequence:createWithTwoActions(blueBgDelay,blueBgScaleAc)
            dialogBg:runAction(seq)

            -- showContentAction(yellowBg,2)
            showContentAction(coinIcon,3)
            showContentAction(rewardLb,4)
            showContentAction(rewardNumLb,5)
        end
        
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("unionDrill_blackBg.png",CCRect(1, 1, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self:show()
end

function xxlFightSceneResultDialog:dispose()
    xxlMag:ins().fightOver=false
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil
    self = nil

    spriteController:removePlist("public/unionDrill/unionDrillMapImage3.plist")
    spriteController:removeTexture("public/unionDrill/unionDrillMapImage3.png")
end




