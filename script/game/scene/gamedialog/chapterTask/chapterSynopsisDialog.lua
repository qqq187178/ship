-- 剧情任务内容介绍面板
chapterSynopsisDialog={}

function chapterSynopsisDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.dialogLayer = nil
    self.bgLayer = nil
    self.layerNum = nil
    self.step = 1
    self.maxStep = nil
    self.actionSpList = nil
    G_ap("public/chapterTask/chapterTaskImage")
    G_ap("boatImage/newUI2/newGuide/newGuideImage3")
    G_ap("public/player/createRoleImage")
    return nc
end


--用户处理特殊需求,没有可以不写此方法
function chapterSynopsisDialog:init(layerNum,waitTime)
    self.layerNum = layerNum
    self.maxStep = chapterTaskVoApi:getChapterMaxStep()
    self.dialogLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    self.bgLayer:setAnchorPoint(ccp(0,0))
    self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.bgLayer:setPosition(ccp(0,0))
    self.dialogLayer:addChild(self.bgLayer)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    
    if waitTime and waitTime > 0 then
        local function startFun()
            self.bgLayer:stopAllActions()
            self:gotoStart()
        end
        local seq=CCSequence:createWithTwoActions(CCDelayTime:create(waitTime),CCCallFunc:create(startFun))
        self.bgLayer:runAction(seq)
    else
        self:gotoStart()
    end
    return self.dialogLayer
end

--章节
function chapterSynopsisDialog:gotoStart()
    local function callback( ... )
        PlayEffect(audioCfg.mouseClick)
        if self.step == 1 then
            self:gotoNext()
        end
    end
    --背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp = LuaCCSprite:createWithFileName("public/chapterTask/chapterTask_synopsisBg.jpg",callback)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    bgSp:setScaleY(G_VisibleSizeHeight/bgSp:getContentSize().height)
    self.bgLayer:addChild(bgSp)
    bgSp:setTouchPriority(-(self.layerNum-1)*20-2)

    local posX,posY = G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-150
    local titleBg = CCSprite:createWithSpriteFrameName("chapterTask_syTitleBg.png")
    titleBg:setAnchorPoint(ccp(0.5,0.5))
    titleBg:setScaleX(8.9)
    titleBg:setScaleY(0)
    self.bgLayer:addChild(titleBg)
    titleBg:setPosition(ccp(posX,posY))
    titleBg:setTag(11)

    local chapterLb=GetTTFLabel(getlocal("task_tab3_fb_lab4",{chapterTaskVoApi:getChapterIndex()}),G_t4)
    local chapterNameLb = GetTTFLabel(getlocal("chapterTask_chapterName_"..chapterTaskVoApi:getChapterIndex()),G_t5)
    chapterLb:setAnchorPoint(ccp(0.5,0))
    chapterLb:setPosition(ccp(posX,posY+5))
    self.bgLayer:addChild(chapterLb)
    chapterNameLb:setAnchorPoint(ccp(0.5,1))
    chapterNameLb:setPosition(ccp(posX,posY-5))
    self.bgLayer:addChild(chapterNameLb)
    chapterLb:setOpacity(0)
    chapterNameLb:setOpacity(0)
    chapterLb:setTag(12)
    chapterNameLb:setTag(13)

    local leftArrowSp1=CCSprite:createWithSpriteFrameName("chapterTask_syArrow.png")
    leftArrowSp1:setAnchorPoint(ccp(0.5,0.5))
    leftArrowSp1:setPosition(ccp(235,posY))
    self.bgLayer:addChild(leftArrowSp1)
    leftArrowSp1:setTag(14)

    local leftArrowSp2=CCSprite:createWithSpriteFrameName("chapterTask_syArrow.png")
    leftArrowSp2:setAnchorPoint(ccp(0.5,0.5))
    leftArrowSp2:setPosition(ccp(284,posY))
    self.bgLayer:addChild(leftArrowSp2)
    leftArrowSp2:setOpacity(0)
    leftArrowSp2:setTag(15)

    local rightArrowSp1=CCSprite:createWithSpriteFrameName("chapterTask_syArrow.png")
    rightArrowSp1:setAnchorPoint(ccp(0.5,0.5))
    rightArrowSp1:setPosition(ccp(G_VisibleSizeWidth-235,posY))
    self.bgLayer:addChild(rightArrowSp1)
    rightArrowSp1:setFlipX(true)
    rightArrowSp1:setTag(16)

    local rightArrowSp2=CCSprite:createWithSpriteFrameName("chapterTask_syArrow.png")
    rightArrowSp2:setAnchorPoint(ccp(0.5,0.5))
    rightArrowSp2:setPosition(ccp(G_VisibleSizeWidth-284,posY))
    self.bgLayer:addChild(rightArrowSp2)
    rightArrowSp2:setFlipX(true)
    rightArrowSp2:setOpacity(0)
    rightArrowSp2:setTag(17)

    posY = G_VisibleSizeHeight*0.5
    local circleSp1 = CCSprite:createWithSpriteFrameName("chapterTask_syCircle1.png")
    circleSp1:setAnchorPoint(ccp(0.5,0.5))
    circleSp1:setPosition(ccp(G_VisibleSizeWidth*0.5,posY))
    self.bgLayer:addChild(circleSp1)
    circleSp1:setTag(41)
    circleSp1:setOpacity(0)
    circleSp1:setScale(0.2)

    local circleSp2 = CCSprite:createWithSpriteFrameName("chapterTask_syCircle2.png")
    circleSp2:setAnchorPoint(ccp(0.5,0.5))
    circleSp2:setPosition(ccp(G_VisibleSizeWidth*0.5,posY))
    self.bgLayer:addChild(circleSp2)
    circleSp2:setTag(42)
    circleSp2:setOpacity(0)
    circleSp2:setScale(0.76)

    local anchorSp1=CCSprite:createWithSpriteFrameName("chapterTask_syAnchor9.png")
    anchorSp1:setAnchorPoint(ccp(0.5,0.5))
    anchorSp1:setPosition(ccp(G_VisibleSizeWidth*0.5,posY))
    self.bgLayer:addChild(anchorSp1)
    -- anchorSp1:setScale(0.53)
    anchorSp1:setOpacity(0)
    anchorSp1:setTag(21)

    local anchorSp2=CCSprite:createWithSpriteFrameName("chapterTask_syAnchor3.png")
    anchorSp2:setAnchorPoint(ccp(0.5,0.5))
    anchorSp2:setPosition(ccp(G_VisibleSizeWidth*0.5,posY))
    self.bgLayer:addChild(anchorSp2)
    anchorSp2:setOpacity(255 * 0.1)
    anchorSp2:setScale(5.49)
    anchorSp2:setTag(22)


    local glowSp1 = CCSprite:createWithSpriteFrameName("chapterTask_syGlow1.png")
    glowSp1:setAnchorPoint(ccp(0.5,0.5))
    glowSp1:setScale(2.3)
    glowSp1:setPosition(ccp(G_VisibleSizeWidth*0.5,posY))
    self.bgLayer:addChild(glowSp1)
    glowSp1:setTag(31)
    glowSp1:setOpacity(0)

    local glowSp2 = CCSprite:createWithSpriteFrameName("chapterTask_syGlow2.png")
    glowSp2:setAnchorPoint(ccp(0.5,0.5))
    glowSp2:setScale(2)
    glowSp2:setPosition(ccp(G_VisibleSizeWidth*0.5,posY))
    self.bgLayer:addChild(glowSp2)
    glowSp2:setTag(32)
    glowSp2:setOpacity(0)

    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    leftArrowSp1:setBlendFunc(blendFunc)
    rightArrowSp2:setBlendFunc(blendFunc)
    glowSp1:setBlendFunc(blendFunc)
    glowSp2:setBlendFunc(blendFunc)

    --动画
    self.actionSpList = {}
    --标题栏
    titleBg:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.13,8.9,1.4),CCScaleTo:create(0.14,8.9,1)))
    self.actionSpList[1] = titleBg
    chapterLb:runAction(CCFadeTo:create(0.4,255))
    self.actionSpList[2] = chapterLb
    chapterNameLb:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.13),CCFadeTo:create(0.4,255)))
    self.actionSpList[3] = chapterNameLb
    leftArrowSp1:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.13),CCSpawn:createWithTwoActions(CCMoveTo:create(0.4,ccp(leftArrowSp1:getPositionX() - 291,leftArrowSp1:getPositionY())),CCFadeTo:create(0.4,0))))
    leftArrowSp2:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.07),CCSpawn:createWithTwoActions(CCMoveTo:create(0.26,ccp(leftArrowSp2:getPositionX() - 195,leftArrowSp2:getPositionY())),CCFadeTo:create(0.26,255))))
    self.actionSpList[4] = leftArrowSp1
    self.actionSpList[5] = leftArrowSp2
    rightArrowSp1:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.13),CCSpawn:createWithTwoActions(CCMoveTo:create(0.4,ccp(rightArrowSp1:getPositionX() + 291,rightArrowSp1:getPositionY())),CCFadeTo:create(0.4,0))))
    rightArrowSp2:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.07),CCSpawn:createWithTwoActions(CCMoveTo:create(0.26,ccp(rightArrowSp2:getPositionX() + 195,rightArrowSp2:getPositionY())),CCFadeTo:create(0.26,255))))
    self.actionSpList[6] = rightArrowSp1
    self.actionSpList[7] = rightArrowSp2
    local function showCircleSp1( ... )
        local circleSp1 = tolua.cast(self.bgLayer:getChildByTag(41),"CCSprite")
        if circleSp1 then
            circleSp1:setOpacity(255)
            circleSp1:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.14,1.25),CCScaleTo:create(0.2,1)))
            circleSp1:runAction(CCRepeatForever:create(CCRotateTo:create(4,-720)))
        end
    end
    circleSp1:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.13),CCCallFunc:create(showCircleSp1)))
    self.actionSpList[8] = circleSp1
    local function showCircleSp2( ... )
        local circleSp2 = tolua.cast(self.bgLayer:getChildByTag(42),"CCSprite")
        if circleSp2 then
            circleSp2:setOpacity(255)
            circleSp2:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.07,0.46),CCScaleTo:create(0.13,1)))
            circleSp2:runAction(CCRepeatForever:create(CCRotateTo:create(8,720)))
        end
    end
    circleSp2:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.13),CCCallFunc:create(showCircleSp2)))
    self.actionSpList[9] = circleSp2
    --船锚
    local pzArr=CCArray:create()
    for kk=4,9 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("chapterTask_syAnchor"..kk..".png")
        if frame then
            pzArr:addObject(frame)
        end
    end
    for kk=1,3 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("chapterTask_syAnchor"..kk..".png")
        if frame then
            pzArr:addObject(frame)
        end
    end
    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.07)
    local acArr = CCArray:create()
    acArr:addObject(CCFadeTo:create(0.13,255))
    acArr:addObject(CCScaleTo:create(0.14,0.44+0.47))
    acArr:addObject(CCScaleTo:create(0.06,0.72+0.47))
    acArr:addObject(CCScaleTo:create(0.14,0.56+0.47))
    anchorSp2:runAction(CCSpawn:createWithTwoActions(CCSequence:create(acArr),CCAnimate:create(animation)))
    self.actionSpList[10] = anchorSp2
    local function showAnchorSp1()
        if self and self.step == 1 and self.bgLayer then
            local anchorSp1 = tolua.cast(self.bgLayer:getChildByTag(21),"CCSprite")
            if anchorSp1 then
                anchorSp1:setOpacity(255)
                local pzArr=CCArray:create()
                for kk=1,9 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("chapterTask_syAnchor"..kk..".png")
                    if frame then
                        pzArr:addObject(frame)
                    end
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.1)
                anchorSp1:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
            end
            local anchorSp2 = tolua.cast(self.bgLayer:getChildByTag(22),"CCSprite")
            if anchorSp2 then
                self.actionSpList[10] = nil
                anchorSp2:stopAllActions()
                anchorSp2:removeFromParentAndCleanup(true)
                anchorSp2 = nil
            end
        end
    end
    anchorSp1:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.53),CCCallFunc:create(showAnchorSp1)))
    self.actionSpList[11] = anchorSp1
    local function showGlowSp1()
        if self and self.step == 1 and self.bgLayer then
            local glowSp1 = tolua.cast(self.bgLayer:getChildByTag(31),"CCSprite")
            if glowSp1 then
                glowSp1:setOpacity(255)
                glowSp1:runAction(CCSpawn:createWithTwoActions(CCScaleTo:create(0.13,4),CCFadeTo:create(0.26,0)))
            end
        end
    end
    glowSp1:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.27),CCCallFunc:create(showGlowSp1)))
    self.actionSpList[12] = glowSp1
    local function showGlowSp2()
        if self and self.step == 1 and self.bgLayer then
            local glowSp2 = tolua.cast(self.bgLayer:getChildByTag(32),"CCSprite")
            if glowSp2 then
                glowSp2:setOpacity(255)
                local spawnAc = CCSpawn:createWithTwoActions(CCSequence:createWithTwoActions(CCScaleTo:create(0.66,2.2),CCScaleTo:create(0.57,2)),CCSequence:createWithTwoActions(CCFadeTo:create(0.66,0.3*255),CCFadeTo:create(0.57,255)))
                glowSp2:runAction(CCRepeatForever:create(spawnAc))
            end
        end
    end
    glowSp2:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.27),CCCallFunc:create(showGlowSp2)))
    self.actionSpList[13] = glowSp2

    local function nextFun()
        self.bgLayer:stopAllActions()
        if self.step == 1 then
            self:gotoNext()
        end
    end
    local seq=CCSequence:createWithTwoActions(CCDelayTime:create(3),CCCallFunc:create(nextFun))
    self.bgLayer:runAction(seq)
end

--出现美女+描述文字
function chapterSynopsisDialog:gotoNext()
    self.step = self.step + 1

    if self.actionSpList then
        for k,v in pairs(self.actionSpList) do
            if v and v:getParent() ~= nil then
                v:stopAllActions()
            end
        end
        self.actionSpList = nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    if self.step == 2 then
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/chapterTask/chapterTask_synopsisBg.jpg")
    end

    local function showTaskDialog()
        chapterTaskVoApi:showDialog(self.layerNum)
        self:close()
    end

    if self.step > self.maxStep then
        chapterTaskVoApi:finishSynopsis(showTaskDialog)
        do return end
    end

    local guidLabel
    local acTime = 0.15

    local function resetGuidLabel( ... )
        guidLabel:setString(getlocal("chapterTask_synopsis_"..chapterTaskVoApi:getChapterIndex().."_"..(self.step-1)))
    end

    local function callback( ... )
        PlayEffect(audioCfg.mouseClick)
        --前一句的文字都显示出来之后才能调到下一句
        if guidLabel and guidLabel:getOpacity() == 255 then
            self.step = self.step + 1
            if self.step > self.maxStep then
                chapterTaskVoApi:finishSynopsis(showTaskDialog)
                do return end
            end
            local acArr = CCArray:create()
            acArr:addObject(CCFadeTo:create(acTime,0))
            acArr:addObject(CCCallFuncN:create(resetGuidLabel))
            acArr:addObject(CCFadeTo:create(acTime,255))
            guidLabel:runAction(CCSequence:create(acArr))
        end
    end

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),callback)
    self.bgLayer:setAnchorPoint(ccp(0,0))
    self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.bgLayer:setPosition(ccp(0,0))
    self.dialogLayer:addChild(self.bgLayer)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    local girlSp=CCSprite:createWithSpriteFrameName("guide3_hero_man1.png")
   
    guidLabel=GetTTFLabelWrap(getlocal("chapterTask_synopsis_"..chapterTaskVoApi:getChapterIndex().."_"..(self.step-1)),G_getLS(20,16),CCSize(G_VisibleSizeWidth-girlSp:getContentSize().width+10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    
    local guidBar = LuaCCScale9Sprite:createWithSpriteFrameName("chapterTask_syPanel.png",CCRect(3, 180, 1, 1),function ()end)--对话背景
    -- guidBar:setContentSize(CCSizeMake(G_VisibleSizeWidth,math.max(guidLabel:getContentSize().height+90,guidBar:getContentSize().height)))
    guidBar:setContentSize(CCSizeMake(G_VisibleSizeWidth,guidBar:getContentSize().height))
    guidBar:setAnchorPoint(ccp(0,0))
    guidBar:setPosition(ccp(0,300))
    self.bgLayer:addChild(guidBar)
    guidBar:setScaleY(0.1)

    local titleBg = CCSprite:createWithSpriteFrameName("chapterTask_syGuidBg.png")
    titleBg:setAnchorPoint(ccp(0,1))
    titleBg:setPosition(ccp(-titleBg:getContentSize().width,guidBar:getContentSize().height - 2))
    guidBar:addChild(titleBg)

    local titleLb = GetTTFLabel(getlocal("newUI_speed_lb39"),G_getLS(20,16))
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(ccp(girlSp:getContentSize().width-10,titleBg:getPositionY()-titleBg:getContentSize().height * 0.5))
    guidBar:addChild(titleLb)
    titleLb:setOpacity(0)

    guidLabel:setAnchorPoint(ccp(0,1))
    guidBar:addChild(guidLabel) --添加文本框
    guidLabel:setColor(G_ColorBlue)
    guidLabel:setOpacity(0)
    guidLabel:setPosition(ccp(girlSp:getContentSize().width-20,titleBg:getPositionY() - titleBg:getContentSize().height - 10))
    
    girlSp:setAnchorPoint(ccp(0,0))
    guidBar:addChild(girlSp)
    girlSp:setPosition(ccp(-girlSp:getContentSize().width-20,0))

    local arrowSp = CCSprite:createWithSpriteFrameName("chapterTask_syArrow2.png")
    arrowSp:setAnchorPoint(ccp(0.5,0.5))
    arrowSp:setPosition(ccp(G_VisibleSizeWidth-50,30))
    guidBar:addChild(arrowSp)
    arrowSp:setOpacity(0)

    self.actionSpList = {}
    
    local function girlSpAc( ... )
        girlSp:runAction(CCMoveTo:create(acTime,ccp(0,girlSp:getPositionY())))
        table.insert(self.actionSpList, girlSp)

        local moveTo = CCMoveTo:create(0.5,CCPointMake(arrowSp:getPositionX(),arrowSp:getPositionY()+5))
        local moveBack = CCMoveTo:create(0.5,CCPointMake(arrowSp:getPositionX(),arrowSp:getPositionY()-5))
        arrowSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(moveTo,moveBack)))
        arrowSp:setOpacity(255)

        table.insert(self.actionSpList, arrowSp)
    end

    local function titleBgAc( ... )
        titleBg:runAction(CCMoveTo:create(acTime,ccp(girlSp:getContentSize().width-30,titleBg:getPositionY())))
        table.insert(self.actionSpList, titleBg)
    end

    local function otherAc( ... )
        titleLb:runAction(CCFadeTo:create(acTime,255))
        table.insert(self.actionSpList, titleLb)

        guidLabel:runAction(CCFadeTo:create(acTime,255))
        table.insert(self.actionSpList, guidLabel)
    end
    local acArr = CCArray:create()
    acArr:addObject(CCScaleTo:create(acTime,1))
    acArr:addObject(CCCallFuncN:create(girlSpAc))
    acArr:addObject(CCDelayTime:create(acTime))
    acArr:addObject(CCCallFuncN:create(titleBgAc))
    acArr:addObject(CCDelayTime:create(acTime))
    acArr:addObject(CCCallFuncN:create(otherAc))
    guidBar:runAction(CCSequence:create(acArr))
    self.actionSpList[1] = guidBar
end

function chapterSynopsisDialog:close()
    if self.actionSpList then
        for k,v in pairs(self.actionSpList) do
            if v and v:getParent() ~= nil then
                v:stopAllActions()
            end
        end
        self.actionSpList = nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    if self.dialogLayer and tolua.cast(self.dialogLayer,"CCLayer") then
      self.dialogLayer:removeFromParentAndCleanup(true)
    end
    self.dialogLayer = nil

    G_rp("public/chapterTask/chapterTaskImage")
    G_rp("boatImage/newUI2/newGuide/newGuideImage3")
    G_rp("public/player/createRoleImage")
    
    self.layerNum=nil
    self.step = nil
    self.maxStep = nil
    self = nil
end