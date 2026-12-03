acKsdbTab1=commonDialog:new()
local GLOW_FADE_TAG = 9137
local COST_NODE_OFFSET_X = -10

function acKsdbTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/acXzzz/acXzzzEff") -- 珍宝箱
    -- G_ap("public/shipNewUI") --跳过动画 --抽奖记录
    return nc
end 

function acKsdbTab1:dispose()
    G_rp("public/acXzzz/acXzzzEff") -- 珍宝箱
    G_rj("public/acKsdb/ac_ksdb_bg.jpg")
    -- G_rp("public/shipNewUI") --跳过动画  

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acKsdbTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.qbNodeList = {}
    self.btnArr = {}
    self.isJumpAni = false  --是否跳过动画
    self.recordReward = nil
    self.cReward = {}
    self:initTableView()
    return self.bgLayer
end

function acKsdbTab1:initTableView()

    --打磨工具道具
    self.vo = acKsdbVoApi:getAcVo()
    local drawProp = acKsdbVoApi:getAcCfg("drawProp")
    self.costData = FormatItem(drawProp,nil,true)[1]
    self.drawMax = 5

    --原石购买道具
    local buyProp = acKsdbVoApi:getAcCfg("buyProp")
    self.costBuyData = FormatItem(buyProp,nil,true)[1]

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acKsdb/ac_ksdb_bg.jpg", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})
    local tips_f = G_addSp(self.bkg,ccp(G_SW/2,G_getH(self.bkg) - 126),"ac_ksdb_tips_f.png", {childNum = 2,anchorCcp=ccp(0.5,1)})
    G_addWrapLb(tips_f, getCenterPoint(tips_f), getlocal("ac_ksdb_tips_lb"), G_getLS(20,18), 540, {lbType = "center", anchorCcp = ccp(0.5,0.5)})

    local numbg = G_addSp(self.bkg,ccp(G_SW/2,G_getH(self.bkg) - 594),"ac_ksdb_dkys.png", {childNum = 2,anchorCcp=ccp(0.5,1)})
    self.dmcs = G_addWrapLb(numbg, getCenterPoint(numbg), getlocal("ac_ksdb_tips_lb"), G_getLS(20,18), 300, {isBold = true, fColor = ccc3(204,255,255), lbType = "center", anchorCcp = ccp(0.5,0.5)})
    self.dmcsBg = numbg

    self.zwys = G_addSp(self.bgLayer,ccp(G_SW/2,G_SH - 260 - 79),"ac_ksdb_zwys.png", {childNum = 4,anchorCcp=ccp(0.5,1)})
    G_addWrapLb(self.zwys, ccp(G_getCx(self.zwys),G_getCy(self.zwys) - 30), getlocal("ac_ksdb_tips_lb2"), G_getLS(40,36), 400, {isBold1 = true, fColor = ccc3(255,255,204),lbType = "center", anchorCcp = ccp(0.5,0.5)})

    self:initEffectNode()
    self:initBottomNode()

     --屏蔽层
    local function maskfunc()
        self:clickMaskFunc()
    end
    local maskLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),maskfunc)
    maskLayer:setTouchPriority(-(self.layerNum)*20-5)
    maskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    maskLayer:setVisible(false)
    maskLayer:setOpacity(0)
    maskLayer:setPosition(ccp(9999,0))
    maskLayer:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(maskLayer,99)
    self.maskLayer = maskLayer
end

function acKsdbTab1:initEffectNode()
    self.effectNodeLayer = CCLayer:create()
    self.effectNodeLayer:setAnchorPoint(ccp(0, 0))
    self.effectNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effectNodeLayer, 3)
    
    self:setStoneGlow(1)
    self.ys_icon = G_addSp(self.effectNodeLayer, ccp(320,G_SH - 500), "ac_ksdb_ys_type1.png", {anchorCcp = ccp(0.5, 0.5)})
    --机械臂左/机械臂左持续位置：161，673
    self.leftJxb = G_addSp(self.effectNodeLayer, ccp(150,G_SH - 504 ), "ac_ksdb_jxbl_eff1_1.png", {childNum = 2, anchorCcp = ccp(0.5, 0.5)})
    --机械臂右/机械臂右持续位置：477，673
    self.rightJxb = G_addSp(self.effectNodeLayer, ccp(490,G_SH - 613 ), "ac_ksdb_jxbr_eff1_1.png", {childNum = 2,anchorCcp = ccp(0.5, 0.5)})

    local dqFunc = function()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if acKsdbVoApi:hasStone() == false then
            return
        end
        local function doGiveUp()
            local function socketCallback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret == true then
                    if sData.data then
                        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                            local acData = sData.data.ksdb
                            if acData then
                                acKsdbVoApi:updateData(acData)
                                if not acData.se then
                                    acKsdbVoApi:clear()
                                end
                            end
                            local rewardData = nil
                            if acData and acData.reward then
                                rewardData = acData.reward
                            elseif sData.data.reward then
                                rewardData = sData.data.reward
                            end
                            if rewardData then
                                FormatItem2(rewardData, true, true)
                            end
                            if self:isSkipAnim() then
                                self:applyDiscardSkipState()
                                self:updateUI()
                            else
                                self:playDiscardStoneAnimation()
                            end
                        end
                    end
                end
            end
            socketHelper:ksdb_giveup(socketCallback)
        end
        local quality = self:getStoneQuality()
        local giveUpCfg = acKsdbVoApi:getAcCfg("giveUp") or {}
        local powderNum = giveUpCfg[quality] or 0
        local stoneName = getlocal("ac_ksdb_ys_type"..quality)
        local params = {}
        params.content = getlocal("ac_ksdb_dq_tips", {stoneName, powderNum})
        params.name = "ac_ksdb_giveup"
        if G_checkNeedPrompt(params.name) == true then
            G_showDailyPromptSmallDialog(self.layerNum + 1, params, doGiveUp)
        else
            doGiveUp()
        end
    end

    self.dq_ys = G_addSp(self.effectNodeLayer, ccp(407,G_SH - 386), "ac_ksdb_close.png", {touchNum = 4,callFun = dqFunc, layerNum = self.layerNum,anchorCcp = ccp(0.5, 0.5)})
    self.animState = nil
    self.isPolishFinal = false
    self.pendingClearStone = false
    self.pendingRefreshAfterPick = false
    self:refreshStoneDisplay(true)
end

function acKsdbTab1:isSkipAnim()
    local temp = acKsdbVoApi:getJumpFlag()
    return temp ~= nil and temp ~= "" and tonumber(temp) ~= 0
end

function acKsdbTab1:getStoneQuality()
    local vo = acKsdbVoApi:getAcVo()
    local quality = 1
    if vo and vo.se and vo.se[1] then
        quality = tonumber(vo.se[1]) or 1
    end
    if quality < 1 then
        quality = 1
    elseif quality > 3 then
        quality = 3
    end
    return quality
end

function acKsdbTab1:getRemainDrawTimes()
    local vo = acKsdbVoApi:getAcVo()
    if vo and vo.se and vo.se[2] then
        local total = tonumber(vo.se[2]) or 0
        local used = tonumber(vo.se[3]) or 0
        local remain = total - used
        if remain < 0 then
            remain = 0
        end
        return remain
    end
    return 0
end

function acKsdbTab1:isOneKeyUnlock()
    local vo = acKsdbVoApi:getAcVo()
    if not vo then
        return false
    end
    local initData = acKsdbVoApi:getAcCfg("initData") or {}
    local limit = tonumber(initData[2]) or 0
    local count = tonumber(vo.v) or 0
    return count >= limit
end

function acKsdbTab1:setStoneIcon(quality)
    if self.ys_icon and G_isNull(self.ys_icon) == false then
        local q = tonumber(quality) or 1
        if q < 1 then
            q = 1
        elseif q > 3 then
            q = 3
        end
        G_changeSprite(self.ys_icon, "ac_ksdb_ys_type"..q..".png")
    end
    self:setStoneGlow(quality)
end

function acKsdbTab1:setStoneGlow(quality)
    if not self.effectNodeLayer then
        return
    end
    local q = tonumber(quality) or 1
    if q < 1 then
        q = 1
    elseif q > 3 then
        q = 3
    end
    if self.ys_glow and G_isNull(self.ys_glow) == false and self.ysGlowQuality == q then
        return
    end
    local visible = false
    local opacity = 0
    if self.ys_glow and G_isNull(self.ys_glow) == false then
        visible = self.ys_glow:isVisible()
        opacity = self.ys_glow:getOpacity()
        self.ys_glow:stopAllActions()
        self.ys_glow:removeFromParentAndCleanup(true)
    end
    self.ysGlowQuality = q
    self.ys_glow = G_addOneEff(self.effectNodeLayer, ccp(320, G_SH - 600), 10, "ac_ksdb_ys_effg"..q.."_", {
        anchorCcp = ccp(0.5, 0.5),
        delay = 0.1,
        childNum = -1,
        startIdx = 1,
        blendInfo = {GL_SRC_ALPHA, GL_ONE}
    })
    if self.ys_glow and G_isNull(self.ys_glow) == false then
        self.ys_glow:setVisible(visible)
        self.ys_glow:setOpacity(opacity)
    end
end

function acKsdbTab1:refreshStoneDisplay(force)
    if self.animState and force ~= true then
        return
    end
    if self.leftJxb == nil or G_isNull(self.leftJxb) then
        return
    end
    local hasStone = acKsdbVoApi:hasStone()
    if hasStone then
        local quality = self:getStoneQuality()
        self:setStoneIcon(quality)
        if self.ys_icon and G_isNull(self.ys_icon) == false then
            self.ys_icon:setVisible(true)
            self.ys_icon:setOpacity(255)
        end
        if self.ys_glow and G_isNull(self.ys_glow) == false then
            self.ys_glow:setVisible(true)
            self.ys_glow:setOpacity(255)
        end
        G_changeSprite(self.leftJxb, "ac_ksdb_jxbl_eff2_5.png")
    else
        if self.ys_icon and G_isNull(self.ys_icon) == false then
            self.ys_icon:setOpacity(0)
            self.ys_icon:setVisible(false)
        end
        if self.ys_glow and G_isNull(self.ys_glow) == false then
            self.ys_glow:setOpacity(0)
            self.ys_glow:setVisible(false)
        end
        G_changeSprite(self.leftJxb, "ac_ksdb_jxbl_eff1_1.png")
    end
    if self.dq_ys and G_isNull(self.dq_ys) == false then
        self.dq_ys:setVisible(hasStone)
    end
    if self.rightJxb and G_isNull(self.rightJxb) == false then
        G_changeSprite(self.rightJxb, "ac_ksdb_jxbr_eff1_1.png")
    end
end

function acKsdbTab1:clearTempEffects()
    if self.rightGlowEff and G_isNull(self.rightGlowEff) == false then
        self.rightGlowEff:stopAllActions()
        self.rightGlowEff:removeFromParentAndCleanup(true)
    end
    self.rightGlowEff = nil
    if self.stoneGlowEff and G_isNull(self.stoneGlowEff) == false then
        self.stoneGlowEff:stopAllActions()
        self.stoneGlowEff:removeFromParentAndCleanup(true)
    end
    self.stoneGlowEff = nil
end

function acKsdbTab1:applyPickSkipState()
    self:setStoneIcon(self:getStoneQuality())
    if self.leftJxb and G_isNull(self.leftJxb) == false then
        self.leftJxb:stopAllActions()
        G_changeSprite(self.leftJxb, "ac_ksdb_jxbl_eff2_5.png")
    end
    if self.ys_icon and G_isNull(self.ys_icon) == false then
        self.ys_icon:stopAllActions()
        self.ys_icon:setVisible(true)
        self.ys_icon:setOpacity(255)
    end
    if self.ys_glow and G_isNull(self.ys_glow) == false then
        self.ys_glow:stopActionByTag(GLOW_FADE_TAG)
        self.ys_glow:setVisible(true)
        self.ys_glow:setOpacity(255)
    end
end

function acKsdbTab1:applyDiscardSkipState()
    if self.leftJxb and G_isNull(self.leftJxb) == false then
        self.leftJxb:stopAllActions()
        G_changeSprite(self.leftJxb, "ac_ksdb_jxbl_eff1_1.png")
    end
    if self.ys_icon and G_isNull(self.ys_icon) == false then
        self.ys_icon:stopAllActions()
        self.ys_icon:setOpacity(0)
        self.ys_icon:setVisible(false)
    end
    if self.ys_glow and G_isNull(self.ys_glow) == false then
        self.ys_glow:stopActionByTag(GLOW_FADE_TAG)
        self.ys_glow:setOpacity(0)
        self.ys_glow:setVisible(false)
    end
end

function acKsdbTab1:applyPolishSkipState()
    if self.rightJxb and G_isNull(self.rightJxb) == false then
        self.rightJxb:stopAllActions()
        G_changeSprite(self.rightJxb, "ac_ksdb_jxbr_eff1_1.png")
    end
    self:clearTempEffects()
end

function acKsdbTab1:applyStoneGlowSkipState()
    self:clearTempEffects()
    if self.rightJxb and G_isNull(self.rightJxb) == false then
        G_changeSprite(self.rightJxb, "ac_ksdb_jxbr_eff1_1.png")
    end
    if self.ys_icon and G_isNull(self.ys_icon) == false then
        self.ys_icon:stopAllActions()
        self.ys_icon:setOpacity(0)
        self.ys_icon:setVisible(false)
    end
    if self.ys_glow and G_isNull(self.ys_glow) == false then
        self.ys_glow:stopActionByTag(GLOW_FADE_TAG)
        self.ys_glow:setOpacity(0)
        self.ys_glow:setVisible(false)
    end
end

function acKsdbTab1:playPickStoneAnimation(quality)
    if self.leftJxb == nil or G_isNull(self.leftJxb) then
        return
    end
    self.animState = "pick"
    self.isPolishFinal = false
    self.isJumpAni = false
    self:clearTempEffects()
    self:setMaskLayer(true)

    self:setStoneIcon(quality or self:getStoneQuality())
    if self.ys_icon and G_isNull(self.ys_icon) == false then
        self.ys_icon:stopAllActions()
        self.ys_icon:setVisible(true)
        self.ys_icon:setOpacity(0)
    end
    if self.ys_glow and G_isNull(self.ys_glow) == false then
        self.ys_glow:stopActionByTag(GLOW_FADE_TAG)
        self.ys_glow:setVisible(true)
        self.ys_glow:setOpacity(0)
    end
    self.leftJxb:stopAllActions()

    local frameTime = 0.1
    local acArr1 = CCArray:create()
    for i = 1, 4 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ksdb_jxbl_eff1_"..i..".png")
        if frame then
            acArr1:addObject(frame)
        end
    end
    local anim1 = CCAnimation:createWithSpriteFrames(acArr1)
    anim1:setDelayPerUnit(frameTime)

    local acArr2 = CCArray:create()
    for i = 1, 5 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ksdb_jxbl_eff2_"..i..".png")
        if frame then
            acArr2:addObject(frame)
        end
    end
    local anim2 = CCAnimation:createWithSpriteFrames(acArr2)
    anim2:setDelayPerUnit(frameTime)

    local function onAnimEnd()
        if self.isJumpAni then
            return
        end
        self.animState = nil
        self:setMaskLayer(false)
        self:updateUI()
        self.pendingRefreshAfterPick = false
    end
    local seq = G_getActionSequence({
        CCAnimate:create(anim1),
        CCAnimate:create(anim2),
        CCCallFunc:create(onAnimEnd)
    })
    self.leftJxb:runAction(seq)

    local fadeDelay = frameTime * 4 + frameTime * 2
    E_dealyFun(self.effectNodeLayer, fadeDelay, function()
        if self.isJumpAni then
            return
        end
        if self.ys_icon and G_isNull(self.ys_icon) == false then
            self.ys_icon:stopAllActions()
            self.ys_icon:runAction(CCFadeTo:create(0.2, 255))
        end
        if self.ys_glow and G_isNull(self.ys_glow) == false then
            self.ys_glow:stopActionByTag(GLOW_FADE_TAG)
            local fade = CCFadeTo:create(0.2, 255)
            fade:setTag(GLOW_FADE_TAG)
            self.ys_glow:runAction(fade)
        end
    end)
end

function acKsdbTab1:playDiscardStoneAnimation()
    if self.leftJxb == nil or G_isNull(self.leftJxb) then
        return
    end
    self.animState = "discard"
    self.isPolishFinal = false
    self.isJumpAni = false
    self:clearTempEffects()
    self:setMaskLayer(true)

    if self.ys_icon and G_isNull(self.ys_icon) == false then
        self.ys_icon:stopAllActions()
        self.ys_icon:setVisible(true)
        self.ys_icon:runAction(CCFadeTo:create(0.2, 0))
    end
    if self.ys_glow and G_isNull(self.ys_glow) == false then
        self.ys_glow:stopActionByTag(GLOW_FADE_TAG)
        self.ys_glow:setVisible(true)
        local fade = CCFadeTo:create(0.2, 0)
        fade:setTag(GLOW_FADE_TAG)
        self.ys_glow:runAction(fade)
    end

    local function playLeftReverse()
        if self.isJumpAni then
            return
        end
        self.leftJxb:stopAllActions()
        local frameTime = 0.1
        local acArr = CCArray:create()
        for i = 4, 1, -1 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ksdb_jxbl_eff1_"..i..".png")
            if frame then
                acArr:addObject(frame)
            end
        end
        local anim = CCAnimation:createWithSpriteFrames(acArr)
        anim:setDelayPerUnit(frameTime)
        local function onAnimEnd()
            if self.isJumpAni then
                return
            end
            self.animState = nil
            self:setMaskLayer(false)
            self:updateUI()
        end
        local seq = G_getActionSequence({
            CCAnimate:create(anim),
            CCCallFunc:create(onAnimEnd)
        })
        self.leftJxb:runAction(seq)
    end
    E_dealyFun(self.effectNodeLayer, 0.2, playLeftReverse)
end

function acKsdbTab1:playStoneGlow(quality)
    local q = tonumber(quality) or 1
    if q < 1 then
        q = 1
    elseif q > 3 then
        q = 3
    end
    if self.ys_icon and G_isNull(self.ys_icon) == false then
        self.ys_icon:stopAllActions()
        self.ys_icon:setOpacity(0)
        self.ys_icon:setVisible(false)
    end
    if self.ys_glow and G_isNull(self.ys_glow) == false then
        self.ys_glow:stopActionByTag(GLOW_FADE_TAG)
        self.ys_glow:setOpacity(0)
        self.ys_glow:setVisible(false)
    end
    local prefix = "ac_ksdb_ys_eff"..q.."_"
    self.stoneGlowEff = G_addOneEff(self.effectNodeLayer, ccp(320,G_SH - 500), 10, prefix, {
        anchorCcp = ccp(0.5, 0.5),
        delay = 0.1,
        childNum = 5,
        startIdx = 1,
        isOne = true,
        blendInfo = {GL_SRC_ALPHA, GL_ONE},
        callBack = function()
            if self.isJumpAni then
                return
            end
            if self.leftJxb == nil or G_isNull(self.leftJxb) then
                self:finishPolishAnimation()
                return
            end
            self.leftJxb:stopAllActions()
            local frameTime = 0.1
            local acArr = CCArray:create()
            for i = 4, 1, -1 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ksdb_jxbl_eff1_"..i..".png")
                if frame then
                    acArr:addObject(frame)
                end
            end
            local anim = CCAnimation:createWithSpriteFrames(acArr)
            anim:setDelayPerUnit(frameTime)
            local function onAnimEnd()
                if self.isJumpAni then
                    return
                end
                self:finishPolishAnimation()
            end
            local seq = G_getActionSequence({
                CCAnimate:create(anim),
                CCCallFunc:create(onAnimEnd)
            })
            self.leftJxb:runAction(seq)
        end
    })
end

function acKsdbTab1:finishPolishAnimation()
    self.animState = nil
    self.isPolishFinal = false
    self:clearTempEffects()
    if self.rightJxb and G_isNull(self.rightJxb) == false then
        self.rightJxb:stopAllActions()
        G_changeSprite(self.rightJxb, "ac_ksdb_jxbr_eff1_1.png")
    end
    if self.pendingClearStone then
        acKsdbVoApi:clear()
        self.pendingClearStone = false
    end
    self:setMaskLayer(false)
    self:showReward()
    self:updateUI()
end

function acKsdbTab1:playPolishAnimation(isFinal, quality)
    if self.rightJxb == nil or G_isNull(self.rightJxb) then
        return
    end
    self.animState = "polish"
    self.isPolishFinal = isFinal == true
    self.isJumpAni = false
    self:clearTempEffects()
    self:setMaskLayer(true)

    self.rightJxb:stopAllActions()
    local frameTime = 0.1
    local acArr1 = CCArray:create()
    for i = 1, 4 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ksdb_jxbr_eff1_"..i..".png")
        if frame then
            acArr1:addObject(frame)
        end
    end
    local anim1 = CCAnimation:createWithSpriteFrames(acArr1)
    anim1:setDelayPerUnit(frameTime)

    local acArr2 = CCArray:create()
    for i = 1, 12 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ksdb_jxbr_eff2_"..i..".png")
        if frame then
            acArr2:addObject(frame)
        end
    end
    local anim2 = CCAnimation:createWithSpriteFrames(acArr2)
    anim2:setDelayPerUnit(frameTime)

    local acArr3 = CCArray:create()
    for i = 4, 1, -1 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ksdb_jxbr_eff1_"..i..".png")
        if frame then
            acArr3:addObject(frame)
        end
    end
    local anim3 = CCAnimation:createWithSpriteFrames(acArr3)
    anim3:setDelayPerUnit(frameTime)

    local function onRightEnd()
        if self.isJumpAni then
            return
        end
        if self.isPolishFinal then
            self.animState = "stoneGlow"
            self:playStoneGlow(quality or self:getStoneQuality())
        else
            self:finishPolishAnimation()
        end
    end
    local seq = G_getActionSequence({
        CCAnimate:create(anim1),
        CCAnimate:create(anim2),
        CCAnimate:create(anim3),
        CCCallFunc:create(onRightEnd)
    })
    self.rightJxb:runAction(seq)

    local glowDelay = frameTime * 4
    E_dealyFun(self.effectNodeLayer, glowDelay, function()
        if self.isJumpAni then
            return
        end
        self.rightGlowEff = G_addOneEff(self.effectNodeLayer, ccp(393, G_SH - 531), 16, "ac_ksdb_jxbr_effg_", {
            anchorCcp = ccp(0.5, 0.5),
            delay = frameTime,
            childNum = 5,
            startIdx = 1,
            isOne = true,
            blendInfo = {GL_SRC_ALPHA, GL_ONE}
        })
    end)
end


function acKsdbTab1:tick()
end

function acKsdbTab1:updateUI(effect)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self.vo = acKsdbVoApi:getAcVo()
    self:refreshBtnState()
    self:refreshStoneDisplay()
end

--点击跳过
function acKsdbTab1:clickMaskFunc()
    if self.isJumpAni then
        return
    end
    self.vo = acKsdbVoApi:getAcVo()
    self.isJumpAni = true
    if self.effectNodeLayer then
        self.effectNodeLayer:stopAllActions()
    end
    if self.leftJxb and G_isNull(self.leftJxb) == false then
        self.leftJxb:stopAllActions()
    end
    if self.rightJxb and G_isNull(self.rightJxb) == false then
        self.rightJxb:stopAllActions()
    end
    if self.ys_icon and G_isNull(self.ys_icon) == false then
        self.ys_icon:stopAllActions()
    end
    if self.ys_glow and G_isNull(self.ys_glow) == false then
        self.ys_glow:stopActionByTag(GLOW_FADE_TAG)
    end
    self:clearTempEffects()
    if self.animState == "pick" then
        self:applyPickSkipState()
    elseif self.animState == "discard" then
        self:applyDiscardSkipState()
    elseif self.animState == "polish" then
        self:applyPolishSkipState()
    elseif self.animState == "stoneGlow" then
        self:applyStoneGlowSkipState()
    end
    self.pendingRefreshAfterPick = false
    if self.pendingClearStone then
        acKsdbVoApi:clear()
        self.pendingClearStone = false
    end
    self.animState = nil
    self.isPolishFinal = false
    self:setMaskLayer(false)

    -- 停止旋转动画
    if self.sm_eff then
        self.sm_eff:stopAllActions()
        self.sm_eff:setRotation(0)
    end

    -- 移除所有红点
    if self.redDotList then
        for _, dot in pairs(self.redDotList) do
            if dot.sp and G_isNull(dot.sp) == false then
                dot.sp:stopAllActions()
                dot.sp:removeFromParentAndCleanup(true)
            end
        end
        self.redDotList = nil
    end

    self:updateUI(false)
    self:showReward()
end

function acKsdbTab1:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0,0))
    else
        self.isJumpAni = false
        self.maskLayer:setPosition(ccp(9999,0))
    end
end

function acKsdbTab1:refreshProNum()
    self:refreshBtnState()
end

function acKsdbTab1:refreshBtnState()
    if not self.giftBtn then
        return
    end
    self.vo = acKsdbVoApi:getAcVo()
    local hasStone = acKsdbVoApi:hasStone()
    local isFreeBuy = acKsdbVoApi:isFreeStone()
    local gemNum = playerVoApi:getGems()
    local remainTimes = hasStone and self:getRemainDrawTimes() or 0
    local stoneQuality = hasStone and self:getStoneQuality() or 1

    if self.zwys then
        self.zwys:setVisible(not hasStone)
    end
    if self.dmcsBg then
        self.dmcsBg:setVisible(hasStone)
    end
    if self.dq_ys then
        self.dq_ys:setVisible(hasStone)
    end
    if hasStone and self.dmcs then
        local stoneName = getlocal("ac_ksdb_ys_type"..stoneQuality)
        self.dmcs:setString(getlocal("ac_ksdb_dm_num", {remainTimes, stoneName}))
    end

    self.giftBtn:setVisible(not hasStone)
    if self.buyCostNode then
        self.buyCostNode:setVisible(not hasStone)
    end
    if self.giftLb then
        self.giftLb:setString(getlocal("ac_ksdb_buy_btn"))
    end

    if not hasStone and self.buyCostNode then
        if isFreeBuy then
            self.buyItemSp:setVisible(false)
            self.buyItemSp:setScale(0)
            self.buyGemSp:setVisible(false)
            self.buyGemSp:setScale(0)
            self.buyCostLb:setString(getlocal("ac_flzk_btn_free"))
            self.buyCostLb:setColor(G_ColorWhite)
            self.buyCostLb:setVisible(true)
            self:refreshCostNodeLayout(self.buyCostNode, self.buyItemSp, self.buyCostLb, self.giftBtn)
        else
            local buyPropNum = acKsdbVoApi:getProNum(self.costBuyData.key)
            local useProp = buyPropNum > 0
            local buyCost = useProp and self.costBuyData.num or acKsdbVoApi:getBuyCost()
            self.buyItemSp:setVisible(useProp)
            self.buyItemSp:setScale(useProp and (self.buyItemScale or 0.5) or 0)
            self.buyGemSp:setVisible(not useProp)
            self.buyGemSp:setScale((not useProp) and (self.buyGemScale or 1) or 0)
            self.buyCostLb:setString(buyCost)
            local able
            if useProp then
                able = buyPropNum >= self.costBuyData.num
            else
                able = gemNum >= buyCost
            end
            self.buyCostLb:setColor(able and G_ColorWhite or G_ColorRed)
            self:refreshCostNodeLayout(self.buyCostNode, useProp and self.buyItemSp or self.buyGemSp, self.buyCostLb, self.giftBtn)
        end
    end

    if self.btnArr then
        local drawPropNum = acKsdbVoApi:getProNum(self.costData.key)
        local showOneKey = self:isOneKeyUnlock()
        local canOneKey = showOneKey and remainTimes > 0
        local centerX = G_SW * 0.5
        for _, v in pairs(self.btnArr) do
            if v.btn then
                if v.isOneKey then
                    v.btn:setVisible(hasStone and showOneKey)
                else
                    v.btn:setVisible(hasStone)
                end
            end
            if v.menu and G_isNull(v.menu) == false then
                local posY = v.defaultY or G_getPy(v.menu)
                local posX = v.defaultX or centerX
                if not showOneKey and not v.isOneKey then
                    posX = centerX
                end
                v.menu:setPosition(ccp(posX, posY))
            end
            local showNode = hasStone and (not v.isOneKey or showOneKey)
            if v.node then
                v.node:setVisible(showNode)
            end
            if v.btn and v.isOneKey then
                v.btn:setEnabled(canOneKey)
            end
            if not showNode then
                if v.itemSp then
                    v.itemSp:setScale(0)
                end
                if v.gemSp then
                    v.gemSp:setScale(0)
                end
            end
            if showNode and v.costLb then
                local drawCost = nil
                local originalCost = nil
                local curTimes = v.isOneKey and remainTimes or v.num
                if curTimes <= 0 then
                    v.node:setVisible(false)
                end
                if curTimes == 1 then
                    drawCost = acKsdbVoApi:getDrawCost()
                    originalCost = acKsdbVoApi:getDrawOriginalCost()
                else
                    drawCost = acKsdbVoApi:getDrawOriginalCost() * curTimes
                    originalCost = drawCost
                end
                local isFree = curTimes == 1 and drawCost == 0
                local useProp = (not isFree) and drawPropNum > 0
                local isDiscount = curTimes == 1 and (not useProp) and drawCost > 0 and originalCost > drawCost

                if v.titleLb then
                    if v.isOneKey then
                        v.titleLb:setString(getlocal("ac_ksdb_logTitle1"))
                    else
                        v.titleLb:setString(getlocal("ac_ksdb_logTitle",{curTimes}))
                    end
                end

                if isFree then
                    if v.itemSp then
                        v.itemSp:setVisible(false)
                        v.itemSp:setScale(0)
                    end
                    if v.gemSp then
                        v.gemSp:setVisible(false)
                        v.gemSp:setScale(0)
                    end
                    if v.preLb then
                        v.preLb:setVisible(false)
                    end
                    if v.preLine then
                        v.preLine:setVisible(false)
                    end
                    v.costLb:setString(getlocal("ac_flzk_btn_free"))
                    v.costLb:setColor(G_ColorWhite)
                    v.costLb:setVisible(true)
                    self:refreshCostNodeLayout(v.node, v.itemSp or v.gemSp, v.costLb, v.btn)
                    v.node:setVisible(true)
                else
                    v.itemSp:setVisible(useProp)
                    v.gemSp:setVisible(not useProp)
                    if v.itemSp then
                        v.itemSp:setScale(useProp and (v.itemScale or 1) or 0)
                    end
                    if v.gemSp then
                        v.gemSp:setScale((not useProp) and (v.gemScale or 1) or 0)
                    end
                    if v.preLb then
                        v.preLb:setVisible(isDiscount and not v.isOneKey)
                    end
                    if v.preLine then
                        v.preLine:setVisible(isDiscount and not v.isOneKey)
                    end
                    local able
                    if useProp then
                        able = drawPropNum >= self.costData.num * curTimes
                    else
                        able = gemNum >= drawCost
                    end
                    local displayCost = useProp and (self.costData.num * curTimes) or drawCost
                    if isDiscount and v.preLb then
                        v.preLb:setString(originalCost)
                        v.costLb:setColor(able and ccc3(0,255,0) or G_ColorRed)
                    else
                        v.costLb:setColor(able and G_ColorWhite or G_ColorRed)
                    end
                    v.costLb:setString(displayCost)
                    self:refreshCostNodeLayout(v.node, useProp and v.itemSp or v.gemSp, v.costLb, v.btn, v.preLb, v.preLine)
                    v.node:setVisible(true)
                end
            end
        end
    end
end

function acKsdbTab1:refreshCostNodeLayout(node, iconSp, costLb, btn, preLb, preLine)
    if not node or not iconSp or not costLb or not btn then
        return
    end
    local spacing = 5
    local iconW = G_getW(iconSp, true)
    local preVisible = preLb and preLb:isVisible() or false
    local preW = preVisible and G_getW(preLb, true) or 0
    local costW = G_getW(costLb, true)
    local h = G_getH(iconSp, true)
    if preVisible then
        h = math.max(h, G_getH(preLb, true))
    end
    h = math.max(h, G_getH(costLb, true))
    if iconW <= 0 and not preVisible then
        node:setContentSize(CCSizeMake(costW, h))
        local centerY = h * 0.5
        costLb:setAnchorPoint(ccp(0.5,0.5))
        costLb:setPosition(ccp(costW * 0.5, centerY))
        node:setPositionX(G_getW(btn) * 0.5)
        return
    end
    costLb:setAnchorPoint(ccp(0,0.5))
    local totalW = iconW + spacing + costW
    if preVisible then
        totalW = iconW + spacing + preW + spacing + costW
    end
    node:setContentSize(CCSizeMake(totalW, h))
    local centerY = h * 0.5
    iconSp:setPosition(ccp(0, centerY))
    local x = iconW + spacing
    if preVisible then
        preLb:setPosition(ccp(x, centerY))
        if preLine then
            preLine:setPosition(ccp(G_getW(preLb) * 0.6 , G_getH(preLb) * 0.6))
            preLine:setScaleX(G_getW(preLb) / G_getW(preLine) + 2)
        end
        x = x + preW + spacing
    end
    costLb:setPosition(ccp(x, centerY))
    node:setPositionX(G_getW(btn) * 0.5 + COST_NODE_OFFSET_X)
end

function acKsdbTab1:initBottomNode()
    if self.bottomNodeLayer and  G_isNull(self.bottomNodeLayer) == false then
        self.bottomNodeLayer:removeFromParentAndCleanup(true)
        self.bottomNodeLayer = nil
    end

    if self.openBtn and  G_isNull(self.openBtn) == false then
        self.openBtn:removeFromParentAndCleanup(true)
        self.openBtn = nil
    end
   
    self.bottomNodeLayer = CCLayer:create()
    self.bottomNodeLayer:setAnchorPoint(ccp(0,0))
    self.bottomNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.bottomNodeLayer,1)
    self.btnArr = {}
    local polishBtnY = G_isIPad(50,140)

    local function buyFun()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local isFreeBuy = acKsdbVoApi:isFreeStone()
        local buyPropNum = acKsdbVoApi:getProNum(self.costBuyData.key)
        local useProp = (not isFreeBuy) and buyPropNum > 0
        local buyCost = acKsdbVoApi:getBuyCost()
        if not isFreeBuy and not useProp then
            if playerVoApi:getGems() < buyCost then
                G_goToDialog("gb", self.layerNum + 1, true)
                return
            end
        end
        local function socketCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        local acData = sData.data.ksdb 
                        if acData then
                            acKsdbVoApi:updateData(acData)
                        end
                        if not isFreeBuy and not useProp then
                            playerVoApi:setGems(playerVoApi:getGems() - buyCost)
                        end --ac_hhjj_lb14
                        G_showTipsDialog(getlocal("ac_hhjj_lb14"))
                        local rewardData = nil
                        if acData and acData.reward then
                            rewardData = acData.reward
                        elseif sData.data.reward then
                            rewardData = sData.data.reward
                        end
                        if rewardData then
                            FormatItem2(rewardData, true, true)
                        end
                        if self.giftBtn then
                            self.giftBtn:setVisible(false)
                        end
                        if self.buyCostNode then
                            self.buyCostNode:setVisible(false)
                        end
                        if self.zwys then
                            self.zwys:setVisible(false)
                        end
                        local stoneQuality = self:getStoneQuality()
                        if self:isSkipAnim() then
                            self.pendingRefreshAfterPick = false
                            self:applyPickSkipState()
                            self:updateUI()
                        else
                            self.pendingRefreshAfterPick = true
                            self:playPickStoneAnimation(stoneQuality)
                        end
                    end
                end
            end
        end
        local type = (not isFreeBuy and not useProp) and 1 or 0
        socketHelper:ksdb_stone(type,socketCallback)
    end
    local btn,xx,lb = G_addBtn(self.bottomNodeLayer,self.layerNum,ccp(G_SW / 2, polishBtnY),"","ac_bzld_btn_cz.png","ac_bzld_btn_cz.png",buyFun,{tag = 101,anchorCcp=ccp(0.5,0), touchNum=5})
    self.giftBtn = btn
    self.giftLb = lb
    self.giftLb:setColor(ccc3(74,41,0))
    self.giftLb:setPositionY(lb:getPositionY() + 4)
    local buyCostNode = G_addNode(btn, ccp(0, G_getH(btn) + 18), {anchorCcp = ccp(0.5, 0.5)})
    local buyItemSp = G_addItem(buyCostNode, self.layerNum +1, ccp(0, 0), 50, self.costBuyData, {isNoBg = true,isShowNum = false,callFun = nil,anchorCcp = ccp(0,0.5)})
    -- buyItemSp:setOpacity(0)
    local buyGemSp = G_addSp(buyCostNode, ccp(0, 0), "IconGold.png", {anchorCcp=ccp(0,0.5), scale=1})
    local buyCostLb = G_addLb(buyCostNode, ccp(0, 0), "0", G_getLS(20,20), {anchorCcp=ccp(0,0.5)})
    self.buyCostNode = buyCostNode
    self.buyItemSp = buyItemSp
    self.buyGemSp = buyGemSp
    self.buyCostLb = buyCostLb
    self.buyItemScale = 0.5
    self.buyGemScale = buyGemSp:getScale()

    local drawFunc = function(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
       
        local isOneKey = tonumber(tag) == 0
        local remainTimes = self:getRemainDrawTimes()
        if isOneKey and self:isOneKeyUnlock() == false then
            return
        end
        local num = isOneKey and remainTimes or tonumber(tag) or 1
        if num <= 0 then
            return
        end
        local drawCost = nil
        if num == 1 then
            drawCost = acKsdbVoApi:getDrawCost()
        else
            drawCost = acKsdbVoApi:getDrawOriginalCost() * num
        end
        local isFree = num == 1 and drawCost == 0
        local pnum = acKsdbVoApi:getProNum(self.costData.key)
        local useProp = (not isFree) and pnum > 0
        local gemCost = 0
        if useProp then
            local snum = self.costData.num * num
            if pnum < snum then
                if acKsdbVoApi.showBuyPropSD then
                    acKsdbVoApi:showBuyPropSD(self.layerNum,function()
                        self:refreshBtnState()
                    end)
                else
                    G_showTipsDialog(getlocal("noenough_prop1"))
                end
                do return end
            end
        else
            gemCost = drawCost
            if playerVoApi:getGems() < gemCost then
                G_goToDialog("gb", self.layerNum + 1, true)
                return
            end
        end

        local idx = num
        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        local oldQuality = self:getStoneQuality()
                        local acData = sData.data.ksdb 
                        if acData then
                            acKsdbVoApi:updateData(acData)
                        end

                        if useProp == false and gemCost > 0 then
                            -- playerVoApi:setGems(playerVoApi:getGems() - gemCost)
                        end
                        local isFinal = false
                        if acData and not acData.se then
                            isFinal = true
                        end
                        local rewardData = nil
                        if acData and acData.reward then
                            rewardData = acData.reward
                        elseif sData.data.reward then
                            rewardData = sData.data.reward
                        end
                        local stoneQuality = oldQuality
                        if acData and acData.se and acData.se[1] then
                            stoneQuality = tonumber(acData.se[1]) or stoneQuality
                        end
                        local expandedReward = {}
                         if rewardData then
                            for k, v in pairs(rewardData) do
                                local items = FormatItem(v)
                                for _, item in pairs(items) do
                                    table.insert(expandedReward, item)
                                end
                            end
                        end
                        if self:isSkipAnim() then
                            if isFinal then
                                acKsdbVoApi:clear()
                                self.pendingClearStone = false
                            end
                            FormatItem2(expandedReward, true, true,nil,nil,nil,true)
                            self:updateUI()
                        else
                            if rewardData then
                                self.recordReward = G_clone(expandedReward)
                            end
                            self.pendingClearStone = isFinal
                            self:playPolishAnimation(isFinal, stoneQuality)
                        end
                    end
                end
            else
                self:setMaskLayer(false)
            end
        end
        local u = useProp and 1 or 0
        socketHelper:ksdb_open(u,idx,callback)
    end
  
    local btnScale = 1
    for i = 1,2 do
        local isOne = i == 1
        local num = isOne and 1 or self.drawMax
        local x = isOne and G_SW / 2 - 35 - 105 or G_SW / 2 + 35 + 105
        local bstr = isOne and "newUI_btn4.png" or "newUI_btn5.png"
        local titleStr = isOne and getlocal("ac_ksdb_logTitle",{num}) or getlocal("ac_ksdb_logTitle1")
        local tag = isOne and 1 or 0
        local oneBtn,bnu,blb = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(x,polishBtnY + 11), titleStr, bstr, bstr, drawFunc, {fsize=G_getLS(20, 18),tag = tag,anchorCcp=ccp(0.5,0)})
       
        local node_gem = G_addNode(oneBtn, ccp(0, G_getH(oneBtn) + 18), {
            anchorCcp = ccp(0.5, 0.5),
        })

        local rd = G_addItem(node_gem, self.layerNum +1, ccp(0, 0), 50, self.costData, {isNoBg = true,isShowNum = false,callFun = nil,anchorCcp = ccp(0,0.5)})
        -- rd:setOpacity(0)
        local gemSp = G_addSp(node_gem, ccp(0, 0), "IconGold.png", {anchorCcp=ccp(0,0.5), scale=1})
        local preLb = G_addLb(node_gem, ccp(0, 0), "0", G_getLS(20,20), {anchorCcp=ccp(0,0.5), fColor = G_ColorRed})
        local preLine = G_addLb(preLb, ccp(G_getW(preLb) * 0.6 , G_getH(preLb) * 0.6), "-", G_getLS(20, 18),
                            { fColor = G_ColorRed, scaleY = 1.3, anchorCcp = ccp(0.5, 0.5)})
        -- preLine:setRotation(-20)
        preLb:setVisible(false)
        preLine:setVisible(false)
        local ctLb = G_addLb(node_gem, ccp(0, 0), self.costData.num * num ,G_getLS(20,20),{anchorCcp=ccp(0,0.5)})

        node_gem:setContentSize(CCSizeMake(1, 1))
        node_gem:setPositionX(G_getW(oneBtn) * 0.5)
        node_gem:setAnchorPoint(ccp(0.5, 0.5))
        -- blb:setPositionY(blb:getPositionY() + 20)
        self.btnArr[i] = {btn= oneBtn, menu = bnu, defaultX = x, defaultY = polishBtnY + 11, costLb = ctLb, itemSp = rd, gemSp = gemSp, preLb = preLb, preLine = preLine, node = node_gem, num = num, titleLb = blb, isOneKey = (not isOne), itemScale = rd:getScale(), gemScale = gemSp:getScale()}
    end

    --抽奖记录
    local function recordFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acKsdbVoApi:showLogSD(self.layerNum + 1,self)
        -- local function callback(fn,data)
        --     local ret,sData = base:checkServerData(data)
        --     if ret == true then
        --         if sData.data then
        --             if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
        --                 require "luascript/script/game/scene/gamedialog/activityAndNote/qbqq/acQbqqLogSD"
        --                 local td=acQbqqLogSD:new()
        --                 local params = {cellTitle = "ac_mmpy_logTitle",layerNum=self.layerNum + 1, parent=self, titleStr=getlocal("ac_xnqf_lb5"), width=530, height=650, logList=sData.data.log}
        --                 td:init(params)
        --             end
        --         end
        --     end
        -- end
        -- socketHelper:ksdb_getlog(callback)
    end
    local recordBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(15, G_SH - 364),"","adj_icon_record.png","adj_icon_record.png",recordFunc,{anchorCcp=ccp(0,1), touchNum=7,childNum = 2})

    --奖励预览
    local function tqFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acKsdbVoApi:showRewardDialog(self.layerNum)
    end
    local tqBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(G_SW- 15, G_SH - 364),"","common_btn_reward.png","common_btn_reward.png",tqFunc,{anchorCcp=ccp(1,1), touchNum=7,childNum = 2})


     -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acKsdbVoApi:getJumpFlag()
        local setValue
        if temp == nil or temp == "" or tonumber(temp) == 0 then
            setValue = 1
            showSp1:setVisible(false)
            showSp2:setVisible(true)
        else
            setValue = 0
            showSp1:setVisible(true)
            showSp2:setVisible(false)
        end
        acKsdbVoApi:setJumpFlag(setValue)
    end
    local by = 161
    local oy = G_isIPad(20,45)
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5 - 12,by - oy ), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(200, 50), {anchorCcp=ccp(0.5, 0.5), opacity=0, touchNum=2, layerNum=self.layerNum, callFun=jumpTouch})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_select2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_select1.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(22, 20), {anchorCcp=ccp(0,0.5), childNum=3})

    local temp = acKsdbVoApi:getJumpFlag()
    if temp == nil or temp == "" or tonumber(temp) == 0 then
        showSp1:setVisible(true)
        showSp2:setVisible(false)
    else
        showSp1:setVisible(false)
        showSp2:setVisible(true)
    end

    self:refreshBtnState()

    -- 团结礼包
    if base.tjlb ~= 0 then
        local function jumpFunc()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        local btn_tjlb, btn_tjlbMenu = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(G_SW - 15, by + 50), "",
            "tjlb_enterIcon.png", "tjlb_enterIcon.png", jumpFunc, {
                anchorCcp = ccp(1, 0),
                childNum = 1
            })
        local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb) / 2, G_getH(btn_tjlb) / 2 + 15), 9,
            "ac_xzzz_tjlbEff", {
                anchorCcp = ccp(0.5, 0.5),
                delay = 0.1,
                startIdx = 0,
                blendInfo = {GL_SRC_ALPHA, GL_ONE},
                scale = 1
            })
        local lbBg = G_addSp(btn_tjlb, ccp(G_getW(btn_tjlb) / 2, 27), "common_tjlb_lbBg.png", {
            anchorCcp = ccp(0.5, 1),
            childNum = 2,
            noTouch = true
        })
        G_addLb(lbBg, getCenterPoint(lbBg), getlocal("activity_tjlb_title"), G_getLS(18, 16), {
            anchorCcp = ccp(0.5, 0.5),
            childNum = 3,
            fColor11 = ccc3(255, 227, 122)
        })
    end
end

function acKsdbTab1:showReward()
    local reward = self.recordReward
    self.recordReward = nil
    if reward and SizeOfTable(reward) > 0 then
        FormatItem2(reward, true, true,nil,nil,nil,true)
    end
end
