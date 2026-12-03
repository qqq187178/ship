
-- 巅峰竞技场 段位改变小面板
peakArenaGradeChangeSD=smallDialog:new()
function peakArenaGradeChangeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/peakArena/peakArenaChangeImage.plist")
    spriteController:addTexture("public/peakArena/peakArenaChangeImage.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end

function peakArenaGradeChangeSD:init(layerNum,parent,closeCallBack,oldGrade,oldRank,newGrade,newRank)

    self.layerNum = layerNum
    self.parent = parent
    self.closeCallBack = closeCallBack
    self.oldGrade = oldGrade -- 变化的值
    self.oldRank = oldRank
    self.newGrade = newGrade
    self.newRank = newRank
    self.changeFlag = 1 -- 默认上升
    if self.oldGrade==self.newGrade then
        if self.oldRank<self.newRank then
            self.changeFlag = 2 -- 下降
        end
    elseif self.oldGrade<self.newGrade then
        self.changeFlag = 2 -- 下降
    end

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(0,0))
    sceneGame:addChild(self.dialogLayer,layerNum)

    local function clickBlackHandler()
        self:close()
    end
    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),clickBlackHandler)
    blackBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(blackBg,1)
    
    self:initContent()

    self:show()
end

function peakArenaGradeChangeSD:initContent()

    self.bgLayer = CCSprite:createWithSpriteFrameName("peakArena_changeBg"..self.changeFlag..".png")
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)

    local bgWidth = self.bgLayer:getContentSize().width
    local bgHeight = self.bgLayer:getContentSize().height

    local params = {}
    params.posX = 55
    params.posY = bgHeight-50
    params.headWidth = 75
    params.parent = self.bgLayer
    params.pic = playerVoApi:getPic()
    local photoBoxTb = playerVoApi:getPicOther()
    params.border = photoBoxTb==nil and "" or photoBoxTb[1]
    params.add = photoBoxTb==nil and "" or photoBoxTb[2]
    local photoBgSp = G_addPhotoCommon(params)

    local nameLb = GetTTFLabelWrap(playerVoApi:getPlayerName(),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    nameLb:setAnchorPoint(ccp(0.5,0))
    nameLb:setPosition(photoBgSp:getPositionX(),photoBgSp:getPositionY()+params.headWidth/2+10)
    self.bgLayer:addChild(nameLb)

    self.oldGradeSp = CCSprite:createWithSpriteFrameName(peakArenaVoApi:getGradePic(self.oldGrade))
    self.oldGradeSp:setPosition(260,bgHeight/2)
    self.bgLayer:addChild(self.oldGradeSp,5)

    local function addBlend(targetSp)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_ONE
        blendFunc.dst = GL_ONE
        targetSp:setBlendFunc(blendFunc)
    end

    if self.oldGrade~=self.newGrade then
        self.newGradeSp = CCSprite:createWithSpriteFrameName(peakArenaVoApi:getGradePic(self.newGrade))
        self.newGradeSp:setPosition(self.oldGradeSp:getPositionX(),self.oldGradeSp:getPositionY())
        self.bgLayer:addChild(self.newGradeSp,10)
        self.newGradeSp:setVisible(false)

        -- 爆点
        self.boomActionSp = CCSprite:createWithSpriteFrameName("peakArena_boom"..self.changeFlag.."_1.png")
        self.boomActionSp:setPosition(self.oldGradeSp:getPositionX(),self.oldGradeSp:getPositionY())
        self.bgLayer:addChild(self.boomActionSp,13)
        addBlend(self.boomActionSp)
        self.boomActionSp:setVisible(false)

        if self.newGrade~=self.oldGrade and self.newGrade<5 then

            local rectPicId = 2
            if self.newGrade==1 or self.newGrade==2 then
                rectPicId = 1
            end

            -- 形状虚扩散
            self.rectActionSp1 = CCSprite:createWithSpriteFrameName("peakArena_rect"..rectPicId.."_2.png")
            self.rectActionSp1:setPosition(self.oldGradeSp:getPositionX(),self.oldGradeSp:getPositionY())
            self.bgLayer:addChild(self.rectActionSp1,13)
            addBlend(self.rectActionSp1)
            self.rectActionSp1:setVisible(false)

            -- 形状实扩散
            self.rectActionSp2 = CCSprite:createWithSpriteFrameName("peakArena_rect"..rectPicId.."_1.png")
            self.rectActionSp2:setPosition(self.oldGradeSp:getPositionX(),self.oldGradeSp:getPositionY())
            self.bgLayer:addChild(self.rectActionSp2,13)
            addBlend(self.rectActionSp2)
            self.rectActionSp2:setVisible(false)

            if self.newGrade<3 then
                -- 形状实扩散
                self.rectActionSp3 = CCSprite:createWithSpriteFrameName("peakArena_rect"..rectPicId.."_1.png")
                self.rectActionSp3:setPosition(self.oldGradeSp:getPositionX(),self.oldGradeSp:getPositionY())
                self.bgLayer:addChild(self.rectActionSp3,13)
                addBlend(self.rectActionSp3)
                self.rectActionSp3:setVisible(false)
            end
        end

        if self.changeFlag==1 then

            -- 横光
            self.centerLightSp = CCSprite:createWithSpriteFrameName("peakArena_bgEffect3.png")
            self.centerLightSp:setPosition(self.oldGradeSp:getPositionX(),self.oldGradeSp:getPositionY())
            self.bgLayer:addChild(self.centerLightSp,13)
            addBlend(self.centerLightSp)
            self.centerLightSp:setVisible(false)

            -- 背后光1
            self.backLightSp1 = CCSprite:createWithSpriteFrameName("peakArena_bgEffect1.png")
            self.backLightSp1:setPosition(self.oldGradeSp:getPositionX(),self.oldGradeSp:getPositionY())
            self.bgLayer:addChild(self.backLightSp1,1)
            addBlend(self.backLightSp1)
            self.backLightSp1:setVisible(false)

            -- 背后光2
            self.backLightSp2 = CCSprite:createWithSpriteFrameName("peakArena_bgEffect2.png")
            self.backLightSp2:setPosition(self.oldGradeSp:getPositionX(),self.oldGradeSp:getPositionY())
            self.bgLayer:addChild(self.backLightSp2,2)
            addBlend(self.backLightSp2)
            self.backLightSp2:setVisible(false)

        else
            -- 背后光1
            self.backLightSp1 = CCSprite:createWithSpriteFrameName("peakArena_bgEffect4.png")
            self.backLightSp1:setPosition(self.oldGradeSp:getPositionX(),self.oldGradeSp:getPositionY())
            self.bgLayer:addChild(self.backLightSp1,1)
            self.backLightSp1:setScale(0.6)
            self.backLightSp1:setOpacity(0)
            addBlend(self.backLightSp1)
        end
    end

    self.rankLb = GetTTFLabelWrap(self.oldRank,26,CCSizeMake(80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.rankLb:setPosition(355,self.oldGradeSp:getPositionY())
    self.bgLayer:addChild(self.rankLb)

    self.arrowSp = CCSprite:createWithSpriteFrameName("peakArena_arrow"..self.changeFlag..".png")
    self.arrowSp:setPosition(425,bgHeight/2+math.pow(-1,self.changeFlag)*13)
    self.bgLayer:addChild(self.arrowSp)
    addBlend(self.arrowSp)
    self.arrowSp:setVisible(false)

    self.arrowActionSp = CCSprite:createWithSpriteFrameName("peakArena_arrow"..self.changeFlag.."_1"..".png")
    self.arrowActionSp:setPosition(self.arrowSp:getPositionX(),self.arrowSp:getPositionY())
    self.bgLayer:addChild(self.arrowActionSp)
    addBlend(self.arrowActionSp)
    self.arrowActionSp:setVisible(false)
end

function peakArenaGradeChangeSD:showAction()

    -- 段位有变化
    if self.newGradeSp then
        if self.changeFlag==1 then
            self.newGradeSp:setScale(4)
            self.newGradeSp:setOpacity(77)
            
            local waitTime = 0.13

            local newGradeScale = CCScaleTo:create(0.13,1,1)
            local newGradeFadeIn = CCFadeIn:create(0.13)
            local newGradeSpawn = CCSpawn:createWithTwoActions(newGradeScale,newGradeFadeIn)

            -- 爆点序列帧
            local boomSeqFrame = G_getImageSequenceAnimate("peakArena_boom"..self.changeFlag.."_",1,10)
            local boomSeq = G_getActionSequence({CCDelayTime:create(waitTime),boomSeqFrame})
            
            -- 横光序列帧
            local centerSeq = G_getActionSequence({CCDelayTime:create(waitTime),CCScaleTo:create(0.13,0.01,0.01)})
            
            -- 光晕1
            local function back1SetShow()
                if self.backLightSp1 then
                    self.backLightSp1:setVisible(true)
                    local back1Rotate = CCRotateBy:create(1,20)
                    local back1Forever = CCRepeatForever:create(back1Rotate)
                    self.backLightSp1:runAction(back1Forever)
                end
            end
            local back1SetShowFunc = CCCallFunc:create(back1SetShow)
            local back1Seq = G_getActionSequence({CCDelayTime:create(waitTime),back1SetShowFunc})
            
            -- 光晕2
            local function back2SetShow()
                if self.backLightSp2 then
                    self.backLightSp2:setVisible(true)
                    local back2Scale1 = CCScaleTo:create(0.5,0.75,0.75)
                    local back2Scale2 = CCScaleTo:create(0.5,1,1)
                    local back2ScaleSeq = G_getActionSequence({back2Scale1,back2Scale2})
                    local back2Forever = CCRepeatForever:create(back2ScaleSeq)
                    self.backLightSp2:runAction(back2Forever)
                end
            end
            local back2SetShowFunc = CCCallFunc:create(back2SetShow)
            local back2Seq = G_getActionSequence({CCDelayTime:create(waitTime),back2SetShowFunc})

            if self.newGrade~=self.oldGrade and self.newGrade<5 then

                self.rectActionSp1:setScale(0.5)
                self.rectActionSp1:setVisible(true)

                self.rectActionSp2:setScale(0.75)
                self.rectActionSp2:setVisible(true)

                -- 虚扩散
                local rect1Scale1 = CCScaleTo:create(0.2,1,1)
                local rect1OpacitySeq = G_getActionSequence({CCDelayTime:create(0.07),CCFadeOut:create(0.13)})
                local rect1Spawn = CCSpawn:createWithTwoActions(rect1Scale1,rect1OpacitySeq)
                local rect1Seq = G_getActionSequence({CCDelayTime:create(waitTime),rect1Spawn})

                -- 实扩散1
                local rect2Scale1 = CCScaleTo:create(0.2,0.9,0.9)
                local rect2Scale2 = CCScaleTo:create(0.33,1,1)
                local rect2ScaleSeq = G_getActionSequence({rect2Scale1,rect2Scale2})
                local rect2Spawn = CCSpawn:createWithTwoActions(rect2ScaleSeq,CCFadeOut:create(0.53))
                local rect2Seq = G_getActionSequence({CCDelayTime:create(waitTime),rect2Spawn})

                self.rectActionSp1:runAction(rect1Seq)

                self.rectActionSp2:runAction(rect2Seq)

                -- 升级至A或S用方形
                if self.newGrade==1 or self.newGrade==2 then

                    self.rectActionSp3:setScale(0.5)
                    self.rectActionSp3:setVisible(true)

                    -- 实扩散2
                    local rect3Scale1 = CCScaleTo:create(0.13,0.65,0.65)
                    local rect3ScaleSeq = G_getActionSequence({rect3Scale1,CCDelayTime:create(0.5)})
                    local rect3Spawn = CCSpawn:createWithTwoActions(rect3ScaleSeq,CCFadeOut:create(0.63))
                    local rect3Seq = G_getActionSequence({CCDelayTime:create(waitTime),rect3Spawn})

                    self.rectActionSp3:runAction(rect3Seq)
                end
            end

            self.newGradeSp:setVisible(true)
            self.newGradeSp:runAction(newGradeSpawn)

            self.oldGradeSp:runAction(CCFadeOut:create(0.13))

            self.boomActionSp:setVisible(true)
            self.boomActionSp:runAction(boomSeq)

            self.centerLightSp:setVisible(true)
            self.centerLightSp:runAction(centerSeq)

            self.backLightSp1:runAction(back1Seq)

            self.backLightSp2:runAction(back2Seq)
        else

            -- 段位下降序列帧
            local boomSeqFrame = G_getImageSequenceAnimate("peakArena_boom"..self.changeFlag.."_",1,19)

            local function gradeSetShow()
                self.newGradeSp:runAction(CCFadeIn:create(0.5))
                self.oldGradeSp:runAction(CCFadeOut:create(0.5))
            end
            local gradeSetShowFunc = CCCallFunc:create(gradeSetShow)
            local newGradeSeq = G_getActionSequence({CCDelayTime:create(0.21),gradeSetShowFunc})

            local scaleDelay = CCDelayTime:create(0.25)
            local scale1 = CCScaleTo:create(0.26,1,1)
            local scale2 = CCScaleTo:create(1.33,0.6,0.6)
            local fadeDelay1 = CCDelayTime:create(0.25)
            local fadeIn = CCFadeIn:create(0.26)
            local fadeDelay2 = CCDelayTime:create(0.67)
            local fadeOut = CCFadeOut:create(0.66)
            local scaleSeqFrame = G_getActionSequence({scaleDelay,scale1,scale2})
            local fadeSeqFrame = G_getActionSequence({fadeDelay1,fadeIn,fadeDelay2,fadeOut})
            local spawn = CCSpawn:createWithTwoActions(scaleSeqFrame,fadeSeqFrame)

            self.boomActionSp:setVisible(true)
            self.boomActionSp:runAction(boomSeqFrame)

            self.newGradeSp:setVisible(true)
            self.newGradeSp:setOpacity(0)
            self.newGradeSp:runAction(newGradeSeq)

            self.backLightSp1:runAction(spawn)
        end
    end

    if self.arrowActionSp then
        self.arrowActionSp:setVisible(true)
        local seqAction = G_getImageSequenceAnimate("peakArena_arrow"..self.changeFlag.."_",1,13+self.changeFlag)
        self.arrowActionSp:runAction(seqAction)
    end

    if self.arrowSp then
        if self.changeFlag==1 then
            local function setShow()
                if self.arrowSp then
                    self.arrowSp:setVisible(true)
                end
                if self.rankLb then
                    self.rankLb:setString(self.newRank)
                end
            end
            local setShowFunc = CCCallFunc:create(setShow)
            local arrowSeq = G_getActionSequence({CCDelayTime:create(0.21),setShowFunc})
            self.arrowSp:runAction(arrowSeq)
        else
            local function setNewRank()
                if self.rankLb then
                    self.rankLb:setString(self.newRank)
                end
            end
            local fadeIn = CCFadeIn:create(0.45)
            local setShowFunc = CCCallFunc:create(setNewRank)
            local arrowSeq = G_getActionSequence({fadeIn,setShowFunc})
            self.arrowSp:setVisible(true)
            self.arrowSp:setOpacity(0)
            self.arrowSp:runAction(arrowSeq)
        end
    end
end

function peakArenaGradeChangeSD:show()
    self.bgLayer:setPosition(CCPointMake(-G_VisibleSize.width/2,G_VisibleSize.height/2))
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack1()
        base:cancleWait()
    end
    local callFunc1=CCCallFunc:create(callBack1)
    local function callBack2()
        self:showAction()
    end
    local callFunc2=CCCallFunc:create(callBack2)
    local seq = G_getActionSequence({moveTo,callFunc1,CCDelayTime:create(0.6),callFunc2})
    self.bgLayer:runAction(seq)
end

function peakArenaGradeChangeSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/peakArena/peakArenaChangeImage.plist")
    spriteController:removeTexture("public/peakArena/peakArenaChangeImage.png")
end




