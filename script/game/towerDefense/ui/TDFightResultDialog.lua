TDFightResultDialog=smallDialog:new()
function TDFightResultDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/unionDrill/unionDrillMapImage3.plist")
    spriteController:addTexture("public/unionDrill/unionDrillMapImage3.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/towerDefence/tdResult.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end

function TDFightResultDialog:init(layerNum,parent,resultData, isOther)

    if isOther~=nil then
    else
        TDGuideMgr:endNewGuid()
    end

    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = 365
    self.dialogHeight = 435

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local isWin = resultData.isWin

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("unionDrill_resultBg.png",CCRect(105, 160, 2, 2),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    dialogBg:setAnchorPoint(ccp(0.5,1))
    dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-305)
    self.dialogLayer:addChild(dialogBg,1)
    self.bgLayer=dialogBg

    local cid=TDMapSceneVoApi:getCurChapterCfg().level
    local leaveItem
    if isWin==false then
        dialogBg:setOpacity(0)

        local loseSymbolSp = CCSprite:createWithSpriteFrameName("unionDrill_loseSymbol.png")
        loseSymbolSp:setAnchorPoint(ccp(0.5,0))
        loseSymbolSp:setPosition(320,G_SH-430)
        self.dialogLayer:addChild(loseSymbolSp,2)

        -- 标题 战斗失败
        local titleLb = GetTTFLabelWrap(getlocal("oceanExpedition_battle_result_2"),G_getLS(28,23),CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(215,85)
        loseSymbolSp:addChild(titleLb)

        G_addSp(loseSymbolSp, ccp(215, -30), "td_rst_lose_start.png", {anchorCcp=ccp(0.5,1)})

        if isOther~=nil then
            local function sureFun(a,b,tag)
                self:close()
                G_closeAllCommonDialog()
                infoStationVoApi:showMainDialog(self.layerNum)
            end
            G_addBtn(self.dialogLayer, self.layerNum, ccp(G_SW*0.5, G_SH-800), getlocal("td_lb6"), "td_sel_btn2.png", "td_sel_btn2.png", sureFun, {anchorCcp=ccp(0.5,0), touchNum=16, scale=1.2})
        else
            -- 重来
            local function againFun(a,b,tag)
                self:close()
                TDMapSceneVoApi:quitGame(cid)
            end
            G_addBtn(self.dialogLayer, self.layerNum, ccp(G_SW*0.3, G_SH-800), getlocal("td_lb3"), "td_sel_btn1.png", "td_sel_btn1.png", againFun, {anchorCcp=ccp(0.5,0), touchNum=16, scale=1.2})

            local function sureFun(a,b,tag)
                self:close()
                TDMapSceneVoApi:quitGame(cid)
            end
            G_addBtn(self.dialogLayer, self.layerNum, ccp(G_SW*0.7, G_SH-800), getlocal("td_lb6"), "td_sel_btn2.png", "td_sel_btn2.png", sureFun, {anchorCcp=ccp(0.5,0), touchNum=16, scale=1.2})
        end

    else
        local addY=-90
        dialogBg:setScaleY(0)
        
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


        -- star
        local starBkg=G_addSp(self.dialogLayer, ccp(G_SW*0.5, G_SH-510), "td_rst_win_start.png", {anchorCcp=ccp(0.5,1)})
        local sbw=G_getW(starBkg)
        local sbh=G_getH(starBkg)
        local starNum,needStar3=TDMapSceneVoApi:getStarNum()
        local xTb={sbw*0.5-70, sbw*0.5, sbw*0.5+70}
        for i=1,3 do
            local starPic=i<=starNum and "td_rst_win_start1.png" or "td_rst_win_start2.png"
            G_addSp(starBkg, ccp(xTb[i], sbh*0.5), starPic , {anchorCcp=ccp(0.5,0.5)})
        end

        local ax=0.5
        -- local nextId=TDMapSceneVoApi:getCurChapterCfg().level+1
        -- local hasChapter=TDSelectChapterVoApi:getChaptInfoById(nextId)
        -- local nextIsLock=hasChapter and TDSelectChapterVoApi:isLock(nextId)
        -- if nextIsLock==false then
        --     local function nextFun(a,b,tag)
        --         self:close()
        --         local cid=TDMapSceneVoApi:getCurChapterCfg().level
        --         TDMapSceneVoApi:quitGame(cid)
        --     end
        --     G_addBtn(self.dialogLayer, self.layerNum, ccp(G_SW*0.3,G_SH-800), getlocal("td_lb1"), "td_sel_btn1.png", "td_sel_btn1.png", nextFun, {anchorCcp=ccp(0.5,0), touchNum=16, scale=1.2})
        -- else
            -- ax=0.5
        -- end

        local function sureFun(a,b,tag)
            self:close()
            if isOther~=nil then
                local function onRequestCallBack()
                    self:close()
                    G_closeAllCommonDialog()
                    infoStationVoApi:showMainDialog(self.layerNum)
                end
                infoStationVoApi:requestGameEnd(isOther,onRequestCallBack)
            else
                local nextCid=TDMapSceneVoApi:getNextChapterCfg().level
                TDMapSceneVoApi:quitGame(nextCid)
            end
        end
        G_addBtn(self.dialogLayer, self.layerNum, ccp(G_SW*ax,G_SH-800), getlocal("td_lb6"), "td_sel_btn2.png", "td_sel_btn2.png", sureFun, {anchorCcp=ccp(0.5,0), touchNum=16, scale=1.2})

        if starNum<3 then
            G_addWrapLb(self.dialogLayer, ccp(70, G_SH-680), getlocal("td_lb19", {needStar3}), G_getLS(22,18), 500, {anchorCcp=ccp(0,0.5), lbType="center"})
        end
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(1, 1, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self:show()

end

function TDFightResultDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil
    self = nil

    spriteController:removePlist("public/unionDrill/unionDrillMapImage3.plist")
    spriteController:removeTexture("public/unionDrill/unionDrillMapImage3.png")
end




