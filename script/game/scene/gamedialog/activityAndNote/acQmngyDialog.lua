
-- 活动 奇妙南瓜夜主界面
acQmngyDialog=commonDialog:new()
local QMNGY_V2_FORCE_FIRE_DEBUG_ENABLED = false -- 正式流程保护开关：保持 false
local QMNGY_V3_RANDOM_B5_FLOW_DEBUG_ON_ENTER = false -- 临时调试开关：默认关闭

function acQmngyDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    base.pauseSync = true

    nc.awardAddPosy = 10
    nc.rCellList = {}
    nc.verString = acQmngyVoApi:getVersion(true)
    nc.bkgPath = acQmngyVoApi:getMainBgPath(nc.verString)
    nc.v2TreeYOffset = 15
    nc.v3EggYOffset = 0
    nc.v2ForceFireDebugMode = false -- 临时调试：强力灌溉走100%特效（不重开轮次）
    nc.v2BuffB5LastActive = false
    nc.v2SkipB5OnFirstRefresh = true
    nc.v3RandomB5FlowDebugPlayed = false
    nc.v3BuffB5LastActive = false
    nc.v3SkipB5OnFirstRefresh = true

    G_ap("public/acQmngy/acQmngyImage1")
    G_ap("public/acQmngy/acQmngyEffImage1")
    if tonumber(nc.verString) == 2 or tonumber(nc.verString) == 3 then
        G_ap("public/acQmngy/acQmngyEffImage2")
    end

    G_ap("public/acXytz/acXytzImages")
    G_ap("public/acFhjtb/acFhjtbEff1")
    G_ap("public/acFhjtb/acFhjtbEff2")
    G_ap("public/acFhjtb/acFhjtbEff3")
    G_ap("public/acFhjtb/acFhjtbEff4")
    G_ap("public/acFhjtb/acFhjtbImages2") --风筝和小兔子图片

    return nc
end

function acQmngyDialog:dispose()
    local bkgPath = self and self.bkgPath or "public/acQmngy/acQmngy_bkg_1.jpg"

    base.pauseSync = false

    if self and G_isNull(self.v2TreeLayer) == false then
        self.v2TreeLayer:removeFromParentAndCleanup(true)
        self.v2TreeLayer = nil
        self.v2TreeSpTb = nil
        self.v2TreeIdleEff = nil
        self.v2BuffB5Eff = nil
    end
    if self and G_isNull(self.v3EggLayer) == false then
        self.v3EggLayer:removeFromParentAndCleanup(true)
        self.v3EggLayer = nil
        self.v3EggSpTb = nil
        self.v3BuffB5Eff = nil
        self.v3BuffB5HammerSp = nil
    end

    G_rp("public/acQmngy/acQmngyImage1")
    G_rp("public/acQmngy/acQmngyEffImage1")
    if self and (tonumber(self.verString) == 2 or tonumber(self.verString) == 3) then
        G_rp("public/acQmngy/acQmngyEffImage2")
    end

    G_rp("public/acXytz/acXytzImages")
    G_rp("public/acFhjtb/acFhjtbEff1")
    G_rp("public/acFhjtb/acFhjtbEff2")
    G_rp("public/acFhjtb/acFhjtbEff3")
    G_rp("public/acFhjtb/acFhjtbEff4")
    G_rp("public/acFhjtb/acFhjtbImages2")

    G_rj(bkgPath)
    self = nil
end

function acQmngyDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)

    local acVo = acQmngyVoApi:getAcVo()

    local yDiff = 0 - G_is5x(20,155)
    -- 各个格子点的坐标
    self.posTb = {
        ccp(320, 401+yDiff),
        ccp(253, 377+yDiff),
        ccp(185, 401+yDiff),
        ccp(118, 424+yDiff),
        ccp(52, 448+yDiff),
        ccp(52, 497+yDiff),
        ccp(52, 547+yDiff),
        ccp(118, 572+yDiff),
        ccp(118, 620+yDiff),
        ccp(185, 644+yDiff),
        ccp(253, 668+yDiff),
        ccp(320, 644+yDiff),
        ccp(387, 668+yDiff),
        ccp(454, 644+yDiff),
        ccp(521, 620+yDiff),
        ccp(521, 572+yDiff),
        ccp(587, 547+yDiff),
        ccp(587, 497+yDiff),
        ccp(587, 448+yDiff),
        ccp(521, 424+yDiff),
        ccp(454, 401+yDiff),
        ccp(387, 377+yDiff),
    }

    -- 各个格子点的层级
    self.posZorderTb = {
        0, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 100, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59,
    }

    -- 当亲兔子的位置
    self.stayPosIndex = acVo.stay or 1

    -- 选择如意骰子点数的板子
    self:initSelectContent()

    self:initContent()
end

function acQmngyDialog:initContent()
    local bkgPath = self.bkgPath or acQmngyVoApi:getMainBgPath()
    self.bkgPath = bkgPath
    G_addSp_noPlist(self.bgLayer, bkgPath, ccp(G_SW/2, G_SH - 85), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 活动时间
    self:initInfo()

    local function rCallBack()
        if self:isQmngyV2() == true then
            self:ensureV2TreeLayer()
            self:refreshV2TreeStage(false)
        elseif self:isQmngyV3() == true then
            self:ensureV3EggLayer()
            self:refreshV3EggStage(false)
        else
            -- 显示boss图标
            self:showBoss()
        end
        -- boss剩余血量进度条
        self:refreshScheduleInfo()
        -- 当前身上带着的buff
        self:refreshBuffNode()
        self:playV3RandomB5FlowDebugOnEnter()
    end
    acQmngyVoApi:requestBossInfo(rCallBack)

    -- 大炮
    self:initCannon()

    -- 奖励预览的弹板
    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            local function refreshFunc()
                self:updateUI()
            end
            acQmngyVoApi:showAchiTaskSD(self.layerNum+1, refreshFunc)
        elseif tag == 12 then
            local function refreshFunc()
                if self:checkCanRefresh() == true then
                    self:initBtns()
                end
            end
            acQmngyVoApi:showPassportDialog(self.layerNum+1, refreshFunc)
        elseif tag == 13 then
            acQmngyVoApi:showRankDialog(self.layerNum+1)
        end
    end
    local btnReward, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), nil, "acQmngy_btnTask.png", "acQmngy_btnTask.png", clickHandler, {anchorCcp=ccp(0.5, 0.5), childNum=4, tag=11, useBtn6=true})
    btnReward:setPosition(50, G_SH - 200)
    btnReward:setTag(11)
    self.taskBtnItem = btnReward
    self:refreshAchiTaskBtnRedPoint()

    local btnPassport = GetButtonItem6("acQmngy_btnPassport.png",clickHandler)
    btnMenu:addChild(btnPassport)
    btnPassport:setPosition(G_getPx(btnReward), G_getPy(btnReward) - 85)
    btnPassport:setTag(12)

    local btnRank = GetButtonItem6("acQmngy_btnRank.png",clickHandler)
    btnMenu:addChild(btnRank)
    btnRank:setPosition(G_SW - G_getPx(btnReward), G_getPy(btnReward))
    btnRank:setTag(13)

    -- 跳过动画
    local jumpNodeY = btnReward:getPositionY()
    local nodeW = 0
    local jumpNode = CCNode:create()
    jumpNode:setAnchorPoint(ccp(0.5, 0.5))

    -- 跳过按钮
    local jumpBg = G_addSp(jumpNode, ccp(0, 0), "newUI_check_1.png", {anchorCcp=ccp(0,0.5), childNum=1})
    local flagStr = acQmngyVoApi:getJumpEffFlag()
    if flagStr == "1" then
        self.seleceFlag = "1"
    else
        self.seleceFlag = "0"
    end
    local function selectFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local curStatus = self.seleceFlag == "0" and "1" or "0"
        if self.jumpSp and tolua.cast(self.jumpSp, "LuaCCSprite") then
            self.jumpSp:setVisible(curStatus == "1")
        end
        self.seleceFlag = curStatus
        acQmngyVoApi:setJumpEffFlag(curStatus)
    end
    self.jumpSp = G_addSp(jumpBg, getCenterPoint(jumpBg), "newUI_check_2.png", {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=10, layerNum=self.layerNum, callFun=selectFunc})
    self.jumpSp:setVisible(self.seleceFlag == "1")
    nodeW = nodeW + G_getW(jumpBg) + 5
    -- 文字
    local descLb = G_addWrapLb(jumpNode, ccp(nodeW, 0), acQmngyVoApi:getVersionLocal("ac_qmngy_lb_jumpEff"), G_getLS(20, 16), 100, {anchorCcp=ccp(0,0.5),childNum=1})
    nodeW = nodeW + G_getW(descLb)

    G_addSp(jumpNode, ccp(nodeW/2, 0), "acQmngy_skipActionBg.png", {anchorCcp=ccp(0.5,0.5), childNum=0, noTouch=true})

    jumpNode:setContentSize(CCSizeMake(nodeW,1))
    local jh = 320 - G_is5x(20,155)
    jumpNode:setPosition(ccp(G_SW/2, jh))
    self.bgLayer:addChild(jumpNode, 4)

    -- 按钮
    self:initBtns()
    -- 奖励格子分布
    self:initCellMap()

    -- 骰子
    self.diceY = G_SH - 650
    local dicePic = "ac_xytz_dice5.png"
    local diceNum = acQmngyVoApi:getAcVo().diceNum
    if diceNum then
        dicePic = "ac_xytz_dice"..diceNum..".png"
    end

    self.diceSp=CCSprite:createWithSpriteFrameName(dicePic)
    self.diceSp:setAnchorPoint(ccp(0.5,0.5))
    self.diceSp:setPosition(ccp(G_SW/2, self.diceY))
    self.diceSp:setScale(0.5)
    self.diceSp:setOpacity(0)
    self.bgLayer:addChild(self.diceSp,500)
end

function acQmngyDialog:isQmngyV2()
    return tonumber(self.verString) == 2
end

function acQmngyDialog:isQmngyV3()
    return tonumber(self.verString) == 3
end

function acQmngyDialog:getQmngyV2OffsetY()
    return tonumber(self.v2TreeYOffset) or 0
end

function acQmngyDialog:getQmngyV2Pos(baseX, baseTopY)
    local topY = baseTopY - self:getQmngyV2OffsetY()
    return ccp(baseX, G_SH - topY)
end

function acQmngyDialog:getQmngyV3OffsetY()
    return tonumber(self.v3EggYOffset) or 0
end

function acQmngyDialog:getQmngyV3Pos(baseX, baseTopY)
    local topY = baseTopY - self:getQmngyV3OffsetY()
    return ccp(baseX, G_SH - topY)
end

function acQmngyDialog:getV3EggPos()
    -- 版本3彩蛋固定位置：320, G_SH-308（不叠加其他偏移）
    return ccp(320, G_SH - 308)
end

function acQmngyDialog:getV3EggGlowPos()
    -- 版本3碎裂glow/碎块固定位置：320, G_SH-288（不叠加其他偏移）
    return ccp(320, G_SH - 278)
end

function acQmngyDialog:getV2B5BuffPos()
    return self:getQmngyV2Pos(320, 553)
end

function acQmngyDialog:getV2TreeIdleScaleByStage(stage)
    if tonumber(stage) == 3 then
        return 1
    elseif tonumber(stage) == 2 then
        return 0.9
    end
    return 0.75
end

function acQmngyDialog:ensureV2TreeIdleEff()
    if self:isQmngyV2() == false or G_isNull(self.v2TreeLayer) == true then
        return
    end
    if G_isNull(self.v2TreeIdleEff) == true then
        self.v2TreeIdleEff = G_addOneEff(self.v2TreeLayer, self:getQmngyV2Pos(320, 250), 10, "acQmngy_v2_eff_dj", {delay=0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=2, isOne=false, scale=self:getV2TreeIdleScaleByStage(1)})
    end
end

function acQmngyDialog:updateV2TreeIdleEff(stage)
    self:ensureV2TreeIdleEff()
    if G_isNull(self.v2TreeIdleEff) == true then
        return
    end
    local curStage = tonumber(stage) or tonumber(self.v2TreeStage)
    if curStage == nil or curStage < 1 or curStage > 3 then
        self.v2TreeIdleEff:setVisible(false)
        return
    end
    self.v2TreeIdleEff:setVisible(true)
    self.v2TreeIdleEff:setPosition(self:getQmngyV2Pos(320, 250))
    self.v2TreeIdleEff:setScale(self:getV2TreeIdleScaleByStage(curStage))
end

function acQmngyDialog:isV2ForceFireDebugEnabled()
    return QMNGY_V2_FORCE_FIRE_DEBUG_ENABLED == true and self.v2ForceFireDebugMode == true
end

function acQmngyDialog:refreshBuffNode()
    if G_isNull(self.buffNode) == false then
        self.buffNode:removeFromParentAndCleanup(true)
        self.buffNode = nil
    end

    local buffList = acQmngyVoApi:getCurBuff()
    self.buffNode = CCNode:create()
    self.buffNode:setAnchorPoint(ccp(0, 0.5))
    
    if SizeOfTable(buffList) > 0 then

        local rwdLb = G_addWrapLb(self.buffNode, ccp(100, 0), acQmngyVoApi:getVersionLocal("ac_qmngy_buffDesc"), G_getLS(20,16), 100, {anchorCcp=ccp(1, 0.5), lbType="right", lbTypeV="center", childNum=2})

        local beginX = G_getPx(rwdLb)
        for k, v in pairs(buffList) do
            local showInfo = {qmngy={}}
            showInfo.qmngy[k]=v
            local showData = FormatItem(showInfo)[1]
            local itemIcon, iconScale = G_addItem(self.buffNode, self.layerNum, ccp(beginX, 0), 50, showData, {childNum=2, isNoBg = true,anchorCcp=ccp(0,0.5),touchNum=2,isShowNum=false, isHideInfoPanelNum=true})

            beginX = beginX + 55
        end
    end

    self.buffNode:setPosition(G_SW-205, 320 - G_is5x(20,155))

    self.bgLayer:addChild(self.buffNode, 4)
    self:refreshV2BuffEffect(buffList)
    self:refreshV3BuffEffect(buffList)
end

function acQmngyDialog:getV2TreeStageByHp(leftHp, maxHp)
    local damage = math.max(0, maxHp - leftHp)
    local animHp = acQmngyVoApi:getAcCfg("animHp") or {}
    local firstHp = animHp[1] or 0
    local secondHp = animHp[2] or firstHp
    if damage >= secondHp then
        return 3
    elseif damage >= firstHp then
        return 2
    end
    return 1
end

function acQmngyDialog:ensureV2TreeLayer()
    if self:isQmngyV2() == false then
        return
    end
    if G_isNull(self.v2TreeLayer) == true then
        self.v2TreeLayer = CCLayer:create()
        self.v2TreeLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.v2TreeLayer:setPosition(0, 0)
        self.bgLayer:addChild(self.v2TreeLayer, 2)
    end
    if self.v2TreeSpTb == nil then
        self.v2TreeSpTb = {}
        local anchor = ccp(320/640, 225/640)
        local treePos = self:getQmngyV2Pos(320, 415)
        self.v2TreeSpTb[1] = G_addSp(self.v2TreeLayer, treePos, "acQmngy_xls.png", {anchorCcp=anchor, childNum=1})
        self.v2TreeSpTb[2] = G_addSp(self.v2TreeLayer, treePos, "acQmngy_zls.png", {anchorCcp=anchor, childNum=1})
        self.v2TreeSpTb[3] = G_addSp(self.v2TreeLayer, treePos, "acQmngy_dls.png", {anchorCcp=anchor, childNum=1})
        for i = 1, 3 do
            local treeSp = self.v2TreeSpTb[i]
            if G_isNull(treeSp) == false then
                treeSp:setVisible(false)
                treeSp:setOpacity(0)
            end
        end
        self.v2TreeStage = nil
    end
    self:ensureV2TreeIdleEff()
    self:updateV2TreeIdleEff()
end

function acQmngyDialog:setV2TreeStage(stage)
    self:ensureV2TreeLayer()
    if self.v2TreeSpTb == nil then
        return
    end
    for i = 1, 3 do
        local treeSp = self.v2TreeSpTb[i]
        if G_isNull(treeSp) == false then
            treeSp:stopAllActions()
            treeSp:setVisible(i == stage)
            treeSp:setOpacity(i == stage and 255 or 0)
            treeSp:setScale(1)
        end
    end
    self.v2TreeStage = stage
    self:updateV2TreeIdleEff(stage)
end

function acQmngyDialog:playV2TreeRefreshGlow(callBack)
    self:ensureV2TreeLayer()
    if G_isNull(self.v2TreeLayer) == true then
        if callBack then
            callBack()
        end
        return
    end
    G_addOneEff(self.v2TreeLayer, self:getQmngyV2Pos(320, 260), 10, "acQmngy_v2_eff_lssxg", {delay=0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=5, isOne=true, callBack=callBack})
end

function acQmngyDialog:playV2TreeInitShow(callBack)
    self:setV2TreeStage(1)
    local xlsSp = self.v2TreeSpTb and self.v2TreeSpTb[1]
    if G_isNull(xlsSp) == true then
        if callBack then
            callBack()
        end
        return
    end
    xlsSp:setScale(0.1)
    self:playV2TreeRefreshGlow()
    local function showCallBack()
        if callBack then
            callBack()
        end
    end
    xlsSp:runAction(G_getActionSequence({CCScaleTo:create(0.5, 1), CCCallFunc:create(showCallBack)}))
end

function acQmngyDialog:playV2TreeGrowOne(callBack)
    if self.v2TreeStage == nil or self.v2TreeStage >= 3 then
        if callBack then
            callBack()
        end
        return
    end
    local fromStage = self.v2TreeStage
    local toStage = fromStage + 1
    local fromSp = self.v2TreeSpTb and self.v2TreeSpTb[fromStage]
    local toSp = self.v2TreeSpTb and self.v2TreeSpTb[toStage]
    if G_isNull(fromSp) == true or G_isNull(toSp) == true then
        self:setV2TreeStage(toStage)
        if callBack then
            callBack()
        end
        return
    end

    G_addOneEff(self.v2TreeLayer, self:getQmngyV2Pos(320, 240), 10, "acQmngy_v2_eff_lszdg", {scale = 2,delay=0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=6, isOne=true})

    fromSp:setVisible(true)
    fromSp:setOpacity(255)
    toSp:setVisible(true)
    toSp:setOpacity(0)
    toSp:setScale(1)

    local function fadeEnd()
        fromSp:setVisible(false)
        fromSp:setOpacity(0)
        toSp:setVisible(true)
        toSp:setOpacity(255)
        self.v2TreeStage = toStage
        self:updateV2TreeIdleEff(toStage)
        if callBack then
            callBack()
        end
    end
    fromSp:runAction(G_getActionSequence({CCDelayTime:create(0.5), CCFadeOut:create(0.5)}))
    toSp:runAction(G_getActionSequence({CCDelayTime:create(0.5), CCFadeIn:create(0.5), CCCallFunc:create(fadeEnd)}))
end

function acQmngyDialog:refreshV2TreeStage(playAnim, callBack)
    self:ensureV2TreeLayer()
    local leftHp, maxHp = acQmngyVoApi:getBossCurHp()
    local targetStage = self:getV2TreeStageByHp(leftHp, maxHp)
    if self.v2TreeStage == nil then
        self:setV2TreeStage(targetStage)
        if playAnim == true and targetStage == 1 and math.max(0, maxHp - leftHp) <= 0 then
            self:playV2TreeInitShow(callBack)
            return
        end
        if callBack then
            callBack()
        end
        return
    end

    if playAnim == true and targetStage > self.v2TreeStage then
        local function growNext()
            if targetStage > self.v2TreeStage then
                self:playV2TreeGrowOne(growNext)
            elseif callBack then
                callBack()
            end
        end
        growNext()
    else
        self:setV2TreeStage(targetStage)
        if callBack then
            callBack()
        end
    end
end

function acQmngyDialog:playV2TreeDieAndReset(callBack)
    self:ensureV2TreeLayer()
    local bigSp = self.v2TreeSpTb and self.v2TreeSpTb[3]
    self.v2TreeStage = 3
    self:updateV2TreeIdleEff(3)
    G_addOneEff(self.v2TreeLayer, self:getQmngyV2Pos(320, 245), 10, "acQmngy_v2_eff_lsxsg", {scale = 2,delay=0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=6, isOne=true})
    if G_isNull(bigSp) == false then
        bigSp:setVisible(true)
        bigSp:setOpacity(255)
        bigSp:runAction(G_getActionSequence({CCDelayTime:create(0.3), CCFadeOut:create(0.7)}))
    end
    local function resetCallBack()
        self:playV2TreeInitShow(callBack)
    end
    self.v2TreeLayer:runAction(G_getActionSequence({CCDelayTime:create(1), CCCallFunc:create(resetCallBack)}))
end

function acQmngyDialog:playV2TreeFinishDebugEff(callBack)
    self:ensureV2TreeLayer()
    if G_isNull(self.v2TreeLayer) == true then
        if callBack then
            callBack()
        end
        return
    end
    local bigSp = self.v2TreeSpTb and self.v2TreeSpTb[3]
    if G_isNull(bigSp) == true then
        if callBack then
            callBack()
        end
        return
    end
    bigSp:setVisible(true)
    bigSp:setOpacity(255)
    bigSp:setScale(1)
    self.v2TreeStage = 3
    self:updateV2TreeIdleEff(3)
    for i = 1, 2 do
        local treeSp = self.v2TreeSpTb and self.v2TreeSpTb[i]
        if G_isNull(treeSp) == false then
            treeSp:stopAllActions()
            treeSp:setVisible(false)
            treeSp:setOpacity(0)
        end
    end
    self:playV2TreeDieAndReset(callBack)
end

function acQmngyDialog:getV3EggCrackHp()
    local animHp = acQmngyVoApi:getAcCfg("animHp")
    if type(animHp) == "table" then
        return tonumber(animHp[1]) or 0
    end
    return tonumber(animHp) or 0
end

function acQmngyDialog:getV3EggStageByHp(leftHp, maxHp)
    local damage = math.max(0, maxHp - leftHp)
    if damage >= self:getV3EggCrackHp() then
        return 2
    end
    return 1
end

function acQmngyDialog:playV3EggIdle(sp, delayTime)
    if G_isNull(sp) == true then
        return
    end
    sp:stopAllActions()
    sp:setRotation(0)
    local dt = tonumber(delayTime) or 0
    local acTb = {}
    if dt > 0 then
        table.insert(acTb, CCDelayTime:create(dt))
    end
    table.insert(acTb, CCRotateTo:create(0.2, 3))
    table.insert(acTb, CCRotateTo:create(0.2, -2))
    table.insert(acTb, CCRotateTo:create(0.2, 1))
    table.insert(acTb, CCRotateTo:create(0.3, 0))
    table.insert(acTb, CCDelayTime:create(0.3))
    sp:runAction(G_getActionSequence(acTb))
end

function acQmngyDialog:updateV3EggIdle(stage, delayTime)
    if self.v3EggSpTb == nil then
        return
    end
    local egg1 = self.v3EggSpTb[1]
    local egg2 = self.v3EggSpTb[2]
    local egg3 = self.v3EggSpTb[3]
    if G_isNull(egg1) == false then
        egg1:stopAllActions()
        egg1:setRotation(0)
    end
    if G_isNull(egg2) == false then
        egg2:stopAllActions()
        egg2:setRotation(0)
    end
    if G_isNull(egg3) == false then
        egg3:stopAllActions()
        egg3:setRotation(0)
    end
end

function acQmngyDialog:ensureV3EggLayer()
    if self:isQmngyV3() == false then
        return
    end
    if G_isNull(self.v3EggLayer) == true then
        self.v3EggLayer = CCLayer:create()
        self.v3EggLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.v3EggLayer:setPosition(0, 0)
        self.bgLayer:addChild(self.v3EggLayer, 2)
    end
    if self.v3EggSpTb == nil then
        self.v3EggSpTb = {}
        local eggPos = self:getV3EggPos()
        local anchor = ccp(320/640, 300/640)
        self.v3EggSpTb[1] = G_addSp(self.v3EggLayer, eggPos, "acQmngy_v3_cd1.png", {anchorCcp=anchor, childNum=3})
        self.v3EggSpTb[2] = G_addSp(self.v3EggLayer, eggPos, "acQmngy_v3_cd2.png", {anchorCcp=anchor, childNum=2})
        self.v3EggSpTb[3] = G_addSp(self.v3EggLayer, eggPos, "acQmngy_v3_cd3.png", {anchorCcp=anchor, childNum=1})
        for i = 1, 3 do
            local eggSp = self.v3EggSpTb[i]
            if G_isNull(eggSp) == false then
                eggSp:setVisible(false)
                eggSp:setOpacity(0)
            end
        end
        self.v3EggStage = nil
    end
end

function acQmngyDialog:setV3EggStage(stage, needIdleDelay)
    self:ensureV3EggLayer()
    if self.v3EggSpTb == nil then
        return
    end
    local eggPos = self:getV3EggPos()
    for i = 1, 3 do
        local eggSp = self.v3EggSpTb[i]
        if G_isNull(eggSp) == false then
            eggSp:stopAllActions()
            eggSp:setRotation(0)
            eggSp:setPosition(eggPos)
            local isShow = (tonumber(stage) == 1 and i == 1) or (tonumber(stage) == 2 and i == 2)
            eggSp:setVisible(isShow)
            eggSp:setOpacity(isShow and 255 or 0)
        end
    end
    self.v3EggStage = tonumber(stage) or 1
    -- 版本3晃动只在刷新动画结束后播放一次，平时不自动触发
    if self.v3EggStage ~= 1 then
        self:updateV3EggIdle(self.v3EggStage, 0)
    end
end

function acQmngyDialog:playV3EggRefresh(callBack)
    self:ensureV3EggLayer()
    if self.v3EggSpTb == nil then
        if callBack then
            callBack()
        end
        return
    end
    if G_isNull(self.v3EggLayer) == false then
        self.v3EggLayer:stopAllActions()
    end
    local egg1 = self.v3EggSpTb[1]
    local egg2 = self.v3EggSpTb[2]
    local egg3 = self.v3EggSpTb[3]
    if G_isNull(egg1) == true then
        if callBack then
            callBack()
        end
        return
    end
    if G_isNull(egg2) == false then
        egg2:stopAllActions()
        egg2:setVisible(false)
        egg2:setOpacity(0)
    end
    if G_isNull(egg3) == false then
        egg3:stopAllActions()
        egg3:setVisible(false)
        egg3:setOpacity(0)
    end

    egg1:stopAllActions()
    egg1:setRotation(0)
    egg1:setVisible(true)
    egg1:setOpacity(0)
    -- v3刷新：彩蛋从上往下落到待机位置
    egg1:setPosition(self:getQmngyV3Pos(320, 250))

    local refreshPos = self:getV3EggPos()
    local moveTo = CCMoveTo:create(0.4, refreshPos)
    local fadeIn = CCFadeTo:create(0.4, 255)
    local function refreshEnd()
        self.v3EggStage = 1
        self:playV3EggIdle(egg1, 1)
        if callBack then
            callBack()
        end
    end
    egg1:runAction(G_getActionSequence({G_getActionSpawn({moveTo, fadeIn}), CCCallFunc:create(refreshEnd)}))
end

function acQmngyDialog:playV3EggCrack(callBack)
    self:ensureV3EggLayer()
    if self.v3EggSpTb == nil or G_isNull(self.v3EggLayer) == true then
        if callBack then
            callBack()
        end
        return
    end
    self.v3EggLayer:stopAllActions()
    local egg1 = self.v3EggSpTb[1]
    local egg2 = self.v3EggSpTb[2]
    local egg3 = self.v3EggSpTb[3]
    if G_isNull(egg1) == true or G_isNull(egg2) == true or G_isNull(egg3) == true then
        if callBack then
            callBack()
        end
        return
    end

    local eggPos = self:getV3EggPos()
    egg1:stopAllActions()
    egg2:stopAllActions()
    egg3:stopAllActions()
    egg1:setRotation(0)
    egg2:setRotation(0)
    egg3:setRotation(0)
    egg1:setPosition(eggPos)
    egg2:setPosition(eggPos)
    egg3:setPosition(eggPos)
    egg1:setVisible(true)
    egg1:setOpacity(255)
    egg2:setVisible(true)
    egg2:setOpacity(255)
    egg3:setVisible(false)
    egg3:setOpacity(0)

    G_addOneEff(self.v3EggLayer, self:getV3EggGlowPos(), 10, "acQmngy_v3_eff_sl1g", {delay=0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=6, isOne=true})

    egg1:runAction(G_getActionSequence({CCDelayTime:create(0.2), CCFadeOut:create(0.5), CCCallFunc:create(function()
        egg1:setVisible(false)
    end)}))

    local function crackEnd()
        egg1:setVisible(false)
        egg1:setOpacity(0)
        egg2:setVisible(true)
        egg2:setOpacity(255)
        egg3:setVisible(false)
        egg3:setOpacity(0)
        self.v3EggStage = 2
        self:updateV3EggIdle(2)
        if callBack then
            callBack()
        end
    end
    self.v3EggLayer:runAction(G_getActionSequence({CCDelayTime:create(0.7), CCCallFunc:create(crackEnd)}))
end

function acQmngyDialog:refreshV3EggStage(playAnim, callBack)
    self:ensureV3EggLayer()
    local leftHp, maxHp = acQmngyVoApi:getBossCurHp()
    local targetStage = self:getV3EggStageByHp(leftHp, maxHp)
    if self.v3EggStage == nil then
        self:setV3EggStage(targetStage)
        if callBack then
            callBack()
        end
        return
    end
    if playAnim == true and self.v3EggStage < targetStage then
        self:playV3EggCrack(callBack)
    else
        self:setV3EggStage(targetStage)
        if callBack then
            callBack()
        end
    end
end

function acQmngyDialog:playV3EggRewardRefresh(callBack)
    self:ensureV3EggLayer()
    if self.v3EggSpTb == nil or G_isNull(self.v3EggLayer) == true then
        if callBack then
            callBack()
        end
        return
    end
    self.v3EggLayer:stopAllActions()
    local egg2 = self.v3EggSpTb[2]
    local egg3 = self.v3EggSpTb[3]
    local eggPos = self:getV3EggPos()
    self:setV3EggStage(2)
    if G_isNull(egg3) == false then
        egg3:stopAllActions()
        egg3:setPosition(eggPos)
        egg3:setVisible(false)
        egg3:setOpacity(0)
    end
    if G_isNull(egg2) == false then
        egg2:stopAllActions()
        egg2:setPosition(eggPos)
        egg2:setVisible(true)
        egg2:setOpacity(255)
    end
    -- 进度满：先播放glow2和碎块2，再切换到egg3
    G_addOneEff(self.v3EggLayer, self:getV3EggGlowPos(), 15, "acQmngy_v3_eff_sl2g", {delay=0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=6, isOne=true})
    -- 碎块2在glow2开始后0.5秒播放，之后播彩蛋发奖，再刷新进入下一轮
    self.v3EggLayer:runAction(G_getActionSequence({CCDelayTime:create(0.5), CCCallFunc:create(function()
        if G_isNull(self.v3EggLayer) == true then
            if callBack then
                callBack()
            end
            return
        end
        local function refreshNextRound()
            self:playV3EggRefresh(callBack)
        end
        local function switchToEgg3()
            if G_isNull(egg2) == false then
                egg2:stopAllActions()
                egg2:setVisible(false)
                egg2:setOpacity(0)
            end
            if G_isNull(egg3) == false then
                egg3:stopAllActions()
                egg3:setPosition(eggPos)
                egg3:setVisible(true)
                egg3:setOpacity(255)
            end
        end
        local function playRewardEff()
            if G_isNull(self.v3EggLayer) == true then
                refreshNextRound()
                return
            end
            local rewardEff = G_addOneEff(self.v3EggLayer, self:getQmngyV3Pos(320, 250), 10, "acQmngy_v3_eff_cdfjg", {delay=0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=6, isOne=true, callBack=refreshNextRound})
            if G_isNull(rewardEff) == true then
                refreshNextRound()
            end
        end
        local function delaySwitchToEgg3()
            if G_isNull(self.v3EggLayer) == true then
                return
            end
            self.v3EggLayer:runAction(G_getActionSequence({CCDelayTime:create(0), CCCallFunc:create(switchToEgg3)}))
        end
        local skEff = G_addOneEff(self.v3EggLayer, self:getV3EggGlowPos(), 10, "acQmngy_v3_eff_sk", {startIdx=2, delay=0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=7, isOne=true, callBack=playRewardEff})
        if G_isNull(skEff) == true then
            delaySwitchToEgg3()
            self.v3EggLayer:runAction(G_getActionSequence({CCDelayTime:create(0.3), CCCallFunc:create(playRewardEff)}))
        else
            delaySwitchToEgg3()
        end
    end)}))
end

function acQmngyDialog:refreshV2BuffEffect(buffList)
    if G_isNull(self.v2BuffB5Eff) == false then
        self.v2BuffB5Eff:removeFromParentAndCleanup(true)
        self.v2BuffB5Eff = nil
    end
    if self:isQmngyV2() == false then
        return
    end
    local isFirstCheck = (self.v2SkipB5OnFirstRefresh == true)
    self.v2SkipB5OnFirstRefresh = false
    local hasB5 = (buffList and buffList.b5 and tonumber(buffList.b5) and tonumber(buffList.b5) > 0) and true or false
    if hasB5 ~= true then
        self.v2BuffB5LastActive = false
        return
    end
    -- 重进界面首次刷新：仅同步状态，不重播b5动画
    if isFirstCheck == true then
        self.v2BuffB5LastActive = true
        return
    end
    -- 仅在状态由无->有时播放一次，避免刷新UI时重复叠加
    if self.v2BuffB5LastActive == true then
        return
    end
    self.v2BuffB5LastActive = true
    local parent = self.v2TreeLayer or self.bgLayer
    local buffPos = self:getV2B5BuffPos()
    self.v2BuffB5Eff = G_addOneEff(parent, buffPos, 10, "acQmngy_bEff_b5_v2_", {startIdx=1, delay=0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=7, scale=0, isOne=true})
    if G_isNull(self.v2BuffB5Eff) == false then
        self.v2BuffB5Eff:setScale(0)
        self.v2BuffB5Eff:runAction(CCScaleTo:create(0.3, 1))
    end
end

function acQmngyDialog:refreshV3BuffEffect(buffList)
    if G_isNull(self.v3BuffB5Eff) == false then
        self.v3BuffB5Eff:removeFromParentAndCleanup(true)
        self.v3BuffB5Eff = nil
    end
    if G_isNull(self.v3BuffB5HammerSp) == false then
        self.v3BuffB5HammerSp:removeFromParentAndCleanup(true)
        self.v3BuffB5HammerSp = nil
    end
    if self:isQmngyV3() == false then
        return
    end
    local isFirstCheck = (self.v3SkipB5OnFirstRefresh == true)
    self.v3SkipB5OnFirstRefresh = false
    local hasB5 = (buffList and buffList.b5 and tonumber(buffList.b5) and tonumber(buffList.b5) > 0) and true or false
    if hasB5 ~= true then
        self.v3BuffB5LastActive = false
        return
    end
    -- 重进界面首次刷新：仅同步状态，不重播b5动画
    if isFirstCheck == true then
        self.v3BuffB5LastActive = true
        return
    end
    -- 仅在状态由无->有时播放一次，避免刷新UI时重复叠加
    if self.v3BuffB5LastActive == true then
        return
    end
    self.v3BuffB5LastActive = true
    local parent = self.v3EggLayer or self.bgLayer
    local buffPos = self:getV3B5BuffPos()
    self.v3BuffB5Eff = G_addOneEff(parent, buffPos, 10, "acQmngy_bEff_b5_v3_", {delay=0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=7, scale=0, isOne=true})
    if G_isNull(self.v3BuffB5Eff) == false then
        self.v3BuffB5Eff:setScale(0)
        self.v3BuffB5Eff:runAction(CCScaleTo:create(0.3, 1))
    end
    self.v3BuffB5HammerSp = self:playV3B5BuffHammer(parent, 0, 8, buffPos, 0.8)
end

function acQmngyDialog:getV3B5BuffPos()
    -- v3的b5特效整体下移一点
    return self:getQmngyV3Pos(320, 588)
end

function acQmngyDialog:playV3B5BuffHammer(parent, delayTime, childNum, posTb, autoRemoveDelay)
    if self:isQmngyV3() == false or G_isNull(parent) == true then
        return nil
    end
    local buffPos = posTb or self:getV3B5BuffPos()
    local hammerSp = G_addSp(parent, buffPos, "acQmngy_bEff_b5_buff.png", {anchorCcp=ccp(0.5, 0.5), childNum=childNum or 8, scale=0})
    if G_isNull(hammerSp) == false then
        hammerSp:setScale(0)
        local scaleTo = CCScaleTo:create(0.3, 1)
        local actionTb = {}
        if delayTime and delayTime > 0 then
            table.insert(actionTb, CCDelayTime:create(delayTime))
        end
        table.insert(actionTb, scaleTo)
        if autoRemoveDelay and autoRemoveDelay > 0 then
            table.insert(actionTb, CCDelayTime:create(autoRemoveDelay))
            table.insert(actionTb, CCCallFunc:create(function()
                if hammerSp then
                    hammerSp:removeFromParentAndCleanup(true)
                    hammerSp = nil
                end
            end))
        end
        if SizeOfTable(actionTb) > 0 then
            hammerSp:runAction(G_getActionSequence(actionTb))
        else
            hammerSp:runAction(scaleTo)
        end
    end
    return hammerSp
end

function acQmngyDialog:playV3RandomB5FlowDebugOnEnter()
    if QMNGY_V3_RANDOM_B5_FLOW_DEBUG_ON_ENTER ~= true or self:isQmngyV3() == false then
        return
    end
    if self.v3RandomB5FlowDebugPlayed == true then
        return
    end
    self.v3RandomB5FlowDebugPlayed = true

    local function startDebugFlow()
        if G_isNull(self.bgLayer) == true then
            return
        end
        if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
            self.wholeEffMaskBg:removeFromParentAndCleanup(true)
            self.wholeEffMaskBg = nil
        end
        local function bgTouchFunc()
            if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
                self.wholeEffMaskBg:stopAllActions()
                self.wholeEffMaskBg:removeFromParentAndCleanup(true)
                self.wholeEffMaskBg = nil
            end
        end
        self.wholeEffMaskBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=600, touchNum=12, opacity=0, layerNum=self.layerNum, callFun=bgTouchFunc})
        local effContainer = G_addScale9Sp(self.wholeEffMaskBg, ccp(G_getW(self.wholeEffMaskBg) * 0.5, G_getH(self.wholeEffMaskBg)), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_getW(self.wholeEffMaskBg), G_getH(self.wholeEffMaskBg)), {anchorCcp=ccp(0.5, 1), childNum=1})
        effContainer:setOpacity(0)
        local effSpeed = 1/30
        effContainer:runAction(G_getActionSequence({CCDelayTime:create(effSpeed * 5), CCFadeTo:create(effSpeed * 5, 255)}))
        self:openBoxEff3(effContainer, "b5", "ac_qmngy_itemIcon_b5.png", nil)
    end

    if G_isNull(self.bgLayer) == false then
        self.bgLayer:runAction(G_getActionSequence({CCDelayTime:create(0.2), CCCallFunc:create(startDebugFlow)}))
    end
end

function acQmngyDialog:initInfo()
    -- 活动时间
    local fontSize = G_getLS(20, 18)
    local timeStr = getlocal("activity_timeLabel") .. " " .. acQmngyVoApi:getTimeStr()
    local timeLb1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH-120), timeStr, fontSize, G_SW-130, {anchorCcp=ccp(0.5, 0.5), fColor = G_ColorWhite , lbType="center", lbTypeV="center", childNum=10})

    local paramTb = {nil,nil,nil,nil,nil,nil,{acQmngyVoApi:getAcCfg("rankLimit")}}
    local infoStrKeyTb = {}
    for i = 1, 7, 1 do
        infoStrKeyTb[i] = acQmngyVoApi:getVersionLocalKey("ac_qmngy_tab1_info"..i)
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-15, G_getPy(timeLb1)), 7, "ac_qmngy_tab1_info",{touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=10, labelCanScroll=true, strKeyTb=infoStrKeyTb})

end

function acQmngyDialog:initBtns()
    if self.btnBg and tolua.cast(self.btnBg, "LuaCCScale9Sprite") then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    local btnBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9,9,2,2), CCSizeMake(G_SW, 120), {anchorCcp=ccp(0, 0), childNum=4, opacity=0})
    self.btnBg = btnBg

    local btnY = G_is5x(80,80)
    local diceCfg = acQmngyVoApi:getAcCfg("acProp1")
    local diceInfo = FormatItem(diceCfg, nil, true)
    local dice1 = diceInfo[1]
    local ownNum1 = acQmngyVoApi:getAcItemNum(dice1.type, dice1.key)
    local dice2 = diceInfo[2]
    local ownNum2 = acQmngyVoApi:getAcItemNum(dice2.type, dice2.key)

    self.forceDiceFlag1 = acQmngyVoApi:getForceDiceFlag(1) == "1"
    self.forceDiceFlag2 = acQmngyVoApi:getForceDiceFlag(2) == "1"

    -- 普通骰子
    local function throwHandler(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local needNum = self.forceDiceFlag1 == true and acQmngyVoApi:getAcCfg("acP1Bet") or 1
        -- 道具数量不足
        if ownNum1 < needNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),acQmngyVoApi:getVersionLocal("ac_qmngy_no_en_tip",{dice1.name}),28)
            do return end
        end

        self:throwDiceFunc(tag)
    end

    -- 如意骰子
    local function throwHandler1(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local needNum = self.forceDiceFlag2 == true and acQmngyVoApi:getAcCfg("acP2Bet") or 1
        -- 道具数量不足
        if ownNum2 < needNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),acQmngyVoApi:getVersionLocal("ac_qmngy_no_en_tip",{dice2.name}),28)
            do return end
        end

        self:showSelectContent()
    end

    local scale = 1
    -- 普通投掷
    local btnThrow1 = G_addBtn(btnBg, self.layerNum, ccp(0, 0), acQmngyVoApi:getVersionLocal("ac_qmngy_lb_throw1"), "ac_qmngy_goldBtn1.png", "ac_qmngy_goldBtn2.png", throwHandler, { fsize = G_getLS(20,16), anchorCcp=ccp(0.5, 0.5), scale = scale,lbTag = 99, tag=1})
    btnThrow1:setPosition(G_getW(btnBg)/2 - 145, btnY)
    self.btnThrow1 = btnThrow1
    -- 精准投掷
    local btnThrow2 = G_addBtn(btnBg, self.layerNum, ccp(0,0), acQmngyVoApi:getVersionLocal("ac_qmngy_lb_throw2"), "ac_qmngy_goldBtn1.png", "ac_qmngy_goldBtn2.png", throwHandler1, {fsize = G_getLS(20,16), anchorCcp=ccp(0.5, 0.5), scale = scale,lbTag = 99, tag=2})
    btnThrow2:setPosition(G_getW(btnBg)/2 + 145, btnY)
    self.btnThrow2 = btnThrow2

    local lb1 = tolua.cast(btnThrow1:getChildByTag(99),"CCLabelTTF")
    local lb2 = tolua.cast(btnThrow2:getChildByTag(99),"CCLabelTTF")
    lb1:setColor(G_ColorBlack)
    lb2:setColor(G_ColorBlack)

    local costNodeY = btnY + 55
    local itemIconSize = 40

    -- 普通骰子数量展示
        
    -- 前往获取
    local function getWayShow(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local wayTb = acQmngyVoApi:getAcCfg("getAcP1")
        if tag == 200 then
            wayTb = acQmngyVoApi:getAcCfg("getAcP2")
        end
        local params = {closeCallBack = nil,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 570, height = 730, dataTb={acType="qmngy", wayTb=wayTb, noTouch=true}}
        G_acPropGetWaySD(params)
        -- acQmngyVoApi:showPropGetWaysSD(self.layerNum + 1, "fhjtb", wayTb)
    end
    local nodeW1 = 0
    local diceNode1 = CCNode:create()
    diceNode1:setAnchorPoint(ccp(0.5, 0.5))

    local diceSp1 = G_addItem(diceNode1, self.layerNum, ccp(nodeW1, 0), itemIconSize, dice1, {childNum=2, isNoBg = true,anchorCcp=ccp(0.5,0.5),touchNum=5,isShowNum=false})
    nodeW1 = nodeW1 + itemIconSize/2 + 50

    local needNum1 = self.forceDiceFlag1 == true and acQmngyVoApi:getAcCfg("acP1Bet") or dice1.num
    local costLb1 = G_addWrapLb(diceNode1, ccp(nodeW1, 0), getlocal("ac_redbagback_lb3", {ownNum1,needNum1}), 20,100, {childNum = 1,anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
    costLb1:setColor(ownNum1 >= needNum1 and G_ColorEquipGreen or G_ColorRed)
    nodeW1 = nodeW1 + G_getW(costLb1)/2 + 15

    local getBtn1 = G_addBtn(diceNode1, self.layerNum, ccp(nodeW1, 0), "", "newUI_plusBtn.png", "newUI_plusBtn.png", getWayShow, {childNum = 2,anchorCcp=ccp(0.5, 0.5), tag=100})

    diceNode1:setContentSize(CCSizeMake(131,1))
    diceNode1:setPosition(ccp(G_getW(btnThrow1)/2, G_getH(btnThrow2)+20))

    G_addSp(diceNode1, ccp(G_getW(diceNode1) * 0.5, G_getH(diceNode1) * 0.5), "acQmngy_diceNumBg.png", 
        {anchorCcp = ccp(0.5, 0.5), scaleX = 1, scaleY = 1} )
    btnThrow1:addChild(diceNode1)
    btnThrow1:setEnabled(ownNum1 > 0)

    -- 如意骰子数量展示
    local nodeW2 = 0
    local diceNode2 = CCNode:create()
    diceNode2:setAnchorPoint(ccp(0.5, 0.5))

    local diceSp2 = G_addItem(diceNode2, self.layerNum, ccp(nodeW2, 0), itemIconSize, dice2, {childNum=2, isNoBg = true,anchorCcp=ccp(0.5,0.5),touchNum=5,isShowNum=false})
    nodeW2 = nodeW2 + itemIconSize/2 + 50

    local needNum2 = self.forceDiceFlag2 == true and acQmngyVoApi:getAcCfg("acP2Bet") or dice2.num
    local costLb2 = G_addWrapLb(diceNode2, ccp(nodeW2, 0), getlocal("ac_redbagback_lb3", {ownNum2,needNum2}), 20, 100, {childNum = 1, anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
    costLb2:setColor(ownNum2 >= needNum2 and G_ColorEquipGreen or G_ColorRed)
    nodeW2 = nodeW2 + G_getW(costLb2)/2 + 15

    local getBtn2 = G_addBtn(diceNode2, self.layerNum, ccp(nodeW2, 0), "", "newUI_plusBtn.png", "newUI_plusBtn.png", getWayShow, {childNum = 2, anchorCcp=ccp(0.5, 0.5), tag=200})

    diceNode2:setContentSize(CCSizeMake(131,1))
    diceNode2:setPosition(ccp(G_getW(btnThrow2)/2, G_getH(btnThrow2)+20))
    btnThrow2:addChild(diceNode2)
    btnThrow2:setEnabled(ownNum2 > 0)

    G_addSp(diceNode2, ccp(G_getW(diceNode2) * 0.5, G_getH(diceNode2) * 0.5), "acQmngy_diceNumBg.png", 
        {anchorCcp = ccp(0.5, 0.5), scaleX = 1, scaleY = 1} )

    -- 普通投掷10倍奖励
    local checkSp1 = G_addSp(btnBg, ccp(G_getPx(btnThrow1)-G_getW(btnThrow1)/2+10,G_getPy(btnThrow1)-G_getH(btnThrow1)/2-20), "newUI_check_"..(self.forceDiceFlag1 and 2 or 1)..".png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=3})

    local function showTipsHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local tabStr = {acQmngyVoApi:getVersionLocal("ac_qmngy_diceForceTips1",{acQmngyVoApi:getAcCfg("acP1Bet")})}
		require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
		tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,acQmngyVoApi:getVersionLocal("ac_qmngy_diceForce"),tabStr)
    end

    local checkBgSp1 = G_addSp(btnBg, ccp(G_getPx(checkSp1)+G_getW(checkSp1)-5, G_getPy(checkSp1)), "acQmngy_fireNumBg.png", {layerNum=self.layerNum, callFun=showTipsHandler, touchNum=5, anchorCcp=ccp(0,0.5), childNum=1})

    G_addWrapLb(checkBgSp1, ccp(10, G_getH(checkBgSp1)/2), acQmngyVoApi:getVersionLocal("ac_qmngy_diceForce"), G_getLS(19,15), G_getW(checkBgSp1)-10, {anchorCcp=ccp(0, 0.5), lbType="left", lbTypeV="center"})

    G_addSp(btnBg, ccp(G_getPx(checkBgSp1)+G_getW(checkBgSp1)-5, G_getPy(checkBgSp1)), "ac_qmngy_infoFlag.png", {layerNum=self.layerNum, callFun=showTipsHandler, touchNum=5, anchorCcp=ccp(0,0.5), childNum=1})

    local function checkHandler()
        self.forceDiceFlag1 = not self.forceDiceFlag1
        local curStatus = self.forceDiceFlag1 == true and "1" or "0"
        acQmngyVoApi:setForceDiceFlag(1, curStatus)
        
        if G_isNull(checkSp1) == false then
            G_changeSprite(checkSp1, "newUI_check_"..(self.forceDiceFlag1 and 2 or 1)..".png")
        end

        if G_isNull(costLb1) == false then
            local needDiceNum = self.forceDiceFlag1 == true and acQmngyVoApi:getAcCfg("acP1Bet") or dice1.num
            costLb1:setString(getlocal("ac_redbagback_lb3", {ownNum1, needDiceNum}))
            costLb1:setColor(ownNum1 >= needDiceNum and G_ColorEquipGreen or G_ColorRed)
        end
    end

    local touchSp1 = G_addSp(checkSp1, getCenterPoint(checkSp1), "newUI_check_1.png", {layerNum=self.layerNum, callFun=checkHandler, touchNum=6, anchorCcp=ccp(0.5,0.5), childNum=2})
    touchSp1:setVisible(false)

    -- 精准投掷3倍奖励
    local checkSp2 = G_addSp(btnBg, ccp(G_getPx(btnThrow2)-G_getW(btnThrow2)/2+10,G_getPy(btnThrow2)-G_getH(btnThrow2)/2-20), "newUI_check_"..(self.forceDiceFlag2 and 2 or 1)..".png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=3})

    local function showTipsHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {acQmngyVoApi:getVersionLocal("ac_qmngy_diceForceTips2",{acQmngyVoApi:getAcCfg("acP2Bet")})}
		require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
		tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,acQmngyVoApi:getVersionLocal("ac_qmngy_diceForce"),tabStr)
    end

    local checkBgSp2 = G_addSp(btnBg, ccp(G_getPx(checkSp2)+G_getW(checkSp2)-5, G_getPy(checkSp2)), "acQmngy_fireNumBg.png", {layerNum=self.layerNum, callFun=showTipsHandler, touchNum=5, anchorCcp=ccp(0,0.5), childNum=1})

    G_addWrapLb(checkBgSp2, ccp(10, G_getH(checkBgSp2)/2), acQmngyVoApi:getVersionLocal("ac_qmngy_diceForce"), G_getLS(19,15), G_getW(checkBgSp2)-10, {anchorCcp=ccp(0, 0.5), lbType="left", lbTypeV="center"})

    G_addSp(btnBg, ccp(G_getPx(checkBgSp2)+G_getW(checkBgSp2)-5, G_getPy(checkBgSp2)), "ac_qmngy_infoFlag.png", {layerNum=self.layerNum, callFun=showTipsHandler, touchNum=5, anchorCcp=ccp(0,0.5), childNum=1})

    local function checkHandler()
        self.forceDiceFlag2 = not self.forceDiceFlag2
        local curStatus = self.forceDiceFlag2 == true and "1" or "0"
        acQmngyVoApi:setForceDiceFlag(2,curStatus)
        
        if G_isNull(checkSp2) == false then
            G_changeSprite(checkSp2, "newUI_check_"..(self.forceDiceFlag2 and 2 or 1)..".png")
        end

        if G_isNull(costLb2) == false then
            local needDiceNum = self.forceDiceFlag2 == true and acQmngyVoApi:getAcCfg("acP2Bet") or dice2.num
            costLb2:setString(getlocal("ac_redbagback_lb3", {ownNum2, needDiceNum}))
            costLb2:setColor(ownNum2 >= needDiceNum and G_ColorEquipGreen or G_ColorRed)
        end
    end

    local touchSp2 = G_addSp(checkSp2, getCenterPoint(checkSp2), "newUI_check_1.png", {layerNum=self.layerNum, callFun=checkHandler, touchNum=6, anchorCcp=ccp(0.5,0.5), childNum=2})
    touchSp2:setVisible(false)
end

function acQmngyDialog:initCellMap()

    if G_isNull(self.latticeMap) == false then
        self.latticeMap:removeFromParentAndCleanup(true)
        self.latticeMap = nil
    end

    self.latticeMap = G_addLayer(self.bgLayer,nil,{zorder=2})

    -- 奖励格子
    local cellListCfg = acQmngyVoApi:getAcCfg("cellList")
    for k, v in pairs(cellListCfg) do
        self:addRewardCell(k, v, self.posTb[k], self.latticeMap)
    end

    -- 兔子
    local curPos = self.posTb[self.stayPosIndex]
    self.rabbitSp = G_addSp(self.bgLayer, ccp(curPos.x, curPos.y  + 25), acQmngyVoApi:getVersionSprite("acQmngy_rabbit.png"), {anchorCcp=ccp(0.5, 0.5), childNum=200})
    self.rabbitSp:setFlipX(true)
end

function acQmngyDialog:addRewardCell(cellId, cellCfg, pos, parent)
    local cellData=acQmngyVoApi:getCellList(cellId)
    local cellBgStr
    local ver = self.verString
    local addVerStr = ver == "" and ver or "_v"..ver
    if cellId == 1 then -- 起点
        cellBgStr = "acQmngy_lattice3"..addVerStr..".png"
    elseif cellId%2 == 0 then
        cellBgStr = "acQmngy_lattice1"..addVerStr..".png"
    else
        cellBgStr = "acQmngy_lattice2"..addVerStr..".png"
    end
    local cellSp = G_addSp(parent, ccp(pos.x, pos.y), cellBgStr, {anchorCcp=ccp(0.5,0.5), childNum=self.posZorderTb[cellId]})

    if cellCfg.cType == 2 or cellCfg.cType == 3 or cellCfg.cType == 6 then -- 奖励格子
        local colorTb = {
            ccc3(255, 255, 255),
            ccc3(25, 255, 214),
            ccc3(101, 227, 254),
            ccc3(177, 105, 243),
            ccc3(243, 209, 92)
        }
        local cellLv = cellData and cellData or 1
        local colorIndex = math.min(SizeOfTable(colorTb), cellLv)
        -- 等级
        if cellCfg.cType ~= 6 then -- 6类型的奖励不能升级
            local lvLb = G_addLb(cellSp, ccp(G_getW(cellSp)/2, G_getH(cellSp) + 5), G_LV()..cellLv, 14, {anchorCcp=ccp(0.5, 1), fColor=colorTb[colorIndex], childNum=10})
            lvLb:setTag(1000)

            local lvBgSp = G_addSp(lvLb, getCenterPoint(lvLb), "acQmngy_fireNumBg.png", {anchorCcp=ccp(0.5,0.5), childNum=-1})
            lvBgSp:setScaleX((G_getW(lvLb)+5)/G_getW(lvBgSp))
            lvBgSp:setScaleY((G_getH(lvLb))/G_getH(lvBgSp))
        end

        -- 道具图标
        local rInfo = FormatItem(cellCfg.r)[1]
        local canGetNum = rInfo.num
        if cellLv > 0 and cellCfg.nums then
            canGetNum = cellCfg.nums[cellLv]
        end

        self:addItemIcon(cellSp, cellLv, cellCfg)

        -- 道具数量
        local numBg = G_addSp(cellSp, ccp(G_getW(cellSp)/2, 20), "acQmngy_numBg.png", {anchorCcp=ccp(0.5, 0), childNum=10})
        local numLb = G_addLb(cellSp, ccp(G_getPx(numBg),G_getPy(numBg)+G_getH(numBg)/2), "x"..FormatNumber(canGetNum), 18, {anchorCcp=ccp(0.5, 0.5), childNum=11})
        numLb:setTag(3000)
    elseif cellCfg.cType == 4 then -- 固定buff（前进点数值的buff或者debuff）
        local bid = cellCfg.bid
        local showInfo = {fhj={}}
        showInfo.fhj[bid]=1
        local showData = FormatItem(showInfo)[1]
        local iconSize = 60
        local itemIcon = G_getItemIcon(showData,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1,true)
        if itemIcon then
            itemIcon:setAnchorPoint(ccp(0.5, 0.5))
            itemIcon:setPosition(ccp(G_getW(cellSp)/2, G_getH(cellSp)/2 + 5 + self.awardAddPosy))
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
            itemIcon:setTag(1001)
            cellSp:addChild(itemIcon)
        end
    elseif cellCfg.cType == 5 then -- 随机buff
        local showInfo = {qmngy={{b999=1,index=1}}}
        local showData = FormatItem(showInfo, nil, true)[1]
        local iconSize = 60
        G_addItem(cellSp, self.layerNum, ccp(G_getW(cellSp)/2, G_getH(cellSp)/2 + 5 + self.awardAddPosy), iconSize, showData, {isNoBg = true,anchorCcp=ccp(0.5,0.5),touchNum=5,isShowNum=false,tag=1001})
    end

    self.rCellList[cellId] ={sp=cellSp, cellCfg=cellCfg}
end

function acQmngyDialog:refreshRCell(cellId)
    -- 更新格子点的等级、奖励等信息
    local cellInfo = self.rCellList[cellId]
    -- 等级
    if cellInfo then
        local cellLv = acQmngyVoApi:getCellList(cellId)
        local curLv = cellLv and cellLv or 1
        local cellSp = cellInfo.sp
        local cellCfg = cellInfo.cellCfg
        if cellSp then
            local lvLb = cellSp:getChildByTag(1000)
            if lvLb and tolua.cast(lvLb, "CCLabelTTF") then
                lvLb:setString(G_LV()..curLv)
            end

            local numLb = cellSp:getChildByTag(3000)
            if numLb and tolua.cast(numLb, "CCLabelTTF") then
                if curLv > 0 and cellCfg.nums then
                    local canGetNum = cellCfg.nums[curLv]
                    numLb:setString("x"..FormatNumber(canGetNum))

                    self:addItemIcon(cellSp, curLv, cellCfg)
                end
            end
        end
    end
end

function acQmngyDialog:addItemIcon(parent, cellLv, cellCfg)
    local rInfo = FormatItem(cellCfg.r)[1]
    local itemSp = parent:getChildByTag(1001)
    if itemSp then
        itemSp:removeFromParentAndCleanup(true)
        itemSp = nil
    end
    local canGetNum = rInfo.num
    if cellLv > 0 and cellCfg.nums then
        canGetNum = cellCfg.nums[cellLv]
    end
    rInfo.num = canGetNum
    local rIconSize = 40
    local rSp ,iconScale= G_getItemIcon(rInfo,rIconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    if rSp then
        local pCenterPos = getCenterPoint(parent)
        rSp:setAnchorPoint(ccp(0.5, 0.5))
        rSp:setPosition(ccp(pCenterPos.x,pCenterPos.y + self.awardAddPosy))
        rSp:setTouchPriority(-(self.layerNum-1)*20-2)
        rSp:setTag(1001)
        parent:addChild(rSp)
        if rInfo.key == "p5207" or  rInfo.key == "p5208" then
            if tolua.cast(rSp:getChildByTag(99), "CCSprite") then
                tolua.cast(rSp:getChildByTag(99), "CCSprite"):setScale(1)
            end
        end
    end
    if rSp and rInfo.type == "p" then
        G_showPropDetail2(rInfo.key,rSp,nil,nil,self.layerNum+1,88,0, -326, -(self.layerNum - 1) * 20 - 3)
    end
end

-- 隐藏
function acQmngyDialog:hideSelectContent()
    if self.selectTouchBg and tolua.cast(self.selectTouchBg, "LuaCCScale9Sprite") then
        self.selectTouchBg:setPositionX(999999)
    end
end

-- 显示
function acQmngyDialog:showSelectContent()
    if self.selectTouchBg and tolua.cast(self.selectTouchBg, "LuaCCScale9Sprite") then
        self.selectTouchBg:setPositionX(G_SW/2)
    end
end

-- 选择如意骰子点数的展示部分
function acQmngyDialog:initSelectContent()
    local function bgTouch()
        self:hideSelectContent()
    end
    local selectTouchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH/2), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=101, opacity=0, touchNum=10, layerNum=self.layerNum, callFun=bgTouch})
    self.selectTouchBg = selectTouchBg
    local ver = self.verString
    if self.verString == 3 then
        ver = 2
    end
    --"acQmngy_pointSelectBg"..ver..".png"
    local diceBg = G_addSp(selectTouchBg, ccp(G_getW(selectTouchBg), 200), "acQmngy_pointSelectBg.png", {anchorCcp=ccp(1, 0), childNum=1})
    -- 可供选择的骰子的点数图标
    local function diceTouch(object,name,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local selectNum=tag-2000
        self:throwDiceFunc(2, selectNum)
    end
    local beginX = 30
    local spW = 65
    local spInterval = 0
    local spY = G_getH(diceBg) - 5
    for i = 1, 6, 1 do
        local spX = beginX + spW/2 + (i-1)*(spW + spInterval)
        local sp = G_addSp(diceBg, ccp(spX, spY), "acQmngy_dice"..i..".png", {anchorCcp=ccp(0.5, 1), touchNum=11, layerNum=self.layerNum, callFun=diceTouch, tag=2000+i})
        sp:setScale(spW/G_getW(sp))
    end
    -- 一行描述
    local descLb1 = G_addWrapLb(diceBg, ccp(G_getW(diceBg)/2, 7), acQmngyVoApi:getVersionLocal("ac_qmngy_lb_selectDesc"), G_getLS(20, 17), G_getW(diceBg) - 30, {anchorCcp=ccp(0.5, 0), lbType="center"})

    self:hideSelectContent()
end

function acQmngyDialog:throwDiceFunc(tag, targetNum) -- 1 普通投掷 2 精准投掷
    if self.btnThrow1 then
        self.btnThrow1:setEnabled(false)
    end
    if self.btnThrow2 then
        self.btnThrow2:setEnabled(false)
    end
    local function reqcallBack(sData)
        -- 目标点数
        local diceNum -- 骰子点数
        local rDiceNum-- 实际行动点数
        local targetPos
        local rewardInfo
        if sData.data.qmngy.dice_v  then
            diceNum = sData.data.qmngy.dice_v 
        end

        if sData.data.t_dice_v then
            rDiceNum = sData.data.t_dice_v
        end

        if sData.data.qmngy.stay then
            targetPos = sData.data.qmngy.stay
        end

        if tag == 2 then
            self:hideSelectContent()
        end

        self:dicePlayEff(diceNum, rDiceNum, targetPos, sData)
    end
    local diceForceFlag = false
    if tag ==1 and self.forceDiceFlag1 == true then
        diceForceFlag = true
    elseif tag ==2 and self.forceDiceFlag2 == true then
        diceForceFlag = true
    end
    acQmngyVoApi:throwDice(tag, reqcallBack, targetNum, diceForceFlag)
end

-- 骰子转的动画 resultNum -- 扔出来的点数 rDiceNum -- 实际走的点数 targetPos -- 目标位置
function acQmngyDialog:dicePlayEff(resultNum, rDiceNum, targetPos, sData)
    local dicePic = "ac_xytz_dice5.png"
    if resultNum then
        dicePic = "ac_xytz_dice"..resultNum..".png"
    end

    local function diceEndFunction()
        if G_isNull(self.diceSp) == false then
            G_changeSprite(self.diceSp, dicePic)

            local seq = G_getActionSequence({CCDelayTime:create(1), CCFadeOut:create(0.1)})
            self.diceSp:runAction(seq)
        end

        -- 兔子跳
        self:jumpEff(rDiceNum, targetPos, sData)
    end

    if G_isNull(self.diceSp) == false then

        self.diceSp:setPosition(G_SW+50, G_SH-435)
        self.diceSp:setOpacity(255)
        self.diceSp:setScale(0.05)

        local acAction1 = G_getImageSequenceAnimate("ac_xytz_dicePlay_",1,10,0.1,false)
        local acAction2 = G_getImageSequenceAnimate("ac_xytz_dicePlay_",1,6,0.1,false)
        self.diceSp:runAction(G_getActionSequence({acAction1,acAction2,CCCallFunc:create(diceEndFunction)}))

        local startX=G_getPx(self.diceSp)
        local startY=G_getPy(self.diceSp)
        local control_x1=540
        local control_y1=G_SH-460
        local control_x2=350
        local control_y2=G_SH-545
        local endX = G_SW/2
        local endY = G_SH-568

        local bezier=ccBezierConfig()
        bezier.controlPoint_1=ccp(control_x1,control_y1)
        bezier.controlPoint_2=ccp(control_x2,control_y2)
        bezier.endPosition=ccp(endX,endY)
        local bezierEffect=CCEaseSineInOut:create(CCBezierTo:create(1 ,bezier))
        local acScale = CCScaleTo:create(1, 0.5)
        local acSpawn = CCSpawn:createWithTwoActions(bezierEffect, acScale)
        self.diceSp:runAction(acSpawn)
    end
end

-- 踩到格子上的光效
function acQmngyDialog:showCellEff(cellIndex, sData, rewardInfo)
    local cellCfg = acQmngyVoApi:getAcCfg("cellList")[cellIndex]
    -- 特殊的buff格子
    local cellSp = self.rCellList[cellIndex].sp
    if cellSp then
        local function effEnd()
            if cellCfg.cType ~= 4 and cellCfg.cType ~= 5 and rewardInfo then -- 直接给奖励的格子
                FormatItem2(rewardInfo, true, true)

                self:refreshBuffNode()
                do return end
            end

            -- 当前所在位置的光圈提醒
            -- local pos = self.posTb[cellIndex]
            -- self.selectSp:setPosition(ccp(pos.x, pos.y))
            -- self.selectSp:setOpacity(255)

            local function bgTouchFunc()
                if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
                    self.wholeEffMaskBg:stopAllActions()
                    self.wholeEffMaskBg:removeFromParentAndCleanup(true)
                    self.wholeEffMaskBg = nil
                end
            end

            self.wholeEffMaskBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=600, touchNum=12, opacity=0, layerNum=self.layerNum, callFun=bgTouchFunc})

            -- 半透明遮罩
            local effContainer = G_addScale9Sp(self.wholeEffMaskBg, ccp(G_getW(self.wholeEffMaskBg) * 0.5, G_getH(self.wholeEffMaskBg) ), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_getW(self.wholeEffMaskBg), G_getH(self.wholeEffMaskBg)), {anchorCcp=ccp(0.5, 1), childNum=1})
            effContainer:setOpacity(0)
            local effSpeed = 1/30

            local function removeEffMask() -- 背景渐出
                if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
                    self.wholeEffMaskBg:removeFromParentAndCleanup(true)
                    self.wholeEffMaskBg = nil
                end
            end
            
            -- 背景渐入
            local delay = CCDelayTime:create(effSpeed * 5)
            local fadeIn = CCFadeTo:create(effSpeed * 5, 255)
            local containerSeq = G_getActionSequence({delay, fadeIn})
            effContainer:runAction(containerSeq)

            -- 直接给骰子的
            local rewardGet = FormatItem(rewardInfo)[1]
            if rewardGet and rewardGet.type == "qmngy" and (rewardGet.key == "p1" or rewardGet.key == "p2") then
                -- 宝箱开启，展示骰子道具图标
                self:openBoxEff1(effContainer, rewardGet.pic, rewardInfo)
                do return end
            end

            -- 其他的
            if cellCfg.cType == 4 and cellCfg.bid then -- 固定类型的buff
                -- 直接展示buff特效
                self:openBoxEff2(effContainer, cellCfg.bid)
            elseif cellCfg.cType == 5 then -- 随机buff箱子
                -- 开箱子展示图标后播放buff特效
                local showBid = sData.data.buff_client
                if showBid and SizeOfTable(showBid) > 0 then
                    local buffIconStr = "ac_qmngy_itemIcon_"..showBid[1]..".png"
                    self:openBoxEff3(effContainer, showBid[1], buffIconStr, rewardInfo)
                end
            end

        end
        local cellEff = G_addOneEff(cellSp, ccp(G_getW(cellSp)/2-1, G_getH(cellSp)/2+5), 6, "ac_fhgtb_rabbitJump_",{startIdx=0,scale = 1,delay=0.1,isOne=true,callBack=effEnd})
        G_setBlendFunc(cellEff, GL_SRC_ALPHA, GL_ONE)
    end
end

-- 三种开箱效果
-- 1、开箱后只展示buff图标（随机获得骰子的效果）
function acQmngyDialog:openBoxEff1(parent, buffIconStr, rewardInfo)
    -- 宝箱背景
    local boxBgSp = G_addOneEff(parent, getCenterPoint(parent), 9, "ac_fhgtb_boxOpen1_",{startIdx= 0,scale = 1,delay=0.1,isOne=true,isRemove=false})
    G_setBlendFunc(boxBgSp, GL_SRC_ALPHA, GL_ONE)
    local function removeEffMask() -- 动画背景渐出
        if rewardInfo then
            FormatItem2(rewardInfo, nil, true)
        end

        if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
            self.wholeEffMaskBg:removeFromParentAndCleanup(true)
            self.wholeEffMaskBg = nil
        end

        self:refreshBuffNode()
    end
    -- 宝箱
    local animArr=CCArray:create()
    local frame
    for i=0, 17 do
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_fhgtb_boxOpen_"..i..".png")
        if frame then
           animArr:addObject(frame)
        end
    end
    local boxSp = CCSprite:createWithSpriteFrameName("ac_fhgtb_boxOpen_0.png")
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setPosition( G_getW(parent) * 0.5, G_getH(parent) * 0.5 -20 )
    parent:addChild(boxSp, 2)
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.1)
    boxSp:runAction(G_getActionSequence({CCAnimate:create(animation), CCDelayTime:create(0.2)}))

    -- buff图标
    if buffIconStr then -- 展示buff图标
        local buffIcon = G_addSp(parent, getCenterPoint(parent), buffIconStr, {anchorCcp=ccp(0.5,0.5), childNum=3})
        buffIcon:setScale(0.3)
        buffIcon:setOpacity(0)

        -- 图标出现
        local scaleTo1 = CCScaleTo:create(0.3, 1.2)
        local fadeTo1 = CCFadeTo:create(0.3, 255)
        local scaleTo2 = CCScaleTo:create(0.3, 1)
        local fadeTo2 = CCFadeTo:create(0.9, 0)
        local iconSpawn1 = G_getActionSpawn({scaleTo1, fadeTo1})
        local iconSpawn2 = G_getActionSpawn({scaleTo2, fadeTo2})
        buffIcon:runAction(G_getActionSequence({CCDelayTime:create(0.6), iconSpawn1, iconSpawn2, CCCallFunc:create(removeEffMask)}))
    end
end

-- 2、直接展示buff特效（固定buff，除了b2）
function acQmngyDialog:getBuffEffAniCfg(bid)
    local cfg = {
        prefix = "acQmngy_bEff_"..bid.."_",
        startIdx = 0,
        endIdx = 9,
    }
    if self:isQmngyV2() == true and bid == "b5" then
        cfg.prefix = "acQmngy_bEff_b5_v2_"
        cfg.startIdx = 1
        cfg.endIdx = 10
    elseif self:isQmngyV3() == true and bid == "b5" then
        cfg.prefix = "acQmngy_bEff_b5_v3_"
        cfg.startIdx = 1
        cfg.endIdx = 10
    end
    return cfg
end

function acQmngyDialog:openBoxEff2(parent, bid)
    -- 宝箱背景
    local boxBgSp = G_addOneEff(parent, getCenterPoint(parent), 9, "ac_fhgtb_boxOpen1_",{startIdx= 0,scale=1,delay=0.1,isOne=true,childNum=1})
    G_setBlendFunc(boxBgSp, GL_SRC_ALPHA, GL_ONE)

    -- buff效果
    local function removeEffMask() -- 动画背景渐出
        if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
            self.wholeEffMaskBg:removeFromParentAndCleanup(true)
            self.wholeEffMaskBg = nil
        end

        self:refreshBuffNode()
    end
    -- buff效果
    local buffEffSp
    local hammerSp
    local animArr=CCArray:create()
    local frame
    if bid == "b5" then
        if self:isQmngyV2() == true then
            -- 由开箱流程承接b5动效，避免refreshBuffNode再触发一轮
            self.v2BuffB5LastActive = true
        elseif self:isQmngyV3() == true then
            -- 由开箱流程承接b5动效，避免refreshBuffNode再触发一轮
            self.v3BuffB5LastActive = true
        end
    end
    local buffEffCfg = self:getBuffEffAniCfg(bid)
    for i=buffEffCfg.startIdx, buffEffCfg.endIdx do
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(buffEffCfg.prefix..i..".png")
        if frame then
           animArr:addObject(frame)
        end
    end
    buffEffSp = CCSprite:createWithSpriteFrameName(buffEffCfg.prefix..buffEffCfg.startIdx..".png")
    buffEffSp:setAnchorPoint(ccp(0.5,0.5))
    local buffPos = getCenterPoint(parent)
    if self:isQmngyV2() == true and bid == "b5" then
        buffPos = self:getV2B5BuffPos()
    elseif self:isQmngyV3() == true and bid == "b5" then
        buffPos = self:getV3B5BuffPos()
    end
    buffEffSp:setPosition(buffPos)
    parent:addChild(buffEffSp, 3)
    if bid == "b5" then
        hammerSp = self:playV3B5BuffHammer(parent, 0, 4, buffPos)
    end
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.1)
    local function removeBuffEff()
        if buffEffSp then
            buffEffSp:removeFromParentAndCleanup(true)
            buffEffSp = nil
        end
        if hammerSp then
            hammerSp:removeFromParentAndCleanup(true)
            hammerSp = nil
        end
    end
    buffEffSp:runAction(G_getActionSequence({CCAnimate:create(animation), CCDelayTime:create(0.2), CCCallFunc:create(removeBuffEff), CCCallFunc:create(removeEffMask)}))
end

-- 3、开箱子展示图标后播放buff特效（随机buff）
function acQmngyDialog:openBoxEff3(parent ,bid, buffIconStr, rewardInfo)
    local boxBgSp = G_addOneEff(parent, getCenterPoint(parent), 9, "ac_fhgtb_boxOpen1_",{startIdx= 0,scale = 1,delay=0.1,isOne=true,isRemove=false})
    G_setBlendFunc(boxBgSp, GL_SRC_ALPHA, GL_ONE)

    -- 宝箱
    local function removeEffMask() -- 动画背景渐出
        if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
            self.wholeEffMaskBg:removeFromParentAndCleanup(true)
            self.wholeEffMaskBg = nil
        end

        if bid and bid ~= "b2" then
            --飘字
            local tipStr = acQmngyVoApi:getVersionLocal("ac_qmngy_tip_" .. bid)
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                    tipStr, 28)  
        elseif bid and bid == "b2" then
            FormatItem2(rewardInfo, nil, true)
        end
      
        self:refreshBuffNode()
    end
    -- 宝箱
    local animArr=CCArray:create()
    local frame
    for i=0, 17 do
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_fhgtb_boxOpen_"..i..".png")
        if frame then
           animArr:addObject(frame)
        end
    end
    local boxSp = CCSprite:createWithSpriteFrameName("ac_fhgtb_boxOpen_0.png")
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setPosition( G_getW(parent) * 0.5, G_getH(parent) * 0.5 -20 )
    parent:addChild(boxSp, 2)
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.1)
    local function removeBox()
        if boxSp then
            boxSp:removeFromParentAndCleanup(true)
            boxSp = nil
        end
    end
    boxSp:runAction(G_getActionSequence({CCAnimate:create(animation), CCDelayTime:create(0.2), CCCallFunc:create(removeBox)}))

    -- buff效果
    if bid then
        local buffEffSp
        local hammerSp
        local animArr=CCArray:create()
        local frame
        if bid == "b5" then
            if self:isQmngyV2() == true then
                -- 由开箱流程承接b5动效，避免refreshBuffNode再触发一轮
                self.v2BuffB5LastActive = true
            elseif self:isQmngyV3() == true then
                -- 由开箱流程承接b5动效，避免refreshBuffNode再触发一轮
                self.v3BuffB5LastActive = true
            end
        end
        local buffEffCfg = self:getBuffEffAniCfg(bid)
        for i=buffEffCfg.startIdx, buffEffCfg.endIdx do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(buffEffCfg.prefix..i..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        buffEffSp = CCSprite:createWithSpriteFrameName(buffEffCfg.prefix..buffEffCfg.startIdx..".png")
        buffEffSp:setAnchorPoint(ccp(0.5,0.5))
        local buffPos = getCenterPoint(parent)
        if self:isQmngyV2() == true and bid == "b5" then
            buffPos = self:getV2B5BuffPos()
        elseif self:isQmngyV3() == true and bid == "b5" then
            buffPos = self:getV3B5BuffPos()
        end
        buffEffSp:setPosition(buffPos)
        parent:addChild(buffEffSp, 3)
        local buffStartDelay = 1.2
        if self:isQmngyV3() == true and bid == "b5" then
            -- b5_v3: 整体前移0.3秒，不等宝箱完全消失
            buffStartDelay = 0.9
        end
        if bid == "b5" then
            local hammerDelay = buffStartDelay
            if self:isQmngyV3() == true then
                -- b5_v3: 小金锤比buff特效晚0.25秒出现
                hammerDelay = buffStartDelay + 0.25
            end
            hammerSp = self:playV3B5BuffHammer(parent, hammerDelay, 4, buffPos)
        end
        local animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.1)
        buffEffSp:setVisible(false)
        local function showBuffEff()
            if buffEffSp then
                buffEffSp:setVisible(true)
            end
        end
        local function removeBuffEff()
            if buffEffSp then
                buffEffSp:removeFromParentAndCleanup(true)
                buffEffSp = nil
            end
            if hammerSp then
                hammerSp:removeFromParentAndCleanup(true)
                hammerSp = nil
            end
        end
        buffEffSp:runAction(G_getActionSequence({CCDelayTime:create(buffStartDelay), CCCallFunc:create(showBuffEff), CCAnimate:create(animation), CCDelayTime:create(0.2), CCCallFunc:create(removeBuffEff), CCCallFunc:create(removeEffMask)}))
    end
end

-- 兔子跳的动画
function acQmngyDialog:jumpEff(stepNum, targetPosIndex, sData)
    local function endEff()
        self:updateUI()
        self.stayPosIndex = targetPosIndex

        self:refreshRCell(self.stayPosIndex)

        local rewardInfo
        if sData.data.reward then
            rewardInfo = sData.data.reward
        end

        self:initBtns()

        self:showCellEff(targetPosIndex, sData, rewardInfo)
    end
    if self.seleceFlag == "1" then -- 跳过动画，直接到达目标点
        local curPos = self.posTb[targetPosIndex]
        self.rabbitSp:setPosition(ccp(curPos.x, curPos.y + 25))
        endEff()
    else
        -- self.selectSp:setOpacity(0)
        local curPos = self.stayPosIndex
        local cellCfg = self.rCellList[curPos].cellCfg
        if cellCfg.nextCid ~= targetPosIndex then
            local begin = self.posTb[curPos]
            local target = self.posTb[cellCfg.nextCid]
            self:rabbitJumpFunc(ccp(begin.x, begin.y + 25), ccp(target.x, target.y + 25), cellCfg.nextCid, targetPosIndex, sData)
        else
            local function moveEndFun()
                endEff()
            end
            local mvTo=CCMoveTo:create(0.1, ccp(self.posTb[targetPosIndex].x, self.posTb[targetPosIndex].y + 25))
            local mvTo1=CCMoveTo:create(0.5, self.posTb[targetPosIndex])
            local callFunc=CCCallFunc:create(moveEndFun)
            local seq=G_getActionSequence({mvTo, callFunc})
            self.rabbitSp:runAction(seq)
        end
    end
end

function acQmngyDialog:rabbitJumpFunc(beginPos, targetPos, nextCid, targetPosIndex, sData)
    local function moveEndFun()
        -- 刷新跳过的点的等级信息
        self:refreshRCell(nextCid)

        self.stayPosIndex = nextCid
        self:jumpEff(nil, targetPosIndex, sData)
    end
    local mvTo=CCMoveTo:create(0.1, ccp(targetPos.x, targetPos.y + 25))
    local mvTo1=CCMoveTo:create(0.5, targetPos)
    local callFunc=CCCallFunc:create(moveEndFun)
    local seq=G_getActionSequence({mvTo, mvTo1, callFunc})
    self.rabbitSp:runAction(seq)
end

-- 刷新boss信息
function acQmngyDialog:showBoss(cb, showAction)
    if self:isQmngyV2() == true then
        self:refreshV2TreeStage(showAction == true, cb)
        return
    elseif self:isQmngyV3() == true then
        self:refreshV3EggStage(showAction == true, cb)
        return
    end

    if acQmngyVoApi:isFirstOpenActivity() == true then
        showAction = true
    end

    local function showR()

        if G_isNull(self.bossSpR) == false then
            do return end
        end

        self.bossSpR = G_addSp(self.bgLayer, ccp(360, G_SH-385+G_is5x(0,25)), "acQmngy_bossR.png", {noTouch=true, anchorCcp=ccp(135/300,50/300), childNum=2, scale=1})

        local effSpR1 = G_addOneEff(self.bossSpR, ccp(168, G_getH(self.bossSpR)-133), 10, "acQmngy_eff_eyeFire", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, scale = 1, childNum=1, tag=11})

        local effSpR2 = G_addOneEff(self.bossSpR, ccp(100, G_getH(self.bossSpR)-128), 10, "acQmngy_eff_eyeFire", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, scale = 1, childNum=1, tag=12})
        effSpR2:setFlipX(true)
        
        if showAction == true then

            -- 烟雾R
            G_addOneEff(self.bgLayer, ccp(405, G_SH-250), 12, "acQmngy_eff_appear", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale = 1, childNum=3, isOne=true})

            self.bossSpR:setScale(0.01)

            local function showCb()
                if cb then
                    cb()
                end
            end
            local seq = G_getActionSequence({CCScaleTo:create(0.5, 1), CCDelayTime:create(0.5), CCCallFunc:create(showCb)})
            self.bossSpR:runAction(seq)
        else
            if cb then
                cb()
            end
        end
    end

    local function showL()

        if G_isNull(self.bossSpL) == false then
            do return end
        end

        self.bossSpL = G_addSp(self.bgLayer, ccp(235, G_SH-375+G_is5x(0,25)), "acQmngy_bossL.png", {noTouch=true, anchorCcp=ccp(190/300,85/300), childNum=1, scale=1})

        local effSpL1 = G_addOneEff(self.bossSpL, ccp(188, G_getH(self.bossSpL)-108), 10, "acQmngy_eff_eyeFire", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, scale = 0.9, childNum=1, tag=11})
        effSpL1:setRotation(-22)

        local effSpL2 = G_addOneEff(self.bossSpL, ccp(150, G_getH(self.bossSpL)-115), 10, "acQmngy_eff_eyeFire", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, scale = 0.9, childNum=1, tag=12})
        effSpL2:setFlipX(true)

        if showAction == true then
            -- 烟雾L
            G_addOneEff(self.bgLayer, ccp(210, G_SH-265), 12, "acQmngy_eff_appear", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale = 0.85, childNum=3, isOne=true})
        
            self.bossSpL:setScale(0.01)

            self.bossSpL:runAction(CCScaleTo:create(0.5, 1))
        end
    end

    if G_isNull(self.bossSpR) == false then

        local function actionCb2()
            local function actionCb()
                showR()
            end

            -- 南瓜消失R
            G_addOneEff(self.bgLayer, ccp(380, G_SH-280), 15, "acQmngy_eff_removeR", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale = 1, childNum=3, isOne=true, callBack=actionCb})

            self.bossSpR:removeFromParentAndCleanup(true)
            self.bossSpR = nil
        end

        local eyeEffSp1 = tolua.cast(self.bossSpR:getChildByTag(11), "CCSprite")
        if eyeEffSp1 then
            local seq = G_getActionSequence({CCFadeOut:create(0.5), CCDelayTime:create(0.2), CCCallFunc:create(actionCb2)})
            eyeEffSp1:runAction(seq)
        end

        local eyeEffSp2 = tolua.cast(self.bossSpR:getChildByTag(12), "CCSprite")
        if eyeEffSp2 then
            eyeEffSp2:runAction(CCFadeOut:create(0.5))
        end
    else
        showR()
    end

    if G_isNull(self.bossSpL) == false then
        
        local function actionCb2()
            local function actionCb()
                showL()
            end

            -- 南瓜消失R
            G_addOneEff(self.bgLayer, ccp(195, G_SH-300), 15, "acQmngy_eff_removeL", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale = 1, childNum=3, isOne=true, callBack=actionCb})

            self.bossSpL:removeFromParentAndCleanup(true)
            self.bossSpL = nil
        end

        local eyeEffSp1 = tolua.cast(self.bossSpL:getChildByTag(11), "CCSprite")
        if eyeEffSp1 then
            local seq = G_getActionSequence({CCFadeOut:create(0.5), CCDelayTime:create(0.2), CCCallFunc:create(actionCb2)})
            eyeEffSp1:runAction(seq)
        end

        local eyeEffSp2 = tolua.cast(self.bossSpL:getChildByTag(12), "CCSprite")
        if eyeEffSp2 then
            eyeEffSp2:runAction(CCFadeOut:create(0.5))
        end
    else
        showL()
    end
end

-- 刷新boss信息
function acQmngyDialog:refreshScheduleInfo(isDie)

    if G_isNull(self.hpScheduleLayer) == true then
        
        self.hpScheduleLayer = CCLayer:create()
        self.hpScheduleLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.hpScheduleLayer:setPosition(0, 0)
        self.bgLayer:addChild(self.hpScheduleLayer,3)

        -- 进度奖励领取按钮
        local function getNextScheduleReward()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function btnCallFunc()
                self:refreshDmgRwdBtnRedPoint()
            end
            acQmngyVoApi:showRewardDialog(self.layerNum+1,btnCallFunc)
        end
    
        local boxBtn1 = acQmngyVoApi:getVersionSprite("acQmngy_bossBox.png")
        local boxBtn2 = boxBtn1

        local boxBtn, boxMenu = G_addBtn(self.hpScheduleLayer, self.layerNum, ccp(0, 0), nil, boxBtn1,boxBtn2, getNextScheduleReward, {anchorCcp=ccp(0.5, 0.5), childNum=3})
        boxBtn:setAnchorPoint(ccp(0.5, 0.5))
        boxBtn:setPosition(128, G_SH-400+G_is5x(0,25))
        self.bossDmgRwdBtnItem = boxBtn

        self:refreshDmgRwdBtnRedPoint()

        local leftHp, maxHp = acQmngyVoApi:getBossCurHp()
        local showCurNum = leftHp
        local showPercent = maxHp > 0 and leftHp/maxHp * 100 or 0
        if self:isQmngyV2() == true then
            showCurNum = math.max(0, maxHp - leftHp)
            showPercent = maxHp > 0 and showCurNum/maxHp * 100 or 0
        end

        local proPos = ccp(G_SW * 0.5, G_getPy(boxBtn))
        -- 进度条
        self.bossLifeBar = AddProgramTimer(self.hpScheduleLayer, proPos, 9, nil, nil, "acQmngy_bossBar1.png", "acQmngy_bossBar2.png", 10)
        self.bossLifeBar:setPercentage(showPercent)

        self.bossLifeLb = G_addLb(self.hpScheduleLayer, ccp(G_getPx(self.bossLifeBar)-G_getW(self.bossLifeBar)/2+40, G_getPy(self.bossLifeBar)+G_getH(self.bossLifeBar)/2+2), getlocal("ac_redbagback_lb3", {showCurNum, maxHp}), 20, {anchorCcp=ccp(0,0), bold=true})
    else
        self:refreshDmgRwdBtnRedPoint()

        if G_isNull(self.bossLifeBar) == false then
            local leftHp, maxHp = acQmngyVoApi:getBossCurHp()
            if isDie == true then
                leftHp = 0
            end
            local showCurNum = leftHp
            local showPercent = maxHp > 0 and leftHp/maxHp * 100 or 0
            if self:isQmngyV2() == true then
                showCurNum = math.max(0, maxHp - leftHp)
                showPercent = maxHp > 0 and showCurNum/maxHp * 100 or 0
            end
            self.bossLifeBar:setPercentage(showPercent)

            if G_isNull(self.bossLifeLb) == false then
                self.bossLifeLb:setString(getlocal("ac_redbagback_lb3", {showCurNum, maxHp}))
            end
        end
    end
end

function acQmngyDialog:refreshDmgRwdBtnRedPoint()
    if G_isNull(self.bossDmgRwdBtnItem) == false then
        if acQmngyVoApi:checkBossDmgCanRwd() == true then
            G_addRedPointSp(self.bossDmgRwdBtnItem,ccp(G_getW(self.bossDmgRwdBtnItem)-7,G_getH(self.bossDmgRwdBtnItem)-30),1)
        else
            G_removeRedPointSp(self.bossDmgRwdBtnItem)
        end
    end
end

function acQmngyDialog:refreshAchiTaskBtnRedPoint()
    if G_isNull(self.taskBtnItem) == false then
        if acQmngyVoApi:checkHasAchiPanelR() == true then
            G_addRedPointSp(self.taskBtnItem, ccp(G_getW(self.taskBtnItem)-10, G_getH(self.taskBtnItem)-10), 1)
        else
            G_removeRedPointSp(self.taskBtnItem)
        end
    end
end

function acQmngyDialog:initCannon()
    
    if G_isNull(self.cannonLayer) == false then
        self.cannonLayer:removeFromParentAndCleanup(true)
        self.cannonLayer = nil
    end

    self.cannonLayer = CCLayer:create()
    self.cannonLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.cannonLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.cannonLayer,95)

    local cannonSpName = acQmngyVoApi:getVersionSprite("acQmngy_fire.png")
    local cannonPosX = G_SW / 2
    if self:isQmngyV2() == true then
        cannonPosX = cannonPosX - 20
    end
    local cannonSp = G_addSp(self.cannonLayer, ccp(cannonPosX, 615-G_is5x(20,155)), cannonSpName, {noTouch=true, anchorCcp=ccp(82/169,1), childNum=0, tag=101})
    if self:isQmngyV3() == true then
        cannonSp:setScale(0.9)
    end

    -- 是否强力开火
    local isForceFire = false
    local flagStr = acQmngyVoApi:getForceAttackFlag()
    if flagStr == "1" then
        isForceFire = true
    end

    local function clickFireHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acQmngyVoApi:checkIsDisplayStatus() == true then
            G_showTipsDialog(getlocal("lldj_gameEndTip"))
            do return end
        end

        local num = isForceFire == true and 10 or 1

        if acQmngyVoApi:getFireCostItemLeftNum() < num then
            local fireCostItem = FormatItem(acQmngyVoApi:getAcCfg("acProp2"), nil, true)[1]
            G_showTipsDialog(acQmngyVoApi:getVersionLocal("ac_qmngy_no_en_tip",{fireCostItem.name}))
            do return end
        end

        local function cb(rewardData)
            local fireReward = rewardData
            local function skipHandler()
                print("skipHandler 111")
            end
            self:startForbidTouch(skipHandler)
            local function showFireReward()
                if fireReward then
                    FormatItem2(fireReward, true, true)
                    fireReward = nil
                end
            end
            local function actionCb()
                self:refreshFireCostItemNum()
                self:refreshBuffNode()
                if self:isQmngyV2() == true then
                    if isForceFire == true and self:isV2ForceFireDebugEnabled() == true then
                        self:refreshScheduleInfo()
                        self:playV2TreeFinishDebugEff(function()
                            self:cancelForbidTouch()
                        end)
                    elseif acQmngyVoApi:checkAttackKillBoss() == true then
                        self:refreshScheduleInfo(true)
                        local function showCb()
                            self:refreshScheduleInfo()
                            self:refreshV2TreeStage(false)
                            self:cancelForbidTouch()
                        end
                        self:playV2TreeDieAndReset(showCb)
                    else
                        self:refreshScheduleInfo()
                        self:refreshV2TreeStage(true, function()
                            self:cancelForbidTouch()
                        end)
                    end
                elseif self:isQmngyV3() == true then
                    if acQmngyVoApi:checkAttackKillBoss() == true then
                        self:refreshScheduleInfo(true)
                        local function showCb()
                            self:refreshScheduleInfo()
                            local function showRewardAfterAnim()
                                showFireReward()
                                self:cancelForbidTouch()
                            end
                            if G_isNull(self.bgLayer) == false then
                                self.bgLayer:runAction(G_getActionSequence({CCDelayTime:create(0.05), CCCallFunc:create(showRewardAfterAnim)}))
                            else
                                showRewardAfterAnim()
                            end
                        end
                        self:playV3EggRewardRefresh(showCb)
                    else
                        self:refreshScheduleInfo()
                        self:refreshV3EggStage(true, function()
                            showFireReward()
                            self:cancelForbidTouch()
                        end)
                    end
                else
                    if acQmngyVoApi:checkAttackKillBoss() == true then
                        self:refreshScheduleInfo(true)
                        local function showCb()
                            self:refreshScheduleInfo()
                            self:cancelForbidTouch()
                        end
                        self:showBoss(showCb, true)
                    else
                        self:refreshScheduleInfo()
                        self:cancelForbidTouch()
                    end
                end
            end
            self:showCannonFire(actionCb, num==10 and 2 or 1)
        end
        acQmngyVoApi:requestFire(cb, num, self:isQmngyV3() == true)
    end

    local touchSp = G_addSp(cannonSp, getCenterPoint(cannonSp), cannonSpName, {layerNum=self.layerNum, touchNum=6, callFun=clickFireHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
    touchSp:setVisible(false)
    
    local forceFireGroupOffsetX, forceFireGroupOffsetY = 0, 0
    if self:isQmngyV2() == true then
        forceFireGroupOffsetX = 22
        forceFireGroupOffsetY = -15
    end
    local checkSp = G_addSp(self.cannonLayer, ccp(G_getPx(cannonSp)+G_getW(cannonSp)/2-15+forceFireGroupOffsetX, G_getPy(cannonSp)-G_getH(cannonSp)/2-15+forceFireGroupOffsetY), "newUI_check_"..(isForceFire and 2 or 1)..".png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=3})

    local function showTipsHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local tabStr = {acQmngyVoApi:getVersionLocal("ac_qmngy_forceFireDesc")}
		require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
		tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,acQmngyVoApi:getVersionLocal("ac_qmngy_forceFire"),tabStr)
    end

    local checkBgSp = G_addSp(self.cannonLayer, ccp(G_getPx(checkSp)+G_getW(checkSp)-5, G_getPy(checkSp)), "acQmngy_fireNumBg.png", {layerNum=self.layerNum, callFun=showTipsHandler, touchNum=5, anchorCcp=ccp(0,0.5), childNum=1})

    G_addWrapLb(checkBgSp, ccp(10, G_getH(checkBgSp)/2), acQmngyVoApi:getVersionLocal("ac_qmngy_forceFire"), G_getLS(19,15), G_getW(checkBgSp)-10, {anchorCcp=ccp(0, 0.5), lbType="left", lbTypeV="center"})

    G_addSp(self.cannonLayer, ccp(G_getPx(checkBgSp)+G_getW(checkBgSp)-5, G_getPy(checkBgSp)), "ac_qmngy_infoFlag.png", {layerNum=self.layerNum, callFun=showTipsHandler, touchNum=5, anchorCcp=ccp(0.5,0.5), childNum=1})

    local function checkHandler()
        isForceFire = not isForceFire
        local curStatus = isForceFire == true and "1" or "0"
        acQmngyVoApi:setForceAttackFlag(curStatus)
        
        if G_isNull(checkSp) == false then
            G_changeSprite(checkSp, "newUI_check_"..(isForceFire and 2 or 1)..".png")
        end
    end

    local touchSp2 = G_addSp(checkSp, getCenterPoint(checkSp), "newUI_check_1.png", {layerNum=self.layerNum, callFun=checkHandler, touchNum=6, anchorCcp=ccp(0.5,0.5), childNum=2})
    touchSp2:setVisible(false)

    local bulletOffsetX, bulletOffsetY = 0, 0
    if self:isQmngyV3() == true then --道具图标和道具数量整体位置
        bulletOffsetX = -40
        bulletOffsetY = 40
    end
    local bulletSp = G_addSp(self.cannonLayer, ccp(G_getPx(cannonSp)-G_getW(cannonSp)/2-35+bulletOffsetX, G_getPy(cannonSp)-G_getH(cannonSp)/2-15+bulletOffsetY), acQmngyVoApi:getVersionSprite("acQmngy_fireBullet.png"), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local bulletItem = FormatItem(acQmngyVoApi:getAcCfg("acProp2"), nil, true)[1]
    local bulletTouchSp = G_addItem(bulletSp, self.layerNum, getCenterPoint(bulletSp), 100, bulletItem, {isNoBg = true,anchorCcp=ccp(0.5,0.5),touchNum=5,isShowNum=false})
    bulletTouchSp:setVisible(false)

    local numBgSp = G_addSp(bulletSp, ccp(G_getW(bulletSp)/2, 5), "acQmngy_fireNumBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    
    self.fireCostItemNumLb = G_addWrapLb(numBgSp, ccp(G_getW(numBgSp)/2, G_getH(numBgSp)/2), "", 20, G_getW(numBgSp)-10, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center"})

    self:refreshFireCostItemNum()
end

-- 大炮开火 hitType：1=普通攻击 2=强力攻击
function acQmngyDialog:showCannonFire(cb, hitType)

    if G_isNull(self.cannonLayer) == true then
        do return end
    end

    local cannonSp = tolua.cast(self.cannonLayer:getChildByTag(101), "CCSprite")
    if G_isNull(cannonSp) == false then

        local py = G_getPy(cannonSp)
        cannonSp:runAction(G_getActionSequence({CCMoveTo:create(0.1, ccp(G_getPx(cannonSp), py-10)), CCMoveTo:create(0.3, ccp(G_getPx(cannonSp), py))}))

        local function actionCb()
            if cb then
                cb()
            end
        end
        if self:isQmngyV2() == true then
            local effCfg = {
                pos = self:getQmngyV2Pos(435, 220),
                maxNum = 13,
                picName = "acQmngy_v2_eff_jgyc",
            }
            if hitType == 2 then
                effCfg.pos = self:getQmngyV2Pos(250, 290)
                effCfg.maxNum = 15
                effCfg.picName = "acQmngy_v2_eff_jgdc"
            end
            local function showV2DamageNum()
                local normalDmg, buffDmg = acQmngyVoApi:getBossSubLife()
                local function playOneNum(pos, num)
                    if num and num > 0 then
                        local dmgLb = G_addBMLb(self.bgLayer, pos, string.format("+%d", num), "public/acQmngy/acQmngyFont.fnt", 32, {anchorCcp = Anchor.MiddleCenter, zorder = 302})
                        if G_isNull(dmgLb) == false then
                            dmgLb:setOpacity(0)
                            local removeFunc = CCCallFunc:create(function ()
                                if G_isNull(dmgLb) == false then
                                    dmgLb:removeFromParentAndCleanup(true)
                                    dmgLb = nil
                                end
                            end)
                            dmgLb:runAction(G_getActionSequence({CCDelayTime:create(0.4), CCFadeIn:create(0.01), CCMoveBy:create(1, ccp(0, 50)), removeFunc}))
                        end
                    end
                end
                playOneNum(self:getQmngyV2Pos(320, 310), normalDmg)
                playOneNum(self:getQmngyV2Pos(380, 270), buffDmg)
            end
            if G_isNull(self.cannonLayer) == false then
                self.cannonLayer:runAction(G_getActionSequence({CCDelayTime:create(0.01), CCCallFunc:create(showV2DamageNum)}))
            else
                showV2DamageNum()
            end
            G_addOneEff(self.cannonLayer, effCfg.pos, effCfg.maxNum, effCfg.picName, {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale = 1, childNum=5, isOne=true, callBack=actionCb})
            return
        elseif self:isQmngyV3() == true then
            local hitCfg = {
                pos = self:getQmngyV3Pos(395, 243),
                maxNum = 6,
                picName = "acQmngy_v3_eff_qyc",
                glowScale = 0.7,
                glowDelay = 0.4,
                triggerDelay = 0.25, -- glow开始后提前触发后续逻辑
            }
            if hitType == 2 then
                hitCfg.pos = self:getQmngyV3Pos(410, 213)
                hitCfg.maxNum = 8
                hitCfg.picName = "acQmngy_v3_eff_qdc"
                hitCfg.glowScale = 1
                hitCfg.glowDelay = 0.65
                hitCfg.triggerDelay = 0.3
            end
            local isFinish = false
            local function finishCb()
                if isFinish == true then
                    return
                end
                isFinish = true
                actionCb()
            end
            local function showV3DamageNum()
                local normalDmg, buffDmg = acQmngyVoApi:getBossSubLife()
                local normalPos = self:getQmngyV3Pos(320, 310)
                local buffPos = self:getQmngyV3Pos(380, 270)
                if normalDmg > 0 then
                    local dmgLb = G_addBMLb(self.bgLayer, normalPos, string.format("-%d", normalDmg), G_LhljBattleDmgFontSrc, 32, {anchorCcp = Anchor.MiddleCenter, zorder = 302})
                    dmgLb:setOpacity(0)
                    local removeFunc = CCCallFunc:create(function ()
                        if G_isNull(dmgLb) == false then
                            dmgLb:removeFromParentAndCleanup(true)
                            dmgLb = nil
                        end
                    end)
                    dmgLb:runAction(G_getActionSequence({CCDelayTime:create(0.4), CCFadeIn:create(0.01), CCMoveBy:create(1, ccp(0, 50)), removeFunc}))
                end
                if buffDmg > 0 then
                    local dmgLb = G_addBMLb(self.bgLayer, buffPos, string.format("-%d", buffDmg), G_LhljBattleDmgFontSrc, 32, {anchorCcp = Anchor.MiddleCenter, zorder = 302})
                    dmgLb:setOpacity(0)
                    local removeFunc = CCCallFunc:create(function ()
                        if G_isNull(dmgLb) == false then
                            dmgLb:removeFromParentAndCleanup(true)
                            dmgLb = nil
                        end
                    end)
                    dmgLb:runAction(G_getActionSequence({CCDelayTime:create(0.4), CCFadeIn:create(0.01), CCMoveBy:create(1, ccp(0, 50)), removeFunc}))
                end
            end
            local hitEffSp = G_addOneEff(self.cannonLayer, hitCfg.pos, hitCfg.maxNum, hitCfg.picName, {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale = 1, childNum=5, isOne=true})
            local function playHitGlow()
                local eggParent = self.v3EggLayer or self.bgLayer
                if G_isNull(eggParent) == false then
                    local glowEff = G_addOneEff(eggParent, self:getQmngyV3Pos(320, 300), 10, "acQmngy_v3_eff_qd", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale = hitCfg.glowScale, childNum=6, isOne=true})
                    if G_isNull(glowEff) == true then
                        finishCb()
                    elseif G_isNull(self.cannonLayer) == false then
                        self.cannonLayer:runAction(G_getActionSequence({CCDelayTime:create(hitCfg.triggerDelay or 0.25), CCCallFunc:create(finishCb)}))
                    else
                        finishCb()
                    end
                else
                    finishCb()
                end
            end
            if G_isNull(self.cannonLayer) == false then
                self.cannonLayer:runAction(G_getActionSequence({CCDelayTime:create(hitCfg.glowDelay), CCCallFunc:create(playHitGlow)}))
                self.cannonLayer:runAction(G_getActionSequence({CCDelayTime:create(0.01), CCCallFunc:create(showV3DamageNum)}))
                -- 兜底解锁，避免极端情况下动画回调丢失导致全屏不可点击
                self.cannonLayer:runAction(G_getActionSequence({CCDelayTime:create(2), CCCallFunc:create(finishCb)}))
            else
                showV3DamageNum()
                playHitGlow()
                finishCb()
            end
            return
        end
        local fireSp = G_addOneEff(self.cannonLayer, ccp(320, G_getPy(cannonSp)-5), 10, "acQmngy_eff_fire", {delay = 0.1, anchorCcp=ccp(0.5, 0.4), isblend=false, scale = 1, childNum=5, isOne=true, callBack=actionCb})
        
        G_addOneEff(self.bgLayer, ccp(320, G_getPy(fireSp)), 10, "acQmngy_eff_fireLine", {delay = 0.1, anchorCcp=ccp(0.5, 0), isblend=false, scale = 1, childNum=300, isOne=true})

        G_addOneEff(self.bgLayer, ccp(318, G_SH-300), hitType == 1 and 10 or 9, "acQmngy_eff_hit"..hitType.."_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale = 1, childNum=301, isOne=true, delayTime1=0.3, fadeInTime=0.01})

        if G_isNull(self.bossSpR) == false then
            local acRotate1 = CCRotateTo:create(0.1, 5)
            local acRotate2 = CCRotateTo:create(0.1, -2)
            local acRotate3 = CCRotateTo:create(0.2, 0)
            local seq = G_getActionSequence({CCDelayTime:create(0.3), acRotate1, acRotate2, acRotate3})
            self.bossSpR:runAction(seq)

            local normalDmg, buffDmg = acQmngyVoApi:getBossSubLife()
            if normalDmg > 0 then
                local dmgLb = G_addBMLb(self.bgLayer, ccp(G_getPx(self.bossSpR), G_getPy(self.bossSpR)+50), string.format("-%d", normalDmg), G_LhljBattleDmgFontSrc, 32, {anchorCcp = Anchor.MiddleCenter, zorder = 302})
                dmgLb:setOpacity(0)

                local dmgDelay = CCDelayTime:create(0.4)
                local dmgFadeIn = CCFadeIn:create(0.01)
                local dmgMove = CCMoveBy:create(1, ccp(0, 50))
                local removeFunc = CCCallFunc:create(function (...)
                    if G_isNull(dmgLb) == false then
                        dmgLb:removeFromParentAndCleanup(true)
                        dmgLb = nil
                    end
                end)
                dmgLb:runAction(G_getActionSequence({dmgDelay, dmgFadeIn, dmgMove, removeFunc}))
            end

            if buffDmg > 0 then
                local dmgLb = G_addBMLb(self.bgLayer, ccp(G_getPx(self.bossSpR)+60, G_getPy(self.bossSpR)+100), string.format("-%d", buffDmg), G_LhljBattleDmgFontSrc, 32, {anchorCcp = Anchor.MiddleCenter, zorder = 302})
                dmgLb:setOpacity(0)

                local dmgDelay = CCDelayTime:create(0.4)
                local dmgFadeIn = CCFadeIn:create(0.01)
                local dmgMove = CCMoveBy:create(1, ccp(0, 50))
                local removeFunc = CCCallFunc:create(function (...)
                    if G_isNull(dmgLb) == false then
                        dmgLb:removeFromParentAndCleanup(true)
                        dmgLb = nil
                    end
                end)
                dmgLb:runAction(G_getActionSequence({dmgDelay, dmgFadeIn, dmgMove, removeFunc}))
            end
        end
    end
end

function acQmngyDialog:refreshFireCostItemNum()
    if G_isNull(self.fireCostItemNumLb) == false then
        self.fireCostItemNumLb:setString(acQmngyVoApi:getFireCostItemLeftNum())
    end
end

function acQmngyDialog:updateUI()
    if self:checkCanRefresh() == true then
        self:refreshScheduleInfo()
        self:initBtns()
        self:refreshFireCostItemNum()
        self:refreshAchiTaskBtnRedPoint()
    end
end

function acQmngyDialog:initTableView()
    
end

function acQmngyDialog:tick()

    if self:checkCanRefresh() == false then
        do return end
    end

    

end
