acJwdjDialog=commonDialog:new()
local COST_NODE_OFFSET_X = 0

function acJwdjDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/acJwdj/acJwdj")
    G_ap("public/acJwdj/acJwdjEffect") --特效
    G_ap("public/acFsjnl/acFsjnlImage1")
    return nc
end 

function acJwdjDialog:dispose()
    G_rp("public/acJwdj/acJwdj")
    G_rp("public/acJwdj/acJwdjEffect") --特效
    G_rj("public/acJwdj/ac_jwdj_bg.jpg")
    G_rp("public/acFsjnl/acFsjnlImage1") --抽奖记录


    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acJwdjDialog:loadingData()
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jwdj then
            if sData.data.jwdj then
                acJwdjVoApi:updateData(sData.data.jwdj)
            end
            self:initTableView()
		end
	end
	socketHelper:jwdj_get(realSwitchSubTab)
end

function acJwdjDialog:initTableView()

    --打磨工具道具
    self.vo = acJwdjVoApi:getAcVo()
    local drawProp = acJwdjVoApi:getAcCfg("drawProp")
    self.costData = FormatItem(drawProp,nil,true)[1]
    local drawNums = acJwdjVoApi:getDrawNums()
    self.drawMax = drawNums[#drawNums] or 5

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-94),getlocal("activity_timeLabel")..":"..timeStr,20,{fColor=ccc3(204,153,0),anchorCcp=ccp(0.5,1),childNum=3})
    
    local drawRand = acJwdjVoApi:getAcCfg("drawRand") or {}
    local times = tonumber(acJwdjVoApi:getAcCfg("times")) or 0
    local getLimit = tonumber(acJwdjVoApi:getAcCfg("getLimit")) or 0
    local rewardCfg = acJwdjVoApi:getAcCfg("severReward")
    local rewardItem = rewardCfg and FormatItem(rewardCfg, nil, true)[1] or nil
    local rewardNum = rewardItem and (tonumber(rewardItem.num) or 0) or 0
    local infoParamTb = {
        {tonumber(drawRand[1]) or 0, tonumber(drawRand[2]) or 0},
        {times},
        {},
        {rewardNum, getLimit},
    }
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-92), 4, "ac_jwdj_info_v".. self.vo.appear .. "_des",{labelCanScroll = true,anchorCcp=ccp(0.5,1),childNum=3, paramTb = infoParamTb})

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acJwdj/ac_jwdj_bg.jpg", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})
    local tips_f = G_addSp(self.bgLayer,ccp(G_SW/2,G_SH - 140),"ac_jwdj_tips_f.png", {childNum = 4,anchorCcp=ccp(0.5,1)})
    local tipsCount = tonumber(self.vo and self.vo.c or 0) or 0
    self.tipsLb = G_addWrapLb(tips_f, getCenterPoint(tips_f), getlocal("ac_jwdj_tips_lb", {tipsCount}), G_getLS(20,18), 540, {lbType = "center", anchorCcp = ccp(0.5,0.5)})
    self:refreshTips()

    -- local numbg = G_addSp(self.bkg,ccp(G_SW/2,G_getH(self.bkg) - 594),"ac_ksdb_dkys.png", {childNum = 2,anchorCcp=ccp(0.5,1)})
    -- self.dmcs = G_addWrapLb(numbg, getCenterPoint(numbg), getlocal("ac_ksdb_tips_lb"), G_getLS(20,18), 300, {isBold = true, fColor = ccc3(204,255,255), lbType = "center", anchorCcp = ccp(0.5,0.5)})
    -- self.dmcsBg = numbg

    -- self.zwys = G_addSp(self.bkg,ccp(G_SW/2,G_getH(self.bkg) - 260),"ac_ksdb_zwys.png", {childNum = 2,anchorCcp=ccp(0.5,1)})
    -- G_addWrapLb(self.zwys, ccp(G_getCx(self.zwys),G_getCy(self.zwys) - 30), getlocal("ac_ksdb_tips_lb2"), G_getLS(40,36), 400, {isBold1 = true, fColor = ccc3(255,255,204),lbType = "center", anchorCcp = ccp(0.5,0.5)})

    self:initServerProgressNode()
    self:initEffectNode()
    self:initBottomNode()
    self:refreshServerProgress()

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

function acJwdjDialog:initServerProgressNode()
    if self.serverProLayer and G_isNull(self.serverProLayer) == false then
        self.serverProLayer:removeFromParentAndCleanup(true)
        self.serverProLayer = nil
    end

    self.serverProLayer = CCLayer:create()
    self.serverProLayer:setAnchorPoint(ccp(0,0))
    self.serverProLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.serverProLayer, 2)
    
    local frameSp = G_addSp(self.serverProLayer, ccp(0, 370), "ac_jwdj_nljd_fl.png", {anchorCcp=ccp(0,0)})
    self.serverProFrame = frameSp

    local rewardBg = G_addSp(frameSp, ccp(G_getW(frameSp) * 0.5, G_getH(frameSp) + 15), "ac_jwdj_nl_f.png", {anchorCcp=ccp(0.5,1), childNum=5})
    self.serverRewardBg = rewardBg

    local rewardCfg = acJwdjVoApi:getAcCfg("severReward")
    local rewardItem = rewardCfg and FormatItem(rewardCfg, nil, true)[1] or nil
    local function rewardClick()
        local state = self:getServerRewardState()
        if not state.isUnlock then
            G_showTipsDialog(getlocal("ac_jwdj_dm_num2", {state.needNum}))
            return false
        end
        if state.canReward then
            self:requestServerReward(state.canNum)
            return false
        else
            if rewardItem then
                return true 
            end
        end
    end
    if rewardItem then
        local iconSize = 60
        local icon = G_addItem(rewardBg, self.layerNum + 1, ccp(G_getW(rewardBg) * 0.5, G_getH(rewardBg) * 0.55), iconSize, rewardItem, {isNoBg = true, isShowNum = false, anchorCcp = ccp(0.5,0.5), callFun = rewardClick})
        self.serverRewardIcon = icon
        self.serverRewardItem = rewardItem

        local numBg = G_addSp(rewardBg, ccp(G_getW(rewardBg) * 0.5, 10), "ac_jwdj_num_f.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
        self.serverRewardNumLb = G_addLb(numBg, ccp(G_getW(numBg) - 4, G_getH(numBg) * 0.5), "x"..tostring(rewardItem.num or 1), G_getLS(18,16), {anchorCcp=ccp(1,0.5)})

        self.serverRewardCountBg = G_addSp(rewardBg, ccp(G_getW(rewardBg) - 8, G_getH(rewardBg) - 8), "ac_jwdj_sign.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        self.serverRewardCountLb = G_addLb(self.serverRewardCountBg, getCenterPoint(self.serverRewardCountBg), "0", G_getLS(16,14), {anchorCcp=ccp(0.5,0.5)})
        self.serverRewardLock = G_addSp(rewardBg, getCenterPoint(rewardBg), "ac_jwdj_lock.png", {anchorCcp=ccp(0.5,0.5), childNum=4})
    end

    local barBgSp = CCSprite:createWithSpriteFrameName("ac_jwdj_proBg.png")
    local barSize = barBgSp and barBgSp:getContentSize() or CCSizeMake(12, 300)
    local barBottom = 64
    local barCenterY = barBottom + barSize.height * 0.5
    local barNode = G_addNode(frameSp, ccp(G_getW(frameSp) * 0.5, barCenterY), {anchorCcp=ccp(0.5,0.5), childNum=1})
    barNode:setContentSize(barSize)
    AddProgramTimer2(barNode, ccp(barSize.width * 0.5, barSize.height * 0.5), 101, 102, nil, "ac_jwdj_proBg.png", "ac_jwdj_pro.png", 103, 1, 1, nil, ccp(0,1), nil, nil, nil, ccp(0,0))
    self.serverProTimer = tolua.cast(barNode:getChildByTag(101), "CCProgressTimer")
    local proBg = barNode:getChildByTag(103)
    if self.serverProTimer then
        self.serverProTimer:setPercentage(0)
    end
    if proBg then
    end

    local tipY = 20
    self.serverProTipLb = G_addLb(frameSp, ccp(G_getW(frameSp) * 0.5, tipY + 20), getlocal("ac_jwdj_pro_tips"), G_getLS(16,14), {anchorCcp=ccp(0.5,0.5), lbType = "center"})
    self.serverProValueLb = G_addLb(frameSp, ccp(G_getW(frameSp) * 0.5, tipY), "0/0", G_getLS(18,16), {fColor = ccc3(255,204,102), anchorCcp=ccp(0.5,0.5), lbType = "center"})

end

function acJwdjDialog:refreshServerProgress()
    local vo = acJwdjVoApi:getAcVo()
    local cur = 0
    if vo and vo.sr and vo.sr[1] then
        cur = tonumber(vo.sr[1]) or 0
    end
    local max = tonumber(acJwdjVoApi:getAcCfg("severLimit")) or 0
    if max < 0 then
        max = 0
    end
    local percent = 0
    if max > 0 then
        percent = cur / max * 100
        if percent > 100 then
            percent = 100
        elseif percent < 0 then
            percent = 0
        end
    end
    local function updateProValue()
        if self.serverProValueLb then
            self.serverProValueLb:setString(FormatNumber(cur).."/"..FormatNumber(max))
        end
    end
    if self.serverProTimer then
        local fromPercent = self.serverProTimer:getPercentage() or 0
        if math.abs(fromPercent - percent) > 0.1 then
            self.serverProTimer:stopAllActions()
            local progressFromTo = CCProgressFromTo:create(0.5, fromPercent, percent)
            local progressCallFunc = CCCallFunc:create(updateProValue)
            self.serverProTimer:runAction(CCSequence:createWithTwoActions(progressFromTo, progressCallFunc))
        else
            self.serverProTimer:setPercentage(percent)
            updateProValue()
        end
    else
        updateProValue()
    end

    local state = self:getServerRewardState(vo)
    if self.serverRewardCountLb then
        self.serverRewardCountLb:setString(state.canNum)
    end
    if self.serverRewardCountBg then
        self.serverRewardCountBg:setVisible(state.canReward and state.isUnlock)
    end
    if self.serverRewardLock then
        self.serverRewardLock:setVisible(not state.isUnlock)
    end

    local showCx = percent >= 50 and percent <= 75
    local showAll = percent > 75
    if self.cx_glow then
        self.cx_glow:setVisible(showCx or showAll)
    end
    if self.xccz_glow then
        self.xccz_glow:setVisible(showAll)
    end
    if self.sccz_glow then
        self.sccz_glow:setVisible(showAll)
    end
end

function acJwdjDialog:getServerRewardState(vo)
    vo = vo or acJwdjVoApi:getAcVo()
    local limit = tonumber(acJwdjVoApi:getAcCfg("getLimit")) or 0
    local chargeTimes = tonumber(vo and vo.c or 0) or 0
    local isUnlock = (limit <= 0) or (chargeTimes >= limit)
    local needNum = 0
    if limit > 0 and chargeTimes < limit then
        needNum = limit - chargeTimes
    end
    local canNum = 0
    if vo and vo.sr and vo.sr[2] then
        canNum = tonumber(vo.sr[2]) or 0
    end
    local claimed = tonumber(vo and vo.r or 0) or 0
    if canNum > 0 and claimed > 0 then
        canNum = math.max(0, canNum - claimed)
    end
    local canReward = canNum > 0
    return {isUnlock = isUnlock, canReward = canReward, canNum = canNum, needNum = needNum}
end

function acJwdjDialog:requestServerReward(num)
    local count = tonumber(num) or 0
    if count <= 0 then
        return
    end
    local function callback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret == true then
            if sData.data and G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                local acData = sData.data.jwdj
                if acData then
                    acJwdjVoApi:updateData(acData)
                end
                local rewardData = acData and acData.reward or sData.data.reward
                if rewardData then
                    FormatItem2(rewardData, true, true)
                end
                self:updateUI()
            end
        end
    end
    socketHelper:jwdj_reward(count, callback)
end

function acJwdjDialog:initEffectNode()
    self.effectNodeLayer = CCLayer:create()
    self.effectNodeLayer:setAnchorPoint(ccp(0, 0))
    self.effectNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effectNodeLayer, 3)
    self.effectZ = {
        spread = 1,
        di = 2,
        bottom = 3,
        lowerCharge = 4,
        lower = 5,
        shock = 6,
        zhong = 7,
        up = 8,
        upperCharge = 9,
        upper = 10,
        charge = 11,
        continuous = 12,
    }

    local centerPos = ccp(G_SW * 0.5, G_SH * 0.5)
    self.uiEffDi = G_addSp(self.effectNodeLayer, centerPos, "ac_jwdj_eff_di.png", {anchorCcp = ccp(0.5, 0.5), childNum = self.effectZ.di})
    self.uiEffBottom = G_addSp(self.effectNodeLayer, centerPos, "ac_jwdj_eff_bottom.png", {anchorCcp = ccp(0.5, 0.5), childNum = self.effectZ.bottom})
    self.uiEffZhong = G_addSp(self.effectNodeLayer, centerPos, "ac_jwdj_eff_zhong.png", {anchorCcp = ccp(0.5, 0.5), childNum = self.effectZ.zhong})
    self.uiEffUp = G_addSp(self.effectNodeLayer, centerPos, "ac_jwdj_eff_up.png", {anchorCcp = ccp(0.5, 0.5), childNum = self.effectZ.up})

    --下层常驻glow
    self.xccz_glow = G_addOneEff(self.effectNodeLayer, ccp(328, G_SH - 474), 10, "ac_jwdj_eff_xccz_g", {blendInfo = {GL_SRC_ALPHA, GL_ONE}, delay = 0.1, childNum = self.effectZ.lower})
    if self.xccz_glow then
        self.xccz_glow:setVisible(false)
    end
    --上层常驻glow
    self.sccz_glow = G_addOneEff(self.effectNodeLayer, ccp(498, G_SH - 387), 10, "ac_jwdj_eff_sccz_g", {blendInfo = {GL_SRC_ALPHA, GL_ONE}, delay = 0.1, childNum = self.effectZ.upper, scale = 2})
    if self.sccz_glow then
        self.sccz_glow:setVisible(false)
    end
    --持续glow
    self.cx_glow = G_addOneEff(self.effectNodeLayer, ccp(560, G_SH - 347), 10, "ac_jwdj_eff_cx_g", {blendInfo = {GL_SRC_ALPHA, GL_ONE}, delay = 0.1, childNum = self.effectZ.continuous})
    if self.cx_glow then
        self.cx_glow:setVisible(false)
    end
    self.animState = nil
end

function acJwdjDialog:isSkipAnim()
    local temp = acJwdjVoApi:getJumpFlag()
    return temp ~= nil and temp ~= "" and tonumber(temp) ~= 0
end

function acJwdjDialog:clearChargeEffect()
    if self.chargeNodes then
        for _, sp in pairs(self.chargeNodes) do
            if sp and G_isNull(sp) == false then
                sp:stopAllActions()
                sp:removeFromParentAndCleanup(true)
            end
        end
    end
    self.chargeNodes = nil
end

function acJwdjDialog:applyChargeSkipState()
    self:clearChargeEffect()
end

function acJwdjDialog:createAnimSprite(picName, maxNum, pos, zOrder, opt)
    opt = opt or {}
    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName.."1.png")
    if frame == nil then
        return nil
    end
    local sp = CCSprite:createWithSpriteFrameName(picName.."1.png")
    sp:setAnchorPoint(opt.anchorCcp or ccp(0.5,0.5))
    sp:setPosition(pos)
    if opt.opacity ~= nil then
        sp:setOpacity(opt.opacity)
    end
    if opt.scale then
        sp:setScale(opt.scale)
    end
    if opt.isBlend == nil or opt.isBlend == true then
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        -- blendInfo = {GL_SRC_ALPHA, GL_ONE}
        if opt.blendInfo then
            blendFunc.src = opt.blendInfo[1] or blendFunc.src
            blendFunc.dst = opt.blendInfo[2] or blendFunc.dst
        end
        sp:setBlendFunc(blendFunc)
    end
    self.effectNodeLayer:addChild(sp, zOrder)

    local animArr = CCArray:create()
    for i = 1, maxNum do
        local f = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName..i..".png")
        if f then
            animArr:addObject(f)
        end
    end
    local anim = CCAnimation:createWithSpriteFrames(animArr)
    anim:setDelayPerUnit(opt.delay or 0.1)
    local animate = CCAnimate:create(anim)
    local repeatTimes = opt.repeatTimes or 1
    local action = animate
    if repeatTimes > 1 then
        action = CCRepeat:create(animate, repeatTimes)
    end

    local seqArr = CCArray:create()
    if opt.startDelay and opt.startDelay > 0 then
        seqArr:addObject(CCDelayTime:create(opt.startDelay))
    end
    if opt.fadeInTime then
        seqArr:addObject(CCFadeTo:create(opt.fadeInTime, opt.fadeInOpacity or 255))
    end
    seqArr:addObject(action)
    if opt.callBack or opt.removeOnFinish ~= false then
        local function onEnd()
            if opt.callBack then
                opt.callBack()
            end
            if opt.removeOnFinish ~= false then
                if sp and G_isNull(sp) == false then
                    sp:stopAllActions()
                    sp:removeFromParentAndCleanup(true)
                end
            end
        end
        seqArr:addObject(CCCallFunc:create(onEnd))
    end
    sp:runAction(CCSequence:create(seqArr))
    return sp
end

function acJwdjDialog:finishChargeAnimation()
    if self.animState ~= "charge" then
        return
    end
    self.animState = nil
    self:clearChargeEffect()
    self:setMaskLayer(false)
    self:showReward()
    self:updateUI()
end

function acJwdjDialog:playChargeAnimation()
    local playShock = self.shouldPlayShock
    self.shouldPlayShock = nil
    if self.effectNodeLayer == nil or G_isNull(self.effectNodeLayer) then
        self:showReward()
        self:updateUI()
        return
    end
    self.animState = "charge"
    self.isJumpAni = false
    self:setMaskLayer(true)
    self:clearChargeEffect()
    self.chargeNodes = {}
    local function addNode(node)
        if node then
            table.insert(self.chargeNodes, node)
        end
    end

    local spreadDelay = 0.1
    local spreadStartDelay = 2
    local spreadFadeIn = 0.01
    local spreadFrames = 20
    local spreadTotal = spreadStartDelay + spreadFadeIn + spreadDelay * spreadFrames
    if playShock then
        local spread = self:createAnimSprite("ac_jwdj_eff_ksb_g", spreadFrames, ccp(235, G_SH - 515), self.effectZ.spread, {
            delay = spreadDelay,
            startDelay = spreadStartDelay,
            opacity = 0,
            fadeInTime = spreadFadeIn,
            scale = 2,
            callBack = function()
                self:finishChargeAnimation()
            end
        })
        addNode(spread)
        if spread == nil then
            self:finishChargeAnimation()
            return
        end
    else
        local finishDelay = math.min(spreadTotal, 2)
        local finishNode = CCNode:create()
        finishNode:setAnchorPoint(ccp(0,0))
        finishNode:setPosition(ccp(0,0))
        self.effectNodeLayer:addChild(finishNode, self.effectZ.spread)
        finishNode:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(finishDelay), CCCallFunc:create(function()
            self:finishChargeAnimation()
        end)))
        addNode(finishNode)
    end

    local lowerCharge = self:createAnimSprite("ac_jwdj_eff_xcjn_g", 10, ccp(392, G_SH - 431), self.effectZ.lowerCharge, {repeatTimes = 2, delay = 0.1, opacity = 0})
    if lowerCharge then
        lowerCharge:runAction(G_getActionSequence({
            CCFadeTo:create(0.5, 255),
            CCDelayTime:create(1),
            CCFadeTo:create(0.5, 0)
        }))
        addNode(lowerCharge)
    end

    if playShock then
        local shock = self:createAnimSprite("ac_jwdj_eff_cjb_g", 10, ccp(315, G_SH - 460), self.effectZ.shock, { blendInfo = {GL_SRC_ALPHA, GL_ONE},delay = 0.1, startDelay = 2, opacity = 0, fadeInTime = 0.01})
        addNode(shock)
    end

    local upperCharge = self:createAnimSprite("ac_jwdj_eff_scjn_g", 10, ccp(495, G_SH - 375), self.effectZ.upperCharge, { blendInfo = {GL_SRC_ALPHA, GL_ONE},repeatTimes = 2, delay = 0.1, opacity = 0, scale = 2, startDelay = 0.5})
    if upperCharge then
        upperCharge:runAction(G_getActionSequence({
            CCDelayTime:create(0.5),
            CCFadeTo:create(0.5, 255),
            CCDelayTime:create(1),
            CCFadeTo:create(0.5, 0)
        }))
        addNode(upperCharge)
    end

    local chargeGlow = self:createAnimSprite("ac_jwdj_eff_jn_g", 10, ccp(562, G_SH - 347), self.effectZ.charge, { blendInfo = {GL_SRC_ALPHA, GL_ONE},repeatTimes = 2, delay = 0.1})
    if chargeGlow then
        chargeGlow:runAction(G_getActionSequence({
            CCDelayTime:create(1.5),
            CCFadeTo:create(0.5, 0)
        }))
        addNode(chargeGlow)
    end
end



function acJwdjDialog:tick()
end

function acJwdjDialog:updateUI(effect)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self.vo = acJwdjVoApi:getAcVo()
    self:refreshBtnState()
    self:refreshTips()
    self:refreshDmcs()
    self:refreshServerProgress()
end

--点击跳过
function acJwdjDialog:clickMaskFunc()
    if self.isJumpAni then
        return
    end
    self.vo = acJwdjVoApi:getAcVo()
    self.isJumpAni = true
    if self.effectNodeLayer then
        self.effectNodeLayer:stopAllActions()
    end
    if self.animState == "charge" then
        self:applyChargeSkipState()
    end
    self.animState = nil
    self:setMaskLayer(false)

    self:updateUI(false)
    self:showReward()
end

function acJwdjDialog:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0,0))
    else
        self.isJumpAni = false
        self.maskLayer:setPosition(ccp(9999,0))
    end
end

function acJwdjDialog:refreshProNum()
    self:refreshBtnState()
end

function acJwdjDialog:getDrawCostInfo(num)
    local info = {
        num = num or 1,
        useFree = false,
        useProp = false,
        useGem = false,
        propCost = 0,
        gemCost = 0,
        originalGemCost = 0,
        isDiscount = false,
        hasEnoughProp = true,
        hasEnoughGem = true,
    }
    local drawNum = tonumber(info.num) or 1
    if drawNum < 1 then
        drawNum = 1
    end
    info.num = drawNum
    if drawNum == 1 and acJwdjVoApi:isFree() then
        info.useFree = true
        return info
    end
    local propNum = acJwdjVoApi:getProNum(self.costData.key)
    if propNum > 0 then
        info.useProp = true
        info.propNum = propNum
        info.propCost = self.costData.num * drawNum
        info.hasEnoughProp = propNum >= info.propCost
        return info
    end
    info.useGem = true
    local baseGem = acJwdjVoApi:getGemCost()
    info.originalGemCost = baseGem * drawNum
    -- if drawNum > 1 then
    --     info.isDiscount = true
    --     info.gemCost = math.floor(info.originalGemCost * 0.9)
    -- else
        info.gemCost = info.originalGemCost
    -- end
    info.hasEnoughGem = playerVoApi:getGems() >= info.gemCost
    return info
end

function acJwdjDialog:refreshBtnState()
    if not self.btnArr then
        return
    end
    for _, v in pairs(self.btnArr) do
        local num = v.num or 1
        local info = self:getDrawCostInfo(num)
        if v.btn and num == 1 then
            local btnPic = info.useFree and "ac_jwdj_btn0.png" or "ac_jwdj_btn1.png"
            G_changeBtnNormalImage(v.btn, btnPic)
        end
        if v.titleLb then
            v.titleLb:setString(getlocal("ac_jwdj_logTitle", {num}))
        end
        if v.itemSp then
            v.itemSp:setVisible(info.useProp)
            v.itemSp:setScale(info.useProp and (v.itemScale or 1) or 0)
        end
        if v.gemSp then
            v.gemSp:setVisible(info.useGem)
            v.gemSp:setScale(info.useGem and (v.gemScale or 1) or 0)
        end
        if v.preLb then
            v.preLb:setVisible(info.isDiscount)
        end
        if v.preLine then
            v.preLine:setVisible(info.isDiscount)
        end
        if info.useFree then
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
        elseif info.useProp then
            local ownNum = info.propNum
            if ownNum == nil then
                ownNum = acJwdjVoApi:getProNum(self.costData.key)
            end
            local ownStr = FormatNumber(tonumber(ownNum) or 0)
            v.costLb:setString(ownStr .. "/" .. tostring(info.propCost))
            v.costLb:setColor(info.hasEnoughProp and G_ColorWhite or G_ColorRed)
        else
            local ownStr = FormatNumber(playerVoApi:getGems())
            v.costLb:setString(ownStr .. "/" .. tostring(info.gemCost))
            if info.isDiscount and v.preLb then
                v.preLb:setString(info.originalGemCost)
                v.costLb:setColor(info.hasEnoughGem and ccc3(0,255,0) or G_ColorRed)
            else
                v.costLb:setColor(info.hasEnoughGem and G_ColorWhite or G_ColorRed)
            end
        end
        if v.btn then
            if info.useProp then
                v.btn:setEnabled(info.hasEnoughProp)
            elseif info.useGem then
                v.btn:setEnabled(info.hasEnoughGem)
            else
                v.btn:setEnabled(true)
            end
        end
        local iconSp = info.useProp and v.itemSp or v.gemSp
        if v.node and v.costLb and v.btn and iconSp then
            self:refreshCostNodeLayout(v.node, iconSp, v.costLb, v.btn, v.preLb, v.preLine)
            v.node:setVisible(true)
        end
    end
end

function acJwdjDialog:refreshDmcs()
    if not self.dmcs then
        return
    end
    local cfgTimes = tonumber(acJwdjVoApi:getAcCfg("times")) or 0
    local curTimes = tonumber(self.vo and self.vo.v or 0) or 0
    local leftTimes = cfgTimes - curTimes
    if leftTimes < 0 then
        leftTimes = 0
    end
    self.dmcs:setString(getlocal("ac_jwdj_dm_num", {leftTimes}))
end

function acJwdjDialog:refreshTips()
    if not self.tipsLb then
        return
    end
    local srNum = 0
    if self.vo and self.vo.sr and self.vo.sr[2] then
        srNum = tonumber(self.vo.sr[2]) or 0
    end
    -- local gotNum = tonumber(self.vo and self.vo.r or 0) or 0
    -- local count = srNum + gotNum
    self.tipsLb:setString(getlocal("ac_jwdj_tips_lb", {srNum}))
end

function acJwdjDialog:refreshCostNodeLayout(node, iconSp, costLb, btn, preLb, preLine)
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

function acJwdjDialog:initBottomNode()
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


    local drawFunc = function(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local num = tonumber(tag) or 1
        if num <= 0 then
            return
        end
        local info = self:getDrawCostInfo(num)
        local preServerRewardNum = 0
        local preVo = acJwdjVoApi:getAcVo()
        if preVo and preVo.sr and preVo.sr[2] then
            preServerRewardNum = tonumber(preVo.sr[2]) or 0
        end
        if info.useProp and info.hasEnoughProp == false then
            G_showTipsDialog(getlocal("noenough_prop1"))
            do return end
        end
        if info.useGem and info.hasEnoughGem == false then
            G_goToDialog("gb", self.layerNum + 1, true)
            return
        end

        local function addRewards(rewardList, rewardData)
            if not rewardData then
                return
            end
            if rewardData[1] and rewardData[1].key then
                for _, v in pairs(rewardData) do
                    table.insert(rewardList, v)
                end
                return
            end
            if rewardData[1] and type(rewardData[1]) == "table" then
                for _, v in pairs(rewardData) do
                    local items = FormatItem(v)
                    for _, item in pairs(items) do
                        table.insert(rewardList, item)
                    end
                end
            else
                local items = FormatItem(rewardData)
                for _, item in pairs(items) do
                    table.insert(rewardList, item)
                end
            end
        end

        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data and G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    local acData = sData.data.jwdj 
                    if acData then
                        acJwdjVoApi:updateData(acData)
                    end
                    if info.useGem and info.gemCost and info.gemCost > 0 then
                        playerVoApi:setGems(playerVoApi:getGems() - info.gemCost)
                    end
                    local postServerRewardNum = preServerRewardNum
                    if acData and acData.sr and acData.sr[2] then
                        postServerRewardNum = tonumber(acData.sr[2]) or 0
                    end
                    self.shouldPlayShock = postServerRewardNum > preServerRewardNum
                    local rewardList = {}
                    local rewardData = acData and acData.reward or sData.data.reward
                    local cReward = acData and acData.creward or sData.data.creward
                    addRewards(rewardList, rewardData)
                    addRewards(rewardList, cReward)
                    if SizeOfTable(rewardList) > 0 then
                        self.recordReward = rewardList
                    else
                        self.recordReward = nil
                    end
                    if self:isSkipAnim() then
                        self.shouldPlayShock = nil
                        self:updateUI()
                        self:showReward()
                    else
                        self:playChargeAnimation()
                    end
                end
            end
        end
        local f = info.useFree and 1 or 0
        local p = info.useProp and 1 or 0
        socketHelper:jwdj_draw(num,f,p,callback)
    end
  
    local btnScale = 1
    for i = 1,2 do
        local isOne = i == 1
        local num = isOne and 1 or self.drawMax
        local x = isOne and G_SW / 2 - 35 - 105 or G_SW / 2 + 35 + 105
        local bstr = isOne and "ac_jwdj_btn1.png" or "ac_jwdj_btn2.png"
        local titleStr = getlocal("ac_jwdj_logTitle",{num})
        local tag = num
        local oneBtn,bnu,blb = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(x,polishBtnY + 11), titleStr, bstr, bstr, drawFunc, {fsize=G_getLS(20, 18),tag = tag,anchorCcp=ccp(0.5,0)})
        oneBtn:setSelectedImage(nil)
        local node_gem = G_addNode(oneBtn, ccp(0, G_getH(oneBtn) + 13), {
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
        blb:setPositionY(blb:getPositionY() + 3)
        self.btnArr[i] = {btn= oneBtn, menu = bnu, defaultX = x, defaultY = polishBtnY + 11, costLb = ctLb, itemSp = rd, gemSp = gemSp, preLb = preLb, preLine = preLine, node = node_gem, num = num, titleLb = blb, itemScale = rd:getScale(), gemScale = gemSp:getScale()}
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
        acJwdjVoApi:showLogSD(self.layerNum + 1,self)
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
    local recordBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(15, 280),"","ac_common_img2.png","ac_common_img2.png",recordFunc,{anchorCcp=ccp(0,0), touchNum=7,childNum = 2})

    --奖励预览
    local function tqFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acJwdjVoApi:showRewardDialog(self.layerNum)
    end
    local tqBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(G_SW- 15, 280),"","common_btn_reward.png","common_btn_reward.png",tqFunc,{anchorCcp=ccp(1,0), touchNum=7,childNum = 2})


     -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acJwdjVoApi:getJumpFlag()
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
        acJwdjVoApi:setJumpFlag(setValue)
    end
    local by = 161
    local oy = G_isIPad(20,45)
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5 - 12,by - oy ), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(200, 50), {anchorCcp=ccp(0.5, 0.5), opacity=0, touchNum=2, layerNum=self.layerNum, callFun=jumpTouch})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_select2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_select1.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(22, 20), {anchorCcp=ccp(0,0.5), childNum=3})

    local temp = acJwdjVoApi:getJumpFlag()
    if temp == nil or temp == "" or tonumber(temp) == 0 then
        showSp1:setVisible(true)
        showSp2:setVisible(false)
    else
        showSp1:setVisible(false)
        showSp2:setVisible(true)
    end

    self:refreshBtnState()

    self.dmcs = G_addWrapLb(self.bottomNodeLayer, ccp(G_SW /2, polishBtnY + 135), getlocal("ac_jwdj_dm_num",{""}), G_getLS(20,18), 300, {isBold = true, fColor = ccc3(255,204,0), lbType = "center", anchorCcp = ccp(0.5,0.5)})
    self:refreshDmcs()
end

function acJwdjDialog:showReward()
    if self.recordReward and SizeOfTable(self.recordReward) > 0 then
        FormatItem2(self.recordReward, true, true,nil,nil,nil,true)
    end
    self.recordReward = nil
end
