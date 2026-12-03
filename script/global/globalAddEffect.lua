function G_addMainBuildAnimateForSkin1(parent,effPosX,effPosY,scaleValue)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin1.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin2.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local baseSp
    if parent then
        baseSp = G_addScale9Sp(parent, ccp(effPosX, effPosY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(10, 10), {anchorCcp=ccp(0.5, 0.5), opacity=0, scale=scaleValue or 1} )
    end
    if scaleValue and baseSp then
        baseSp:setScale(scaleValue)
    end

    local posX,posY = G_getW(baseSp)/2, G_getH(baseSp)/2
    if baseSp ~= nil then
        local animArr,stIndex,frame,animation,sp,actionArr,seq
        sp = CCSprite:createWithSpriteFrameName("mbfs1_nlhxdb.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-10.5,posY+82.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>28 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,28 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_sthx_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_sthx_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs1_sthx_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-12.5,posY+82.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>4 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,4 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_wl_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_wl_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs1_wl_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-20.5,posY-68.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        sp = CCSprite:createWithSpriteFrameName("mbfs1_dbgq.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-10.5,posY+114.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        actionArr = CCArray:create()
        actionArr:addObject(CCFadeTo:create(1, 0))
        actionArr:addObject(CCFadeTo:create(1, 255))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        animArr = CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>28 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,28 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_nlhx_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_nlhx_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs1_nlhx_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-10.5,posY+82.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>7 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,7 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_zlh_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_zlh_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs1_zlh_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-10.5,posY+83.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.15)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>27 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,27 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_hxblsg_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_hxblsg_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        sp = CCSprite:createWithSpriteFrameName("mbfs1_hxblsg_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-11.5,posY+32.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        seq=CCSequence:createWithTwoActions(CCAnimate:create(animation),CCDelayTime:create(1))
        sp:runAction(CCRepeatForever:create(seq))
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>4 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,4 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_wlgy_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_wlgy_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs1_wlgy_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-19.5,posY-67.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        actionArr = CCArray:create()
        actionArr:addObject(CCAnimate:create(animation))
        actionArr:addObject(CCFadeTo:create(1.13, 0))
        actionArr:addObject(CCFadeTo:create(1.2, 255))
        actionArr:addObject(CCDelayTime:create(1.73))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        sp = CCSprite:createWithSpriteFrameName("mbfs1_srq.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-8.5,posY+4.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:setOpacity(0)
        actionArr = CCArray:create()
        actionArr:addObject(CCFadeTo:create(1.33, 255))
        actionArr:addObject(CCFadeTo:create(1.86, 0))
        actionArr:addObject(CCDelayTime:create(0.5))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        local function zbnlRepeatFun(sp) 
            local zbnlAnimArr=CCArray:create()
            local zbnlFrame
            for kk=1,8 do
                zbnlFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_zbnl_"..kk..".png")
                if zbnlFrame then
                   zbnlAnimArr:addObject(zbnlFrame)
                end
            end
            local zbnlAnimation=CCAnimation:createWithSpriteFrames(zbnlAnimArr)
            zbnlAnimation:setDelayPerUnit(0.07)
            sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCAnimate:create(zbnlAnimation),CCDelayTime:create(3.26))))
            zbnlAnimArr = nil
            zbnlFrame = nil
            zbnlAnimation = nil
        end
        sp = CCSprite:createWithSpriteFrameName("mbfs1_zbnl_1.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-70.5,posY-39.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(2),CCCallFuncN:create(zbnlRepeatFun)))
        local function ybnlRepeatFun(sp)
            local ybnlAnimArr=CCArray:create()
            local ybnlFrame   
            for kk=1,12 do
                ybnlFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_ybnl_"..kk..".png")
                if ybnlFrame then
                   ybnlAnimArr:addObject(ybnlFrame)
                end
            end
            local ybnlAnimation=CCAnimation:createWithSpriteFrames(ybnlAnimArr)
            ybnlAnimation:setDelayPerUnit(0.07)
            sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCAnimate:create(ybnlAnimation),CCDelayTime:create(3.7))))
            
            ybnlAnimArr = nil
            ybnlFrame = nil
            ybnlAnimation = nil
        end
        sp = CCSprite:createWithSpriteFrameName("mbfs1_ybnl_1.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+25.5,posY-47.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.4),CCCallFuncN:create(ybnlRepeatFun)))
        
        local delay = {0.6,2.26,1,3}
        local maxLen = {6,8,9,5}
        local xdPosTb = {{59.5,-48.5},{29.5,-34.5},{-12.5,-34.5},{-41.5,-49.5}}
        local ckPosTb = {{83.5,-27.5},{48.5,-5.5},{-13.5,-1.5},{-59.5,-22.5}}
        local xdTb = {}
        local function xdAnimate(sp)
            if sp then
                local ckIndex = sp:getTag() - 100
                if xdTb[ckIndex] then
                    xdTb[ckIndex]:stopAllActions()
                    xdTb[ckIndex]:runAction(CCSequence:createWithTwoActions(CCFadeTo:create(0.15, 255),CCFadeTo:create(0.53, 0)))
                end
            end
        end
        local function repeatAnimate(sp)
            if sp then
                local ckIndex = sp:getTag() - 100
                animArr=CCArray:create()
                for kk=1,maxLen[ckIndex] do
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_ck_"..ckIndex.."_"..kk..".png")
                    if frame then
                       animArr:addObject(frame)
                    end
                end
                animation=CCAnimation:createWithSpriteFrames(animArr)
                animation:setDelayPerUnit(0.07)
                actionArr = CCArray:create()
                actionArr:addObject(CCAnimate:create(animation))
                actionArr:addObject(CCFadeTo:create(0.15, 255*0.4))
                actionArr:addObject(CCFadeTo:create(0.15, 255*0.9))
                actionArr:addObject(CCFadeTo:create(0.15, 255*0.4))
                actionArr:addObject(CCFadeTo:create(0.15, 255*0.7))
                actionArr:addObject(CCFadeTo:create(0.3, 0))
                actionArr:addObject(CCCallFuncN:create(xdAnimate))
                actionArr:addObject(CCDelayTime:create(3.69))
                actionArr:addObject(CCFadeTo:create(0.01, 255))
                sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
            end
        end
        for i=1,4 do
            sp = CCSprite:createWithSpriteFrameName("mbfs1_xd.png")
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setPosition(ccp(posX-xdPosTb[i][1],posY-xdPosTb[i][2]))
            -- self.parent.animBatchNodeForSkin:addChild(sp)
            baseSp:addChild(sp)
            sp:setBlendFunc(blendFunc)
            sp:setOpacity(0)
            xdTb[i] = sp

            sp = CCSprite:createWithSpriteFrameName("mbfs1_ck_"..i.."_1.png")
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setPosition(ccp(posX-ckPosTb[i][1],posY-ckPosTb[i][2]))
            -- self.parent.animBatchNodeForSkin:addChild(sp)
            baseSp:addChild(sp)
            sp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(delay[i]),CCCallFuncN:create(repeatAnimate)))
            sp:setTag(100+i)
        end
        
        local hsddTb = {{255,0,11.5,58.5},{0,255,21.5,55.5}}
        for i=1,2 do
            sp = CCSprite:createWithSpriteFrameName("mbfs1_hsdd"..i..".png")
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setPosition(ccp(posX-hsddTb[i][3],posY-hsddTb[i][4]))
            -- self.parent.animBatchNodeForSkin:addChild(sp)
            baseSp:addChild(sp)
            sp:setBlendFunc(blendFunc)
            sp:setOpacity(hsddTb[i][1])
            sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(1, hsddTb[i][2]),CCFadeTo:create(1, hsddTb[i][1]))))
        end
        
        sp = CCSprite:createWithSpriteFrameName("mbfs1_zxgy.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-127.5,posY-57.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(1, 0),CCFadeTo:create(1, 255))))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs1_zjmddg.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-21.5,posY-86.5))
        -- self.parent.animBatchNodeForSkin:addChild(sp)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:setOpacity(0)
        sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(1, 255),CCFadeTo:create(1, 0))))
    end
end

function G_addMainBuildAnimateForSkin2(parent,effPosX,effPosY,scaleValue)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin1.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin2.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local baseSp
    if parent then
        baseSp = G_addScale9Sp(parent, ccp(effPosX, effPosY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(10, 10), {anchorCcp=ccp(0.5, 0.5), opacity=0, scale=scaleValue or 1} )
    end
    if scaleValue and baseSp then
        baseSp:setScale(scaleValue)
    end

    local posX,posY = G_getW(baseSp)/2, G_getH(baseSp)/2

    if baseSp ~= nil then
        local animArr,stIndex,frame,animation,sp,actionArr,seq
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>16 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,16 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_top"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_top"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        sp = CCSprite:createWithSpriteFrameName("mbfs2_top"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-8,posY+145.5))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>8 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,8 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_cm"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_cm"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs2_cm"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+124,posY+38))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.125)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_topfgq.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-6,posY+109.3))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:setOpacity(255 * 0.4)
        local delay1 = CCDelayTime:create(1.3)
        local fade1 = CCFadeTo:create(0.14, 255*0.5)
        local delay2 = CCDelayTime:create(0.07)
        local fade2 = CCFadeTo:create(0.14, 255*0.3)
        local fade3 = CCFadeTo:create(0.14, 255*0.65)
        local fade4 = CCFadeTo:create(0.33, 255*0.4)
        actionArr = CCArray:create()
        actionArr:addObject(delay1)
        actionArr:addObject(fade1)
        actionArr:addObject(delay2)
        actionArr:addObject(fade2)
        actionArr:addObject(fade3)
        actionArr:addObject(fade4)
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>16 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,16 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_dhhs"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_dhhs"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs2_dhhs"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+19,posY-86.5))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCDelayTime:create(0.85),CCAnimate:create(animation))))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>17 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,17 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_hbss"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_hbss"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs2_hbss"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-8.5,posY+27.5))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCDelayTime:create(0.81))))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_ldb.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-8.5,posY+11))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(1, 255*0.3),CCFadeTo:create(1, 255))
        sp:runAction(CCRepeatForever:create(seq))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>16 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,16 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_lanHu"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_lanHu"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs2_lanHu"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-10,posY-30.5))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        actionArr = CCArray:create()
        actionArr:addObject(CCAnimate:create(animation))
        actionArr:addObject(CCFadeTo:create(0.44, 255*0.8))
        actionArr:addObject(CCFadeTo:create(0.44, 255))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_slg.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-7,posY+26.5))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(0.5, 255*0.5),CCFadeTo:create(0.5, 255))
        sp:runAction(CCRepeatForever:create(seq))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_zxd.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-19,posY-140.5))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(1, 255*0.4),CCFadeTo:create(1, 255))
        sp:runAction(CCRepeatForever:create(seq))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_zxs.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-62,posY-104))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(0.5, 255*0.4),CCFadeTo:create(0.5, 255))
        sp:runAction(CCRepeatForever:create(seq))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_yds.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+111.5,posY-124.5))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(1, 255*0.4),CCFadeTo:create(1, 255))
        sp:runAction(CCRepeatForever:create(seq))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_mxd.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+88.3,posY-93.8))
        sp:setOpacity(0)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(0.5, 255),CCFadeTo:create(0.5, 0))
        sp:runAction(CCRepeatForever:create(seq))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_cxleft.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-33,posY+77.5))
        sp:setOpacity(0)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        actionArr = CCArray:create()
        actionArr:addObject(CCDelayTime:create(0.5))
        actionArr:addObject(CCFadeTo:create(0.5, 255))
        actionArr:addObject(CCFadeTo:create(0.5, 0))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))

        sp = CCSprite:createWithSpriteFrameName("mbfs2_cxcenter.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-11,posY+75))
        sp:setOpacity(0)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        actionArr = CCArray:create()
        actionArr:addObject(CCFadeTo:create(0.5, 255))
        actionArr:addObject(CCFadeTo:create(0.5, 0))
        actionArr:addObject(CCDelayTime:create(1))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))

        sp = CCSprite:createWithSpriteFrameName("mbfs2_cxright.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+12,posY+75.5))
        sp:setOpacity(0)
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        actionArr = CCArray:create()
        actionArr:addObject(CCDelayTime:create(1))
        actionArr:addObject(CCFadeTo:create(0.5, 255))
        actionArr:addObject(CCFadeTo:create(0.5, 0))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        
        local xddTb = {{-7.5,9.9},{-7.5,-2},{-7.5,-13.9},{21,27.4},{18.4,-13.4}}
        local function xdRepeatFun(sp)
            if sp then
                local xdArr = CCArray:create()
                xdArr:addObject(CCFadeTo:create(0.2, 255))
                xdArr:addObject(CCFadeTo:create(0.2, 0))
                xdArr:addObject(CCDelayTime:create(2))
                sp:runAction(CCRepeatForever:create(CCSequence:create(xdArr)))
            end
        end
        for i=1,5 do
            sp = CCSprite:createWithSpriteFrameName("mbfs2_xdd.png")
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setPosition(ccp(posX+xddTb[i][1],posY+xddTb[i][2]))
            sp:setOpacity(0)
            baseSp:addChild(sp)
            sp:setBlendFunc(blendFunc)
            sp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create((i-1)*0.2),CCCallFuncN:create(xdRepeatFun)))
        end
    end
end

function G_addMainBuildAnimateForSkin3(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin3.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if baseSp ~= nil then
        local frame,animation
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE

        --顶部特效：播放速度0.07秒每张图。
        local animArr=CCArray:create()
        for kk=1,12 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("world_island_6_116_eff"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        local sp = CCSprite:createWithSpriteFrameName("world_island_6_116_eff1.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX,posY))
        baseSp:addChild(sp)
        -- sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))

        sp = CCSprite:createWithSpriteFrameName("world_island_6_116_eff_other.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX,posY))
        baseSp:addChild(sp)
    end
end

function G_getMainBuildAddSkin(skinId,baseSp,spTag,posX,posY,isScale,isWrold)
    local sp = nil
    local spScale = 1
    local spx,spy
    
    
    if skinId == 14 then
        sp = CCSprite:createWithSpriteFrameName("mainBuild_forSkin_1.png")
        G_addMainBuildAnimateForSkin1(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5+9.5
        spy=posY or baseSp:getContentSize().height*0.5+16
        spScale = 0.355
    elseif skinId == 15 then
        sp = CCSprite:createWithSpriteFrameName("mainBuild_forSkin_1.png")
        G_addMainBuildAnimateForSkin2(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5+7
        spy=posY or baseSp:getContentSize().height*0.5+10
        spScale = 0.37
    elseif skinId == 16 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_116.png")
        G_addMainBuildAnimateForSkin3(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 17 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_117.png")
        G_addMainBuildAnimateForSkin4(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 18 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_118.png")
        G_addMainBuildAnimateForSkin5(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 19 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_118.png")
        G_addMainBuildAnimateForSkin6(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 20 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_120.png")
        G_addMainBuildAnimateForSkin7(sp,sp:getContentSize().width*0.5+6,sp:getContentSize().height*0.5+36)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 21 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_121.png")
        G_addMainBuildAnimateForSkin8(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 22 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        G_addMainBuildAnimateForSkin9(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5, 0.5)
        spx=posX or baseSp:getContentSize().width*0.5+5
        spy=posY or baseSp:getContentSize().height*0.5+2
        -- spScale = 0.35
    elseif skinId == 23 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_123.png")
        G_addMainBuildAnimateForSkin10(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 24 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_124.png")
        G_addMainBuildAnimateForSkin11(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5+26
    elseif skinId == 25 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_125.png")
        G_addMainBuildAnimateForSkin12(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5-100
        spy=posY or baseSp:getContentSize().height*0.5-40
        spScale = 0.35
    elseif skinId == 26 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_126.png")
        G_addMainBuildAnimateForSkin13(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
        spScale = 0.35
    elseif skinId == 27 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_127.png")
        G_addMainBuildAnimateForSkin14(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
        spScale = 0.35
    elseif skinId == 28 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_128.png")
        G_addMainBuildAnimateForSkin15(sp,95,82)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
        spScale = 0.35
    elseif skinId == 29 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_129.png")
        G_addMainBuildAnimateForSkin16(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
        spScale = 0.35
    elseif skinId == 30 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_130.png")
        G_addMainBuildAnimateForSkin17(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 31 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_131.png")
        G_addMainBuildAnimateForSkin18(sp,sp:getContentSize().width*0.67,sp:getContentSize().height*0.56,true)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
        spScale = 0.3
    elseif skinId == 32 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin14.plist")
        sp = CCSprite:createWithSpriteFrameName("bs_32_base.png")
        G_addMainBuildAnimateForSkin19(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.20,true)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 33 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        G_addMainBuildAnimateForSkin20(sp,sp:getContentSize().width*0.58,sp:getContentSize().height*0.75)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
        --spScale = 0.4
    elseif skinId == 34 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        G_addMainBuildAnimateForSkin21(sp,sp:getContentSize().width*0.68,sp:getContentSize().height*1.15)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
        spScale = 0.4
    elseif skinId == 35 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        G_addMainBuildAnimateForSkin22(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 36 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        G_addMainBuildAnimateForSkin23(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.65, 0.4)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 37 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        G_addMainBuildAnimateForSkin24(sp,sp:getContentSize().width*0.50,sp:getContentSize().height*0.50, 0.4, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 38 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_138.png")
        G_addMainBuildAnimateForSkin25(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.7, 0.5, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 39 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_138.png")
        G_addMainBuildAnimateForSkin26(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.7, 1, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 40 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        G_addMainBuildAnimateForSkin27(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5, 0.4, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 41 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        G_addMainBuildAnimateForSkin28(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5, 0.4, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 42 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        G_addMainBuildAnimateForSkin29(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 43 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.6
        G_addMainBuildAnimateForSkin30(sp,sp:getContentSize().width*0.6,sp:getContentSize().height*0.4, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 44 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.4
        G_addMainBuildAnimateForSkin31(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 45 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin32(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.55
    elseif skinId == 46 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin33(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.55
    elseif skinId == 47 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin34(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.55
    elseif skinId == 48 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin35(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.45
    elseif skinId == 49 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin36(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.7, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.45
    elseif skinId == 50 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin37(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 51 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin38(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 52 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin39(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.5, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 53 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin53(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.55, spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 54 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.6
        G_addMainBuildAnimateForSkin54(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.55, spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 55 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin55(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5, spScale, false)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 56 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin56(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.55, spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 57 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin57(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.55, spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.47
        spy=posY or baseSp:getContentSize().height*0.67
    elseif skinId == 58 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin58(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.55, spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.45
        spy=posY or baseSp:getContentSize().height*0.66
    elseif skinId == 59 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.4
        G_addMainBuildAnimateForSkin59(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5, 1,isWrold)
        spx=posX or baseSp:getContentSize().width*0.56
        spy=posY or baseSp:getContentSize().height*0.46
    elseif skinId == 60 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.85
        G_addMainBuildAnimateForSkin60(sp,sp:getContentSize().width*0.55,sp:getContentSize().height*0.55, spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 61 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_133.png")
        spScale = 0.6
        G_addMainBuildAnimateForSkin61(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5, 1,isWrold)
        spx=posX or baseSp:getContentSize().width*0.56
        spy=posY or baseSp:getContentSize().height*0.56
    elseif skinId == 62 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin62(sp,61,162, spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 63 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_133.png")
        spScale = 0.71
        G_addMainBuildAnimateForSkin63(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.56
        spy=posY or baseSp:getContentSize().height*0.56
    elseif skinId == 64 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_133.png")
        spScale = 0.71
        G_addMainBuildAnimateForSkin64(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.56
        spy=posY or baseSp:getContentSize().height*0.56
    elseif skinId == 65 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_133.png")
        spScale = 0.78
        G_addMainBuildAnimateForSkin65(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.56
        spy=posY or baseSp:getContentSize().height*0.56
    elseif skinId == 66 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin66(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 67 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.71
        G_addMainBuildAnimateForSkin67(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.56
        spy=posY or baseSp:getContentSize().height*0.56
    elseif skinId == 68 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin68(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.54
        spy=posY or baseSp:getContentSize().height*0.4
    elseif skinId == 69 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin69(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.37
        spy=posY or baseSp:getContentSize().height*0.65
    elseif skinId == 70 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin70(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 71 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin71(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.55
        spy=posY or baseSp:getContentSize().height*0.60 
    elseif skinId == 72 or skinId == 73 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin72(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.37
        spy=posY or baseSp:getContentSize().height*0.65
    elseif skinId == 74 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin74(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 75 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin75(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 76 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin76(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.55
        spy=posY or baseSp:getContentSize().height*0.60 
    elseif skinId == 77 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin77(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.4
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 78 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin78(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.55
        spy=posY or baseSp:getContentSize().height*0.60 
    elseif skinId == 79 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin79(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.55
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 80 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin80(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.55
        spy=posY or baseSp:getContentSize().height*0.60
    elseif skinId == 81 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin81(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.65
        spy=posY or baseSp:getContentSize().height*0.60
    elseif skinId == 82 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin82(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.65
        spy=posY or baseSp:getContentSize().height*0.60
    elseif skinId == 83 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin83(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.8
        spy=posY or baseSp:getContentSize().height*0.62
    elseif skinId == 84 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin84(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.73
        spy=posY or baseSp:getContentSize().height*0.8
    elseif skinId == 85 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin85(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.73
        spy=posY or baseSp:getContentSize().height*0.8
    elseif skinId == 86 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin86(sp,sp:getContentSize().width*0.5 + 20,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5 
        spy=posY or baseSp:getContentSize().height*0.5
    elseif skinId == 87 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin87(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.65 
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 88 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin88(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.55 
        spy=posY or baseSp:getContentSize().height*0.57
    elseif skinId == 89 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin89(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.65 
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 90 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin90(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.50
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 91 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin91(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.65 
        spy=posY or baseSp:getContentSize().height*0.78
    elseif skinId == 92 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin92(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5 
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 93 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.8
        G_addMainBuildAnimateForSkin93(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5 
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 94 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.75
        G_addMainBuildAnimateForSkin94(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5 
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 95 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin95(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5 
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 96 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin96(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 97 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin97(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 98 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin98(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 99 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin99(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.5
        spy=posY or baseSp:getContentSize().height*0.6
    elseif skinId == 100 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin100(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.55
        spy=posY or baseSp:getContentSize().height*0.75
    elseif skinId == 101 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.7
        G_addMainBuildAnimateForSkin101(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.55
        spy=posY or baseSp:getContentSize().height*0.75
    elseif skinId == 102 then
        sp = CCSprite:createWithSpriteFrameName("world_island_6_132.png")
        spScale = 0.8
        G_addMainBuildAnimateForSkin102(sp,sp:getContentSize().width*0.5,sp:getContentSize().height*0.5,spScale,isWrold)
        spx=posX or baseSp:getContentSize().width*0.55
        spy=posY or baseSp:getContentSize().height*0.6
    end
    --以后要是有没有skinID的进行切换，要在调用这个函数之前设置baseSp透明度为255（比如切换默认基地皮肤）
    if skinId == 25 or skinId == 38 or skinId == 22 or skinId == 53 or skinId == 55 or skinId == 68 or skinId == 69 or skinId == 72 or skinId == 73 or skinId == 77 or skinId == 79 then
        baseSp:setOpacity(0)
    else
        baseSp:setOpacity(255)
    end
    if sp then
        baseSp:addChild(sp)
        if spScale and isScale==nil then
            sp:setScale(spScale)
        end
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(spx,spy))
        sp:setOpacity(0)
        if skinId == 36 or skinId == 37 or skinId == 95 then
            sp:setScale(0.9)
            sp:setOpacity(255)
        end
        if spTag then
            sp:setTag(spTag)
        end
        
    end
    return sp
end

function G_addMainBuildAnimateForSkin4(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin3.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if baseSp ~= nil then

        local posX=0
        local posY=baseSp:getContentSize().height

        local function addEff_bai(sp)
            sp:setOpacity(255)
            local fade1 = CCFadeTo:create(0.75, 255*0.5)
            local fade2 = CCFadeTo:create(1.5, 255)
            actionArr = CCArray:create()
            actionArr:addObject(fade1)
            actionArr:addObject(fade2)
            sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        end
        local function addEff_huang(sp)
            sp:setOpacity(255)
            local fade1 = CCFadeTo:create(0.75, 0)
            local fade2 = CCFadeTo:create(1.5, 255)
            actionArr = CCArray:create()
            actionArr:addObject(fade1)
            actionArr:addObject(fade2)
            sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        end
        local function addEff_lan(sp)
            sp:setOpacity(255*0.5)
            local fade1 = CCFadeTo:create(0.75, 255)
            local fade2 = CCFadeTo:create(1.5, 255*0.5)
            actionArr = CCArray:create()
            actionArr:addObject(fade1)
            actionArr:addObject(fade2)
            sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        end

        local function addEff2(sp)
            local up=CCMoveBy:create(0.75,CCPointMake(0,-1))
            local down=CCMoveBy:create(1.5,CCPointMake(0,1))
            local seq=CCSequence:createWithTwoActions(up,down)
            sp:runAction(CCRepeatForever:create(seq))
        end

        local lanSp=G_addSp(baseSp, ccp(posX+90.5,posY-42.5), "world_island_6_117_other1.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        local huangSp=G_addSp(baseSp, ccp(posX+92,posY-66), "world_island_6_117_other2.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        local baiSp=G_addSp(baseSp, ccp(posX+92,posY-54.5), "world_island_6_117_other3.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        local yanSp=G_addSp(baseSp, ccp(posX+91.5,posY-34.5), "world_island_6_117_other4.png", {anchorCcp=ccp(0.5,0.5), childNum=1})

        addEff_lan(lanSp)
        addEff_huang(huangSp)
        addEff_bai(baiSp)

        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_ONE
        blendFunc.dst=GL_ONE
        lanSp:setBlendFunc(blendFunc)
        huangSp:setBlendFunc(blendFunc)
        baiSp:setBlendFunc(blendFunc)

        local huoSp1=G_addOneEff(baseSp, ccp(posX+38, posY-81), 15-4, "world_island_6_117_huo", {childNum=1,startIdx=4})
        local huoSp2=G_addOneEff(baseSp, ccp(posX+91, posY-108), 15, "world_island_6_117_huo", {childNum=1})
        local huoSp3=G_addOneEff(baseSp, ccp(posX+145, posY-81), 15-7, "world_island_6_117_huo", {childNum=1,startIdx=7})
        local menSp1=G_addOneEff(baseSp, ccp(posX+47, posY-113), 15, "world_island_6_117_men", {childNum=1})
        local yjSp=G_addOneEff(baseSp, ccp(posX+91.5,posY-34.5), 15, "world_island_6_117_yj", {childNum=2})

        addEff2(yanSp)
        addEff2(yjSp)

        -- 特效都是oneone模式，序列帧的帧间隔是0.1s，眼睛单图是正常模式，yanjing序列在眼睛上层
        -- men的位置是47，113
        -- huo的位置有三个分别是38,81；91,108；145,81，分别是从第4帧播放，第1帧播放，第7帧播放

        -- bai位置：92，54.5 透明度变化0-0.75-1.5s，100%-50%-100%
        -- huang位置：92,66  透明度变化0-0.75-1.5s，100%-0-100%
        -- lan位置：90.5,42.5      透明度变化0-0.75-1.5s，50%-100%-50%

        -- yanjing序列帧和眼睛在最上层；位置91.5，34.5，二者应该是重合的，整体有一个y轴的位移变化0-0.75-1.5s，35.5-34.5-35.5（向下1像素，回归，向下1像素）

    end
end

function G_addMainBuildAnimateForSkin5(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin3.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        
    local playTb={1,2,3,4,1,2,3,4,1,2,3,4,5,6,7,5,6,7,5,6,7}
    G_addOneEff(baseSp, ccp(posX, posY), 21, "world_island_6_118_img", {isblend=false, playTb=playTb, delay=0.2})
end

function G_addMainBuildAnimateForSkin6(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin3.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if baseSp ~= nil then
        G_addOneEff(baseSp, ccp(posX, posY), 12, "world_island_6_119_img",{isblend=false, delay=0.083})
    end
end

function G_addMainBuildAnimateForSkin7(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin4.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if baseSp ~= nil then
        G_addOneEff(baseSp, ccp(posX, posY), 10, "world_island_6_120_img",{delay=0.13})

        local zsIconY = posY+30
        local zsIcon = CCSprite:createWithSpriteFrameName("world_island_6_120_zsIcon.png")
        zsIcon:setAnchorPoint(ccp(0.5,0.5))
        zsIcon:setPosition(posX,zsIconY)
        baseSp:addChild(zsIcon)

        G_addOneEff(zsIcon, ccp(zsIcon:getContentSize().width*0.5, zsIcon:getContentSize().height*0.5), 10, "world_island_6_120_zs",{delay=0.13})
        
        local mvTo=CCMoveTo:create(0.65,ccp(posX,zsIconY-3))
        local mvBack=CCMoveTo:create(0.65,ccp(posX,zsIconY))
        local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
        zsIcon:runAction(CCRepeatForever:create(seq))
    end
end

----建筑1 （小人蓄势爆发）特效  buildingPic =  "hryx_base_building_base.png"
function G_addMainBuildAnimateForSkin8(buildingSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin4.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    local buildingSpWidth,buildingSpHeight = buildingSp:getContentSize().width,buildingSp:getContentSize().height

    local blendFunc=ccBlendFunc:new()--混合模式为 ONE ONE
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE

    ---------------------- l e f t ----------------------
    local l_wingRoot = CCSprite:createWithSpriteFrameName("l_wingRoot.png")
    l_wingRoot:setPosition(posX-11,posY+15)
    buildingSp:addChild(l_wingRoot)
    local l_wingRoot2 = CCSprite:createWithSpriteFrameName("l_wingRoot.png")
    l_wingRoot2:setPosition(getCenterPoint(l_wingRoot))
    l_wingRoot:addChild(l_wingRoot2,6)

    local l_rootCenterPosx,l_rootCenterPosy = l_wingRoot:getContentSize().width *0.5,l_wingRoot:getContentSize().height * 0.5
    local l_wingMovPosTb = {ccp(-10.5,6.5),ccp(-11.5,1.5),ccp(-14.5,-2.5),ccp(-13.8,-6),ccp(-13.5,-6.5)}
    local l_wingScaleTb  = {1,0.755,0.57,0.48,0.40}
    local l_wingRoTb     = {54,33,15,2,-16}
    local l_wingCdTb     = {0.33,0.66,1,1.33,1.66}
    local l_wingrotateTb = {{48,54}, {28,33}, {7,15}, {-8,2}, {-30,-16}}

    local function daijiAcFun(wingSp)
        if wingSp then
            local isRight = (wingSp:getTag() > 100 and true or false)
            local darkSp = tolua.cast(wingSp:getChildByTag(2),"CCSprite")
            local redSp = tolua.cast(wingSp:getChildByTag(1),"CCSprite")
            local ssSp = tolua.cast(wingSp:getChildByTag(3),"CCSprite")
            local highSp = tolua.cast(wingSp:getChildByTag(4),"CCSprite")

            if darkSp then
                darkSp:setVisible(true)
                local animArr1=CCArray:create()
                local len = isRight == true and 27 or 26
                local nameStrPre = isRight == true and "r_flowingLight" or "l_flowingLight"
                for kk=1,len do
                    local nameStr=nameStrPre..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    animArr1:addObject(frame)
                end
                local animation1=CCAnimation:createWithSpriteFrames(animArr1)
                animation1:setDelayPerUnit(0.12)
                darkSp:runAction(CCRepeatForever:create(CCAnimate:create(animation1)))
            end

            if redSp then
                redSp:setVisible(false)
                redSp:stopAllActions()
                -- redSp:setOpacity(255)
                -- local redArr = CCArray:create()
                -- for i=1,3 do
                --     redArr:addObject(CCFadeTo:create(0.133,255))
                --     redArr:addObject(CCDelayTime:create(0.066))
                --     redArr:addObject(CCFadeTo:create(0.133,0))
                -- end
                -- redArr:addObject(CCFadeTo:create(0.133,255))
                -- redArr:addObject(CCDelayTime:create(0.066))
                -- redArr:addObject(CCFadeTo:create(2,0))
                -- redSp:runAction(CCRepeatForever:create(CCSequence:create(redArr)))
            end

            if ssSp then
                ssSp:stopAllActions()
            end

            if highSp then
                highSp:setVisible(false)
                highSp:stopAllActions()
            end
        end
    end

    local function baofaAcFun1(wingSp)
        if wingSp then
            local redSp = tolua.cast(wingSp:getChildByTag(1),"CCSprite")
            if redSp then
                redSp:stopAllActions()
                redSp:setVisible(true)
                redSp:setOpacity(0)
                local redArr = CCArray:create()
                for i=1,3 do
                    redArr:addObject(CCFadeTo:create(0.133,255))
                    redArr:addObject(CCDelayTime:create(0.066))
                    redArr:addObject(CCFadeTo:create(0.133,0))
                end
                redArr:addObject(CCFadeTo:create(0.133,255))
                redArr:addObject(CCDelayTime:create(0.066))
                redArr:addObject(CCFadeTo:create(2,0))
                redSp:runAction(CCSequence:create(redArr))
            end
        end
    end

    local function baofaAcFun(wingSp)
        if wingSp then
            local isRight = (wingSp:getTag() > 100 and true or false)
            local darkSp = tolua.cast(wingSp:getChildByTag(2),"CCSprite")
            local redSp = tolua.cast(wingSp:getChildByTag(1),"CCSprite")
            local ssSp = tolua.cast(wingSp:getChildByTag(3),"CCSprite")
            local highSp = tolua.cast(wingSp:getChildByTag(4),"CCSprite")
            if darkSp then
                darkSp:setVisible(false)
                darkSp:stopAllActions()
            end

            if redSp then
                -- redSp:stopAllActions()
                -- redSp:setVisible(true)
                -- redSp:setOpacity(255)
                -- redSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.133),CCFadeTo:create(3,0)))
            end

            if ssSp then
                ssSp:setOpacity(255)
                ssSp:runAction(CCFadeTo:create(1.33,0))
            end

            if highSp then
                highSp:setVisible(true)
                local animArr2=CCArray:create()
                local len = isRight == true and 13 or 12
                local nameStrPre = isRight == true and "r_fHightLight" or "l_fHightLight"
                for kk=1,len do
                    local nameStr= nameStrPre..kk..".png"
                   local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                   animArr2:addObject(frame)
                end
                local animation2=CCAnimation:createWithSpriteFrames(animArr2)
                animation2:setDelayPerUnit(0.066)
                highSp:runAction(CCAnimate:create(animation2))
           end
        end
    end
    for idx=1,5 do
        local l_wing = CCSprite:createWithSpriteFrameName("l_wing.png")
        l_wing:setPosition(l_wingMovPosTb[idx].x + l_rootCenterPosx,l_wingMovPosTb[idx].y + l_rootCenterPosy)
        l_wing:setAnchorPoint(ccp(0.88,0.58))
        l_wing:setScale(l_wingScaleTb[idx])
        l_wing:setRotation(l_wingRoTb[idx])
        l_wingRoot:addChild(l_wing,5 - idx) 
        l_wing:setTag(idx)

        local l_wingSSSp = CCSprite:createWithSpriteFrameName("l_wingSS.png")
        l_wingSSSp:setPosition(getCenterPoint(l_wing))
        l_wing:addChild(l_wingSSSp,-1)
        l_wingSSSp:setBlendFunc(blendFunc)
        l_wingSSSp:setOpacity(0)
        l_wingSSSp:setTag(3)

        local l_wingDarkLightSp = CCSprite:createWithSpriteFrameName("l_flowingLight1.png")
        l_wingDarkLightSp:setPosition(getCenterPoint(l_wing))
        l_wing:addChild(l_wingDarkLightSp)
        l_wingDarkLightSp:setBlendFunc(blendFunc)
        l_wingDarkLightSp:setTag(2)
        l_wingDarkLightSp:setVisible(false)

        local l_wingRedLightSp = CCSprite:createWithSpriteFrameName("l_wingRedLight.png")
        l_wingRedLightSp:setPosition(getCenterPoint(l_wing))
        l_wing:addChild(l_wingRedLightSp)
        l_wingRedLightSp:setBlendFunc(blendFunc)
        l_wingRedLightSp:setTag(1)
        l_wingRedLightSp:setVisible(false)

        local l_fHightLightSp = CCSprite:createWithSpriteFrameName("l_fHightLight1.png")
        l_fHightLightSp:setPosition(getCenterPoint(l_wing))
        l_wing:addChild(l_fHightLightSp)
        l_fHightLightSp:setBlendFunc(blendFunc)
        l_fHightLightSp:setVisible(false)
        l_fHightLightSp:setTag(4)

        --翅膀动态图
        local arr = CCArray:create()
        local deT = CCDelayTime:create(l_wingCdTb[idx])
        local RotateTo1 = CCRotateTo:create((4-l_wingCdTb[idx]) * 0.5, l_wingrotateTb[idx][1])
        local RotateTo2 = CCRotateTo:create((4-l_wingCdTb[idx]) * 0.5, l_wingrotateTb[idx][2])
        arr:addObject(deT)
        arr:addObject(RotateTo1)
        arr:addObject(RotateTo2)
        local seq = CCSequence:create(arr)
        local repeatEverAction=CCRepeatForever:create(seq)
        l_wing:runAction(repeatEverAction)

        local acArr = CCArray:create()
        acArr:addObject(CCCallFuncN:create(daijiAcFun))
        acArr:addObject(CCDelayTime:create(3))
        acArr:addObject(CCCallFuncN:create(baofaAcFun1))
        acArr:addObject(CCDelayTime:create(1.122))
        acArr:addObject(CCCallFuncN:create(baofaAcFun))
        acArr:addObject(CCDelayTime:create(8-3-1.122))
        l_wing:runAction(CCRepeatForever:create(CCSequence:create(acArr)))
    end
    
    ---------------------- r i g h t ----------------------
    local r_wingRoot = CCSprite:createWithSpriteFrameName("r_wingRoot.png")
    r_wingRoot:setPosition(posX+3,posY+24)
    buildingSp:addChild(r_wingRoot)
    local r_wingRoot2 = CCSprite:createWithSpriteFrameName("r_wingRoot.png")
    r_wingRoot2:setPosition(getCenterPoint(r_wingRoot))
    r_wingRoot:addChild(r_wingRoot2,6)

    local r_rootCenterPosx,r_rootCenterPosy = r_wingRoot:getContentSize().width *0.5,r_wingRoot:getContentSize().height * 0.5
    local r_wingMovPosTb = {ccp(8,21),ccp(7,8),ccp(6,3),ccp(6,2),ccp(5,-1)}
    local r_wingScaleTb = {1,0.7,0.48,0.38,0.35}
    local r_wingRoTb = {16,23,30,39,46}
    local r_wingCdTb = {0.33,0.66,1,1.33,1.66}
    local r_wingrotateTb = {{19,16}, {27,23}, {35,30}, {44,39}, {52,46}}

    for idx=1,5 do
        local r_wing = CCSprite:createWithSpriteFrameName("r_wing.png")
        r_wing:setPosition(r_wingMovPosTb[idx].x + r_rootCenterPosx,r_wingMovPosTb[idx].y + r_rootCenterPosy)
        r_wing:setAnchorPoint(ccp(0.5,0.14))
        r_wing:setScale(r_wingScaleTb[idx])
        r_wing:setRotation(r_wingRoTb[idx])
        r_wingRoot:addChild(r_wing,5 - idx)
        r_wing:setTag(100+idx)

        local r_wingSSSp = CCSprite:createWithSpriteFrameName("r_wingSS.png")
        r_wingSSSp:setPosition(getCenterPoint(r_wing))
        r_wing:addChild(r_wingSSSp,-1)
        r_wingSSSp:setOpacity(0)
        r_wingSSSp:setBlendFunc(blendFunc)
        r_wingSSSp:setTag(3)
        
        local r_wingDarkLightSp = CCSprite:createWithSpriteFrameName("r_flowingLight1.png")
        r_wingDarkLightSp:setPosition(getCenterPoint(r_wing))
        r_wing:addChild(r_wingDarkLightSp)
        r_wingDarkLightSp:setBlendFunc(blendFunc)
        r_wingDarkLightSp:setTag(2)
        r_wingDarkLightSp:setVisible(false)

        local r_wingRedLightSp = CCSprite:createWithSpriteFrameName("r_wingRedLight.png")
        r_wingRedLightSp:setPosition(getCenterPoint(r_wing))
        r_wing:addChild(r_wingRedLightSp)
        r_wingRedLightSp:setBlendFunc(blendFunc)
        r_wingRedLightSp:setVisible(false)
        r_wingRedLightSp:setTag(1)

        local r_fHightLightSp = CCSprite:createWithSpriteFrameName("r_fHightLight1.png")
        r_fHightLightSp:setPosition(getCenterPoint(r_wing))
        r_wing:addChild(r_fHightLightSp)
        r_fHightLightSp:setBlendFunc(blendFunc)
        r_fHightLightSp:setVisible(false)
        r_fHightLightSp:setTag(4)

        local arr = CCArray:create()
        local RotateTo1 = CCRotateTo:create((4-r_wingCdTb[idx]) * 0.5, r_wingrotateTb[idx][1])
        local RotateTo2 = CCRotateTo:create((4-r_wingCdTb[idx]) * 0.5, r_wingrotateTb[idx][2])
        arr:addObject(CCDelayTime:create(r_wingCdTb[idx]))
        arr:addObject(RotateTo1)
        arr:addObject(RotateTo2)
        r_wing:runAction(CCRepeatForever:create(CCSequence:create(arr)))

        
        local acArr = CCArray:create()
        acArr:addObject(CCCallFuncN:create(daijiAcFun))
        acArr:addObject(CCDelayTime:create(3))
        acArr:addObject(CCCallFuncN:create(baofaAcFun1))
        acArr:addObject(CCDelayTime:create(1.122))
        acArr:addObject(CCCallFuncN:create(baofaAcFun))
        acArr:addObject(CCDelayTime:create(8-3-1.122))
        r_wing:runAction(CCRepeatForever:create(CCSequence:create(acArr)))
    end

    ------------------------------------------ r u n ----- a c t i o n ------------------------------------------
    local l_wingRotateTo1 = CCRotateTo:create(2, -5)
    local l_wingRotateTo2 = CCRotateTo:create(2, 0)
    local l_wingSeq=CCSequence:createWithTwoActions(l_wingRotateTo1,l_wingRotateTo2)
    local l_wingRepeatEver=CCRepeatForever:create(l_wingSeq)
    l_wingRoot:runAction(l_wingRepeatEver)

    local r_wingRotateTo1 = CCRotateTo:create(2, 3)
    local r_wingRotateTo2 = CCRotateTo:create(2, 0)
    local r_wingSeq=CCSequence:createWithTwoActions(r_wingRotateTo1,r_wingRotateTo2)
    local r_wingRepeatEver=CCRepeatForever:create(r_wingSeq)
    r_wingRoot:runAction(r_wingRepeatEver)

    --------------------------------------------------------------------------------------------------------------
    --脚底两个光圈
    local yellowRingSp = CCSprite:createWithSpriteFrameName("yellowRing.png")
    yellowRingSp:setPosition(posX +6, posY +23)
    yellowRingSp:setOpacity(0)
    yellowRingSp:setScaleY(0.5)
    buildingSp:addChild(yellowRingSp,8)

    local yellowRingRealSp = CCSprite:createWithSpriteFrameName("yellowRing.png")
    yellowRingRealSp:setPosition(getCenterPoint(yellowRingSp))
    yellowRingSp:addChild(yellowRingRealSp)
    yellowRingRealSp:setBlendFunc(blendFunc)

    --光圈效果
    local yRotateTo = CCRotateTo:create(2.5,180)
    local yRotateTo2 = CCRotateTo:create(2.5,360)
    local yArr = CCArray:create()
    yArr:addObject(yRotateTo)
    yArr:addObject(yRotateTo2)
    local ySeq = CCSequence:create(yArr)
    local rototeRepeat1 = CCRepeatForever:create(ySeq)
    yellowRingRealSp:runAction(rototeRepeat1)

    
    local blueRingSp = CCSprite:createWithSpriteFrameName("blueRing.png")
    blueRingSp:setPosition(posX +6, posY +23)
    blueRingSp:setOpacity(0)
    blueRingSp:setScaleY(0.5)
    buildingSp:addChild(blueRingSp,8)

    local blueRingRealSp = CCSprite:createWithSpriteFrameName("blueRing.png")
    blueRingRealSp:setPosition(getCenterPoint(blueRingSp))
    blueRingSp:addChild(blueRingRealSp)
    blueRingRealSp:setBlendFunc(blendFunc)

    local bRotateTo = CCRotateTo:create(2.5,-180)
    local bRotateTo2 = CCRotateTo:create(2.5,-360)
    local bArr = CCArray:create()
    bArr:addObject(bRotateTo)
    bArr:addObject(bRotateTo2)
    local bSeq = CCSequence:create(bArr)
    local rototeRepeat2 = CCRepeatForever:create(bSeq)
    blueRingRealSp:runAction(rototeRepeat2)

    --角色待机
    local playerHoldingSp = CCSprite:createWithSpriteFrameName("pHolding_1.png")
    playerHoldingSp:setPosition(posX+5, posY + 44.5)
    buildingSp:addChild(playerHoldingSp,9)

    local animArr=CCArray:create()
    for kk=1,15 do
       local nameStr="pHolding_"..kk..".png"
       local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
       animArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.2)
    local animate=CCAnimate:create(animation)
    local playerActionForever=CCRepeatForever:create(animate)
    playerHoldingSp:runAction(playerActionForever)

    --角色爆发
    local playerEruptingSp = CCSprite:createWithSpriteFrameName("pErupting_1.png")
    playerEruptingSp:setPosition(posX+5, posY + 44.5)
    playerEruptingSp:setVisible(false)
    buildingSp:addChild(playerEruptingSp,9) 

    --角色脚底光束
    local upingBeamSp = CCSprite:createWithSpriteFrameName("upingBeam_1.png")
    upingBeamSp:setPosition(posX +5.5, posY +54)
    buildingSp:addChild(upingBeamSp,9)
    upingBeamSp:setBlendFunc(blendFunc)

    --脚底光束动画
    local upingBeamArr = CCArray:create()
    for kk=1,15 do
       local nameStr="upingBeam_"..kk..".png"
       local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
       upingBeamArr:addObject(frame)
    end
    local upingBeamAnimation=CCAnimation:createWithSpriteFrames(upingBeamArr)
    upingBeamAnimation:setDelayPerUnit(0.066)
    local upingBeamAnimate=CCAnimate:create(upingBeamAnimation)
    local upingBeamForever=CCRepeatForever:create(upingBeamAnimate)
    upingBeamSp:runAction(upingBeamForever)


    --三个位置的光柱
    local columnPosTb = {ccp(posX - 50, posY + 9), 
                         ccp(posX + 6,  posY - 20), 
                         ccp(posX + 62, posY + 9)
                        }
    for i=1,3 do
        local columnSp = CCSprite:createWithSpriteFrameName("upLightColumn_1.png")
        columnSp:setPosition(columnPosTb[i])
        buildingSp:addChild(columnSp,7) 
        columnSp:setBlendFunc(blendFunc)

        local animArr=CCArray:create()
        for kk=1,15 do
           local nameStr="upLightColumn_"..kk..".png"
           local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
           animArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.066)
        local animate=CCAnimate:create(animation)
        local columnSpRepeat=CCRepeatForever:create(animate)
        columnSp:runAction(columnSpRepeat)
    end

    -----角色爆发特效精灵
    local eruptingSp = CCSprite:createWithSpriteFrameName("bBaseErupting_1.png")
    eruptingSp:setPosition(posX + 6, posY + 38.5)
    eruptingSp:setBlendFunc(blendFunc)
    eruptingSp:setVisible(false)
    buildingSp:addChild(eruptingSp,9)   

    --角色爆发动画
    local eruptingDeT = CCDelayTime:create(3)
    local function pHoldingCallback()
        if playerHoldingSp then
            playerHoldingSp:setVisible(false)
        end
        if playerEruptingSp then
            playerEruptingSp:setVisible(true)
        end
    end
    local funcHandler=CCCallFunc:create(pHoldingCallback)

    local eruptingAnimArr=CCArray:create()
    for kk=1,27 do
       local nameStr="pErupting_"..kk..".png"
       local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
       eruptingAnimArr:addObject(frame)
    end
    local eruptingAnimation=CCAnimation:createWithSpriteFrames(eruptingAnimArr)
    eruptingAnimation:setDelayPerUnit(0.066)
    local eruptingAnimate=CCAnimate:create(eruptingAnimation)

    local function eruptingCallback()
        if playerHoldingSp then
            playerHoldingSp:setVisible(true)
        end
        if playerEruptingSp then
            playerEruptingSp:setVisible(false)
        end
    end 
    local funcHandler2 = CCCallFunc:create(eruptingCallback)

    local eruptingDeT2 = CCDelayTime:create(3.218)
    local eruptingArr = CCArray:create()
    eruptingArr:addObject(eruptingDeT)
    eruptingArr:addObject(funcHandler)
    eruptingArr:addObject(eruptingAnimate)
    eruptingArr:addObject(funcHandler2)
    eruptingArr:addObject(eruptingDeT2)

    local eruptingSeq=CCSequence:create(eruptingArr)
    local playerEruptingForever=CCRepeatForever:create(eruptingSeq)
    playerEruptingSp:runAction(playerEruptingForever)


    -----角色爆发特效动画
    local eruptingSpDeT = CCDelayTime:create(3 + 1.122)
    local function eruptingShowCallback()
        if eruptingSp then
            eruptingSp:setVisible(true)
        end
    end
    local eruptingSpHandler=CCCallFunc:create(eruptingShowCallback)

    local eruptingAnimArr=CCArray:create()
    for kk=1,10 do
       local nameStr="bBaseErupting_"..kk..".png"
       local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
       eruptingAnimArr:addObject(frame)
    end
    local eruptingAnimation=CCAnimation:createWithSpriteFrames(eruptingAnimArr)
    eruptingAnimation:setDelayPerUnit(0.066)
    local eruptingAnimate=CCAnimate:create(eruptingAnimation)

    local function eruptingHiddenCallback()
        if eruptingSp then
            eruptingSp:setVisible(false)
        end
    end 
    local eruptingSpHandler2 = CCCallFunc:create(eruptingHiddenCallback)

    local eruptingSpDeT2 = CCDelayTime:create(8 - 3 -1.122 - 0.66)
    local eruptingSpArr = CCArray:create()
    eruptingSpArr:addObject(eruptingSpDeT)
    eruptingSpArr:addObject(eruptingSpHandler)
    eruptingSpArr:addObject(eruptingAnimate)
    eruptingSpArr:addObject(eruptingSpHandler2)
    eruptingSpArr:addObject(eruptingSpDeT2)

    local eruptingSpSeq=CCSequence:create(eruptingSpArr)
    local eruptingSpForever=CCRepeatForever:create(eruptingSpSeq)
    eruptingSp:runAction(eruptingSpForever)
    
    return buildingSp
end


function G_addMainBuildAnimateForSkin9(parent,effPosX,effPosY,scaleValue,isMainBuild)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin5.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldCupLiHua.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local baseSp
    if parent then
        baseSp = CCSprite:createWithSpriteFrameName("mainBuild_forSkin_3.png")
        baseSp:setAnchorPoint(ccp(0.5,0.5))
        baseSp:setPosition(ccp(effPosX, effPosY))
        if isMainBuild == true then
            baseSp:setOpacity(0)
        end
        parent:addChild(baseSp)
    end

    if scaleValue and baseSp then
        baseSp:setScale(scaleValue)
    end

    local posX,posY = G_getW(baseSp)/2+5, G_getH(baseSp)/2+2

    if baseSp ~= nil then
        local animArr,frame,animation,sp,actionArr,seq
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_ONE
        blendFunc.dst=GL_ONE

        local totalTime = 5

        --hua：播放速度0.07秒每张图。
        animArr=CCArray:create()
        for kk=1,10 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("bs22_hua_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.08)

        local huaPosTb = {ccp(posX+95,posY+4),ccp(posX-39,posY-77)}
        local huaWaitTimeTb = {1.17,1.75,2.33}

        for i=1,2 do
            for j=1,3 do
                sp = CCSprite:createWithSpriteFrameName("bs22_hua_1.png")
                sp:setAnchorPoint(ccp(0.5,0.5))
                sp:setPosition(huaPosTb[i])
                baseSp:addChild(sp)
                sp:setBlendFunc(blendFunc)
                sp:setOpacity(0)
                if j == 2 then
                    sp:setFlipX(true)
                    sp:setPositionX(huaPosTb[i].x+2)
                end
                actionArr = CCArray:create()
                actionArr:addObject(CCDelayTime:create(huaWaitTimeTb[j]-0.01))--开始等待时间
                actionArr:addObject(CCFadeTo:create(0.01,255))--显示
                actionArr:addObject(CCAnimate:create(animation))--播放序列帧
                actionArr:addObject(CCFadeTo:create(totalTime - huaWaitTimeTb[j]-0.01 - 0.8,0))--隐藏
                -- actionArr:addObject(CCDelayTime:create(totalTime - huaWaitTimeTb[j]-0.01 - 0.8))--间隔时间
                seq = CCSequence:create(actionArr)
                sp:runAction(CCRepeatForever:create(seq))
            end
        end

        --tf
        animArr=CCArray:create()
        for kk=1,9 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("bs22_tf_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        sp = CCSprite:createWithSpriteFrameName("bs22_tf_1.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+7.5,posY-36.3))
        baseSp:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.13)
        actionArr = CCArray:create()
        actionArr:addObject(CCDelayTime:create(0.99))
        actionArr:addObject(CCFadeTo:create(0.01,255))
        actionArr:addObject(CCAnimate:create(animation))
        actionArr:addObject(CCFadeTo:create(0.1,0))
        actionArr:addObject(CCDelayTime:create(totalTime - 1 - 0.13 * 9 - 0.1))
        seq = CCSequence:create(actionArr)
        sp:runAction(CCRepeatForever:create(seq))

        --wu
        local wuTimeCfg = {{0,1,1.25,2.5,3.33,3.75,5},{0,1,2.25,3.5,4.42,5},{0,1.33,2.58,3.33,3.83,5},{0,0.75,2,2.75,3.75,4.42,5},{0,1.25,2.5,3.33,3.75,5}}
        local wuOpacityCfg = {{0,1,0,1,1,0,0},{0,1,1,0,1,0},{0,1,0,1,1,0},{0,0,1,0,1,0,0},{0,1,0,1,1,0}}
        for i=1,SizeOfTable(wuTimeCfg) do
            sp = CCSprite:createWithSpriteFrameName("bs22_wu"..i..".png")
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setPosition(ccp(posX-68,posY+64))
            baseSp:addChild(sp)
            sp:setBlendFunc(blendFunc)
            sp:setOpacity(0)

            actionArr = CCArray:create()
            for j=2,SizeOfTable(wuTimeCfg[i]) do
                if wuOpacityCfg[i][j] == wuOpacityCfg[i][j-1] then
                    actionArr:addObject(CCDelayTime:create(wuTimeCfg[i][j]-wuTimeCfg[i][j-1]))
                else
                    actionArr:addObject(CCFadeTo:create(wuTimeCfg[i][j]-wuTimeCfg[i][j-1],wuTimeCfg[i][j] * 255))
                end
            end
            seq = CCSequence:create(actionArr)
            sp:runAction(CCRepeatForever:create(seq))
        end

        --long_ac
        local long = CCSprite:createWithSpriteFrameName("bs22_long_ac_1.png")
        long:setAnchorPoint(ccp(0.5,0.5))
        long:setPosition(ccp(posX+18.5,posY+40))
        baseSp:addChild(long)

        animArr=CCArray:create()
        for kk=1,15 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("bs22_long_ac_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.11)
        local longAnimate = CCAnimate:create(animation)
        long:runAction(CCRepeatForever:create(longAnimate))

        --long
        local longSp1 = CCSprite:createWithSpriteFrameName("bs22_long_1.png")
        longSp1:setAnchorPoint(ccp(0.5,0.5))
        longSp1:setPosition(ccp(posX+10,posY+27.5))
        baseSp:addChild(longSp1)
        longSp1:setBlendFunc(blendFunc)
        longSp1:setOpacity(0)
        actionArr = CCArray:create()
        actionArr:addObject(CCDelayTime:create(4.17))
        actionArr:addObject(CCFadeTo:create(0.16,255*0.6))
        actionArr:addObject(CCFadeTo:create(0.67,0))
        longSp1:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))

        local longSp2 = CCSprite:createWithSpriteFrameName("bs22_long_2.png")
        longSp2:setAnchorPoint(ccp(0.5,0.5))
        longSp2:setPosition(ccp(posX+19.3,posY+27.8))
        baseSp:addChild(longSp2)
        longSp2:setBlendFunc(blendFunc)
        longSp2:setOpacity(0)
        local function longSp2Ac()
            longSp2:setScale(1)
            longSp2:runAction(CCSequence:createWithTwoActions(CCFadeTo:create(0.33,255*0.5),CCFadeTo:create(0.5,0)))
            longSp2:runAction(CCScaleTo:create(0.5,1.2))
        end
        actionArr = CCArray:create()
        actionArr:addObject(CCDelayTime:create(4.17))
        actionArr:addObject(CCCallFuncN:create(longSp2Ac))
        actionArr:addObject(CCDelayTime:create(totalTime-4.17))
        longSp2:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))


        --long_sg
        local longSgSp = CCSprite:createWithSpriteFrameName("bs22_long_sg_1.png")
        longSgSp:setAnchorPoint(ccp(0.5,0.5))
        longSgSp:setPosition(ccp(posX+19.5,posY+30.3))
        baseSp:addChild(longSgSp)
        longSgSp:setBlendFunc(blendFunc)
        longSgSp:setOpacity(0)

        animArr=CCArray:create()
        for kk=1,10 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("bs22_long_sg_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.13)
        actionArr = CCArray:create()
        actionArr:addObject(CCDelayTime:create(3.06))
        actionArr:addObject(CCFadeTo:create(0.02,255))
        actionArr:addObject(CCAnimate:create(animation))
        actionArr:addObject(CCFadeTo:create(0.02,0))
        actionArr:addObject(CCDelayTime:create(totalTime-3.1-1.3))
        longSgSp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))

        --liHua
        local liHuaSp = CCSprite:createWithSpriteFrameName("bs22_liHua_1.png")
        liHuaSp:setAnchorPoint(ccp(0.5,0.5))
        liHuaSp:setPosition(ccp(posX-55.8,posY+145.4))
        baseSp:addChild(liHuaSp)
        liHuaSp:setBlendFunc(blendFunc)

        local function liHuaSpAc1()
            local animArr=CCArray:create()
            local frame
            for kk=1,19 do
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("bs22_liHua_"..kk..".png")
                if frame then
                   animArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(animArr)
            animation:setDelayPerUnit(0.13)
            liHuaSp:runAction(CCAnimate:create(animation))
        end

        local function liHuaSpAc2()
            local animArr = CCArray:create()
            local frame
            for kk=19,1,-1 do
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("bs22_liHua_"..kk..".png")
                if frame then
                   animArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(animArr)
            animation:setDelayPerUnit(0.08)
            liHuaSp:runAction(CCAnimate:create(animation))
        end

        actionArr = CCArray:create()
        actionArr:addObject(CCDelayTime:create(0.5))
        actionArr:addObject(CCCallFuncN:create(liHuaSpAc1))
        actionArr:addObject(CCDelayTime:create(2.34))
        actionArr:addObject(CCCallFuncN:create(liHuaSpAc2))
        actionArr:addObject(CCDelayTime:create(totalTime - 2.84))

        seq = CCSequence:create(actionArr)
        liHuaSp:runAction(CCRepeatForever:create(seq))

        --zi
        local ziTimeCfg = {1.58,1.92,2.17,2.42,2.75,3.08,3.42,3.75}
        local ziOpacityCfg = {0,1,1,0.4,0.8,0.3,0.2,0}
        local ziSp1 = CCSprite:createWithSpriteFrameName("bs22_zi_2.png")
        ziSp1:setAnchorPoint(ccp(0.5,0.5))
        ziSp1:setPosition(ccp(posX-55,posY+145.5))
        baseSp:addChild(ziSp1)
        ziSp1:setBlendFunc(blendFunc)
        ziSp1:setOpacity(0)
        actionArr = CCArray:create()
        for i=1,SizeOfTable(ziTimeCfg) do
            if i == 1 then
                actionArr:addObject(CCDelayTime:create(ziTimeCfg[i]))
            else
                if ziOpacityCfg[i] ~= ziOpacityCfg[i-1] then
                    actionArr:addObject(CCFadeTo:create(ziTimeCfg[i]-ziTimeCfg[i-1],ziOpacityCfg[i] * 255))
                else
                    actionArr:addObject(CCDelayTime:create(ziTimeCfg[i]-ziTimeCfg[i-1]))
                end
            end
        end
        actionArr:addObject(CCDelayTime:create(totalTime - ziTimeCfg[SizeOfTable(ziTimeCfg)]))
        seq = CCSequence:create(actionArr)
        ziSp1:runAction(CCRepeatForever:create(seq))

        ziTimeCfg = {1.92,2.25,2.58,2.92,3.25}
        ziOpacityCfg = {0,0.5,0,0.15,0}
        local ziSp2 = CCSprite:createWithSpriteFrameName("bs22_zi_1.png")
        ziSp2:setAnchorPoint(ccp(0.5,0.5))
        ziSp2:setPosition(ccp(posX-55,posY+145.5))
        baseSp:addChild(ziSp2)
        ziSp2:setBlendFunc(blendFunc)
        ziSp2:setOpacity(0)
        actionArr = CCArray:create()
        for i=1,SizeOfTable(ziTimeCfg) do
            if i == 1 then
                actionArr:addObject(CCDelayTime:create(ziTimeCfg[i]))
            else
                actionArr:addObject(CCFadeTo:create(ziTimeCfg[i]-ziTimeCfg[i-1],ziOpacityCfg[i] * 255))
            end
        end
        actionArr:addObject(CCDelayTime:create(totalTime - ziTimeCfg[SizeOfTable(ziTimeCfg)]))
        seq = CCSequence:create(actionArr)
        ziSp2:runAction(CCRepeatForever:create(seq))

        local posCfg = {ccp(-153,-96),ccp(-157,-145),ccp(-86,-125),ccp(-161,-95),ccp(-45,-183),ccp(-160,-153),ccp(-90,-128)}
        local timeCfg = {0,0.25,0.5,0.75,1,1.25,1.5}
        local lihuaCfg = {"hong","huang","lan","lan","hong","huang","lan"}
        local lihuaIndex = 1
        local function playLiHua()
            local lihuaType = lihuaCfg[lihuaIndex]
            local pos = posCfg[lihuaIndex]
            G_addOneEff(baseSp, ccp(posX+pos.x,posY-pos.y) , 19, "worldCup_lihua_"..lihuaType,{delay=0.08,isblend=false,scale=1.2,isOne=true,childNum=-1})
            if lihuaIndex == SizeOfTable(lihuaCfg) then
                lihuaIndex = 1
            else
                lihuaIndex = lihuaIndex + 1
            end 
        end
        actionArr = CCArray:create()
        for i=1,SizeOfTable(lihuaCfg) do
            local time
            if i == 1 then
                time = timeCfg[i]
            else
                time = timeCfg[i]-timeCfg[i-1]
            end
            actionArr:addObject(CCDelayTime:create(time))
            actionArr:addObject(CCCallFuncN:create(playLiHua)) 
        end
        actionArr:addObject(CCDelayTime:create(totalTime - timeCfg[SizeOfTable(timeCfg)]))
        baseSp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))

        local addSp = CCSprite:createWithSpriteFrameName("bs22_add.png")
        addSp:setAnchorPoint(ccp(0.5,0.5))
        addSp:setPosition(ccp(posX+69.5,posY-61))
        baseSp:addChild(addSp)
    end
end

function G_addMainBuildAnimateForSkin10(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin6.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if baseSp ~= nil then
        G_addOneEff(baseSp, ccp(posX, posY), 15, "world_island_6_123_img",{isblend=false, delay=0.1})
    end
end

function G_addMainBuildAnimateForSkin11(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin6.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if baseSp ~= nil then
        G_addOneEff(baseSp, ccp(posX, posY), 12, "world_island_6_123_light_",{isblend=false, delay=0.15})
    end
end

function G_addMainBuildAnimateForSkin12(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin7.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if baseSp ~= nil then
        local animArr,frame,animation,sp,actionArr,seq
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_ONE
        blendFunc.dst=GL_ONE

        local door1 = CCSprite:createWithSpriteFrameName("baseSkin_125_doorLeft.png")
        door1:setAnchorPoint(ccp(0,0))
        door1:setPosition(ccp(posX,posY))
        baseSp:addChild(door1)

        local door2 = CCSprite:createWithSpriteFrameName("baseSkin_125_doorRight.png")
        door2:setAnchorPoint(ccp(0,0))
        door2:setPosition(ccp(posX,posY))
        baseSp:addChild(door2)

        local function action1( sp )
            local moveBy1 = CCMoveBy:create(4,ccp(-10,10))
            local moveBy2 = CCMoveBy:create(6,ccp(-10,-20))
            local moveBy3 = CCMoveBy:create(5,ccp(20,10))

            local acArr = CCArray:create()
            acArr:addObject(moveBy1)
            acArr:addObject(moveBy2)
            acArr:addObject(moveBy3)

            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            sp:runAction(repeatForever)
        end

        local function action2( sp )
            local moveBy1 = CCMoveBy:create(6,ccp(0,-15))
            local moveBy2 = CCMoveBy:create(6,ccp(0,15))

            local acArr = CCArray:create()
            acArr:addObject(moveBy1)
            acArr:addObject(moveBy2)

            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            sp:runAction(repeatForever)
        end

        local function callbackFuc( ... )
            action1( door1 )
            action1( door2 )
        end
        local delay = CCDelayTime:create(1.5)
        local callback = CCCallFunc:create(callbackFuc)
        local acArr = CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callback)
        local seq=CCSequence:create(acArr)
        -- door1:runAction(seq)
        door2:runAction(seq)

        local shadow = CCSprite:createWithSpriteFrameName("baseSkin_125_shadow.png")
        shadow:setAnchorPoint(ccp(0,0))
        shadow:setPosition(ccp(posX+70,posY-130))
        baseSp:addChild(shadow)

        --翅膀出现
        local metalSp1 = CCSprite:createWithSpriteFrameName("baseSkin_125_wing1.png")
        local pzArr1=CCArray:create()
        for kk=1,10 do
            local nameStr="baseSkin_125_wing"..kk..".png"
            local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr1:addObject(frame1)
        end
        local animation1=CCAnimation:createWithSpriteFrames(pzArr1)
        animation1:setDelayPerUnit(0.1)
        local animate1=CCAnimate:create(animation1)
        metalSp1:setAnchorPoint(ccp(0,0))
        metalSp1:setPosition(ccp(posX+65,posY+70))
        baseSp:addChild(metalSp1,6)
        metalSp1:runAction(animate1)

        --烟雾
        local metalSp2 = CCSprite:createWithSpriteFrameName("baseSkin_125_smoke1.png")
        metalSp2:setBlendFunc(blendFunc)
        metalSp2:setScale(2)
        metalSp2:setOpacity(0)
        metalSp2:setAnchorPoint(ccp(0,1))
        metalSp2:setPosition(ccp(posX+60,posY+200))
        baseSp:addChild(metalSp2,1)

        local function runPzarr(  )
            local pzArr2=CCArray:create()
            for kk=1,10 do
                local nameStr="baseSkin_125_smoke"..kk..".png"
                local frame2 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr2:addObject(frame2)
            end
            local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
            animation2:setDelayPerUnit(0.15)
            local animate2=CCAnimate:create(animation2)
            local repeatForever21=CCRepeatForever:create(animate2)
            metalSp2:runAction(repeatForever21)
        end
        local delay2 = CCDelayTime:create(0.8)
        local fade22 = CCFadeTo:create(0.1,255)
        local callback2 = CCCallFunc:create(runPzarr)
        local acArr2 = CCArray:create()
        acArr2:addObject(delay2)
        acArr2:addObject(fade22)
        acArr2:addObject(callback2)
        local seq2=CCSequence:create(acArr2)
        metalSp2:runAction(seq2)

        --船出现
        local metalSp3 = CCSprite:createWithSpriteFrameName("baseSkin_125_ship1.png")
        local pzArr3=CCArray:create()
        for kk=1,8 do
            local nameStr="baseSkin_125_ship"..kk..".png"
            local frame3 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr3:addObject(frame3)
        end
        local animation3=CCAnimation:createWithSpriteFrames(pzArr3)
        animation3:setDelayPerUnit(0.1)
        local animate3=CCAnimate:create(animation3)
        metalSp3:setAnchorPoint(ccp(0,0))
        metalSp3:setPosition(ccp(posX+25,posY-10))
        baseSp:addChild(metalSp3,4)
        metalSp3:runAction(animate3)

        local function callbackFuc3( ... )
            action2( metalSp3 )
        end
        local delay3 = CCDelayTime:create(1)
        local callback3 = CCCallFunc:create(callbackFuc3)
        local acArr3 = CCArray:create()
        acArr3:addObject(delay3)
        acArr3:addObject(callback3)
        local seq3=CCSequence:create(acArr3)
        metalSp3:runAction(seq3)

        --船出现特效
        local metalSp4 = CCSprite:createWithSpriteFrameName("baseSkin_125_appear1.png")
        metalSp4:setBlendFunc(blendFunc)
        metalSp4:setAnchorPoint(ccp(0,0))
        metalSp4:setPosition(ccp(posX+15,posY-100))
        baseSp:addChild(metalSp4,5)
        local pzArr4=CCArray:create()
        metalSp4:setScale(2)
        for kk=1,10 do
            local nameStr="baseSkin_125_appear"..kk..".png"
            local frame4 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr4:addObject(frame4)
        end
        local function appear(  )
            -- if metalSp4 then
            --     metalSp4:removeFromParentAndCleanup(true)
            --     metalSp4=nil
            -- end
            local function callback4( ... )
                if metalSp4 then
                    metalSp4:removeFromParentAndCleanup(true)
                    metalSp4=nil
                end
            end
            local fadeOut = CCFadeTo:create(0.25,0)
            local callback4 = CCCallFunc:create(callback4)
            local acArr4 = CCArray:create()
            acArr4:addObject(fadeOut)
            acArr4:addObject(callback4)
            local seq4=CCSequence:create(acArr4)
            metalSp4:runAction(seq4)
            
            --出现之后的持续光效（翅膀）
            local metalSp5 = CCSprite:createWithSpriteFrameName("baseSkin_125_wingHit1.png")
            -- metalSp5:setBlendFunc(blendFunc)
            -- metalSp5:setScale(2)
            metalSp5:setAnchorPoint(ccp(0,0))
            metalSp5:setPosition(ccp(posX+160,posY+65))
            baseSp:addChild(metalSp5,6)
            local pzArr5=CCArray:create()
            for kk=1,10 do
                local nameStr="baseSkin_125_wingHit"..kk..".png"
                local frame5 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr5:addObject(frame5)
            end
            local animation5=CCAnimation:createWithSpriteFrames(pzArr5)
            animation5:setDelayPerUnit(0.2)
            local animate5=CCAnimate:create(animation5)
            local repeatForever5=CCRepeatForever:create(animate5)
            metalSp5:runAction(repeatForever5)

            local function callbackFuc5( ... )
                action2( metalSp5 )
            end
            local delay5 = CCDelayTime:create(1)
            local callback5 = CCCallFunc:create(callbackFuc5)
            local acArr5 = CCArray:create()
            acArr5:addObject(delay5)
            acArr5:addObject(callback5)
            local seq5=CCSequence:create(acArr5)
            metalSp5:runAction(seq5)



            local metalSp6 = CCSprite:createWithSpriteFrameName("baseSkin_125_wingLight1.png")
            metalSp6:setScale(2)
            metalSp6:setAnchorPoint(ccp(0,0))
            metalSp6:setPosition(ccp(posX+25,posY+12))
            baseSp:addChild(metalSp6,5)
            local pzArr6=CCArray:create()
            for kk=1,10 do
                local nameStr="baseSkin_125_wingLight"..kk..".png"
                local frame6 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr6:addObject(frame6)
            end
            local animation6=CCAnimation:createWithSpriteFrames(pzArr6)
            animation6:setDelayPerUnit(0.2)
            local animate6=CCAnimate:create(animation6)
            local repeatForever6=CCRepeatForever:create(animate6)
            metalSp6:runAction(repeatForever6)

            local function callbackFuc6( ... )
                action2( metalSp6 )
            end
            local delay6 = CCDelayTime:create(1)
            local callback6 = CCCallFunc:create(callbackFuc6)
            local acArr6 = CCArray:create()
            acArr6:addObject(delay6)
            acArr6:addObject(callback6)
            local seq6=CCSequence:create(acArr6)
            metalSp6:runAction(seq6)



            local metalSp7 = CCSprite:createWithSpriteFrameName("baseSkin_125_light1.png")
            metalSp7:setBlendFunc(blendFunc)
            metalSp7:setScale(2)
            metalSp7:setAnchorPoint(ccp(0,0))
            metalSp7:setPosition(ccp(posX,posY))
            baseSp:addChild(metalSp7,3)
            local pzArr7=CCArray:create()
            for kk=1,10 do
                local nameStr="baseSkin_125_light"..kk..".png"
                local frame7 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr7:addObject(frame7)
            end
            local animation7=CCAnimation:createWithSpriteFrames(pzArr7)
            animation7:setDelayPerUnit(0.1)
            local animate7=CCAnimate:create(animation7)
            local repeatForever7=CCRepeatForever:create(animate7)
            metalSp7:runAction(repeatForever7)

            local function callbackFuc7( ... )
                action1( metalSp7 )
            end
            local delay7 = CCDelayTime:create(0.5)
            local callback7 = CCCallFunc:create(callbackFuc7)
            local acArr7 = CCArray:create()
            acArr7:addObject(delay7)
            acArr7:addObject(callback7)
            local seq7=CCSequence:create(acArr7)
            metalSp7:runAction(seq7)

            
            if metalSp1 then
                metalSp1:removeFromParentAndCleanup(true)
                metalSp1=nil
            end

        end
        local callback4 = CCCallFunc:create(appear)
        
        local animation4=CCAnimation:createWithSpriteFrames(pzArr4)
        animation4:setDelayPerUnit(0.1)
        local animate4=CCAnimate:create(animation4)
        local acArr4 = CCArray:create()
        acArr4:addObject(animate4)
        acArr4:addObject(callback4)
        local seq4=CCSequence:create(acArr4)
        metalSp4:runAction(seq4)

        
    end
end

function G_addMainBuildAnimateForSkin13(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin8.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if baseSp ~= nil then
        G_addOneEff(baseSp, ccp(posX, posY), 10, "baseSkin_126_down_",{isblend=true, delay=1/8,scale=2.9})
        G_addOneEff(baseSp, ccp(posX, posY), 8, "baseSkin_126_wind_",{isblend=false, delay=1/8})
        G_addOneEff(baseSp, ccp(posX, posY), 10, "baseSkin_126_up_",{isblend=true, delay=1/8,scale=2.85})
        
        
        local metalSp1 = CCSprite:createWithSpriteFrameName("baseSkin_126_cannon_left_1.png")
        metalSp1:setScale(2.9)
        local pzArr1=CCArray:create()
        for kk=1,8 do
            local nameStr="baseSkin_126_cannon_left_"..kk..".png"
            local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr1:addObject(frame1)
        end
        local num1 = 8
        for kk=1,8 do
            local nameStr="baseSkin_126_cannon_left_"..num1..".png"
            local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr1:addObject(frame1)
            num1 = num1-1
        end
        local animation1=CCAnimation:createWithSpriteFrames(pzArr1)
        animation1:setDelayPerUnit(1/8)
        local animate1=CCAnimate:create(animation1)
        metalSp1:setAnchorPoint(ccp(0.5,0.5))
        metalSp1:setPosition(ccp(posX,posY))
        baseSp:addChild(metalSp1)
        local repeatForever1=CCRepeatForever:create(animate1)
        metalSp1:runAction(repeatForever1)

        local metalSp2 = CCSprite:createWithSpriteFrameName("baseSkin_126_cannon_right_1.png")
        metalSp2:setScale(2.9)
        local pzArr2=CCArray:create()
        for kk=1,8 do
            local nameStr="baseSkin_126_cannon_right_"..kk..".png"
            local frame2 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr2:addObject(frame2)
        end
        local num2 = 8
        for kk=1,8 do
            local nameStr="baseSkin_126_cannon_right_"..num2..".png"
            local frame2 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr2:addObject(frame2)
            num2 = num2-1
        end
        local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
        animation2:setDelayPerUnit(1/8)
        local animate2=CCAnimate:create(animation2)
        metalSp2:setAnchorPoint(ccp(0.5,0.5))
        metalSp2:setPosition(ccp(posX,posY))
        baseSp:addChild(metalSp2)
        local repeatForever2=CCRepeatForever:create(animate2)
        metalSp2:runAction(repeatForever2)
    end
end

function G_addMainBuildAnimateForSkin14(parent,effPosX,effPosY,scaleValue)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin9.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local baseSp
    if parent then
        baseSp = G_addScale9Sp(parent, ccp(effPosX, effPosY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(10, 10), {anchorCcp=ccp(0.5, 0.5), opacity=0, scale=scaleValue or 1} )
    end
    if scaleValue and baseSp then
        baseSp:setScale(scaleValue)
    end

    local posX,posY = G_getW(baseSp)/2, G_getH(baseSp)/2

    if baseSp ~= nil then
        -- 顶部圆环
        local metalSp1 = CCSprite:createWithSpriteFrameName("ding_0.png")
        local pzArr1=CCArray:create()
        for kk=0,15 do
            local nameStr="ding_"..kk..".png"
            local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr1:addObject(frame1)
        end
        local animation1=CCAnimation:createWithSpriteFrames(pzArr1)
        animation1:setDelayPerUnit(0.1)
        local animate1=CCAnimate:create(animation1)
        metalSp1:setAnchorPoint(ccp(0.5, 0.5))
        metalSp1:setPosition(ccp(posX - 21.5, posY + 203))
        metalSp1:setScale(2.0)
        baseSp:addChild(metalSp1, 6)
        local repeatForever1=CCRepeatForever:create(animate1)
        metalSp1:runAction(repeatForever1)
        
        -- 顶部蓝色的门
        local metalSp2 = CCSprite:createWithSpriteFrameName("men2_0.png")
        local pzArr2=CCArray:create()
        for kk=0,15 do
            local nameStr="men2_"..kk..".png"
            local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr2:addObject(frame1)
        end
        local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
        animation2:setDelayPerUnit(0.1)
        local animate2=CCAnimate:create(animation2)
        metalSp2:setAnchorPoint(ccp(0.5, 0.5))
        metalSp2:setPosition(ccp(posX - 4.3, posY + 78.8))
        baseSp:addChild(metalSp2, 6)
        local repeatForever2=CCRepeatForever:create(animate2)
        metalSp2:runAction(repeatForever2)
        G_setBlendFunc(metalSp2, GL_SRC_ALPHA, GL_ONE)

        -- 九个小火焰
        local posTb = {
            ccp(posX - 130.5, posY + 30.5), 
            ccp(posX + 65.8, posY + 66.8),
            ccp(posX + 105.3, posY + 42.3),
            ccp(posX + 88.8, posY - 14),
            ccp(posX + 57, posY + 16),
            ccp(posX + 31.8, posY + 48.8),
            ccp(posX + 27, posY + 6),
            ccp(posX + 3, posY + 36.8),
            ccp(posX - 102.3, posY + 54.5),
            }
        for i = 1, 9 do
            local smallFireSp = CCSprite:createWithSpriteFrameName("small_fire_0.png")
            local pzArr_sFire=CCArray:create()
            for kk=0,7 do
                local nameStr="small_fire_"..kk..".png"
                local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr_sFire:addObject(frame1)
            end
            local animation_sFire=CCAnimation:createWithSpriteFrames(pzArr_sFire)
            animation_sFire:setDelayPerUnit(0.1)
            local animate_sFire=CCAnimate:create(animation_sFire)
            smallFireSp:setAnchorPoint(ccp(0.5, 0.5))
            smallFireSp:setPosition(posTb[i])
            baseSp:addChild(smallFireSp, 2)
            local repeatForever_smallFire=CCRepeatForever:create(animate_sFire)
            smallFireSp:runAction(repeatForever_smallFire)
            G_setBlendFunc(smallFireSp, GL_SRC_ALPHA, GL_ONE)
        end
        -- 三个光圈（蓝色的）
        local posTb = {ccp(posX + 186.5, posY + 0.5), ccp(posX - 202.3, posY - 8.8), ccp(posX - 22, posY - 100.8)}
        for i = 1, 3 do
            local lightSp_blue = CCSprite:createWithSpriteFrameName("blue_0.png")
            local pzArr_blue=CCArray:create()
            for kk=0,15 do
                local nameStr="blue_"..kk..".png"
                local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr_blue:addObject(frame1)
            end
            local animation_lightBlue=CCAnimation:createWithSpriteFrames(pzArr_blue)
            animation_lightBlue:setDelayPerUnit(0.1)
            local animate_lightBlue=CCAnimate:create(animation_lightBlue)
            lightSp_blue:setAnchorPoint(ccp(0.5, 0.5))
            lightSp_blue:setPosition(posTb[i])
            baseSp:addChild(lightSp_blue, 2)
            local repeatForever_lightBlue=CCRepeatForever:create(animate_lightBlue)
            lightSp_blue:runAction(repeatForever_lightBlue)
            G_setBlendFunc(lightSp_blue, GL_SRC_ALPHA, GL_ONE)
        end

        -- 三个黄色光柱（橙色的）
        local posTb = {ccp(posX - 202.5, posY + 70.5), ccp(posX + 188, posY + 78), ccp(posX - 20, posY - 25)}
        for i = 1, 3 do
            local lightSp_yellow = CCSprite:createWithSpriteFrameName("yellow_0.png")
            local pzArr_yellow=CCArray:create()
            for kk=0,15 do
                local nameStr="yellow_"..kk..".png"
                local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr_yellow:addObject(frame1)
            end
            local animation_lightYellow=CCAnimation:createWithSpriteFrames(pzArr_yellow)
            animation_lightYellow:setDelayPerUnit(0.1)
            local animate_lightYellow=CCAnimate:create(animation_lightYellow)
            lightSp_yellow:setAnchorPoint(ccp(0.5, 0.5))
            lightSp_yellow:setPosition(posTb[i])
            baseSp:addChild(lightSp_yellow, 2)
            local repeatForever_lightYellow=CCRepeatForever:create(animate_lightYellow)
            lightSp_yellow:runAction(repeatForever_lightYellow)
            G_setBlendFunc(lightSp_yellow, GL_SRC_ALPHA, GL_ONE)
        end

        -- 两个大火焰
        local posTb = {ccp(posX + 157.5, posY + 15.5), ccp(posX + 53, posY - 36.5)}
        for i = 1, 2 do
            local fireSp_big = CCSprite:createWithSpriteFrameName("big_fire_0.png")
            local pzArr_fireBig=CCArray:create()
            for kk=0,7 do
                local nameStr="big_fire_"..kk..".png"
                local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr_fireBig:addObject(frame1)
            end
            local animation_fireBig=CCAnimation:createWithSpriteFrames(pzArr_fireBig)
            animation_fireBig:setDelayPerUnit(0.1)
            local animate_fireBig=CCAnimate:create(animation_fireBig)
            fireSp_big:setAnchorPoint(ccp(0.5, 0.5))
            fireSp_big:setPosition(posTb[i])
            baseSp:addChild(fireSp_big, 2)
            local repeatForever_fireBig=CCRepeatForever:create(animate_fireBig)
            fireSp_big:runAction(repeatForever_fireBig)
            G_setBlendFunc(fireSp_big, GL_SRC_ALPHA, GL_ONE)
        end

        -- 蓝色大门
        local doorSp = CCSprite:createWithSpriteFrameName("men_blue_0.png")
        local pzArr_door=CCArray:create()
        for kk=0,15 do
            local nameStr="men_blue_"..kk..".png"
            local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr_door:addObject(frame1)
        end
        local animation_door=CCAnimation:createWithSpriteFrames(pzArr_door)
        animation_door:setDelayPerUnit(0.1)
        local animate_door=CCAnimate:create(animation_door)
        doorSp:setAnchorPoint(ccp(0.5, 0.5))
        doorSp:setPosition(ccp(posX + 122.5, posY - 81.5))
        baseSp:addChild(doorSp, 6)
        local repeatForever_door=CCRepeatForever:create(animate_door)
        doorSp:runAction(repeatForever_door)
        G_setBlendFunc(doorSp, GL_SRC_ALPHA, GL_ONE)
        
    end
end

function G_addMainBuildAnimateForSkin15(parent,effPosX,effPosY,scaleValue)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin10.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local baseSp
    if parent then
        baseSp = G_addScale9Sp(parent, ccp(effPosX, effPosY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(10, 10), {anchorCcp=ccp(0.5, 0.5), opacity=0, scale=scaleValue or 1} )
    end
    if scaleValue and baseSp then
        baseSp:setScale(scaleValue)
    end

    local posX,posY = G_getW(baseSp)/2, G_getH(baseSp)/2

    if baseSp ~= nil then
        
        local metalSp1 = CCSprite:createWithSpriteFrameName("baseSkin128_cup1.png")
        metalSp1:setAnchorPoint(ccp(0.5,0.5))
        metalSp1:setPosition(posX - 1, posY + 170)
        baseSp:addChild(metalSp1)

        local metalSp2 = CCSprite:createWithSpriteFrameName("baseSkin128_light1.png")
        metalSp2:setAnchorPoint(ccp(0.5,0.5))
        metalSp2:setPosition(metalSp1:getPositionX(), metalSp1:getPositionY()-2)
        metalSp2:setScale(2)
        baseSp:addChild(metalSp2)
        G_setBlendFunc(metalSp2, GL_SRC_ALPHA, GL_ONE)

        local repeatForever1=G_getImageSequenceAnimate("baseSkin128_cup", 1, 15, 1 / 10, true)
        local repeatForever2 = G_getImageSequenceAnimate("baseSkin128_light", 1, 15, 1 / 10, true)

        local aGuangSp = CCSprite:createWithSpriteFrameName("baseSkin128_guangA.png")
        aGuangSp:setAnchorPoint(ccp(0.5, 0.5))
        aGuangSp:setPosition(posX + 13, posY + 36)
        baseSp:addChild(aGuangSp)

        local aFade1 = CCFadeTo:create(0.5, 51)
        local aFade2 = CCFadeTo:create(0.5, 255)
        local aSeq = G_getActionSequence({aFade1, aFade2})
        local aForever = CCRepeatForever:create(aSeq)

        local bGuangSp = CCSprite:createWithSpriteFrameName("baseSkin128_guangB.png")
        bGuangSp:setAnchorPoint(ccp(0.5, 0.5))
        bGuangSp:setPosition(aGuangSp:getPositionX(), aGuangSp:getPositionY())
        bGuangSp:setOpacity(51)
        baseSp:addChild(bGuangSp)

        local bFade1 = CCFadeTo:create(0.5, 255)
        local bFade2 = CCFadeTo:create(0.5, 51)
        local bSeq = G_getActionSequence({bFade1, bFade2})
        local bForever = CCRepeatForever:create(bSeq)

        aGuangSp:runAction(aForever)
        bGuangSp:runAction(bForever)

        metalSp1:runAction(repeatForever1)
        metalSp2:runAction(repeatForever2)
    end
end


function G_addMainBuildAnimateForSkin16(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin11.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if baseSp ~= nil then
        
        local metalSp1 = CCSprite:createWithSpriteFrameName("T1_7.png")
        metalSp1:setScale(1/0.35)
        local pzArr1=CCArray:create()
        for kk=0,7 do
            local nameStr="T1_"..kk..".png"
            local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr1:addObject(frame1)
        end

        local animation1=CCAnimation:createWithSpriteFrames(pzArr1)
        animation1:setDelayPerUnit(1/8)
        local animate1=CCAnimate:create(animation1)
        metalSp1:setAnchorPoint(ccp(0.5,0.5))
        metalSp1:setPosition(ccp(posX,posY))
        baseSp:addChild(metalSp1)
        local repeatForever1=CCRepeatForever:create(animate1)
        metalSp1:runAction(repeatForever1)
        G_setBlendFunc(metalSp1, GL_SRC_ALPHA, GL_ONE)
    end
end

function G_addMainBuildAnimateForSkin17(baseSp,posX,posY)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin12.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if baseSp ~= nil then
        G_setBlendFunc(baseSp, GL_SRC_ALPHA, GL_ONE)
        local posCfg = {
            ccp(posX - 38, posY + 68),
            ccp(posX + 57, posY + 50),
            ccp(posX - 1, posY + 92),
            ccp(posX - 55, posY + 50),
            ccp(posX + 66, posY + 56),
            ccp(posX + 23.5, posY + 101.5),
            ccp(posX - 31, posY + 65)
        }
        local timeCfg = {0, 0.4, 0.47, 0.54, 0.27, 0.27, 0.2}
        local lihuaCfg = {"zise","lvse","chengse","lvse","chengse","zise","chengse"}
        local scaleTb = {0.87, 1.17, 1.17, 1, 1, 1.1, 1.07}
        local lihuaIndex = 1
        local function playLiHua()
            local lihuaType = lihuaCfg[lihuaIndex]
            local lihuaSp = CCSprite:createWithSpriteFrameName(lihuaType.."1.png")
            lihuaSp:setAnchorPoint(ccp(0.5,0.5))
            lihuaSp:setPosition(posCfg[lihuaIndex])
            lihuaSp:setScale(scaleTb[lihuaIndex])
            G_setBlendFunc(lihuaSp, GL_SRC_ALPHA, GL_ONE)

            local animArr=CCArray:create()
            local spNum = 18
            if lihuaType == "zise" then
                spNum = 18
            elseif lihuaType == "lvse" then
                spNum = 15
            elseif lihuaType == "chengse" then
                spNum = 15
            end
            for kk=1, spNum do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lihuaType..kk..".png")
                if frame then
                    animArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(animArr)
            animation:setDelayPerUnit(0.067)
            local function removeFun( ... )
                if lihuaSp and lihuaSp:getParent() then
                    lihuaSp:stopAllActions()
                    lihuaSp:removeFromParentAndCleanup(true)
                    lihuaSp = nil
                end
            end
            lihuaSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCCallFuncN:create(removeFun)))
            baseSp:addChild(lihuaSp)

            -- 上升的线
            local shangshengSp = CCSprite:createWithSpriteFrameName("shangsheng1.png")
            shangshengSp:setAnchorPoint(ccp(0.5,0.5))
            shangshengSp:setPosition(posCfg[lihuaIndex])
            shangshengSp:setScale(scaleTb[lihuaIndex])
            local animArr1=CCArray:create()
            for ii=1, 17 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("shangsheng"..ii..".png")
                if frame then
                    animArr1:addObject(frame)
                end
            end
            local animation1=CCAnimation:createWithSpriteFrames(animArr1)
            animation1:setDelayPerUnit(0.067)
            local function removeFun1( ... )
                if shangshengSp and shangshengSp:getParent() then
                    shangshengSp:stopAllActions()
                    shangshengSp:removeFromParentAndCleanup(true)
                    shangshengSp = nil
                end
            end
            shangshengSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation1),CCCallFuncN:create(removeFun1)))
            baseSp:addChild(shangshengSp)

            if lihuaIndex == SizeOfTable(lihuaCfg) then
                lihuaIndex = 1
            else
                lihuaIndex = lihuaIndex + 1
            end 
        end
        local lihuaArr = CCArray:create()
        for i=1,SizeOfTable(lihuaCfg) do
            if i > 1 then
                lihuaArr:addObject(CCDelayTime:create(timeCfg[i]))
            end
            lihuaArr:addObject(CCCallFuncN:create(playLiHua))
        end
        lihuaArr:addObject(CCDelayTime:create(3)) --每一波礼花间隔时间约为6秒
        baseSp:runAction(CCRepeatForever:create(CCSequence:create(lihuaArr)))

    end
end

function G_addMainBuildAnimateForSkin18(parent,effPosX,effPosY,needBasePic,scaleValue)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnimForSkin13.plist")

    local baseSp
    if parent then
        baseSp = G_addScale9Sp(parent, ccp(effPosX, effPosY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(10, 10), {anchorCcp=ccp(0.5, 0.5), opacity=0, scale=scaleValue or 1} )
    end
    if scaleValue and baseSp then
        baseSp:setScale(scaleValue)
    end

    local posX,posY = G_getW(baseSp)/2, G_getH(baseSp)/2

    if baseSp ~= nil then

        if needBasePic == true then
            local basePicSp = CCSprite:createWithSpriteFrameName("mainBuild_forSkin_7.png")
            basePicSp:setPosition(posX, posY)
            baseSp:addChild(basePicSp)
        end

        local frameTime = 0.07

        local function addDengLongLight(parent, x, y, tmpScale)
            local denglongLightSp = CCSprite:createWithSpriteFrameName("bs_31_deng_light.png")
            denglongLightSp:setPosition(x, y)
            denglongLightSp:setOpacity(155)
            denglongLightSp:setScale(tmpScale or 1)
            parent:addChild(denglongLightSp, 1)
            G_setBlendFunc(denglongLightSp, GL_SRC_ALPHA, GL_ONE)

            local denglongFade1 = CCFadeTo:create(1.1 + math.random(1, 10)*0.01, 255)
            local denglongFade2 = CCFadeTo:create(1.1, 155)
            local denglongSeq = G_getActionSequence({denglongFade1, denglongFade2})
            local repeatForever = CCRepeatForever:create(denglongSeq)
            denglongLightSp:runAction(repeatForever)
        end

        addDengLongLight(baseSp, posX + 125, posY - 17)

        local menSp = CCSprite:createWithSpriteFrameName("bs_31_men_1.png")
        menSp:setAnchorPoint(ccp(0, 1))
        menSp:setPosition(posX - 50, posY + 8)
        menSp:setScale(2)
        baseSp:addChild(menSp, 1)
        G_setBlendFunc(menSp, GL_SRC_ALPHA, GL_ONE)

        local menAction = G_getImageSequenceAnimate("bs_31_men_", 1, 10, 0.2, true)
        menSp:runAction(menAction)

        local buildSp = CCSprite:createWithSpriteFrameName("bs_31_build.png")
        buildSp:setAnchorPoint(ccp(0.5, 0))
        buildSp:setPosition(posX, posY - buildSp:getContentSize().height / 2)
        baseSp:addChild(buildSp, 1)

        local buildDengLongPos = { {76, 227}, {105, 207}, {126, 197}, {148, 187}, {175, 180}, {198, 184}, {253, 166}, {269, 159}, {278, 150}, {309, 151}, {352, 171}, }
        for k, v in pairs(buildDengLongPos) do
            addDengLongLight(buildSp, v[1], v[2], 0.3)
        end

        local boomSp = CCSprite:createWithSpriteFrameName("bs_31_boom_1.png")
        boomSp:setPosition(buildSp:getContentSize().width / 2, buildSp:getContentSize().height / 2)
        boomSp:setScale(2)
        boomSp:setOpacity(0)
        buildSp:addChild(boomSp, 20)
        G_setBlendFunc(boomSp, GL_SRC_ALPHA, GL_ONE)

        local buildTreeSp = CCSprite:createWithSpriteFrameName("bs_31_build_tree.png")
        buildTreeSp:setPosition(posX, posY)
        baseSp:addChild(buildTreeSp, 10)

        for k = 1, 3 do
            local treeLightSp = CCSprite:createWithSpriteFrameName("bs_31_tree_1.png")
            if k == 1 then
                treeLightSp:setPosition(buildTreeSp:getPositionX() -124, buildTreeSp:getPositionY() - 85)
            elseif k == 2 then
                treeLightSp:setPosition(buildTreeSp:getPositionX() - 90, buildTreeSp:getPositionY() - 100)
            elseif k == 3 then
                treeLightSp:setPosition(buildTreeSp:getPositionX() - 56, buildTreeSp:getPositionY() - 117)
            end
            baseSp:addChild(treeLightSp, 11)
            G_setBlendFunc(treeLightSp, GL_SRC_ALPHA, GL_ONE)

            local treeLightAction = G_getImageSequenceAnimate("bs_31_tree_", 1, 10, frameTime + math.random(1, 10)*0.001, true)
            treeLightSp:runAction(treeLightAction)
        end

        local buildTaSp = CCSprite:createWithSpriteFrameName("bs_31_ta_1.png")
        buildTaSp:setPosition(buildSp:getContentSize().width / 2, buildSp:getContentSize().height / 2 + 62)
        buildSp:addChild(buildTaSp, 4)

        local buildRightSp = CCSprite:createWithSpriteFrameName("bs_31_right_1.png")
        buildRightSp:setPosition(buildTaSp:getPositionX(), buildTaSp:getPositionY())
        buildSp:addChild(buildRightSp,2)

        local niuSp = CCSprite:createWithSpriteFrameName("bs_31_niu_1.png")
        niuSp:setPosition(buildTaSp:getPositionX(), buildTaSp:getPositionY() + 10)
        buildSp:addChild(niuSp, 3)

        local niuLightSp = CCSprite:createWithSpriteFrameName("bs_31_ta_light_1.png")
        niuLightSp:setAnchorPoint(ccp(0, 0))
        niuLightSp:setPosition(niuSp:getPositionX() - 130, niuSp:getPositionY() - 100)
        niuLightSp:setOpacity(0)
        niuLightSp:setScale(2)
        buildSp:addChild(niuLightSp, 4)
        G_setBlendFunc(niuLightSp, GL_SRC_ALPHA, GL_ONE)

        local yanwuSp = CCSprite:createWithSpriteFrameName("bs_31_yanwu_1.png")
        yanwuSp:setPosition(niuSp:getPositionX(), niuSp:getPositionY())
        yanwuSp:setScale(2)
        yanwuSp:setOpacity(0)
        buildSp:addChild(yanwuSp,2)
        G_setBlendFunc(yanwuSp, GL_SRC_ALPHA, GL_ONE)

        local buildLeftSp = CCSprite:createWithSpriteFrameName("bs_31_left_1.png")
        buildLeftSp:setPosition(buildTaSp:getPositionX(), buildTaSp:getPositionY())
        buildSp:addChild(buildLeftSp,5)

        local yanhuaPos = { {-150, 65}, {-50, 100}, {150, 100}, {50, 125} }
        for k = 1, 4 do
            local yanhuaSp = CCSprite:createWithSpriteFrameName("bs_31_yan"..((k - 1) % 3 + 1).."_1.png")
            yanhuaSp:setPosition(buildSp:getPositionX() + yanhuaPos[k][1], buildSp:getPositionY() + buildSp:getContentSize().height / 2 + 65 + yanhuaPos[k][2])
            yanhuaSp:setOpacity(0)
            baseSp:addChild(yanhuaSp, 30)
            G_setBlendFunc(yanhuaSp, GL_SRC_ALPHA, GL_ONE)

            local yanhuaDelay = CCDelayTime:create(1 * k)
            local yanhuaFadeIn = CCFadeIn:create(0.01)
            local yanhuaAction = G_getImageSequenceAnimate("bs_31_yan"..((k - 1) % 3 + 1).."_", 1, 12, frameTime)
            local yanhuaFadeOut = CCFadeOut:create(0.01)
            local yanhuaSeq = G_getActionSequence({yanhuaDelay, yanhuaFadeIn, yanhuaAction, yanhuaFadeOut})
            local yanhuaRepeatForever = CCRepeatForever:create(yanhuaSeq)
            yanhuaSp:runAction(yanhuaRepeatForever)
        end

        local stopFrameNum = 116

        local function startAction()

            local boomFadeIn = CCFadeIn:create(0.01) 
            local boomAction1 = G_getImageSequenceAnimate("bs_31_boom_", 1, 5, frameTime)
            local boomAction2 = G_getImageSequenceAnimate("bs_31_boom_", 6, 14, frameTime * 1.9)
            local boomFadeOut = CCFadeOut:create(0.01)
            boomSp:runAction(G_getActionSequence({boomFadeIn, boomAction1, boomAction2, boomFadeOut}))

            local niuLightFadeIn = CCFadeIn:create(0.01)
            local niuLightAction = G_getImageSequenceAnimate("bs_31_ta_light_", 1, 18, 0.045)
            local niuLightFadeOut = CCFadeOut:create(0.01)
            niuLightSp:runAction(G_getActionSequence({niuLightFadeIn, niuLightAction, niuLightFadeOut}))

            local yanwuDelay = CCDelayTime:create(0.01)
            local yanwuFadeIn = CCFadeIn:create(0.01)
            local yanwuAction = G_getImageSequenceAnimate("bs_31_yanwu_", 1, 20, frameTime)
            yanwuSp:runAction(G_getActionSequence({yanwuDelay, yanwuFadeIn, yanwuAction}))

            local taAction = G_getImageSequenceAnimate("bs_31_ta_", 1, 9, frameTime, nil, stopFrameNum, 5)
            buildTaSp:runAction(taAction)

            local leftAction = G_getImageSequenceAnimate("bs_31_left_", 1, 9, frameTime, nil, stopFrameNum, 5)
            buildLeftSp:runAction(leftAction)

            local rightAction = G_getImageSequenceAnimate("bs_31_right_", 1, 9, frameTime, nil, stopFrameNum, 5)
            buildRightSp:runAction(rightAction)

            local niuAction = G_getImageSequenceAnimate("bs_31_niu_", 1, 122, frameTime)
            niuSp:runAction(niuAction)
        end

        local buildDelay1 = CCDelayTime:create(1)
        local buildDelay2 = CCDelayTime:create(10)
        local function endFunc1()
            startAction()
        end
        local func1 = CCCallFunc:create(endFunc1)
        local scale1 = CCScaleTo:create(0.18, 1, 1.18)
        local scale2 = CCScaleTo:create(0.14, 1, 1)
        local scale3 = CCScaleTo:create(0.1, 1, 1.09)
        local scale4 = CCScaleTo:create(0.06, 1, 1)
        local seq1 = G_getActionSequence({buildDelay1, func1, scale1, scale2, scale3, scale4, buildDelay2})
        buildSp:runAction(CCRepeatForever:create(seq1))

    end
end

function G_addMainBuildAnimateForSkin19(baseSp,posX,posY,needBasePic)
    if baseSp ~= nil then

        
        local basePicSp = CCSprite:createWithSpriteFrameName("bs_32_shadow.png")
        basePicSp:setPosition(posX+5, posY+25)
        baseSp:addChild(basePicSp)

        local buildSp = CCSprite:createWithSpriteFrameName("bs_32_building.png")
        buildSp:setAnchorPoint(ccp(0.5, 0))
        buildSp:setPosition(posX, posY)
        baseSp:addChild(buildSp, 2)

        local rainBowSp = CCSprite:createWithSpriteFrameName("bs_32_rainBow_19.png")
        rainBowSp:setAnchorPoint(ccp(0, 1))
        rainBowSp:setPosition(posX - 70, posY + 40)
        rainBowSp:setScale(1)
        baseSp:addChild(rainBowSp, 2)

        local bRainBowSp = CCSprite:createWithSpriteFrameName("bs_32_bRainBow_19.png")
        bRainBowSp:setAnchorPoint(ccp(0, 1))
        bRainBowSp:setPosition(posX - 110, posY + 140)
        bRainBowSp:setScale(1.3)
        baseSp:addChild(bRainBowSp, 1)


        G_addOneEff(bRainBowSp, ccp(80,80), 20, "bs_32_liuguang_", {startIdx=0,scale=1,delay=0.07,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}}) --彩虹流光

        G_addOneEff(buildSp, ccp(57,50), 10, "bs_32_liushui_", {startIdx=0,scale=1,delay=0.07,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}}) --流水

        G_addOneEff(baseSp, ccp(posX+8,posY+123), 20, "bs_32_skeleton-animation_", {startIdx=0,scale=1,delay=0.07,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE}}) --旗帜

        local hongqqSp = {} --红气球2个
        local hongqqPos = {{posX+45,posY+50},{posX-40,posY+50}}

        local huangqqSp = {} --黄气球2个
        local huangqqPos = {{posX+35,posY+40},{posX-20,posY+50}}

        local ziqqSp = {} --紫气球2个
        local ziqqPos = {{posX+30,posY+60},{posX-55,posY}}

        local qqDelay = {0,0.1,0.2,0.2,0.3,0.4}
        for i = 1,2,1 do
            hongqqSp[i] = CCSprite:createWithSpriteFrameName("bs_32_hongqq_0.png") 
            hongqqSp[i]:setPosition(hongqqPos[i][1],hongqqPos[i][2])
            baseSp:addChild(hongqqSp[i])

            local buildDelay1 = CCDelayTime:create(qqDelay[0+i])
            local qqPosition = posY+80
            local moveUp=CCMoveBy:create(2,ccp(0,50))
            local moveBack=CCMoveTo:create(0,CCPointMake(hongqqPos[i][1],hongqqPos[i][2]))
            --local seq=CCSequence:createWithTwoActions(moveUp,moveBack)
            local seq = G_getActionSequence({buildDelay1,moveUp,moveBack})
            hongqqSp[i]:runAction(CCRepeatForever:create(seq))

            local buildDelay = CCDelayTime:create(1.5)
            local fadeOut=CCFadeOut:create(0.5)
            local fadeIn=CCFadeIn:create(0)
            local seq1 = G_getActionSequence({buildDelay1,buildDelay,fadeOut,fadeIn})
            hongqqSp[i]:runAction(CCRepeatForever:create(seq1))

            --------------------------------------------------------------------
            huangqqSp[i] = CCSprite:createWithSpriteFrameName("bs_32_huangqq_0.png") 
            huangqqSp[i]:setPosition(huangqqPos[i][1],huangqqPos[i][2])
            baseSp:addChild(huangqqSp[i])

            local buildDelay2 = CCDelayTime:create(qqDelay[2+i])
            local qqPosition = posY+80
            local moveUp=CCMoveBy:create(2,ccp(0,50))
            local moveBack=CCMoveTo:create(0,CCPointMake(huangqqPos[i][1],huangqqPos[i][2]))
            --local seq=CCSequence:createWithTwoActions(moveUp,moveBack)
            local seq = G_getActionSequence({buildDelay2,moveUp,moveBack})
            huangqqSp[i]:runAction(CCRepeatForever:create(seq))

            local fadeOut=CCFadeOut:create(0.5)
            local fadeIn=CCFadeIn:create(0)
            local seq1 = G_getActionSequence({buildDelay2,buildDelay,fadeOut,fadeIn})
            huangqqSp[i]:runAction(CCRepeatForever:create(seq1))

            --------------------------------------------------------------------
            ziqqSp[i] = CCSprite:createWithSpriteFrameName("bs_32_ziqq_0.png") 
            ziqqSp[i]:setPosition(ziqqPos[i][1],ziqqPos[i][2])
            baseSp:addChild(ziqqSp[i])

            local buildDelay3 = CCDelayTime:create(qqDelay[4+i])
            local qqPosition = posY+80
            local moveUp=CCMoveBy:create(2,ccp(0,70))
            local moveBack=CCMoveTo:create(0,CCPointMake(ziqqPos[i][1],ziqqPos[i][2]))
            --local seq=CCSequence:createWithTwoActions(moveUp,moveBack)
            local seq = G_getActionSequence({buildDelay3,moveUp,moveBack})
            ziqqSp[i]:runAction(CCRepeatForever:create(seq))

            local fadeOut=CCFadeOut:create(0.5)
            local fadeIn=CCFadeIn:create(0)
            local seq1 = G_getActionSequence({buildDelay3,buildDelay,fadeOut,fadeIn})
            ziqqSp[i]:runAction(CCRepeatForever:create(seq1))
        end
        
    end
end

function G_addEffectForBoatSkinS193(parent,posX,posY,posCfg,scaleCfg,timeCfg,lihuaCfg)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldCupLiHua.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local lihuaIndex = 1
    local function playLiHua()
        local lihuaType = lihuaCfg[lihuaIndex]
        local pos = posCfg[lihuaIndex]
        G_addOneEff(parent, ccp(posX+pos.x,posY-pos.y) , 19, "worldCup_lihua_"..lihuaType,{delay=0.066,isblend=false,scale=scaleCfg[lihuaIndex],isOne=true})
        if lihuaIndex == SizeOfTable(lihuaCfg) then
            lihuaIndex = 1
        else
            lihuaIndex = lihuaIndex + 1
        end 
    end
    local lihuaArr = CCArray:create()
    for i=1,SizeOfTable(lihuaCfg) do
        local time
        if i == 1 then
            time = timeCfg[i]
        else
            time = timeCfg[i]-timeCfg[i-1]
        end
        lihuaArr:addObject(CCDelayTime:create(time/30))
        lihuaArr:addObject(CCCallFuncN:create(playLiHua))
    end
    lihuaArr:addObject(CCDelayTime:create(2))
    parent:runAction(CCRepeatForever:create(CCSequence:create(lihuaArr)))
end

function G_addMainBuildAnimateForSkin20(baseSp,posX,posY,needBasePic)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin16.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin16.pvr.ccz")

        G_addOneEff(baseSp, ccp(posX,posY), 24, "bs_33_dragon_", {startIdx=0,scale=1,delay=0.07,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE}}) --旗帜
        
    end
end

function G_addMainBuildAnimateForSkin21(parent,effPosX,effPosY,needBasePic,scaleValue)

    local baseSp
    if parent then
        baseSp = G_addScale9Sp(parent, ccp(effPosX, effPosY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(10, 10), {anchorCcp=ccp(0.5, 0.5), opacity=0, scale=scaleValue or 1} )
    end
    if scaleValue and baseSp then
        baseSp:setScale(scaleValue)
    end

    local posX,posY = G_getW(baseSp)/2, G_getH(baseSp)/2

    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin15_1.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin15_1.pvr.ccz")
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin15_2.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin15_2.pvr.ccz")


        local baseDragon = CCSprite:createWithSpriteFrameName("bs_34_hx_0.png")
        baseDragon:setAnchorPoint(ccp(0.5,0.5))
        baseDragon:setPosition(posX, posY)
        --baseDragon:setScale(scale)
        baseSp:addChild(baseDragon)
        local fun1Time = 1/8 +0.05
        local fun2Time = fun1Time
        local fun3Time = 1/15 +0.05
        local fun4Time = 1/30
        local fun5Time = fun4Time
        local fun6Time = 1/15 +0.05
        local fun7Time = fun6Time
        local fun1 = G_getImageSequenceAnimate("bs_34_hx_",0,9,fun1Time)
        local fun2 = fun1:reverse()
        local fun3 = G_getImageSequenceAnimate("bs_34_zk_",0,9,fun3Time)
        local fun4 = G_getImageSequenceAnimate("bs_34_zk_",0,19,fun4Time)
        local fun5 = fun4:reverse()
        local fun6 = G_getImageSequenceAnimate("bs_34_zk_",10,19,fun6Time)
        local fun7 = fun6:reverse()

        local seq1 = G_getActionSequence({fun1,fun2,fun1,fun3,fun6,fun7,fun6,fun5,fun1,fun2})
        baseDragon:runAction(CCRepeatForever:create(seq1))

        local glowDelayTime = 10*fun1Time + 10*fun2Time + 10*fun1Time + 10*fun3Time + 10*fun6Time + 10*fun7Time + 10*fun6Time + 9*fun5Time
        local glowDelayTime2 = 11*fun5Time + 10*fun1Time + 10*fun2Time - 40/30
        --glow1,glow2在fun5第9帧时开始
        posY = posY - 60
        --glow1 128*128 时间（0～12/30～40/30）缩放(0~[0~270]~[360~400]~500) 透明度【0——100——0】3.75+8/3 时开始 持续4/3 
        local glow1 = CCSprite:createWithSpriteFrameName("bs_34_glow1.png")
        glow1:setAnchorPoint(ccp(0.5,0.5))
        glow1:setPosition(posX, posY)
        baseSp:addChild(glow1)
        G_setBlendFunc(glow1, GL_SRC_ALPHA, GL_ONE)
        
        local g1fun1 = CCFadeTo:create(0,0)
        local g1fun2 = CCScaleTo:create(0,128/128)
        local g1fun3 = CCDelayTime:create(glowDelayTime)
        local g1fadein = CCFadeTo:create(12/30,200)
        local g1scale1 = CCScaleTo:create(12/30,360/128)
        local g1fun4 = CCSpawn:createWithTwoActions(g1fadein,g1scale1)
        local g1fadeout = CCFadeTo:create(28/30,0)
        local g1scale2 = CCScaleTo:create(28/30,500/128)
        local g1fun5 = CCSpawn:createWithTwoActions(g1fadeout,g1scale2)
        local g1fun6 = CCDelayTime:create(glowDelayTime2)
        local seq2 = G_getActionSequence({g1fun1,g1fun2,g1fun3,g1fun4,g1fun5,g1fun6})
        glow1:runAction(CCRepeatForever:create(seq2))

        --glow2 512*512 时间（2/30～12/30～42/30）缩放【0，0——100,100——150,150】透明度【0——100——0】
        local glow2 = CCSprite:createWithSpriteFrameName("bs_34_glow2.png")
        glow2:setAnchorPoint(ccp(0.5,0.5))
        glow2:setPosition(posX, posY)
        baseSp:addChild(glow2)
        G_setBlendFunc(glow2, GL_SRC_ALPHA, GL_ONE)

        local g2fun1 = CCFadeTo:create(0,0)
        local g2fun2 = CCScaleTo:create(0,128/512)
        local g2fun3 = CCDelayTime:create(glowDelayTime)
        local g2fadein = CCFadeTo:create(12/30,200)
        local g2scale1 = CCScaleTo:create(12/30,360/512)
        local g2fun4 = CCSpawn:createWithTwoActions(g2fadein,g2scale1)
        local g2fadeout = CCFadeTo:create(28/30,0)
        local g2scale2 = CCScaleTo:create(28/30,500/512)
        local g2fun5 = CCSpawn:createWithTwoActions(g2fadeout,g2scale2)
        local g2fun6 = CCDelayTime:create(glowDelayTime2)
        local seq3 = G_getActionSequence({g2fun1,g2fun2,g2fun3,g2fun4,g2fun5,g2fun6})
        glow2:runAction(CCRepeatForever:create(seq3))
        
    end
end

function G_addMainBuildAnimateForSkin22(baseSp,posX,posY,needBasePic)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin17_1.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin17_1.pvr.ccz")


        local baseDragon = CCSprite:createWithSpriteFrameName("bs_35_zy_0.png")
        baseDragon:setAnchorPoint(ccp(0.5,0.5))
        baseDragon:setPosition(posX, posY)
        baseSp:addChild(baseDragon)

        G_addOneEff(baseDragon, ccp(baseSp:getContentSize().width/2,baseSp:getContentSize().height-90), 20, "bs_35_ch_", {startIdx=0,scale=1,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})

        G_addOneEff(baseDragon, ccp(baseSp:getContentSize().width/2,baseSp:getContentSize().height -90), 8, "bs_35_zy_", {startIdx=1,scale=1,delay=0.12,isblend=false})
        
    end
end

function G_addMainBuildAnimateForSkin23(baseSp,posX,posY,scale)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin18.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin18.pvr.ccz")


        local baseDragon = CCSprite:createWithSpriteFrameName("bs_36_build.png")
        baseDragon:setAnchorPoint(ccp(0.5,0.5))
        baseDragon:setPosition(posX, posY)
        baseDragon:setScale(scale)
        baseSp:addChild(baseDragon)

        local qqSpLeft = CCSprite:createWithSpriteFrameName("bs_36_qq2.png")
        qqSpLeft:setAnchorPoint(ccp(0.5,0))
        qqSpLeft:setPosition(70, 130)
        baseDragon:addChild(qqSpLeft)

        local qqSpright = CCSprite:createWithSpriteFrameName("bs_36_qq1.png")
        qqSpright:setAnchorPoint(ccp(0.5,0))
        qqSpright:setPosition(380,120)
        baseDragon:addChild(qqSpright)

        local rotateBy1 = CCRotateTo:create(1,-9)
        local rotateBy2 = CCRotateTo:create(1,0)
		local rotateBy3 = CCRotateTo:create(1,9)
		local rotateBy4 = CCRotateTo:create(1,0)
        local rotateBy5 = CCRotateTo:create(1,-15)
        local rotateBy6 = CCRotateTo:create(1,0)
		local rotateBy7 = CCRotateTo:create(1,15)
		local rotateBy8 = CCRotateTo:create(1,0)
		local acArr=CCArray:create()
		acArr:addObject(rotateBy1)
	    acArr:addObject(rotateBy2)
	    acArr:addObject(rotateBy3)
        acArr:addObject(rotateBy4)
        acArr:addObject(rotateBy5)
        acArr:addObject(rotateBy6)
        acArr:addObject(rotateBy7)
        acArr:addObject(rotateBy8)
	    local seq=CCSequence:create(acArr)
		qqSpLeft:runAction(CCRepeatForever:create(seq))

        local rightarr = CCArray:create()
        rightarr:addObject(rotateBy3)
	    rightarr:addObject(rotateBy4)
	    rightarr:addObject(rotateBy1)
        rightarr:addObject(rotateBy2)
        rightarr:addObject(rotateBy7)
        rightarr:addObject(rotateBy8)
        rightarr:addObject(rotateBy5)
        rightarr:addObject(rotateBy6)
	    local seqright=CCSequence:create(rightarr)
		qqSpright:runAction(CCRepeatForever:create(seqright))

        local xzmmsp = CCSprite:createWithSpriteFrameName("bs_36_mmzc_1.png")
        xzmmsp:setAnchorPoint(ccp(0.5,0.5))
        xzmmsp:setPosition(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height -190)
        baseDragon:addChild(xzmmsp)

        --花瓣特效
        G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 - 5,baseDragon:getContentSize().height -190), 15, "bs_36_hb_", {startIdx=1,scale=2,delay=0.06,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})

        local function upeff()
            --鼓风机
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height-190), 18, "bs_36_gf_", {startIdx=1,isOne = true,scale=1,delay=0.06,isblend=false})
            --旋转木马正常
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height -170), 8, "bs_36_mmzc_", {startIdx=1,isOne = true,scale=1,delay=0.125,isblend=false})
            --气球跳动  
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height -170), 17, "bs_36_qqtd_", {startIdx=1,isOne = true,scale=1,delay=0.06,isblend=false})
            --气球跳动光
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height -170), 17, "bs_36_qqtdg_", {startIdx=1,isOne = true,scale=1,delay=0.06,isblend=false})
        end
        local function qqupeff()
            --气球上升
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height-170), 10, "bs_36_qqup_", {startIdx=1,isOne = true,scale=1,delay=0.06,isblend=false})
             --气球上升带光
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height-170), 28, "bs_36_qqbz_", {startIdx=1,isOne = true,scale=2,delay=0.06,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
        local function downeff()
             --旋转下落烟雾
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height -185), 13, "bs_36_mmxl_", {startIdx=1,isOne = true,scale=1,delay=0.06,isblend=false})
        end
        local callFunc1 = CCCallFunc:create(upeff)
        local callFunc2 = CCCallFunc:create(qqupeff)
        local callFunc3 = CCCallFunc:create(downeff)
        xzmmsp:runAction(CCRepeatForever:create(G_getActionSequence({CCMoveTo:create(1.06, ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height -170)),callFunc1,CCDelayTime:create(1.12),callFunc2,CCDelayTime:create(2.78),CCMoveTo:create(0.12, ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height -190)),callFunc3,CCDelayTime:create(1)})))
         --旋转循环烟雾
        G_addOneEff(xzmmsp, ccp(xzmmsp:getContentSize().width/2,190), 15, "bs_36_mmyw_", {startIdx=1,scale=1,delay=0.06,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})

        local sprtree = CCSprite:createWithSpriteFrameName("bs_36_tree.png")
        sprtree:setAnchorPoint(ccp(0.5,0.5))
        sprtree:setPosition(225,180)
        baseDragon:addChild(sprtree)
    end
end

function G_addMainBuildAnimateForSkin24(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin19.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin19.pvr.ccz")   

        if isMainBuild ~= nil and isMainBuild == true then
            G_addOneEff(baseSp, ccp(posX, posY), 15, "bs_37_build_", {startIdx=1,scale=scale,delay=0.1,isblend=false})
        else
            G_addOneEff(baseSp, ccp(baseSp:getContentSize().width/2+10 ,baseSp:getContentSize().height- 60), 15, "bs_37_build_", {startIdx=1,scale=scale,delay=0.1,isblend=false})
        end
    end
end

function G_addMainBuildAnimateForSkin25(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin20_1.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin20_1.pvr.ccz")   
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin20_2.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin20_2.pvr.ccz")   
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin20_3.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin20_3.pvr.ccz")   

        local repeatTime = 3 -- 待机动画重复次数
        local delayTime = repeatTime*2
        local partBTime = 3 -- partB悬浮重复次数
        local partBDelayTime = (19+partBTime*15)*0.1

        local basePic = CCSprite:createWithSpriteFrameName("mainBuild_forSkin_11.png")
        basePic:setAnchorPoint(ccp(0.5,0.5))
        basePic:setPosition(posX, posY)
        basePic:setScale(scale)
        if isMainBuild == true then
            basePic:setOpacity(0)
        end
        baseSp:addChild(basePic)

        local rCrystal = CCSprite:createWithSpriteFrameName("bs_38_rCrystal.png")
        rCrystal:setAnchorPoint(ccp(0.5,0.5))
        rCrystal:setPosition(G_getW(basePic)/2-21, 175)
        basePic:addChild(rCrystal)
        local moveUp2 = CCMoveBy:create(1, ccp(0,10))
        local moveDown2 = CCMoveBy:create(1, ccp(0,-10))
        local acArrrCrys=CCArray:create()
        acArrrCrys:addObject(moveUp2)
        acArrrCrys:addObject(moveDown2)
        local seqrCrys=CCSequence:create(acArrrCrys)
        rCrystal:runAction(CCRepeatForever:create(seqrCrys))

        local lCrystal = CCSprite:createWithSpriteFrameName("bs_38_lCrystal.png")
        lCrystal:setAnchorPoint(ccp(0.5,0.5))
        lCrystal:setPosition(G_getW(basePic)/2, 190)
        basePic:addChild(lCrystal)
        local moveUp1 = CCMoveBy:create(1, ccp(0,10))
        local moveDown1 = CCMoveBy:create(1, ccp(0,-10))
        local acArrlCrys=CCArray:create()
        acArrlCrys:addObject(moveUp1)
        acArrlCrys:addObject(moveDown1)
        local seqlCrys=CCSequence:create(acArrlCrys)
        lCrystal:runAction(CCRepeatForever:create(seqlCrys))

        G_addOneEff(basePic, getCenterPoint(basePic), 19, "bs_38_baseGlow", {startIdx=0,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        G_addOneEff(basePic, ccp(G_getW(basePic)/2-12, 143), 9, "bs_38_crysGlow", {startIdx=0,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        G_addOneEff(basePic, ccp(G_getW(basePic)/2+68, 175), 9, "bs_38_crysGlow", {startIdx=0,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})

        local baseIdolPic0 = CCSprite:createWithSpriteFrameName("bs_38_bodyAnim0.png")
        baseIdolPic0:setAnchorPoint(ccp(0.5,0.5))
        baseIdolPic0:setPosition(getCenterPoint(basePic))
        basePic:addChild(baseIdolPic0)
        baseIdolPic0:setOpacity(0)

        local baseIdolGlow = CCSprite:createWithSpriteFrameName("bs_38_baseGlowA.png")
        baseIdolGlow:setAnchorPoint(ccp(0.5,0.5))
        baseIdolGlow:setPosition(G_getW(basePic)/2, G_getH(basePic)/2-100)
        basePic:addChild(baseIdolGlow)
        baseIdolGlow:setOpacity(0)
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        baseIdolGlow:setBlendFunc(blendFunc)
        local fadeIn = CCFadeTo:create(1,255)
        local fadeOut = CCFadeTo:create(1,255*0.2)
        local acArrShow2=CCArray:create()
        acArrShow2:addObject(fadeIn)
        acArrShow2:addObject(fadeOut)
        local seqShow2=CCSequence:create(acArrShow2)
        baseIdolGlow:runAction(CCRepeatForever:create(seqShow2))

        local function showPartA()
            baseIdolPic0:setOpacity(255)
            baseIdolGlow:setOpacity(255*0.2)
            baseIdolGlow:setPosition(G_getW(basePic)/2, G_getH(basePic)/2-100)
        end

        local function showPartB()
            baseIdolGlow:setPosition(G_getW(basePic)/2, G_getH(basePic)/2)
        end

        local function closePartA()
            baseIdolPic0:setOpacity(0)
        end

        local function actionPartA()
            showPartA()

            local moveUp = CCMoveBy:create(1, ccp(0,10))
            local moveDown = CCMoveBy:create(1, ccp(0,-10))
            local acArrShow1=CCArray:create()
            for i = 1, repeatTime, 1 do
                acArrShow1:addObject(moveUp)
                acArrShow1:addObject(moveDown)
            end
            local seqShow1=CCSequence:create(acArrShow1)
            baseIdolPic0:runAction(seqShow1)

            local callFuncClose=CCCallFunc:create(closePartA)
            local delay=CCDelayTime:create(delayTime)
            local acArrClose=CCArray:create()
            acArrClose:addObject(delay)
            acArrClose:addObject(callFuncClose)
            local seqClose=CCSequence:create(acArrClose)
            baseIdolPic0:runAction(seqClose)

        end

        local function actionPartB()
            closePartA()
            showPartB()

            local playTb = {0,1,2,3,4,5,6,7,8,9,8,7,6,5,4,3,2,1,0}
            for i = 1, partBTime, 1 do
                table.insert(playTb,11,9)
                table.insert(playTb,11,8)
                table.insert(playTb,11,8)
                table.insert(playTb,11,7)
                table.insert(playTb,11,7)
                table.insert(playTb,11,6)
                table.insert(playTb,11,6)
                table.insert(playTb,11,5)
                table.insert(playTb,11,5)
                table.insert(playTb,11,6)
                table.insert(playTb,11,6)
                table.insert(playTb,11,7)
                table.insert(playTb,11,7)
                table.insert(playTb,11,8)
                table.insert(playTb,11,8)
            end
            G_addOneEff(basePic, getCenterPoint(basePic), 19+partBTime*15, "bs_38_bodyAnim", {startIdx=1,playTb=playTb,delay=0.1,isblend=false,isOne=true,anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(basePic, getCenterPoint(basePic), 19+partBTime*15, "bs_38_bodyGlow", {startIdx=1,playTb=playTb,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,anchorCcp=ccp(0.5,0.5)})
        end

        local delay0=CCDelayTime:create(delayTime)
        local callFuncA=CCCallFunc:create(actionPartA)
        local callFuncB=CCCallFunc:create(actionPartB)
        local delay0B=CCDelayTime:create(partBDelayTime)

        local acArrShow0=CCArray:create()
        acArrShow0:addObject(callFuncA)
        acArrShow0:addObject(delay0)
        acArrShow0:addObject(callFuncB)
        acArrShow0:addObject(delay0B)

        local seqShow0=CCSequence:create(acArrShow0)
        basePic:runAction(CCRepeatForever:create(seqShow0))

    end
end

function G_addMainBuildAnimateForSkin26(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin21.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin21.pvr.ccz")   

        if isMainBuild ~= nil and isMainBuild == true then
            G_addOneEff(baseSp, ccp(posX, posY), 16, "base_skin_39_build_", {startIdx=1,scale=scale,delay=0.1,isblend=false})
            G_addOneEff(baseSp, ccp(posX, posY + 118), 16, "base_skin_39_coin_", {startIdx=1,scale=scale,delay=0.1,isblend=false})
        else
            G_addOneEff(baseSp, ccp(baseSp:getContentSize().width/2+10 ,baseSp:getContentSize().height- 60), 16, "base_skin_39_build_", {startIdx=1,scale=scale,delay=0.1,isblend=false})
            G_addOneEff(baseSp, ccp(baseSp:getContentSize().width/2+8 ,baseSp:getContentSize().height + 12), 16, "base_skin_39_coin_", {startIdx=1,scale=scale,delay=0.1,isblend=false})
        end
    end
end

function G_addMainBuildAnimateForSkin27(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin22.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin22.pvr.ccz")   

        if isMainBuild ~= nil and isMainBuild == true then
            local baseDragon = CCSprite:createWithSpriteFrameName("base_skin_40_build.png")
            baseDragon:setAnchorPoint(ccp(0.5,0.5))
            baseDragon:setPosition(posX, posY)
            baseDragon:setScale(scale)
            baseSp:addChild(baseDragon)
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2+10 ,baseDragon:getContentSize().height - 140), 10, "base_skin_40_snow", {startIdx=1,scale=1.5,delay=0.03,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2+10 , 160), 10, "base_skin_40_fire", {startIdx=1,scale=1,delay=0.03,isblend=false})

            local light1 = CCSprite:createWithSpriteFrameName("base_skin_40_cd1.png")
            light1:setAnchorPoint(ccp(0.5,0.5))
            light1:setPosition(baseDragon:getContentSize().width/2+10 , 210)
            baseDragon:addChild(light1)
            light1:setOpacity(0)

            local light2 = CCSprite:createWithSpriteFrameName("base_skin_40_cd2.png")
            light2:setAnchorPoint(ccp(0.5,0.5))
            light2:setPosition(baseDragon:getContentSize().width/2+10 , 210)
            baseDragon:addChild(light2)
            light2:setOpacity(0)

            local light3 = CCSprite:createWithSpriteFrameName("base_skin_40_cd3.png")
            light3:setAnchorPoint(ccp(0.5,0.5))
            light3:setPosition(baseDragon:getContentSize().width - 140 , 230)
            baseDragon:addChild(light3)
            light3:setOpacity(0)

            local fadeIn=CCFadeIn:create(1)
            local fadeOut=CCFadeOut:create(1)
            local acArr=CCArray:create()
            acArr:addObject(fadeIn)
            acArr:addObject(fadeOut)
            local seq=CCSequence:create(acArr)
            light1:runAction(CCRepeatForever:create(seq))
            local fadeIn9=CCFadeIn:create(1)
            local fadeOut9=CCFadeOut:create(1)
            local acArr9=CCArray:create()
            acArr9:addObject(fadeIn9)
            acArr9:addObject(fadeOut9)
            local seq9=CCSequence:create(acArr9)
            light2:runAction(CCRepeatForever:create(seq9))
            local fadeIn8=CCFadeIn:create(1)
            local fadeOut8=CCFadeOut:create(1)
            local acArr8=CCArray:create()
            acArr8:addObject(fadeIn8)
            acArr8:addObject(fadeOut8)
            local seq8=CCSequence:create(acArr8)
            light3:runAction(CCRepeatForever:create(seq8))

            --添加烟花
            local function addflower1()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2-70, baseDragon:getContentSize().height - 140), 9, "base_skin_40_yho_", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local function addflower2()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2+10 , 180), 10, "base_skin_40_yht_", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local function addflower3()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2+90 ,baseDragon:getContentSize().height - 170), 9, "base_skin_40_yho_", {isOne = true,startIdx=1,scale=0.8,delay=0.1,isblend=false})
            end
            local function addflower4()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2+10 , 330), 10, "base_skin_40_yht_", {isOne = true,startIdx=1,scale=0.5,delay=0.1,isblend=false})
            end

            local delay1= CCDelayTime:create(2)
            local callFunc1=CCCallFuncN:create(addflower1)
            local delay2= CCDelayTime:create(0.5)
            local callFunc2=CCCallFuncN:create(addflower2)
            local delay3= CCDelayTime:create(0.5)
            local callFunc3=CCCallFuncN:create(addflower3)
            local delay4= CCDelayTime:create(0.5)
            local callFunc4=CCCallFuncN:create(addflower4)

            local acArr1=CCArray:create()
            acArr1:addObject(delay1)
            acArr1:addObject(callFunc1)
            acArr1:addObject(delay2)
            acArr1:addObject(callFunc2)
            acArr1:addObject(delay3)
            acArr1:addObject(callFunc3)
            acArr1:addObject(delay4)
            acArr1:addObject(callFunc4)
            local seq1=CCSequence:create(acArr1)
            baseDragon:runAction(CCRepeatForever:create(seq1))

            local function addCar()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 10, baseDragon:getContentSize().height - 160), 17, "base_skin_40_car", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 10, baseDragon:getContentSize().height - 160), 17, "base_skin_40_carflow", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local delayn= CCDelayTime:create(1)
            local callFuncn=CCCallFuncN:create(addCar)
            local delayn2= CCDelayTime:create(3)
            local acArr2=CCArray:create()
            acArr2:addObject(delayn)
            acArr2:addObject(callFuncn)
            acArr2:addObject(delayn2)
            local seq2=CCSequence:create(acArr2)
            baseDragon:runAction(CCRepeatForever:create(seq2))
        else
            local baseDragon = CCSprite:createWithSpriteFrameName("base_skin_40_build.png")
            baseDragon:setAnchorPoint(ccp(0.5,0.5))
            baseDragon:setPosition(posX, posY)
            baseDragon:setScale(scale)
            baseSp:addChild(baseDragon)
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2+10 ,baseDragon:getContentSize().height - 140), 10, "base_skin_40_snow", {startIdx=1,scale=1.5,delay=0.03,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2+10 , 160), 10, "base_skin_40_fire", {startIdx=1,scale=1,delay=0.03,isblend=false})

            local light1 = CCSprite:createWithSpriteFrameName("base_skin_40_cd1.png")
            light1:setAnchorPoint(ccp(0.5,0.5))
            light1:setPosition(baseDragon:getContentSize().width/2+10 , 210)
            baseDragon:addChild(light1)
            light1:setOpacity(0)

            local light2 = CCSprite:createWithSpriteFrameName("base_skin_40_cd2.png")
            light2:setAnchorPoint(ccp(0.5,0.5))
            light2:setPosition(baseDragon:getContentSize().width/2+10 , 210)
            baseDragon:addChild(light2)
            light2:setOpacity(0)

            local light3 = CCSprite:createWithSpriteFrameName("base_skin_40_cd3.png")
            light3:setAnchorPoint(ccp(0.5,0.5))
            light3:setPosition(baseDragon:getContentSize().width - 140 , 230)
            baseDragon:addChild(light3)
            light3:setOpacity(0)

            local fadeIn=CCFadeIn:create(1)
            local fadeOut=CCFadeOut:create(1)
            local acArr=CCArray:create()
            acArr:addObject(fadeIn)
            acArr:addObject(fadeOut)
            local seq=CCSequence:create(acArr)
            light1:runAction(CCRepeatForever:create(seq))
            local fadeIn9=CCFadeIn:create(1)
            local fadeOut9=CCFadeOut:create(1)
            local acArr9=CCArray:create()
            acArr9:addObject(fadeIn9)
            acArr9:addObject(fadeOut9)
            local seq9=CCSequence:create(acArr9)
            light2:runAction(CCRepeatForever:create(seq9))
            local fadeIn8=CCFadeIn:create(1)
            local fadeOut8=CCFadeOut:create(1)
            local acArr8=CCArray:create()
            acArr8:addObject(fadeIn8)
            acArr8:addObject(fadeOut8)
            local seq8=CCSequence:create(acArr8)
            light3:runAction(CCRepeatForever:create(seq8))

            --添加烟花
            local function addflower1()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2-70, baseDragon:getContentSize().height - 140), 9, "base_skin_40_yho_", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local function addflower2()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2+10 , 180), 10, "base_skin_40_yht_", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local function addflower3()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2+90 ,baseDragon:getContentSize().height - 170), 9, "base_skin_40_yho_", {isOne = true,startIdx=1,scale=0.8,delay=0.1,isblend=false})
            end
            local function addflower4()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2+10 , 330), 10, "base_skin_40_yht_", {isOne = true,startIdx=1,scale=0.5,delay=0.1,isblend=false})
            end

            local delay1= CCDelayTime:create(2)
            local callFunc1=CCCallFuncN:create(addflower1)
            local delay2= CCDelayTime:create(0.5)
            local callFunc2=CCCallFuncN:create(addflower2)
            local delay3= CCDelayTime:create(0.5)
            local callFunc3=CCCallFuncN:create(addflower3)
            local delay4= CCDelayTime:create(0.5)
            local callFunc4=CCCallFuncN:create(addflower4)

            local acArr1=CCArray:create()
            acArr1:addObject(delay1)
            acArr1:addObject(callFunc1)
            acArr1:addObject(delay2)
            acArr1:addObject(callFunc2)
            acArr1:addObject(delay3)
            acArr1:addObject(callFunc3)
            acArr1:addObject(delay4)
            acArr1:addObject(callFunc4)
            local seq1=CCSequence:create(acArr1)
            baseDragon:runAction(CCRepeatForever:create(seq1))

            local function addCar()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 10, baseDragon:getContentSize().height - 160), 17, "base_skin_40_car", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 10, baseDragon:getContentSize().height - 160), 17, "base_skin_40_carflow", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local delayn= CCDelayTime:create(1)
            local callFuncn=CCCallFuncN:create(addCar)
            local delayn2= CCDelayTime:create(3)
            local acArr2=CCArray:create()
            acArr2:addObject(delayn)
            acArr2:addObject(callFuncn)
            acArr2:addObject(delayn2)
            local seq2=CCSequence:create(acArr2)
            baseDragon:runAction(CCRepeatForever:create(seq2))
        end
    end
end

-- 虎年皮肤
function G_addMainBuildAnimateForSkin28(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin23.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin23.pvr.ccz")   

        if isMainBuild ~= nil and isMainBuild == true then
            local baseDragon = CCSprite:createWithSpriteFrameName("base_skin_41_build.png")
            baseDragon:setAnchorPoint(ccp(0.5,0.5))
            baseDragon:setPosition(posX, posY)
            baseDragon:setScale(scale)
            baseSp:addChild(baseDragon)

            -- 添加第三只虎
            local function addZlc1()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2), 10, "base_skin_41_zzc_", {childNum = 0,isOne = false, startIdx=1,scale=1,delay=0.1,isblend=false})
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height + 100), 24, "base_skin_41_zy_", {isOne = true,scale=1,delay=0.1,isblend=false})
            end
            local function addTigerSee3()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2  , baseDragon:getContentSize().height - 120), 7, "base_skin_41_tigerSee_", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local tigesp3 = CCSprite:createWithSpriteFrameName("base_skin_41_topt.png")
            tigesp3:setAnchorPoint(ccp(0.5,0.5))
            tigesp3:setPosition(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 120)
            baseDragon:addChild(tigesp3, 4)
            tigesp3:setOpacity(0)
            local delayt= CCDelayTime:create(6.52)
            local fadeInt=CCFadeIn:create(0.1)
            local movetot= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2 + 10,baseDragon:getContentSize().height - 140))
            local fadeOutt=CCFadeOut:create(0.1)
            local movetot2= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height - 120))                
            local delayt2= CCDelayTime:create(2.7)
            local acArrt=CCArray:create()
            acArrt:addObject(delayt)
            acArrt:addObject(fadeInt)
            acArrt:addObject(movetot)
            acArrt:addObject(movetot2)
            acArrt:addObject(fadeOutt)
            acArrt:addObject(delayt2)
            local seqt=CCSequence:create(acArrt)
            tigesp3:runAction(CCRepeatForever:create(seqt))
    
            local lightsp3 = CCSprite:createWithSpriteFrameName("base_skin_41_topl.png")
            lightsp3:setAnchorPoint(ccp(0.5,0.5))
            lightsp3:setPosition(baseDragon:getContentSize().width/2 , baseDragon:getContentSize().height - 120)
            baseDragon:addChild(lightsp3)
            lightsp3:setOpacity(0)
            local delayl= CCDelayTime:create(6.52)
            local fadeInl=CCFadeIn:create(0.1)
            local fadeOutl=CCFadeOut:create(0.1)
            local delayl2= CCDelayTime:create(2.76)
            local acArrl=CCArray:create()
            acArrl:addObject(delayl)
            acArrl:addObject(fadeInl)
            acArrl:addObject(fadeOutl)
            acArrl:addObject(delayl2)
            local seql=CCSequence:create(acArrl)
            lightsp3:runAction(CCRepeatForever:create(seql))
    
            local callFuncn1=CCCallFuncN:create(addZlc1)
            local delayn= CCDelayTime:create(6.52)
            local callFuncn3=CCCallFuncN:create(addTigerSee3)
            local delayn3= CCDelayTime:create(2.96)
            local acArr2=CCArray:create()
            acArr2:addObject(callFuncn1)
            acArr2:addObject(delayn)
            acArr2:addObject(callFuncn3)
            acArr2:addObject(delayn3)
            local seq2=CCSequence:create(acArr2)
            baseDragon:runAction(CCRepeatForever:create(seq2))
            -- 添加火苗子
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 - 120, baseDragon:getContentSize().height - 260), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 - 65, baseDragon:getContentSize().height - 290), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 60, baseDragon:getContentSize().height - 300), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 125, baseDragon:getContentSize().height - 270), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 130, baseDragon:getContentSize().height - 200), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 65, baseDragon:getContentSize().height - 180), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            --- 添加旗子
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 220), 10, "base_skin_41_flagl_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 220), 10, "base_skin_41_flagcd_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 220), 10, "base_skin_41_flagy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 220), 10, "base_skin_41_flagct_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            --- 添加鼓面波动
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2), 11, "base_skin_41_gm_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            -- 添加第一只虎年
            local function addZlL1()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2), 10, "base_skin_41_zzl_", {isOne = false, startIdx=1,scale=1,delay=0.1,isblend=false})
               -- G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2- 250, baseDragon:getContentSize().height - 160), 24, "base_skin_41_zy_", {isOne = true,scale=1,delay=0.1,isblend=false})
            end
            local function addTigerSee()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 - 250, baseDragon:getContentSize().height - 160), 7, "base_skin_41_tigerSee_", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local tigesp1 = CCSprite:createWithSpriteFrameName("base_skin_41_leftt.png")
            tigesp1:setAnchorPoint(ccp(0.5,0.5))
            tigesp1:setPosition(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 160)
            baseDragon:addChild(tigesp1)
            tigesp1:setOpacity(0)
            local delayt= CCDelayTime:create(2)
            local fadeInt=CCFadeIn:create(0.1)
            local movetot= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2 - 90,baseDragon:getContentSize().height - 160))
            local fadeOutt=CCFadeOut:create(0.1)
            local movetot2= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height - 160))
            local delayt2= CCDelayTime:create(7.22)
            local acArrt=CCArray:create()
            acArrt:addObject(delayt)
            acArrt:addObject(fadeInt)
            acArrt:addObject(movetot)
            acArrt:addObject(movetot2)
            acArrt:addObject(fadeOutt)
            acArrt:addObject(delayt2)
            local seqt=CCSequence:create(acArrt)
            tigesp1:runAction(CCRepeatForever:create(seqt))

            local lightsp1 = CCSprite:createWithSpriteFrameName("base_skin_41_leftl.png")
            lightsp1:setAnchorPoint(ccp(0.5,0.5))
            lightsp1:setPosition(baseDragon:getContentSize().width/2 - 250, baseDragon:getContentSize().height - 160)
            baseDragon:addChild(lightsp1)
            lightsp1:setOpacity(0)
            local delayl= CCDelayTime:create(2)
            local fadeInl=CCFadeIn:create(0.1)
            local fadeOutl=CCFadeOut:create(0.1)
            local delayl2= CCDelayTime:create(7.28)
            local acArrl=CCArray:create()
            acArrl:addObject(delayl)
            acArrl:addObject(fadeInl)
            acArrl:addObject(fadeOutl)
            acArrl:addObject(delayl2)
            local seql=CCSequence:create(acArrl)
            lightsp1:runAction(CCRepeatForever:create(seql))

            local callFuncn1=CCCallFuncN:create(addZlL1)
            local delayn= CCDelayTime:create(2)
            local callFuncn3=CCCallFuncN:create(addTigerSee)
            local delayn3= CCDelayTime:create(7.48)
            local acArr1=CCArray:create()
            acArr1:addObject(callFuncn1)
            acArr1:addObject(delayn)
            acArr1:addObject(callFuncn3)
            acArr1:addObject(delayn3)
            local seq1=CCSequence:create(acArr1)
            baseDragon:runAction(CCRepeatForever:create(seq1))



            -- 添加第二只虎

            local function addZlr1()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2), 10, "base_skin_41_zzr_", {isOne = false, startIdx=1,scale=1,delay=0.1,isblend=false})
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 260), 24, "base_skin_41_zy_", {isOne = true,scale=1,delay=0.1,isblend=false})
            end
            local function addTigerSee2()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 200 , baseDragon:getContentSize().height - 160), 7, "base_skin_41_tigerSee_", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local tigesp2 = CCSprite:createWithSpriteFrameName("base_skin_41_rightt.png")
            tigesp2:setAnchorPoint(ccp(0.5,0.5))
            tigesp2:setPosition(baseDragon:getContentSize().width/2 + 70, baseDragon:getContentSize().height - 160)
            baseDragon:addChild(tigesp2)
            tigesp2:setOpacity(0)
            local delayt= CCDelayTime:create(4.26)
            local fadeInt=CCFadeIn:create(0.1)
            local movetot= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2 + 70,baseDragon:getContentSize().height - 200))
            local fadeOutt=CCFadeOut:create(0.1)
            local movetot2= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2 + 70,baseDragon:getContentSize().height - 160))
            local delayt2= CCDelayTime:create(4.96)
            local acArrt=CCArray:create()
            acArrt:addObject(delayt)
            acArrt:addObject(fadeInt)
            acArrt:addObject(movetot)
            acArrt:addObject(movetot2)
            acArrt:addObject(fadeOutt)
            acArrt:addObject(delayt2)
            local seqt=CCSequence:create(acArrt)
            tigesp2:runAction(CCRepeatForever:create(seqt))

            local lightsp2 = CCSprite:createWithSpriteFrameName("base_skin_41_rightl.png")
            lightsp2:setAnchorPoint(ccp(0.5,0.5))
            lightsp2:setPosition(baseDragon:getContentSize().width/2 + 200, baseDragon:getContentSize().height - 160)
            baseDragon:addChild(lightsp2)
            lightsp2:setOpacity(0)
            local delayl= CCDelayTime:create(4.26)
            local fadeInl=CCFadeIn:create(0.1)
            local fadeOutl=CCFadeOut:create(0.1)
            local delayl2= CCDelayTime:create(5.02)
            local acArrl=CCArray:create()
            acArrl:addObject(delayl)
            acArrl:addObject(fadeInl)
            acArrl:addObject(fadeOutl)
            acArrl:addObject(delayl2)
            local seql=CCSequence:create(acArrl)
            lightsp2:runAction(CCRepeatForever:create(seql))

            local callFuncn1=CCCallFuncN:create(addZlr1)
            local delayn= CCDelayTime:create(4.26)
            local callFuncn3=CCCallFuncN:create(addTigerSee2)
            local delayn3= CCDelayTime:create(5.22)
            local acArr2=CCArray:create()
            acArr2:addObject(callFuncn1)
            acArr2:addObject(delayn)
            acArr2:addObject(callFuncn3)
            acArr2:addObject(delayn3)
            local seq2=CCSequence:create(acArr2)
            baseDragon:runAction(CCRepeatForever:create(seq2))


            local function addDrop()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2  , baseDragon:getContentSize().height - 160), 27, "base_skin_41_shandian_", {childNum = 2,isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local delayn= CCDelayTime:create(6.78)
            local callFuncn1=CCCallFuncN:create(addDrop)
            local delayn1= CCDelayTime:create(2.7)
            local acArrf=CCArray:create()
            acArrf:addObject(delayn)
            acArrf:addObject(callFuncn1)
            acArrf:addObject(delayn1)
            local seqf=CCSequence:create(acArrf)
            baseDragon:runAction(CCRepeatForever:create(seqf))

            -- 添加鼓面
            local gumiansp = CCSprite:createWithSpriteFrameName("base_skin_41_gu.png")
            gumiansp:setAnchorPoint(ccp(0.5,0.5))
            gumiansp:setPosition(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2)
            baseDragon:addChild(gumiansp, 3)
            gumiansp:setOpacity(0)
            local delayl= CCDelayTime:create(8.78)
            local fadeInl=CCFadeIn:create(0.1)
            local fadeOutl=CCFadeOut:create(0.1)
            local delayl2= CCDelayTime:create(0.5)
            local acArrl=CCArray:create()
            acArrl:addObject(delayl)
            acArrl:addObject(fadeInl)
            acArrl:addObject(fadeOutl)
            acArrl:addObject(delayl2)
            local seql=CCSequence:create(acArrl)
            gumiansp:runAction(CCRepeatForever:create(seql))

            local gumianhusp = CCSprite:createWithSpriteFrameName("base_skin_41_guhu.png")
            gumianhusp:setAnchorPoint(ccp(0.5,0.5))
            gumianhusp:setPosition(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2)
            baseDragon:addChild(gumianhusp ,3)
            gumianhusp:setOpacity(0)
            local delayl= CCDelayTime:create(8.98)
            local fadeInl=CCFadeIn:create(0.1)
            local scaleto = CCScaleTo:create(0.1,1.2)
            local fadeOutl=CCFadeOut:create(0.1)
            local scaleto2 = CCScaleTo:create(0.1,1.0)
            local delayl2= CCDelayTime:create(0.1)
            local acArrl=CCArray:create()
            acArrl:addObject(delayl)
            acArrl:addObject(fadeInl)
            acArrl:addObject(scaleto)
            acArrl:addObject(fadeOutl)
            acArrl:addObject(scaleto2)
            acArrl:addObject(delayl2)
            local seql=CCSequence:create(acArrl)
            gumianhusp:runAction(CCRepeatForever:create(seql))

        else
            local baseDragon = CCSprite:createWithSpriteFrameName("base_skin_41_build.png")
            baseDragon:setAnchorPoint(ccp(0.5,0.5))
            baseDragon:setPosition(posX, posY)
            baseDragon:setScale(scale)
            baseSp:addChild(baseDragon)

            -- 添加第三只虎
            local function addZlc1()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2), 10, "base_skin_41_zzc_", {childNum = 0,isOne = false, startIdx=1,scale=1,delay=0.1,isblend=false})
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height + 100), 24, "base_skin_41_zy_", {isOne = true,scale=1,delay=0.1,isblend=false})
            end
            local function addTigerSee3()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2  , baseDragon:getContentSize().height - 120), 7, "base_skin_41_tigerSee_", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local tigesp3 = CCSprite:createWithSpriteFrameName("base_skin_41_topt.png")
            tigesp3:setAnchorPoint(ccp(0.5,0.5))
            tigesp3:setPosition(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 120)
            baseDragon:addChild(tigesp3, 4)
            tigesp3:setOpacity(0)
            local delayt= CCDelayTime:create(6.52)
            local fadeInt=CCFadeIn:create(0.1)
            local movetot= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2 + 10,baseDragon:getContentSize().height - 140))
            local fadeOutt=CCFadeOut:create(0.1)
            local movetot2= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height - 120))                
            local delayt2= CCDelayTime:create(2.7)
            local acArrt=CCArray:create()
            acArrt:addObject(delayt)
            acArrt:addObject(fadeInt)
            acArrt:addObject(movetot)
            acArrt:addObject(movetot2)
            acArrt:addObject(fadeOutt)
            acArrt:addObject(delayt2)
            local seqt=CCSequence:create(acArrt)
            tigesp3:runAction(CCRepeatForever:create(seqt))
    
            local lightsp3 = CCSprite:createWithSpriteFrameName("base_skin_41_topl.png")
            lightsp3:setAnchorPoint(ccp(0.5,0.5))
            lightsp3:setPosition(baseDragon:getContentSize().width/2 , baseDragon:getContentSize().height - 120)
            baseDragon:addChild(lightsp3)
            lightsp3:setOpacity(0)
            local delayl= CCDelayTime:create(6.52)
            local fadeInl=CCFadeIn:create(0.1)
            local fadeOutl=CCFadeOut:create(0.1)
            local delayl2= CCDelayTime:create(2.76)
            local acArrl=CCArray:create()
            acArrl:addObject(delayl)
            acArrl:addObject(fadeInl)
            acArrl:addObject(fadeOutl)
            acArrl:addObject(delayl2)
            local seql=CCSequence:create(acArrl)
            lightsp3:runAction(CCRepeatForever:create(seql))
    
            local callFuncn1=CCCallFuncN:create(addZlc1)
            local delayn= CCDelayTime:create(6.52)
            local callFuncn3=CCCallFuncN:create(addTigerSee3)
            local delayn3= CCDelayTime:create(2.96)
            local acArr2=CCArray:create()
            acArr2:addObject(callFuncn1)
            acArr2:addObject(delayn)
            acArr2:addObject(callFuncn3)
            acArr2:addObject(delayn3)
            local seq2=CCSequence:create(acArr2)
            baseDragon:runAction(CCRepeatForever:create(seq2))
            -- 添加火苗子
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 - 120, baseDragon:getContentSize().height - 260), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 - 65, baseDragon:getContentSize().height - 290), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 60, baseDragon:getContentSize().height - 300), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 125, baseDragon:getContentSize().height - 270), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 130, baseDragon:getContentSize().height - 200), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 65, baseDragon:getContentSize().height - 180), 10, "base_skin_41_hy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            --- 添加旗子
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 220), 10, "base_skin_41_flagl_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 220), 10, "base_skin_41_flagcd_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 220), 10, "base_skin_41_flagy_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 220), 10, "base_skin_41_flagct_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            --- 添加鼓面波动
            G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2), 11, "base_skin_41_gm_", {startIdx=1,scale=1,delay=0.1,isblend=false})
            -- 添加第一只虎年
            local function addZlL1()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2), 10, "base_skin_41_zzl_", {isOne = false, startIdx=1,scale=1,delay=0.1,isblend=false})
               -- G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2- 250, baseDragon:getContentSize().height - 160), 24, "base_skin_41_zy_", {isOne = true,scale=1,delay=0.1,isblend=false})
            end
            local function addTigerSee()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 - 250, baseDragon:getContentSize().height - 160), 7, "base_skin_41_tigerSee_", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local tigesp1 = CCSprite:createWithSpriteFrameName("base_skin_41_leftt.png")
            tigesp1:setAnchorPoint(ccp(0.5,0.5))
            tigesp1:setPosition(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 160)
            baseDragon:addChild(tigesp1)
            tigesp1:setOpacity(0)
            local delayt= CCDelayTime:create(2)
            local fadeInt=CCFadeIn:create(0.1)
            local movetot= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2 - 90,baseDragon:getContentSize().height - 160))
            local fadeOutt=CCFadeOut:create(0.1)
            local movetot2= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2,baseDragon:getContentSize().height - 160))
            local delayt2= CCDelayTime:create(7.22)
            local acArrt=CCArray:create()
            acArrt:addObject(delayt)
            acArrt:addObject(fadeInt)
            acArrt:addObject(movetot)
            acArrt:addObject(movetot2)
            acArrt:addObject(fadeOutt)
            acArrt:addObject(delayt2)
            local seqt=CCSequence:create(acArrt)
            tigesp1:runAction(CCRepeatForever:create(seqt))

            local lightsp1 = CCSprite:createWithSpriteFrameName("base_skin_41_leftl.png")
            lightsp1:setAnchorPoint(ccp(0.5,0.5))
            lightsp1:setPosition(baseDragon:getContentSize().width/2 - 250, baseDragon:getContentSize().height - 160)
            baseDragon:addChild(lightsp1)
            lightsp1:setOpacity(0)
            local delayl= CCDelayTime:create(2)
            local fadeInl=CCFadeIn:create(0.1)
            local fadeOutl=CCFadeOut:create(0.1)
            local delayl2= CCDelayTime:create(7.28)
            local acArrl=CCArray:create()
            acArrl:addObject(delayl)
            acArrl:addObject(fadeInl)
            acArrl:addObject(fadeOutl)
            acArrl:addObject(delayl2)
            local seql=CCSequence:create(acArrl)
            lightsp1:runAction(CCRepeatForever:create(seql))

            local callFuncn1=CCCallFuncN:create(addZlL1)
            local delayn= CCDelayTime:create(2)
            local callFuncn3=CCCallFuncN:create(addTigerSee)
            local delayn3= CCDelayTime:create(7.48)
            local acArr1=CCArray:create()
            acArr1:addObject(callFuncn1)
            acArr1:addObject(delayn)
            acArr1:addObject(callFuncn3)
            acArr1:addObject(delayn3)
            local seq1=CCSequence:create(acArr1)
            baseDragon:runAction(CCRepeatForever:create(seq1))



            -- 添加第二只虎

            local function addZlr1()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2), 10, "base_skin_41_zzr_", {isOne = false, startIdx=1,scale=1,delay=0.1,isblend=false})
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height - 260), 24, "base_skin_41_zy_", {isOne = true,scale=1,delay=0.1,isblend=false})
            end
            local function addTigerSee2()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2 + 200 , baseDragon:getContentSize().height - 160), 7, "base_skin_41_tigerSee_", {isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local tigesp2 = CCSprite:createWithSpriteFrameName("base_skin_41_rightt.png")
            tigesp2:setAnchorPoint(ccp(0.5,0.5))
            tigesp2:setPosition(baseDragon:getContentSize().width/2 + 70, baseDragon:getContentSize().height - 160)
            baseDragon:addChild(tigesp2)
            tigesp2:setOpacity(0)
            local delayt= CCDelayTime:create(4.26)
            local fadeInt=CCFadeIn:create(0.1)
            local movetot= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2 + 70,baseDragon:getContentSize().height - 200))
            local fadeOutt=CCFadeOut:create(0.1)
            local movetot2= CCMoveTo:create(0.03,ccp(baseDragon:getContentSize().width/2 + 70,baseDragon:getContentSize().height - 160))
            local delayt2= CCDelayTime:create(4.96)
            local acArrt=CCArray:create()
            acArrt:addObject(delayt)
            acArrt:addObject(fadeInt)
            acArrt:addObject(movetot)
            acArrt:addObject(movetot2)
            acArrt:addObject(fadeOutt)
            acArrt:addObject(delayt2)
            local seqt=CCSequence:create(acArrt)
            tigesp2:runAction(CCRepeatForever:create(seqt))

            local lightsp2 = CCSprite:createWithSpriteFrameName("base_skin_41_rightl.png")
            lightsp2:setAnchorPoint(ccp(0.5,0.5))
            lightsp2:setPosition(baseDragon:getContentSize().width/2 + 200, baseDragon:getContentSize().height - 160)
            baseDragon:addChild(lightsp2)
            lightsp2:setOpacity(0)
            local delayl= CCDelayTime:create(4.26)
            local fadeInl=CCFadeIn:create(0.1)
            local fadeOutl=CCFadeOut:create(0.1)
            local delayl2= CCDelayTime:create(5.02)
            local acArrl=CCArray:create()
            acArrl:addObject(delayl)
            acArrl:addObject(fadeInl)
            acArrl:addObject(fadeOutl)
            acArrl:addObject(delayl2)
            local seql=CCSequence:create(acArrl)
            lightsp2:runAction(CCRepeatForever:create(seql))

            local callFuncn1=CCCallFuncN:create(addZlr1)
            local delayn= CCDelayTime:create(4.26)
            local callFuncn3=CCCallFuncN:create(addTigerSee2)
            local delayn3= CCDelayTime:create(5.22)
            local acArr2=CCArray:create()
            acArr2:addObject(callFuncn1)
            acArr2:addObject(delayn)
            acArr2:addObject(callFuncn3)
            acArr2:addObject(delayn3)
            local seq2=CCSequence:create(acArr2)
            baseDragon:runAction(CCRepeatForever:create(seq2))


            local function addDrop()
                G_addOneEff(baseDragon, ccp(baseDragon:getContentSize().width/2  , baseDragon:getContentSize().height - 160), 27, "base_skin_41_shandian_", {childNum = 2,isOne = true,startIdx=1,scale=1,delay=0.1,isblend=false})
            end
            local delayn= CCDelayTime:create(6.78)
            local callFuncn1=CCCallFuncN:create(addDrop)
            local delayn1= CCDelayTime:create(2.7)
            local acArrf=CCArray:create()
            acArrf:addObject(delayn)
            acArrf:addObject(callFuncn1)
            acArrf:addObject(delayn1)
            local seqf=CCSequence:create(acArrf)
            baseDragon:runAction(CCRepeatForever:create(seqf))

            -- 添加鼓面
            local gumiansp = CCSprite:createWithSpriteFrameName("base_skin_41_gu.png")
            gumiansp:setAnchorPoint(ccp(0.5,0.5))
            gumiansp:setPosition(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2)
            baseDragon:addChild(gumiansp, 3)
            gumiansp:setOpacity(0)
            local delayl= CCDelayTime:create(8.78)
            local fadeInl=CCFadeIn:create(0.1)
            local fadeOutl=CCFadeOut:create(0.1)
            local delayl2= CCDelayTime:create(0.5)
            local acArrl=CCArray:create()
            acArrl:addObject(delayl)
            acArrl:addObject(fadeInl)
            acArrl:addObject(fadeOutl)
            acArrl:addObject(delayl2)
            local seql=CCSequence:create(acArrl)
            gumiansp:runAction(CCRepeatForever:create(seql))

            local gumianhusp = CCSprite:createWithSpriteFrameName("base_skin_41_guhu.png")
            gumianhusp:setAnchorPoint(ccp(0.5,0.5))
            gumianhusp:setPosition(baseDragon:getContentSize().width/2, baseDragon:getContentSize().height/2)
            baseDragon:addChild(gumianhusp ,3)
            gumianhusp:setOpacity(0)
            local delayl= CCDelayTime:create(8.98)
            local fadeInl=CCFadeIn:create(0.1)
            local scaleto = CCScaleTo:create(0.1,1.2)
            local fadeOutl=CCFadeOut:create(0.1)
            local scaleto2 = CCScaleTo:create(0.1,1.0)
            local delayl2= CCDelayTime:create(0.1)
            local acArrl=CCArray:create()
            acArrl:addObject(delayl)
            acArrl:addObject(fadeInl)
            acArrl:addObject(scaleto)
            acArrl:addObject(fadeOutl)
            acArrl:addObject(scaleto2)
            acArrl:addObject(delayl2)
            local seql=CCSequence:create(acArrl)
            gumianhusp:runAction(CCRepeatForever:create(seql))


        end
    end

end

function G_addMainBuildAnimateForSkin29(baseSp,posX,posY)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin24.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin24.pvr.ccz")   
        local metalSp1 = CCSprite:createWithSpriteFrameName("xcd_0.png")
        metalSp1:setAnchorPoint(ccp(0.5,0.5))
        metalSp1:setPosition(posX, posY)
        baseSp:addChild(metalSp1)

        local repeatForever1=G_getImageSequenceAnimate("xcd_", 0, 15, 1 / 10, true)

        metalSp1:runAction(repeatForever1)
    end
end

function G_addMainBuildAnimateForSkin30(baseSp,posX,posY,scaleValue,isMainBuild)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin25/buildingAnimForSkin25_1.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin25/buildingAnimForSkin25_1.pvr.ccz")   

        --主体部分
        local build = CCSprite:createWithSpriteFrameName("base_skin_43_build.png")
        build:setAnchorPoint(ccp(0.5,0.5))
        build:setPosition(posX,posY)
        if scaleValue then
            build:setScale(scaleValue)
        end
        baseSp:addChild(build)

        local baseW = 475
        local baseH = 317

        --雷达1
        local ld1 = CCSprite:createWithSpriteFrameName("baseskin43_ld1_0.png")
        ld1:setAnchorPoint(ccp(0.5,0.5))
        ld1:setPosition(127,baseH-171.5)
        build:addChild(ld1)
        local acArrLd1 = CCArray:create()
        for i = 0, 7, 1 do
            local nameStr = "baseskin43_ld1_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrLd1:addObject(frame)
        end
        for i = 7, 0, -1 do
            local nameStr = "baseskin43_ld1_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrLd1:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(acArrLd1)
        animation:setDelayPerUnit(0.125)
        local animate = CCAnimate:create(animation)
        local repeatForever = CCRepeatForever:create(animate)
        ld1:runAction(repeatForever)

        --雷达2
        local ld2 = CCSprite:createWithSpriteFrameName("baseskin43_ld2_0.png")
        ld2:setAnchorPoint(ccp(0.5,0.5))
        ld2:setPosition(106,baseH-98)
        build:addChild(ld2)
        local acArrLd2 = CCArray:create()
        for i = 0, 7, 1 do
            local nameStr = "baseskin43_ld2_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrLd2:addObject(frame)
        end
        for i = 7, 0, -1 do
            local nameStr = "baseskin43_ld2_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrLd2:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(acArrLd2)
        animation:setDelayPerUnit(0.125)
        local animate = CCAnimate:create(animation)
        local repeatForever = CCRepeatForever:create(animate)
        ld2:runAction(repeatForever)

        --雷达3
        local ld3 = CCSprite:createWithSpriteFrameName("baseskin43_ld3_0.png")
        ld3:setAnchorPoint(ccp(0.5,0.5))
        ld3:setPosition(239,baseH-35)
        build:addChild(ld3)
        local acArrLd3 = CCArray:create()
        for i = 0, 7, 1 do
            local nameStr = "baseskin43_ld3_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrLd3:addObject(frame)
        end
        for i = 7, 0, -1 do
            local nameStr = "baseskin43_ld3_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrLd3:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(acArrLd3)
        animation:setDelayPerUnit(0.125)
        local animate = CCAnimate:create(animation)
        local repeatForever = CCRepeatForever:create(animate)
        ld3:runAction(repeatForever)


        --炮1
        local p1 = CCSprite:createWithSpriteFrameName("baseskin43_p1_0.png")
        p1:setAnchorPoint(ccp(0.5,0.5))
        p1:setPosition(231.5,baseH-160)
        build:addChild(p1)
        local acArrP1 = CCArray:create()
        for i = 4, 7, 1 do
            local nameStr = "baseskin43_p1_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrP1:addObject(frame)
        end
        for i = 7, 0, -1 do
            local nameStr = "baseskin43_p1_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrP1:addObject(frame)
        end
        for i = 0, 3, 1 do
            local nameStr = "baseskin43_p1_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrP1:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(acArrP1)
        animation:setDelayPerUnit(0.125)
        local animate = CCAnimate:create(animation)
        local repeatForever = CCRepeatForever:create(animate)
        p1:runAction(repeatForever)

        --炮2
        local p2 = CCSprite:createWithSpriteFrameName("baseskin43_p2_0.png")
        p2:setAnchorPoint(ccp(0.5,0.5))
        p2:setPosition(376.5,baseH-85)
        build:addChild(p2)
        local acArrP2 = CCArray:create()
        for i = 0, 7, 1 do
            local nameStr = "baseskin43_p2_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrP2:addObject(frame)
        end
        for i = 7, 0, -1 do
            local nameStr = "baseskin43_p2_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArrP2:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(acArrP2)
        animation:setDelayPerUnit(0.125)
        local animate = CCAnimate:create(animation)
        local repeatForever = CCRepeatForever:create(animate)
        p2:runAction(repeatForever)

        --光效1
        local glow1 = CCSprite:createWithSpriteFrameName("glow_1.png")
        glow1:setPosition(182,baseH-100)
        glow1:setAnchorPoint(ccp(0.5,0.5))
        build:addChild(glow1)
        local fade1 = CCFadeTo:create(1,255*0.65)
        local fade2 = CCFadeTo:create(1,0)
        local seq1 = CCSequence:createWithTwoActions(fade1,fade2)
        local repeatGlow1 = CCRepeatForever:create(seq1)
        glow1:runAction(repeatGlow1)

        --光效2
        local glow2 = CCSprite:createWithSpriteFrameName("glow_2.png")
        glow2:setPosition(199,baseH-118.5)
        glow2:setAnchorPoint(ccp(0.5,0.5))
        build:addChild(glow2)
        local seq2 = CCSequence:createWithTwoActions(fade1,fade2)
        local repeatGlow2 = CCRepeatForever:create(seq1)
        glow2:runAction(repeatGlow2)

        --光效3
        local glow3 = CCSprite:createWithSpriteFrameName("glow_3.png")
        glow3:setPosition(258.5,baseH-106)
        glow3:setAnchorPoint(ccp(0.5,0.5))
        build:addChild(glow3)
        local seq3 = CCSequence:createWithTwoActions(fade1,fade2)
        local repeatGlow3 = CCRepeatForever:create(seq3)
        glow3:runAction(repeatGlow3)

        --光效4
        local glow4 = CCSprite:createWithSpriteFrameName("glow_4.png")
        glow4:setPosition(236.5,baseH-142.5)
        glow4:setAnchorPoint(ccp(0.5,0.5))
        build:addChild(glow4)
        local fade4_1 = CCFadeTo:create(1,255)
        local fade4_2 = CCFadeTo:create(1,0)
        local seq4 = CCSequence:createWithTwoActions(fade4_1,fade4_2)
        local repeatGlow4 = CCRepeatForever:create(seq4)
        glow4:runAction(repeatGlow4)

        --侧面
        local cmGlow1 = CCSprite:createWithSpriteFrameName("baseskin43_1_0.png")
        cmGlow1:setPosition(216,baseH-228.5)
        cmGlow1:setAnchorPoint(ccp(0.5,0.5))
        build:addChild(cmGlow1)
        local repeatCM=G_getImageSequenceAnimate("baseskin43_1_", 0, 19, 1 / 10, true)
        cmGlow1:runAction(repeatCM)
        local cmGlow2 = CCSprite:createWithSpriteFrameName("baseskin43_1_0.png")
        cmGlow2:setPosition(96.5,baseH-172)
        cmGlow2:setAnchorPoint(ccp(0.5,0.5))
        build:addChild(cmGlow2)
        local repeatCM=G_getImageSequenceAnimate("baseskin43_1_", 0, 19, 1 / 10, true)
        cmGlow2:runAction(repeatCM)

        --红色光效
        local redGlow = CCSprite:createWithSpriteFrameName("glow_5.png")
        redGlow:setPosition(352.5,baseH-244.5)
        redGlow:setAnchorPoint(ccp(0.5,0.5))
        build:addChild(redGlow)
        redGlow:setOpacity(0)
        local fadeRed1 = CCFadeTo:create(4,255*0.25)
        local fadeRed2 = CCFadeTo:create(1,255*0.5)
        local fadeRed3 = CCFadeTo:create(1,0)
        local redGlArr = CCArray:create()
        redGlArr:addObject(fadeRed1)
        redGlArr:addObject(fadeRed2)
        redGlArr:addObject(fadeRed3)
        local redSeq = CCSequence:create(redGlArr)
        local repeatRedGl = CCRepeatForever:create(redSeq)
        redGlow:runAction(repeatRedGl)

        --主炮
        local mainPao = CCSprite:createWithSpriteFrameName("baseskin43_zp_0.png")
        mainPao:setPosition(0,0)
        mainPao:setAnchorPoint(ccp(0,0))
        build:addChild(mainPao)
        local animateZp = G_getImageSequenceAnimate("baseskin43_zp_",0,20,0.05)
        local zpSeq = G_getActionSequence({CCDelayTime:create(4),animateZp,CCDelayTime:create(0.95)})
        local zpRep = CCRepeatForever:create(zpSeq)
        mainPao:runAction(zpRep)

        local kp = CCSprite:createWithSpriteFrameName("baseskin43_kp_34.png")
        kp:setPosition(571.5,baseH-40)
        kp:setAnchorPoint(ccp(0.5,0.5))
        build:addChild(kp)
        kp:setScale(2)
        local animateKp = G_getImageSequenceAnimate("baseskin43_kp_",34,51,0.1)
        local kpSeq = G_getActionSequence({CCDelayTime:create(3.4),CCFadeIn:create(0),animateKp,CCFadeOut:create(0),CCDelayTime:create(0.8)})
        local kpRep = CCRepeatForever:create(kpSeq)
        kp:runAction(kpRep)

        --炮口闪光
        local sg1 = CCSprite:createWithSpriteFrameName("baseskin43_sg1_0.png")
        sg1:setPosition(187,baseH-105.5)
        sg1:setAnchorPoint(ccp(0.5,0.5))
        build:addChild(sg1)
        local animateSg1 = G_getImageSequenceAnimate("baseskin43_sg1_",0,6,0.05)
        local sg1Seq = G_getActionSequence({CCDelayTime:create(2),CCFadeIn:create(0),animateSg1,CCDelayTime:create(0.32),animateSg1,CCDelayTime:create(0.32),animateSg1,CCFadeOut:create(0),CCDelayTime:create(2.33)})
        local sg1Rep = CCRepeatForever:create(sg1Seq)
        sg1:runAction(sg1Rep)

        local sg2 = CCSprite:createWithSpriteFrameName("baseskin43_sg2_0.png")
        sg2:setPosition(254.5,baseH-102.5)
        sg2:setAnchorPoint(ccp(0.5,0.5))
        build:addChild(sg2)
        local animateSg2 = G_getImageSequenceAnimate("baseskin43_sg2_",0,9,0.05)
        local sg2Seq = G_getActionSequence({CCDelayTime:create(2.67),CCFadeIn:create(0),animateSg2,CCDelayTime:create(0.17),animateSg2,CCFadeOut:create(0),CCDelayTime:create(2.17)})
        local sg2Rep = CCRepeatForever:create(sg2Seq)
        sg2:runAction(sg2Rep)

        --闪电特效
        local sd = CCSprite:createWithSpriteFrameName("baseskin43_sd_0.png")
        sd:setPosition(332,baseH-66)
        sd:setAnchorPoint(ccp(0.5,0.5))
        -- sd:setScale(2)
        build:addChild(sd,10)

        local animateSd = G_getImageSequenceAnimate("baseskin43_sd_",0,5,0.1)
        local sdSeq = G_getActionSequence({CCDelayTime:create(2.2),CCFadeIn:create(0),animateSd,animateSd,animateSd,CCFadeOut:create(0),CCDelayTime:create(2)})
        local sdRep = CCRepeatForever:create(sdSeq)
        sd:runAction(sdRep)

    end
end
function G_addMainBuildAnimateForSkin31(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin26.plist")
        spriteController:addTexture("boatImage/pressedPkg/buildingAnimForSkin26.pvr.ccz")  
        local baseW = 544
        local baseH = 460

        G_addSp(baseSp,ccp(posX,posY),"baseskin44_yy.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=1})

        local pbEff3 = G_addOneEff(baseSp,ccp(154.1+posX-93,106+posY-82),10,"baseskin44_pubu",{anchorCcp=ccp(0.5,0.5),blendInfo = {GL_SRC_ALPHA,GL_ONE},childNum=1})
        local pbEff2 = G_addOneEff(baseSp,ccp(-48.9+posX-93,62+posY-82),10,"baseskin44_pubu",{anchorCcp=ccp(0.5,0.5),blendInfo = {GL_SRC_ALPHA,GL_ONE},scaleX=-1,childNum=1})
        G_addSp(baseSp,ccp(posX,posY),"baseskin44_main.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=2})

        G_addSp(baseSp,ccp(posX,posY),"baseskin44_tree1.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=3})
        G_addSp(baseSp,ccp(posX,posY),"baseskin44_tree2.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=4})

        G_addSp(baseSp,ccp(posX,posY),"baseskin44_xjz2.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=5})
        G_addSp(baseSp,ccp(posX,posY),"baseskin44_xjz.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=6})

        local pbsh = G_addOneEff(baseSp,ccp(-80.9+posX-93,-48+posY-82),10,"baseskin44_pbsh",{anchorCcp=ccp(0.5,0.5),blendInfo = {GL_SRC_ALPHA,GL_ONE},childNum=7})
        local pbEff1 = G_addOneEff(baseSp,ccp(-74.9+posX-93,66+posY-82),10,"baseskin44_pubu",{anchorCcp=ccp(0.5,0.5),blendInfo = {GL_SRC_ALPHA,GL_ONE},childNum=8})
        
        local bird2 = G_addOneEff(baseSp,ccp(184.1+posX-93,232+posY-82),10,"baseskin44_bird",{anchorCcp=ccp(0.5,0.5),blendInfo = {GL_SRC_ALPHA,GL_ONE},scaleX=-0.5,scaleY=0.5,childNum=9})

        local treeAnim = G_addOneEff(baseSp,ccp(posX,posY),10,"baseskin44_treeDH",{anchorCcp=ccp(0.5,0.5),delay=0.3,blendInfo = {GL_ONE,GL_ONE_MINUS_SRC_ALPHA},childNum=10})

        G_addSp(baseSp,ccp(-56.9+posX-93,15+posY-82),"baseskin44_butterfly.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=0.75,childNum=11})
        G_addSp(baseSp,ccp(-35.9+posX-93,25.5+posY-82),"baseskin44_butterfly.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=0.85,rotation=-20,childNum=11})
        G_addSp(baseSp,ccp(-42.4+posX-93,33+posY-82),"baseskin44_butterfly.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=1,rotation=-35,childNum=11})
        G_addSp(baseSp,ccp(95.1+posX-93,44+posY-82),"baseskin44_butterfly.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=1,rotation=-27,childNum=11})
        G_addSp(baseSp,ccp(85.1+posX-93,38+posY-82),"baseskin44_butterfly.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=0.85,childNum=11})
        G_addSp(baseSp,ccp(88.6+posX-93,-0.5+posY-82),"baseskin44_butterfly.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=1,rotation=-35,childNum=11})

        local rainbow1 = G_addSp(baseSp,ccp(-85.9+posX-93,-16+posY-82),"baseskin44_rainbow.png",{anchorCcp=ccp(0.5,0.5),childNum=12})
        local rainbow2 = G_addSp(baseSp,ccp(142.1+posX-93,127+posY-82),"baseskin44_rainbow.png",{anchorCcp=ccp(0.5,0.5),scaleX=-1,childNum=12})

        local arr1 = CCArray:create()
        local fade1_1 = CCFadeTo:create(0.5,255*0.5)
        local fade1_2 = CCFadeTo:create(0.5,255*1)
        local fade1_3 = CCFadeTo:create(0.5,255*0.87)
        local fade1_4 = CCFadeTo:create(0.5,255*0.85)
        arr1:addObject(fade1_1)
        arr1:addObject(fade1_2)
        arr1:addObject(fade1_3)
        arr1:addObject(fade1_4)
        local seq1 = CCSequence:create(arr1)
        local rep1 = CCRepeatForever:create(seq1)
        rainbow1:runAction(rep1)
        local arr2 = CCArray:create()
        local fade2_1 = CCFadeTo:create(0.5,255*1)
        local fade2_2 = CCFadeTo:create(0.5,255*0.5)
        local fade2_3 = CCFadeTo:create(0.5,255*0.85)
        local fade2_4 = CCFadeTo:create(0.5,255*0.87)
        arr2:addObject(fade2_1)
        arr2:addObject(fade2_2)
        arr2:addObject(fade2_3)
        arr2:addObject(fade2_4)
        local seq2 = CCSequence:create(arr2)
        local rep2 = CCRepeatForever:create(seq2)
        rainbow2:runAction(rep2)

        local bird1 = G_addOneEff(baseSp,ccp(72.1+posX-93,97.5+posY-82),10,"baseskin44_bird",{anchorCcp=ccp(0.5,0.5),blendInfo = {GL_SRC_ALPHA,GL_ONE},childNum=13})
    end
end

function G_addMainBuildAnimateForSkin32(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin27")

        local baseW = 370
        local baseH = 342

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_17.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=scale,childNum=3})
        G_addSp(baseSp,ccp(posX,posY),"baseSkin45_cap.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=scale,childNum=4})

        G_addOneEff(baseSp,ccp(posX,posY),16,"baseSkin45_bigWind_",{anchorCcp=ccp(0.5,0.5),delay=0.125,scale=scale,isblend=false,childNum=4})
        G_addOneEff(baseSp,ccp(posX,posY),6,"baseSkin45_smallWind_",{anchorCcp=ccp(0.5,0.5),delay=0.033,scale=scale,isblend=false,childNum=1})
        G_addOneEff(skinSp,ccp(228.5,187),10,"baseSkin45_smoke_",{anchorCcp=ccp(0.5,0),delay=0.12,isblend=false,childNum=4})
        G_addOneEff(skinSp,ccp(265,100),10,"baseSkin45_effect_",{anchorCcp=ccp(0.5,0.5),delay=0.15,isblend=false,childNum=1})

        local lightPos = { ccp(52,109), ccp(83,92), ccp(113,104), ccp(156,98), ccp(177,107),}
        for k,v in pairs(lightPos) do
            local sp = G_addSp(skinSp,lightPos[k],"baseSkin45_light.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=1.2,opacity=100,childNum=1})
            G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
            local delayTime = CCDelayTime:create(0.2*k)
            local fade1 = CCFadeTo:create(1,255)
            local fade2 = CCFadeTo:create(1,0)
            local fade3 = CCFadeTo:create(1,100)
            local seq = G_getActionSequence({delayTime,fade1,fade2,fade3})
            local reap = CCRepeatForever:create(seq)
            sp:runAction(reap)
        end

        local posTb = { ccp(132,245), ccp(106,232), ccp(88,215), ccp(75,198), ccp(67,172), ccp(70,140), ccp(81,120), ccp(100,100), ccp(140,80), ccp(190,74), 
        ccp(225,81), ccp(260,98), ccp(286,127), ccp(297,160), ccp(294,190), ccp(279,216), ccp(255,240), ccp(233,253), ccp(198,261), ccp(160,252)}

        local birdSp = G_addSp(skinSp,ccp(160,baseH-252),"baseSkin45_bird_1.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=1/scale,childNum=1})
        local action = G_getImageSequenceAnimate("baseSkin45_bird_", 1, 200, 0.1, true)
        birdSp:runAction(action)
        local acArr = CCArray:create()
        for k = 1, 20, 1 do -- 20个序列帧
            local moveAction = CCMoveTo:create(1,ccp(posTb[k].x,baseH-posTb[k].y))
            if k==7 then -- 第7秒调整层级
                local function setOrder()
                    skinSp:reorderChild(birdSp,-1)
                end
                local orderFunc = CCCallFunc:create(setOrder)
                acArr:addObject(orderFunc)
            end
            if k==13 then -- 第13秒调整层级
                local function setOrder()
                    skinSp:reorderChild(birdSp,1)
                end
                local orderFunc = CCCallFunc:create(setOrder)
                acArr:addObject(orderFunc)
            end
            acArr:addObject(moveAction)
        end
        local seq = CCSequence:create(acArr)
        local repeatForever = CCRepeatForever:create(seq)
        birdSp:runAction(repeatForever)
    end
end

function G_addMainBuildAnimateForSkin33(baseSp,posX,posY,scale,isMainBuild, is29)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin28_base")
        if is29==nil then
            G_ap("boatImage/pressedPkg/buildingAnimForSkin28")
        else
            G_ap("boatImage/pressedPkg/buildingAnimForSkin29")
        end

        local baseW = 432
        local baseH = 372

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_18.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=scale,childNum=3})

        -- 树
        G_addOneEff(skinSp,ccp(baseW*0.5, baseH*0.5),13,"base_skin_46_tree_a",{anchorCcp=ccp(0.5,0.5),delay=0.15,scale=1,isblend=false,childNum=4})
        G_addOneEff(skinSp,ccp(baseW*0.5, baseH*0.5),13,"base_skin_46_tree_b",{anchorCcp=ccp(0.5,0.5),delay=0.15,scale=1,isblend=false,childNum=4})
        G_addOneEff(skinSp,ccp(baseW*0.5, baseH*0.5),13,"base_skin_46_tree_c",{anchorCcp=ccp(0.5,0.5),delay=0.15,scale=1,isblend=false,childNum=4})
        G_addOneEff(skinSp,ccp(baseW*0.5, baseH*0.5),13,"base_skin_46_tree_d",{anchorCcp=ccp(0.5,0.5),delay=0.15,scale=1,isblend=false,childNum=4})
        G_addOneEff(skinSp,ccp(baseW*0.5, baseH*0.5),13,"base_skin_46_tree_e",{anchorCcp=ccp(0.5,0.5),delay=0.15,scale=1,isblend=false,childNum=4})

        if is29==nil then
            -- 金球球
            G_addOneEff(skinSp,ccp(248.5, baseH-213.5),16,"base_skin_46_qa",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            G_addOneEff(skinSp,ccp(248.5, baseH-213.5),30,"base_skin_46_qb",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        else
            -- 7
            G_addOneEff(skinSp,ccp(248.5, baseH-208.5),11,"base_skin_46_tree_f",{anchorCcp=ccp(0.5,0.5),delay=0.15,scale=1,isblend=false,childNum=4})
            G_addOneEff(skinSp,ccp(248.5, baseH-213.5),30,"base_skin_46_qc",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end

        -- 水
        G_addOneEff(skinSp,ccp(205,baseH-295.5),10,"base_skin_46_water",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=2,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        -- 太阳板
        -- 位置1：209.5，309，图片播放顺序（0-14）
        -- 位置2：290.5，282.5，图片播放顺序（10-14-0-10）
        -- 位置3：336，246.5，图片播放顺序（5-14-0-5）
        G_addOneEff(skinSp,ccp(209.5, baseH-309),15,"base_skin_46_sun",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        local playTb={10,11,12,13,14,15,1,2,3,4,5,6,7,8,9}
        G_addOneEff(skinSp,ccp(290.5, baseH-282.5),15,"base_skin_46_sun",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}, playTb=playTb})
        local playTb={5,6,7,8,9,10,11,12,13,14,15,1,2,3,4}
        G_addOneEff(skinSp,ccp(336, baseH-246.5),15,"base_skin_46_sun",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}, playTb=playTb})
        -- 大厦流光从第0帧开始播放，位置：195，156
        G_addOneEff(skinSp,ccp(195, baseH-156),15,"base_skin_46_light_b",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        -- 侧面流光从第30帧开始播放，位置：118，270.5
        G_addOneEff(skinSp,ccp(118, baseH-270.5),10,"base_skin_46_light_a",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}})

        -- 飞机
        -- local function plane_bFun()
            G_addOneEff(skinSp,ccp(290.5, baseH-188.5),15,"base_skin_46_plane_l",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}})--, callBack=function()
        --             G_addOneEff(skinSp,ccp(baseW*0.5, baseH*0.5),17,"base_skin_46_plane_a",{isOne=true, anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=false,childNum=4, callBack=plane_bFun})
        --             G_addOneEff(skinSp,ccp(baseW*0.5, baseH*0.5),17,"base_skin_46_plane_b",{isOne=true, anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=false,childNum=4})
        --         end})
            G_addOneEff(skinSp,ccp(160.5, baseH-255),15,"base_skin_46_plane_r",{anchorCcp=ccp(0.5,0.5),delay=0.1,scale=1,isblend=true,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        -- end
        -- plane_bFun()
    

    end
end

function G_addMainBuildAnimateForSkin34(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_addMainBuildAnimateForSkin33(baseSp,posX,posY,scale,isMainBuild, true)
    end
end

function G_addMainBuildAnimateForSkin35(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin30")

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_20.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=scale,childNum=3})
        local bgW = G_getW(skinSp)
        local bgH = G_getH(skinSp)
        local effSpeed = 1/30
        -- 建筑上的线条
        local lineSp = G_addOneEff(skinSp, ccp(bgW/2,bgH/2), 9, "baseSkin48_lineEff_", {startIdx=0,scale=1,delay=0.1,childNum=1})
        G_setBlendFunc(lineSp, GL_SRC_ALPHA, GL_ONE)
        -- 三种颜色的灯光
        -- 绿色
        local lightGreen = G_addSp(skinSp,ccp(165.5,bgH-48.8),"baseSkin48_lightGreen.png",{noTouch=true,anchorCcp=ccp(0.5, 0),childNum=1})
        lightGreen:setScaleX(1)
        lightGreen:setScaleY(0.45)
        lightGreen:setRotation(187.9)

        local gScale1 = CCScaleTo:create(20*effSpeed, 1, 0.37) -- 19
        local gRotate1 = CCRotateTo:create(20*effSpeed, 175)
        local gSpawn1 = CCSpawn:createWithTwoActions(gScale1, gRotate1)
        local gScale2 = CCScaleTo:create(60*effSpeed, 1, 0.5) -- 79
        local gRotate2 = CCRotateTo:create(60*effSpeed, 135)
        local gSpawn2 = CCSpawn:createWithTwoActions(gScale2, gRotate2)
        local gScale3 = CCScaleTo:create(60*effSpeed, 1, 0.7) -- 139
        local gRotate3 = CCRotateTo:create(60*effSpeed, 175)
        local gSpawn3 = CCSpawn:createWithTwoActions(gScale3, gRotate3)
        local gScale4 = CCScaleTo:create(60*effSpeed, 1, 0.5) -- 199
        local gRotate4 = CCRotateTo:create(60*effSpeed, 215)
        local gSpawn4 = CCSpawn:createWithTwoActions(gScale4, gRotate4)
        local gScale5 = CCScaleTo:create(40*effSpeed, 1, 0.45) -- 239
        local gRotate5 = CCRotateTo:create(40*effSpeed, 188.6)
        local gSpawn5 = CCSpawn:createWithTwoActions(gScale5, gRotate5)

        local gSeq = G_getActionSequence({gSpawn1, gSpawn2, gSpawn3, gSpawn4, gSpawn5})
        lightGreen:runAction(CCRepeatForever:create(gSeq))
        G_setBlendFunc(lightGreen, GL_SRC_ALPHA, GL_ONE)

        -- 黄色
        local lightYellow = G_addSp(skinSp,ccp(193,bgH-58.5),"baseSkin48_lightYellow.png",{noTouch=true,anchorCcp=ccp(0.5, 0),childNum=1})
        lightYellow:setScaleX(1)
        lightYellow:setScaleY(0.47)
        lightYellow:setRotation(154.3)

        local yScale1 = CCScaleTo:create(30*effSpeed, 1, 0.5) -- 29
        local yRotate1 = CCRotateTo:create(30*effSpeed, 135)
        local ySpawn1 = CCSpawn:createWithTwoActions(yScale1, yRotate1)
        local yScale2 = CCScaleTo:create(60*effSpeed, 1, 0.7) -- 89
        local yRotate2 = CCRotateTo:create(60*effSpeed, 175)
        local ySpawn2 = CCSpawn:createWithTwoActions(yScale2, yRotate2)
        local yScale3 = CCScaleTo:create(60*effSpeed, 1, 0.5) -- 149
        local yRotate3 = CCRotateTo:create(60*effSpeed, 215)
        local ySpawn3 = CCSpawn:createWithTwoActions(yScale3, yRotate3)
        local yScale4 = CCScaleTo:create(60*effSpeed, 1, 0.37) -- 209
        local yRotate4 = CCRotateTo:create(60*effSpeed, 175)
        local ySpawn4 = CCSpawn:createWithTwoActions(yScale4, yRotate4)
        local yScale5 = CCScaleTo:create(30*effSpeed, 1, 0.47) -- 239
        local yRotate5 = CCRotateTo:create(30*effSpeed, 155)
        local ySpawn5 = CCSpawn:createWithTwoActions(yScale5, yRotate5)

        local ySeq = G_getActionSequence({ySpawn1, ySpawn2, ySpawn3, ySpawn4, ySpawn5})
        lightYellow:runAction(CCRepeatForever:create(ySeq))
        G_setBlendFunc(lightYellow, GL_SRC_ALPHA, GL_ONE)

        -- 紫色
        local lightPurple = G_addSp(skinSp,ccp(220.3,bgH-74.3),"baseSkin48_lightPurple.png",{noTouch=true,anchorCcp=ccp(0.5, 0),childNum=1})
        lightPurple:setScaleX(1)
        lightPurple:setScaleY(0.48)
        lightPurple:setRotation(141)

        local pScale1 = CCScaleTo:create(10*effSpeed, 1, 0.5) -- 9
        local pRotate1 = CCRotateTo:create(10*effSpeed, 135)
        local pSpawn1 = CCSpawn:createWithTwoActions(pScale1, pRotate1)
        local pScale2 = CCScaleTo:create(60*effSpeed, 1, 0.7) -- 69
        local pRotate2 = CCRotateTo:create(60*effSpeed, 175)
        local pSpawn2 = CCSpawn:createWithTwoActions(pScale2, pRotate2)
        local pScale3 = CCScaleTo:create(60*effSpeed, 1, 0.5) -- 129
        local pRotate3 = CCRotateTo:create(60*effSpeed, 215)
        local pSpawn3 = CCSpawn:createWithTwoActions(pScale3, pRotate3)
        local pScale4 = CCScaleTo:create(60*effSpeed, 1, 0.37) -- 189
        local pRotate4 = CCRotateTo:create(60*effSpeed, 175)
        local pSpawn4 = CCSpawn:createWithTwoActions(pScale4, pRotate4)
        local pScale5 = CCScaleTo:create(30*effSpeed, 1, 0.48) -- 239
        local pRotate5 = CCRotateTo:create(30*effSpeed, 141.7)
        local pSpawn5 = CCSpawn:createWithTwoActions(pScale5, pRotate5)

        local pSeq = G_getActionSequence({pSpawn1, pSpawn2, pSpawn3, pSpawn4, pSpawn5})
        lightPurple:runAction(CCRepeatForever:create(pSeq))
        G_setBlendFunc(lightPurple, GL_SRC_ALPHA, GL_ONE)

        -- 半块房顶
        G_addSp(skinSp,ccp(bgW/2,bgH/2),"baseSkin48_buildTop.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=1,childNum=2})
        -- 计分板
        G_addOneEff(skinSp, ccp(bgW/2,bgH/2), 9, "baseSkin48_boardEff_", {startIdx=0,scale=1,delay=0.1,isblend=false,childNum=1})
        -- 球
        local ballSp = G_addOneEff(skinSp, ccp(bgW/2,bgH/2), 9, "baseSkin48_ballEff_", {startIdx=0,scale=1,delay=0.1,isblend=false,childNum=4})
        -- 球表面的烟雾
        local smokeSp = G_addOneEff(ballSp, ccp(G_getW(ballSp)/2,G_getH(ballSp) - 37), 9, "baseSkin48_ballSmoke_", {startIdx=0,scale=1,delay=0.1,childNum=1})
        G_setBlendFunc(smokeSp, GL_SRC_ALPHA, GL_ONE)
        -- 球底下的圈
        local ringSp = G_addSp(skinSp,ccp(bgW/2,bgH/2),"baseSkin48_ballRing.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=0.85,childNum=3})
        ringSp:runAction(CCRepeatForever:create(G_getActionSequence({CCScaleTo:create(1, 1), CCScaleTo:create(1, 0.85)})))
        -- 旗子
        G_addOneEff(skinSp, ccp(bgW/2,bgH/2), 11, "baseSkin48_flagEff_", {startIdx=0,scale=1,delay=0.1,isblend=false,childNum=1})
        -- 探照灯
        local spotlightSp = G_addSp(skinSp,ccp(bgW/2,bgH/2),"baseSkin48_buildLight.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=1,childNum=3})
        -- 蓝色探照灯灯光
        local lightB1 = G_addOneEff(skinSp, ccp(118, bgH-20), 6, "baseSkin48_lightEff_", {startIdx=0,scale=2,delay=0.1,childNum=5,anchorCcp=ccp(0.5, 0)})
        lightB1:setScaleX(0.4)
        lightB1:setScaleY(0.1)
        lightB1:setRotation(125)
        G_setBlendFunc(lightB1, GL_SRC_ALPHA, GL_ONE)

        local lightB2 = G_addOneEff(skinSp, ccp(47, bgH-60.5), 6, "baseSkin48_lightEff_", {startIdx=0,scale=2,delay=0.1,childNum=5,anchorCcp=ccp(0.5, 0)})
        lightB2:setScaleX(0.7)
        lightB2:setScaleY(0.45)
        lightB2:setRotation(75)
        G_setBlendFunc(lightB2, GL_SRC_ALPHA, GL_ONE)

        local lightB3 = G_addOneEff(skinSp, ccp(271, bgH-99.5), 6, "baseSkin48_lightEff_", {startIdx=0,scale=2,delay=0.1,childNum=5,anchorCcp=ccp(0.5, 0)})
        lightB3:setScaleX(0.7)
        lightB3:setScaleY(0.45)
        lightB3:setRotation(-60)
        G_setBlendFunc(lightB3, GL_SRC_ALPHA, GL_ONE)

        local lightB4 = G_addOneEff(skinSp, ccp(196.5, bgH-139.5), 6, "baseSkin48_lightEff_", {startIdx=0,scale=2,delay=0.1,childNum=5,anchorCcp=ccp(0.5, 0)})
        lightB4:setScaleX(0.7)
        lightB4:setScaleY(0.45)
        lightB4:setRotation(-25)
        G_setBlendFunc(lightB4, GL_SRC_ALPHA, GL_ONE)

        -- 雕像
        G_addSp(skinSp,ccp(bgW/2,bgH/2),"baseSkin48_buildStatue.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=1,childNum=3})
        local statueLightSp = G_addSp(skinSp,ccp(bgW/2,bgH/2),"baseSkin48_statueLight.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=1,childNum=4, opacity=0})
        statueLightSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeIn:create(1), CCFadeOut:create(1)})))
        G_setBlendFunc(statueLightSp, GL_SRC_ALPHA, GL_ONE)
        -- 红光
        -- G_addSp(skinSp,ccp(bgW/2,bgH/2),"baseSkin48_lightRed.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=1,childNum=1})
        -- 左侧小电视
        G_addOneEff(skinSp, ccp(bgW/2-35,bgH/2), 9, "baseSkin48_tvEff_", {startIdx=0,scale=1,delay=0.1,isblend=false,childNum=2})
        -- 右侧小电视
        G_addOneEff(skinSp, ccp(bgW/2,bgH/2), 20, "baseSkin48_tvEff_", {startIdx=11,scale=1,delay=0.1,isblend=false,childNum=2})

    end
end

function G_addMainBuildAnimateForSkin36(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin31")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_21.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),scale=scale,childNum=3})
        local bgW = G_getW(skinSp)
        local bgH = G_getH(skinSp)

        local mainSp = G_addSp(skinSp,ccp(0,0),"baseSkin49_daiji1.png",{anchorCcp=ccp(0,0),noTouch=true})
        local anim1 = G_getImageSequenceAnimate("baseSkin49_daiji",1,12,1/6)
        local anim2 = G_getImageSequenceAnimate("baseSkin49_kaihuo",1,15,0.2)
        local anim3 = G_getImageSequenceAnimate("baseSkin49_daiji",1,12,0.25)
        local acArr1 = G_getActionSequence({anim1,anim2,anim3})
        local mainRep = CCRepeatForever:create(acArr1)
        mainSp:runAction(mainRep)


        local fogSp = G_addSp(skinSp,ccp(0,0),"baseSkin49_fog1.png",{anchorCcp=ccp(0,0),noTouch=true})
        fogSp:setOpacity(0)
        local fogDel1 = CCDelayTime:create(2.16)
        local fogShow = CCFadeIn:create(0)
        local fogAnim = G_getImageSequenceAnimate("baseSkin49_fog",1,10,0.1)
        local fogHide = CCFadeOut:create(0)
        local fogDel2 = CCDelayTime:create(4.84)
        local acArr2 = G_getActionSequence({fogDel1,fogShow,fogAnim,fogHide,fogDel2})
        local fogRep = CCRepeatForever:create(acArr2)
        fogSp:runAction(fogRep)

        local jxbSp = G_addSp(skinSp,ccp(0,0),"baseSkin49_jxb1.png",{anchorCcp=ccp(0,0),noTouch=true})
        jxbSp:setOpacity(0)
        local jxbDel1 = CCDelayTime:create(3.9)
        local jxbShow = CCFadeIn:create(0)
        local jxbAnim = G_getImageSequenceAnimate("baseSkin49_jxb",1,6,0.1)
        local jxbHide = CCFadeOut:create(0)
        local jxbDel2 = CCDelayTime:create(3.5)
        local acArr3 = G_getActionSequence({jxbDel1,jxbShow,jxbAnim,jxbHide,jxbDel2})
        local jxbRep = CCRepeatForever:create(acArr3)
        jxbSp:runAction(jxbRep)

        local yhSp = G_addSp(skinSp,ccp(bgW/2,-150),"baseSkin49_yanhua1.png",{anchorCcp=ccp(0.5,0),noTouch=true})
        yhSp:setOpacity(0)
        local yhDel1 = CCDelayTime:create(4)
        local yhShow = CCFadeIn:create(0)
        local yhAnim = G_getImageSequenceAnimate("baseSkin49_yanhua",1,10,0.2)
        local yhHide = CCFadeOut:create(0)
        local yhDel2 = CCDelayTime:create(2)
        local acArr4 = G_getActionSequence({yhDel1,yhShow,yhAnim,yhHide,yhDel2})
        local yhRep = CCRepeatForever:create(acArr4)
        yhSp:runAction(yhRep)

        local hlbsSp = G_addSp(skinSp,ccp(0,0),"baseSkin49_hlbs1.png",{anchorCcp=ccp(0,0),noTouch=true})
        local hlbsAnim = G_getImageSequenceAnimate("baseSkin49_hlbs",1,12,1/6)
        local hlbsHide = CCFadeOut:create(0)
        local hlbsDel = CCDelayTime:create(3)
        local hlbsShow = CCFadeIn:create(0)
        local hlbsAnim2 = G_getImageSequenceAnimate("baseSkin49_hlbs",1,12,0.25)
        local acArr5 = G_getActionSequence({hlbsAnim,hlbsHide,hlbsDel,hlbsShow,hlbsAnim2})
        local hlbsRep = CCRepeatForever:create(acArr5)
        hlbsSp:runAction(hlbsRep)

        local faceSp = G_addSp(skinSp,ccp(0,0),"baseSkin49_face1.png",{anchorCcp=ccp(0,0),noTouch=true})
        local faceAnim = G_getImageSequenceAnimate("baseSkin49_face",1,12,1/6)
        local faceHide = CCFadeOut:create(0)
        local faceDel = CCDelayTime:create(3)
        local faceShow = CCFadeIn:create(0)
        local faceAnim2 = G_getImageSequenceAnimate("baseSkin49_face",1,12,0.25)
        local acArr6 = G_getActionSequence({faceAnim,faceHide,faceDel,faceShow,faceAnim2})
        local faceRep = CCRepeatForever:create(acArr6)
        faceSp:runAction(faceRep)

        local khPosTb = {
            ccp(113,bgH+48),
            ccp(225,bgH+47),
            ccp(185,bgH+60),
            ccp(173,bgH+58),
            ccp(152,bgH+48),
            ccp(204,bgH+50),
        }
        local khRotTb = {-25,-25,0,0,-15,-15}
        local khSXTb = {1,-1,-1,1,1,-1}
        local khStartTb = {3.9,3.9,4.33,4.4,4.53,4.53}
        for i=1,6,1 do
            local khEff = G_addSp(skinSp,khPosTb[i],"baseSkin49_khEff1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
            khEff:setScaleX(khSXTb[i])
            khEff:setRotation(khRotTb[i])
            khEff:setOpacity(0)
            local khDel1 = CCDelayTime:create(khStartTb[i])
            local khShow = CCFadeIn:create(0)
            local khAnim = G_getImageSequenceAnimate("baseSkin49_khEff",1,10,0.1)
            local khHide = CCFadeOut:create(0)
            local khDel2 = CCDelayTime:create(7-khStartTb[i])
            local khArr = G_getActionSequence({khDel1,khShow,khAnim,khHide,khDel2})
            local khRep = CCRepeatForever:create(khArr)
            khEff:runAction(khRep)
        end

        local chest = G_addSp(skinSp,ccp(0,0),"baseSkin49_chest.png",{anchorCcp=ccp(0,0),noTouch=true})
        chest:setOpacity(0)
        local chestDel = CCDelayTime:create(3.7)
        local chestFade1 = CCFadeIn:create(0.2)
        local chestFade2 = CCFadeOut:create(0.3)
        local chestFade3 = CCFadeIn:create(0.1)
        local chestFade4 = CCFadeOut:create(0.5)
        local chestDel2 = CCDelayTime:create(3.2)
        local chestArr = G_getActionSequence({chestDel,chestFade1,chestFade2,chestFade3,chestFade4,chestDel2})
        local chestRep = CCRepeatForever:create(chestArr)
        chest:runAction(chestRep)

        local door = G_addSp(skinSp,ccp(0,0),"baseSkin49_door.png",{anchorCcp=ccp(0,0),noTouch=true})
        door:setOpacity(255*0.15)
        local doorFade1 = CCFadeTo:create(1,255*0.5)
        local doorFade2 = CCFadeTo:create(1,255*0.15)
        local doorSeq = CCSequence:createWithTwoActions(doorFade1,doorFade2)
        local doorRep = CCRepeatForever:create(doorSeq)
        door:runAction(doorRep)
        
        local dz1 = G_addSp(skinSp,ccp(95,bgH-249),"baseSkin49_ground.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        dz1:setOpacity(255*0.33)
        local dz1Fade1 = CCFadeTo:create(0.5,255*0.65)
        local dz1Fade2 = CCFadeTo:create(1,0)
        local dz1Fade3 = CCFadeTo:create(0.5,255*0.32)
        local dz1Seq = G_getActionSequence({dz1Fade1,dz1Fade2,dz1Fade3})
        local dz1Rep = CCRepeatForever:create(dz1Seq)
        dz1:runAction(dz1Rep)
        local dz2 = G_addSp(skinSp,ccp(218,bgH-305),"baseSkin49_ground.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        dz2:setOpacity(0)
        local dz2Fade1 = CCFadeTo:create(1,255)
        local dz2Fade2 = CCFadeTo:create(1,0)
        local dz2Seq = G_getActionSequence({dz2Fade1,dz2Fade2})
        local dz2Rep = CCRepeatForever:create(dz2Seq)
        dz2:runAction(dz2Rep)
        local dz3 = G_addSp(skinSp,ccp(358,bgH-234),"baseSkin49_ground.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        dz3:setOpacity(255*0.33)
        local dz3Fade1 = CCFadeTo:create(0.5,0)
        local dz3Fade2 = CCFadeTo:create(1,255*0.65)
        local dz3Fade3 = CCFadeTo:create(0.5,255*0.35)
        local dz3Seq = G_getActionSequence({dz3Fade1,dz3Fade2,dz3Fade3})
        local dz3Rep = CCRepeatForever:create(dz3Seq)
        dz3:runAction(dz3Rep)

        local rabbit = G_addSp(skinSp,ccp(80,200),"baseSkin49_rabbit1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local rabbitEff = G_addSp(rabbit,ccp(0,0),"baseSkin49_rabbitEff1.png",{anchorCcp=ccp(0,0),noTouch=true})
        rabbitEff:setOpacity(25.5)
        local rabbitMove1 = CCMoveTo:create(0.83,ccp(186,bgH-220))
        local rabbitMove2 = CCMoveTo:create(0.83,ccp(330,bgH-210))
        local rabbitMove3 = CCMoveTo:create(0.84,ccp(412,bgH-168))
        local rabbitMove4 = CCMoveTo:create(0.83,ccp(368,bgH-118))
        local rabbitMove5 = CCMoveTo:create(0.83,ccp(285,bgH-100))
        local rabbitMove6 = CCMoveTo:create(0.84,ccp(175,bgH-99))
        local rabbitMove7 = CCMoveTo:create(0.83,ccp(97,bgH-113))
        local rabbitMove8 = CCMoveTo:create(0.83,ccp(40,bgH-140))
        local rabbitMove9 = CCMoveTo:create(0.84,ccp(35,bgH-173))
        local rabbitMove10 = CCMoveTo:create(0.5,ccp(80,bgH-200))
        local rabbitMoveSeq = G_getActionSequence({rabbitMove1,rabbitMove2,rabbitMove3,rabbitMove4,rabbitMove5,rabbitMove6,rabbitMove7,rabbitMove8,rabbitMove9,rabbitMove10})
        local rabbitAnim = G_getImageSequenceAnimate("baseSkin49_rabbit",1,12,1/6)
        local rabbitSpw = CCSpawn:createWithTwoActions(rabbitMoveSeq,rabbitAnim)
        local rabbitRep = CCRepeatForever:create(rabbitSpw)
        rabbit:runAction(rabbitRep)

        local rabbitEffOp1 = CCFadeTo:create(0.83,255)
        local rabbitEffOp2 = CCFadeTo:create(0.83,25.5)
        local rabbitEffOp3 = CCFadeTo:create(0.84,255)
        local rabbitEffOp4 = CCFadeTo:create(0.83,25.5)
        local rabbitEffOp5 = CCFadeTo:create(0.83,255)
        local rabbitEffOp6 = CCFadeTo:create(0.84,25.5)
        local rabbitEffOp7 = CCFadeTo:create(0.83,255)
        local rabbitEffOp8 = CCFadeTo:create(0.83,25.5)
        local rabbitEffOp9 = CCFadeTo:create(0.84,255)
        local rabbitEffOp10 = CCFadeTo:create(0.5,25.5)
        local rabbitEffSeq = G_getActionSequence({rabbitEffOp1,rabbitEffOp2,rabbitEffOp3,rabbitEffOp4,rabbitEffOp5,rabbitEffOp6,rabbitEffOp7,rabbitEffOp8,rabbitEffOp9,rabbitEffOp10})
        local rabbitEffAnim = G_getImageSequenceAnimate("baseSkin49_rabbitEff",1,12,1/6)
        local rabbitEffSpw = CCSpawn:createWithTwoActions(rabbitEffSeq,rabbitEffAnim)
        local rabbitEffRep = CCRepeatForever:create(rabbitEffSpw)
        rabbitEff:runAction(rabbitEffRep)
    end
end

function G_addMainBuildAnimateForSkin37(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin32")
        -- print("aaa"..nil)

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_22.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        G_addSp(skinSp,ccp(0,0),"baseSkin50_mainBuilding.png",{noTouch=true})

        --樱花落
        local yhl = G_addOneEff(skinSp,ccp(0,0),10,"baseSkin50_yhl",{blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0,0)})
        
        --樱花落glow
        local yhlGlow = G_addSp(skinSp,ccp(0,0),"baseSkin50_yhlGlow.png",{noTouch=true})
        
        yhlGlow:setOpacity(127)
        local yhlFade1 = CCFadeTo:create(1,255)
        local yhlFade2 = CCFadeTo:create(1,127)
        local yhlSeq = CCSequence:createWithTwoActions(yhlFade1,yhlFade2)
        local yhlRep = CCRepeatForever:create(yhlSeq)
        yhlGlow:runAction(yhlRep)

        G_addSp(skinSp,ccp(0,0),"baseSkin50_yhs.png",{noTouch=true})

        --玫瑰花开
        local bloom = G_addSp(skinSp,ccp(0,0),"baseSkin50_bloom1.png",{noTouch=true})
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        bloom:setBlendFunc(blendFunc)
        bloom:setOpacity(0)
        local bloomWait = CCDelayTime:create(1.5)
        local bloomShow = CCCallFunc:create(function ()
            bloom:setOpacity(255)
        end)
        local bloomAnim = G_getImageSequenceAnimate("baseSkin50_bloom",1,10,0.1,false)
        local bloomHide = CCFadeOut:create(1)
        local bloomWait2 = CCDelayTime:create(0.5)
        local bloomSeq = G_getActionSequence({bloomWait,bloomShow,bloomAnim,bloomHide,bloomWait2})
        local bloomRep = CCRepeatForever:create(bloomSeq)
        bloom:runAction(bloomRep)


        --花粒子
        local hlz = G_addSp(skinSp,ccp(0,0),"baseSkin50_hlz_1.png",{noTouch=true})
        hlz:setOpacity(0)
        local hlzWait = CCDelayTime:create(2)
        local hlzShow = CCCallFunc:create(function ()
            hlz:setOpacity(255)
        end)
        local hlzAnim = G_getImageSequenceAnimate("baseSkin50_hlz_",1,10,0.1,false)
        local hlzHide = CCCallFunc:create(function ()
            hlz:setOpacity(0)
        end)
        local hlzWait2 = CCDelayTime:create(1)
        local hlzSeq = G_getActionSequence({hlzWait,hlzShow,hlzAnim,hlzHide,hlzWait2})
        local hlzRep = CCRepeatForever:create(hlzSeq)
        hlz:runAction(hlzRep)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        hlz:setBlendFunc(blendFunc)

        --柱子
        local zz1 = G_addSp(skinSp,ccp(0,0),"baseSkin50_zz1.png",{noTouch=true})
        local zz2 = G_addSp(skinSp,ccp(0,0),"baseSkin50_zz2.png",{noTouch=true})
        local zz3 = G_addSp(skinSp,ccp(0,0),"baseSkin50_zz3.png",{noTouch=true})

        local z1a1 = CCMoveTo:create(0.5,ccp(0,-2.5))
        local z1a2 = CCMoveTo:create(1,ccp(0,2.5))
        local z1a3 = CCMoveTo:create(0.5,ccp(0,0))
        local z1Seq = G_getActionSequence({z1a1,z1a2,z1a3})
        local z1Rep = CCRepeatForever:create(z1Seq)
        zz1:runAction(z1Rep)

        local z2a1 = CCMoveTo:create(1,ccp(0,-2.5))
        local z2a2 = CCMoveTo:create(1,ccp(0,2.5))
        local z2Seq = CCSequence:createWithTwoActions(z2a1,z2a2)
        local z2Rep = CCRepeatForever:create(z2Seq)
        zz2:runAction(z2Rep)

        local z3a1 = CCMoveTo:create(0.5,ccp(0,2.5))
        local z3a2 = CCMoveTo:create(1,ccp(0,-2.5))
        local z3a3 = CCMoveTo:create(0.5,ccp(0,0))
        local z3Seq = G_getActionSequence({z3a1,z3a2,z3a3})
        local z3Rep = CCRepeatForever:create(z3Seq)
        zz3:runAction(z3Rep)
        
        G_addOneEff(skinSp,ccp(0,0),10,"baseSkin50_gz1_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0,0)})
        G_addOneEff(skinSp,ccp(0,0),10,"baseSkin50_gz2_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0,0)})
        G_addOneEff(skinSp,ccp(0,0),10,"baseSkin50_gz3_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0,0)})
        

        --底座glow
        local dzGlow = G_addSp(skinSp,ccp(0,0),"baseSkin50_dzGlow.png",{noTouch=true})
        dzGlow:setOpacity(78)
        local dzGlowFade1 = CCFadeTo:create(0.66,255)
        local dzGlowFade2 = CCFadeTo:create(0.67,78)
        local dzGlowSeq = CCSequence:createWithTwoActions(dzGlowFade1,dzGlowFade2)
        local dzGlowRep = CCRepeatForever:create(dzGlowSeq)
        dzGlow:runAction(dzGlowRep)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        dzGlow:setBlendFunc(blendFunc)

        --小光柱
        G_addOneEff(skinSp,ccp(49.5,117),10,"baseSkin50_xgz",{anchorCcp=ccp(0.5,0.5),isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE},playTb={2,3,4,5,6,7,8,9,10,1}})
        G_addOneEff(skinSp,ccp(83,116.5),10,"baseSkin50_xgz",{anchorCcp=ccp(0.5,0.5),isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE},playTb={8,9,10,1,2,3,4,5,6,7}})
        G_addOneEff(skinSp,ccp(125.5,98),10,"baseSkin50_xgz",{anchorCcp=ccp(0.5,0.5),isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE},playTb={5,6,7,8,9,10,1,2,3,4}})
        G_addOneEff(skinSp,ccp(172,74.5),10,"baseSkin50_xgz",{anchorCcp=ccp(0.5,0.5),isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE},playTb={4,5,6,7,8,9,10,1,2,3}})
        G_addOneEff(skinSp,ccp(203.5,44),10,"baseSkin50_xgz",{anchorCcp=ccp(0.5,0.5),isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE},playTb={6,7,8,9,10,1,2,3,4,5}})
        G_addOneEff(skinSp,ccp(290,87.5),10,"baseSkin50_xgz",{anchorCcp=ccp(0.5,0.5),isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE},playTb={1,2,3,4,5,6,7,8,9,10}})

        G_addSp(skinSp,ccp(0,0),"baseSkin50_twds.png",{noTouch=true})
        
        --树叶
        local syGlow = G_addSp(skinSp,ccp(0,0),"baseSkin50_syGlow.png",{noTouch=true})
        syGlow:setOpacity(0)
        local syGlowWait = CCDelayTime:create(0.83)
        local syGlowShow = CCFadeIn:create(0.67)
        local syGlowHide = CCFadeOut:create(0.83)
        local syGlowWait2 = CCDelayTime:create(1.67)
        local syGlowSeq = G_getActionSequence({syGlowWait,syGlowShow,syGlowHide,syGlowWait2})
        local syGlowRep = CCRepeatForever:create(syGlowSeq)
        syGlow:runAction(syGlowRep)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        syGlow:setBlendFunc(blendFunc)
        
        local leaf = G_addSp(skinSp,ccp(0,0),"baseSkin50_leaf1.png",{noTouch=true})
        leaf:setOpacity(0)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        leaf:setBlendFunc(blendFunc)
        local leafWait = CCDelayTime:create(0.5)
        local leafShow = CCCallFunc:create(function ()
            leaf:setOpacity(255)
        end)
        local leafAnim = G_getImageSequenceAnimate("baseSkin50_leaf",1,10,0.1,false)
        local leafHide = CCFadeOut:create(1)
        local leafWait2 = CCDelayTime:create(1.5)
        local leafSeq = G_getActionSequence({leafWait,leafShow,leafAnim,leafHide,leafWait2})
        local leafRep = CCRepeatForever:create(leafSeq)
        leaf:runAction(leafRep)
    end
end

-- 2023年复活节基地皮肤
function G_addMainBuildAnimateForSkin38(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin33")

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_23.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})

        -- 彩虹
        local rainbowFrame,animation
        local animArr=CCArray:create()
        for i=0, 9, 1 do
            rainbowFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("baseSkin51_rainbowEff_"..i..".png")
            if rainbowFrame then
               animArr:addObject(rainbowFrame)
            end
        end
        local sp1 = CCSprite:createWithSpriteFrameName("baseSkin51_rainbowEff_0.png")
        sp1:setAnchorPoint(ccp(0.5, 0.5))
        sp1:setPosition(ccp(G_getW(skinSp)/2, G_getH(skinSp)/2))

        G_setBlendFunc(sp1, GL_SRC_ALPHA,GL_ONE)
        skinSp:addChild(sp1, 1)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.1)

        local function showAction()
            sp1:setOpacity(255)
        end

        local function callbackFun( ... )
            sp1:setOpacity(0)
            -- 彩虹循环的动画
            local playTb={1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
            local repeatSp = G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),50,"baseSkin51_rainbow2Eff_",{playTb=playTb, startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,anchorCcp=ccp(0.5,0.5),childNum=2})
            repeatSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(4), CCFadeOut:create(1)})))
        end
        local animate=CCAnimate:create(animation)
        local sArr =CCArray:create()
        sArr:addObject(CCCallFunc:create(showAction))
        sArr:addObject(animate)
        sArr:addObject(CCCallFunc:create(callbackFun))
        sArr:addObject(CCDelayTime:create(5))
        local seq = CCSequence:create(sArr)
        sp1:runAction(CCRepeatForever:create(seq))

        -- 金蛋
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),9,"baseSkin51_eggGoldEff_",{startIdx=0,isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5)})
        -- 旗子
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),9,"baseSkin51_flagEff_",{startIdx=0,isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5), childNum=3})
        -- 蛋光
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),9,"baseSkin51_eggLightEff_",{startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5)})
    end
end

-- 2023年儿童节基地皮肤
function G_addMainBuildAnimateForSkin39(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin34")

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_24.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local treeStartIdx = {0, 1}
        local waterBubblePos = {
            ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),
            ccp(180, G_getH(skinSp) - 280)
        }
        local waterBubbleScale = {1, 0.5}
        local effSpeed = 1/30
        for i = 1, 2, 1 do
            -- 环
            local ringSp = G_addSp(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),"baseSkin52_ring"..i..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
            -- 树
            local treeSp = G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),12,"baseSkin52_tree"..i.."Eff_",{delay=2/(12+(1-treeStartIdx[i])) ,startIdx=treeStartIdx[i], isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5)})
            -- 水泡
            local waterBubbleSp = G_addOneEff(skinSp,waterBubblePos[i],9,"baseSkin52_water3Eff_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false, childNum=3,anchorCcp=ccp(0.5,0.5),scale=waterBubbleScale[i]})
        end
        -- 气球1
        local balloon1 = G_addSp(skinSp,ccp(178.5, G_getH(skinSp)-159.5),"baseSkin52_balloon1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        balloon1:runAction(CCRepeatForever:create(G_getActionSequence({
            CCMoveTo:create(30*effSpeed, ccp(178.5, G_getH(skinSp)-164.5)),
            CCMoveTo:create(30*effSpeed, ccp(178.5, G_getH(skinSp)-159.5)),
        })))
        -- 气球2
        local balloon2 = G_addSp(skinSp,ccp(178.5, G_getH(skinSp)-163.2),"baseSkin52_balloon2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        balloon2:runAction(CCRepeatForever:create(G_getActionSequence({
            CCMoveTo:create(10*effSpeed, ccp(178.5, G_getH(skinSp)-164.5)),
            CCMoveTo:create(30*effSpeed, ccp(178.5, G_getH(skinSp)-159.5)),
            CCMoveTo:create(20*effSpeed, ccp(178.5, G_getH(skinSp)-163.2))
        })))
        -- logo
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),6,"baseSkin52_logoEff_",{delay=1/7 ,startIdx=0, isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5),childNum=3})
        -- logo光晕
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),9,"baseSkin52_logo1Eff_",{delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5),childNum=4})
        -- 水面特效
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),9,"baseSkin52_water2Eff_",{delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5),childNum=1})
        -- 水面上层特效
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),9,"baseSkin52_water1Eff_",{delay=0.1 ,startIdx=0, isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5),childNum=2})
        -- 海豚动画
        local animArr=CCArray:create()
        for i=0, 30, 1 do
            local dolphinFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("baseSkin52_dolphinEff_"..i..".png")
            if dolphinFrame then
               animArr:addObject(dolphinFrame)
            end
        end
        local dolphinSp = CCSprite:createWithSpriteFrameName("baseSkin52_dolphinEff_0.png")
        dolphinSp:setAnchorPoint(ccp(0.5, 0.5))
        dolphinSp:setPosition(ccp(G_getW(skinSp)/2, G_getH(skinSp)/2))
        skinSp:addChild(dolphinSp, 3)
        local animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(4/31)

        local animate=CCAnimate:create(animation)
        local sArr =CCArray:create()
        sArr:addObject(animate)
        sArr:addObject(CCDelayTime:create(4))
        local seq = CCSequence:create(sArr)
        dolphinSp:runAction(CCRepeatForever:create(seq))

        -- 水特效
        local timeDelay = {90*effSpeed, 105*effSpeed}
        for i = 1, 2, 1 do
            local animArrW=CCArray:create()
            for ii=0, 9, 1 do
                local waterFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("baseSkin52_water"..(i+3).."Eff_"..ii..".png")
                if waterFrame then
                    animArrW:addObject(waterFrame)
                end
            end
            local waterSp = CCSprite:createWithSpriteFrameName("baseSkin52_water"..(i+3).."Eff_0.png")
            waterSp:setAnchorPoint(ccp(0.5, 0.5))
            waterSp:setPosition(ccp(G_getW(skinSp)/2, G_getH(skinSp)/2))
            waterSp:setOpacity(0)
            G_setBlendFunc(waterSp, GL_SRC_ALPHA,GL_ONE)
            skinSp:addChild(waterSp, 5)
            local animation=CCAnimation:createWithSpriteFrames(animArrW)
            animation:setDelayPerUnit(0.1)

            local function showWater()
                waterSp:setOpacity(255)
            end
            local function hideWater()
                waterSp:setOpacity(0)
            end
            local animate=CCAnimate:create(animation)
            local sArr =CCArray:create()
            sArr:addObject(CCDelayTime:create(timeDelay[i]))
            sArr:addObject(CCCallFunc:create(showWater))
            sArr:addObject(animate)
            sArr:addObject(CCCallFunc:create(hideWater))
            sArr:addObject(CCDelayTime:create(8-timeDelay[i]-1))
            local seq = CCSequence:create(sArr)
            waterSp:runAction(CCRepeatForever:create(seq))
        end

        -- 彩虹
        local animArrR=CCArray:create()
        for i=0, 9, 1 do
            local rainbowFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("baseSkin52_rainbowEff_"..i..".png")
            if rainbowFrame then
                animArrR:addObject(rainbowFrame)
            end
        end
        local rainbowSp = CCSprite:createWithSpriteFrameName("baseSkin52_rainbowEff_0.png")
        rainbowSp:setAnchorPoint(ccp(0.5, 0.5))
        rainbowSp:setPosition(ccp(G_getW(skinSp)/2, G_getH(skinSp)/2))
        G_setBlendFunc(rainbowSp, GL_SRC_ALPHA,GL_ONE)
        skinSp:addChild(rainbowSp, 5)
        local animationR=CCAnimation:createWithSpriteFrames(animArrR)
        animationR:setDelayPerUnit(0.1)

        local function showRainbow()
            rainbowSp:setOpacity(255)
        end

        local animateR=CCAnimate:create(animationR)
        local sArrR =CCArray:create()
        sArrR:addObject(CCDelayTime:create(112*effSpeed))
        sArrR:addObject(CCCallFunc:create(showRainbow))
        sArrR:addObject(animateR)
        sArrR:addObject(CCFadeOut:create((200-141)*effSpeed))
        sArrR:addObject(CCDelayTime:create(40*effSpeed))
        local seqR = CCSequence:create(sArrR)
        rainbowSp:runAction(CCRepeatForever:create(seqR))

        -- 射灯
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),11,"baseSkin52_lightEff_",{delay=2/12 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5),childNum=4})
        -- 射灯光
        local lightShowCfg = {
            -- 位置, scaleX, scaleY, 初始角度, 动画需要旋转的角度table
            {ccp(132, G_getH(skinSp)-196), 1, 1, 105, {50, 105}},
            {ccp(138, G_getH(skinSp)-227), 0.55, 0.8, 55, {30, 55}},
            {ccp(197.5, G_getH(skinSp)-229.5), 0.55, 0.8, -30, {-15, -30}},
            {ccp(229, G_getH(skinSp)-208), 1, 1, -75, {-25, -75}},
        }
        for i = 1, 4, 1 do
            local lightSp = G_addSp(skinSp,lightShowCfg[i][1],"baseSkin52_light.png",{anchorCcp=ccp(0.5,0.13),noTouch=true,childNum=4})
            G_setBlendFunc(lightSp, GL_SRC_ALPHA,GL_ONE)
            lightSp:setScaleX(lightShowCfg[i][2])
            lightSp:setScaleY(lightShowCfg[i][3])
            lightSp:setRotation(lightShowCfg[i][4])
            lightSp:setOpacity(0)

            local roTb = lightShowCfg[i][5]
            local actionTb = {CCDelayTime:create(3)}
            local opacityTb = {0.5, 0}
            for k, v in pairs(roTb) do
                local effectArr=CCArray:create()
                effectArr:addObject(CCFadeTo:create(1, opacityTb[k]*255))
                effectArr:addObject(CCRotateTo:create(1, v))
                local spawn=CCSpawn:create(effectArr)
                
                table.insert(actionTb, spawn)
            end
            table.insert(actionTb, CCDelayTime:create(3))
            
            lightSp:runAction(CCRepeatForever:create(G_getActionSequence(actionTb)))
        end
    end
end
--2023 夏日活动组基地皮肤 皮肤id 53
function G_addMainBuildAnimateForSkin53(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin35")
        local floor = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_25.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local skinSp = G_addSp(floor,ccp(G_getH(floor) / 2,G_getW(floor)/ 2),"mainBuild_forSkin_25.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local SH = G_getH(skinSp)
        floor:setOpacity(255)
        if isMainBuild then
            floor:setOpacity(0)
        end
        local action0 = G_getImageSequenceAnimate("baseSkin53_eff_dj", 0, 9, 0.15)
        local action1 = G_getImageSequenceAnimate("baseSkin53_eff_dj", 0, 9, 0.15)
        local action2 = G_getImageSequenceAnimate("baseSkin53_eff_dj", 10, 14, 0.2)
        local action3 = G_getImageSequenceAnimate("baseSkin53_eff_dj", 15, 21, 0.2)
        local action4 = G_getImageSequenceAnimate("baseSkin53_eff_dj", 22, 24, 0.2)

        local function showPao()
            G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),5,"baseSkin53_eff_pao0",{scale = 2,delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,anchorCcp=ccp(0.5,0.5),childNum=2})
        end
        local action5 = CCCallFunc:create(showPao)

        local function showHand()
            G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),6,"baseSkin53_eff_hand0",{scale = 2,delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,anchorCcp=ccp(0.5,0.5),childNum=2})
        end
        local max = 7.4
        local action6 = CCCallFunc:create(showHand)
        local ppCfg = {
            {anis = 0.8,img = "baseSkin53_eff_pp1_0.png",pic = "baseSkin53_eff_pp1_",start = 0,endnum = 7,del1= 0,del2= 7.4,pos = ccp(273.5,SH - 290)},
            {anis = 1,img = "baseSkin53_eff_pp3_0.png",pic = "baseSkin53_eff_pp3_",start = 0,endnum = 9,del1= 0,del2= 5.6,pos = ccp(211.5,SH - 323.5)},
            {anis = 1,img = "baseSkin53_eff_pp2_0.png",pic = "baseSkin53_eff_pp2_",start = 0,endnum = 9,del1= 0,del2= 5.6,pos = ccp(254.5,SH - 303)},
            {anis = 1,img = "baseSkin53_eff_pp3_0.png",pic = "baseSkin53_eff_pp3_",start = 0,endnum = 9,del1= 0,del2= 5.6,pos = ccp(211.5,SH - 323.5)},
            {anis = 0.8,img = "baseSkin53_eff_pp1_0.png",pic = "baseSkin53_eff_pp1_",start = 0,endnum = 7,del1= 0,del2= 5.6,pos = ccp(270.5,SH - 293)},
            {anis = 1,img = "baseSkin53_eff_pp2_0.png",pic = "baseSkin53_eff_pp2_",start = 0,endnum = 9,del1= 0,del2= 5.6,pos = ccp(236.5,SH - 308)},
            {anis = 1,img = "baseSkin53_eff_pp3_0.png",pic = "baseSkin53_eff_pp3_",start = 0,endnum = 9,del1= 0,del2= 5.6,pos = ccp(267.5,SH - 286.5)},
            {anis = 0.8,img = "baseSkin53_eff_pp1_0.png",pic = "baseSkin53_eff_pp1_",start = 0,endnum = 7,del1= 0,del2= 5.6,pos = ccp(208.5,SH - 321)},
        }

        local function showEffect(sp,idx)
            if G_isNull(sp) then
                do return end
            end
            local cfg = ppCfg[idx]
            local action = G_getImageSequenceAnimate(cfg.pic, cfg.start, cfg.endnum, 0.1)
            local function cbFunc()
                if G_isNull(sp) then
                    do return end
                end
                sp:setOpacity(255)
            end
            local function cbFunc2()
                if G_isNull(sp) then
                    do return end
                end
                sp:setOpacity(0)
            end
            local dl1 = CCDelayTime:create(cfg.del1)
            local cb1 = CCCallFunc:create(cbFunc)
            local dl2 = CCDelayTime:create(max - cfg.del1 - cfg.anis)
            local cb2 = CCCallFunc:create(cbFunc2)
            sp:setOpacity(0)
            sp:runAction(CCRepeatForever:create(G_getActionSequence({dl1,cb1,action,dl2,cb2})))
        end

        for i = 1,8 do
            local cfg = ppCfg[i]
            local pp = G_addSp(skinSp, cfg.pos,cfg.img, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
            pp:setOpacity(0)
            G_setBlendFunc(pp, GL_SRC_ALPHA, GL_ONE)
            showEffect(pp,i)
        end

        local seq = G_getActionSequence({action0,action1,action2,action5,action3,action6,action4})
        skinSp:runAction(CCRepeatForever:create(seq))
    end
end

--2023 一见倾心 基地皮肤 皮肤id 54
function G_addMainBuildAnimateForSkin54(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin36")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_26.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local SW,SH = G_getW(skinSp),G_getH(skinSp)
        
        local mW,mH = SW / 2,SH / 2
        local gy = G_addOneEff(skinSp,ccp(mW,mH),10,"baseSkin54_eff_gy_",{delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5)})
        local ls = G_addOneEff(skinSp,ccp(mW,mH),10,"baseSkin54_eff_ls_",{delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5)})
        local yh1 = G_addOneEff(skinSp,ccp(mW,mH),12,"baseSkin54_eff_yh1_",{delay=0.3,blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},isOne=false,anchorCcp=ccp(0.5,0.5)})
        local yh2 = G_addOneEff(skinSp,ccp(mW,mH),12,"baseSkin54_eff_yh2_",{delay=0.3,blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},isOne=false,anchorCcp=ccp(0.5,0.5)})
        local yhg = G_addOneEff(skinSp,ccp(mW,mH),12,"baseSkin54_eff_glow_",{delay=0.3,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5)})

        local glowAdd = G_addSp(skinSp,ccp(125,SH - 312),"baseSkin54_glow_add.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local yy = G_addSp(skinSp,ccp(125,SH - 330),"baseSkin54_eff_yy.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})

        local m = 1 / 30
        glowAdd:setOpacity(0)
        local opi1 = CCFadeTo:create(1.5,255)
        local opi2 = CCFadeTo:create(1.5,0)
        local acArr1 = CCArray:create()
        acArr1:addObject(opi1)
        acArr1:addObject(opi2)
        local seq1 = CCSequence:create(acArr1)
        local repeatForever1 = CCRepeatForever:create(seq1)
        glowAdd:runAction(repeatForever1)

        yy:setScale(0.92)
        local sc1 = CCScaleTo:create(0.33,0.9)
        local sc2 = CCScaleTo:create(1.5,1)
        local sc3 = CCScaleTo:create(1.05,0.92)
        local acArr2 = CCArray:create()
        acArr2:addObject(sc1)
        acArr2:addObject(sc2)
        acArr2:addObject(sc3)
        local seq2 = CCSequence:create(acArr2)
        local repeatForever2 = CCRepeatForever:create(seq2)
        yy:runAction(repeatForever2)

        local move1 = CCMoveBy:create(1.5,ccp(0,5))
        local move2 = CCMoveBy:create(1.5,ccp(0,-5))
        local acArr3 = CCArray:create()
        acArr3:addObject(move1)
        acArr3:addObject(move2)
        local seq3 = CCSequence:create(acArr3)
        local repeatForever3 = CCRepeatForever:create(seq3)
        skinSp:runAction(repeatForever3)
    end
end

--2023 秋季||啤酒节活动组皮肤
function G_addMainBuildAnimateForSkin55(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin37")

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_27.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        
        -- 4个光点
        for i = 1, 4, 1 do
            local lightPoint = CCSprite:createWithSpriteFrameName("baseSkin54_eff_point"..i..".png")
            lightPoint:setAnchorPoint(ccp(0.5,0.5))
            lightPoint:setPosition(getCenterPoint(skinSp))
            lightPoint:setOpacity(0)
            skinSp:addChild(lightPoint)
            G_setBlendFunc(lightPoint, GL_SRC_ALPHA, GL_ONE)

            local fadeIn1 = CCFadeIn:create(1)
            local fadeOut1 = CCFadeOut:create(1)
            local fadeIn2 = CCFadeIn:create(1)
            local fadeOut2 = CCFadeOut:create(1)
            lightPoint:runAction(CCRepeatForever:create(G_getActionSequence({fadeIn1, fadeOut1, fadeIn2, fadeOut2})))
        end

        -- 光晕
        for i = 1, 2, 1 do
            local lightGlow = CCSprite:createWithSpriteFrameName("baseSkin54_eff_glow"..i..".png")
            lightGlow:setAnchorPoint(ccp(0.5,0.5))
            lightGlow:setPosition(getCenterPoint(skinSp))
            lightGlow:setOpacity(0)
            skinSp:addChild(lightGlow)
            G_setBlendFunc(lightGlow, GL_SRC_ALPHA, GL_ONE)

            local fadeIn1 = CCFadeIn:create(2)
            local fadeOut1 = CCFadeOut:create(2)
            lightGlow:runAction(CCRepeatForever:create(G_getActionSequence({fadeIn1, fadeOut1})))
        end

        -- bar
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),9,"baseSkin55_eff_bar",{delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5)})

        -- 烟雾
        G_addOneEff(skinSp,ccp(108, G_getH(skinSp)+26),9,"baseSkin55_eff_smoke",{delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5)})

        -- 牌子
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),7,"baseSkin55_eff_board",{delay=0.1 ,startIdx=0, isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5)})

        -- 旗子
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),5,"baseSkin55_eff_flag",{delay=0.1 ,startIdx=0, isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5)})
    end
end

--2023 一国庆节 基地皮肤 皮肤id 56
function G_addMainBuildAnimateForSkin56(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin38")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_28.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local SW,SH = G_getW(skinSp),G_getH(skinSp)
        local mW,mH = SW / 2,SH / 2

        local function showOpi(sp,value)
            local function cbFunc()
                if G_isNull(sp) then
                    do return end
                end
                sp:setOpacity(value)
            end
            local cb = CCCallFunc:create(cbFunc)
            return cb
        end

        --底部glow
        local db_g = G_addOneEff(skinSp,ccp(mW,mH),10,"baseSkin56_eff_db_glow_",{blendInfo={GL_SRC_ALPHA,GL_ONE},scale = 2,delay= 2 / 10,isOne=false,anchorCcp=ccp(0.5,0.5)})

        --翅膀 blendInfo={GL_SRC_ALPHA,GL_ONE},
        local cb = G_addOneEff(skinSp,ccp(mW,mH),6,"baseSkin56_eff_cb_",{blendInfo={GL_SRC_ALPHA,GL_ONE},delay= 2 / 6,isOne=false,anchorCcp=ccp(0.5,0.5)})

        --翅膀glow
        local cb_g = G_addOneEff(skinSp,ccp(mW,mH),10,"baseSkin56_eff_cb_glow_",{blendInfo={GL_SRC_ALPHA,GL_ONE},scale = 2,delay= 2 / 10,isOne=false,anchorCcp=ccp(0.5,0.5)})
        
        --右开
        local yk2 = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_eff_yk2_1.png",{opacity = 0,anchorCcp=ccp(0.5,0.5),noTouch=true})
        local yk2_glow = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_eff_yk2_glow_1.png",{opacity = 0,anchorCcp=ccp(0.5,0.5),noTouch=true})
        local yk1 = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_eff_yk1_1.png",{opacity = 0,anchorCcp=ccp(0.5,0.5),noTouch=true})
        local yk1_glow = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_eff_yk1_glow_1.png",{opacity = 0,anchorCcp=ccp(0.5,0.5),noTouch=true})

        --圆环
        local zk1 = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_eff_yh.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})

        --圆环glow
        local yh_g = G_addOneEff(skinSp,ccp(mW,mH),10,"baseSkin56_eff_yh_glow_",{blendInfo={GL_SRC_ALPHA,GL_ONE},scale = 1,delay= 1 / 10,isOne=false,anchorCcp=ccp(0.5,0.5)})
        
        --中间
        local zj = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_eff_mid.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    
        --中推拉
        local ztl = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_ztl_1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        
        local function checkTime(tiem,zs)
            return  tiem / (zs) 
        end

        local ztl_ac0 = G_getImageSequenceAnimate("baseSkin56_ztl_",1,1,1)
        local ztl_ac1 = G_getImageSequenceAnimate("baseSkin56_ztl_",1,7,checkTime(0.63,7))
        local ztl_ac2 = G_getImageSequenceAnimate("baseSkin56_ztl_",7,7,1.37)
        local ztl_ac3 = G_getImageSequenceAnimate("baseSkin56_ztl_",8,11,checkTime(0.3,4))
        local ztl_ac4 = G_getImageSequenceAnimate("baseSkin56_ztl_",11,11,0.7)
        local seq_ztl = G_getActionSequence({ztl_ac0,ztl_ac1,ztl_ac2,ztl_ac3,ztl_ac4})
        ztl:runAction(CCRepeatForever:create(seq_ztl))

        --中心glow
        local zx_g = G_addOneEff(skinSp,ccp(mW,mH),10,"baseSkin56_zxxz_glow_",{blendInfo={GL_SRC_ALPHA,GL_ONE},delay= 1 / 10,isOne=false,anchorCcp=ccp(0.5,0.5)})
        
        -- local z_cb = CCCallFunc:create(function () 
        --     zx_g:setPosition(ccp(mW,mH))
        -- end)
        local db = CCDelayTime:create(1)
        local move2 = CCMoveTo:create(0.33,ccp(220,SH -  237))
        local move3 = CCMoveTo:create(0.3,ccp(222,SH -  232))
        -- local z_cb1 = CCCallFunc:create(function () 
        --     zx_g:setPosition(ccp(222,SH -  232))
        -- end)
        local move4 = CCDelayTime:create(1.37)
        local move5 = CCMoveTo:create(0.37,ccp(207,SH - 227))
        -- local z_cb = CCCallFunc:create(function () 
        --     zx_g:setPosition(ccp(mW,mH))
        -- end)
        local move6 = CCDelayTime:create(0.63)
        local acArr3 = CCArray:create()
        -- acArr3:addObject(z_cb)
        acArr3:addObject(db)
        -- acArr3:addObject(move1)
        acArr3:addObject(move2)
        acArr3:addObject(move3)
        -- acArr3:addObject(z_cb1)
        acArr3:addObject(move4)
        acArr3:addObject(move5)
        -- acArr3:addObject(z_cb)
        acArr3:addObject(move6)
        local seq3 = CCSequence:create(acArr3)
        local repeatForever3 = CCRepeatForever:create(seq3)
        zx_g:runAction(repeatForever3)

        --飞艇
        local ft = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_eff_ft_1.png",{opacity = 0,anchorCcp=ccp(0.5,0.5),noTouch=true})

        local cb = CCCallFunc:create(function () 
            ft:setPosition(ccp(mW,mH))
        end)
        local ft_ac2 = CCDelayTime:create(1)
        local ft_ac1 = showOpi(ft,255)
        local ft_ac3 = G_getImageSequenceAnimate("baseSkin56_eff_ft_",1,4,0.67 / 4)
        local ft_ac4 = CCDelayTime:create(0.66)
        -- local ft_ac5 = CCMoveTo:create(0,ccp(mW,mH))
        
        local ft_mv = CCMoveTo:create(0.67,ccp(280,SH - 269))
        local ft_opi = CCFadeOut:create(0.67)

        local carray2=CCArray:create()
        carray2:addObject(ft_mv)
        carray2:addObject(ft_opi)
        local spawn2=CCSpawn:create(carray2)

        local ft_ac6 = CCDelayTime:create(1)

        local seq_ft = G_getActionSequence({cb,ft_ac2,ft_ac1,ft_ac3,ft_ac4,spawn2,ft_ac6})
        ft:runAction(CCRepeatForever:create(seq_ft))

        -- --飞艇glow
        local ft_g = G_addOneEff(skinSp,ccp(mW,mW),20,"baseSkin56_eff_ft_glow_",{blendInfo={GL_SRC_ALPHA,GL_ONE},delay= 1 / 10,isOne=false,anchorCcp=ccp(0.5,0.5)})

        local zk2 = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_zk2_1.png",{opacity = 0,anchorCcp=ccp(0.5,0.5),noTouch=true})
        local zk2_glow = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_zk2_glow_1.png",{opacity = 0,anchorCcp=ccp(0.5,0.5),noTouch=true})
        local zk1 = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_zk1_1.png",{opacity = 0,anchorCcp=ccp(0.5,0.5),noTouch=true})
        local zk1_glow = G_addSp(skinSp,ccp(mW,mH),"baseSkin56_zk1_glow_1.png",{opacity = 0,anchorCcp=ccp(0.5,0.5),noTouch=true})

        -- -- 8 8glow
        if G_isGermony() then
            local ef_8_g = G_addOneEff(skinSp,ccp(mW,mH),6,"baseSkin56_eff_8_glow_",{blendInfo={GL_SRC_ALPHA,GL_ONE},delay= 1 / 6,isOne=false,anchorCcp=ccp(0.5,0.5)})
            local ef_8 = G_addOneEff(skinSp,ccp(mW,mH),6,"baseSkin56_eff_8_",{delay= 1 / 6,isOne=false,anchorCcp=ccp(0.5,0.5)})
        else
            local logo_g = G_addOneEff(skinSp,ccp(mW,mH),5,"baseSkin56_logo_glow_",{blendInfo={GL_SRC_ALPHA,GL_ONE},delay= 1 / 5,isOne=false,anchorCcp=ccp(0.5,0.5)})
            local logo = G_addOneEff(skinSp,ccp(mW,mH),5,"baseSkin56_logo_",{delay= 1 / 5,isOne=false,anchorCcp=ccp(0.5,0.5)})
        end

       
        --1-3秒取左开1最后一帧静帧持续
        local function showZKOneByThree(str,sp,op1,op2,s,e,c,delay)
            local zk1_cb1 = showOpi(sp,op1)
            local zk1_ac0 = G_getImageSequenceAnimate(str,s,e,1 / e)
            local zk1_ac1 = G_getImageSequenceAnimate(str,c,c,2)
            local zk1_cb2 = showOpi(sp,op2)
            local zk1_ac2 = CCDelayTime:create(delay)
            local seq_zk1 = G_getActionSequence({zk1_cb1,zk1_ac0,zk1_ac1,zk1_cb2,zk1_ac2})
            sp:runAction(CCRepeatForever:create(seq_zk1))
        end

        --0-1秒播放左开1，左开1glow
        local function showZKOne(str,sp,op1,op2,s,e,delay)
            local zk1_glow_cb1 = showOpi(sp,op1)
            local zk1_glow_ac0 = G_getImageSequenceAnimate(str,s,e,1 / e)
            local zk1_glow_cb2 = showOpi(sp,op2)
            local zk1_glow_ac1 = CCDelayTime:create(delay)
            local seq_zk1_glow = G_getActionSequence({zk1_glow_cb1,zk1_glow_ac0,zk1_glow_cb2,zk1_glow_ac1})
            sp:runAction(CCRepeatForever:create(seq_zk1_glow))
        end

        --3-4秒播放左开2，左开2glow
        local function showZKThree(str,sp,op1,op2,s,e,delay)
            local zk2_cb1 = showOpi(sp,op1)
            local zk2_ac0 = CCDelayTime:create(delay)
            local zk2_cb2 = showOpi(sp,op2)
            local zk2_ac1 = G_getImageSequenceAnimate(str,s,e,1 / e)
            local seq_zk2 = G_getActionSequence({zk2_cb1,zk2_ac0,zk2_cb2,zk2_ac1})
            sp:runAction(CCRepeatForever:create(seq_zk2))
        end

        --左开1
        showZKOneByThree("baseSkin56_zk1_",zk1,255,0,1,4,4,1)

        --左开1glow
        showZKOne("baseSkin56_zk1_glow_",zk1_glow,255,0,1,4,3)

        --左开2
        showZKThree("baseSkin56_zk2_",zk2,0,255,1,5,3)

        --左开2glow
        showZKThree("baseSkin56_zk2_glow_",zk2_glow,0,255,1,5,3)

        --右开1
        showZKOneByThree("baseSkin56_eff_yk1_",yk1,255,0,1,4,4,1)

        --右开1glow
        showZKOne("baseSkin56_eff_yk1_glow_",yk1_glow,255,0,1,4,3)

        --右开2
        showZKThree("baseSkin56_eff_yk2_",yk2,0,255,1,4,3)

        --右开glow
        showZKThree("baseSkin56_eff_yk2_glow_",yk2_glow,0,255,1,4,3)
    end
end

--2023 一王者之争 基地皮肤 银色拳头 皮肤id 57
function G_addMainBuildAnimateForSkin57(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin40")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_29.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local SW,SH = G_getW(skinSp),G_getH(skinSp)
        local mW,mH = SW / 2,SH / 2
        local frameTime = 2/10
        -- 大齿轮动画
        local gearActionSp = G_addOneEff(skinSp,ccp(mW,mH),12,"baseSkin58_gearBig_",{childNum=1,isblend=false,delay=frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
        -- 翅膀动画
        local wingActionSp = G_addOneEff(skinSp,ccp(mW,mH),14,"baseSkin58_wing_",{childNum=1,isblend=false,delay=frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
        -- 翅膀特效
        local wingEffSp = G_addOneEff(skinSp,ccp(mW,mH),14,"baseSkin58_wingEff_",{childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
        G_addSp(skinSp,ccp(mW,mH),"baseSkin58_hand.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=3})
        -- 左小齿轮动画
        local leftGearActionSp = G_addOneEff(skinSp,ccp(mW,mH),7,"baseSkin58_gearLeft_",{childNum=4,isblend=false,delay=frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
        -- 右小齿轮动画
        local leftGearActionSp = G_addOneEff(skinSp,ccp(mW,mH),7,"baseSkin58_gearRight_",{childNum=2,isblend=false,delay=frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
    end
end

--2023 一王者之争 基地皮肤 金色拳头 皮肤id 58
function G_addMainBuildAnimateForSkin58(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin39")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_30.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local SW,SH = G_getW(skinSp),G_getH(skinSp)
        local mW,mH = SW / 2,SH / 2
        local frameTime = 2/10
        -- 底座特效
        local bottomEffSp = G_addOneEff(skinSp,ccp(mW,mH),10,"baseSkin57_bottomEff_",{childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE},delay= frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
        -- 大齿轮动画
        local gearActionSp = G_addOneEff(skinSp,ccp(mW,mH),12,"baseSkin57_gearBig_",{childNum=1,isblend=false,delay=frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
        -- 翅膀动画
        local wingActionSp = G_addOneEff(skinSp,ccp(mW,mH),14,"baseSkin57_wing_",{childNum=1,isblend=false,delay=frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
        -- 翅膀特效
        local wingEffSp = G_addOneEff(skinSp,ccp(mW,mH),14,"baseSkin57_wingEff_",{childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
        -- 左小齿轮动画
        local leftGearActionSp = G_addOneEff(skinSp,ccp(mW,mH),7,"baseSkin57_gearLeft_",{childNum=4,isblend=false,delay=frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
        -- 右小齿轮动画
        local leftGearActionSp = G_addOneEff(skinSp,ccp(mW,mH),7,"baseSkin57_gearRight_",{childNum=2,isblend=false,delay=frameTime,isOne=false,anchorCcp=ccp(0.5,0.5)})
        -- 拳头动画
        local handActionSp = G_addSp(skinSp,ccp(mW,mH),"baseSkin57_hand_1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=3})
        -- 拳头特效
        local handEffActionSp = G_addSp(skinSp,ccp(mW,mH),"baseSkin57_handEff_1.png",{scale=2,opacity=0,anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=3})
        G_setBlendFunc(handEffActionSp, GL_SRC_ALPHA, GL_ONE)

        local lFirePosTb = {ccp(231,555-370),ccp(252,555-381),ccp(281,555-386)}
        local rFirePosTb = {ccp(345,555-313),ccp(367,555-323),ccp(381,555-337)}
        local lFireRotateTb = {-10,0,10}
        local rFireRotateTb = {5,0,15}

        local dt1 = CCDelayTime:create(0)
        local dt2 = CCDelayTime:create(0.7)
        local dt3 = CCDelayTime:create(0.7)
        local dt31 = CCDelayTime:create(0.7)
        local dt4 = CCDelayTime:create(0.7)
        local dt5 = CCDelayTime:create(0.3)
        local dt6 = CCDelayTime:create(0.3)
        local dt7 = CCDelayTime:create(3)

        local fireFrameTime = 1/10
        local fireAnchor = ccp(0.5,0)

        local function addFire(idx)
            if idx then
                G_addOneEff(skinSp,lFirePosTb[idx],9,"baseSkin57_fireEff_",{rotation=lFireRotateTb[idx],childNum=5,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=fireFrameTime,isOne=true,anchorCcp=fireAnchor})
                G_addOneEff(skinSp,rFirePosTb[idx],9,"baseSkin57_fireEff_",{rotation=rFireRotateTb[idx],childNum=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=fireFrameTime,isOne=true,anchorCcp=fireAnchor})
            else
                for i=1,3,1 do
                    G_addOneEff(skinSp,lFirePosTb[i],9,"baseSkin57_fireEff_",{rotation=lFireRotateTb[i],childNum=5,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=fireFrameTime,isOne=true,anchorCcp=fireAnchor})
                    G_addOneEff(skinSp,rFirePosTb[i],9,"baseSkin57_fireEff_",{rotation=rFireRotateTb[i],childNum=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=fireFrameTime,isOne=true,anchorCcp=fireAnchor})
                end
            end
        end

        local function addHandAction()
            local handAction = G_getImageSequenceAnimate("baseSkin57_hand_", 1, 10, 0.1, false)
            local handEffAction = G_getImageSequenceAnimate("baseSkin57_handEff_", 1, 12, 0.1, false)
            local handEffActionSeq = G_getActionSequence({CCDelayTime:create(0.3),CCFadeIn:create(0.01),handEffAction,CCFadeOut:create(0.01)})
            handActionSp:runAction(handAction)
            handEffActionSp:runAction(handEffActionSeq)
        end

        local function c1()
            addFire(1)
        end
        local call1 = CCCallFunc:create(c1)
        local function c2()
            addFire(2)
        end
        local call2 = CCCallFunc:create(c2)
        local function c3()
            addFire(3)
        end
        local call3 = CCCallFunc:create(c3)
        local function c31()
            addHandAction()
        end
        local call31 = CCCallFunc:create(c31)
        local function c4()
            addFire()
        end
        local call4 = CCCallFunc:create(c4)
        local function c5()
            addFire()
        end
        local call5 = CCCallFunc:create(c5)
        local function c6()
            addFire()
        end
        local call6 = CCCallFunc:create(c6)
        local mainSeq = G_getActionSequence({dt1,call1,dt2,call2,dt3,call3,dt31,call31,dt4,call4,dt5,call5,dt6,call6,dt7})
        baseSp:runAction(CCRepeatForever:create(mainSeq))
    end
end

--2023 一感恩节 基地皮肤  皮肤id 59
function G_addMainBuildAnimateForSkin59(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin41")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_31.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local SW,SH = G_getW(skinSp),G_getH(skinSp)
        local mW,mH = SW / 2,SH / 2
        --图片2 
        local sp2 = G_addSp(skinSp,ccp(mW,mH),"baseSkin59_eff_dt_2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        --图片3 
        local sp3 = G_addSp(skinSp,ccp(mW,mH),"baseSkin59_eff_dt_3.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        --图片4
        local sp4 = G_addSp(skinSp,ccp(mW,mH),"baseSkin59_eff_dt_4.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        --烟雾1
        local yw1 = G_addSp(skinSp,ccp(mW,mH),"baseSkin59_eff_yw1_1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        -- --烟雾2
        -- local yw2 = G_addSp(skinSp,ccp(mW,mH),"baseSkin59_eff_yw2_1.png",{anchorCcp=ccp(0.5,0.5)})
        --烟雾1
        -- local yw1 = G_addOneEff(skinSp,ccp(mW,mH),10,"baseSkin59_eff_yw1_",{childNum=1,isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5)})
        --烟雾2
        local yw2 = G_addOneEff(skinSp,ccp(mW,mH),10,"baseSkin59_eff_yw2_",{isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5),noTouch=true})
        --撒胡椒
        local shj = G_addSp(skinSp,ccp(mW,mH),"baseSkin59_eff_shj_1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        --撒盐
        local sy = G_addSp(skinSp,ccp(mW,mH),"baseSkin59_eff_sy_1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})

        local function showOpi(sp,value)
            local function cbFunc()
                if G_isNull(sp) then
                    do return end
                end
                sp:setOpacity(value)
            end
            local cb = CCCallFunc:create(cbFunc)
            return cb
        end

        local maxTime = 10.5
        local function showSy(str,sp,delay)
            local op = showOpi(sp,0)
            local ac2 = CCDelayTime:create(delay)
            local op1 = showOpi(sp,255)
            local ac1 = G_getImageSequenceAnimate(str,1,10,1.25 / 10)
            local ac3 = CCDelayTime:create(maxTime - delay - 1.25)
            local seq = G_getActionSequence({op,ac2,op1,ac1,ac3})
            sp:runAction(CCRepeatForever:create(seq))
        end
        showSy("baseSkin59_eff_sy_",sy,1)
        showSy("baseSkin59_eff_shj_",shj,2)
      
        --烟雾2
        local yw2_op = showOpi(yw2,0)
        local yw2_fade1 = CCFadeTo:create(2,255 * 0.5)
        local yw2_fade2 = CCFadeTo:create(1,255 * 0.7)
        local yw2_delay = CCDelayTime:create(5 + 2.5)
        local yw2_seq = G_getActionSequence({yw2_op,yw2_fade1,yw2_fade2,yw2_delay})
        yw2:runAction(CCRepeatForever:create(yw2_seq))

        --烟雾1
        local yw1_op = showOpi(yw1,0)
        local yw1_ac1 = CCDelayTime:create(5)
        local yw1_op2 = showOpi(yw1,255)
        local yw1_ac2 = G_getImageSequenceAnimate("baseSkin59_eff_yw1_",1,13,2 / 13)
        local yw_dl = CCDelayTime:create(1 + 2.5)
        local yw1_seq = G_getActionSequence({yw1_op,yw1_ac1,yw1_op2,yw1_ac2,yw_dl})
        yw1:runAction(CCRepeatForever:create(yw1_seq))

        --图片2
        local sp2_ac1 = CCDelayTime:create(5)
        local sp2_ac2 = CCFadeTo:create(2,0)
        local sp2_ac4 = CCDelayTime:create(2.5)
        local sp2_ac3 = CCFadeTo:create(1,255)
        local sp2_seq = G_getActionSequence({sp2_ac1,sp2_ac2,sp2_ac4,sp2_ac3})
        sp2:runAction(CCRepeatForever:create(sp2_seq))

        --图片3
        local sp3_ac1 = showOpi(sp3,0)
        local sp3_ac2 = CCFadeTo:create(1,255)
        local sp3_ac3 = CCDelayTime:create(5)
        local sp3_ac4 = showOpi(sp3,0)
        local sp3_ac5 = CCDelayTime:create(2 + 2.5)
        local sp3_seq = G_getActionSequence({sp3_ac1,sp3_ac2,sp3_ac3,sp3_ac4,sp3_ac5})
        sp3:runAction(CCRepeatForever:create(sp3_seq))

        --图片3
        local sp4_ac1 = showOpi(sp4,0)
        local sp4_ac2 = CCDelayTime:create(2)
        local sp4_ac3 = CCFadeTo:create(2,255)
        local sp4_ac4 = CCDelayTime:create(1)
        local sp4_ac5 = CCFadeTo:create(2,0)
        local sp4_ac6 = CCDelayTime:create(1 + 2.5)
        local sp4_seq = G_getActionSequence({sp4_ac1,sp4_ac2,sp4_ac3,sp4_ac4,sp4_ac5,sp4_ac6})
        sp4:runAction(CCRepeatForever:create(sp4_seq))
    end
end

-- 2023 圣诞节基地皮肤 id--60
function G_addMainBuildAnimateForSkin60(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin42")

        local timeTotal = 8

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_32.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        
        local baseH = G_getH(skinSp)

        -- 两个glow
        for i = 1, 2, 1 do
            G_addOneEff(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),9,"baseSkin60_glow"..i.."_",{delay=0.2 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5)})
        end

        -- 圣诞老人
        local personSp = G_addSp(skinSp,ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),"baseSkin60_person0.png",{scale=1,opacity=0,anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=3})
        local function showPerson()
            personSp:setOpacity(255)
        end
        local function hidePerson()
            personSp:setOpacity(0)
        end

        local aniSeq = G_getImageSequenceAnimate("baseSkin60_person", 0, 9, 0.3, false)
        local showFunc = CCCallFunc:create(showPerson)
        local hideFunc = CCCallFunc:create(hidePerson)

        personSp:runAction(CCRepeatForever:create(G_getActionSequence({
            CCDelayTime:create(2),showFunc,aniSeq,hideFunc,CCDelayTime:create(3)
        })))

        local timeDelayCfg = {4.2, 3.5, 3}
        local beginPosCfg = {ccp(88, baseH-135), ccp(228, baseH-145), ccp(263, baseH-112)}
        local endPosCfg = {ccp(88, baseH-192), ccp(228, baseH-230), ccp(263, baseH-195)}
        local boxGlowPos = {ccp(88, baseH-193), ccp(228, baseH-230), ccp(262, baseH-195)}

        -- 宝箱动画
        for i = 1, 3, 1 do
            local beginPos = beginPosCfg[i]
            local endPos = endPosCfg[i]
            local timeDelay = timeDelayCfg[i]
            local centerY = beginPos.y+(endPos.y-beginPos.y)/2
            -- 底层宝箱
            local boxSp1 = G_addSp(skinSp,beginPos,"baseSkin60_giftBox"..i..".png",{scale=0.7,opacity=0,anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=4})
            local spawn1 = G_getActionSpawn({CCMoveTo:create(0.5, ccp(beginPos.x, centerY)), CCScaleTo:create(0.5, 0.85), CCFadeIn:create(0.5)})
            local spawn2 = G_getActionSpawn({CCMoveTo:create(0.5, ccp(beginPos.x, endPos.y)), CCScaleTo:create(0.5, 1)})
            local function hideBox()
                boxSp1:setPosition(beginPos)
                boxSp1:setScale(0.7)
            end
            boxSp1:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(timeDelay), spawn1, spawn2, CCDelayTime:create(6-(timeDelay+1)), CCFadeOut:create(0.5), CCCallFunc:create(hideBox), CCDelayTime:create(1.5)})))
            
            -- 宝箱glow
            local function showGlow()
                G_addOneEff(skinSp,boxGlowPos[i],7,"baseSkin60_giftBoxGlow",{delay=0.1,childNum=5,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,anchorCcp=ccp(0.5,0.5),isRemove=true})
            end

            -- 上层宝箱
            local boxSp2 = G_addSp(skinSp,beginPos,"baseSkin60_giftBox"..i..".png",{scale=0.7,opacity=0,anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=6})
            local spawn3 = G_getActionSpawn({CCMoveTo:create(0.5, ccp(beginPos.x, centerY)), CCScaleTo:create(0.5, 0.85), CCFadeIn:create(0.5)})
            local spawn4 = G_getActionSpawn({CCMoveTo:create(0.5, ccp(beginPos.x, endPos.y)), CCScaleTo:create(0.5, 1), CCFadeOut:create(0.5)})
            local function hideBox()
                boxSp2:setPosition(beginPos)
                boxSp2:setScale(0.7)
            end
            boxSp2:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(timeDelay), spawn3, spawn4, CCCallFunc:create(showGlow), CCCallFunc:create(hideBox), CCDelayTime:create(8-(timeDelay+1))})))
            
        end
    end
end

-- 2023冬季活动组皮肤
function G_addMainBuildAnimateForSkin61(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin43")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_33.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)
        

        -- 开盖动画
        local playTb={0,1,2,3,4,4,4,4,4,4,4,3,3,2,1,0}
        G_addOneEff(skinSp,ccp(spW/2, spH/2),15,"baseSkin61_coverEff_",{isblend=false, playTb=playTb, delay=1.3/5})

        -- 下雪
        G_addOneEff(skinSp,ccp(spW/2, spH/2),9,"baseSkin61_snowEff_",{childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE},startIdx=0,delay=0.1,isOne=false,anchorCcp=ccp(0.5,0.5)})

        -- 烟雾
        G_addOneEff(skinSp,ccp(spW/2, spH/2),9,"baseSkin61_smokeEff_",{childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE},startIdx=0,delay=0.1,isOne=false,anchorCcp=ccp(0.5,0.5)})
    end
end

-- 2024 新年活动组基地皮肤 id--62
function G_addMainBuildAnimateForSkin62(baseSp,posX,posY,scale,childNum)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin44")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin44_1")
        local timeTotal = 8

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_34.png",{childNum = childNum,anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        
        local baseH = G_getH(skinSp)
      
        --龙待机右翅膀特效
        local ldjycg = G_addSp(skinSp,ccp(0,0),"baseSkin62_eff_lycg_1.png",{childNum=2,scale = 2,anchorCcp=ccp(0,0),noTouch=true})
        --龙待机右翅膀动画
        local ldjyc = G_addSp(skinSp,ccp(0,0),"baseSkin62_eff_lyc_1.png",{childNum=2,anchorCcp=ccp(0,0),noTouch=true})
        --龙待机动画
        local ldj = G_addSp(skinSp,ccp(0,0),"baseSkin62_eff_ldj_1.png",{childNum=2,anchorCcp=ccp(0,0),noTouch=true})
        --龙待机左翅膀特效
        local ldjzcg = G_addSp(skinSp,ccp(0,0),"baseSkin62_eff_lzcg_1.png",{childNum=2,scale = 2,anchorCcp=ccp(0,0),noTouch=true})
         --底座gl
        local dz_g = G_addSp(skinSp,ccp(0,0),"baseSkin62_eff_dzg_1.png",{childNum=2,anchorCcp=ccp(0,0),noTouch=true})

        local function showLoopAni(sp,str1,str2)
            local ac = G_getImageSequenceAnimate(str1,1,10,0.2)
            local ac1 = G_getImageSequenceAnimate(str2,1,15,0.2)
            local ac2 = G_getImageSequenceAnimate(str1,1,10,0.2)
            local seq = G_getActionSequence({ac,ac1,ac2})
            sp:runAction(CCRepeatForever:create(seq))
        end
        showLoopAni(ldjzcg,"baseSkin62_eff_lzcg_","baseSkin62_eff_lgjzc_g_")
        showLoopAni(ldj,"baseSkin62_eff_ldj_","baseSkin62_eff_lgj_")
        showLoopAni(ldjycg,"baseSkin62_eff_lycg_","baseSkin62_eff_lgjyc_g_")
        showLoopAni(ldjyc,"baseSkin62_eff_lyc_","baseSkin62_eff_lgjyc_")

        local dz_ac = G_getImageSequenceAnimate("baseSkin62_eff_dzg_",1,10,0.1)
        local dz_ac1 = G_getImageSequenceAnimate("baseSkin62_eff_dzg_",10,1,0.1)
        local dz_d1 = G_getImageSequenceAnimate("baseSkin62_eff_dzg_",10,10,0.5)
        local dz_seq = G_getActionSequence({dz_ac,dz_ac1,dz_d1,dz_ac,dz_ac1,dz_d1,dz_ac,dz_ac1})
        dz_g:runAction(CCRepeatForever:create(dz_seq))
        
        --龙喷火1
        local lph1 = G_addSp(skinSp,ccp(498,baseH - 224),"baseSkin62_eff_lph_1.png",{childNum=2,anchorCcp=ccp(0.5,0.5),noTouch=true})
        local lph1_ac = G_getImageSequenceAnimate("baseSkin62_eff_lph_",1,1,3.3)
        local lph1_ac1 = G_getImageSequenceAnimate("baseSkin62_eff_lph_",2,11,0.1)
        local lph1_ac2 = G_getImageSequenceAnimate("baseSkin62_eff_lph_",1,1,2.7)
        local lph1_seq = G_getActionSequence({lph1_ac,lph1_ac1,lph1_ac2})
        lph1:runAction(CCRepeatForever:create(lph1_seq))

        --龙喷火2
        local lph2 = G_addSp(skinSp,ccp(498,baseH - 224),"baseSkin62_eff_lph_1.png",{childNum=2,anchorCcp=ccp(0.5,0.5),noTouch=true})
        local lph2_ac = G_getImageSequenceAnimate("baseSkin62_eff_lph_",1,1,4.1)
        local lph2_ac1 = G_getImageSequenceAnimate("baseSkin62_eff_lph_",2,11,0.08)
        local lph2_ac2 = G_getImageSequenceAnimate("baseSkin62_eff_lph_",1,1,2.1)
        local lph2_seq = G_getActionSequence({lph2_ac,lph2_ac1,lph2_ac2})
        lph2:runAction(CCRepeatForever:create(lph2_seq))

        --烟花
        local yhCfg = {
            {delay = 0.5,pos = ccp(350,baseH - 435)},
            {delay = 0.7,pos = ccp(257,baseH - 391)},
            {delay = 0.9,pos = ccp(438,baseH - 392)},
            {delay = 2.5,pos = ccp(350,baseH - 435)},
            {delay = 2.7,pos = ccp(257,baseH - 391)},
            {delay = 2.9,pos = ccp(438,baseH - 392)},
            {delay = 3.1,pos = ccp(345,baseH - 347)},
            {delay = 4.5,pos = ccp(350,baseH - 435)},
            {delay = 4.7,pos = ccp(257,baseH - 391)},
            {delay = 4.9,pos = ccp(438,baseH - 392)},
        }
        for k,v in pairs(yhCfg) do
            local et = 7 - 1 - v.delay
            local zlode = k == 7 and 1 or 3
            local yh = G_addSp(skinSp,v.pos,"baseSkin62_eff_dzyh_1.png",{childNum=zlode,anchorCcp=ccp(0.5,0.5),noTouch=true})
            G_setBlendFunc(yh, GL_SRC_ALPHA, GL_ONE)

            local yh_ac = G_getImageSequenceAnimate("baseSkin62_eff_lph_",1,1,v.delay)
            local yh_ac1 = G_getImageSequenceAnimate("baseSkin62_eff_dzyh_",2,12,0.1)
            local yh_ac2 = G_getImageSequenceAnimate("baseSkin62_eff_lph_",1,1,et)
            local yh_seq = G_getActionSequence({yh_ac,yh_ac1,yh_ac2})
            yh:runAction(CCRepeatForever:create(yh_seq))
        end
    end
end


-- 2024春游活动组皮肤
function G_addMainBuildAnimateForSkin63(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin45")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_35.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)

        local shu = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin63_eff_shu.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        --粒子瀑布
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin63_eff_lzpb_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        
        --流光
        local lg1 = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin63_eff_opi1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local lg2 = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin63_eff_opi1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        G_setBlendFunc(lg1, GL_SRC_ALPHA, GL_ONE)
        G_setBlendFunc(lg2, GL_SRC_ALPHA, GL_ONE)
        local showLg = function(sp,str,max,delay)
            local e = 6 - delay - 1
            local ac0 = G_getImageSequenceAnimate("baseSkin63_eff_opi",1,1,delay)
            local ac1 = G_getImageSequenceAnimate(str,1,max,1 / max)
            local ac2 = G_getImageSequenceAnimate("baseSkin63_eff_opi",1,1,e)
            local seq = G_getActionSequence({ac0,ac1,ac2})
            sp:runAction(CCRepeatForever:create(seq))
        end
        showLg(lg1,"baseSkin63_eff_lg1_",10,1)
        showLg(lg2,"baseSkin63_eff_lg2_",16,2.1)

        --圆环
        local yh = G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin63_eff_yh_",{childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,anchorCcp=ccp(0.5,0.5)})
        local showGlowAni = function(sp) 
            sp:setOpacity(0)
            local fadeIn=CCFadeIn:create(1)
            local delay = CCDelayTime:create(2.5)
            local fadeOut=CCFadeOut:create(1)
            local delay2 = CCDelayTime:create(1.5)
            local seq = G_getActionSequence({fadeIn,delay,fadeOut,delay2})
            sp:runAction(CCRepeatForever:create(seq))
        end
        showGlowAni(yh)
        local cjb = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin63_eff_opi1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        showLg(cjb,"baseSkin63_eff_cjb_",10,3.5)
        G_setBlendFunc(cjb, GL_SRC_ALPHA, GL_ONE)
    end
end

-- 2024复活节基地皮肤
function G_addMainBuildAnimateForSkin64(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin46")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_36.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)

        --3个旗子
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin64_eff_qz1_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin64_eff_qz2_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin64_eff_qz3_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})

        --蛋和兔子
        local dtz = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin64_eff_dtz_1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local ac0 = G_getImageSequenceAnimate("baseSkin64_eff_dtz_",1,1,0.5)
        local ac1 = G_getImageSequenceAnimate("baseSkin64_eff_dtz_",1,32,0.1)
        local ac2 = G_getImageSequenceAnimate("baseSkin64_eff_dtz_",1,1,0.3)
        local seq = G_getActionSequence({ac0,ac1,ac2})
        dtz:runAction(CCRepeatForever:create(seq))

        --蛋爆开 
        local dbk = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin64_eff_opi1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local dbk_ac0 = G_getImageSequenceAnimate("baseSkin64_eff_opi",1,1,0.5)
        local dbk_ac1 = G_getImageSequenceAnimate("baseSkin64_eff_dbk_",1,10,0.1)
        local dbk_ac2 = G_getImageSequenceAnimate("baseSkin64_eff_opi",1,1,2.5)
        local dbk_seq = G_getActionSequence({dbk_ac0,dbk_ac1,dbk_ac2})
        dbk:runAction(CCRepeatForever:create(dbk_seq))

        --蛋关闭
        local dgb = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin64_eff_opi1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local dgb_ac0 = G_getImageSequenceAnimate("baseSkin64_eff_opi",1,1,3.2)
        local dgb_ac1 = G_getImageSequenceAnimate("baseSkin64_eff_dgb_",1,8,0.1)
        local dgb_seq = G_getActionSequence({dgb_ac0,dgb_ac1})
        dgb:runAction(CCRepeatForever:create(dgb_seq))

        --敲鼓1
        local qg1 = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin64_eff_opi1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local qg1_ac0 = G_getImageSequenceAnimate("baseSkin64_eff_opi",1,1,1.2)
        local qg1_ac1 = G_getImageSequenceAnimate("baseSkin64_eff_qg1_",1,7,0.1)
        local qg1_ac2 = G_getImageSequenceAnimate("baseSkin64_eff_opi",1,1,0.4)
        local qg1_ac3 = G_getImageSequenceAnimate("baseSkin64_eff_qg1_",1,7,0.1)
        local qg1_ac4 = G_getImageSequenceAnimate("baseSkin64_eff_opi",1,1,1)
        local qg1_seq = G_getActionSequence({qg1_ac0,qg1_ac1,qg1_ac2,qg1_ac3,qg1_ac4})
        qg1:runAction(CCRepeatForever:create(qg1_seq))

        --敲鼓2
        local qg2 = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin64_eff_opi1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local qg2_ac0 = G_getImageSequenceAnimate("baseSkin64_eff_opi",1,1,1.7)
        local qg2_ac1 = G_getImageSequenceAnimate("baseSkin64_eff_qg2_",1,7,0.1)
        local qg2_ac2 = G_getImageSequenceAnimate("baseSkin64_eff_opi",1,1,0.4)
        local qg2_ac3 = G_getImageSequenceAnimate("baseSkin64_eff_qg2_",1,7,0.1)
        local qg2_ac4 = G_getImageSequenceAnimate("baseSkin64_eff_opi",1,1,0.5)
        local qg2_seq = G_getActionSequence({qg2_ac0,qg2_ac1,qg2_ac2,qg2_ac3,qg2_ac4})
        qg2:runAction(CCRepeatForever:create(qg2_seq))

        --glow
        local glow = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin64_eff_glow.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local showGlowAni = function(sp) 
            sp:setOpacity(0)
            local delay = CCDelayTime:create(0.5)
            local fadeIn=CCFadeIn:create(0.2)
            local fadeOut=CCFadeOut:create(0.5)
            local delay2 = CCDelayTime:create(2.8)
            local seq = G_getActionSequence({delay,fadeIn,fadeOut,delay2})
            sp:runAction(CCRepeatForever:create(seq))
        end
        showGlowAni(glow)
        -- G_setBlendFunc(cjb, GL_SRC_ALPHA, GL_ONE)
    end
end

-- 2024 五一活动组
function G_addMainBuildAnimateForSkin65(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin47")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_37.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)

        --岩浆2
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin65_eff_yj2_",{blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},isblend=true,delay=0.1})
        --齿轮2
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin65_eff_cl2_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.2})
        
        --零件
        local lj = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin65_eff_lj.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        --气门
        local lj = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin65_eff_qm.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        --指挥官
        G_addOneEff(skinSp,ccp(spW/2, spH/2),30,"baseSkin65_eff_zh_",{blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},isblend=true,delay=4 / 30})

        --转轮
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin65_eff_zl_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        
        --烟雾2
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin65_eff_yw2_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        
        local function showOpi(sp,value)
            local function cbFunc()
                if G_isNull(sp) then
                    do return end
                end
                sp:setOpacity(value)
            end
            local cb = CCCallFunc:create(cbFunc)
            return cb
        end
        --glow
        local yjps = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin65_eff_yjjs_1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local showYjpsAni = function(sp) 
            local cb1 = showOpi(sp,0)
            local delay = CCDelayTime:create(0.5)
            local cb2 = showOpi(sp,255)
            local ac0 = G_getImageSequenceAnimate("baseSkin65_eff_yjjs_",1,13,0.1)
            local cb3 = showOpi(sp,0)
            local delay2 = CCDelayTime:create(2.2)
            local seq = G_getActionSequence({cb1,delay,cb2,ac0,cb3,delay2})
            sp:runAction(CCRepeatForever:create(seq))
        end
        showYjpsAni(yjps)
        --GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA
        G_setBlendFunc(yjps,GL_SRC_ALPHA,GL_ONE)
        --齿轮1
        G_addOneEff(skinSp,ccp(spW/2, spH/2),26,"baseSkin65_eff_cl1_",{blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},isblend=true,delay= 4 / 26})
        
        --台子
        local tz = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin65_eff_tz.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})

        --气门动画
        G_addOneEff(skinSp,ccp(spW/2, spH/2),20,"baseSkin65_eff_qm_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay= 0.2})
        
        --岩浆1
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin65_eff_yj1_",{blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},isblend=true,delay= 0.1})
    
        --烟雾1
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"baseSkin65_eff_yw1_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        
        --火1
        G_addOneEff(skinSp,ccp(225, spH - 62),10,"baseSkin65_eff_huo_",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        
        --火2
        G_addOneEff(skinSp,ccp(77, spH - 101),10,"baseSkin65_eff_huo_",{scaleX = 0.6,scaleY = 0.9,blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
    end
end

-- 2024 六一活动组
function G_addMainBuildAnimateForSkin66(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin48")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"baseSkin66_build.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)

        -- 旋转木马
        G_addOneEff(skinSp,ccp(spW/2, spH/2),9,"baseSkin66_eff_carousel",{startIdx=0,isblend=false,delay=0.15})
        
        -- 摩天轮
        G_addOneEff(skinSp,ccp(spW/2, spH/2),48,"baseSkin66_eff_wheel",{startIdx=0,isblend=false,delay=6/30})

        -- 摩天轮glow
        G_addOneEff(skinSp,ccp(spW/2, spH/2),9,"baseSkin66_eff_wheelGlow",{startIdx=0,delay=0.2,isblend=false})

        -- 过山车1
        local car1Sp = G_addSp(skinSp, ccp(spW/2, spH/2), "baseSkin66_eff_car2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        car1Sp:setVisible(false)
        -- 过山车1glow
        local car1GlowSp = G_addSp(skinSp, ccp(spW/2, spH/2), "baseSkin66_eff_carGlow10.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
        G_setBlendFunc(car1GlowSp, GL_SRC_ALPHA, GL_ONE)
        car1GlowSp:setVisible(false)

        local function showCar1Glow()
            car1GlowSp:setVisible(true)
        end

        local function showCar1()
            car1Sp:setVisible(true)
        end

        local car1Ani = G_getImageSequenceAnimate("baseSkin66_eff_car", 2, 22, 0.1)
        car1Sp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(0.2), CCCallFunc:create(showCar1), car1Ani, CCDelayTime:create(8-2.3)})))

        local car1GlowAni = G_getImageSequenceAnimate("baseSkin66_eff_carGlow", 10, 25, 0.1)
        car1GlowSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(1), CCCallFunc:create(showCar1Glow), car1GlowAni, CCDelayTime:create(8-2.6)})))
        -- 过山车2
        local car2Sp = G_addSp(skinSp, ccp(spW/2, spH/2), "baseSkin66_eff_nextCar46.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        car2Sp:setVisible(false)
        -- 过山车2glow
        local car2GlowSp = G_addSp(skinSp, ccp(spW/2, spH/2), "baseSkin66_eff_nextCarGlow56.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
        G_setBlendFunc(car2GlowSp, GL_SRC_ALPHA, GL_ONE)
        car2GlowSp:setVisible(false)

        local function showCar2Glow()
            car2GlowSp:setVisible(true)
        end

        local function showCar2()
            car2Sp:setVisible(true)
            local car2GlowAni = G_getImageSequenceAnimate("baseSkin66_eff_nextCarGlow", 56, 76, 0.1)
            car2GlowSp:runAction(G_getActionSequence({CCDelayTime:create(0.5), CCCallFunc:create(showCar2Glow), car2GlowAni, CCDelayTime:create(8-5-2.1)}))
        end

        local car2Ani = G_getImageSequenceAnimate("baseSkin66_eff_nextCar", 46, 68, 0.1)
        car2Sp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(4.5), CCCallFunc:create(showCar2), car2Ani, CCDelayTime:create(8-4.5-2.3)})))

        -- 烟花
        local fireworkShowInfo = {
            {ccp(180, spH-180), 0},
            {ccp(190, spH-180), 0.6, true},
            {ccp(180, spH-180), 4.5},
            {ccp(190, spH-180), 5.1, true}
        }
        for i = 1, #fireworkShowInfo, 1 do
            local fireWorkSp = G_addSp(skinSp, fireworkShowInfo[i][1], "baseSkin66_eff_firework0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
            G_setBlendFunc(fireWorkSp, GL_SRC_ALPHA, GL_ONE)
            fireWorkSp:setVisible(false)
            if fireworkShowInfo[i][3] == true then
                fireWorkSp:setFlipX(true)
            end
            local function showFirework()
                fireWorkSp:setVisible(true)
            end
            local function hideFirework()
                fireWorkSp:setVisible(false)
            end
            local fireworkAni = G_getImageSequenceAnimate("baseSkin66_eff_firework", 0, 11, 0.1)
            fireWorkSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(fireworkShowInfo[i][2]), CCCallFunc:create(showFirework), fireworkAni, CCCallFunc:create(hideFirework), CCDelayTime:create(8-fireworkShowInfo[i][2]-1.2)})))
        end

        -- 3个气球
        for i = 1, 3, 1 do
            local balloonSp = G_addSp(skinSp, ccp(180, spH-180), "baseSkin66_eff_balloon"..i..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
            balloonSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(0.5*(i-1)), CCMoveTo:create(1, ccp(180, spH-175)), CCMoveTo:create(1, ccp(180, spH-180))})))
        end
    end

end

-- 2024欧洲杯基地皮肤
function G_addMainBuildAnimateForSkin67(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin49")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_38.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        skinSp:setOpacity(0)
        local spW,spH = G_getW(skinSp),G_getH(skinSp)

        local skinSp2 = G_addSp(skinSp,ccp(0,0),"mainBuild_forSkin_38.png",{anchorCcp=ccp(0,0),noTouch=true, childNum=2})
        skinSp2:setOpacity(0)
        --气球1
        G_addOneEff(skinSp2,ccp(240, spH - 200),10,"baseSkin67_qq",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        --气球2
        E_dealyFun(skinSp2, 0.5, function()
            G_addOneEff(skinSp,ccp(350, spH - 160),10,"baseSkin67_qq",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        end)

        local skinSp3 = G_addSp(skinSp,ccp(0,0),"mainBuild_forSkin_38.png",{anchorCcp=ccp(0,0),noTouch=true, childNum=3})
        --电视机
        G_addOneEff(skinSp3,ccp(spW/2, spH/2),4,"baseSkin67_tv",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.5})
        --射灯
        G_addOneEff(skinSp3,ccp(spW/2, spH/2),10,"baseSkin67_sd",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})

        --刺状光glow1
        G_addOneEff(skinSp3,ccp(134,spH - 250),10,"baseSkin67_light",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        --刺状光glow2
        E_dealyFun(skinSp3, 0.3, function()
            G_addOneEff(skinSp3,ccp(82,spH - 225),10,"baseSkin67_light",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        end)
        --刺状光glow3
        E_dealyFun(skinSp3, 0.6, function()
            G_addOneEff(skinSp3,ccp(307,spH - 172),10,"baseSkin67_light",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        end)
        --刺状光glow4
        E_dealyFun(skinSp3, 0.9, function()
            G_addOneEff(skinSp3,ccp(283,spH - 161),10,"baseSkin67_light",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        end)
        --刺状光glow5
        E_dealyFun(skinSp3, 1.2, function()
            G_addOneEff(skinSp3,ccp(261,spH - 150),10,"baseSkin67_light",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        end)
        --刺状光glow6
        E_dealyFun(skinSp3, 1.5, function()
            G_addOneEff(skinSp3,ccp(105,spH - 237),10,"baseSkin67_light",{blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.1})
        end)


        local function yhFun1()
            --烟花1
            local eff_yh1=G_addOneEff(skinSp3,ccp(134,spH - 250),15,"baseSkin67_yh",{isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.13})
            --烟花2
            local eff_yh2=G_addOneEff(skinSp3,ccp(283,spH - 161),15,"baseSkin67_yh",{isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.13, callBack=function()
                E_dealyFun(skinSp, 2, function()
                    yhFun1()
                end)
            end})
            eff_yh2:setScaleX(-1)
            eff_yh2:setRotation(50)
        end
        yhFun1()

        local function yhFun2()
            --烟花3.4
            E_dealyFun(skinSp, 0.4, function()
                local eff_yh3=G_addOneEff(skinSp3,ccp(307,spH - 172),15,"baseSkin67_yh",{isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.13})
                local eff_yh4=G_addOneEff(skinSp3,ccp(82,spH - 225),15,"baseSkin67_yh",{isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.13, callBack=function()
                    E_dealyFun(skinSp, 2, function()
                        yhFun2()
                    end)
                end})
                eff_yh4:setScaleX(-1)
                eff_yh4:setRotation(45)
            end)
        end
        yhFun2()

        local function yhFun3()
            --烟花5.6
            E_dealyFun(skinSp, 0.8, function()
                local eff_yh5=G_addOneEff(skinSp3,ccp(105,spH - 237),15,"baseSkin67_yh",{isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.13})
                local eff_yh6=G_addOneEff(skinSp3,ccp(261,spH - 150),15,"baseSkin67_yh",{isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},isblend=true,delay=0.13, callBack=function()
                    E_dealyFun(skinSp, 2, function()
                        yhFun3()
                    end)
                end})
                eff_yh6:setScaleX(-1)
                eff_yh6:setRotation(40)
            end)
        end

        
    end
end

-- 2024 7月活动组
function G_addMainBuildAnimateForSkin68(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin50")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"baseSkin68_build.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)

        local floorSp = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin68_floor.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=-2})

        -- 五个旗子
        for i = 1, 5, 1 do
            G_addOneEff(skinSp,ccp(spW/2, spH/2),9,"baseSkin68_eff_flag"..i.."_",{startIdx=0,isblend=false,delay=0.1})
        end
        -- 水面
        for i = 1, 4, 1 do
            local zorder = i == 4 and -1 or 0
            G_addOneEff(skinSp,ccp(spW/2, spH/2),9,"baseSkin68_eff_water"..i.."_",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1, childNum=zorder})
        end
        -- 椰子树
        for i = 1, 3, 1 do
            G_addOneEff(skinSp,ccp(spW/2, spH/2),9,"baseSkin68_eff_tree"..i.."_",{startIdx=0,isblend=false,delay=0.1,childNum=1})
        end
        -- 4
        local thing4Sp = G_addSp(skinSp, ccp(250, spH-193), "baseSkin68_thing4.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
        thing4Sp:setOpacity(0)
        local function showThing4()
            thing4Sp:setOpacity(255)
        end
        local function hideThing4()
            thing4Sp:setOpacity(0)
            -- 水花
            local function showWater()
                G_addOneEff(skinSp,ccp(spW/2, spH/2),45,"baseSkin68_eff_water",{startIdx=34,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,childNum=1,isOne=true})
            end
            -- 鸭子动画
            G_addOneEff(skinSp,ccp(spW/2, spH/2),34,"baseSkin68_eff_duck",{startIdx=20,isblend=false,delay=0.1,childNum=1,isOne=true,callBack=showWater})
        end
        thing4Sp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(1), CCFadeIn:create(0.5), CCMoveTo:create(0.5, ccp(245, spH-203)), CCCallFunc:create(hideThing4), CCDelayTime:create(4)})))
        -- 1, 2, 3, 5
        local showNodeInfo = {
            thing1={ccp(185, spH-305), ccp(185, spH-303), ccp(185, spH-305)},
            thing2={ccp(300, spH-295), ccp(300, spH-293), ccp(300, spH-295)},
            thing3={ccp(265, spH-192), ccp(265, spH-190), ccp(265, spH-192)},
            thing5={ccp(258, spH-202), ccp(258, spH-200), ccp(258, spH-202)},
        }
        local time = 0
        for k, v in pairs(showNodeInfo) do
            local spNode = CCNode:create()
            spNode:setPosition(v[1])
            skinSp:addChild(spNode, 2)

            spNode:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(time), CCMoveTo:create(1, v[2]), CCMoveTo:create(1, v[3])})))

            -- 水面物品
            local thingSp = G_addSp(spNode, ccp(0, 0), "baseSkin68_"..k..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
            thingSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(time), CCRotateTo:create(0.5, 3), CCRotateTo:create(1, -3), CCRotateTo:create(0.5, 0)})))
            time = time + 0.4
        end
    end
end

-- 2024 七夕基地皮肤
function G_addMainBuildAnimateForSkin69(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin51")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_41.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)

        local sx = 40
        local sy = -25

        -- 光柱
        local glowShowInfo = {
            {ccp(216+sx, spH-271+sy), 1},
            {ccp(364+sx, spH-197+sy), 1},
            {ccp(189+sx, spH-268+sy), 0.75},
            {ccp(329+sx, spH-198+sy), 0.75},
            {ccp(175+sx, spH-260+sy), 0.5},
            {ccp(292+sx, spH-202+sy), 0.5},
        }
        for i = 1, #glowShowInfo, 1 do
            G_addOneEff(skinSp,glowShowInfo[i][1],9,"baseSkin69_eff_light",{anchorCcp=ccp(0.5,0.5),startIdx=0,delay=0.1,childNum=2,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=glowShowInfo[i][2]})
        end

        -- 心动画
        local heartSp = G_addSp(skinSp,ccp(255+sx, spH-230+sy),"baseSkin69_eff_heart0.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=3})
        heartSp:setOpacity(0)
        local seq1 = G_getImageSequenceAnimate("baseSkin69_eff_heart",0,9,0.1)
        local seq2 = G_getImageSequenceAnimate("baseSkin69_eff_heart",0,9,0.07)
        local seq3 = G_getImageSequenceAnimate("baseSkin69_eff_heart",0,9,0.05)
        local seq4 = G_getImageSequenceAnimate("baseSkin69_eff_heart",0,9,0.04)
        local seq5 = G_getImageSequenceAnimate("baseSkin69_eff_heart",0,9,0.04)
        local seq6 = G_getImageSequenceAnimate("baseSkin69_eff_heart",0,0,3)
        heartSp:runAction(CCRepeatForever:create(G_getActionSequence({seq1,seq2,seq3,seq4,seq5,seq6})))

        local function resetPos()
            heartSp:setPosition(ccp(255+sx, spH-230+sy))
        end
        local function resetScale()
            heartSp:setScale(1)
        end
        heartSp:runAction(CCRepeatForever:create(G_getActionSequence({CCCallFunc:create(resetPos), CCMoveTo:create(1, ccp(255+sx, spH-230+sy)), CCMoveTo:create(2, ccp(255+sx, spH-100+sy)), CCDelayTime:create(3)})))
        heartSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeIn:create(0.5), CCDelayTime:create(3.1), CCFadeOut:create(0.2), CCDelayTime:create(2.2)})))
        heartSp:runAction(CCRepeatForever:create(G_getActionSequence({CCCallFunc:create(resetScale), CCDelayTime:create(3), CCScaleTo:create(0.1, 0.8), CCScaleTo:create(0.3, 1), CCScaleTo:create(0.2, 0.7), CCScaleTo:create(0.2, 1.5), CCDelayTime:create(2.2)})))

        -- 翅膀
        for i = 1, 2, 1 do
            local picStr = "baseSkin69_eff_"..(i==1 and "l" or "r").."Wing"
            local wingSp = G_addSp(skinSp,ccp(spW/2+sx, spH/2+sy),picStr.."0.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=(i==1 and 1 or -1)})
            local wingSeq1 = G_getImageSequenceAnimate(picStr,0,9,0.12)
            local wingSeq2 = G_getImageSequenceAnimate(picStr,10,19,0.08)

            wingSp:runAction(CCRepeatForever:create(G_getActionSequence({wingSeq1,wingSeq2})))
        end

        -- 爆炸
        local boomSp = G_addSp(skinSp,ccp(255+sx, spH-100+sy), "baseSkin69_eff_boom0.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=4})
        boomSp:setOpacity(0)

        G_setBlendFunc(boomSp, GL_SRC_ALPHA, GL_ONE)
        local boomSeq1 = G_getImageSequenceAnimate("baseSkin69_eff_boom",0,13,0.1)
        local function showBoom()
            boomSp:setOpacity(255)
        end
        local function hideBoom()
            boomSp:setOpacity(0)
        end
        boomSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(3.7),CCCallFunc:create(showBoom),boomSeq1,CCCallFunc:create(hideBoom),CCDelayTime:create(0.9)})))
    end
end

-- 2024 番茄活动组
function G_addMainBuildAnimateForSkin70(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin52")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_42.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)

        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"ac_2024fq_eff_fq",{blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1, childNum=3})
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"ac_2024fq_eff_dh",{isblend=false, delay=0.1, childNum=2})
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"ac_2024fq_eff_dz",{blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1, childNum=2})
        G_addOneEff(skinSp,ccp(spW/2, spH/2),10,"ac_2024fq_eff_xh",{isblend=false, delay=0.1, childNum=3})
        
        local playTb={1,1,1,1,1,1,1,1,1,1,2,3,4,5,6,7,8,9,10,11,12,13,13,13,13,13,13,12,11,10,9,8,7,6,5,4,3,2,1,1,1,1,1,1,1,1,1,1}
        G_addOneEff(skinSp, ccp(spW/2, spH/2), 48, "ac_2024fq_eff_ld", {isblend=false, playTb=playTb, delay=0.1})

        local function upDownEff( sp )
            local moveBy1 = CCMoveBy:create(0.8,ccp(0,20))
            local moveBy2 = CCMoveBy:create(1.4,ccp(0,-35))
            local moveBy3 = CCMoveBy:create(0.8,ccp(0,15))

            local acArr = CCArray:create()
            acArr:addObject(moveBy1)
            acArr:addObject(moveBy2)
            acArr:addObject(moveBy3)

            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            sp:runAction(repeatForever)
        end

        local robot1=G_addSp(skinSp, ccp(85, spH-60), "ac_2024fq_eff_jqr1.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        local robot2=G_addSp(skinSp, ccp(320, spH-60), "ac_2024fq_eff_jqr2.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        upDownEff(robot1)
        E_dealyFun(robot2, 1, function()
            upDownEff(robot2)
        end)

        local function upDownEff2( sp )
            local moveBy1 = CCMoveBy:create(1.5,ccp(0,5))
            local moveBy2 = CCMoveBy:create(1.5,ccp(0,-5))

            local acArr = CCArray:create()
            acArr:addObject(moveBy1)
            acArr:addObject(moveBy2)

            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            sp:runAction(repeatForever)
        end
        upDownEff2(skinSp)
    end
end

function G_addMainBuildAnimateForSkin71(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin54")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_43.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})


        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),19,"baseSkin71_roEff_",{startIdx=0,playTb=nil,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
        local playTb1 = {0,1,2,3,4,5,6,7,8,9,9,8,7,6,5,4,3,2,1,0}
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),20,"baseSkin71_reEff_",{startIdx=1,playTb=playTb1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})

        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),9,"baseSkin71_mcEff_",{childNum=-1,startIdx=0,playTb=nil,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),9,"baseSkin71_g1Eff_",{childNum=1,startIdx=0,playTb=nil,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),9,"baseSkin71_g2Eff_",{childNum=1,startIdx=0,playTb=nil,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})

        local llSp = G_addSp(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),"baseSkin71_lGlow.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        llSp:setOpacity(0)
        local fadeIn=CCFadeIn:create(1)
        local fadeOut=CCFadeOut:create(1)
        local seq = G_getActionSequence({fadeIn,fadeOut})
        llSp:runAction(CCRepeatForever:create(seq))

        local rlSp = G_addSp(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),"baseSkin71_rGlow.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        rlSp:setOpacity(0)
        local fadeIn=CCFadeIn:create(1)
        local fadeOut=CCFadeOut:create(1)
        local seq = G_getActionSequence({fadeIn,fadeOut})
        rlSp:runAction(CCRepeatForever:create(seq))
    end
end

-- 2024 周年庆皮肤特效
function G_addMainBuildAnimateForSkin72(baseSp,posX,posY,scale,isWorldBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin55")

        local sx = isWorldBuild == true and 18 or 0
        local skinSp = G_addSp(baseSp,ccp(posX+sx,posY),"baseSkin72_build.png",{childNum = childNum,anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)
        -- 长条glow
        for i = 1, 4, 1 do
            G_addOneEff(skinSp,ccp(spW/2, spH/2),9,"baseSkin72_strip"..i.."_",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,childNum=1})
        end

        -- s扫光
        local sgSp = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin72_sg_0.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=3})
        local seq1 = G_getImageSequenceAnimate("baseSkin72_sg_",0,9,0.1)
        sgSp:runAction(CCRepeatForever:create(G_getActionSequence({seq1, CCDelayTime:create(1)})))
        -- 喷射glow、持续glow
        local posCfg = {
            {ccp(127, spH-156), ccp(127, spH-232), 1}, 
            {ccp(344, spH-181), ccp(344, spH-269), 1}, 
            {ccp(205, spH-111), ccp(204, spH-185), -1}, 
            {ccp(158, spH-208), ccp(158, spH-284), 1}, 
            {ccp(265, spH-221), ccp(266, spH-297), 1}, 
            {ccp(313, spH-131), ccp(314, spH-207), 1}
        }
        -- 喷射
        for i = 1, #posCfg, 1 do
            local spraySp = G_addSp(skinSp,posCfg[i][1],"baseSkin72_spray_0.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=posCfg[i][3]})
            spraySp:setVisible(false)
            local sprayTimeDelay = 0.3*(i-1) 
            local sparySeq = G_getImageSequenceAnimate("baseSkin72_spray_",0,8,0.1)
            local function showSpray()
                spraySp:setVisible(true)
            end
            local function hideSpray()
                spraySp:setVisible(false)
            end
            spraySp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(sprayTimeDelay), CCCallFunc:create(showSpray), sparySeq, CCCallFunc:create(hideSpray), CCDelayTime:create(7-1-sprayTimeDelay)})))
        end
        -- 持续
        for i = 1, 6, 1 do
            local continueTimeDelay = 0.3*(i-1)

            local continueSp = G_addOneEff(skinSp,posCfg[i][2],59-continueTimeDelay*10,"baseSkin72_continue_",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,childNum=posCfg[i][3]})
            continueSp:setOpacity(0)

            local function showContinue()
                continueSp:setOpacity(255)
            end
            continueSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(continueTimeDelay), CCCallFunc:create(showContinue), CCDelayTime:create(5.5-continueTimeDelay), CCFadeOut:create(0.5), CCDelayTime:create(1)})))
        end
        -- 爆发
        local boomFrontSp = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin72_boomFront_27.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=1})
        boomFrontSp:setVisible(false)
        local frontSeq = G_getImageSequenceAnimate("baseSkin72_boomFront_",27,46,0.1)
        local function showFront()
            boomFrontSp:setVisible(true)
        end
        local function hideFront()
            boomFrontSp:setVisible(false)
        end
        boomFrontSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(2.7), CCCallFunc:create(showFront), frontSeq, CCCallFunc:create(hideFront), CCDelayTime:create(7-2-2.7)})))
        
        local boomAfterSp = G_addSp(skinSp,ccp(spW/2, spH/2),"baseSkin72_boomAfter_27.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=-1})
        boomAfterSp:setVisible(false)
        local afterSeq = G_getImageSequenceAnimate("baseSkin72_boomAfter_",27,46,0.1)
        local function showAfter()
            boomAfterSp:setVisible(true)
        end
        local function hideAfter()
            boomAfterSp:setVisible(false)
        end
        boomAfterSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(2.7), CCCallFunc:create(showAfter), afterSeq, CCCallFunc:create(hideAfter), CCDelayTime:create(7-2-2.7)})))
        -- 数字
        if G_isGermony() == true then
            local numberSp = G_addSp(skinSp,ccp(spW/2, spH/2),"mainBuild_forSkin_45.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=1})
            numberSp:runAction(CCRepeatForever:create(G_getActionSequence({CCMoveTo:create(0.5, ccp(spW/2, spH/2-4)), CCMoveTo:create(0.5, ccp(spW/2, spH/2))})))
        end
    end
end

-- 2024万圣节基地皮肤
function G_addMainBuildAnimateForSkin74(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin56")

        local sx = isWorldlBuild == true and 40 or 0
        local sy = isWorldlBuild == true and 20 or 0
        local skinSp = G_addSp(baseSp,ccp(posX+sx,posY+sy),"baseSkin74_build.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)

        -- 灯、南瓜灯
        for i = 1, 4, 1 do
            G_addOneEff(skinSp,getCenterPoint(skinSp),9,"baseSkin74_l"..i.."Glow",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,childNum=1})
        end
        -- glow1（15个循环）
        local playTb = {}
        for i = 1, 15, 1 do
            for ii = 0, 9, 1 do
                table.insert(playTb, ii)
            end
        end
        local glow1Sp = G_addOneEff(skinSp, getCenterPoint(skinSp), 150, "baseSkin74_glow1_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, playTb=playTb, delay=0.1, childNum=1})
        glow1Sp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(3), CCFadeOut:create(1), CCDelayTime:create(10), CCFadeIn:create(1)})))
        -- glow暗
        local darkSp = G_addSp(skinSp,getCenterPoint(skinSp),"baseSkin74_dark.png",{childNum = 2,anchorCcp=ccp(0.5,0.5),noTouch=true})
        darkSp:setOpacity(0)
        darkSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(3), CCFadeIn:create(1), CCDelayTime:create(10), CCFadeOut:create(1)})))
        -- 蝙蝠
        local anchor = ccp(275/320, 0.5)
        local showCfg = {
            {ccp(286, spH-100), 4.1}, 
            {ccp(38, spH-107), 4.6}, 
            {ccp(240, spH-40), 9.2}, 
            {ccp(85, spH-195), 13.8}, 
        }
        for i = 1, #showCfg, 1 do
            local seq = G_getImageSequenceAnimate("baseSkin74_bat",0,8,0.1)
            local batSp = G_addSp(skinSp,showCfg[i][1],"baseSkin74_bat0.png",{childNum = 3,anchorCcp=anchor,noTouch=true})
            batSp:setVisible(false)
            if i == 2 then
                batSp:setFlipX(true)
                batSp:setAnchorPoint(ccp(1-anchor.x, 0.5))
                batSp:setPosition(showCfg[i][1])
                batSp:setRotation(-15)
            elseif i == 3 then
                batSp:setRotation(-45)
            elseif i == 4 then
                batSp:setFlipX(true)
                batSp:setAnchorPoint(ccp(1-anchor.x, 0.5))
                batSp:setPosition(showCfg[i][1])
                batSp:setRotation(-25)
            end
            local timeDelay = showCfg[i][2]
            local function showSp()
                batSp:setVisible(true)
            end
            local function hideSp()
                batSp:setVisible(false)
            end
            batSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(timeDelay), CCCallFunc:create(showSp), seq, CCCallFunc:create(hideSp), CCDelayTime:create(15-0.9-timeDelay)})))
        end
        -- 小幽灵
        local gNode = CCNode:create()
        gNode:setPosition(ccp(265, spH-95))
        gNode:setAnchorPoint(ccp(0.5, 0.5))
        gNode:setContentSize(CCSizeMake(100, 100))
        skinSp:addChild(gNode, 4)
        local ghostSp = G_addSp(gNode,ccp(50, 50),"baseSkin74_ghost.png",{childNum = 4,anchorCcp=ccp(0.5, 0.5),noTouch=true})
        ghostSp:runAction(CCRepeatForever:create(G_getActionSequence({CCRotateTo:create(0.5, 5), CCRotateTo:create(0.5, -5), CCRotateTo:create(1, 0), CCRotateTo:create(0.5, -5), CCRotateTo:create(0.5, 5), CCRotateTo:create(1, 0), CCDelayTime:create(1.1), CCRotateTo:create(0.5, 5), CCRotateTo:create(0.5, -5), CCRotateTo:create(1, 0), CCRotateTo:create(0.5, -5), CCRotateTo:create(0.5, 5), CCRotateTo:create(1, 0), CCDelayTime:create(0.6), CCRotateTo:create(0.5, 5), CCRotateTo:create(0.5, -5), CCRotateTo:create(1, 0), CCRotateTo:create(0.5, -5), CCRotateTo:create(0.5, 5), CCRotateTo:create(1, 0), CCDelayTime:create(1.3)}))) -- 旋转
        gNode:runAction(CCRepeatForever:create(G_getActionSequence({CCMoveTo:create(1, ccp(275, spH-85)), CCMoveTo:create(1, ccp(275, spH-95)), CCMoveTo:create(1, ccp(265, spH-85)), CCMoveTo:create(1, ccp(265, spH-95)), CCDelayTime:create(0.1), CCMoveTo:create(0.4, ccp(50, spH-95)), CCDelayTime:create(0.1), CCMoveTo:create(0.4, ccp(230, spH-35)), CCDelayTime:create(0.1), CCMoveTo:create(1, ccp(240, spH-25)), CCMoveTo:create(1, ccp(240, spH-35)), CCMoveTo:create(1, ccp(230, spH-25)), CCMoveTo:create(1, ccp(230, spH-35)), CCDelayTime:create(0.1), CCMoveTo:create(0.4, ccp(80, spH-180)), CCDelayTime:create(0.1), CCMoveTo:create(1, ccp(70, spH-170)), CCMoveTo:create(1, ccp(70, spH-180)), CCMoveTo:create(1, ccp(80, spH-170)), CCMoveTo:create(1, ccp(80, spH-180)), CCDelayTime:create(0.1), CCMoveTo:create(0.4, ccp(265, spH-95)), CCDelayTime:create(0.1), CCMoveTo:create(0.3, ccp(265, spH-94)), CCMoveTo:create(0.4, ccp(265, spH-95))}))) --位移
    end
end

function G_addMainBuildAnimateForSkin75(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin58")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin58_1")

        -- local sx = isWorldlBuild == true and 40 or 0
        -- local sy = isWorldlBuild == true and 20 or 0
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_47.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        local spW,spH = G_getW(skinSp),G_getH(skinSp)

        G_addSp(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),"baseSkin75_shadow.png",{childNum=-1,anchorCcp=ccp(0.5,0.5),noTouch=true,scale=1})

        --glow1,2,3
        for i = 1, 3, 1 do
            G_addOneEff(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),9,"baseSkin75_glow"..i.."_",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,childNum=1})
        end
        --glow4
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2+0,G_getH(skinSp)/2-0),29,"baseSkin75_glow4_",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,childNum=1})
        --烟雾
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),9,"baseSkin75_smoke_",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.1,childNum=1})
        --羽毛
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2,G_getH(skinSp)/2),9,"baseSkin75_feather_",{isblend=false,startIdx=0,delay=0.15,childNum=-1})
        --炮1
        local playTb1={0,0,1,1,2,2,2,3,3,4,4,5,5,6,6,6,7,7,8,8,9,9,10,10,11,12,13,14,15,16}
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2+0,G_getH(skinSp)/2-0),30,"baseSkin75_cannon1_",{isblend=false,playTb=playTb1,startIdx=1,delay=0.1,childNum=1})
        --炮2
        local playTb2={12,13,14,15,16,0,0,1,1,2,2,2,3,3,4,4,5,5,6,6,6,7,7,8,8,9,9,10,10,11}
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2+0,G_getH(skinSp)/2-0),30,"baseSkin75_cannon2_",{isblend=false,playTb=playTb2,startIdx=1,delay=0.1,childNum=1})
        --炮3
        local playTb3={9,9,10,10,11,12,13,14,15,16,0,0,1,1,2,2,2,3,3,4,4,5,5,6,6,6,7,7,8,8}
        G_addOneEff(skinSp,ccp(G_getW(skinSp)/2+0,G_getH(skinSp)/2-0),30,"baseSkin75_cannon3_",{isblend=false,playTb=playTb3,startIdx=1,delay=0.1,childNum=1})
    end
end

function G_addMainBuildAnimateForSkin76(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin59")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin59_2")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_59.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})

        G_addOneEff(skinSp,G_getC(skinSp),10,"mb_fs_59_glow2_",{blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1})
        G_addOneEff(skinSp,G_getC(skinSp),10,"mb_fs_59_glow1_",{blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=2})
        G_addOneEff(skinSp,G_getC(skinSp),10,"mb_fs_59_dz_glow",{blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=3})

        -- 圆环下
        local playTb = {1,2,3,4,5,6,7,8,9,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,9,8,7,6,5,4,3,2,1,1,2,3,4,5,6,7,8,9,10,10,9,8,7,6,5,4,3,2,1}
        G_addOneEff(skinSp,G_getC(skinSp), 70, "mb_fs_59_hdown", {isblend=false, delay = 0.1, chilNum=4, playTb=playTb})


        -- 圆环glow下
        local playTb = {11,11,11,11,11,11,11,11,11,11,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11}
        G_addOneEff(skinSp,G_getC(skinSp), 70, "mb_fs_59_yh_", {delay = 0.1, chilNum=5, playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE}})

        -- 鱼
        local playTb = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,40,41,42,43,44,45,46,47,48,49,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
        G_addOneEff(skinSp,G_getC(skinSp), 70, "mb_fs_59_fish", {isblend=false, delay = 0.1, chilNum=6, playTb=playTb})

        -- 数字9/水球
        local playTb = {1,1,1,1,1,1,1,1,1,1,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
        if G_isGermony()==true then
            G_addOneEff(skinSp,G_getC(skinSp), 70, "mb_fs_59_shuiqiu_", {isblend=false, delay = 0.1, chilNum=8, playTb=playTb})
        else
            G_addOneEff(skinSp,G_getC(skinSp), 70, "mb_fs_59_num9_", {isblend=false, delay = 0.1, chilNum=8, playTb=playTb})
        end

        -- 圆环上
        local playTb = {1,2,3,4,5,6,7,8,9,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,9,8,7,6,5,4,3,2,1,1,2,3,4,5,6,7,8,9,10,10,9,8,7,6,5,4,3,2,1}
        G_addOneEff(skinSp,G_getC(skinSp), 70, "mb_fs_59_hup", {isblend=false, delay = 0.1, chilNum=9, playTb=playTb})

        -- 圆环glow上
        local playTb = {1,2,3,4,5,6,7,8,9,10,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,6,7,8,9,10,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11}
        G_addOneEff(skinSp,G_getC(skinSp), 70, "mb_fs_59_yh_", {delay = 0.1, chilNum=10, playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE}})

        -- 烟花1/2
        local playTb = {14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,1,2,3,4,5,6,7,8,9,10,11,12,13,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14}
        if G_isGermony()==true then
            G_addOneEff(skinSp,G_getC(skinSp), 70, "mb_fs_59_yh1_", {delay = 0.1, chilNum=11, playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        else
            G_addOneEff(skinSp,G_getC(skinSp), 70, "mb_fs_59_yh2_", {delay = 0.1, chilNum=12, playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end

    end
end

-- 2024圣诞节皮肤
function G_addMainBuildAnimateForSkin77(baseSp,posX,posY,scale,isWorldlBuild,isBaseBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin60")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin60_2")

        local sx = isWorldlBuild == true and -15 or 0
        local sy = isWorldlBuild == true and 10 or 0

        local floorSp1 = G_addSp(baseSp,ccp(posX+sx,posY+sy),"baseSkin77_floor1.png",{anchorCcp=ccp(0.5,0.5),childNum=1,noTouch=true,scale=scale,tag=1000})
        local floorSp2 = G_addSp(baseSp,ccp(posX+sx,posY+sy),"baseSkin77_floor2.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale,tag=1001})
        floorSp1:setVisible(isBaseBuild == true)
        floorSp2:setVisible(isBaseBuild == true)
        local skinSp = G_addSp(baseSp,ccp(posX+sx,posY+sy),"baseSkin77_build.png",{anchorCcp=ccp(0.5,0.5),childNum=3,noTouch=true,scale=scale})
        -- 阴影
        G_addSp(skinSp,getCenterPoint(skinSp),"baseSkin77_shadow.png",{anchorCcp=ccp(0.5,0.5),childNum=0,noTouch=true})

        local showTb1 = {{"baseSkin77_snow", 6}, {"baseSkin77_smoke", 5}, {"baseSkin77_l", 5}, {"baseSkin77_r", 1}}
        local showTb2 = {{"baseSkin77_car", 3}, {"baseSkin77_lMan", 4}, {"baseSkin77_rMan", 2}}

        for k, v in pairs(showTb1) do
            G_addOneEff(skinSp, getCenterPoint(skinSp), 9, v[1], {isblend=false, startIdx=0, delay=0.1, childNum=v[2]})
        end

        for k, v in pairs(showTb2) do
            G_addOneEff(skinSp, getCenterPoint(skinSp), 29, v[1], {isblend=false, startIdx=0, playTb=playTb, delay=0.1, childNum=v[2]})
        end
    end
end

function G_addMainBuildAnimateForSkin78(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin78")
        
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"baseSkin78_build.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})

        local firePosY = -10
        G_addOneEff(skinSp,ccp(314,358+firePosY),9,"base78_fireAni_",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=3})
        G_addOneEff(skinSp,ccp(378,325+firePosY),9,"base78_fireAni_",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=3})
        G_addOneEff(skinSp,ccp(314,294+firePosY),9,"base78_fireAni_",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=3})
        G_addOneEff(skinSp,ccp(251,325+firePosY),9,"base78_fireAni_",{startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=3})
        
        local function showLineAni()
            local playTb={0,1,2,3,4,5,6,7,8,9,0,1,2,3,4,5,6,7,8,9,0,1,2,3,4,5,6,7,8,9,0,1,2,3,4,5,6,7,8,9,0,1,2,3,4,5,6,7,8,9}
            local lineAni = G_addOneEff(skinSp, ccp(G_getW(skinSp)/2, G_getH(skinSp)/2), 40, "base78_lineAni_", {isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}, playTb=playTb, delay=0.1, childNum=3})
            lineAni:setOpacity(0)

            local ccFadeInB1 = CCFadeIn:create(1)
            local ccDelayB1=CCDelayTime:create(2.0)
            local ccFadeOutB1 = CCFadeOut:create(1)

            local acArr2 = CCArray:create()
            acArr2:addObject(ccFadeInB1)
            acArr2:addObject(ccDelayB1)
            acArr2:addObject(ccFadeOutB1)

            lineAni:runAction(CCSequence:create(acArr2))
        end
        local function showGlowAni()
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),9,"base78_glowAni_",{isOne=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=4})
        end
        local ccDelayA1=CCDelayTime:create(1.0)
        local ccCallfuncA1 = CCCallFunc:create(showLineAni)
        local ccDelayA2=CCDelayTime:create(2.0)
        local ccCallfuncA2 = CCCallFunc:create(showGlowAni)
        local ccDelayA3=CCDelayTime:create(3.0)

        local acArr1 = CCArray:create()
        acArr1:addObject(ccDelayA1)
        acArr1:addObject(ccCallfuncA1)
        acArr1:addObject(ccDelayA2)
        acArr1:addObject(ccCallfuncA2)
        acArr1:addObject(ccDelayA3)

        skinSp:runAction(CCRepeatForever:create(CCSequence:create(acArr1)))

        local glow0 = G_addSp(skinSp, ccp(G_getW(skinSp)/2, G_getH(skinSp)/2),"base78_glow0.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        glow0:setOpacity(0)
        local ccFadeInC1 = CCFadeIn:create(0.5)
        local ccFadeOutC1 = CCFadeOut:create(0.5)

        local acArr3 = CCArray:create()
        acArr3:addObject(ccFadeInC1)
        acArr3:addObject(ccFadeOutC1)

        glow0:runAction(CCRepeatForever:create(CCSequence:create(acArr3)))

        local cNumTb = {5,5,1,1}
        local sDelay = 0.15
        local delayTb = {4*sDelay,3*sDelay,2*sDelay,1*sDelay}
        for i = 1, 4, 1 do
            local glowi = G_addSp(skinSp, ccp(G_getW(skinSp)/2, G_getH(skinSp)/2 + 120),"base78_glow"..i..".png",{childNum=cNumTb[i],anchorCcp=ccp(0.5,0.5),noTouch=true})
            glowi:setOpacity(0)

            local ccDelayC1=CCDelayTime:create(1.0 + delayTb[i])

            local ccFadeInC1 = CCFadeIn:create(0.5)
            local ccMoveByC1=CCMoveBy:create(0.5,ccp(0,-60))
            local ccSpawnC1 = CCSpawn:createWithTwoActions(ccFadeInC1,ccMoveByC1)

            local ccMoveByC2=CCMoveBy:create(0.5,ccp(0,-60))
            local ccMoveByC3=CCMoveBy:create(0.5,ccp(0,10))
            local ccMoveByC4=CCMoveBy:create(0.5,ccp(0,-10))
            local ccMoveByC5=CCMoveBy:create(0.5,ccp(0,-20))

            local ccFadeOutC1 = CCFadeOut:create(0.5)
            local ccMoveByC6=CCMoveBy:create(0.5,ccp(0,140))
            local ccSpawnC2 = CCSpawn:createWithTwoActions(ccFadeOutC1,ccMoveByC6)

            local ccDelayC2=CCDelayTime:create(2.0 - delayTb[i])

            local acArr3 = CCArray:create()
            acArr3:addObject(ccDelayC1)
            acArr3:addObject(ccSpawnC1)
            acArr3:addObject(ccMoveByC2)
            acArr3:addObject(ccMoveByC3)
            acArr3:addObject(ccMoveByC4)
            acArr3:addObject(ccMoveByC5)
            acArr3:addObject(ccSpawnC2)
            acArr3:addObject(ccDelayC2)

            glowi:runAction(CCRepeatForever:create(CCSequence:create(acArr3)))
        end
    end
end

function G_addMainBuildAnimateForSkin79(baseSp,posX,posY,scale,isMainBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin79")
        local skinSp
        if isMainBuild~=nil and isMainBuild==true then
            skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_179_2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale, childNum=2})
            G_addSp(skinSp,G_getC(skinSp),"base_skin_179.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        else
            skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_179.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=scale})
        end

        G_addOneEff(skinSp,G_getC(skinSp),10,"base_skin_79_hb",{blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, anchorCcp=ccp(0.5,0.5)})
        G_addOneEff(skinSp,G_getC(skinSp),10,"base_skin_79_qq",{blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=2, anchorCcp=ccp(0.5,0.5)})
        local playTb = {15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15}
        G_addOneEff(skinSp,G_getC(skinSp),50,"base_skin_79_hert",{blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=3, playTb=playTb, anchorCcp=ccp(0.5,0.5)})


    end
end

-- 2025 春游活动组皮肤
function G_addMainBuildAnimateForSkin80(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin80")

        local sx = isWorldlBuild == true and 10 or 0
        local sy = isWorldlBuild == true and 20 or 0

        local floorSp1 = G_addSp(baseSp,ccp(posX+sx,posY+sy),"base_skin_80_f1.png",{anchorCcp=ccp(0.5,0.5),childNum=1,noTouch=true,scale=scale})
        local skinSp = G_addSp(baseSp,ccp(posX+sx,posY+sy),"base_skin_80_f2.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})

        local skinW, skinH = G_getW(skinSp), G_getH(skinSp)
        -- glow
        G_addOneEff(skinSp, getCenterPoint(skinSp), 9, "base_skin_80_glow_", {startIdx=0, delay=0.1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        
        -- 装饰
        local picStr = "base_skin_80_deco_"
        local decoSp = G_addSp(skinSp,getCenterPoint(skinSp),"base_skin_80_deco_0.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=2})
        decoSp:runAction(CCRepeatForever:create(G_getActionSequence({G_getImageSequenceAnimate(picStr,0,16,0.1), CCDelayTime:create(6-1.7)})))

        -- 火苗
        local firePosTb = {
            ccp(206, skinH-335), ccp(333, skinH-270), ccp(268, skinH-140), ccp(94, skinH-230)
        }
        for i = 1, #firePosTb, 1 do
            local fireSp = G_addOneEff(skinSp, firePosTb[i], 39, "base_skin_80_fire_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=30, delay=0.1, childNum=2})
            fireSp:setOpacity(0)
            fireSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(1), CCFadeIn:create(0.5), CCDelayTime:create(3), CCFadeOut:create(0.5), CCDelayTime:create(1)})))
        end

        -- 棒棒糖
        local candyDelayInfo = {
            {15, 21, 1.5},
            {19, 25, 1.9},
            {23, 29, 2.3},
        }
        for i = 1, #candyDelayInfo, 1 do

            local picStr = "base_skin_80_candy"..i.."_"
            local candySp = G_addSp(skinSp,getCenterPoint(skinSp),picStr..candyDelayInfo[i][1]..".png",{anchorCcp=ccp(0.5,0.5), isblend=false,noTouch=true,childNum=2})
            candySp:setOpacity(0)
            local function showCandy()
                candySp:setOpacity(255)
            end
            candySp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(candyDelayInfo[i][3]), CCCallFunc:create(showCandy), G_getImageSequenceAnimate(picStr,candyDelayInfo[i][1],candyDelayInfo[i][2],0.1), CCDelayTime:create(4-candyDelayInfo[i][3]-0.7), CCFadeOut:create(1), CCDelayTime:create(1)})))
        end

        -- 碎屑
        local ribbonsSp = G_addOneEff(skinSp, getCenterPoint(skinSp), 39, "base_skin_80_ribbons_", {blendInfo={GL_SRC_ALPHA,GL_ONE},noTouch=true, startIdx=30, delay=0.1, childNum=3})
        ribbonsSp:setOpacity(0)
        ribbonsSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(1.5), CCFadeIn:create(0.5), CCDelayTime:create(2), CCFadeOut:create(1), CCDelayTime:create(1)})))

    end
end

-- 2025 复活节
function G_addMainBuildAnimateForSkin81(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin81")

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_181.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})
        -- egg1
        local playTb = {0,0,0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14}
        G_addOneEff(skinSp,G_getC(skinSp), 50, "base_skin_81_egg_a", {isblend=false, delay = 0.1, chilNum=6, playTb=playTb})

        -- egg2
        local playTb = {0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21}
        local ttsp = G_addOneEff(skinSp,G_getC(skinSp), 50, "base_skin_81_egg_b", {isblend=false, delay = 0.1, chilNum=6, playTb=playTb})

        -- egg3
        local playTb = {0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26}
        local ttsp2 = G_addOneEff(skinSp,G_getC(skinSp), 50, "base_skin_81_egg_c", {isblend=false, delay = 0.1, chilNum=6, playTb=playTb})

        -- egg4
        local playTb = {0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18}
        G_addOneEff(skinSp,G_getC(skinSp), 50, "base_skin_81_egg_d", {isblend=false, delay = 0.1, chilNum=6, playTb=playTb})

        -- egg5
        local playTb = {0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17}
        G_addOneEff(skinSp,G_getC(skinSp), 50, "base_skin_81_egg_e", {isblend=false, delay = 0.1, chilNum=6, playTb=playTb})

        -- egg6
        local playTb = {0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18,18}
        G_addOneEff(skinSp,G_getC(skinSp), 50, "base_skin_81_egg_f", {isblend=false, delay = 0.1, chilNum=6, playTb=playTb})

        -- egg7
        local egg7
        local playTb = {0,1,2,3,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4}
        local function eggCallFun1()
            egg7 = G_addOneEff(skinSp,G_getC(skinSp), 22, "base_skin_81_egg_g", {isblend=false, delay = 0.1, chilNum=6, playTb=playTb, isOne=true})
        end
        local function eggCallFun2()
            if egg7 then
                E_fadeOut(egg7, 0.5)
            end
        end
        local callFunc1=CCCallFunc:create(eggCallFun1)
        local callFunc2=CCCallFunc:create(eggCallFun2)
        local actionArr = CCArray:create()
        actionArr:addObject(CCDelayTime:create(2.8))
        actionArr:addObject(callFunc1)
        actionArr:addObject(CCDelayTime:create(1.7))
        actionArr:addObject(callFunc2)
        actionArr:addObject(CCDelayTime:create(0.5))
        ttsp2:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        
        -- egg glow
        local function eggCallFun1()
            local eggSp = G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_81_egg_gg", {isblend=false, delay = 0.1, chilNum=6, isOne=true})
            -- local actionArr = CCArray:create()
            -- actionArr:addObject(CCDelayTime:create(0.5))
            -- actionArr:addObject(CCFadeTo:create(0.5, 255))
            -- eggSp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        end
        local function eggCallFun2()
            local eggSp = G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_81_egg_gg", {isblend=false, delay = 0.1, chilNum=6, isOne=true})
            local actionArr = CCArray:create()
            actionArr:addObject(CCDelayTime:create(0.5))
            actionArr:addObject(CCFadeTo:create(0.5, 0))
            eggSp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        end
        local callFunc1=CCCallFunc:create(eggCallFun1)
        local callFunc2=CCCallFunc:create(eggCallFun2)
        local actionArr2 = CCArray:create()
        actionArr2:addObject(CCDelayTime:create(3.02))
        actionArr2:addObject(callFunc1)
        actionArr2:addObject(CCDelayTime:create(1))
        actionArr2:addObject(callFunc2)
        actionArr2:addObject(CCDelayTime:create(1))
        ttsp:runAction(CCRepeatForever:create(CCSequence:create(actionArr2)))

        -- pao1
        local playTb = {0,1,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2}
        G_addOneEff(skinSp,G_getC(skinSp), 50, "base_skin_81_pa", {isblend=false, delay = 0.1, chilNum=6, playTb=playTb})
        G_addOneEff(skinSp,G_getC(skinSp), 9, "base_skin_81_ya", {isblend=false, delay = 0.1, chilNum=6, isOne=true})

        -- pao2
        local playTb = {0,1,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2}
        G_addOneEff(skinSp,G_getC(skinSp), 50, "base_skin_81_pb", {isblend=false, delay = 0.1, chilNum=6, playTb=playTb})
        G_addOneEff(skinSp,G_getC(skinSp), 9, "base_skin_81_yb", {isblend=false, delay = 0.1, chilNum=6, isOne=true})

        local psp = G_addSp(skinSp,G_getC(skinSp),"base_skin_81_pc.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})

        -- star
        local function eggCallFun1()
            G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_81_starG", {isblend=false, delay = 0.1, chilNum=6, isOne=true})
        end
        local callFunc1=CCCallFunc:create(eggCallFun1)
        local callFunc2=CCCallFunc:create(eggCallFun1)
        local actionArr2 = CCArray:create()
        actionArr2:addObject(CCDelayTime:create(0.8))
        actionArr2:addObject(callFunc1)
        actionArr2:addObject(CCDelayTime:create(0.6))
        actionArr2:addObject(callFunc2)
        actionArr2:addObject(CCDelayTime:create(3.6))
        psp:runAction(CCRepeatForever:create(CCSequence:create(actionArr2)))
    end
end

-- 2025 五一活动
function G_addMainBuildAnimateForSkin82(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin82")

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_182.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})
        -- 彩带
        local playTb = {0,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
        G_addOneEff(skinSp,G_getC(skinSp), 40, "base_skin_82_cd", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, chilNum=6, playTb=playTb})
        -- 烟花1
        local playTb = {0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
        G_addOneEff(skinSp,G_getC(skinSp), 40, "base_skin_82_yha", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, chilNum=6, playTb=playTb})
        -- 烟花2
        local playTb = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
        G_addOneEff(skinSp,G_getC(skinSp), 40, "base_skin_82_yhb", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, chilNum=6, playTb=playTb})
        -- 烟花3
        local playTb = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,0,0,0,0,0,0,0,0,0,0}
        G_addOneEff(skinSp,G_getC(skinSp), 40, "base_skin_82_yhc", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, chilNum=6, playTb=playTb})
        -- 烟花4
        local playTb = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,0,0,0,0,0}
        G_addOneEff(skinSp,G_getC(skinSp), 40, "base_skin_82_yhd", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, chilNum=6, playTb=playTb})
        -- 烟花5
        local playTb = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10}
        G_addOneEff(skinSp,G_getC(skinSp), 40, "base_skin_82_yhe", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, chilNum=6, playTb=playTb})
        -- 金人1
        local playTb = {1,2,3,4,5,6,7,8,9,10,0,0,0,0,0,0,0,0,0,0}
        G_addOneEff(skinSp,G_getC(skinSp), 20, "base_skin_82_jra", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, chilNum=6, playTb=playTb})
        -- 金人b
        local playTb = {1,2,3,4,5,6,7,8,9,10,0,0,0,0,0,0,0,0,0,0}
        G_addOneEff(skinSp,G_getC(skinSp), 20, "base_skin_82_jrb", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, chilNum=6, playTb=playTb})
    end
end

-- 王者之争 金色骑士
function G_addMainBuildAnimateForSkin83(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin83")

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_83_di.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})

        -- 底座动画
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_83_eff2_", {isblend=true, delay = 0.1, chilNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}})

        local bodySp = G_addSp(skinSp,G_getC(skinSp),"base_skin_83_eff1_1.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        
        local action1 = G_getImageSequenceAnimate("base_skin_83_eff1_",1,15,0.1,false)
        local action2 = G_getImageSequenceAnimate("base_skin_83_eff3_",1,6,0.1,false)
        local action3 = CCDelayTime:create(2)
        local action4 = G_getImageSequenceAnimate("base_skin_83_eff3_",7,10,0.1,false)
        local action5 = G_getImageSequenceAnimate("base_skin_83_eff1_",1,15,0.1,false)
        local seq = G_getActionSequence({action1,action2,action3,action4,action5})
        bodySp:runAction(CCRepeatForever:create(seq))
    end
end

-- 王者之争 紫色骑士
function G_addMainBuildAnimateForSkin84(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin84")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin84_1")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin84_2")

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_84_di.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})

        -- 底座动画
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_84_eff2_", {isblend=true, delay = 0.1, chilNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=2})

        local bodySp = G_addSp(skinSp,G_getC(skinSp),"base_skin_84_eff1_1.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        
        local action1 = G_getImageSequenceAnimate("base_skin_84_eff1_",1,15,0.1,false)
        local action2 = G_getImageSequenceAnimate("base_skin_84_eff3_",1,6,0.1,false)
        local action3 = CCDelayTime:create(2)
        local action4 = G_getImageSequenceAnimate("base_skin_84_eff3_",7,10,0.1,false)
        local action5 = G_getImageSequenceAnimate("base_skin_84_eff1_",1,15,0.1,false)
        local seq = G_getActionSequence({action1,action2,action3,action4,action5})

        local circleSp = G_addOneEff(skinSp,ccp(180,G_getH(skinSp)-225), 10, "base_skin_84_eff5_", {anchorCcp=ccp(0.27,0.653), isblend=false, delay = 0.1, chilNum=2})
        circleSp:setOpacity(0)
        circleSp:setScale(0.01)

        local circle_ac1 = CCDelayTime:create(1.79)
        local circle_ac2 = CCFadeTo:create(0.01,255)
        local circle_ac3 = CCScaleTo:create(0.3,2)
        local circle_ac4 = CCDelayTime:create(2.2)
        local circle_ac5 = CCFadeTo:create(0.49,0)
        local circle_ac6 = CCScaleTo:create(0.01,0.01)
        local circle_ac7 = CCDelayTime:create(1.2)
        local circleSeq = G_getActionSequence({circle_ac1,circle_ac2,circle_ac3,circle_ac4,circle_ac5,circle_ac6,circle_ac7})

        local shipSp = G_addSp(skinSp,G_getC(skinSp),"base_skin_84_eff4_1.png",{anchorCcp=ccp(0.5,0.5),childNum=3,noTouch=true,opacity=0,scale=2})
        G_setBlendFunc(shipSp, GL_SRC_ALPHA, GL_ONE)

        local ship_ac1 = CCDelayTime:create(1.99)
        local ship_ac2 = CCFadeTo:create(0.01,255)
        local ship_ac3 = G_getImageSequenceAnimate("base_skin_84_eff4_",1,8,0.1,false)
        local ship_ac4 = CCDelayTime:create(1.5)
        local ship_ac5 = CCFadeTo:create(0.5,0)
        local ship_ac6 = CCDelayTime:create(1.2)
        local shipSeq = G_getActionSequence({ship_ac1,ship_ac2,ship_ac3,ship_ac4,ship_ac5,ship_ac6})

        circleSp:runAction(CCRepeatForever:create(circleSeq))

        shipSp:runAction(CCRepeatForever:create(shipSeq))

        bodySp:runAction(CCRepeatForever:create(seq))
    end
end

-- 2025 六一活动组皮肤
function G_addMainBuildAnimateForSkin85(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin85")

        local sx = isWorldlBuild == true and 10 or 0
        local sy = isWorldlBuild == true and 20 or 0

        local skinSp = G_addSp(baseSp,ccp(posX+sx,posY+sy),"base_skin_85_build.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})
        local floorSp1 = G_addSp(skinSp,G_getC(skinSp),"base_skin_85_shadow.png",{anchorCcp=ccp(0.5,0.5),childNum=1,noTouch=true,childNum=-1})

        local skinW, skinH = G_getW(skinSp), G_getH(skinSp)
        -- 潜艇、飞机、齿轮、粒子、小气球
        local showInfo = {{"base_skin_85_ship_", 1, 24}, {"base_skin_85_plane_", 0, 9}, {"base_skin_85_wheel_", 0, 9}, {"base_skin_85_glow_", 0, 9}, {"base_skin_85_balloon_", 0, 9}}
        for i = 1, #showInfo, 1 do
            local picStr = showInfo[i][1]
            local timeDelay = 1/(showInfo[i][3] - showInfo[i][2] + 1)
            local isblend = false
            local blendInfo = nil
            if picStr == "base_skin_85_glow_" then
                isblend = true
                blendInfo = {GL_SRC_ALPHA,GL_ONE}
            end
            G_addOneEff(skinSp, getCenterPoint(skinSp), showInfo[i][3], picStr, {startIdx=showInfo[i][2], delay=timeDelay, scale=1, childNum=1, blendInfo=blendInfo, isblend=isblend})
        end

        -- 过山车
        G_addOneEff(skinSp, getCenterPoint(skinSp), 25, "base_skin_85_car_", {startIdx=1, delay=1/25, scale=1, childNum=1, isblend=false})
        -- 小火车
        G_addOneEff(skinSp, getCenterPoint(skinSp), 25, "base_skin_85_train_", {startIdx=1, delay=2/25, scale=1, childNum=1, isblend=false})
        -- 彩虹
        for i = 1, 2, 1 do
            local dir = (i == 1 and "l" or "r")

            local hideSp = G_addSp(skinSp,G_getC(skinSp),"base_skin_85_"..dir.."Rainbow2_30.png",{anchorCcp=ccp(0.5,0.5),childNum=1,noTouch=true,childNum=1})
            local function show2()
                hideSp:setOpacity(255)
            end
            local function hide2()
                hideSp:setOpacity(0)
            end

            local showSp = G_addSp(skinSp,G_getC(skinSp),"base_skin_85_"..dir.."Rainbow1_0.png",{anchorCcp=ccp(0.5,0.5),childNum=1,noTouch=true,childNum=1})
            local function showRainbow()
                showSp:setOpacity(255)
            end
            local function hideRainbow()
                showSp:setOpacity(0)
                -- 彩虹消失
                local aniSeq3 = G_getImageSequenceAnimate("base_skin_85_"..dir.."Rainbow2_", 30, 34, 0.1, false)
                local showFunc = CCCallFunc:create(show2)
                local hideFunc = CCCallFunc:create(hide2)
                hideSp:runAction(G_getActionSequence({showFunc,aniSeq3,hideFunc}))
            end
        
            local aniSeq1 = G_getImageSequenceAnimate("base_skin_85_"..dir.."Rainbow1_", 0, 4, 0.1, false)
            local aniSeq2 = G_getImageSequenceAnimate("base_skin_85_"..dir.."Rainbow1_", 4, 4, 2.5, false)
            local showFunc = CCCallFunc:create(showRainbow)
            local hideFunc = CCCallFunc:create(hideRainbow)
        
            showSp:runAction(CCRepeatForever:create(G_getActionSequence({
                showFunc,aniSeq1,aniSeq2,hideFunc,CCDelayTime:create(1)
            })))
        end

        -- 热气球
        for i = 1, 4, 1 do
            local beginPos = ccp(200, G_getH(skinSp)-200)
            local moveToPos = ccp(200, G_getH(skinSp)-190)
            local balloonSp = G_addSp(skinSp,beginPos,"base_skin_85_b"..i..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=1})
            balloonSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(i), CCMoveTo:create(2, moveToPos), CCMoveTo:create(2, beginPos)})))
        end
    end
end

-- 2025 夏日活动组
function G_addMainBuildAnimateForSkin86(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin86")
        local sx = 0 --isWorldlBuild == true and -18 or 0
        local sy = 0 --isWorldlBuild == true and -60 or 0
        local skinSp = G_addSp(baseSp,ccp(posX+sx,posY+sy),"base_skin_86_build.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})
        local hdh = G_addOneEff(skinSp, getCenterPoint(skinSp), 10, "base_skin_86_hdh", {startIdx=1, delay=0.1, scale=1, childNum=1, blendInfo = {GL_SRC_ALPHA,GL_ONE}})
        local bwg = G_addOneEff(skinSp, getCenterPoint(skinSp), 10, "base_skin_86_bwg", {startIdx=1, delay=0.1, scale=1, childNum=1, blendInfo = {GL_SRC_ALPHA,GL_ONE}})
        local hg = G_addOneEff(skinSp, getCenterPoint(skinSp), 10, "base_skin_86_hg", {startIdx=1, delay=0.1, scale=1, childNum=1, blendInfo = {GL_SRC_ALPHA,GL_ONE}})
        local sdg = G_addOneEff(skinSp, getCenterPoint(skinSp), 10, "base_skin_86_sdg", {startIdx=1, delay=0.1, scale=1, childNum=1, blendInfo = {GL_SRC_ALPHA,GL_ONE}})
        -- 闪电glow1秒钟一个循环，共需播放3个循环，0.5秒开始播放
        -- 0.5-1秒，透明度0到1
        -- 1-3秒，透明度1
        -- 3-3.5秒，透明度从1到0 然后delay0.5秒 开始下一个循环
        local fullSeq = G_getActionSequence({
            CCDelayTime:create(0.5),  
            
            -- 第1循环（0.8-1.8秒）
            CCFadeTo:create(0.5, 255),  -- 淡入0.5秒
            
            -- 第2循环（1.8-2.8秒）
            CCDelayTime:create(2),    -- 保持1秒
            
            -- 第3循环（2.8-3.8秒）
            CCFadeTo:create(0.5, 0),    -- 淡出0.5秒
            CCDelayTime:create(0.5),    -- 补足循环时间
        })
        
        sdg:runAction(CCRepeatForever:create(fullSeq))
    end
end

-- 狂沙翼虎
function G_addMainBuildAnimateForSkin87(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin87")

        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_87_build.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})

        -- 底座动画
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_87_glow1_", {isblend=true, delay = 0.1, chilNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=2})

        local bodySp = G_addSp(skinSp,G_getC(skinSp),"base_skin_87_eff1_1.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})

        local glowSp = G_addSp(skinSp,G_getC(skinSp),"base_skin_87_glow2_1.png",{anchorCcp=ccp(0.5,0.5),childNum=3,noTouch=true, scale=2})
        G_setBlendFunc(glowSp, GL_SRC_ALPHA, GL_ONE)
        
        local action1 = G_getImageSequenceAnimate("base_skin_87_eff1_",1,10,0.2,false)
        local action2 = G_getImageSequenceAnimate("base_skin_87_eff2_",1,10,0.2,false)
        local action3 = G_getImageSequenceAnimate("base_skin_87_eff1_",1,10,0.2,false)
        local seq = G_getActionSequence({action1,action2,action3})
        bodySp:runAction(CCRepeatForever:create(seq))

        local glowDelay1 = CCDelayTime:create(2.8)
        local glowAction = G_getImageSequenceAnimate("base_skin_87_glow2_",1,10,0.1,false)
        local glowDelay2 = CCDelayTime:create(2.2)
        local glowSeq = G_getActionSequence({glowDelay1,glowAction,glowDelay2})
        glowSp:runAction(CCRepeatForever:create(glowSeq))
    end
end

-- 麦芽战舰
function G_addMainBuildAnimateForSkin88(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin88")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin88_1")

        -- 底座
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_88_build.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})

        -- 阴影
        local shadowSp = G_addSp(skinSp,G_getC(skinSp),"base_skin_88_shadow_1.png",{anchorCcp=ccp(0.5,0.5),childNum=5,noTouch=true,scale=2})

        local shadowDt1 = CCDelayTime:create(1.1)
        local shadowAc1 = G_getImageSequenceAnimate("base_skin_88_shadow_",1,10,0.05)
        local shadowDt2 = CCDelayTime:create(0.4)
        local shadowAc2 = G_getImageSequenceAnimate("base_skin_88_shadow_",1,10,0.05)
        local shadowDt3 = CCDelayTime:create(1.5)
        local shadowSeq = G_getActionSequence({shadowDt1,shadowAc1,shadowDt2,shadowAc2,shadowDt3})
        shadowSp:runAction(CCRepeatForever:create(shadowSeq))

        -- 船身
        local boatSp = G_addSp(skinSp,G_getC(skinSp),"base_skin_88_boat_1.png",{anchorCcp=ccp(0.5,0.5),childNum=6,noTouch=true})

        local boatDt1 = CCDelayTime:create(1.1)
        local boatAc1 = G_getImageSequenceAnimate("base_skin_88_boat_",1,10,0.05)
        local boatDt2 = CCDelayTime:create(0.4)
        local boatAc2 = G_getImageSequenceAnimate("base_skin_88_boat_",1,10,0.05)
        local boatDt3 = CCDelayTime:create(1.5)
        local boatSeq = G_getActionSequence({boatDt1,boatAc1,boatDt2,boatAc2,boatDt3})
        boatSp:runAction(CCRepeatForever:create(boatSeq))

        -- 酒桶
        local boxSp = G_addSp(skinSp,G_getC(skinSp),"base_skin_88_box_1.png",{anchorCcp=ccp(0.5,0.5),childNum=7,noTouch=true})

        local boxDt1 = CCDelayTime:create(1.1)
        local boxAc1 = G_getImageSequenceAnimate("base_skin_88_box_",1,10,0.05)
        local boxDt2 = CCDelayTime:create(0.4)
        local boxAc2 = G_getImageSequenceAnimate("base_skin_88_box_",1,10,0.05)
        local boxDt3 = CCDelayTime:create(1.5)
        local boxSeq = G_getActionSequence({boxDt1,boxAc1,boxDt2,boxAc2,boxDt3})
        boxSp:runAction(CCRepeatForever:create(boxSeq))

        -- 炮管
        local gunSp = G_addSp(skinSp,G_getC(skinSp),"base_skin_88_gun_1.png",{anchorCcp=ccp(0.5,0.5),childNum=7,noTouch=true})

        local gunDt1 = CCDelayTime:create(1)
        local gunAc1 = G_getImageSequenceAnimate("base_skin_88_gun_",1,10,0.05)
        local gunDt2 = CCDelayTime:create(0.4)
        local gunAc2 = G_getImageSequenceAnimate("base_skin_88_gun_",1,10,0.05)
        local gunDt3 = CCDelayTime:create(1.6)
        local gunSeq = G_getActionSequence({gunDt1,gunAc1,gunDt2,gunAc2,gunDt3})
        gunSp:runAction(CCRepeatForever:create(gunSeq))

        -- 喷射
        local fireSp = G_addSp(skinSp,G_getC(skinSp),"base_skin_88_glow1_1.png",{anchorCcp=ccp(0.5,0.5),childNum=8,noTouch=true})
        G_setBlendFunc(fireSp, GL_SRC_ALPHA, GL_ONE)

        local fireDt1 = CCDelayTime:create(1.2)
        local fireAc1 = G_getImageSequenceAnimate("base_skin_88_glow1_",1,8,0.1)
        local fireDt2 = CCDelayTime:create(0.1)
        local fireAc2 = G_getImageSequenceAnimate("base_skin_88_glow1_",1,8,0.1)
        local fireDt3 = CCDelayTime:create(1.1)
        local fireSeq = G_getActionSequence({fireDt1,fireAc1,fireDt2,fireAc2,fireDt3})
        fireSp:runAction(CCRepeatForever:create(fireSeq))

        -- 4棵树
        for i = 1, 4, 1 do
            G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_88_tree"..i.."_", {delay = 0.2, childNum=3, isblend=false})
        end

        -- 音响
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_88_eff2_", {delay = 0.1, childNum=10, isblend=false})

        -- 条幅
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_88_eff1_", {delay = 0.2, childNum=1, isblend=false})

        -- 条幅特效
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_88_glow2_", {isblend=true, delay = 0.1, childNum=2, blendInfo={GL_SRC_ALPHA, GL_ONE}})
    end
end

-- 月隐灵鹿
function G_addMainBuildAnimateForSkin89(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin89_1")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin89_2")
        local addx = isWorldlBuild == true and -36 or 0
        local addy = isWorldlBuild == true and 10 or 0

        local skinSp = G_addSp(baseSp,ccp(posX+addx,posY+addy),"base_skin_89_base.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_89_treea", {isblend=false, delay = 0.1, chilNum=1, scale=scale})
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_89_treeb", {isblend=false, delay = 0.1, chilNum=1, scale=scale})
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_89_treec", {isblend=false, delay = 0.1, chilNum=1, scale=scale})
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_89_pb", {isblend=false, delay = 0.1, chilNum=1, scale=scale})
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_89_water", {isblend=true, delay = 0.1, chilNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=scale})

        local sdg = G_addOneEff(skinSp, getCenterPoint(skinSp), 20, "base_skin_89_lcxb", {startIdx=1, delay=0.1, scale=1, childNum=1, blendInfo = {GL_SRC_ALPHA,GL_ONE}})
        local function hideFun()
            sdg:setOpacity(0)
        end
        local function showFun()
            sdg:setOpacity(255)
        end
        local fullSeq = G_getActionSequence({
            CCDelayTime:create(2),
            CCCallFunc:create(hideFun),
            CCDelayTime:create(4),
            CCCallFunc:create(showFun),
        })
        sdg:runAction(CCRepeatForever:create(fullSeq))

        local sdg2 = G_addOneEff(skinSp, getCenterPoint(skinSp), 10, "base_skin_89_lcx", {startIdx=1, delay=0.1, scale=1, childNum=1, blendInfo = {GL_SRC_ALPHA,GL_ONE}})
        sdg2:setOpacity(0)

        local fullSeq = G_getActionSequence({
            CCDelayTime:create(2),
            CCFadeTo:create(0.5, 255),  -- 淡入0.5秒
            CCDelayTime:create(3),
            CCFadeTo:create(0.5, 0),    -- 淡出0.5秒
            -- CCDelayTime:create(0.5),    -- 补足循环时间
        })
        sdg2:runAction(CCRepeatForever:create(fullSeq))

        local moonSp = G_addSp(skinSp,ccp(scale==1 and 160 or 200,G_getH(skinSp)*0.5+130*scale),"base_skin_89_moon.png",{anchorCcp=ccp(0.5,0.5),childNum=0,noTouch=true})
        moonSp:setOpacity(0)
        local fullSeq = G_getActionSequence({
            CCScaleTo:create(0.01, 0.9*scale),
            CCDelayTime:create(2.3),
            CCScaleTo:create(2.7,1*scale),
            CCDelayTime:create(1),    -- 补足循环时间
        })
        moonSp:runAction(CCRepeatForever:create(fullSeq))

        local fullSeq = G_getActionSequence({
            CCDelayTime:create(2.3),
            CCFadeTo:create(0.7, 255),
            CCDelayTime:create(2),
            CCFadeTo:create(1, 0),
        })
        moonSp:runAction(CCRepeatForever:create(fullSeq))
    end
end

function G_addMainBuildAnimateForSkin90(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin90_1")
        local addx = isWorldlBuild == true and -10 or 0
        local addy = isWorldlBuild == true and 10 or 0
        local bScale = scale or 1
        if isWorldlBuild == true then
            bScale = 0.85
        end

        local skinSp = G_addSp(baseSp,ccp(posX+addx,posY+addy),"base_skin_90_base.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=bScale})
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_90_glow_", {isblend=true, delay = 0.1, chilNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
    end
end


-- 金鳞天枢
function G_addMainBuildAnimateForSkin91(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin91")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin91_1")

        -- 底座
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_91_base.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})

        -- 中间 蓝色发光 主体
        G_addOneEff(skinSp,G_getC(skinSp), 10, "base_skin_91_effGlow3_", {delay = 0.1, childNum=2, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})

        -- 四个柱子
        for i = 1, 4, 1 do

            local sp = G_addSp(skinSp, G_getC(skinSp), "base_skin_91_effHand"..i.."_10.png", {anchorCcp=ccp(0.5,0.5), childNum=3, noTouch=true})
            G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)

            local acArr = CCArray:create()
            for j = 1, 5, 1 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("base_skin_91_effHand"..i.."_10.png")
                acArr:addObject(frame)
            end

            for j = 10, 1, -1 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("base_skin_91_effHand"..i.."_"..j..".png")
                acArr:addObject(frame)
            end

            for j = 1, 10, 1 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("base_skin_91_effHand"..i.."_1.png")
                acArr:addObject(frame)
            end

            for j = 1, 10, 1 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("base_skin_91_effHand"..i.."_"..j..".png")
                acArr:addObject(frame)
            end

            for j = 1, 5, 1 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("base_skin_91_effHand"..i.."_10.png")
                acArr:addObject(frame)
            end

            local animation = CCAnimation:createWithSpriteFrames(acArr)
            animation:setDelayPerUnit(0.1)
            local animate = CCAnimate:create(animation)
            sp:runAction(CCRepeatForever:create(animate))
        end

        -- 十字架主体
        local mainSp = G_addSp(skinSp, G_getC(skinSp), "base_skin_91_top.png", {anchorCcp=ccp(0.5,0.5), childNum=5, noTouch=true})
        local acMove1 = CCMoveTo:create(2, ccp(270, G_getH(skinSp)-245))
        local acMove2 = CCMoveTo:create(2, ccp(270, G_getH(skinSp)-270))
        mainSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(acMove1, acMove2)))

        -- 前
        G_addOneEff(mainSp, G_getC(mainSp), 10, "base_skin_91_effFront_", {delay = 0.2, childNum=10, isblend=false})
        -- 闪电发光
        G_addOneEff(mainSp,G_getC(mainSp), 10, "base_skin_91_effGlow2_", {delay = 0.1, childNum=9, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        -- 后
        G_addOneEff(mainSp, G_getC(mainSp), 10, "base_skin_91_effBack_", {delay = 0.2, childNum=8, isblend=false})

        -- 左，右
        for i = 1, 2, 1 do
            local sp = G_addSp(mainSp, G_getC(mainSp), "base_skin_91_eff"..(i==1 and "Left" or "Right").."_5.png", {anchorCcp=ccp(0.5,0.5), childNum=8, noTouch=true})

            local ac1 = G_getImageSequenceAnimate("base_skin_91_eff"..(i==1 and "Left" or "Right").."_", 5, 10, 0.2)
            local ac2 = G_getImageSequenceAnimate("base_skin_91_eff"..(i==1 and "Left" or "Right").."_", 1, 10, 0.2)
            local ac3 = G_getImageSequenceAnimate("base_skin_91_eff"..(i==1 and "Left" or "Right").."_", 1, 5, 0.2)
            local seq = G_getActionSequence({ac1,ac2,ac3})
            sp:runAction(CCRepeatForever:create(seq))
        end

        -- 十字架两侧光柱
        G_addOneEff(mainSp, ccp(135, G_getH(mainSp)-265), 10, "base_skin_91_effGlow1_", {delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        G_addOneEff(mainSp, ccp(307, G_getH(mainSp)-180), 10, "base_skin_91_effGlow1_", {delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})

        -- 两侧的鱼
        for i = 1, 2, 1 do
            local sp = G_addSp(skinSp, G_getC(skinSp), "base_skin_91_effFish"..i.."_1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})
            if i == 1 then
                local ac1 = G_getImageSequenceAnimate("base_skin_91_effFish"..i.."_", 5, 10, 0.2)
                local ac2 = G_getImageSequenceAnimate("base_skin_91_effFish"..i.."_", 1, 10, 0.2)
                local ac3 = G_getImageSequenceAnimate("base_skin_91_effFish"..i.."_", 1, 5, 0.2)
                local seq = G_getActionSequence({ac1,ac2,ac3})
                sp:runAction(CCRepeatForever:create(seq))
            else
                local ac = G_getImageSequenceAnimate("base_skin_91_effFish"..i.."_", 1, 10, 0.2)
                sp:runAction(CCRepeatForever:create(ac))
            end

            G_addOneEff(skinSp, G_getC(skinSp), 10, "base_skin_91_effGlow"..(3+i).."_", {delay = 0.1, childNum=2, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=2})
        end
    end
end

function G_addMainBuildAnimateForSkin92(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin92_1")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin92_2")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin92_3")

        posX = posX + 36
        posY = posY + 20
        -- 底座
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_92_bottom.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})
        G_addOneEff(skinSp, G_getC(skinSp), 9, "base_skin_92_bglow_", {startIdx=0,delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
        
        local function showAni1()
            --0秒开始的动画

            --海鸥 320 320 to 120 435  4s 01 10
            local bPlayTb={}
            for i = 1, 40, 1 do
                table.insert(bPlayTb,(i-1)%8)
            end
            local bird = G_addOneEff(skinSp, G_getC(skinSp), 40, "base_skin_92_bird_", {playTb=bPlayTb,isOne=true,startIdx=1,delay = 0.1, childNum=9, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
            bird:setOpacity(0)
            -- local ccDelayC1=CCDelayTime:create(1.0 + delayTb[i])
            local moveX = 120 - 320
            local moveY = 435 - 320
            local ccFadeInC1 = CCFadeIn:create(1)
            local ccMoveByC1 = CCMoveBy:create(1,ccp(moveX/4,moveY/4))
            local ccSpawnC1 = CCSpawn:createWithTwoActions(ccFadeInC1,ccMoveByC1)

            local ccMoveByC2=CCMoveBy:create(2,ccp(moveX/2,moveY/2))

            local ccFadeOutC1 = CCFadeOut:create(1)
            local ccMoveByC3 = CCMoveBy:create(1,ccp(moveX/4,moveY/4))
            local ccSpawnC2 = CCSpawn:createWithTwoActions(ccFadeOutC1,ccMoveByC3)

            local acArr3 = CCArray:create()
            acArr3:addObject(ccSpawnC1)
            acArr3:addObject(ccMoveByC2)
            acArr3:addObject(ccSpawnC2)

            bird:runAction(CCSequence:create(acArr3))
        end

        local function showAni2()
            --1秒开始的动画

            G_addOneEff(skinSp, G_getC(skinSp), 59, "base_skin_92_main_", {isOne=true, startIdx=0,delay = 0.1, childNum=2, isblend=false, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
            G_addOneEff(skinSp, G_getC(skinSp), 9, "base_skin_92_splash1_", {isOne=true, startIdx=0,delay = 0.1, childNum=3, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})

            --身体水花 6循环 透明度变化
            local sPlayTb={}
            for i = 1, 60, 1 do
                table.insert(sPlayTb,(i-1)%9)
            end
            local sp3 = G_addOneEff(skinSp, G_getC(skinSp), 60, "base_skin_92_splash3_", {playTb=sPlayTb,isOne=true,startIdx=1,delay = 0.1, childNum=9, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
            sp3:setOpacity(0)
            local ccFadeInC1 = CCFadeIn:create(2)
            local ccDelayC1 = CCDelayTime:create(3)
            local ccFadeOutC1 = CCFadeOut:create(1)

            local acArr3 = CCArray:create()
            acArr3:addObject(ccFadeInC1)
            acArr3:addObject(ccDelayC1)
            acArr3:addObject(ccFadeOutC1)

            sp3:runAction(CCSequence:create(acArr3))
        end

        local function showAni3()
            --1.6秒开始的动画

            G_addOneEff(skinSp, G_getC(skinSp), 1, "base_skin_92_punchglow_", {isOne=true, startIdx=0,delay = 0.1, childNum=5, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
        end

        local function showAni4()
            --1.7秒开始的动画

            G_addOneEff(skinSp, G_getC(skinSp), 17, "base_skin_92_whirlpool_", {isOne=true, startIdx=0,delay = 0.1, childNum=1, isblend=false, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
            G_addOneEff(skinSp, G_getC(skinSp), 5, "base_skin_92_hit_", {isOne=true, startIdx=0,delay = 0.1, childNum=2, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
        end

        local function showAni5()
            --2.3秒开始的动画

            G_addOneEff(skinSp, G_getC(skinSp), 6, "base_skin_92_splash2_", {isOne=true, startIdx=0,delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
        end

        local function showAni6()
            --6.4秒开始的动画

            G_addOneEff(skinSp, G_getC(skinSp), 9, "base_skin_92_splash4_", {isOne=true, startIdx=0,delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
        end
        local fullSeq = G_getActionSequence({
            CCCallFunc:create(showAni1),
            CCDelayTime:create(1),
            CCCallFunc:create(showAni2),
            CCDelayTime:create(0.6),
            CCCallFunc:create(showAni3),
            CCDelayTime:create(0.1),
            CCCallFunc:create(showAni4),
            CCDelayTime:create(0.6),
            CCCallFunc:create(showAni5),
            CCDelayTime:create(4.1),
            CCCallFunc:create(showAni6),
            CCDelayTime:create(1.6),
        })
        skinSp:runAction(CCRepeatForever:create(fullSeq))

        
    end
end

function G_addMainBuildAnimateForSkin93(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin93")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin93_2")

        -- posX = posX + 36
        -- posY = posY + 20
        -- 底座
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_93_base.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=scale})
        G_addOneEff(skinSp, G_getC(skinSp), 10, "base_skin_93_baseGlow", {delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, scale=1})
        local playTb = {1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,10,9,8,7,6,5,4,3,2,1,10,10,9,8,7,6,5,4,3,2,1}
        G_addOneEff(skinSp,G_getC(skinSp), 40, "base_skin_93_lightGlow", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, chilNum=6, playTb=playTb})
        
        local function showAni1()
            G_addOneEff(skinSp, G_getC(skinSp), 10, "base_skin_93_wait", {delay = 0.1, childNum=1, isblend=false, isOne=true})
        end

        local function showAni2()
            G_addOneEff(skinSp, G_getC(skinSp), 20, "base_skin_93_fly", {delay = 0.1, childNum=1, isblend=false, isOne=true})
        end

        local function showAni3()
            G_addOneEff(skinSp, G_getC(skinSp), 10, "base_skin_93_sdGlow", {delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
        end

        local function showAni4()
            G_addOneEff(skinSp, G_getC(skinSp), 10, "base_skin_93_wait", {delay = 0.1, childNum=1, isblend=false, isOne=true})
        end

        local fullSeq = G_getActionSequence({
            CCCallFunc:create(showAni1),
            CCDelayTime:create(1),
            CCCallFunc:create(showAni2),
            CCDelayTime:create(0.5),
            CCCallFunc:create(showAni3),
            CCDelayTime:create(1.5),
            CCCallFunc:create(showAni4),
            CCDelayTime:create(1),
        })
        skinSp:runAction(CCRepeatForever:create(fullSeq))

        
    end
end

function G_addMainBuildAnimateForSkin94(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin94")
        local addx = isWorldlBuild == true and 20 or 0
        local addy = isWorldlBuild == true and -40 or 0
        local bScale = scale or 1
        if isWorldlBuild == true then
            bScale = 0.8
        end
        -- 墙
        local skinSp = G_addSp(baseSp,ccp(posX+addx,posY+addy),"base_skin_94_base.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,scale=bScale})
        
        -- 水面
        G_addOneEff(skinSp, G_getC(skinSp), 9, "base_skin_94_water_", {startIdx=0, delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        
        -- 马
        local horseSp = G_addSp(skinSp,G_getC(skinSp),"base_skin_94_horse_0.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,isblend=false})
        horseSp:setOpacity(0)

        local function showHorse()
            horseSp:setOpacity(255)
        end
        local function hideHorse()
            horseSp:setOpacity(0)
        end
        local seq_horse = G_getImageSequenceAnimate("base_skin_94_horse_", 0, 41, 0.1, false)
        
        horseSp:runAction(CCRepeatForever:create(G_getActionSequence({CCCallFunc:create(showHorse),seq_horse,CCCallFunc:create(hideHorse), CCDelayTime:create(8.8)})))

        -- 主建筑
        local sp_build = G_addSp(skinSp,G_getC(skinSp),"base_skin_94_build_30.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true,isblend=false})
        -- G_setBlendFunc(sp_build, GL_SRC_ALPHA, GL_ONE)

        sp_build:setOpacity(0)
        local function showBuild()
            sp_build:setOpacity(255)
        end
        local function hideBuild()
            sp_build:setOpacity(0)
        end
        local seq1_build = G_getImageSequenceAnimate("base_skin_94_build_", 30,49, 0.1, false)
        local seq2_build = G_getImageSequenceAnimate("base_skin_94_build_", 50,50, 5, false)
        local seq3_build = G_getImageSequenceAnimate("base_skin_94_build_", 70,84, 0.1, false)
        sp_build:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(3), CCCallFunc:create(showBuild),seq1_build, seq2_build, seq3_build,CCCallFunc:create(hideBuild), CCDelayTime:create(1.5)})))
        
    end
end

function G_addMainBuildAnimateForSkin95(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin95")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_67.png",{opacity111 = 0,anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        G_addOneEff(skinSp, getCenterPoint(skinSp), 30, "base_skin_95_eff", {delay = 5 / 30, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        G_addSp(skinSp,getCenterPoint(skinSp),"base_skin_95.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        if isWorldlBuild then
            skinSp:setScale(0.67)
        end
    end
end

function G_addMainBuildAnimateForSkin96(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin96")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_68.png",{opacity111 = 0,anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        local centerPos = getCenterPoint(skinSp)
        local lowOpacity = math.floor(255 * 0.25 + 0.5)

        -- 底座
        G_addSp(skinSp, centerPos, "base_skin_196.png", {anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})
        -- 蛋glow（4秒循环：0.25 -> 1 -> 0.25 -> 1 -> 0.25）
        local eggGlowSp = G_addSp(skinSp, centerPos, "base_skin_196_egg_g.png", {anchorCcp=ccp(0.5,0.5), childNum=3, noTouch=true})
        eggGlowSp:setOpacity(lowOpacity)
        eggGlowSp:runAction(CCRepeatForever:create(G_getActionSequence({
            CCFadeTo:create(1, 255),
            CCFadeTo:create(1, lowOpacity),
            CCFadeTo:create(1, 255),
            CCFadeTo:create(1, lowOpacity),
        })))
        -- G_setBlendFunc(eggGlowSp, GL_SRC_ALPHA, GL_ONE)
        -- 蛋本体
        G_addSp(skinSp, centerPos, "base_skin_196_egg.png", {anchorCcp=ccp(0.5,0.5), childNum=4, noTouch=true})

        -- 粒子1/2/3：按需求在4秒循环内分时启动
        local function addParticleLoop(prefix, startDelay, childNum)
            local pSp = G_addSp(skinSp, centerPos, prefix.."1.png", {anchorCcp=ccp(0.5,0.5), childNum=childNum, noTouch=true})
            pSp:setOpacity(0)
            G_setBlendFunc(pSp, GL_SRC_ALPHA, GL_ONE)

            local showFunc = CCCallFunc:create(function()
                pSp:setOpacity(255)
            end)
            local hideFunc = CCCallFunc:create(function()
                pSp:setOpacity(0)
            end)
            local anim = G_getImageSequenceAnimate(prefix, 1, 18, 0.1, false)
            local remainDelay = 4 - startDelay - 1.8
            if remainDelay < 0 then
                remainDelay = 0
            end
            pSp:runAction(CCRepeatForever:create(G_getActionSequence({
                CCDelayTime:create(startDelay),
                showFunc,
                anim,
                hideFunc,
                CCDelayTime:create(remainDelay),
            })))
        end

        addParticleLoop("base_skin_196_lz1_", 0, 2)    -- 蛋下层
        addParticleLoop("base_skin_196_lz2_", 0.8, 5)  -- 蛋上层
        addParticleLoop("base_skin_196_lz3_", 1.6, 6)  -- 蛋上层

        -- 粒子4：1秒一个循环，持续循环播放
        local p4Sp = G_addSp(skinSp, centerPos, "base_skin_196_lz4_1.png", {anchorCcp=ccp(0.5,0.5), childNum=7, noTouch=true})
        p4Sp:runAction(CCRepeatForever:create(G_getImageSequenceAnimate("base_skin_196_lz4_", 1, 10, 0.1, false)))
        G_setBlendFunc(p4Sp, GL_SRC_ALPHA, GL_ONE)

        if isWorldlBuild then
            skinSp:setScale(0.67)
        end
    end
end

function G_addMainBuildAnimateForSkin97(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin97")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_69.png",{opacity111 = 0,anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        local centerPos = getCenterPoint(skinSp)
        -- 底座
        G_addSp(skinSp, centerPos, "base_skin_197.png", {anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})

        -- 兔子：3秒播放后停留最后一帧3秒，整体6秒循环
        local rabbitSp = G_addSp(skinSp, centerPos, "base_skin_197_tz_1.png", {anchorCcp=ccp(0.5,0.5), childNum=3, noTouch=true})
        rabbitSp:runAction(CCRepeatForever:create(G_getActionSequence({
            G_getImageSequenceAnimate("base_skin_197_tz_", 1, 30, 0.1, false),
            G_getImageSequenceAnimate("base_skin_197_tz_", 1, 1, 3, false),
        })))

        -- 眼睛glow：与兔子动画同步播放
        local eyeGlowSp = G_addSp(skinSp, centerPos, "base_skin_197_yj_g1.png", {anchorCcp=ccp(0.5,0.5), childNum=4, noTouch=true})
        eyeGlowSp:runAction(CCRepeatForever:create(G_getActionSequence({
            G_getImageSequenceAnimate("base_skin_197_yj_g", 1, 30, 0.1, false),
            G_getImageSequenceAnimate("base_skin_197_yj_g", 30, 30, 3, false),
        })))

        -- glow1~4：2秒一轮(0->1->0)，共3轮组成6秒循环
        local function addGlowLoop(picName, childNum)
            local glowSp = G_addSp(skinSp, centerPos, picName, {anchorCcp=ccp(0.5,0.5), childNum=childNum, noTouch=true})
            glowSp:setOpacity(0)
            local glowRound = G_getActionSequence({CCFadeTo:create(1, 255), CCFadeTo:create(1, 0)})
            glowSp:runAction(CCRepeatForever:create(CCRepeat:create(glowRound, 3)))
        end

        addGlowLoop("base_skin_197_glow1.png", 2)
        addGlowLoop("base_skin_197_glow2.png", 2)
        addGlowLoop("base_skin_197_glow3.png", 2)
        addGlowLoop("base_skin_197_glow4.png", 2)

        if isWorldlBuild then
            skinSp:setScale(0.67)
        end
    end
end

function G_addMainBuildAnimateForSkin98(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin98")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"mainBuild_forSkin_70.png",{opacity111 = 0,anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        local centerPos = getCenterPoint(skinSp)
        -- 底座
        G_addSp(skinSp, centerPos, "base_skin_198.png", {anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})

        -- 以 540*400 为基准的坐标转换
        local function getPosByRef(x, y)
            return ccp(centerPos.x + (x - 270), centerPos.y + (y - 200))
        end

        -- 在4秒循环内，按指定时间点播放一次序列帧
        local function addCycleAnim(startPic, prefix, startIdx, endIdx, perUnit, startDelay, childNum, isBlend)
            local effSp = G_addSp(skinSp, centerPos, startPic, {anchorCcp=ccp(0.5,0.5), childNum=childNum, noTouch=true})
            effSp:setOpacity(0)
            if isBlend == true then
                G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
            end

            local showFunc = CCCallFunc:create(function()
                effSp:setOpacity(255)
            end)
            local hideFunc = CCCallFunc:create(function()
                effSp:setOpacity(0)
            end)

            local playAnim = G_getImageSequenceAnimate(prefix, startIdx, endIdx, perUnit, false)
            local playTime = (endIdx - startIdx + 1) * perUnit
            local remainTime = 4 - startDelay - playTime
            if remainTime < 0 then
                remainTime = 0
            end

            effSp:runAction(CCRepeatForever:create(G_getActionSequence({
                CCDelayTime:create(startDelay),
                showFunc,
                playAnim,
                hideFunc,
                CCDelayTime:create(remainTime),
            })))
            return effSp
        end

        -- 风车：2秒一个循环，循环播放
        local windmillSp = G_addSp(skinSp, centerPos, "base_skin_198_fc_1.png", {anchorCcp=ccp(0.5,0.5), childNum=2, noTouch=true})
        windmillSp:runAction(CCRepeatForever:create(G_getImageSequenceAnimate("base_skin_198_fc_", 1, 20, 0.1, false)))

        -- 水流/水面：1秒一个循环
        local waterFlowSp = G_addSp(skinSp, centerPos, "base_skin_198_sl_1.png", {anchorCcp=ccp(0.5,0.5), childNum=3, noTouch=true})
        waterFlowSp:runAction(CCRepeatForever:create(G_getImageSequenceAnimate("base_skin_198_sl_", 1, 10, 0.1, false)))
        local waterSurfaceSp = G_addSp(skinSp, centerPos, "base_skin_198_sm_1.png", {anchorCcp=ccp(0.5,0.5), childNum=4, noTouch=true})
        waterSurfaceSp:runAction(CCRepeatForever:create(G_getImageSequenceAnimate("base_skin_198_sm_", 1, 10, 0.1, false)))

        -- 开炮：4秒循环
        addCycleAnim("base_skin_198_p1_1.png", "base_skin_198_p1_", 1, 5, 1/30, 0, 5, false)
        addCycleAnim("base_skin_198_kp1g_1.png", "base_skin_198_kp1g_", 1, 7, 0.1, 0.1, 6, true)

        addCycleAnim("base_skin_198_p2_1.png", "base_skin_198_p2_", 1, 5, 1/30, 0.5, 5, false)
        addCycleAnim("base_skin_198_kp2g_1.png", "base_skin_198_kp2g_", 1, 7, 0.1, 0.6, 6, true)

        addCycleAnim("base_skin_198_p3_1.png", "base_skin_198_p3_", 1, 5, 1/30, 2, 5, false)
        addCycleAnim("base_skin_198_p4_1.png", "base_skin_198_p4_", 1, 5, 1/30, 2, 5, false)
        addCycleAnim("base_skin_198_kp34g_1.png", "base_skin_198_kp34g_", 1, 8, 0.1, 2.1, 6, true)

        -- 船：2秒循环（上下位移+摇摆）
        local shipSp = G_addSp(skinSp, getPosByRef(413, 196), "base_skin_198_ship.png", {anchorCcp=ccp(0.5,0.5), childNum=7, noTouch=true})
        shipSp:runAction(CCRepeatForever:create(G_getActionSequence({
            CCMoveTo:create(1, getPosByRef(413, 197)),
            CCMoveTo:create(1, getPosByRef(413, 196)),
        })))
        shipSp:runAction(CCRepeatForever:create(G_getActionSequence({
            CCRotateTo:create(0.5, -2),
            CCRotateTo:create(1, 2),
            CCRotateTo:create(0.5, 0),
        })))

        -- 鸭子：2秒循环（上下位移+摇摆）
        local duckSp = G_addSp(skinSp, getPosByRef(267, 267), "base_skin_198_yz.png", {anchorCcp=ccp(0.5,0.5), childNum=7, noTouch=true})
        duckSp:runAction(CCRepeatForever:create(G_getActionSequence({
            CCMoveTo:create(1, getPosByRef(267, 265)),
            CCMoveTo:create(1, getPosByRef(267, 267)),
        })))
        duckSp:runAction(CCRepeatForever:create(G_getActionSequence({
            CCRotateTo:create(0.5, -2),
            CCRotateTo:create(1, 2),
            CCRotateTo:create(0.5, 0),
        })))

        if isWorldlBuild then
            skinSp:setScale(0.67)
        end
    end
end

-- local circleEff = G_getImageSequenceAnimate("base_wall_eff7_circle", 1, 10, tPer)
-- local circleEffSp = G_addSp(parentNode, ccp(x,y), "base_wall_eff7_circle1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3, opacity=0, scale = wall7Scale, tag=3333+2})
-- G_setBlendFunc(circleEffSp, GL_SRC_ALPHA, GL_ONE)
-- circleEffSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(tPer*11),CCFadeIn:create(tFade),circleEff,CCFadeOut:create(tFade),CCDelayTime:create(tDiff-tPer*3)})))

-- local fireDelayT1 = CCDelayTime:create(2)
--             local fireScale1 = CCScaleTo:create(0.3, fireScaleTb[k])
--             local fireFade1 = CCFadeIn:create(0.3)
--             local fireSpawn1 = CCSpawn:createWithTwoActions(fireFade1, fireScale1)
--             local fireDelayT2 = CCDelayTime:create(1.2)
--             local fireFade2 = CCFadeOut:create(0.49)
--             local fireScale2 = CCScaleTo:create(0.01, 0.01)
--             local fireDelayT3 = CCDelayTime:create(1)
--             local fireSeq = G_getActionSequence({fireDelayT1,fireSpawn1,fireDelayT2,fireFade2,fireScale2,fireDelayT3})
--             fireSp:runAction(CCRepeatForever:create(fireSeq))

function G_addMainBuildAnimateForSkin99(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin99")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin99_2")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_199_3.png",{opacity = 0,anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        -- baseSp:setOpacity(0)
        skinSp:setOpacity(0)
        local skinSpH = G_getH(skinSp)
        local centerPos = getCenterPoint(skinSp)
        -- 底座
        -- G_addSp(skinSp, centerPos, "base_skin_199_3.png", {anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})

        local childIndex = 100
        local function addParticleLoop(nameStr, startDelay, childNum, len, playNum, posTb)
            local playNum = playNum or 1
            local posTb = posTb or centerPos
            local pSp = G_addSp(skinSp, posTb, nameStr.."1.png", {anchorCcp=ccp(0.5,0.5), childNum=childNum, noTouch=true})
            pSp:setOpacity(0)
            G_setBlendFunc(pSp, GL_SRC_ALPHA, GL_ONE)

            local showFunc = CCCallFunc:create(function()
                G_addOneEff(skinSp, posTb, len, nameStr, {delay = 0.1, childNum=childNum, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
            end)
            -- local anim = G_getImageSequenceAnimate(nameStr, 1, len, 0.1, false)
            local remainDelay = 9 - startDelay - len*0.1*playNum
            if remainDelay < 0 then
                remainDelay = 0
            end
            local tb = {}
            table.insert(tb, CCDelayTime:create(startDelay))
            for i=1,playNum do
                table.insert(tb, showFunc)
                table.insert(tb, CCDelayTime:create(len*0.1))
            end
            table.insert(tb, CCDelayTime:create(remainDelay))
            pSp:runAction(CCRepeatForever:create(G_getActionSequence(tb)))
        end


        -- 顶部glow 1秒钟一个循环，0-6秒播放6个循环
        -- local playTb = {1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
        -- G_addOneEff(skinSp, centerPos, 10, "base_skin_199_top", {delay = 0.1, childNum=2, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, playTb=playTb})
        addParticleLoop("base_skin_199_top", 0, childIndex, 10, 6)
        childIndex = childIndex - 1

        -- 顶部glow 6.5-8.5秒播放2个循环，位置：270，415
        -- local playTb = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,0,0,0,0,0}
        -- G_addOneEff(skinSp, centerPos, 10, "base_skin_199_top", {delay = 0.1, childNum=2, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, playTb=playTb})
        addParticleLoop("base_skin_199_top", 6.5, childIndex, 10, 1, ccp(270,skinSpH-415))
        childIndex = childIndex - 1

        -- 能量glow 3秒开始播放
        -- local playTb = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
        -- G_addOneEff(skinSp, centerPos, 15, "base_skin_199_nl", {delay = 0.1, childNum=3, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, playTb=playTb})
        addParticleLoop("base_skin_199_nl", 3, childIndex, 15)
        childIndex = childIndex - 1

        local sjChildIndex = childIndex
        -- 升降动画，0-6秒第一帧持续  6-6.5秒，正序播放序列帧  6.5-8.5秒，最后一帧持续  8.5-9秒， 倒序播放序列帧
        -- local playTb = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,4,3,2,1}
        -- G_addOneEff(skinSp, centerPos, 5, "base_skin_199_sj", {delay = 0.1, childNum=4, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, playTb=playTb})
        local pSp = G_addSp(skinSp, centerPos, "base_skin_199_sj1.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        local pSp2 = G_addSp(skinSp, centerPos, "base_skin_199_sj6.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        -- G_setBlendFunc(pSp, GL_SRC_ALPHA, GL_ONE)

        local showFunc0 = CCCallFunc:create(function()
            pSp:setOpacity(255)
            pSp2:setOpacity(0)
        end)
        local showFunc1 = CCCallFunc:create(function()
            pSp:setOpacity(0)
            pSp2:setOpacity(0)
            G_addOneEff(skinSp, centerPos, 6, "base_skin_199_sj", {delay = 0.1, childNum=childIndex, isblend=false, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
        end)
        local showFunc2 = CCCallFunc:create(function()
            pSp:setOpacity(0)
            pSp2:setOpacity(255)
        end)
        local showFunc3 = CCCallFunc:create(function()
            pSp:setOpacity(0)
            pSp2:setOpacity(0)
            local playTb = {6,5,4,3,2,1}
            G_addOneEff(skinSp, centerPos, 6, "base_skin_199_sj", {delay = 0.1, childNum=childIndex, isblend=false, blendInfo={GL_SRC_ALPHA, GL_ONE}, playTb=playTb, isOne=true})
        end)

        local tb = {}
        table.insert(tb, showFunc0)
        table.insert(tb, CCDelayTime:create(6))
        table.insert(tb, showFunc1)
        table.insert(tb, CCDelayTime:create(0.5))
        table.insert(tb, showFunc2)
        table.insert(tb, CCDelayTime:create(2))
        table.insert(tb, showFunc3)
        table.insert(tb, CCDelayTime:create(0.5))
        pSp:runAction(CCRepeatForever:create(G_getActionSequence(tb)))
        childIndex = childIndex - 1

        -- 底座glow 1秒钟一个循环，共播放9个循环
        addParticleLoop("base_skin_199_dz", 0, childIndex, 10, 9)
        -- G_addOneEff(skinSp, centerPos, 10, "base_skin_199_dz", {delay = 0.1, childNum=childIndex, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        childIndex = childIndex - 1

        -- 小飞船1，0.5秒开始播放第一个循环，3秒开始播放第二个循环
        local xfc1 = G_addSp(skinSp, centerPos, "base_skin_199_xfca1.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        pSp:setOpacity(0)
        local flyFun1 = CCCallFunc:create(function()
            G_addOneEff(skinSp, centerPos, 13, "base_skin_199_xfca", {delay = 0.1, childNum=childIndex, isblend=false, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
        end)
        local tb = {}
        table.insert(tb, CCDelayTime:create(0.5))
        table.insert(tb, flyFun1)
        table.insert(tb, CCDelayTime:create(2.5))
        table.insert(tb, flyFun1)
        table.insert(tb, CCDelayTime:create(6))
        xfc1:runAction(CCRepeatForever:create(G_getActionSequence(tb)))
        childIndex = childIndex - 1

        -- 小飞船2，0.7秒开始播放第一个循环，3.2秒开始播放第二个循环
        local xfc2 = G_addSp(skinSp, centerPos, "base_skin_199_xfcb1.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        pSp:setOpacity(0)
        local flyFun2 = CCCallFunc:create(function()
            G_addOneEff(skinSp, centerPos, 13, "base_skin_199_xfcb", {delay = 0.1, childNum=childIndex, isblend=false, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
        end)
        local tb = {}
        table.insert(tb, CCDelayTime:create(0.7))
        table.insert(tb, flyFun2)
        table.insert(tb, CCDelayTime:create(3.2-0.7))
        table.insert(tb, flyFun2)
        table.insert(tb, CCDelayTime:create(9-3.2))
        xfc2:runAction(CCRepeatForever:create(G_getActionSequence(tb)))
        childIndex = childIndex - 1

        -- 小飞船3，0.9秒开始播放第一个循环，3.4秒开始播放第二个循环
        local xfc3 = G_addSp(skinSp, centerPos, "base_skin_199_xfcc1.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        pSp:setOpacity(0)
        local flyFun3 = CCCallFunc:create(function()
            G_addOneEff(skinSp, centerPos, 13, "base_skin_199_xfcc", {delay = 0.1, childNum=childIndex, isblend=false, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
        end)
        local tb = {}
        table.insert(tb, CCDelayTime:create(0.9))
        table.insert(tb, flyFun3)
        table.insert(tb, CCDelayTime:create(3.4-0.9))
        table.insert(tb, flyFun3)
        table.insert(tb, CCDelayTime:create(9-3.4))
        xfc3:runAction(CCRepeatForever:create(G_getActionSequence(tb)))
        childIndex = childIndex - 1

        -- 小飞船4，1.1秒开始播放第一个循环，3.6秒开始播放第二个循环
        local xfc4 = G_addSp(skinSp, centerPos, "base_skin_199_xfcd1.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        pSp:setOpacity(0)
        local flyFun4 = CCCallFunc:create(function()
            G_addOneEff(skinSp, centerPos, 13, "base_skin_199_xfcd", {delay = 0.1, childNum=childIndex, isblend=false, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
        end)
        local tb = {}
        table.insert(tb, CCDelayTime:create(1.1))
        table.insert(tb, flyFun4)
        table.insert(tb, CCDelayTime:create(3.6-1.1))
        table.insert(tb, flyFun4)
        table.insert(tb, CCDelayTime:create(9-3.6))
        xfc4:runAction(CCRepeatForever:create(G_getActionSequence(tb)))
        childIndex = childIndex - 1

        -- 拆分建筑
        G_addSp(skinSp, centerPos, "base_skin_199_1.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        childIndex = childIndex - 1

        -- 小车1 0-2秒，位置从250，388-350，337；其中0-0.5秒透明度从0到1
        local carSp1 = G_addSp(skinSp, ccp(250,skinSpH-388), "base_skin_199_car1.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        local carShowFun1 = CCCallFunc:create(function()
            carSp1:setPosition(250, skinSpH-388)
            carSp1:setOpacity(0)
        end)
        local carHideFun1 = CCCallFunc:create(function()
            carSp1:setOpacity(0)
        end)
        local moveBy = CCMoveTo:create(2,ccp(350,skinSpH-337))
        local fadeIn = CCFadeIn:create(0.5)
        local twoSpawn = CCSpawn:createWithTwoActions(moveBy, fadeIn)
        carSp1:runAction(CCRepeatForever:create(G_getActionSequence({carShowFun1,twoSpawn,carHideFun1,CCDelayTime:create(7)})))
        childIndex = childIndex - 1

        -- 小车2 2-4秒，位置从350，337-255，290
        local carSp2 = G_addSp(skinSp, ccp(350,skinSpH-337), "base_skin_199_car2.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        local carShowFun2 = CCCallFunc:create(function()
            carSp2:setPosition(350,skinSpH-337)
            carSp2:setOpacity(255)
        end)
        local carHideFun2 = CCCallFunc:create(function()
            carSp2:setOpacity(0)
        end)
        carSp2:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(2),carShowFun2,CCMoveTo:create(2,ccp(255,skinSpH-290)),carHideFun2,CCDelayTime:create(5)})))
        childIndex = childIndex - 1

        -- 方块glow前层 6.5秒开始播放
        addParticleLoop("base_skin_199_fka", 6.5, childIndex, 20)
        -- G_addOneEff(skinSp, centerPos, 15, "base_skin_199_fka", {delay = 0.1, childNum=5, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        childIndex = childIndex - 1

        -- 底座1
        G_addSp(skinSp, centerPos, "base_skin_199_2.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        childIndex = childIndex - 1

        -- 小车3 4-6秒，位置从255，290-145，345
        local carSp3 = G_addSp(skinSp, ccp(255,skinSpH-290), "base_skin_199_car3.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        local carShowFun3 = CCCallFunc:create(function()
            carSp3:setPosition(255,skinSpH-290)
            carSp3:setOpacity(255)
        end)
        local carHideFun3 = CCCallFunc:create(function()
            carSp3:setOpacity(0)
        end)
        carSp3:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(4),carShowFun3,CCMoveTo:create(2,ccp(145,skinSpH-345)),carHideFun3,CCDelayTime:create(3)})))
        childIndex = childIndex - 1

        -- -- 小车4 6-8秒，位置从145，345-250，388，其中6-6.5秒透明度从1到0
        local carSp4 = G_addSp(skinSp, ccp(145,skinSpH-345), "base_skin_199_car3.png", {anchorCcp=ccp(0.5,0.5), childNum=childIndex, noTouch=true})
        local carShowFun4 = CCCallFunc:create(function()
            carSp4:setPosition(145,skinSpH-345)
            carSp4:setOpacity(255)
        end)
        local carHideFun4 = CCCallFunc:create(function()
            carSp4:setOpacity(0)
        end)
        local moveBy = CCMoveTo:create(2,ccp(250,skinSpH-388))
        local fadeOut = CCFadeOut:create(0.5)
        local twoSpawn = CCSpawn:createWithTwoActions(moveBy,fadeOut)
        carSp4:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(6),carShowFun4,twoSpawn,CCDelayTime:create(1),carHideFun4})))
        childIndex = childIndex - 1

        -- 方块glow后层 6.5秒开始播放
        addParticleLoop("base_skin_199_fkb", 6.5, childIndex, 20)
        childIndex = childIndex - 1

        -- 底座2
        G_addSp(skinSp, centerPos, "base_skin_199_3.png", {anchorCcp=ccp(0.5,0.5), childNum=0, noTouch=true})
        childIndex = childIndex - 1
        
        -- 卫星动画，0-3秒播放第一个循环，3-6秒播放第二个循环：
        -- 0-4，在升降动画下层
        -- 5-26，在升降动画上层
        -- 27-39，在升降动画下层
        local pSp = G_addSp(skinSp, centerPos, "base_skin_199_ship1.png", {anchorCcp=ccp(0.5,0.5), childNum=sjChildIndex, noTouch=true})
        pSp:setOpacity(0)
        local downFun = CCCallFunc:create(function()
            skinSp:reorderChild(pSp, sjChildIndex-1)
        end)
        local upFun = CCCallFunc:create(function()
            skinSp:reorderChild(pSp, sjChildIndex+1)
        end)
        local showFun = CCCallFunc:create(function()
            G_addOneEff(pSp, G_getC(pSp), 30, "base_skin_199_ship", {delay = 0.1, childNum=sjChildIndex, isblend=false, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
        end)

        local tb = {}
        table.insert(tb, showFun)
        table.insert(tb, downFun)
        table.insert(tb, CCDelayTime:create(0.5))
        table.insert(tb, upFun)
        table.insert(tb, CCDelayTime:create(2.2))
        table.insert(tb, downFun)
        table.insert(tb, CCDelayTime:create(0.3))

        table.insert(tb, showFun)
        table.insert(tb, downFun)
        table.insert(tb, CCDelayTime:create(0.5))
        table.insert(tb, upFun)
        table.insert(tb, CCDelayTime:create(2.2))
        table.insert(tb, downFun)
        table.insert(tb, CCDelayTime:create(0.3))

        table.insert(tb, CCDelayTime:create(3))
        pSp:runAction(CCRepeatForever:create(G_getActionSequence(tb)))

        -- 飞船动画，0-3秒播放第一个循环，3-6秒播放第二个循环：
        -- 0-25，在升降动画下层
        -- 26-27，在升降动画上层
        -- 28-39，在升降动画下层
        local pSp = G_addSp(skinSp, centerPos, "base_skin_199_wx1.png", {anchorCcp=ccp(0.5,0.5), childNum=sjChildIndex, noTouch=true})
        pSp:setOpacity(0)

        local downFun = CCCallFunc:create(function()
            skinSp:reorderChild(pSp, sjChildIndex-1)
        end)
        local upFun = CCCallFunc:create(function()
            skinSp:reorderChild(pSp, sjChildIndex+1)
        end)
        local showFun = CCCallFunc:create(function()
            G_addOneEff(pSp, G_getC(pSp), 30, "base_skin_199_wx", {delay = 0.1, childNum=sjChildIndex, isblend=false, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})
        end)

        local tb = {}
        table.insert(tb, showFun)
        table.insert(tb, downFun)
        table.insert(tb, CCDelayTime:create(0.5))
        table.insert(tb, upFun)
        table.insert(tb, CCDelayTime:create(2.2))
        table.insert(tb, downFun)
        table.insert(tb, CCDelayTime:create(0.3))

        table.insert(tb, showFun)
        table.insert(tb, downFun)
        table.insert(tb, CCDelayTime:create(0.5))
        table.insert(tb, upFun)
        table.insert(tb, CCDelayTime:create(2.2))
        table.insert(tb, downFun)
        table.insert(tb, CCDelayTime:create(0.3))

        table.insert(tb, CCDelayTime:create(3))
        pSp:runAction(CCRepeatForever:create(G_getActionSequence(tb)))

    end
end

function G_addMainBuildAnimateForSkin100(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin100")
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_100_base.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        local skinSpH = G_getH(skinSp)
        local centerPos = getCenterPoint(skinSp)

        -- 持续
        G_addOneEff(skinSp, centerPos, 9, "base_skin_100_glow_", {startIdx=0, delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})

        -- 雷达动画
        local radarSp = G_addSp(skinSp,centerPos,"base_skin_100_radar_0.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        local rSeq1 = G_getImageSequenceAnimate("base_skin_100_radar_", 0, 4, 0.6, false)
        local rSeq2 = G_getImageSequenceAnimate("base_skin_100_radar_", 4, 4, 1.5, false)
        local rSeq3 = G_getImageSequenceAnimate("base_skin_100_radar_", 5, 9, 0.6, false)
        local rSeq4 = G_getImageSequenceAnimate("base_skin_100_radar_", 0, 0, 1.5, false)
        radarSp:runAction(CCRepeatForever:create(G_getActionSequence({rSeq1, rSeq2, rSeq3, rSeq4})))

        -- 倒序建筑1
        local function showSp6()
            local b6 = G_addSp(skinSp,centerPos,"base_skin_100_b1_9.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
            local function removeSp6()
                b6:removeFromParentAndCleanup(true)
            end
            b6:runAction(G_getActionSequence({G_getImageSequenceAnimate("base_skin_100_b1_", 9, 18, 0.1, false), G_getImageSequenceAnimate("base_skin_100_b1_", 18, 18, 1.1, false), CCCallFunc:create(removeSp6)}))
        end

        -- 建筑5
        local function showSp5()
            local b5 = G_addSp(skinSp,centerPos,"base_skin_100_b5_63.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
            local function removeSp5()
                b5:removeFromParentAndCleanup(true)
                showSp6()
            end
            b5:runAction(G_getActionSequence({G_getImageSequenceAnimate("base_skin_100_b5_", 63, 67, 0.1, false),CCCallFunc:create(removeSp5)}))
        end

        -- 建筑4、黑洞
        local function showSp4()
            local b4 = G_addSp(skinSp,centerPos,"base_skin_100_b4_51.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})

            local function removeSp4()
                showSp5()
                b4:removeFromParentAndCleanup(true)
            end
            b4:runAction(G_getActionSequence({G_getImageSequenceAnimate("base_skin_100_b4_", 51, 53, 0.1, false), G_getImageSequenceAnimate("base_skin_100_b4_", 53, 53, 1, false), CCCallFunc:create(removeSp4)}))

            -- 黑洞
            local hole = G_addSp(skinSp,centerPos,"base_skin_100_hole_53.png",{anchorCcp=ccp(0.5,0.5),childNum=4,noTouch=true, scale=2})
            local function removeHole()
                hole:removeFromParentAndCleanup(true)
            end
            hole:runAction(G_getActionSequence({G_getImageSequenceAnimate("base_skin_100_hole_", 53, 72, 0.1, false), CCCallFunc:create(removeHole)}))

            -- 黑洞glow
            local holeGlow = G_addSp(skinSp,centerPos,"base_skin_100_holeGlow_53.png",{anchorCcp=ccp(0.5,0.5),childNum=5,noTouch=true, scale=2})
            G_setBlendFunc(holeGlow, GL_SRC_ALPHA, GL_ONE)
            local function removeHoleGlow()
                holeGlow:removeFromParentAndCleanup(true)
            end
            holeGlow:runAction(G_getActionSequence({G_getImageSequenceAnimate("base_skin_100_holeGlow_", 53, 72, 0.1, false), CCCallFunc:create(removeHoleGlow)}))
        end

        -- 建筑3
        local function showSp3()
            local b3 = G_addSp(skinSp,centerPos,"base_skin_100_b3_0.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
            local function removeSp3()
                b3:removeFromParentAndCleanup(true)
                showSp4()
            end
            b3:runAction(G_getActionSequence({G_getImageSequenceAnimate("base_skin_100_b3_", 0, 1, 0.1, false), G_getImageSequenceAnimate("base_skin_100_b3_", 0, 1, 0.1, false), G_getImageSequenceAnimate("base_skin_100_b3_", 0, 1, 0.1, false), G_getImageSequenceAnimate("base_skin_100_b3_", 0, 1, 0.1, false), G_getImageSequenceAnimate("base_skin_100_b3_", 0, 1, 0.1, false), G_getImageSequenceAnimate("base_skin_100_b3_", 0, 1, 0.1, false), G_getImageSequenceAnimate("base_skin_100_b3_", 0, 1, 0.1, false), CCCallFunc:create(removeSp3)}))

            -- 蓄力glow
            local power = G_addSp(skinSp,centerPos,"base_skin_100_powerGlow_38.png",{anchorCcp=ccp(0.5,0.5),childNum=3,noTouch=true,scale=2})
            G_setBlendFunc(power, GL_SRC_ALPHA, GL_ONE)
            local function removePower()
                power:removeFromParentAndCleanup(true)
            end
            power:runAction(G_getActionSequence({G_getImageSequenceAnimate("base_skin_100_powerGlow_", 38, 56, 0.1, false), CCCallFunc:create(removePower)}))
        end

        -- 建筑1
        local b1 = G_addSp(skinSp,centerPos,"base_skin_100_b1_0.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        b1:setVisible(false)
        local function showSp1()
            b1:setVisible(true)
        end
        local function hideSp1()
            b1:setVisible(false)

            -- 建筑2
            local b2 = G_addSp(skinSp,centerPos,"base_skin_100_b2_10.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
            local function removeSp2()
                b2:removeFromParentAndCleanup(true)
                showSp3()
            end
            b2:runAction(G_getActionSequence({G_getImageSequenceAnimate("base_skin_100_b2_", 10, 18, 2.5/27, false), G_getImageSequenceAnimate("base_skin_100_b2_", 10, 18, 2.5/27, false), G_getImageSequenceAnimate("base_skin_100_b2_", 10, 18, 2.5/27, false), G_getImageSequenceAnimate("base_skin_100_b2_", 18, 18, 0.2, false), CCCallFunc:create(removeSp2)}))

            -- 转glow
            local glowSp = G_addSp(skinSp,centerPos,"base_skin_100_turn_0.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
            G_setBlendFunc(glowSp, GL_SRC_ALPHA, GL_ONE)
            glowSp:setOpacity(0)
            local function removeTurnGlow()
                glowSp:removeFromParentAndCleanup(true)
            end
            local spawn1 = G_getActionSpawn({CCFadeIn:create(0.25), G_getImageSequenceAnimate("base_skin_100_turn_", 0, 1, 0.125, false)})
            local spawn2 = G_getActionSpawn({CCFadeOut:create(0.25), G_getImageSequenceAnimate("base_skin_100_turn_", 8, 9, 0.125, false)})

            glowSp:runAction(G_getActionSequence({spawn1, G_getImageSequenceAnimate("base_skin_100_turn_", 2, 9, 0.125, false), G_getImageSequenceAnimate("base_skin_100_turn_", 0, 7, 0.125, false), spawn2, CCCallFunc:create(removeTurnGlow)}))

        end
        b1:runAction(CCRepeatForever:create(G_getActionSequence({CCCallFunc:create(showSp1), G_getImageSequenceAnimate("base_skin_100_b1_", 0, 9, 0.1, false), CCCallFunc:create(hideSp1), CCDelayTime:create(8)})))

        if isWorldlBuild then
            skinSp:setScale(0.67)
        end
    end
end

function G_addMainBuildAnimateForSkin101(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin101")
        -- 使用调用方传入的坐标；主基地场景的父节点是CCLayer，不能取父节点中心定位
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_101.png",{anchorCcp=ccp(0.5,0.5),childNum=0,noTouch=true,opacity=0})
        local centerPos = getCenterPoint(skinSp)

        G_addSp(skinSp, centerPos, "base_skin_101.png", {anchorCcp=ccp(0.5,0.5), childNum=0, noTouch=true})

        local function getPosByRef(x, y)
            return ccp(x, 450-y)
        end

        local function addCycleAnim(prefix, startIdx, endIdx, perUnit, startDelay, pos, childNum, scale)
            local effSp = G_addSp(skinSp, pos, prefix..startIdx..".png", {anchorCcp=ccp(0.5,0.5), childNum=childNum, noTouch=true, scale=scale or 1})
            effSp:setOpacity(0)
            G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)

            local showFunc = CCCallFunc:create(function()
                effSp:setOpacity(255)
            end)
            local hideFunc = CCCallFunc:create(function()
                effSp:setOpacity(0)
            end)
            local playTime = (endIdx-startIdx+1)*perUnit
            local remainTime = 4-startDelay-playTime
            if remainTime < 0 then
                remainTime = 0
            end

            effSp:runAction(CCRepeatForever:create(G_getActionSequence({
                CCDelayTime:create(startDelay),
                showFunc,
                G_getImageSequenceAnimate(prefix, startIdx, endIdx, perUnit, false),
                hideFunc,
                CCDelayTime:create(remainTime),
            })))
            return effSp
        end

        G_addSp(skinSp, centerPos, "base_skin_tj.png", {anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})

        local radarPlayTb = {}
        for i=1,12 do
            table.insert(radarPlayTb, i)
        end
        for i=12,1,-1 do
            table.insert(radarPlayTb, i)
        end
        G_addOneEff(skinSp, centerPos, 24, "base_skin_101_ld_", {startIdx=1, delay=2/12, childNum=2, isblend=false, playTb=radarPlayTb})

        G_addOneEff(skinSp, centerPos, 10, "base_skin_101_lmg_", {startIdx=1, delay=0.1, childNum=-3, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})

        G_addOneEff(skinSp, getPosByRef(185,315), 10, "base_skin_101_lzg_", {startIdx=1, delay=0.1, childNum=3, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        G_addOneEff(skinSp, getPosByRef(67,260), 10, "base_skin_101_lzg_", {startIdx=1, delay=0.1, childNum=3, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        local particleSp3 = G_addOneEff(skinSp, getPosByRef(250,315), 10, "base_skin_101_lzg_", {startIdx=1, delay=0.1, childNum=3, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        particleSp3:setFlipX(true)

        addCycleAnim("base_skin_101_xllzg_", 1, 20, 0.1, 1, centerPos, 3)

        local moonPos1 = getPosByRef(225,255)
        local moonPos2 = getPosByRef(225,245)
        local moonSp = G_addSp(skinSp, moonPos1, "base_skin_yl.png", {anchorCcp=ccp(0.5,0.5), childNum=-2, noTouch=true})
        moonSp:runAction(CCRepeatForever:create(G_getActionSequence({
            CCEaseSineInOut:create(CCMoveTo:create(2, moonPos2)),
            CCEaseSineInOut:create(CCMoveTo:create(2, moonPos1)),
        })))

        local moonGlowSp = G_addSp(skinSp, moonPos1, "base_skin_ylg.png", {anchorCcp=ccp(0.5,0.5), childNum=-1, noTouch=true, opacity=255*0.3})
        G_setBlendFunc(moonGlowSp, GL_SRC_ALPHA, GL_ONE)
        moonGlowSp:runAction(CCRepeatForever:create(G_getActionSequence({
            CCEaseSineInOut:create(CCMoveTo:create(2, moonPos2)),
            CCEaseSineInOut:create(CCMoveTo:create(2, moonPos1)),
        })))
        moonGlowSp:runAction(CCRepeatForever:create(G_getActionSequence({
            CCFadeTo:create(0.5, 0),
            CCFadeTo:create(1, 255),
            CCFadeTo:create(0.5, 255*0.5),
            CCFadeTo:create(0.5, 255),
            CCFadeTo:create(0.5, 255*0.3),
            CCFadeTo:create(0.5, 0),
            CCFadeTo:create(0.5, 255*0.3),
        })))

        addCycleAnim("base_skin_101_yh1g_", 1, 10, 0.1, 1.8, getPosByRef(210,105), 5)
        addCycleAnim("base_skin_101_yh2g_", 1, 10, 0.1, 2.2, getPosByRef(110,215), 5)
        addCycleAnim("base_skin_101_yh3g_", 1, 10, 0.1, 2.6, getPosByRef(310,230), 5)
        addCycleAnim("base_skin_101_yh4g_", 1, 10, 0.1, 2.8, getPosByRef(210,170), 5)
        addCycleAnim("base_skin_101_yh1g_", 1, 10, 0.1, 2.9, getPosByRef(120,150), 5, 0.5)
        addCycleAnim("base_skin_101_yh2g_", 1, 10, 0.1, 3, getPosByRef(270,90), 5, 0.5)

        -- 100号世界地图画布为640并缩放0.67；101号画布为450，按等效画布尺寸换算为0.95。
        -- 101号素材的主体视觉中心偏高，世界地图单独下移25，使底座与围墙的包围关系接近100号。
        if isWorldlBuild then
            skinSp:setScale(0.95)
            skinSp:setPosition(ccp(posX, posY - 40))
        end
    end
end

function G_addMainBuildAnimateForSkin102(baseSp,posX,posY,scale,isWorldlBuild)
    if baseSp ~= nil then
        G_ap("boatImage/pressedPkg/buildingAnimForSkin102")
        G_ap("boatImage/pressedPkg/buildingAnimForSkin102_1")
        -- 使用调用方传入的坐标；主基地场景的父节点是CCLayer，不能取父节点中心定位
        local skinSp = G_addSp(baseSp,ccp(posX,posY),"base_skin_102_idle_1.png",{anchorCcp=ccp(0.5,0.5),childNum=0,noTouch=true,opacity=255,scale=scale})

        local acIdle1 = G_getImageSequenceAnimate("base_skin_102_idle_", 1, 10, 0.1, false)
        local acIdle2 = G_getImageSequenceAnimate("base_skin_102_idle_", 1, 10, 0.1, false)
        local acAtk1 = G_getImageSequenceAnimate("base_skin_102_atk_", 1, 40, 0.1, false)
        local acSeq = G_getActionSequence({acIdle1,acIdle2,acAtk1})
        skinSp:runAction(CCRepeatForever:create(acSeq))

        local waterTb = {
            {ccp(220,400), 0.75, 0.5},
            {ccp(420,390), 0.85, 0.8},
            {ccp(170,380), 0.75, 1.1},
            {ccp(265,420), 0.85, 1.4},
            {ccp(370,410), 0.9, 1.7},
            {ccp(315,430), 1, 2},
            {ccp(430,350), 0.65, 2},
        }
        for k, v in pairs(waterTb) do

            local waterSp = G_addSp(skinSp,ccp(v[1].x, G_getH(skinSp) - v[1].y),"base_skin_102_water_1.png",{anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true, scale=v[2], opacity=0})
            G_setBlendFunc(waterSp, GL_SRC_ALPHA, GL_ONE)

            local acDelay1 = CCDelayTime:create(v[3] - 0.01)
            local acFade1 = CCFadeIn:create(0.01)
            local acAnimate = G_getImageSequenceAnimate("base_skin_102_water_", 1, 10, 0.1, false)
            local acFade2 = CCFadeOut:create(0.01)
            local acDelay2 = CCDelayTime:create(6 - 1 - v[3] - 0.01)
            local acSeq = G_getActionSequence({acDelay1,acFade1,acAnimate,acFade2,acDelay2})
            waterSp:runAction(CCRepeatForever:create(acSeq))
        end

        if isWorldlBuild then
            skinSp:setScale(0.85)
            skinSp:setPosition(ccp(posX, posY - 0))
        end
    end
end

function G_getMainBuildAddWall(wallId,parentNode,ptb)
    local parentNode = parentNode
    if not parentNode then return end
    local posCfg = baseWallVoApi:getWallPosCfgById(wallId)
    -- 1 前层 2 后层
    local ptb = ptb or {}
    local scale1 = ptb.scale1 or ((posCfg and posCfg.scale1) or 1.2)        --前层缩放
    local scale2 = ptb.scale2 or ((posCfg and posCfg.scale2) or 1.2)        --后层缩放
    local delay1 = ptb.delay1 or ((posCfg and posCfg.delay1) or 0.1)        --前层tag
    local delay2 = ptb.delay2 or ((posCfg and posCfg.delay2) or 0.1)        --前层tag
    local opacity1 = ptb.opacity1 or ((posCfg and posCfg.opacity1) or 255)        --前层透明度
    local opacity2 = ptb.opacity2 or ((posCfg and posCfg.opacity2) or 255)        --厚层透明度
    local tag1 = ptb.tag1 or 1111           --前层tag
    local tag2 = ptb.tag1 or 2222           --后层tag
    local childNum1 = ptb.childNum1 or ((posCfg and posCfg.childNum1) or -1)    --前层层级
    local childNum2 = ptb.childNum2 or ((posCfg and posCfg.childNum2) or 1)    --后层层级别
    local startIdx1 = ptb.startIdx1 or ((posCfg and posCfg.startIdx1) or 0)    --前层层级
    local startIdx2 = ptb.startIdx2 or ((posCfg and posCfg.startIdx2) or 0)    --后层层级别
    local endIdx1 = ptb.endIdx1 or ((posCfg and posCfg.endIdx1) or 9)         --前层层级
    local endIdx2 = ptb.endIdx2 or ((posCfg and posCfg.endIdx2) or 9)        --后层层级别
    local x1 = ptb.posX1 or parentNode:getContentSize().width*0.5 + ((posCfg and posCfg.x1) or 0)
    local y1 = ptb.posY1 or parentNode:getContentSize().width*0.5 + ((posCfg and posCfg.y1) or 0)
    local x2 = ptb.posX2 or parentNode:getContentSize().width*0.5 + ((posCfg and posCfg.x2) or 0)
    local y2 = ptb.posY2 or parentNode:getContentSize().width*0.5 + ((posCfg and posCfg.y2) or 0)
    local isWorld = ptb.isWorld or false

    local blendInfo= posCfg and posCfg.blendInfo or {GL_SRC_ALPHA,GL_ONE} 
    local isblendF = true
    if posCfg and posCfg.isblendF then
        isblendF = posCfg.isblendF
    end
    local isblendA = true
    if posCfg and posCfg.isblendA then
        isblendA = posCfg.isblendA
    end
    local aniImage1 = "base_wall_blue_front_"
    local aniImage2 = "base_wall_blue_front_"
    if wallId == 1 then     --蓝色
        aniImage1 = "base_wall_blue_front_"
        aniImage2 = "base_wall_blue_after_"
        G_ap("boatImage/pressedPkg/baseWallEffect/baseWallBlueEffect")
    elseif wallId == 2 then --黄色
        aniImage1 = "base_wall_yellow_front_"
        aniImage2 = "base_wall_yellow_after_"
        G_ap("boatImage/pressedPkg/baseWallEffect/baseWallYellowEffect")
    elseif wallId == 3 then --紫色
        aniImage1 = "base_wall_purple_front_"
        aniImage2 = "base_wall_purple_after_"
        G_ap("boatImage/pressedPkg/baseWallEffect/baseWallPurpleEffect")
    elseif wallId == 6 then --单层 特殊处理
        opacity1 = 0
        opacity2 = 255
        aniImage1 = "base_wall_eff_" .. wallId .. "_"
        aniImage2 ="base_wall_eff_" .. wallId .. "_"
        G_ap("boatImage/pressedPkg/baseWallEffect/baseWallEffect_w"..wallId)
    elseif wallId == 9 or wallId == 10 or wallId == 12 then --单层 特殊处理
        opacity1 = 255
        opacity2 = 0
        local showWallId = wallId
        if wallId == 9 or wallId == 10 then
            showWallId = 9
        end
        aniImage1 = "base_wall_eff_"..showWallId.."_"
        aniImage2 ="base_wall_eff_"..showWallId.."_"
        G_ap("boatImage/pressedPkg/baseWallEffect/baseWallEffect_w"..showWallId)
    elseif wallId == 15 then
        G_ap("boatImage/pressedPkg/baseWallEffect/baseWallEffect_w15")
        G_ap("boatImage/pressedPkg/baseWallEffect/baseWallEffect_w15b")
    else -- 4 圣诞树围墙
        aniImage1 = "base_wall_w"..wallId.."_front_"
        aniImage2 = "base_wall_w"..wallId.."_after_"
        if isWorld == true then
            childNum1 = 1
            childNum2 = -1
        end
        G_ap("boatImage/pressedPkg/baseWallEffect/baseWallEffect_w"..wallId)
    end

    if isWorld == true and ptb.skinId then
        if ptb.skinId == 102 then
            if wallId == 23 or wallId == 18 then
                x1 = x1 + 10
                y1 = y1 + 10
                x2 = x2 + 10
                y2 = y2 + 10
            elseif wallId == 22 then
                x1 = x1 + 10
                y1 = y1 + 30
                x2 = x2 + 10
                y2 = y2 + 30
                scale1 = 0.85
                scale2 = 0.85
            elseif wallId == 20 then
                x1 = x1 + 10
                y1 = y1 + 20
                x2 = x2 + 10
                y2 = y2 + 20
            elseif wallId == 14 then
                x1 = x1 + 10
                y1 = y1 + 25
                x2 = x2 + 10
                y2 = y2 + 25
                scale1 = 1
                scale2 = 1
            elseif wallId == 13 then
                x1 = x1 + 10
                y1 = y1 + 30
                x2 = x2 + 10
                y2 = y2 + 30
                scale1 = 1.3
                scale2 = 1.3
            elseif wallId == 11 then
                x1 = x1 + 10
                y1 = y1 + 30
                x2 = x2 + 10
                y2 = y2 + 30
            elseif wallId == 9 then
                x1 = x1 + 10
                y1 = y1 + 35
                x2 = x2 + 10
                y2 = y2 + 35
                scale1 = 1.2
                scale2 = 1.2
            end
        end
    end

    local frontEff,afterEff
    if wallId == 7 then

        G_ap("boatImage/pressedPkg/baseWallEffect/baseWallEffect_w"..wallId)
        local wall7Scale = ptb.wall7Scale or (2 * scale1)

        local x = ptb.wall7PosX or (G_getW(parentNode) * 0.52)
        local y = ptb.wall7PosY or (G_getH(parentNode) * 0.79)

        -- parentNode 为建筑sp
        local bgEff = G_addOneEff(parentNode, ccp(x,y), 10, "base_wall_eff7_bg", {opacity = 255,tag = tag1, delay = 0.1, childNum = -1, startIdx = 1, scale = wall7Scale, blendInfo = {GL_SRC_ALPHA,GL_ONE}})

        local lightEff = G_addOneEff(parentNode, ccp(x,y), 10, "base_wall_eff7_light", {opacity = 255,tag = tag2, delay = 0.1, childNum = 1, startIdx = 1, scale = wall7Scale, blendInfo = {GL_SRC_ALPHA,GL_ONE}})

        local tPer = 0.1
        local tFade = 0.1
        local tDiff = 3
        local lineEff = G_getImageSequenceAnimate("base_wall_eff7_line", 1, 18, tPer)
        local lineEffSp = G_addSp(parentNode, ccp(x,y), "base_wall_eff7_line1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3, opacity=0, scale = wall7Scale, tag=3333+1})
        G_setBlendFunc(lineEffSp, GL_SRC_ALPHA, GL_ONE)
        lineEffSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeIn:create(tFade),lineEff,CCFadeOut:create(tFade),CCDelayTime:create(tDiff)})))

        local circleEff = G_getImageSequenceAnimate("base_wall_eff7_circle", 1, 10, tPer)
        local circleEffSp = G_addSp(parentNode, ccp(x,y), "base_wall_eff7_circle1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3, opacity=0, scale = wall7Scale, tag=3333+2})
        G_setBlendFunc(circleEffSp, GL_SRC_ALPHA, GL_ONE)
        circleEffSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(tPer*11),CCFadeIn:create(tFade),circleEff,CCFadeOut:create(tFade),CCDelayTime:create(tDiff-tPer*3)})))

        local fireEff = G_getImageSequenceAnimate("base_wall_eff7_fire", 1, 15, tPer)
        local fireEffSp = G_addSp(parentNode, ccp(x,y), "base_wall_eff7_fire1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3, opacity=0, scale = wall7Scale, tag=3333+3})
        G_setBlendFunc(fireEffSp, GL_SRC_ALPHA, GL_ONE)
        fireEffSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(tPer*11),CCFadeIn:create(tFade),fireEff,CCFadeOut:create(tFade),CCDelayTime:create(tDiff-tPer*8)})))
    elseif wallId == 14 then
        -- glow
        afterEff = G_addOneEff(parentNode, ccp(x2,y2), 9, "base_wall_w14_glow_", {tag = tag2, delay = 0.1, childNum=childNum2, startIdx = 0,scale=scale2,blendInfo=blendInfo,isblend=isblendA})

        -- 前面的炮火
        frontEff = G_addSp(parentNode, ccp(x1,y1), "base_wall_w14_front_10.png", {tag = tag1, noTouch=true, anchorCcp=ccp(0.5,0.5),scale=scale1})
        frontEff:setOpacity(0)
        local seq_front = G_getImageSequenceAnimate("base_wall_w14_front_", 10, 27, 0.1)
        local function showFront()
            frontEff:setOpacity(255)
        end
        local function hideFront()
            frontEff:setOpacity(0)
        end
        frontEff:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(1.1), CCCallFunc:create(showFront), seq_front, CCCallFunc:create(hideFront), CCDelayTime:create(1.1)})))

        -- 后面的炮火
        local fire_after = G_addSp(afterEff, getCenterPoint(afterEff), "base_wall_w14_after_11.png", {noTouch=true, anchorCcp=ccp(0.5,0.5)})
        fire_after:setOpacity(0)
        local seq_after = G_getImageSequenceAnimate("base_wall_w14_after_", 11, 28, 0.1)
        local function showAfter()
            fire_after:setOpacity(255)
        end
        local function hideAfter()
            fire_after:setOpacity(0)
        end
        fire_after:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(1), CCCallFunc:create(showAfter), seq_after, CCCallFunc:create(hideAfter), CCDelayTime:create(1.2)})))
        -- 开炮
        local bulletSp = G_addSp(frontEff, getCenterPoint(frontEff), "base_wall_w14_shell_4.png", {noTouch=true, anchorCcp=ccp(0.5,0.5)})
        bulletSp:setOpacity(0)
        local seq_bullet = G_getImageSequenceAnimate("base_wall_w14_shell_", 4, 11, 0.9/8)
        bulletSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeIn:create(0.3), seq_bullet, CCFadeOut:create(0.3), CCDelayTime:create(2.5)})))
    elseif wallId == 15 then
        frontEff = G_addOneEff(parentNode, ccp(x1,y1), 10, "base_wall_w15_up", {delay = 0.1,scale=scale1, startIdx = 0, childNum=childNum1,tag = tag1,isblend=false})
        afterEff = G_addOneEff(parentNode, ccp(x1,y1), 10, "base_wall_w15_down", {delay = 0.1,scale=scale2, startIdx = 0, childNum=childNum2,tag = tag2,isblend=false})

        local playTb = {0,0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,8,7,6,5,4,3,2,1,0,0,0,0,0,0,0,0,0,0,0}
        G_addOneEff(parentNode, ccp(x1,y1), 60, "base_wall_w15_down_cxb", {delay = 0.1,scale=scale1, childNum=childNum2-1,isblend=false, tag=3333+1, playTb=playTb})
        local playTb = {10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,0,1,2,3,4,5,6,7,8,9,0,1,2,3,4,5,6,7,8,9,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10}
        G_addOneEff(parentNode, ccp(x1,y1), 60, "base_wall_w15_down_cx", {delay = 0.1,scale=scale1, childNum=childNum2-1,isblend=false, tag=3333+2, playTb=playTb})
    elseif wallId == 16 then
        local childNum1,childNum2 = -1,1
        local ofsetx = isWorld and 28 or 0
        local ofsety = isWorld and 22 or 0
        local jofsetx = isWorld and -13 or 0
        -- 支持外部传入偏移（仅在传入时生效，不影响旧逻辑）
        local x1 = (ptb.posX1 ~= nil) and ptb.posX1 or G_getW(parentNode) * 0.5
        local y1 = (ptb.posY1 ~= nil) and ptb.posY1 or G_getH(parentNode) * 0.5
        y1 = y1 + ofsety
        --后层glow
        local hcg = G_addOneEff(parentNode, ccp(x1 - 12 + ofsetx,y1 + 4), 10, "base_wall_w16_eff_hcg", {tag=3333+1,delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum1,blendInfo={GL_SRC_ALPHA,GL_ONE},})
        local playTb = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15}
        --后层 剑
        frontEff = G_addOneEff(parentNode, ccp(x1 + ofsetx + jofsetx,y1 + 10), 60, "base_wall_w16_eff_hjcg", { playTb=playTb,delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum1,tag = tag1,blendInfo={GL_SRC_ALPHA,GL_ONE},})
        --前层 剑
        --前层glow
        local qcg = G_addOneEff(parentNode, ccp(x1 - 10 + ofsetx,y1), 10, "base_wall_w16_eff_qcg", {tag=3333+2,delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum2,blendInfo={GL_SRC_ALPHA,GL_ONE},})
        -- local qcg = G_addSp(parentNode, ccp(x1 - 8,y1), "base_wall_w16_eff_qcg1.png", {tag=3333+2, childNum=childNum2,noTouch=true, anchorCcp=ccp(0.5,0.5),scale=scale1})
        qcg:setOpacity(0)
        afterEff = G_addOneEff(parentNode, ccp(x1 + ofsetx + jofsetx,y1 + 10), 60, "base_wall_w16_eff_qjcg", { playTb=playTb,delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum2,tag = tag2,blendInfo={GL_SRC_ALPHA,GL_ONE},})
        -- 前层glow，1秒钟1个循环，共需播放3个循环，0.8秒开始播放
        -- 0.8-1.8秒，播放第1个循环，0.8-1.3秒，透明度从0到1
        -- 1.8-2.8秒，播放第2个循环，透明度为1
        -- 2.8-3.8秒，播放第3个循环，3.3-3.8秒，透明度从1到0
       local fullSeq = G_getActionSequence({
            CCDelayTime:create(0.8),  -- 初始延迟0.8秒
            
            -- 第1循环（0.8-1.8秒）
            CCFadeTo:create(0.5, 255),  -- 淡入0.5秒
            CCDelayTime:create(0.5),    -- 保持0.5秒
            
            -- 第2循环（1.8-2.8秒）
            CCDelayTime:create(2),    -- 保持1秒
            
            -- 第3循环（2.8-3.8秒）
            CCFadeTo:create(0.5, 0),    -- 淡出0.5秒
            CCDelayTime:create(0.5),    -- 补足循环时间
            
            CCDelayTime:create(1.2)     -- 总间隔保持6秒周期
        })
        
        qcg:runAction(CCRepeatForever:create(fullSeq))
        -- --盾 牌
        -- local dp = G_addOneEff(parentNode, ccp(x1 - 15 + ofsetx,y1 + 40), 13, "base_wall_w16_eff_hjcg15", {tag=3333+3,delay = 3/13,scale=scale1, startIdx = 1, childNum=10,blendInfo={GL_SRC_ALPHA,GL_ONE},})
        local dp = G_addSp(parentNode,ccp(x1 - 15 + ofsetx,y1 + 40),"base_wall_w16_eff_hjcg15.png",{tag=3333+3, childNum=10,noTouch=true, anchorCcp=ccp(0.5,0.5),scale=scale1})
        dp:setOpacity(0)
        G_setBlendFunc(dp, GL_SRC_ALPHA, GL_ONE)
        local dp_ac = G_getImageSequenceAnimate("base_wall_w16_eff_hjcg",15,15,0.8)
        local op1 = CCFadeTo:create(0.3, 255)
        local dp_ac1 = G_getImageSequenceAnimate("base_wall_w16_eff_dp",1,13,3 / 13)
        local op2 = CCFadeTo:create(0.3, 0)
        local dp_ac2 = G_getImageSequenceAnimate("base_wall_w16_eff_hjcg",15,15,1.6)
        local dp_seq = G_getActionSequence({dp_ac,op1,dp_ac1,op2,dp_ac2})
        dp:runAction(CCRepeatForever:create(dp_seq))
    elseif wallId == 17 then
    -- 底座glow，1秒钟播放一个循环，共播放8个循环，在建筑下层
        local childNum1,childNum2 = 2,-1
        local ofsety = isWorld and 22 or 0
        afterEff = G_addOneEff(parentNode, ccp(x1,y1 + ofsety), 10, "base_wall_w17_dz", {delay = 0.1,scale=scale2, startIdx = 1, childNum=childNum2,tag = tag2,isblend=false})
        local sx = x1-G_getW(afterEff)*0.5
        local sy = y1+G_getH(afterEff)*0.5

        local function playFqEff()
            -- 番茄1，番茄2，番茄3，分别在0-1秒，2-3秒播放
            -- 番茄1：0-0.3秒，在建筑下层，0.3-1秒，在建筑上层
            --            2-2.3秒，在建筑下层，2.3-3秒，在建筑上层
            -- 番茄2：始终在建筑上层
            -- 番茄3：0-0.7秒，在建筑上层，0.7-1秒，在建筑下层
            --            2-2.7秒，在建筑上层，2.7-3秒，在建筑下层
            local fqSp1=G_addOneEff(parentNode, ccp(x1, y1), 10, "base_wall_w17_fqa", {delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum2,tag = 3333+1,isblend=false, isOne=true})
            local fqSp2=G_addOneEff(parentNode, ccp(x1, y1), 10, "base_wall_w17_fqb", {delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum1,tag = 3333+2,isblend=false, isOne=true})
            local fqSp3=G_addOneEff(parentNode, ccp(x1, y1), 10, "base_wall_w17_fqc", {delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum1,tag = 3333+3,isblend=false, isOne=true})
            E_dealyFun(afterEff, 0.4, function()
                parentNode:reorderChild(fqSp1, childNum1)
            end)
            E_dealyFun(afterEff, 0.7, function()
                parentNode:reorderChild(fqSp3, childNum2)
            end)
        end
        local function playJumpEff()
            -- 番茄1跳动，番茄2跳动，番茄3跳动，分别在1-2秒，3-4秒播放
            -- 番茄1跳动：始终在建筑下层
            -- 番茄2跳动，番茄3跳动：始终在建筑上层
            local fqSp1=G_addOneEff(parentNode, ccp(x1, y1), 10, "base_wall_w17_fqaj", {delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum2,tag = 3333+4,isblend=false, isOne=true})
            local fqSp2=G_addOneEff(parentNode, ccp(x1, y1), 10, "base_wall_w17_fqbj", {delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum1,tag = 3333+5,isblend=false, isOne=true})
            local fqSp3=G_addOneEff(parentNode, ccp(x1, y1), 10, "base_wall_w17_fqcj", {delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum1,tag = 3333+6,isblend=false, isOne=true}) 
        end
        local function playBoomEff()
            -- 4.7秒开始播放番茄爆炸
            G_addOneEff(parentNode, ccp(x1, y1), 12, "base_wall_w17_boom", {delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum1,tag = 3333+7,isblend=false, isOne=true})
            -- 位置1在第5秒开始播放，位置2在5.2秒开始播放，位置3在第5.4秒开始播放
           E_dealyFun(afterEff, 0.3, function()
                print("played.......1")
                -- 位置1：365，330，大小：100%，在建筑上层
                local playTb = {1,2,3,3,3,4,4,4,5,5,5,6,6,6,7,8,9,10}
                G_addOneEff(parentNode, ccp(sx+336, sy-320), 10, "base_wall_w17_zhi", {delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum1,tag = 3333+8,isblend=false, playTb=playTb, isOne=true})
            end)
            E_dealyFun(afterEff, 0.3+0.2, function()
                print("played.......2")
                -- 位置2：150，300，大小：75%，在建筑下层
                local playTb = {1,2,3,3,3,4,4,4,5,5,5,6,6,6,7,8,9,10}
                G_addOneEff(parentNode, ccp(sx+150, sy-290), 10, "base_wall_w17_zhi", {delay = 0.1,scale=scale1*0.75, startIdx = 1, childNum=childNum2,tag = 3333+9,isblend=false, playTb=playTb, isOne=true})
            end)
            E_dealyFun(afterEff, 0.3+0.4, function()
                print("played.......3")
                -- 位置3：190，370，大小：90%，在建筑上层
                local playTb = {1,2,3,3,3,4,4,4,5,5,5,6,6,6,7,8,9,10}
                G_addOneEff(parentNode, ccp(sx+190, sy-350), 10, "base_wall_w17_zhi", {delay = 0.1,scale=scale1*0.9, startIdx = 1, childNum=childNum1,tag = 3333+10,isblend=false, playTb=playTb, isOne=true})
            end)

        end
        local function playBigEff()
            -- 4秒钟开始播放番茄变大动画
            G_addOneEff(parentNode, ccp(x1, y1), 7, "base_wall_w17_big", {delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum2,tag = 3333+11,isblend=false, isOne=true})
            G_addOneEff(parentNode, ccp(x1, y1), 7, "base_wall_w17_bigb", {delay = 0.1,scale=scale1, startIdx = 1, childNum=childNum1,tag = 3333+12,isblend=false, isOne=true})
        end

        afterEff:runAction(CCRepeatForever:create(G_getActionSequence({CCCallFunc:create(playFqEff), CCDelayTime:create(1), CCCallFunc:create(playJumpEff), CCDelayTime:create(1), CCCallFunc:create(playFqEff), CCDelayTime:create(1), CCCallFunc:create(playJumpEff), CCDelayTime:create(1), CCCallFunc:create(playBigEff), CCDelayTime:create(0.7),CCCallFunc:create(playBoomEff),CCDelayTime:create(3.3)})))

    elseif wallId == 19 then
        -- 整体动画4秒钟一个循环
        -- 下层：1秒钟一个循环，共播放4个循环，放在建筑下层
        local childNum1,childNum2 = 2,-1
        local ofsety = 0
        afterEff = G_addOneEff(parentNode, ccp(x1,y1 + ofsety), 9, "base_wall_w19_d_", {delay = 0.1,scale=scale2, startIdx = 0, childNum=childNum2,tag = tag2,isblend=false})
        local sx = x1-G_getW(afterEff)*0.5
        local sy = y1+G_getH(afterEff)*0.5

        local function playEff1() --0s
            G_addOneEff(parentNode, ccp(x1, y1), 9, "base_wall_w19_s_", {delay = 0.1,scale=scale1, startIdx = 0, childNum=childNum2,isblend=false, isOne=true})
        end

        local function playEff2() --1s   1
            G_addOneEff(parentNode, ccp(x1, y1), 9, "base_wall_w19_s_", {delay = 0.65/10,scale=scale1, startIdx = 0, childNum=childNum2,isblend=false, isOne=true})
            G_addOneEff(parentNode, ccp(x1, y1), 9, "base_wall_w19_w1_", {delay = 0.1,scale=scale1, startIdx = 0, childNum=childNum1,isblend=false, isOne=true})
        end

        local function playEff3() --1.4s   0.4
            G_addOneEff(parentNode, ccp(x1, y1), 9, "base_wall_w19_w2_", {delay = 0.1,scale=scale1, startIdx = 0, childNum=childNum1,isblend=false, isOne=true})
        end

        local function playEff4() --1.65s  0.25
            G_addOneEff(parentNode, ccp(x1, y1), 9, "base_wall_w19_s_", {delay = 0.65/10,scale=scale1, startIdx = 0, childNum=childNum2,isblend=false, isOne=true})
        end

        local function playEff5() --1.8s  0.15
            G_addOneEff(parentNode, ccp(x1, y1), 9, "base_wall_w19_w3_", {delay = 0.1,scale=scale1, startIdx = 0, childNum=childNum2,isblend=false, isOne=true})
        end

        local function playEff6() --2.3s  0.5
            G_addOneEff(parentNode, ccp(x1, y1), 9, "base_wall_w19_s_", {delay = 0.85/10,scale=scale1, startIdx = 0, childNum=childNum2,isblend=false, isOne=true})
        end

        local function playEff7() --3.15s  0.85
            G_addOneEff(parentNode, ccp(x1, y1), 9, "base_wall_w19_s_", {delay = 0.85/10,scale=scale1, startIdx = 0, childNum=childNum2,isblend=false, isOne=true})
        end

        afterEff:runAction(CCRepeatForever:create(G_getActionSequence({
            CCCallFunc:create(playEff1),
            CCDelayTime:create(1), 
            CCCallFunc:create(playEff2), 
            CCDelayTime:create(0.4), 
            CCCallFunc:create(playEff3), 
            CCDelayTime:create(0.25), 
            CCCallFunc:create(playEff4), 
            CCDelayTime:create(0.15), 
            CCCallFunc:create(playEff5), 
            CCDelayTime:create(0.5),
            CCCallFunc:create(playEff6),
            CCDelayTime:create(0.85),
            CCCallFunc:create(playEff7),
            CCDelayTime:create(0.85),
        })))
    elseif wallId == 20 then
        -- 整体动画共5秒钟一个循环
        local childNum1,childNum2 = 2,-1
        local ofsety = 0
        -- 底层glow，1秒钟一个循环，共播放5个循环，在建筑下层
        afterEff = G_addOneEff(parentNode, ccp(x1,y1 + ofsety), 10, "baseWallEffect_w20_dc", {delay = 0.1,scale=scale2, childNum=childNum2,tag = tag2,isblend=false})
        local sx = x1-G_getW(afterEff)*0.5
        local sy = y1+G_getH(afterEff)*0.5

        -- 闪电1glow，1.1秒开始播放，在建筑下层
        local function playEff1() --0s
            G_addOneEff(parentNode, ccp(x1, y1), 4, "baseWallEffect_w20_light_a", {delay = 0.1,scale=scale1, childNum=childNum2,isblend=false, isOne=true})
            G_addOneEff(parentNode, ccp(x1, y1), 10, "baseWallEffect_w20_light_circle", {delay = 0.1,scale=scale1, childNum=childNum1,isblend=false, isOne=true})
        end

        -- 闪电2glow，1.4秒开始播放，在建筑上层
        local function playEff2() --1.4s   0.4
            G_addOneEff(parentNode, ccp(x1, y1), 4, "baseWallEffect_w20_light_b", {delay = 0.1,scale=scale1, childNum=childNum1,isblend=false, isOne=true})
        end

        -- 闪电3glow，1.7秒开始播放，在建筑上层
        local function playEff3() --1.4s   0.4
            G_addOneEff(parentNode, ccp(x1, y1), 7, "baseWallEffect_w20_light_c", {delay = 0.1,scale=scale1, childNum=childNum1,isblend=false, isOne=true})
        end

        -- 大闪电前层，2秒钟开始播放，共播放3个循环，在建筑上层
        -- 大闪电后层，2秒钟开始播放，共播放3个循环，在建筑下层
        local function playEff4() --1.4s   0.4
            local playTb1 = {1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
            G_addOneEff(parentNode, ccp(x1, y1), 30, "baseWallEffect_w20_dsd_a", {delay = 0.1,scale=scale1, childNum=childNum1,isblend=false, isOne=true, playTb=playTb1})
            local playTb2 = {1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
            G_addOneEff(parentNode, ccp(x1, y1), 30, "baseWallEffect_w20_dsd_b", {delay = 0.1,scale=scale1, childNum=childNum2,isblend=false, isOne=true, playTb=playTb2})
        end

        -- 闪电球glow，1秒钟一个循环，共需播放2个循环
        -- 1.1秒开始播放，2.1-2.6秒，透明度从1到0
        local function playEff5() --0s
            local effSp = G_addOneEff(parentNode, ccp(x1, y1), 10, "baseWallEffect_w20_light_circle", {delay = 0.1,scale=scale1, childNum=childNum1,isblend=false, isOne=true})
            E_fadeOut(effSp, 0.5)
        end

        afterEff:runAction(CCRepeatForever:create(G_getActionSequence({
            CCDelayTime:create(1.1), 
            CCCallFunc:create(playEff1),
            CCDelayTime:create(0.3), 
            CCCallFunc:create(playEff2), 
            CCDelayTime:create(0.3), 
            CCCallFunc:create(playEff3), 
            CCDelayTime:create(0.3), 
            CCCallFunc:create(playEff4),
            CCDelayTime:create(0.1), 
            CCCallFunc:create(playEff5),
            CCDelayTime:create(2.9), 
        })))
    elseif wallId == 21 then
        -- 整体动画共5秒钟一个循环
        local childNum1,childNum2 = 2,-1
        -- 底层glow，1秒钟一个循环，共播放5个循环，在建筑下层
        afterEff = G_addOneEff(parentNode, ccp(x2,y2), 10, "baseWallEffect_w21_base", {delay=0.1, scale=scale2, childNum=childNum2, tag=tag2, blendInfo={GL_SRC_ALPHA,GL_ONE}})

        frontEff = G_addOneEff(parentNode, ccp(x1,y1), 10, "baseWallEffect_w21_front", {delay=0.1, scale=scale1, childNum=childNum1, tag=tag1, blendInfo={GL_SRC_ALPHA,GL_ONE}})

        local upActionSp = G_addSp(frontEff, ccp(G_getW(frontEff)/2, G_getH(frontEff)/2), "baseWallEffect_w21_cth1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=0})
        G_setBlendFunc(upActionSp, GL_SRC_ALPHA, GL_ONE)

        local upDelayT1 = CCDelayTime:create(0.7)
        local upFade1 = CCFadeIn:create(0.1)
        local upAction1 = G_getImageSequenceAnimate("baseWallEffect_w21_cth",1,20,0.1,false)
        local upFade2 = CCFadeOut:create(0.1)
        local upDelayT2 = CCDelayTime:create(2.1)
        local upSeq = G_getActionSequence({upDelayT1,upFade1,upAction1,upFade2,upDelayT2})
        upActionSp:runAction(CCRepeatForever:create(upSeq))

        local firePosTb = {ccp(180,130),ccp(320,130),ccp(170,190),ccp(330,190)}
        local fireScaleTb = {1,1,0.8,0.8}
        for k, v in pairs(firePosTb) do
            
            local fireSp = G_addSp(frontEff, v, "baseWallEffect_w21_dch1.png", {noTouch=true, anchorCcp=ccp(0.5, 114/500), childNum=1, opacity=0, scale=0.01})
            G_setBlendFunc(fireSp, GL_SRC_ALPHA, GL_ONE)

            local fireAction = G_getImageSequenceAnimate("baseWallEffect_w21_dch",1,10,0.1,false)
            fireSp:runAction(CCRepeatForever:create(fireAction))

            local fireDelayT1 = CCDelayTime:create(2)
            local fireScale1 = CCScaleTo:create(0.3, fireScaleTb[k])
            local fireFade1 = CCFadeIn:create(0.3)
            local fireSpawn1 = CCSpawn:createWithTwoActions(fireFade1, fireScale1)
            local fireDelayT2 = CCDelayTime:create(1.2)
            local fireFade2 = CCFadeOut:create(0.49)
            local fireScale2 = CCScaleTo:create(0.01, 0.01)
            local fireDelayT3 = CCDelayTime:create(1)
            local fireSeq = G_getActionSequence({fireDelayT1,fireSpawn1,fireDelayT2,fireFade2,fireScale2,fireDelayT3})
            fireSp:runAction(CCRepeatForever:create(fireSeq))
        end
    elseif wallId == 23 then -- 世界杯围墙

        local ofsetx = isWorld and 0 or 0
        local ofsety = isWorld and 0 or 0

        frontEff = G_addOneEff(parentNode, ccp(x1+ofsetx,y1+ofsety), 9, "baseWallEffect_w23_front", {delay = 0.1,scale=scale1, startIdx = 0, childNum=1,tag = tag1,blendInfo = {GL_SRC_ALPHA,GL_ONE}})
        afterEff = G_addOneEff(parentNode, ccp(x2+ofsetx,y2+ofsety), 10, "baseWallEffect_w23_back", {delay = 0.1,scale=scale2, startIdx = 0, childNum=-1,tag = tag2,isblend=false})

        -- 球门
        local goalSp = G_addSp(parentNode,ccp(x2+ofsetx,y2+ofsety),"baseWallEffect_w23_goal.png",{anchorCcp=ccp(0.5,0.5),scale=scale2,tag = 3333+1,childNum=-2,noTouch=true,isblend=false})
        goalSp:setOpacity(0)

        -- 足球
        local ballSp = G_addSp(parentNode,ccp(x1+ofsetx,y1+ofsety),"baseWallEffect_w23_ball10.png",{anchorCcp=ccp(0.5,0.5),childNum=2,tag = 3333+2, scale=scale1,noTouch=true,isblend=false})
        ballSp:setOpacity(0)
        
        local function showBall()
            parentNode:reorderChild(ballSp, 1)
            ballSp:setOpacity(255)

            -- 球门出现
            goalSp:runAction(G_getActionSequence({CCFadeIn:create(0.5)}))
        end
        local function hideBall()
            ballSp:setOpacity(0)
        end
        local function reorderSp()
            parentNode:reorderChild(ballSp, -1)
        end
        local function playGlow()
            -- 射门glow
            G_addOneEff(parentNode, ccp(x2+ofsetx,y2+ofsety), 27, "baseWallEffect_w23_shoot", {delay = 0.1, scale=scale1, isOne=true, startIdx = 24,tag = 3333+3, childNum=-1,blendInfo = {GL_SRC_ALPHA,GL_ONE}})
            -- 球门消失
            goalSp:setOpacity(0)
            -- 球门破碎
            G_addOneEff(parentNode, ccp(x2+ofsetx,y2+ofsety), 27, "baseWallEffect_w23_goalBroken", {delay = 0.1, scale=scale1, isOne=true, startIdx = 24,tag = 3333+4, childNum=-1,blendInfo = {GL_SRC_ALPHA,GL_ONE}})
        end
        local ball_seq1 = G_getImageSequenceAnimate("baseWallEffect_w23_ball", 10,21, 0.1, false)
        local ball_seq2 = G_getImageSequenceAnimate("baseWallEffect_w23_ball", 22,23, 0.1, false)
        local ball_seq3 = G_getImageSequenceAnimate("baseWallEffect_w23_ball", 24,24, 0.1, false)
        ballSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(1), CCCallFunc:create(showBall),ball_seq1,CCCallFunc:create(reorderSp), ball_seq2,CCCallFunc:create(playGlow), ball_seq3,CCCallFunc:create(hideBall), CCDelayTime:create(3.5)})))
        
        -- 彩带
        local confettiSp = G_addSp(frontEff,getCenterPoint(frontEff),"baseWallEffect_w23_confetti27.png",{anchorCcp=ccp(0.5,0.5),childNum=2,noTouch=true})
        confettiSp:setOpacity(0)
        G_setBlendFunc(confettiSp, GL_SRC_ALPHA, GL_ONE)
        local function show1()
            confettiSp:setOpacity(255)
        end
        local function removeConfetti()
            confettiSp:removeFromParentAndCleanup(true)
        end
        local seq1 = G_getImageSequenceAnimate("baseWallEffect_w23_confetti", 27,36, 0.1, false)
        local seq2 = G_getImageSequenceAnimate("baseWallEffect_w23_confetti", 27,31, 0.1, false)
        local seq3 = G_getImageSequenceAnimate("baseWallEffect_w23_confetti", 32,36, 0.1, false)

        local spawn1 = G_getActionSpawn({seq3, CCFadeOut:create(0.5)})
        confettiSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(3.2), CCCallFunc:create(show1),seq1, seq2, spawn1,CCDelayTime:create(0.8)})))
        -- 礼花
        local lhShowTb = {
            {ccp(245, 265), -30, 0},
            {ccp(395, 265), 30, 0},
            {ccp(220, 320), -30, 0.2},
            {ccp(420, 320), 30, 0.2},
            {ccp(220, 370), -30, 0.4},
            {ccp(420, 370), 30, 0.4},
        }
        local anchor1 = ccp(0.5, 30/200)
        for i = 1, #lhShowTb, 1 do
            local firework
            if i == 5 or i == 6 then
                firework = G_addSp(frontEff,ccp(lhShowTb[i][1].x, 640-lhShowTb[i][1].y),"baseWallEffect_w23_firework0.png",{anchorCcp=anchor1,noTouch=true})
            else
                firework = G_addSp(afterEff,ccp(lhShowTb[i][1].x, 640-lhShowTb[i][1].y),"baseWallEffect_w23_firework0.png",{anchorCcp=anchor1,noTouch=true})
            end
            
            G_setBlendFunc(firework, GL_SRC_ALPHA, GL_ONE)
            firework:setOpacity(0)
            firework:setRotation(lhShowTb[i][2])

            local function show2()
                firework:setOpacity(255)
            end
            local function hide2()
                firework:setOpacity(0)
            end

            local seq = G_getImageSequenceAnimate("baseWallEffect_w23_firework", 0, 9, 0.1, false)
            firework:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(2.7 + lhShowTb[i][3]), CCCallFunc:create(show2), seq, CCCallFunc:create(hide2), CCDelayTime:create(6-(3.7+lhShowTb[i][3]))})))
        end
    elseif wallId == 24 then
        local ofsetx = isWorld and 5 or 0
        local ofsety = isWorld and -10 or 0
        -- 底座
        afterEff = G_addOneEff(parentNode, ccp(x2+ofsetx,y2+ofsety), 9, "baseWallEffect_w24_seat", {delay = 0.1,scale=scale2, startIdx = 0, childNum=-1,tag = tag2,isblend=false})
        -- 螃蟹
        local crabSp = G_addSp(parentNode,ccp(x1+ofsetx,y1+ofsety),"baseWallEffect_w24_crab0.png",{anchorCcp=ccp(0.5,0.5),childNum=2,tag=3333+1, scale=scale1,noTouch=true,isblend=false})
        crabSp:setOpacity(0)
        
        local function showCrab()
            crabSp:setOpacity(255)
        end
        local function hideCrab()
            crabSp:setOpacity(0)
        end
        local seq_crab = G_getImageSequenceAnimate("baseWallEffect_w24_crab", 0,19, 0.1, false)
        crabSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(1), CCCallFunc:create(showCrab),seq_crab,CCCallFunc:create(hideCrab), CCDelayTime:create(2)})))
        -- 背光
        local glow = G_addOneEff(parentNode, ccp(x2+ofsetx,y2+ofsety), 9, "baseWallEffect_w24_glow", {delay = 0.1,scale=scale2,tag = 3333+2, startIdx = 0, childNum=-1,isblend=false})
        -- 流星
        local starSp = G_addSp(parentNode,ccp(x1+ofsetx,y1+ofsety),"baseWallEffect_w24_star0.png",{anchorCcp=ccp(0.5,0.5),childNum=2,tag = 3333+3, scale=scale1,noTouch=true,isblend=false})
        starSp:setOpacity(0)
        
        local seq_star1 = G_getImageSequenceAnimate("baseWallEffect_w24_star", 0,4, 0.1, false)
        local seq_star2 = G_getImageSequenceAnimate("baseWallEffect_w24_star", 5,9, 0.1, false)
        local seq_star3 = G_getImageSequenceAnimate("baseWallEffect_w24_star", 0,9, 0.1, false)
        local seq_star4 = G_getImageSequenceAnimate("baseWallEffect_w24_star", 0,4, 0.1, false)
        local seq_star5 = G_getImageSequenceAnimate("baseWallEffect_w24_star", 5,9, 0.1, false)
        starSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(1.3), G_getActionSpawn({seq_star1, CCFadeIn:create(0.5)}),seq_star2, seq_star3,G_getActionSpawn({seq_star4, CCFadeOut:create(0.5)}), seq_star5, CCDelayTime:create(0.7)})))
    else
        frontEff = G_addOneEff(parentNode, ccp(x1,y1), endIdx1, aniImage1, {opacity = opacity1,tag = tag1, delay = delay1, childNum=childNum1, startIdx = startIdx1,scale=scale1,blendInfo=blendInfo,isblend=isblendF})
        afterEff = G_addOneEff(parentNode, ccp(x2,y2), endIdx2, aniImage2, {opacity = opacity2,tag = tag2, delay = delay2, childNum=childNum2, startIdx = startIdx2,scale=scale2,blendInfo=blendInfo,isblend=isblendA})

        if wallId == 4 then -- 转圈的树的特效
            local parentW, parentH = 280, 280
            local showCfg = {
                {ccp(145, parentH-185), ccp(165, parentH-170), ccp(190, parentH-175), ccp(205, parentH-160), ccp(225, parentH-145), 1},
                {ccp(60, parentH-145), ccp(75, parentH-145), ccp(90, parentH-160), ccp(120, parentH-155), ccp(145, parentH-185), 1},
                {ccp(145, parentH-80), ccp(118, parentH-85), ccp(95, parentH-110), ccp(75, parentH-115), ccp(60, parentH-145), -1},
                {ccp(225, parentH-145), ccp(210, parentH-120), ccp(195, parentH-115), ccp(180, parentH-90), ccp(145, parentH-80), 1},
            }
            local seqOrder = {
                {1,4,3,2},
                {2,1,4,3},
                {3,2,1,4},
                {4,3,2,1}
            }
            for i = 1, 4, 1 do            
                local treeParent=CCNode:create()
                treeParent:setAnchorPoint(ccp(0.5,0.5))
                treeParent:setPosition(ccp(G_getW(parentNode)/2, G_getH(parentNode)/2))
                treeParent:setContentSize(CCSizeMake(parentW, parentH))
                parentNode:addChild(treeParent, showCfg[i][6], 3333+i)

                local treeSp = G_addOneEff(treeParent, showCfg[i][1], 9, "base_wall_w4_tree_", {delay = 0.1, childNum=1, startIdx = 0,scale=1, isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})

                local function resetZorder1()
                    parentNode:reorderChild(treeParent, -1)
                end
                local function resetZorder2()
                    parentNode:reorderChild(treeParent, 1)
                end

                local realAction 
                if i == 1 then
                    realAction = {
                        CCMoveTo:create(0.5, showCfg[1][2]), CCMoveTo:create(0.5, showCfg[1][3]), CCMoveTo:create(0.5, showCfg[1][4]), CCMoveTo:create(0.5, showCfg[1][5]),
                        CCMoveTo:create(0.5, showCfg[4][2]), CCCallFunc:create(resetZorder1), CCMoveTo:create(0.5, showCfg[4][3]), CCMoveTo:create(0.5, showCfg[4][4]), CCMoveTo:create(0.5, showCfg[4][5]),
                        CCMoveTo:create(0.5, showCfg[3][2]), CCMoveTo:create(0.5, showCfg[3][3]), CCCallFunc:create(resetZorder2), CCMoveTo:create(0.5, showCfg[3][4]), CCMoveTo:create(0.5, showCfg[3][5]),
                        CCMoveTo:create(0.5, showCfg[2][2]), CCMoveTo:create(0.5, showCfg[2][3]), CCMoveTo:create(0.5, showCfg[2][4]), CCMoveTo:create(0.5, showCfg[2][5])
                    }
                elseif i == 2 then
                    realAction = {
                        CCMoveTo:create(0.5, showCfg[2][2]), CCMoveTo:create(0.5, showCfg[2][3]), CCMoveTo:create(0.5, showCfg[2][4]), CCMoveTo:create(0.5, showCfg[2][5]),
                        CCMoveTo:create(0.5, showCfg[1][2]), CCMoveTo:create(0.5, showCfg[1][3]), CCMoveTo:create(0.5, showCfg[1][4]), CCMoveTo:create(0.5, showCfg[1][5]),
                        CCMoveTo:create(0.5, showCfg[4][2]), CCCallFunc:create(resetZorder1), CCMoveTo:create(0.5, showCfg[4][3]), CCMoveTo:create(0.5, showCfg[4][4]), CCMoveTo:create(0.5, showCfg[4][5]),
                        CCMoveTo:create(0.5, showCfg[3][2]), CCMoveTo:create(0.5, showCfg[3][3]), CCCallFunc:create(resetZorder2), CCMoveTo:create(0.5, showCfg[3][4]), CCMoveTo:create(0.5, showCfg[3][5]),
                    }
                elseif i == 3 then
                    realAction = {
                        CCMoveTo:create(0.5, showCfg[3][2]), CCMoveTo:create(0.5, showCfg[3][3]), CCCallFunc:create(resetZorder2), CCMoveTo:create(0.5, showCfg[3][4]), CCMoveTo:create(0.5, showCfg[3][5]),
                        CCMoveTo:create(0.5, showCfg[2][2]), CCMoveTo:create(0.5, showCfg[2][3]), CCMoveTo:create(0.5, showCfg[2][4]), CCMoveTo:create(0.5, showCfg[2][5]),
                        CCMoveTo:create(0.5, showCfg[1][2]), CCMoveTo:create(0.5, showCfg[1][3]), CCMoveTo:create(0.5, showCfg[1][4]), CCMoveTo:create(0.5, showCfg[1][5]),
                        CCMoveTo:create(0.5, showCfg[4][2]), CCCallFunc:create(resetZorder1), CCMoveTo:create(0.5, showCfg[4][3]), CCMoveTo:create(0.5, showCfg[4][4]), CCMoveTo:create(0.5, showCfg[4][5]),
                    }
                elseif i == 4 then
                    realAction = {
                        CCMoveTo:create(0.5, showCfg[4][2]), CCCallFunc:create(resetZorder1), CCMoveTo:create(0.5, showCfg[4][3]), CCMoveTo:create(0.5, showCfg[4][4]), CCMoveTo:create(0.5, showCfg[4][5]),
                        CCMoveTo:create(0.5, showCfg[3][2]), CCMoveTo:create(0.5, showCfg[3][3]), CCCallFunc:create(resetZorder2), CCMoveTo:create(0.5, showCfg[3][4]), CCMoveTo:create(0.5, showCfg[3][5]),
                        CCMoveTo:create(0.5, showCfg[2][2]), CCMoveTo:create(0.5, showCfg[2][3]), CCMoveTo:create(0.5, showCfg[2][4]), CCMoveTo:create(0.5, showCfg[2][5]),
                        CCMoveTo:create(0.5, showCfg[1][2]), CCMoveTo:create(0.5, showCfg[1][3]), CCMoveTo:create(0.5, showCfg[1][4]), CCMoveTo:create(0.5, showCfg[1][5]),
                    }
                end
                treeSp:runAction(CCRepeatForever:create(G_getActionSequence(realAction, 1)))
            end
        elseif wallId == 10 then
            G_addOneEff(parentNode, ccp(x1,y1), 9, "base_wall_num_", {delay = 0.1, childNum=childNum1-1, startIdx = 0,isblend=false, tag=3333+1, scale=scale1})
        end
    end
    return frontEff, afterEff
end


