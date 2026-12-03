-- 
function E_addEff(sp, eTb, ptb)
    local ptb=ptb or {}
    local isReverse=ptb.isReverse
    local isForEver=ptb.isForEver

    local acArr=CCArray:create()
    local function getEff(type, ...)
        print("aaa......", type, ...)
        local eff
        if type=="dealy" then
            eff=CCDelayTime:create(...)
        elseif type=="callFun" then
            eff=CCCallFunc:create(...)
        elseif type=="moveTo" then
            eff=CCMoveTo:create(...)
        elseif type=="moveBy" then
            eff=CCMoveBy:create(...)
        elseif type=="scaleTo" then
            eff=CCScaleTo:create(...)
        elseif type=="scaleBy" then
            eff=CCScaleBy:create(...)
        elseif type=="rotateBy" then
            eff=CCRotateBy:create(...)
        elseif type=="rotateTo" then
            eff=CCRotateTo:create(...)
        elseif type=="reverse" then
            eff=acArr[k-1]:reverse()
        end
        print("eff....", eff)
        return eff
    end
    for k,v in pairs(eTb) do
        local parmTb=v[2]
        local eff
        if parmTb[1]==nil then
            eff=getEff(v[1])
        elseif parmTb[2]==nil then
            eff=getEff(v[1], parmTb[1])
        elseif parmTb[3]==nil then
            eff=getEff(v[1], parmTb[1], parmTb[2])
        elseif parmTb[4]==nil then
            eff=getEff(v[1], parmTb[1], parmTb[2], parmTb[3])
        elseif parmTb[5]==nil then
            eff=getEff(v[1], parmTb[1], parmTb[2], parmTb[3], parmTb[4])
        elseif parmTb[6]==nil then
            eff=getEff(v[1], parmTb[1], parmTb[2], parmTb[3], parmTb[4], parmTb[5])
        elseif parmTb[7]==nil then
            eff=getEff(v[1], parmTb[1], parmTb[2], parmTb[3], parmTb[4], parmTb[5], parmTb[6])
        elseif parmTb[8]==nil then
            eff=getEff(v[1], parmTb[1], parmTb[2], parmTb[3], parmTb[4], parmTb[5], parmTb[6], parmTb[7])
        elseif parmTb[9]==nil then
            eff=getEff(v[1], parmTb[1], parmTb[2], parmTb[3], parmTb[4], parmTb[5], parmTb[6], parmTb[7], parmTb[8])
        end
        acArr:addObject(eff)
    end
    local seq=CCSequence:create(acArr)
    if isForEver==true then
        sp:runAction(CCRepeatForever:create(seq))
    else
        sp:runAction(seq)
    end
end

-- particle
function E_addP(parent, posTb, maxNum, picName, ptb)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0.5,0.5) -- 锚点
    local delay=ptb.delay or 0.1
    local childNum=ptb.childNum or 1-- 加载层级
    local startIdx=ptb.startIdx or 1
    local isblend=ptb.isblend==nil and true or false
    local playTb=ptb.playTb or nil
    local isOne=ptb.isOne
    local scale=ptb.scale or 1
    local callBack=ptb.callBack
    local isRemove=ptb.isRemove==nil and true or ptb.isRemove
    local opacity=ptb.opacity

    local frame,animation
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_ONE
    blendFunc.dst=GL_ONE

    local animArr=CCArray:create()
    for kk=startIdx,maxNum do
        local ixs=kk
        if playTb~=nil then
            ixs=playTb[kk]
        end
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName..ixs..".png")
        if frame then
           animArr:addObject(frame)
        end
    end
    local sp = CCSprite:createWithSpriteFrameName(picName..startIdx..".png")
    sp:setAnchorPoint(anchorCcp)
    sp:setPosition(posTb)
    if isblend==true then
        sp:setBlendFunc(blendFunc)
    end
    if opacity then
        sp:setOpacity(opacity)
    end
    parent:addChild(sp, childNum)
    animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(delay)
    if isOne then
        local function callbackFun( ... )
            if sp and isRemove==true then
                sp:stopAllActions()
                sp:removeFromParentAndCleanup(true)
                sp=nil
            end
            if callBack then
                callBack()
            end
        end
        local animate=CCAnimate:create(animation)
        local compfunc = CCCallFunc:create(callbackFun)
        local sArr =CCArray:create()
        sArr:addObject(animate)
        sArr:addObject(compfunc)
        local seq = CCSequence:create(sArr)
        sp:runAction(seq)
    else
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
    end

    sp:setScale(scale)

    return sp
end

function G_addOneEff(parent, posTb, maxNum, picName, ptb)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0.5,0.5) -- 锚点
    local delay=ptb.delay or 0.1
    local childNum=ptb.childNum or 1-- 加载层级
    local startIdx=ptb.startIdx or 1
    local isblend=ptb.isblend==nil and true or ptb.isblend
    local playTb=ptb.playTb or nil
    local isOne=ptb.isOne
    local scale=ptb.scale or 1
    local scaleX = ptb.scaleX or nil
    local scaleY = ptb.scaleY or nil 
    local callBack=ptb.callBack
    local isRemove=ptb.isRemove==nil and true or ptb.isRemove
    local blendInfo = ptb.blendInfo
    local isJp = ptb.isJpg
    local rotation=ptb.rotation
    local opacity = ptb.opacity
    local tag = ptb.tag
    local delayTime1 = ptb.delayTime1 or nil -- 延迟播放动画，循环播放的不支持
    local delayTime2 = ptb.delayTime2 or nil -- 延迟调用回调函数，循环播放的不支持
    local delayTime3 = ptb.delayTime3 or nil -- 延迟隐藏动画，循环播放的不支持
    local fadeInTime = ptb.fadeInTime or nil -- 渐显时间
    local noAdd = ptb.noAdd or nil --是否加载


    local frame,animation
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_ONE
    blendFunc.dst=GL_ONE
    if blendInfo then
        blendFunc.src=blendInfo[1] or blendFunc.src
        blendFunc.dst=blendInfo[2] or blendFunc.dst
    end

    local animArr=CCArray:create()
    for kk=startIdx,maxNum do
        local ixs=kk
        if playTb~=nil then
            ixs=playTb[kk]
        end
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName..ixs..(isJp and ".jpg" or ".png"))
        if frame then
           animArr:addObject(frame)
        end
    end
    local sp = CCSprite:createWithSpriteFrameName(picName..startIdx..(isJp and ".jpg" or ".png"))
    sp:setAnchorPoint(anchorCcp)
    sp:setPosition(posTb)
    if opacity then
        sp:setOpacity(opacity)
    end
    if isblend==true then
        sp:setBlendFunc(blendFunc)
    end
    if tag then
        sp:setTag(tag)
    end
    if noAdd==nil then
        parent:addChild(sp, childNum)
    end
    animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(delay)

    if rotation then
        sp:setRotation(rotation)
    end

    if isOne then
        local function callbackFun( ... )
            if sp and isRemove==true then
                sp:stopAllActions()
                sp:removeFromParentAndCleanup(true)
                sp=nil
            end
            if callBack then
                callBack()
            end
        end
        local animate=CCAnimate:create(animation)
        local compfunc = CCCallFunc:create(callbackFun)
        local sArr =CCArray:create()
        if delayTime1 and delayTime1 > 0 then
            sArr:addObject(CCDelayTime:create(delayTime1))
        end
        if fadeInTime and fadeInTime > 0 then
            sp:setOpacity(0)
            sArr:addObject(CCFadeIn:create(fadeInTime))
        end
        sArr:addObject(animate)
        if delayTime3 and delayTime3 > 0 then
            sArr:addObject(CCDelayTime:create(delayTime3))
        end
        if isRemove == true then
            sArr:addObject(CCFadeOut:create(0.01))
        end
        if delayTime2 and delayTime2 > 0 then
            sArr:addObject(CCDelayTime:create(delayTime2))
        end
        sArr:addObject(compfunc)
        local seq = CCSequence:create(sArr)
        sp:runAction(seq)
    else
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
    end

    sp:setScale(scale)
    if scaleX ~= nil then
        sp:setScaleX(scaleX)
    end
    if scaleY ~= nil then
        sp:setScaleY(scaleY)
    end

    return sp
end

-- 旋转
function E_rotateBy(sp, rotate, time, ptb)
    local time=time or 0.1
    local acArr=CCArray:create()
    local ptb=ptb or {}
    local isForever=ptb.isForever
    local isRevert=ptb.isRevert
    local callFun=ptb.callFun
    local dealy=ptb.dealy

    if dealy then
        local acDelay = CCDelayTime:create(dealy)
        acArr:addObject(acDelay)
    end

    local acRotate = CCRotateBy:create(time,rotate)
    if isRevert then
        acRotate=acRotate:reverse()
    end
    acArr:addObject(acRotate)

    if callFun then
        local callFunc=CCCallFunc:create(callFun)
        acArr:addObject(callFunc)
    end

    local seq=CCSequence:create(acArr)
    if isForever then
        seq=CCRepeatForever:create(seq)
    end
    sp:runAction(seq)
end

-- 旋转
function E_rotateTo(sp, rotate, time, ptb)
    local time=time or 0.1
    local acArr=CCArray:create()
    local ptb=ptb or {}
    local isForever=ptb.isForever
    local isRevert=ptb.isRevert
    local callFun=ptb.callFun
    local dealy=ptb.dealy

    if dealy then
        local acDelay = CCDelayTime:create(dealy)
        acArr:addObject(acDelay)
    end

    local acRotate = CCRotateTo:create(time,rotate)
    if isRevert then
        acRotate=acRotate:reverse()
    end
    acArr:addObject(acRotate)

    if callFun then
        local callFunc=CCCallFunc:create(callFun)
        acArr:addObject(callFunc)
    end

    local seq=CCSequence:create(acArr)
    if isForever then
        seq=CCRepeatForever:create(seq)
    end
    sp:runAction(seq)
end

-- 移动
function E_moveTo(sp, posTb, time, callFun, dealy)
    local time=time or 0.1
    local acArr=CCArray:create()

    if dealy then
        local acDelay = CCDelayTime:create(dealy)
        acArr:addObject(acDelay)
    end

    local moveTo=CCMoveTo:create(time,posTb)
    acArr:addObject(moveTo)

    if callFun then
        local callFunc=CCCallFunc:create(callFun)
        acArr:addObject(callFunc)
    end
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
end

-- 加速移动
function E_moveInOutTo(sp, posTb, time, callFun, dealy)
    local time=time or 0.1
    local acArr=CCArray:create()

    if dealy then
        local acDelay = CCDelayTime:create(dealy)
        acArr:addObject(acDelay)
    end

    -- local EaseExponentialOut = CCEaseExponentialOut:create(moveTo1)
    local moveTo=CCMoveTo:create(time,posTb)
    local EaseExponential = CCEaseExponentialInOut:create(moveTo)
    acArr:addObject(EaseExponential)

    if callFun then
        local callFunc=CCCallFunc:create(callFun)
        acArr:addObject(callFunc)
    end
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
end

function E_scaleTo(sp, scale, time, callFun, dealy, scale2, isInOut)
    local time=time or 0.1
    local acArr=CCArray:create()

    if dealy then
        local acDelay = CCDelayTime:create(dealy)
        acArr:addObject(acDelay)
    end

    local scaleTo = CCScaleTo:create(time, scale, scale2 or scale)
    if isInOut then
        scaleTo=CCEaseExponentialInOut:create(scaleTo)
    end
    acArr:addObject(scaleTo)

    if callFun then
        local callFunc=CCCallFunc:create(callFun)
        acArr:addObject(callFunc)
    end
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
end

function E_fadeIn(sp, time, callFun, dealy)
    local time=time or 0.1
    local acArr=CCArray:create()

    if dealy then
        local acDelay = CCDelayTime:create(dealy)
        acArr:addObject(acDelay)
    end

    local fadeIn=CCFadeIn:create(time)
    acArr:addObject(fadeIn)

    if callFun then
        local callFunc=CCCallFunc:create(callFun)
        acArr:addObject(callFunc)
    end
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
end

function E_fadeOut(sp, time, callFun, dealy)
    local time=time or 0.1
    local acArr=CCArray:create()

    if dealy then
        local acDelay = CCDelayTime:create(dealy)
        acArr:addObject(acDelay)
    end

    local fadeOut=CCFadeOut:create(time)
    acArr:addObject(fadeOut)

    if callFun then
        local callFunc=CCCallFunc:create(callFun)
        acArr:addObject(callFunc)
    end
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
end

function E_fade(sp, time, opacity, callFun, dealy)
    local time=time or 0.1
    opacity=opacity or 1
    local acArr=CCArray:create()

    if dealy then
        local acDelay = CCDelayTime:create(dealy)
        acArr:addObject(acDelay)
    end

    local fadeTo=CCFadeTo:create(time, opacity)
    acArr:addObject(fadeTo)

    if callFun then
        local callFunc=CCCallFunc:create(callFun)
        acArr:addObject(callFunc)
    end
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
end

function E_dealyFun(sp, dealy, callFun)
    local time=time or 0.1
    local acArr=CCArray:create()
    local acDelay = CCDelayTime:create(dealy)
    acArr:addObject(acDelay)
    
    local callFunc=CCCallFunc:create(callFun)
    acArr:addObject(callFunc)

    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
end

function E_setBlend(sp, src, dst)
    local frame,animation
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=src or GL_ONE
    blendFunc.dst=dst or GL_ONE
    sp:setBlendFunc(blendFunc)
end

function G_addOneEffRotation(parent, posTb, maxNum, picName, ptb,rotation,scale)
    ptb = ptb or {}
    local anchorCcp=ptb.anchorCcp or ccp(0.5,0.5) -- 锚点
    local delay=ptb.delay or 0.1
    local childNum=ptb.childNum or 1-- 加载层级
    local startIdx=ptb.startIdx or 1
    local isblend=ptb.isblend==nil and true or false
    local playTb=ptb.playTb or nil
    local isOne=ptb.isOne
    local scale=ptb.scale or 1
    local callBack=ptb.callBack

    local frame,animation
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_ONE
    blendFunc.dst=GL_ONE

    local animArr=CCArray:create()
    for kk=startIdx,maxNum do
        local ixs=kk
        if playTb~=nil then
            ixs=playTb[kk]
        end
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName..ixs..".png")
        if frame then
           animArr:addObject(frame)
        end
    end
    local sp = CCSprite:createWithSpriteFrameName(picName..startIdx..".png")
    sp:setAnchorPoint(anchorCcp) 
    sp:setPosition(posTb)
    if rotation then
        sp:setRotation(rotation)
    end
    if scale then
        sp:setScale(scale)
    end
    if isblend==true then
        sp:setBlendFunc(blendFunc)
    end
    parent:addChild(sp, childNum)
    animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(delay)
    if isOne then
        local function callbackFun( ... )
            if sp then
                sp:stopAllActions()
                sp:removeFromParentAndCleanup(true)
                sp=nil
            end
            if callBack then
                callBack()
            end
        end
        local animate=CCAnimate:create(animation)
        local compfunc = CCCallFunc:create(callbackFun)
        local sArr =CCArray:create()
        sArr:addObject(animate)
        sArr:addObject(compfunc)
        local seq = CCSequence:create(sArr)
        sp:runAction(seq)
    else
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
    end

    sp:setScale(scale)

    return sp
end

-- 左右晃动效果
function E_addEff1(sp)
    local rotateBy1 = CCRotateBy:create(0.2,-15)
    local rotateBy2 = CCRotateBy:create(0.2,30)
    local rotateBy3 = CCRotateBy:create(0.2,-30)
    local rotateBy4 = CCRotateBy:create(0.2,15)
    local delayTime2 = CCDelayTime:create(0.5)
    local acArr=CCArray:create()
    acArr:addObject(rotateBy1)
    acArr:addObject(rotateBy2)
    acArr:addObject(rotateBy3)
    acArr:addObject(rotateBy4)
    local seq=CCSequence:create(acArr)
    sp:runAction(CCRepeatForever:create(seq))
end

-- 左右翻页的箭头移动忽隐忽现效果
function E_addEff2(arrowSp, isRight)
    local posX=G_getPx(arrowSp)
    local posY=G_getPy(arrowSp)
    local posX2=posX-20

    if isRight then
        arrowSp:setScaleX(-1)
        posX2=posX+20
    end

    local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
    local fadeIn=CCFadeIn:create(0.5)
    local carray=CCArray:create()
    carray:addObject(mvTo)
    carray:addObject(fadeIn)
    local spawn=CCSpawn:create(carray)

    local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
    local fadeOut=CCFadeOut:create(0.5)
    local carray2=CCArray:create()
    carray2:addObject(mvTo2)
    carray2:addObject(fadeOut)
    local spawn2=CCSpawn:create(carray2)

    local seq=CCSequence:createWithTwoActions(spawn2,spawn)
    arrowSp:runAction(CCRepeatForever:create(seq))
end

function G_playFrame(framePlayer, frameController)
    if framePlayer == nil or frameController == nil then
        do return end
    end
    local frmn = frameController.frmn --帧数
    local perdelay = frameController.perdelay or 0.01 --帧间隔时间
    local forever = frameController.forever or {-1, 0} --循环播放数据{循环次数，循环间隔时间}其中循环次数 -1：不循环 0：无限循环，>0: 循环多次
    local frname = frameController.frname --帧名称前缀
    local blendType = frameController.blendType --混合模式
    local callback = frameController.callback --播放结束回调
    local frnameFormat = frameController.frnameFormat
    local startFrame = frameController.startFrame or 1
    local frameOrder = frameController.frameOrder
    
    local frameArr = CCArray:create()

    if frameOrder and next(frameOrder) then
        for k, v in pairs(frameOrder) do
            local nameStr = frname..v..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            frameArr:addObject(frame)
        end
    else
        for k = startFrame, frmn do
            local nameStr = frname..k..".png"
            if frnameFormat then
                nameStr = frname..string.format(frnameFormat[1], frnameFormat[2] + k) .. ".png"
            end
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            frameArr:addObject(frame)
        end
    end
    
    local animation = CCAnimation:createWithSpriteFrames(frameArr)
    animation:setDelayPerUnit(perdelay)
    local animate = CCAnimate:create(animation)
    
    local blendFunc
    if blendType == 1 then
        blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_ONE
        blendFunc.dst = GL_ONE
    end
    if blendFunc then
        framePlayer:setBlendFunc(blendFunc)
    end
    if forever[1] == -1 then
        if callback then
            local acArr = CCArray:create()
            acArr:addObject(animate)
            acArr:addObject(CCCallFunc:create(callback))
            framePlayer:runAction(CCSequence:create(acArr))
        else
            framePlayer:runAction(animate)
        end
    elseif forever[1] == 0 then
        local acArr = CCArray:create()
        acArr:addObject(animate)
        if frameController.delayBefore then
            acArr:addObject(CCCallFunc:create(function ( ... )
                frameController.delayBefore()
            end))
        end
        acArr:addObject(CCDelayTime:create(forever[2] or 0))
        if frameController.foreverBefore then
            acArr:addObject(CCCallFunc:create(function ( ... )
                frameController.foreverBefore()
            end))
        end
        local repeatForever = CCRepeatForever:create(CCSequence:create(acArr))
        framePlayer:runAction(repeatForever)
    else
        local acArr = CCArray:create()
        acArr:addObject(animate)
        acArr:addObject(CCDelayTime:create(forever[2] or 0))
        local repeatAc = CCRepeat:create(CCSequence:create(acArr), forever[1])
        framePlayer:runAction(repeatAc)
    end
end

--旋转放大镜查看效果
function G_createMagnifier(parent, pos, ptb)
    ptb = ptb or {}
    local magnifierNode = G_addNode(parent, pos, {anchorCcp = Anchor.MiddleCenter, zorder = (ptb.zorder or 0), scale = (ptb.scale or 1)})

    local circelCenter = G_getC(magnifierNode)
    local radius, rt, rtimes = 10, 2, 2

    local function clkFun()
         if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        if ptb.callFun and type(ptb.callFun) == "function" then
            ptb.callFun()
        end
    end
    local magnifierSp = G_addSp(magnifierNode, circelCenter, "datebaseShow3.png", {anchorCcp=ccp(0.5, 0.5), layerNum=ptb.layerNum, touchNum=(ptb.touchNum or 3), callFun=clkFun, tag=101})

    local acArr = CCArray:create()
    local moveTo = CCMoveTo:create(0.5, ccp(G_getW(magnifierNode) * 0.5, radius))
    local function rotateBy()
        G_requireLua("componet/CircleBy")
        magnifierNode.circleAnim = CircleBy:create(magnifierSp, rt, circelCenter, radius, rtimes)
    end
    local function removeRotateBy()
        if magnifierNode.circleAnim and magnifierNode.circleAnim.stop then
            magnifierNode.circleAnim:stop()
        end
    end
    local moveTo2 = CCMoveTo:create(0.5, ccp(G_getW(magnifierNode) * 0.5, G_getH(magnifierNode) * 0.5))
    local delay = CCDelayTime:create(1)
    acArr:addObject(moveTo)
    acArr:addObject(CCCallFunc:create(rotateBy))
    acArr:addObject(CCDelayTime:create(rt))
    acArr:addObject(CCCallFunc:create(removeRotateBy))
    acArr:addObject(moveTo2)
    acArr:addObject(delay)
    local seq = CCSequence:create(acArr)
    magnifierSp:runAction(CCRepeatForever:create(seq))

    return magnifierNode
end