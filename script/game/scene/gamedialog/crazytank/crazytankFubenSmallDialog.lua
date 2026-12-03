--副本列表
local crazytankFubenSmallDialog = class("crazytankFubenSmallDialog", smallDialog:new())

function crazytankFubenSmallDialog:ctor()
    crazytankVoApi:addShowedDialog(self)
end

function crazytankFubenSmallDialog:showFubenDialog(layerNum)
    crazytankFubenSmallDialog:create():initFubenDialog(layerNum)
end

function crazytankFubenSmallDialog:initFubenDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local sd_w, sd_h = 546, 765
    local namefont, numfont, fonth = G_getLS(20, 20), G_getLS(18, 18), 5
    local rewardIconSize, rewardIconSpace = 70, 8

    local closeDialog = function()
        self:close()
    end

    self.bgSize = CCSizeMake(sd_w, sd_h)

    local titleCfg = {getlocal("crazytank_fubenTitle")}
    self.bgLayer, self.titleLb, self.closeBtnItem = G_CreateCrazytank_SmallDialog1(self.bgSize, titleCfg, closeDialog, self.layerNum,{addBlackBg = true})

    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local tvBg = G_addScale9Sp2(self.bgLayer, ccp(self.bgSize.width * 0.5, self.bgSize.height - 63), "crazytank_newUIBg8.png", CCRect(24, 10, 1, 1), CCSizeMake(506, 670), {anchorCcp = ccp(0.5, 1), callFun = function (...)

    end, priority = -(self.layerNum - 1) * 20 - 4})

    self.cfg = crazytankVoApi:getCfg()
    self.vo = crazytankVoApi:getVo()

    local curFubenId, saodNum, saodTs = crazytankVoApi:getChallengeData()

    self.fubenList = {}
    for k, v in pairs(self.cfg.bossPve) do
        table.insert(self.fubenList, k)
    end
    table.sort(self.fubenList, function (a, b)
        local w1 = (a < (curFubenId - 1)) and (100 + a) or a
        local w2 = (b < (curFubenId - 1)) and (100 + b) or b
        if w1 < w2 then
            return true
        end
        return false
    end)

    local bossNum = #self.cfg.bossPve
    local tvHeight = G_getH(tvBg) - 24
    local tvWidth, cellHeight = G_getW(tvBg) - 24, 127
    local btnPos, btnScale, btnFontSize = ccp(tvWidth - 68, 45), 0.62, G_getLS(18, 16)

    self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), bossNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local fubenId = self.fubenList[idx + 1]
        local fubenInfo = self.cfg.bossPve[fubenId]

        local infoBg = G_addSp3(cell, ccp(tvWidth * 0.5, cellHeight), "crazytank_kuang8.png", {anchorCcp = ccp(0.5, 1)})
        local bossNameBg = G_addSp3(infoBg, ccp(0, G_getH(infoBg)), "crazytank_titlebg2.png", {anchorCcp = ccp(0, 1), zorder = 5})
        local bossNameLb = G_addLb(bossNameBg, ccp(10, G_getH(bossNameBg) * 0.5), getlocal("crazytank_bossname", {fubenId}), G_getLS(20, 18), {anchorCcp = Anchor.MiddleLeft})

        --推荐战力
        local recommendPowerLb = G_addLb(bossNameBg, ccp(G_getPx(bossNameLb) + G_getW(bossNameLb) + 5, G_getPy(bossNameLb) - G_getH(bossNameLb) * 0.5), string.format("(%s)", getlocal("crazytank_recommondpower", {FormatNumber(fubenInfo.zl)})), G_getLS(15, 15), {anchorCcp = Anchor.LowerLeft, fColor = G_ColorYellowPro2})

        local centerY = (G_getH(infoBg) - G_getH(bossNameBg)) * 0.5

        local clipperNode = CCClippingNode:create()

        local clipperSize = CCSizeMake(G_getW(infoBg), G_getH(infoBg) - 2)
        local stencil = CCDrawNode:getAPolygon(clipperSize, 1, 1)
        stencil:setPosition(0, 0)
        clipperNode:setStencil(stencil)

        clipperNode:setAnchorPoint(ccp(0.5, 1))
        clipperNode:setContentSize(clipperSize)
        clipperNode:setPosition(ccp(G_getW(infoBg) * 0.5, G_getH(infoBg) - 2))
        infoBg:addChild(clipperNode)

        G_addSp3(clipperNode, ccp(95, G_getH(clipperNode) * 0.5), string.format("cttank_icon_t%d.png", fubenInfo.view[1]), {anchorCcp = ccp(0.5, 0.5), scale = 1.2})

        local status = 2 -- -1：已击败，1：扫荡，0：挑战，2：未解锁
        if fubenId == (curFubenId - 1) then
            status = 1
        elseif fubenId < (curFubenId - 1) then
            status = -1
        elseif fubenId == curFubenId then
            status = 0
        end

        local rewardList = {}
        if status == 1 or status == -1 then
            local item
            for k, v in pairs(fubenInfo.repeatre) do
                item = getItemFromServer(k, v)
                do break end
            end
            rewardList = {item}
        else
            rewardList = crazytankVoApi:FormatItem(fubenInfo.re)
        end

        for k, v in pairs(rewardList) do
            local icon = G_getItemIcon2(v, rewardIconSize, true, self.layerNum)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(205 + (k - 1) * (rewardIconSize + rewardIconSpace), 48))
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            infoBg:addChild(icon)
        end

        if status == -1 then
            local winBg = G_addSp3(infoBg, ccp(tvWidth - 80, cellHeight * 0.5), "crazytank_fubenfailbg.png", {anchorCcp = Anchor.MiddleCenter})
            local winLb = G_addLb(winBg, ccp(G_getW(winBg) * 0.5, 38), getlocal("elite_challenge_raid_3"), 20, {anchorCcp = Anchor.MiddleCenter})
        elseif status == 0 then
            local challengeBtn, challengeMenu = G_createBotton(infoBg, btnPos, {getlocal("challenge"), btnFontSize, G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)

                crazytankVoApi:sockRequest("battle.challenge", {}, function (data)

                    --关闭引导
                    if crazyTankGuideMgr and crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 173 then
                        crazyTankGuideMgr:endNewGuid()
                    end

                    data.btype = 1

                    local battleScene = G_requireLua("game/scene/crazytank/CrazytankBattleScene")
                    battleScene:getInstance():init(data, self.layerNum + 1)

                    curFubenId, saodNum, saodTs = crazytankVoApi:getChallengeData()

                    if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
                        self.tv = tolua.cast(self.tv, "LuaCCTableView")
                        local recordPoint = self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                    end
                end)
            end, btnScale, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

            if fubenId == 1 then
                self.guideChallengeBtn = challengeBtn
            end
        elseif status == 1 then
            local raidBtn, raidMenu = G_createBotton(infoBg, btnPos, {getlocal("satellite_mopup"), btnFontSize, G_ColorBlack}, "crazytank_newBtn1.png", "crazytank_newBtn1_Down.png", "crazytank_newBtn1.png", function (...)

                local fubenInfo = crazytankVoApi:getCfg().bossPve[fubenId]
                local curFubenId, saodNum, saodTs = crazytankVoApi:getChallengeData()
                local maxSaodNum = #fubenInfo.repeatcost
                if saodNum >= maxSaodNum then
                    G_showTipsDialog(getlocal("crazytank_saodnotenough"))
                    do return end
                end

                crazytankFubenSmallDialog:showSaodangConfirmDialog(fubenId, self.layerNum + 1)

            end, btnScale, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))
        else
            local challengeBtn, challengeMenu = G_createBotton(infoBg, btnPos, {getlocal("challenge"), btnFontSize, G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)
            end, btnScale, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))
            challengeBtn:setEnabled(false)
            -- G_addSp3(infoBg, ccp(G_getPx(challengeMenu), G_getPy(challengeMenu)), "crazytank_fubenlock.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.6})
        end

    end)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tv:setPosition(ccp((self.bgSize.width - tvWidth) * 0.5, G_getPy(tvBg) - G_getH(tvBg) + 12))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    -- if crazyTankGuideMgr and crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 171 then
    --     if self.guideChallengeBtn then
    --         crazyTankGuideMgr:setGuideStepField(172, nil, false) --说句话
    --         crazyTankGuideMgr:setGuideStepField(173, self.guideChallengeBtn, false) --点攻击按钮
    --         crazyTankGuideMgr:toNextStep()
    --     else
    --         crazyTankGuideMgr:endNewGuid()
    --     end
    -- end
end

--副本扫荡确认
function crazytankFubenSmallDialog:showSaodangConfirmDialog(fubenId, layerNum)
    crazytankFubenSmallDialog:create():initSaodangConfirmDialog(fubenId, layerNum)
end

function crazytankFubenSmallDialog:initSaodangConfirmDialog(fubenId, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "fubensaodang_confirm"
    self.fubenId = fubenId

    local sd_w, sd_h = 500, 420

    self.vo = crazytankVoApi:getVo()
    local fubenInfo = crazytankVoApi:getCfg().bossPve[fubenId]
    local curFubenId, saodNum, saodTs = crazytankVoApi:getChallengeData()
    local maxSaodNum = #fubenInfo.repeatcost
    local ownNum = crazytankVoApi:getB1()
    local costNum = fubenInfo.repeatcost[saodNum + 1] or fubenInfo.repeatcost[maxSaodNum]

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_CreateCrazytank_SmallDialog2(CCSizeMake(sd_w, sd_h), function (...)

        self:close()

    end, self.layerNum,{addBlackBg = true})
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local titleBg = G_addSp3(self.bgLayer, ccp(sd_w * 0.5, sd_h - 45), "crazytank_titlebg3.png", {anchorCcp = Anchor.MiddleCenter})
    local titleLb = G_addWrapLb2(titleBg, ccp(G_getW(titleBg) * 0.5, G_getH(titleBg) - 20), getlocal("crazytank_bosssaodang_reward"), G_getLS(22, 18), 150, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    local rewardPanelBg = G_addScale9Sp2(self.bgLayer, ccp(20, sd_h - 85), "crazytank_newUIBg5.png", CCRect(40, 40, 2, 2), CCSizeMake(sd_w - 40, 160), {anchorCcp = ccp(0, 1)})

    local rewardTipLb = G_addWrapLb2(rewardPanelBg, ccp(G_getW(rewardPanelBg) * 0.5, G_getH(rewardPanelBg) - 20), getlocal("crazytank_bosssaodang_rget"), G_getLS(20, 18), G_getW(rewardPanelBg) - 20, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    G_setP(rewardTipLb, ccp(G_getW(rewardPanelBg) * 0.5, G_getH(rewardPanelBg) - G_getH(rewardTipLb) * 0.5 - 10))

    local saodangLeftNumLb = G_addWrapLb2(self.bgLayer, ccp(sd_w * 0.5, 145), getlocal("crazytank_bosssaodang_daysy", {maxSaodNum - saodNum}), G_getLS(20, 18), G_getW(rewardPanelBg) - 20, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    self.saodangLeftNumLb = saodangLeftNumLb

    local item
    for k, v in pairs(fubenInfo.repeatre) do
        item = getItemFromServer(k, v)
        do break end
    end
    local rewardList = {item}

    local iconw, spacew = 75, 20
    local sx = G_getCenterSx(G_getW(rewardPanelBg), iconw, #rewardList, spacew)
    for k, v in pairs(rewardList) do
        local icon = G_getItemIcon2(v, iconw, true, self.layerNum + 1)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(ccp(sx + (k - 1) * (iconw + spacew), G_getH(rewardPanelBg) * 0.5))
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        rewardPanelBg:addChild(icon)
    end

    local resetTipLb = G_addWrapLb2(rewardPanelBg, ccp(0, 0), getlocal("crazytank_bosssaodang_cz"), G_getLS(20, 18), G_getW(rewardPanelBg) - 20, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    G_setP(resetTipLb, ccp(G_getW(rewardPanelBg) * 0.5, G_getH(resetTipLb) * 0.5 + 10))

    --扫荡
    local confirmBtn, confirmMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 50), {getlocal("satellite_mopup"), G_getLS(22, 20), G_ColorBlack}, "crazytank_newBtn1.png", "crazytank_newBtn1_Down.png", "crazytank_newBtn1.png", function (...)

        self.vo = crazytankVoApi:getVo()
        local curFubenId, saodNum, saodTs = crazytankVoApi:getChallengeData()
        local ownNum = crazytankVoApi:getB1()
        local costNum = fubenInfo.repeatcost[saodNum + 1] or fubenInfo.repeatcost[maxSaodNum]
        if costNum > ownNum then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("commonPropName_crazytank_p1")}))
            do return end
        end

        crazytankVoApi:sockRequest("battle.raid", {num = saodNum + 1}, function (data)
            if data.reward and next(data.reward) then
                local rewardList = crazytankVoApi:FormatItem(data.reward)
                G_takeReward(rewardList, data, true)
            end
            self:refreshSaodangConfirmView()
            -- playerVoApi:setB1(crazytankVoApi:getB1() - costNum)
            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
        end)

    end, 0.8, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))

    self.confirmBtnTextLb = tolua.cast(confirmBtn:getChildByTag(101), "CCLabelTTF")
    self.confirmBtn = confirmBtn

    self.costPanel = G_addNode(self.bgLayer, ccp(sd_w * 0.5, G_getPy(confirmMenu) + 45), {anchorCcp = Anchor.MiddleCenter})

    local costSp = CCSprite:createWithSpriteFrameName("commonPropIcon_crazytank_p1.png")
    costSp:setAnchorPoint(ccp(0, 0.5))
    costSp:setScale(40 / G_getW(costSp))
    self.costPanel:addChild(costSp)

    local costLb = G_addLb(self.costPanel, ccp(0, 0), tostring(costNum), 22, {anchorCcp = Anchor.MiddleLeft})

    local sw = G_getW(costSp, true) + G_getW(costLb)
    G_setP(costSp, ccp(-sw * 0.5, 0))
    G_setP(costLb, ccp(G_getPx(costSp) + G_getW(costSp, true), 0))

    if costNum > ownNum then
        costLb:setColor(G_ColorRed)
    end
    if costNum == 0 then
        self.confirmBtnTextLb:setString(getlocal("daily_lotto_tip_2"))
        self.costPanel:setVisible(false)
    end

    if saodNum >= maxSaodNum then
        confirmBtn:setEnabled(false)
    end

    self.costSp, self.costLb = costSp, costLb

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankFubenSmallDialog:refreshSaodangConfirmView()
    self.vo = crazytankVoApi:getVo()
    local fubenInfo = crazytankVoApi:getCfg().bossPve[self.fubenId]
    local curFubenId, saodNum, saodTs = crazytankVoApi:getChallengeData()
    local maxSaodNum = #fubenInfo.repeatcost
    local ownNum = crazytankVoApi:getB1()
    local costNum = fubenInfo.repeatcost[saodNum + 1] or fubenInfo.repeatcost[maxSaodNum]

    if costNum > ownNum then
        self.costLb:setColor(G_ColorRed)
    else
        self.costLb:setColor(G_ColorWhite)
    end
    if costNum == 0 then
        self.confirmBtnTextLb:setString(getlocal("daily_lotto_tip_2"))
        self.costPanel:setVisible(false)
    else
        self.confirmBtnTextLb:setString(getlocal("satellite_mopup"))
        self.costPanel:setVisible(true)
        self.costLb:setString(tostring(costNum))
        local sw = G_getW(self.costSp, true) + G_getW(self.costLb)
        G_setPx(self.costSp, -sw * 0.5)
        G_setPx(self.costLb, G_getPx(self.costSp) + G_getW(self.costSp, true))
    end

    if saodNum >= maxSaodNum then
        self.confirmBtn:setEnabled(false)
    end

    self.saodangLeftNumLb:setString(getlocal("crazytank_bosssaodang_daysy", {maxSaodNum - saodNum}))
end

function crazytankFubenSmallDialog:dispose()
    crazytankVoApi:removeShowedDialog(self)
end

return crazytankFubenSmallDialog
