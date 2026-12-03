--飞艇相关
local crazytankAirshipSmallDialog = class("crazytankAirshipSmallDialog", smallDialog:new())

function crazytankAirshipSmallDialog:ctor()
    crazytankVoApi:addShowedDialog(self)
end

--属性总览
function crazytankAirshipSmallDialog:showAirshipAtrributesDialog(layerNum, isPreview, previewVo)
    crazytankAirshipSmallDialog:create():initAirshipAtrributesDialog(layerNum, isPreview, previewVo)
end

function crazytankAirshipSmallDialog:initAirshipAtrributesDialog(layerNum, isPreview, previewVo)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "airship_attributes"

    local sd_w, sd_h = 300, 570
    if isPreview then
        sd_h = sd_h - 45 - 50
    end
    local add_h = 0
    if not G_isIOS() then
        add_h = 40
    end
    sd_h = sd_h + add_h

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_CreateCrazytank_SmallDialog2(CCSizeMake(sd_w, sd_h), handler(self, self.close), self.layerNum ,{addBlackBg = true})

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local px, fs = 20, G_getLS(22, 16)

    local airshipId = crazytankVoApi:getEquipAirshipId(previewVo)
    local airshipBgPic = "crazytank_kuang7.png"
    if airshipId > 1 then
        airshipBgPic = "crazytank_kuang10.png"
    end

    local nameLb = G_addWrapLb2(self.bgLayer, ccp(px, sd_h - 30), getlocal(string.format("crazytank_airship_name%d", airshipId)), G_getLS(22, 18), 200, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    local airshipBg = G_addSp3(self.bgLayer, ccp(px, G_getPy(nameLb) - G_getH(nameLb) * 0.5 - 5), airshipBgPic, {anchorCcp = Anchor.UpperLeft})

    -- local airshipSp = G_addSp3(airshipBg, getCenterPoint(airshipBg), string.format("crazytank_airship%d.png", airshipId), {anchorCcp = Anchor.MiddleCenter})
    local airshipSp = crazytankVoApi:createAirShipEffect(airshipId,true)
    airshipSp:setPosition(getCenterPoint(airshipBg))
    airshipBg:addChild(airshipSp)

    local attributesPanelPosY = G_getPy(airshipBg) - G_getH(airshipBg) - 15
    if not isPreview then
        local changeBg = G_addScale9Sp2(self.bgLayer, ccp(px, G_getPy(airshipBg) - G_getH(airshipBg) - 10), "crazytank_newUIBg1.png", CCRect(4, 4, 1, 1), CCSizeMake(sd_w - 2 * px, 45), { opacity = 150,  anchorCcp = Anchor.UpperLeft,clickWait = true, callFun = function ( ... )

            self:close()
            crazytankAirshipSmallDialog:showAirshipChangeDialog(self.layerNum + 1)
            
        end, priority = -(self.layerNum - 1) * 20 - 4})

        local changeLb = G_addWrapLb2(changeBg, ccp(15, G_getH(changeBg) * 0.5), getlocal("crazytank_airshipchange"), fs, 150, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

        --更换
        local changeBtn, changeMenu = G_createBotton(changeBg, ccp(G_getW(changeBg) - 45, G_getH(changeBg) * 0.5), {}, "acDbsc_change.png", "acDbsc_change.png", "acDbsc_change.png", function (...)


        end, 1.4, -(self.layerNum - 1) * 20 - 1, nil, nil, ccp(0.5, 0.5))

        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 191 then
            crazyTankGuideMgr:setGuideStepField(192, changeBtn)
            crazyTankGuideMgr:toNextStep()
        end

        attributesPanelPosY = G_getPy(changeBg) - G_getH(changeBg) - 10
    end
   
    local attributesBg = G_addScale9Sp2(self.bgLayer, ccp(px, attributesPanelPosY), "crazytank_newUIBg1.png", CCRect(4, 4, 1, 1), CCSizeMake(sd_w - 2 * px, 295 + add_h), {opacity = 150, anchorCcp = Anchor.UpperLeft})

    local cfg = crazytankVoApi:getCfg()

    local attributesKeyTb = {"hp", "atk", "def", "abs", "aca", "ada", "adg", "acr", "avt"}

    local attributes = crazytankVoApi:getAirshipAttributes(airshipId, nil, nil, previewVo)

    local px, py = 15, G_getH(attributesBg) - 10
    for k, v in pairs(attributesKeyTb) do
        local attributeLb = G_addWrapLb2(attributesBg, ccp(0, 0), getlocal(string.format("crazytank_property_%s", v), {""}), fs, 185, {anchorCcp = Anchor.UpperLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop})
        local valueLb = G_addLb(attributesBg, ccp(0, 0), crazytankVoApi:formatAttributeValue(v, attributes[v]), fs, {anchorCcp = Anchor.UpperRight})
        G_setP(attributeLb, ccp(px, py))
        G_setP(valueLb, ccp(G_getW(attributesBg) - px, G_getPy(attributeLb)))

        py = py - G_getH(attributeLb) - 5
    end

    if not isPreview then
        local redPointTb = crazytankVoApi:isAirShipRedPointTip(true)
        -- --赋能
        -- local powerBtn, powerMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5 - 75, 45), {getlocal("crazytank_airshippower"), G_getLS(16, 16), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

        --     self:close()
        --     crazytankAirshipSmallDialog:showAirshipPowerDialog(self.layerNum + 1)

        -- end, 0.65, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

        --升级
        local upgradeBtn, upgradeMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 45), {getlocal("upgradeBuild"), G_getLS(16, 16), G_ColorBlack}, "crazytank_newBtn1.png", "crazytank_newBtn1.png", "crazytank_newBtn1.png", function (...)

            self:close()
            crazytankAirshipSmallDialog:showAirshipUpgradeDialog(self.layerNum + 1)

        end, 0.65, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 187 then
            crazyTankGuideMgr:setGuideStepField(188, upgradeBtn)
            crazyTankGuideMgr:toNextStep()
        else

            -- if redPointTb[1] then
            --     G_addSp3(powerBtn, ccp(G_getW(powerBtn)-8, G_getH(powerBtn)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
            -- end
            if redPointTb[1] then
                G_addSp3(upgradeBtn, ccp(G_getW(upgradeBtn)-8, G_getH(upgradeBtn)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
            end
        end
    end

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

--提升
function crazytankAirshipSmallDialog:showAirshipUpgradeDialog(layerNum)
    crazytankAirshipSmallDialog:create():initAirshipUpgradeDialog(layerNum)
end

function crazytankAirshipSmallDialog:initAirshipUpgradeDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "airship_upgrade"

    self.cfg = crazytankVoApi:getCfg()
    self.vo = crazytankVoApi:getVo()
    self.status = crazytankVoApi:getAirshipUpgradeStatus()

    local airshipId = crazytankVoApi:getEquipAirshipId()

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local sd_w, sd_h = 546, 800

    self.bgSize = CCSizeMake(sd_w, sd_h)

    local titleCfg = {getlocal("upgradeBuild")}
    self.bgLayer, self.titleLb, self.closeBtnItem = G_CreateCrazytank_SmallDialog1(CCSizeMake(sd_w, sd_h), titleCfg, function()
        self:close()

        CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/ac_kxz_tankgh_banner.png")

        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 190 then
            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "airship.guide"})
        end
    end , self.layerNum,{addBlackBg = true})

    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    -- local infoBtn = G_addMenuInfo2(self.bgLayer, self.layerNum, ccp(G_getPx(self.titleLb) + G_getW(self.titleLb) + 23, G_getPy(self.titleLb)), {}, nil, 0.8, G_getLS(22, 22), function ()

    --     local strTb, formatTb = {}, {}
    --     for k = 1, 3 do
    --         table.insert(strTb, getlocal(string.format("crazytank_airshipupgrade_rule%d", k)))
    --     end
    --     require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
    --     tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("activity_baseLeveling_ruleTitle"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    -- end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 5})

    local tb = {paramTb = {}, anchorCcp = ccp(0.5, 0.5),touchNum = 5}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getPx(self.titleLb) + G_getW(self.titleLb) + 23, G_getPy(self.titleLb)), 3, "crazytank_airshipupgrade_rule",tb)



    local airshipPanelBg = G_addSp_noPlist(self.bgLayer, "public/crazytank/ac_kxz_tankgh_banner.png", ccp(sd_w * 0.5, sd_h - 57), {anchorCcp = Anchor.UpperCenter})

    local panelW, panelH = G_getW(airshipPanelBg), G_getH(airshipPanelBg)

    -- local airshipSp = G_showAirShip(airshipId)
    local airshipSp = crazytankVoApi:createAirShipEffect(airshipId,nil,true)
    airshipSp:setPosition(panelW * 0.5, panelH - 170)
    airshipSp:setScale(0.55)
    airshipPanelBg:addChild(airshipSp)

    -- G_setSpriteFlip(airshipSp, {x = true, y = false}, false)

    local movBy = CCMoveBy:create(1.5, ccp(0, 5))
    airshipSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(movBy, movBy:reverse())))

    G_addSp3(airshipPanelBg, ccp(5, panelH - 25), "crazytank_new_air_namebg.png", {anchorCcp = ccp(0, 0.5)})

    local airshipNameLb = G_addLb(airshipPanelBg, ccp(40, panelH - 34), getlocal(string.format("crazytank_airship_name%d", airshipId)), G_getLS(25, 22), {anchorCcp = Anchor.LowerLeft})

    local advanceLv, level, subLv, needLv = crazytankVoApi:getAirshipAdvanceLevelInfo()

    local advancelvLb = G_addLb(airshipPanelBg, ccp(40, G_getH(airshipPanelBg) - 58), getlocal("crazytank_advancelv", {advanceLv, subLv}), G_getLS(18, 16), {anchorCcp = Anchor.MiddleLeft})

    local nextAdvanceTipLb = G_addLb(airshipPanelBg, ccp(G_getPx(advancelvLb) + G_getW(advancelvLb) + 10, G_getPy(advancelvLb)), getlocal("crazytank_nextadvancetip", {needLv}), G_getLS(18, 16), {anchorCcp = Anchor.MiddleLeft, fColor = ccc3(255, 211, 93)})

    local p7_viewbg = G_addScale9Sp2(airshipPanelBg, ccp(panelW - 180, panelH - 23), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(90, 23), {anchorCcp = Anchor.MiddleCenter})
    local p7_sprite = G_addSp3(p7_viewbg, ccp(0, G_getH(p7_viewbg) * 0.5), "commonPropIcon_crazytank_p5.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.35})
    local p7_numlb = G_addLb(p7_viewbg, ccp(G_getW(p7_viewbg) - 5, G_getH(p7_viewbg) * 0.5), crazytankVoApi:getPropNum("p5"), 16, {anchorCcp = Anchor.MiddleRight})
    self.p7_numlb = p7_numlb

    local p8_viewbg = G_addScale9Sp2(airshipPanelBg, ccp(panelW - 56, panelH - 23), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(90, 23), {anchorCcp = Anchor.MiddleCenter})
    local p8_sprite = G_addSp3(p8_viewbg, ccp(0, G_getH(p8_viewbg) * 0.5), "commonPropIcon_crazytank_p6.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.35})
    local p8_numlb = G_addLb(p8_viewbg, ccp(G_getW(p8_viewbg) - 5, G_getH(p8_viewbg) * 0.5), crazytankVoApi:getPropNum("p5"), 16, {anchorCcp = Anchor.MiddleRight})
    self.p8_numlb = p8_numlb

    self.advancelvLb, self.nextAdvanceTipLb = advancelvLb, nextAdvanceTipLb

    --阶段加成
    local advanceAddedBtn = G_addSp3(airshipPanelBg, ccp(panelW - 52, 90), "crazytank_asaddbtn.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

        local crazytankAirshipSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankAirshipSmallDialog")
        crazytankAirshipSmallDialog:showAirshipAttributesAddedDetailDialog(airshipId, self.layerNum + 1)

    end, priority = -(self.layerNum - 1) * 20 - 3, clickWait = true})
    G_addWrapLb2(airshipPanelBg, ccp(G_getPx(advanceAddedBtn), G_getPy(advanceAddedBtn) - 35), getlocal("crazytank_airshipattri_added"), G_getLS(18, 16), 100, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    --属性显示
    local attributesBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, G_getPy(airshipPanelBg) - G_getH(airshipPanelBg) + 1), "crazytank_newUIBg1.png", CCRect(4, 4, 1, 1), CCSizeMake(522, 183), { opacity = 100, anchorCcp = Anchor.UpperCenter})
    local attributesTitleSp = G_addSp3(self.bgLayer, ccp(sd_w * 0.5, G_getPy(attributesBg)), "crazytank_newtitlebg.png", {anchorCcp = Anchor.LowerCenter})
    local attributesTitleLb = G_addLb(attributesTitleSp, getCenterPoint(attributesTitleSp), getlocal("crazytank_leveladded"), G_getLS(24, 22), {anchorCcp = Anchor.MiddleCenter})

    local curLevelTextLb = G_addLb(attributesBg, ccp(267, G_getH(attributesBg) - 24), getlocal("current_level_2"), G_getLS(22, 16), {anchorCcp = Anchor.MiddleCenter})

    local nextLevelTextLb = G_addLb(attributesBg, ccp(460, G_getH(attributesBg) - 24), getlocal("nextLevelStr"), G_getLS(22, 16), {anchorCcp = Anchor.MiddleCenter})

    local attributesKeyTb = {"hp", "atk", "def"}

    local curAttributes = crazytankVoApi:getAirshipAttributes(airshipId)
    local nextAttributes = crazytankVoApi:getAirshipAttributes(airshipId, advanceLv, level + 1)

    self.attributesInfoTb = {}

    local fs = G_getLS(20, 18)
    local px, py = G_getW(attributesBg) * 0.5, G_getH(attributesBg) - 63
    for k, v in pairs(attributesKeyTb) do
        local infoBg = G_addSp3(attributesBg, ccp(G_getW(attributesBg) * 0.5, py), "crazytank_titlebg4.png", {anchorCcp = Anchor.MiddleCenter})

        local attributeLb = G_addLb(infoBg, ccp(58, G_getH(infoBg) * 0.5), getlocal(string.format("crazytank_property_%s", v), {""}), fs, {anchorCcp = Anchor.MiddleLeft})

        local valueLb = G_addLb(infoBg, ccp(244, G_getH(infoBg) * 0.5), crazytankVoApi:formatAttributeValue(v, curAttributes[v]), fs, {anchorCcp = Anchor.MiddleCenter})

        local nextValueLb = G_addLb(infoBg, ccp(445, G_getH(infoBg) * 0.5), crazytankVoApi:formatAttributeValue(v, nextAttributes[v]), fs, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGreen})

        local arrowSp = G_addSp3(infoBg, ccp(355, G_getH(infoBg) * 0.5), "crazytank_new_white_arrow.png", {anchorCcp = Anchor.MiddleCenter})

        py = py - G_getH(infoBg) - 2

        self.attributesInfoTb[v] = {valueLb, nextValueLb}
    end

    --升级经验信息
    local expprogressBg = G_addSp3(self.bgLayer, ccp(sd_w * 0.5, 155), "crazytank_newPro1Bg.png", {anchorCcp = Anchor.MiddleCenter})

    local exprogressTimer = AddProgramTimer(expprogressBg, ccp(0, 0), 24, 25, string.format("%d/%d", 0, 0), nil, "crazytank_newPro1.png", 26, nil, nil, nil, nil, 18)
    exprogressTimer:setAnchorPoint(Anchor.MiddleCenter)
    exprogressTimer:setPosition(getCenterPoint(expprogressBg))
    exprogressTimer:setPercentage(0)

    self.expprogressBg = expprogressBg
    self.exprogressTimer = exprogressTimer
    self.exprogressLb = tolua.cast(exprogressTimer:getChildByTag(25), "CCLabelTTF")

    local expLb = G_addWrapLb2(self.bgLayer, ccp(sd_w * 0.5, 190), getlocal("crazytank_expvaluetext"), G_getLS(22, 18), sd_w - 60, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    local _, curExp, needExp = crazytankVoApi:getAirshipLevel(self.vo.wing[2] or 0)

    --升级
    self.upgradeBtn, self.upgradeMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 60), {getlocal("crazytank_airshipts"), G_getLS(24, 22), G_ColorBlack}, "acPlanegame_startBtn.png", "acPlanegame_startBtnDown.png", "acPlanegame_startBtn.png", function (...)

        local advanceLv = self.vo.wing[1] or 0
        local costcfg = self.cfg.winglvup[advanceLv + 1]
        local r1cost, p7cost = costcfg.p2, costcfg.p5
        local r1own, p7own = crazytankVoApi:getResourceNum("p2"), crazytankVoApi:getPropNum("p5")
        if r1cost > r1own or p7cost > p7own then
            G_showTipsDialog(getlocal("resourcelimit"))
            do return end
        end

        crazytankVoApi:sockRequest("wing.upgrade", {}, function (data)

            self:refreshAirshipUpgradeView()

            if data.addexp then
                if curExp + data.addexp >= needExp then
                    -- --PlayEffect(audioCrazypetCfg.crazytankAirShipAddExp2)
                else
                    -- --PlayEffect(audioCrazypetCfg.crazytankAirShipAddExp)
                end
                local addexpLb = G_addBMLb(self.bgLayer, ccp(G_getPx(self.expprogressBg), G_getPy(self.expprogressBg)), string.format("+%d", data.addexp), G_FontSrc, 20, {anchorCcp = Anchor.MiddleCenter, scale = 0.9})
                local arr = CCArray:create()
                arr:addObject(CCMoveBy:create(0.3, ccp(0, 20)))
                arr:addObject(CCFadeOut:create(0.3))
                addexpLb:runAction(CCSpawn:create(arr))
                addexpLb:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.3), CCCallFunc:create(function (...)
                    addexpLb:removeFromParentAndCleanup(true)
                    addexpLb = nil
                end)))
            end

            if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 189 then
                crazyTankGuideMgr:toNextStep()
            end
            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

        end)

    end, 1, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

    self.advanceBtn, self.advanceMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 60), {getlocal("super_weapon_lvUp"), G_getLS(24, 22), G_ColorBlack}, "acPlanegame_startBtn.png", "acPlanegame_startBtnDown.png", "acPlanegame_startBtn.png", function (...)

        local advanceLv = self.vo.wing[1] or 0
        local costcfg = self.cfg.wingsj[advanceLv + 1]
        if costcfg.cost then
            local p8cost = costcfg.cost["p6"]
            local p8own = crazytankVoApi:getPropNum("p6")
            if p8cost > p8own then
                G_showTipsDialog(getlocal("resourcelimit"))
                do return end
            end
        end

        crazytankVoApi:sockRequest("wing.advance", {}, function (...)
            -- --PlayEffect(audioCrazypetCfg.crazytankAirShipUpLv)
            self:refreshAirshipUpgradeView()

            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

        end)

    end, 1, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

    self:refreshAirshipUpgradeView()

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 188 then
        crazyTankGuideMgr:setGuideStepField(189, self.upgradeBtn)
        crazyTankGuideMgr:setGuideStepField(190, self.closeBtnItem)
        crazyTankGuideMgr:toNextStep()
    end 

end

function crazytankAirshipSmallDialog:refreshAirshipUpgradeView()
    if tolua.cast(self.p7_numlb, "CCLabelTTF") then
        tolua.cast(self.p7_numlb, "CCLabelTTF"):setString(crazytankVoApi:getPropNum("p5"))
    end
    if tolua.cast(self.p8_numlb, "CCLabelTTF") then
        tolua.cast(self.p8_numlb, "CCLabelTTF"):setString(crazytankVoApi:getPropNum("p6"))
    end
    -- self.p7_numlb:setString(crazytankVoApi:getPropNum("p5"))
    -- self.p8_numlb:setString(crazytankVoApi:getPropNum("p6"))

    local status = crazytankVoApi:getAirshipUpgradeStatus()

    local advanceLv, level, subLv, needLv = crazytankVoApi:getAirshipAdvanceLevelInfo()
    local maxAdvanceLv = #self.cfg.wingsj

    self.advancelvLb:setString(getlocal("crazytank_advancelv", {advanceLv, subLv}))

    local airshipId = crazytankVoApi:getEquipAirshipId()
    local curAttributes = crazytankVoApi:getAirshipAttributes(airshipId)

    if advanceLv >= maxAdvanceLv then
        self.nextAdvanceTipLb:setString(getlocal("donatePointMax"))

        self.upgradeBtn:setEnabled(false)
        self.upgradeMenu:setVisible(true)
        self.advanceBtn:setEnabled(false)
        self.advanceMenu:setVisible(false)

        self.exprogressTimer:setPercentage(100)
        self.exprogressLb:setString(getlocal("donatePointMax"))

        for k, v in pairs(self.attributesInfoTb) do
            local valueLb, nextValueLb = tolua.cast(v[1], "CCLabelTTF"), tolua.cast(v[2], "CCLabelTTF")

            valueLb:setString(crazytankVoApi:formatAttributeValue(k, curAttributes[k]))

            nextValueLb:setString(getlocal("donatePointMax"))
        end
    else
        if needLv == 0 then
            self.nextAdvanceTipLb:setString(getlocal("crazytank_nextadvancetip2"))
        else
            self.nextAdvanceTipLb:setString(getlocal("crazytank_nextadvancetip", {needLv}))
        end

        if status == 1 then
            self.upgradeBtn:setEnabled(true)
            self.upgradeMenu:setVisible(true)
            self.advanceBtn:setEnabled(false)
            self.advanceMenu:setVisible(false)
        elseif status == 2 then
            self.upgradeBtn:setEnabled(false)
            self.upgradeMenu:setVisible(false)
            self.advanceBtn:setEnabled(true)
            self.advanceMenu:setVisible(true)
        end

        local _, curExp, needExp = crazytankVoApi:getAirshipLevel(self.vo.wing[2] or 0)
        self.exprogressTimer:setPercentage(curExp / needExp * 100)
        self.exprogressLb:setString(string.format("%d/%d", curExp, needExp))

        local nextAttributes = crazytankVoApi:getAirshipAttributes(airshipId, advanceLv, level + 1)

        for k, v in pairs(self.attributesInfoTb) do
            local valueLb, nextValueLb = tolua.cast(v[1], "CCLabelTTF"), tolua.cast(v[2], "CCLabelTTF")

            valueLb:setString(crazytankVoApi:formatAttributeValue(k, curAttributes[k]))

            nextValueLb:setString(crazytankVoApi:formatAttributeValue(k, nextAttributes[k]))
        end
    end

    self:refreshAirshipUpgradeCostView()
end

function crazytankAirshipSmallDialog:refreshAirshipUpgradeCostView()
    if self.upgradeCostView and tolua.cast(self.upgradeCostView, "CCNode") then
        self.upgradeCostView:removeFromParentAndCleanup(true)
        self.upgradeCostView = nil
    end
    self.upgradeCostView = G_addNode(self.bgLayer, ccp(self.bgSize.width * 0.5, 115), {anchorCcp = Anchor.MiddleCenter, size = CCSizeMake(self.bgSize.width, 40)})

    local advanceLv, level, subLv, needLv = crazytankVoApi:getAirshipAdvanceLevelInfo()

    self.status = crazytankVoApi:getAirshipUpgradeStatus()

    if self.status == 1 then
        local costcfg = self.cfg.winglvup[advanceLv + 1]
        local r1CostSp = G_addSp3(self.upgradeCostView, ccp(0, 0), "commonPropIcon_crazytank_p2.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.4})
        local r1CostLb = G_addLb(self.upgradeCostView, ccp(0, 0), costcfg.p2, 22, {anchorCcp = Anchor.MiddleLeft})

        local sw = G_getW(r1CostSp, true) + G_getW(r1CostLb)
        G_setP(r1CostSp, ccp(self.bgSize.width * 0.5 - sw - 10, 20))
        G_setP(r1CostLb, ccp(G_getPx(r1CostSp) + G_getW(r1CostSp, true), G_getPy(r1CostSp)))

        local p7CostSp = G_addSp3(self.upgradeCostView, ccp(0, 0), "commonPropIcon_crazytank_p5.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.4})
        local p7CostLb = G_addLb(self.upgradeCostView, ccp(0, 0), costcfg.p5, 22, {anchorCcp = Anchor.MiddleLeft})

        sw = G_getW(p7CostSp, true) + G_getW(p7CostLb)
        G_setP(p7CostSp, ccp(self.bgSize.width * 0.5 + 10, 20))
        G_setP(p7CostLb, ccp(G_getPx(p7CostSp) + G_getW(p7CostSp, true), G_getPy(p7CostSp)))

        local r1own, p7own = crazytankVoApi:getResourceNum("p2"), crazytankVoApi:getPropNum("p5")
        if costcfg.p2 > r1own then
            r1CostLb:setColor(G_ColorRed)
        end
        if costcfg.p5 > p7own then
            p7CostLb:setColor(G_ColorRed)
        end
    elseif self.status == 2 then
        local costcfg = self.cfg.wingsj[advanceLv + 1]
        if costcfg.cost then
            local p8CostSp = G_addSp3(self.upgradeCostView, ccp(0, 0), "commonPropIcon_crazytank_p6.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.35})
            local p8CostLb = G_addLb(self.upgradeCostView, ccp(0, 0), costcfg.cost["p6"], 18, {anchorCcp = Anchor.MiddleLeft})

            local sw = G_getW(p8CostSp, true) + G_getW(p8CostLb)
            G_setP(p8CostSp, ccp(self.bgSize.width * 0.5 - sw * 0.5, 20))
            G_setP(p8CostLb, ccp(G_getPx(p8CostSp) + G_getW(p8CostSp, true), G_getPy(p8CostSp)))

            local p8own = crazytankVoApi:getPropNum("p6")
            if costcfg.cost["p6"] > p8own then
                p8CostLb:setColor(G_ColorRed)
            end
        end
    end
end

--赋能
function crazytankAirshipSmallDialog:showAirshipPowerDialog(layerNum)
    crazytankAirshipSmallDialog:create():initAirshipPowerDialog(layerNum)
end

function crazytankAirshipSmallDialog:initAirshipPowerDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "airship_power"

    self.cfg = crazytankVoApi:getCfg()
    self.vo = crazytankVoApi:getVo()

    self.powerId = 1 --赋能的位置
    local power = crazytankVoApi:getAirshipPowerInfo()
    local powerLv = power[self.powerId] or 0

    local powerCfg
    if powerLv >= self.cfg.wingfnmaxlv then
        powerCfg = self.cfg.wingfn[self.cfg.wingfnmaxlv]
    else
        powerCfg = self.cfg.wingfn[powerLv + 1]
    end

    local airshipId = crazytankVoApi:getEquipAirshipId()

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local sd_w, sd_h = 546, 820

    self.bgSize = CCSizeMake(sd_w, sd_h)

    local titleCfg = {getlocal("crazytank_airshippower")}
    self.bgLayer, self.titleLb =G_CreateCrazytank_SmallDialog1(self.bgSize, titleCfg, function()
        self:close()
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/crazytank_asfnbg.png")
    end , self.layerNum,{addBlackBg = true})

    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)


    -- local infoBtn = G_addMenuInfo2(self.bgLayer, self.layerNum, ccp(G_getPx(self.titleLb) + G_getW(self.titleLb) + 23, G_getPy(self.titleLb)), {}, nil, 0.8, G_getLS(22, 22), function ()

    --     local strTb, formatTb = {}, {}
    --     for k = 1, 3 do
    --         table.insert(strTb, getlocal(string.format("crazytank_airshippower_rule%d", k)))
    --     end
    --     require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
    --     tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("activity_baseLeveling_ruleTitle"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    -- end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 5})

    local tb = {paramTb = {}, anchorCcp = ccp(0.5, 0.5),touchNum = 5}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getPx(self.titleLb) + G_getW(self.titleLb) + 23, G_getPy(self.titleLb)), 3, "crazytank_airshippower_rule",tb)


    local airshipPanelBg = G_addSp_noPlist(self.bgLayer, "public/crazytank/crazytank_asfnbg.png", ccp(sd_w * 0.5, sd_h - 57), {anchorCcp = Anchor.UpperCenter})

    local panelW, panelH = G_getW(airshipPanelBg), G_getH(airshipPanelBg)

    -- local airshipSp = G_showAirShip(airshipId)
    local airshipSp = crazytankVoApi:createAirShipEffect(airshipId)
    airshipSp:setPosition(panelW * 0.5, panelH - 256)
    airshipSp:setScale(0.55)
    airshipPanelBg:addChild(airshipSp)

    -- G_setSpriteFlip(airshipSp, {x = true, y = false}, false)

    local movBy = CCMoveBy:create(1.5, ccp(0, 5))
    airshipSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(movBy, movBy:reverse())))

    local p9_viewbg = G_addScale9Sp2(airshipPanelBg, ccp(panelW - 56, panelH - 23), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(90, 23), {anchorCcp = Anchor.MiddleCenter})
    local p9_sprite = G_addSp3(p9_viewbg, ccp(0, G_getH(p9_viewbg) * 0.5), "crazytank_p9.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.35})
    local p9_numlb = G_addLb(p9_viewbg, ccp(G_getW(p9_viewbg) - 5, G_getH(p9_viewbg) * 0.5), crazytankVoApi:getPropNum("p9"), 16, {anchorCcp = Anchor.MiddleRight})
    self.p9_numlb = p9_numlb

    local posCfg = {
        ccp(panelW * 0.5, panelH - 35),
        ccp(panelW - 75, panelH - 173 + 15 ),
        ccp(panelW - 75, panelH - 352 + 15 ),
        ccp(panelW * 0.5, panelH - 472 + 40 ),
        ccp(75, panelH - 352 + 15 ),
        ccp(75, panelH - 173 + 15 ),
    }

    self.powerRefreshTb = {}
    for k, v in pairs(self.cfg.wingfnsx) do
        local unselectSp = G_addSp3(airshipPanelBg, posCfg[k], "creazytank_air_lvbg2.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (object, name, tag)

            if self.powerId == tag then
                do return end
            end

            self.powerRefreshTb[self.powerId][1]:setVisible(true)
            self.powerRefreshTb[self.powerId][2]:setVisible(false)

            self.powerRefreshTb[tag][1]:setVisible(false)
            self.powerRefreshTb[tag][2]:setVisible(true)

            self.powerId = tag

            self:refreshAirshipPowerView()

        end, priority = -(self.layerNum - 1) * 20 - 3, clickWait = true, tag = k})

        local fontWidth = 150
        if k == 1 or k == 4 then
            fontWidth = 220
        end

        local selectSp = G_addSp3(airshipPanelBg, posCfg[k], "creazytank_air_lvbg1.png", {anchorCcp = Anchor.MiddleCenter})

        local levelTextLb = G_addLb(airshipPanelBg, ccp(posCfg[k].x, posCfg[k].y - 30), getlocal("RankScene_level"), 16, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGray2})
        local powerLevelLb = G_addLb(airshipPanelBg, posCfg[k], (power[k] or 0), 22, {anchorCcp = Anchor.MiddleCenter})

        local sxvalue = crazytankVoApi:formatAttributeValue(v.sxtype, crazytankVoApi:getAirshipPowerValue(k, power[k] or 0))
        local attributeValueLb = G_addWrapLb2(airshipPanelBg, ccp(G_getPx(levelTextLb), G_getPy(levelTextLb) - G_getH(levelTextLb) * 0.5), getlocal(string.format("crazytank_property_%s", v.sxtype), {""})..sxvalue, 16, fontWidth, {anchorCcp = Anchor.UpperCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})

        self.powerRefreshTb[k] = {unselectSp, selectSp, powerLevelLb, attributeValueLb}

        if self.powerId == k then
            unselectSp:setVisible(false)
            selectSp:setVisible(true)
        else
            unselectSp:setVisible(true)
            selectSp:setVisible(false)
        end
    end

    local takeEffectTipLb = G_addLb(airshipPanelBg, ccp(panelW * 0.5, -30), getlocal("crazytank_powereffectall"), G_getLS(20, 16), {anchorCcp = Anchor.MiddleCenter})

    --赋能成功率
    self.successRateLb = G_addLb(airshipPanelBg, ccp(panelW * 0.5, -60), getlocal("crazytank_powerrate", {powerCfg.gl * 100}), 16, {anchorCcp = Anchor.MiddleCenter})

    --赋能消耗
    local r1cost, p9cost = powerCfg.cost.r1, powerCfg.cost.p9
    local r1own, p9own = crazytankVoApi:getResourceNum("p2"), crazytankVoApi:getPropNum("p9")

    local r1CostBg = G_addSp3(airshipPanelBg, ccp(panelW * 0.5 + 83, -100), "creazytank_air_resbg.png", {anchorCcp = Anchor.MiddleCenter})
    local r1CostSp = G_addSp3(r1CostBg, ccp(0, 0), "commonPropIcon_crazytank_p2.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.4})
    local r1CostLb = G_addLb(r1CostBg, ccp(0, 0), r1cost, 22, {anchorCcp = Anchor.MiddleLeft})

    local p9CostBg = G_addSp3(airshipPanelBg, ccp(panelW * 0.5 - 83, -100), "creazytank_air_resbg.png", {anchorCcp = Anchor.MiddleCenter})
    local p9CostSp = G_addSp3(p9CostBg, ccp(0, 0), "crazytank_p9.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.4})
    local p9CostLb = G_addLb(p9CostBg, ccp(0, 0), p9cost, 22, {anchorCcp = Anchor.MiddleLeft})

    self.r1CostBg, self.r1CostSp, self.r1CostLb = r1CostBg, r1CostSp, r1CostLb
    self.p9CostBg, self.p9CostSp, self.p9CostLb = p9CostBg, p9CostSp, p9CostLb

    local function doPower(isAll)
        local power = crazytankVoApi:getAirshipPowerInfo()
        local powerLv = power[self.powerId] or 0
        if powerLv >= self.cfg.wingfnmaxlv then
            G_showTipsDialog(getlocal("crazytank_airshipfunengmax"))
            do return end
        end
        local powerCfg = self.cfg.wingfn[powerLv + 1]
        local r1cost, p9cost = powerCfg.cost.r1, powerCfg.cost.p9
        local r1own, p9own = crazytankVoApi:getResourceNum("p2"), crazytankVoApi:getPropNum("p9")
        if r1cost > r1own or p9cost > p9own then
            G_showTipsDialog(getlocal("resourcelimit"))
            do return end
        end

        crazytankVoApi:sockRequest("wing.power", {id = self.powerId, all = isAll}, function (data)

            local power = crazytankVoApi:getAirshipPowerInfo()
            local curPowerLv = power[self.powerId] or 0
            if curPowerLv > powerLv then
                G_showTipsDialog(getlocal("crazytank_powersuccess"))
            else
                G_showTipsDialog(getlocal("crazytank_powerfail"))
            end

            self:refreshAirshipPowerView()

            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

        end)
    end

    --赋能
    self.powerBtn, self.powerMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5 - 130, 73), {getlocal("crazytank_airshippower"), G_getLS(24, 22), G_ColorBlack}, "acPlanegame_startBtn.png", "acPlanegame_startBtnDown.png", "acPlanegame_startBtn.png", function (...)

        doPower()

    end, 0.75, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

    self.oncePowerBtn, self.oncePowerMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5 + 130, 73), {getlocal("crazytank_airshippower_once"), G_getLS(24, 22), G_ColorBlack}, "acPlanegame_startBtn.png", "acPlanegame_startBtnDown.png", "acPlanegame_startBtn.png", function (...)

        doPower(true)

    end, 0.75, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

    self:refreshAirshipPowerView()

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankAirshipSmallDialog:refreshAirshipPowerView()
    local power = crazytankVoApi:getAirshipPowerInfo()
    local powerLv = power[self.powerId] or 0
    local powerCfg
    if powerLv >= self.cfg.wingfnmaxlv then
        powerCfg = self.cfg.wingfn[self.cfg.wingfnmaxlv]
    else
        powerCfg = self.cfg.wingfn[powerLv + 1]
    end

    for k, v in pairs(self.cfg.wingfnsx) do
        local powerLevelLb, attributeValueLb = tolua.cast(self.powerRefreshTb[k][3], "CCLabelTTF"), tolua.cast(self.powerRefreshTb[k][4], "CCLabelTTF")
        powerLevelLb:setString(power[k] or 0)

        local sxvalue = crazytankVoApi:formatAttributeValue(v.sxtype, crazytankVoApi:getAirshipPowerValue(k, power[k] or 0))
        attributeValueLb:setString(getlocal(string.format("crazytank_property_%s", v.sxtype), {""})..sxvalue)
    end

    local r1cost, p9cost = powerCfg.cost.r1, powerCfg.cost.p9
    local r1own, p9own = crazytankVoApi:getResourceNum("p2"), crazytankVoApi:getPropNum("p9")

    self.r1CostLb:setString(r1cost)
    self.p9CostLb:setString(p9cost)

    local sw = G_getW(self.r1CostSp, true) + G_getW(self.r1CostLb)
    G_setP(self.r1CostSp, ccp(G_getW(self.r1CostBg) * 0.5 - sw * 0.5, G_getH(self.r1CostBg) * 0.5))
    G_setP(self.r1CostLb, ccp(G_getPx(self.r1CostSp) + G_getW(self.r1CostSp, true), G_getPy(self.r1CostSp)))

    sw = G_getW(self.p9CostSp, true) + G_getW(self.p9CostLb)
    G_setP(self.p9CostSp, ccp(G_getW(self.p9CostBg) * 0.5 - sw * 0.5, G_getH(self.p9CostBg) * 0.5))
    G_setP(self.p9CostLb, ccp(G_getPx(self.p9CostSp) + G_getW(self.p9CostSp, true), G_getPy(self.p9CostSp)))

    if r1cost > r1own then
        self.r1CostLb:setColor(G_ColorRed)
    end
    if p9cost > p9own then
        self.p9CostLb:setColor(G_ColorRed)
    end

    if powerLv >= self.cfg.wingfnmaxlv then
        self.powerBtn:setEnabled(false)
        self.oncePowerBtn:setEnabled(false)
    else
        self.powerBtn:setEnabled(true)
        self.oncePowerBtn:setEnabled(true)
    end

    self.p9_numlb:setString(p9own)
    self.successRateLb:setString(getlocal("crazytank_powerrate", {powerCfg.gl * 100}))
end

--阶段加成预览
function crazytankAirshipSmallDialog:showAirshipAttributesAddedDetailDialog(airshipId, layerNum)
    crazytankAirshipSmallDialog:initAirshipAttributesAddedDetailDialog(airshipId, layerNum)
end

function crazytankAirshipSmallDialog:initAirshipAttributesAddedDetailDialog(airshipId, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "airship_attributesAdded_detail"

    local sd_w, sd_h = 401, 590
    local addw = G_getLS(0, 49)
    sd_w = sd_w + addw

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_CreateCrazytank_SmallDialog2(CCSizeMake(sd_w, sd_h), handler(self, self.close), self.layerNum,{addBlackBg = true})
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.cfg = crazytankVoApi:getCfg()

    local titleLb = G_addWrapLb2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 45), getlocal("crazytank_airshipattri_added"), G_getLS(22, 22), 200, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    local fs = G_getLS(20, 16)
    local advanceLv, level, subLv, needLv, maxAdvanceLv = crazytankVoApi:getAirshipAdvanceLevelInfo()

    local advancelvLb = G_addLb(self.bgLayer, ccp(35, sd_h - 100), getlocal("crazytank_advancelv", {advanceLv, subLv}), G_getLS(22, 18), {anchorCcp = Anchor.MiddleLeft})

    local nextAdvanceTipLb = G_addLb(self.bgLayer, ccp(G_getPx(advancelvLb) + G_getW(advancelvLb) + 10, G_getPy(advancelvLb)), getlocal("crazytank_nextadvancetip", {needLv}), G_getLS(22, 18), {anchorCcp = Anchor.MiddleLeft, fColor = ccc3(255, 211, 93)})

    if not G_isZhCNorZhTW() then
        local realw = G_getW(advancelvLb) + G_getW(nextAdvanceTipLb) + 5
        G_setP(advancelvLb, ccp((sd_w - realw) * 0.5, G_getPy(advancelvLb)))
        G_setP(nextAdvanceTipLb, ccp(G_getPx(advancelvLb) + G_getW(advancelvLb) + 5, G_getPy(nextAdvanceTipLb)))
    end

    --飞艇自身属性加成
    local attributesBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 180), "crazytank_newUIBg5.png", CCRect(40, 40, 2, 2), CCSizeMake(380 + addw, 100), {anchorCcp = Anchor.UpperCenter})
    local attributesTitleSp = G_addSp3(self.bgLayer, ccp(sd_w * 0.5, G_getPy(attributesBg)), "crazytank_newtitlebg.png", {anchorCcp = Anchor.LowerCenter})
    local scaleX = G_getW(attributesBg) / G_getW(attributesTitleSp)
    attributesTitleSp:setScaleX(scaleX)
    local attributesTitleLb = G_addLb(attributesTitleSp, getCenterPoint(attributesTitleSp), getlocal("crazytank_airshipattri"), G_getLS(22, 20), {anchorCcp = Anchor.MiddleCenter})
    attributesTitleLb:setScaleX(1/scaleX)
    local curLevelTextLb = G_addLb(attributesBg, ccp(190, G_getH(attributesBg) - 24), getlocal("crazytank_advancecur"), G_getLS(20, 18), {anchorCcp = Anchor.MiddleCenter})
    local nextLevelTextLb = G_addLb(attributesBg, ccp(320, G_getH(attributesBg) - 24), getlocal("crazytank_advancenext"), G_getLS(20, 18), {anchorCcp = Anchor.MiddleCenter})

    local px, py = G_getW(attributesBg) * 0.5, G_getH(attributesBg) - 63

    local winfoBg = G_addSp3(attributesBg, ccp(G_getW(attributesBg) * 0.5, py), "crazytank_newUIBg11.png", {anchorCcp = Anchor.MiddleCenter})

    local wkey = self.cfg.wingtype[airshipId].extra
    local wvalue = self.cfg.wingtype[airshipId].stagesx
    local attributeLb = G_addLb(winfoBg, ccp(30 - G_getLS(0, 60), G_getH(winfoBg) * 0.5), getlocal(string.format("crazytank_property_%s", wkey), {""}), fs, {anchorCcp = Anchor.MiddleLeft})

    local valueLb = G_addLb(winfoBg, ccp(190, G_getH(winfoBg) * 0.5), crazytankVoApi:formatAttributeValue(wkey, (wvalue[advanceLv + 1] or 0)), fs, {anchorCcp = Anchor.MiddleCenter})

    local nextValueStr = getlocal("donatePointMax")
    if advanceLv < maxAdvanceLv then
        nextValueStr = crazytankVoApi:formatAttributeValue(wkey, (wvalue[advanceLv + 2] or 0))
    end
    local nextValueLb = G_addLb(winfoBg, ccp(320, G_getH(winfoBg) * 0.5), nextValueStr, fs, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGreen})

    --基础属性加成
    local baseAttributesBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 335), "crazytank_newUIBg5.png", CCRect(40, 40, 2, 2), CCSizeMake(380 + addw, 230), {anchorCcp = Anchor.UpperCenter})
    local baseAttributesTitleSp = G_addSp3(self.bgLayer, ccp(sd_w * 0.5, G_getPy(baseAttributesBg)), "crazytank_newtitlebg.png", {anchorCcp = Anchor.LowerCenter})
    baseAttributesTitleSp:setScaleX(scaleX)
    local baseAttributesTitleLb = G_addLb(baseAttributesTitleSp, getCenterPoint(baseAttributesTitleSp), getlocal("crazytank_airshipbaseattri"), G_getLS(24, 20), {anchorCcp = Anchor.MiddleCenter})
    baseAttributesTitleLb:setScaleX(1/scaleX)
    local baseCurLevelTextLb = G_addLb(baseAttributesBg, ccp(190, G_getH(baseAttributesBg) - 24), getlocal("crazytank_advancecur"), G_getLS(20, 18), {anchorCcp = Anchor.MiddleCenter})
    local baseNextLevelTextLb = G_addLb(baseAttributesBg, ccp(320, G_getH(baseAttributesBg) - 24), getlocal("crazytank_advancenext"), G_getLS(20, 18), {anchorCcp = Anchor.MiddleCenter})

    local fs = G_getLS(20, 16)
    local px, py = G_getW(baseAttributesBg) * 0.5, G_getH(baseAttributesBg) - 63
    for k, v in pairs(self.cfg.wingstage) do
        local infoBg = G_addSp3(baseAttributesBg, ccp(G_getW(baseAttributesBg) * 0.5, py), "crazytank_newUIBg11.png", {anchorCcp = Anchor.MiddleCenter})

        local attributeLb = G_addLb(infoBg, ccp(30 - G_getLS(0, 60), G_getH(infoBg) * 0.5), getlocal(string.format("crazytank_property_%s", v.sxtpye), {""}), fs, {anchorCcp = Anchor.MiddleLeft})

        local valueLb = G_addLb(infoBg, ccp(190, G_getH(infoBg) * 0.5), crazytankVoApi:formatAttributeValue(v.sxtpye, (v.stagesx[advanceLv] or 0)), fs, {anchorCcp = Anchor.MiddleCenter})

        local nextValueLb = G_addLb(infoBg, ccp(320, G_getH(infoBg) * 0.5), crazytankVoApi:formatAttributeValue(v.sxtpye, (v.stagesx[advanceLv + 1] or 0)), fs, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGreen})

        py = py - G_getH(infoBg) - 2
    end

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

--飞艇更换
function crazytankAirshipSmallDialog:showAirshipChangeDialog(layerNum)
    crazytankAirshipSmallDialog:create():initAirshipChangeDialog(layerNum)
end

function crazytankAirshipSmallDialog:initAirshipChangeDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "airship_change"

    local sd_w, sd_h = 546, 870
    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local titleCfg = {getlocal("armorMatrix_change") }
    self.bgLayer = G_CreateCrazytank_SmallDialog1(self.bgSize, titleCfg, function()

        self:close()

        CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/ac_kxz_tankgh_banner.png")

    end , self.layerNum, {addBlackBg = true})
    
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local airshipListBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 57), "crazytank_newUIBg1.png", CCRect(4, 4, 1, 1), CCSizeMake(539, 640), { opacity = 100, anchorCcp = Anchor.UpperCenter})
    self.selectedAirshipPanel = G_addSp_noPlist(self.bgLayer, "public/crazytank/ac_kxz_tankgh_banner.png", ccp(sd_w * 0.5, sd_h - 57), {anchorCcp = Anchor.UpperCenter})

    --选中飞艇
    self.airshipId = crazytankVoApi:getEquipAirshipId()
    self.cfg = crazytankVoApi:getCfg()

    self:refreshSelectedAirshipView(self.airshipId)

    local tvWidth, tvHeight = 537, 295
    local row = math.ceil(#self.cfg.wingtype / 3)
    local cellHeight = row * 85
    local guidBtn = nil
    self.airshipListTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), 1, CCSizeMake(tvWidth, cellHeight), function(cell, cellSize, idx, cellNum)

        local sx = G_getCenterSx(tvWidth, 163, 3, 16)
        local sy = cellHeight

        local selectSp = G_addScale9Sp2(cell, ccp(10000, 10000), "crazytank_tankselectbg.png", CCRect(30, 30, 2, 2), CCSizeMake(175, 90), {anchorCcp = Anchor.MiddleCenter})

        for m = 1, row do
            for n = 1, 3 do
                id = (m - 1) * 3 + n
                if not self.cfg.wingtype[id] then
                    do break end
                end

                local airshipBg, airshipSp

                local bgpic = "crazytank_kuang7.png"
                if id > 1 then
                    bgpic = "crazytank_kuang10.png"
                end
                
                airshipBg = G_addSp3(cell, ccp(sx + (n - 1) * (163 + 16), sy - 48), bgpic, {anchorCcp = Anchor.MiddleCenter, callFun = function (object, name, tag)

                    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 193 then
                        crazyTankGuideMgr:endNewGuid()
                    end
                    
                    self:refreshSelectedAirshipView(tag)

                    G_setP(selectSp, ccp(G_getPx(airshipBg), G_getPy(airshipBg)))

                end, priority = -(self.layerNum - 1) * 20 - 2, clickWait = true, tag = id})

                -- airshipSp = G_addSp3(airshipBg, getCenterPoint(airshipBg), string.format("crazytank_airship%d.png", id), {anchorCcp = Anchor.MiddleCenter})
                airshipSp = crazytankVoApi:createAirShipEffect(id,true)
                airshipSp:setPosition(getCenterPoint(airshipBg))
                airshipBg:addChild(airshipSp)

                if self.airshipId == id then
                    G_addSp3(airshipBg, ccp(G_getW(airshipBg) - 20, G_getH(airshipBg) - 20), "crazytank_check_btn.png", {anchorCcp = Anchor.MiddleCenter})
                    G_setP(selectSp, ccp(G_getPx(airshipBg), G_getPy(airshipBg)))
                end

                if not crazytankVoApi:isAirshipUnlock(id) then
                    G_addSp3(airshipBg, getCenterPoint(airshipBg), "crazytank_new_lock.png", {anchorCcp = Anchor.MiddleCenter})
                    G_addScale9Sp2(airshipBg, getCenterPoint(airshipBg), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(airshipBg), G_getH(airshipBg)), {anchorCcp = Anchor.MiddleCenter, opacity = 255 * 0.35})
                end

                if m == 1 and n == 2 then
                    guidBtn = airshipBg
                end
            end

            sy = sy - 90
        end
    end)
    self.airshipListTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.airshipListTv:setPosition(ccp((sd_w - tvWidth) * 0.5, G_getPy(airshipListBg) - G_getH(airshipListBg) + 35 - 20 ))
    self.airshipListTv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.airshipListTv)

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 192 then
        crazyTankGuideMgr:setGuideStepField(193, guidBtn)
        crazyTankGuideMgr:toNextStep()
    end    
end

function crazytankAirshipSmallDialog:refreshSelectedAirshipView(airshipId)
    if self.selectedAirshipPanel and tolua.cast(self.selectedAirshipPanel, "CCNode") then
        self.selectedAirshipPanel:removeAllChildrenWithCleanup(true)
    end

    local panelW, panelH = G_getW(self.selectedAirshipPanel), G_getH(self.selectedAirshipPanel)
    -- local airshipSp = G_showAirShip(airshipId)
    local airshipSp  = crazytankVoApi:createAirShipEffect(airshipId,nil,true)
    airshipSp:setPosition(panelW * 0.5, panelH - 170)
    airshipSp:setScale(0.55)
    self.selectedAirshipPanel:addChild(airshipSp)

    -- G_setSpriteFlip(airshipSp, {x = true, y = false}, false)

    local movBy = CCMoveBy:create(1.5, ccp(0, 5))
    airshipSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(movBy, movBy:reverse())))

    local fs = G_getLS(20, 18)

    local advanceLv, level, subLv, needLv = crazytankVoApi:getAirshipAdvanceLevelInfo()

    G_addSp3(self.selectedAirshipPanel, ccp(5, panelH - 25), "crazytank_new_air_namebg.png", {anchorCcp = ccp(0,0.5)})

    local airshipNameLb = G_addLb(self.selectedAirshipPanel, ccp(40, panelH - 34), getlocal(string.format("crazytank_airship_name%d", airshipId)), G_getLS(24, 22), {anchorCcp = Anchor.LowerLeft})

    local airshipLvLb = G_addLb(self.selectedAirshipPanel, ccp(G_getPx(airshipNameLb) + G_getW(airshipNameLb) + 5, G_getPy(airshipNameLb)), getlocal("fightLevel", {level}), G_getLS(18, 16), {anchorCcp = Anchor.LowerLeft, fColor = G_ColorGray2})

    local winfoBg = G_addScale9Sp2(self.selectedAirshipPanel, ccp(panelW * 0.5, 20), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(panelW, 40), {anchorCcp = Anchor.MiddleCenter, opacity = 255 * 0.35})

    local wkey = self.cfg.wingtype[airshipId].extra
    local wvalue = self.cfg.wingtype[airshipId].stagesx
    local attributeLb = G_addLb(winfoBg, ccp(5, G_getH(winfoBg) * 0.5), getlocal(string.format("crazytank_property_%s", wkey), {""}), fs, {anchorCcp = Anchor.MiddleLeft})

    local valueLb = G_addLb(winfoBg, ccp(G_getPx(attributeLb) + G_getW(attributeLb) + 10, G_getH(winfoBg) * 0.5), crazytankVoApi:formatAttributeValue(wkey, (wvalue[advanceLv + 1] or 0)), fs, {anchorCcp = ccp(0, 0.5), fColor = G_ColorGreen})

    local nvalue = wvalue[advanceLv + 2] or 0
    local nextValueLb = G_addLb(winfoBg, ccp(445, G_getH(winfoBg) * 0.5), crazytankVoApi:formatAttributeValue(wkey, nvalue), fs, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGreen})
    nextValueLb:setVisible(nvalue > 0)

    local arrowSp = G_addSp3(winfoBg, ccp(panelW * 0.5 + 80, G_getH(winfoBg) * 0.5), "crazytank_new_white_arrow.png", {anchorCcp = Anchor.MiddleCenter})
    arrowSp:setVisible(nvalue > 0)
    if crazytankVoApi:isAirshipUnlock(airshipId) then
        local changeBtn, changeMenu = G_createBotton(self.selectedAirshipPanel, ccp(panelW * 0.5, - 400 ), {getlocal("armorMatrix_change"), G_getLS(22, 20), G_ColorBlack}, "acPlanegame_startBtn.png", "acPlanegame_startBtnDown.png", "acPlanegame_startBtn.png", function (...)

            if not crazytankVoApi:isAirshipUnlock(airshipId) then
                G_showTipsDialog(getlocal("ineffectiveStr"))
                do return end
            end

            if airshipId == self.airshipId then
                G_showTipsDialog(getlocal("crazytank_airshipsame"))
                do return end
            end

            crazytankVoApi:sockRequest("wing.use", {id = airshipId}, function (...)

                self.airshipId = crazytankVoApi:getEquipAirshipId()

                G_showTipsDialog(getlocal("tankSystemChangeSucess"))

                if not G_isTableviewNull(self.airshipListTv) then
                    self.airshipListTv:reloadData()
                end

                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "airship.refresh"})

            end)

        end, 0.75, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))
    else
        local buyBtn, buyMenu = G_createBotton(self.selectedAirshipPanel, ccp(panelW * 0.5, - 400), {getlocal("buy"), G_getLS(22, 20), G_ColorBlack}, "acPlanegame_startBtn.png", "acPlanegame_startBtnDown.png", "acPlanegame_startBtn.png", function (...)

            local b1num = playerVoApi:getGems()
            local b1cost = self.cfg.wingtype[airshipId].cost.gems

            if b1num < b1cost then
                G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("gem")}))
                do return end
            end

            -- local descTb = {, {nil, G_ColorGreen, nil, G_ColorGreen, nil, G_ColorGreen, nil}}
            local descTb = getlocal("crazytank_airship_buy", {b1cost, getlocal("gem"), getlocal(string.format("crazytank_airship_name%d", airshipId))})
            local function buyAirshipHandler()
                crazytankVoApi:sockRequest("wing.buy", {id = airshipId}, function (...)

                    G_showTipsDialog(getlocal("vip_tequanlibao_goumai_success"))

                    if not G_isTableviewNull(self.airshipListTv) then
                        self.airshipListTv:reloadData()
                    end
                
                    self:refreshSelectedAirshipView(airshipId)
                    playerVoApi:setGems(playerVoApi:getGems()-b1cost)

                    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

                end)
            end

           
            -- 确认提示
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyAirshipHandler,getlocal("dialog_title_prompt"),descTb,nil,self.layerNum + 1)

            -- G_dailyConfirm("crazytank.airshipbuy", descTb, buyAirshipHandler, self.layerNum + 1, nil, "crazyTank")

        end, 0.75, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

        local costSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        costSp:setAnchorPoint(ccp(0, 0.5))
        costSp:setScale(1)
        self.selectedAirshipPanel:addChild(costSp)

        local costNum = self.cfg.wingtype[airshipId].cost.gems

        local costLb = G_addLb(self.selectedAirshipPanel, ccp(0, 0), tostring(costNum), 22, {anchorCcp = Anchor.MiddleLeft})
        local sw = G_getW(costSp, true) + G_getW(costLb)

        G_setP(costSp, ccp(panelW * 0.5 - sw * 0.5, G_getPy(buyMenu) + 45))
        G_setP(costLb, ccp(G_getPx(costSp) + G_getW(costSp, true), G_getPy(costSp)))

        if costNum > playerVoApi:getGems() then
            costLb:setColor(G_ColorRed)
        end
    end
end

function crazytankAirshipSmallDialog:tick()

end

function crazytankAirshipSmallDialog:dispose()
    self.sd_type = nil
    crazytankVoApi:removeShowedDialog(self)
end

return crazytankAirshipSmallDialog
