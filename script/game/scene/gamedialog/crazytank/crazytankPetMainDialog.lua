local crazytankPetMainDialog = class("crazytankPetMainDialog", smallDialog:new())

function crazytankPetMainDialog:ctor(layerNum)
    self.layerNum = layerNum

    self.vo = crazytankVoApi:getVo()
    self.cfg = crazytankVoApi:getCfg()
    self.petcfg = crazytankVoApi:getPetCfg()
    self.pets = nil
    if self.vo.pet and self.vo.pet.li then
        self.pets = self.vo.pet.li
    end

    crazytankVoApi:addShowedDialog(self)
end

function crazytankPetMainDialog:showPetMainDialog(layerNum)
    crazytankPetMainDialog:create():initPetMainDialog(layerNum)
end

function crazytankPetMainDialog:initPetMainDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = false
    self.sd_type = "crazypet_main"
    self.redpointTb = {}

    base:addNeedRefresh(self)

    -- G_ap("public/crazytank/acCrazytankMountFirst_iconEffect", 1)
    -- G_ap("public/crazytank/crazypet_imgs", nil, true)
    -- G_ap("public/crazytank/crazypet_imgs2", nil, true)
    -- G_ap("public/crazytank/crazypet_imgs3")
    -- G_ap("public/crazytank/crazypet_skill_icons")

    local sd_w, sd_h = 546, 830

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = CCLayer:create()
    self.bgLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.panelBg, self.titleLb = G_CreateCrazytank_SmallDialog1(self.bgSize, {getlocal("crazytank_pet_title"), nil, G_getLS(30, 25) }, function (...)

        self:close()

    end, self.layerNum,{addBlackBg = true} )

    self.panelBg:setAnchorPoint(ccp(0.5, 0.5))
    self.panelBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.panelBg, 2)

    self.composeTb = {}
    self.composePetTb = {}

    self.mainComposeId = 101
    self.subComposeId = 102

    self.dragType = 0 --拖拽坦克的方式，1：坦克上阵，2：坦克网格中互换，3：坦克合成上阵

    self.touchRect = CCRect((G_SW - sd_w) * 0.5, (G_SH - sd_h) * 0.5, sd_w, sd_h - 52)

    local x, y, width, height
    local opacity = 0

    -- local mainBg = G_addSp_noPlist(self.panelBg, "public/crazytank/crazypet_mainbg.jpg", ccp(sd_w * 0.5, sd_h - 52), {anchorCcp = ccp(0.5, 1)})

    local fightStationAreaSp = G_addScale9Sp2(mainBg, ccp(340, 56), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(175, 80), {anchorCcp = ccp(0, 0), opacity = opacity})
    self.fightStationAreaSp = fightStationAreaSp
    local mainComposeAreaSp = G_addScale9Sp2(mainBg, ccp(30, G_getH(mainBg) - 180), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(175, 95), {anchorCcp = ccp(0, 0), opacity = opacity, opacity = opacity})

    local subComposeAreaSp = G_addScale9Sp2(mainBg, ccp(310, G_getH(mainBg) - 180), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(175, 95), {anchorCcp = ccp(0, 0), opacity = opacity})

    --坦克战斗位触摸区域
    x, y, width, height = G_getSpriteWorldPosAndSize(fightStationAreaSp, 1)
    self.fightStationTouchRect = CCRect(x, y, width, height)
    self.fightStationGuidePos = ccp(x + width * 0.5, y + height * 0.5)

    --坦克合成主坦克触摸区域
    x, y, width, height = G_getSpriteWorldPosAndSize(mainComposeAreaSp, 1)
    self.mainComposeTouchRect = CCRect(x, y, width, height)
    self.mainComposeGuidePos = ccp(x + width * 0.5, y + height * 0.5)

    --坦克合成副坦克触摸区域
    x, y, width, height = G_getSpriteWorldPosAndSize(subComposeAreaSp, 1)
    self.subComposeTouchRect = CCRect(x, y, width, height)
    self.subComposeGuidePos = ccp(x + width * 0.5, y + height * 0.5)

    self.petGridBg = G_addScale9Sp2(self.panelBg, ccp(self.bgSize.width * 0.5, self.bgSize.height - 360), "crazypet_kuang.png", CCRect(31, 31, 2, 2), CCSizeMake(503, 286), {anchorCcp = ccp(0.5, 1)})

    local markPosY, qualitySpPosY = G_getH(mainBg) - 190.5, G_getH(mainBg) - 140
    local markFontSize = G_getLS(20, 16)
    local mainMarkLb = G_addLb(mainBg, ccp(126, markPosY), getlocal("crazypet_mainmark"), markFontSize, {anchorCcp = ccp(0.5, 0.5)})
    local subMarkLb = G_addLb(mainBg, ccp(405, markPosY), getlocal("crazypet_submark"), markFontSize, {anchorCcp = ccp(0.5, 0.5)})

    self.petQualityDizuoTb = {}
    self.petQualityDizuoTb[1] = G_addSp3(mainBg, ccp(126, qualitySpPosY), "crazypet_gh_quality1.png", {anchorCcp = ccp(0.5, 0.5), visible = false})
    self.petQualityDizuoTb[2] = G_addSp3(mainBg, ccp(405, qualitySpPosY), "crazypet_gh_quality1.png", {anchorCcp = ccp(0.5, 0.5), visible = false})

    self.petLayer = CCLayer:create()
    self.petLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.petLayer, 3)

    self.touchLayer = CCLayer:create()
    self.touchLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.touchLayer, 5)

    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.touchLayer:registerScriptTouchHandler(tmpHandler, false, -(self.layerNum - 1) * 20 - 3, true)
    self.touchLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.touchLayer:setTouchEnabled(true)

    self.uiLayer = G_addNode(self.bgLayer, getCenterPoint(self.bgLayer), {anchorCcp = ccp(0.5, 0.5), size = self.bgSize, zorder = 6})

    if G_isZhCNorZhTW() then
        local composeRuleTipLb = G_addWrapLb2(self.uiLayer, ccp(sd_w * 0.5, sd_h - 70), getlocal("crazytank_pet_composerule"), G_getLS(18, 16), 540, {anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor = G_ColorYellowPro2})
    end
    --经验
    local expInfoBg = G_addScale9Sp2(self.uiLayer, ccp(38, sd_h - 70), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(80, 22), {anchorCcp = Anchor.MiddleLeft})

    local expIconSp = G_addSp3(expInfoBg, ccp(0, G_getH(expInfoBg) * 0.5), "crazypet_exp.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.3})

    self.expNumLb = G_addLb(expInfoBg, ccp(48, G_getH(expInfoBg) * 0.5), "", 20, {anchorCcp = Anchor.MiddleCenter})

    local gridBgWorldPos = self.panelBg:convertToWorldSpace(ccp(self.petGridBg:getPosition()))
    local nodePos = self.petLayer:convertToNodeSpace(gridBgWorldPos)

    self.petLeftNum, self.petmax = crazytankVoApi:getPetLeftGrid()
    self.petGrid = {}
    self.gridPosTb = {}
    local sx = G_getCenterSx(G_SW, 104, 4, 13)
    local sy = nodePos.y - 45.5
    for m = 1, 4 do
        for n = 1, 4 do
            local id = (m - 1) * 4 + n
            self.gridPosTb[id] = ccp(sx + (n - 1) * (104 + 13), sy)
            self:refreshPetInGrid(id)
        end
        sy = sy - 57 - 7
    end

    self:refreshCurrentPetInBattle()

    local priority, fontSize, fontWidth = -(self.layerNum - 1) * 20 - 5, G_getLS(18, 16), 120

    --合成
    local composeBtn, composeMenu = G_createBotton(self.panelBg, ccp(sd_w * 0.5 + 5.5, sd_h - 305), {}, "crazypet_compose_btn1.png", "crazypet_compose_btn2.png", "crazypet_compose_btn2.png", function (...)

        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 264 then
            crazyTankGuideMgr:hidingGuild()
        end

        if not self:isCanCompose() then
            do return end
        end

        crazytankVoApi:sockRequest("pet.petclose", {p1 = self.composeTb[1], p2 = self.composeTb[2]}, function (data)

            self:showComposeEffectLayer(data.petret, function (...)
                self.composeTb[2] = nil
                self:refreshAllPetsInGrid()
                self:refreshPetComposeView()
                self:refreshPoint()
                self:refreshExp()

                if data.reward then
                    local rewardList = FormatItem(data.reward)
                    G_takeReward(rewardList, data, true)
                end

                if data.petret == 1 then
                    G_showTipsDialog(getlocal("crazypet_compose_success"))

                    local pets = nil
                    if self.vo.pet and self.vo.pet.li then
                        pets = self.vo.pet.li
                    end
                    local pet = pets[self.composeTb[1]]
                    if pet and pet[1] then
                        crazytankVoApi:sendChatAnnouncement(2, {petId = pet[1]})
                    end
                else
                    G_showTipsDialog(getlocal("crazypet_compose_fail"))
                end

                self:closeComposeEffectLayer()

                self.isComposeing = false
                if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 261 then
                    crazyTankGuideMgr:displayGuild()
                    crazyTankGuideMgr:setGuideStepField(262, mainComposeAreaSp)
                    crazyTankGuideMgr:toNextStep()
                end
            end)
        end)

    end, 1, priority)

    self.composeBtn, self.composeMenu = composeBtn, composeMenu

    local composeBtnLbWidth, composeBtnStr, composeBtnLbFontSize = 150, getlocal("crazytank_pet_compose"), G_getLS(25, 16)
    local composeBtnLb = LabelTTFWrapWithOutline:create(composeBtnStr, composeBtnLbFontSize, true, G_ColorWhite, G_ColorBlack, CCSizeMake(composeBtnLbWidth, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
    composeBtnLb:setAnchorPoint(ccp(0.5, 0.5))
    composeBtnLb:setPosition(getCenterPoint(composeBtn))
    composeBtn:addChild(composeBtnLb)

    --升级
    -- local upgradeBtn, upgradeMenu = G_createBotton(self.uiLayer, ccp(453, sd_h - 815.5), {getlocal("upgradeBuild"), fontSize}, "crazypet_upgrade_btn1.png", "crazypet_upgrade_btn1.png", "crazypet_upgrade_btn1.png", function (...)

    --     local warpet = crazytankVoApi:getPetByGridId(0)
    --     if warpet and next(warpet) then --格子中有占位的宠物

    --         crazytankVoApi:showPetGrowupDialog(warpet, 0, false, true, self.layerNum + 1, function (...)

    --             self:refreshTouchedPet(0)
    --             self:refreshExp()

    --         end)
    --     end

    -- end, 1, priority)

    -- self.upgradeBtn, self.upgradeMenu = upgradeBtn, upgradeMenu

    -- self:refreshBtns()

    local flashBg1, flashBg2
    if not G_isOnlyCrazyTank() then
        flashBg1 = G_addSp3(self.panelBg, ccp(60, sd_h - 320), "crazypet_flashbg.png", {anchorCcp = ccp(0.5, 0)})    
    end
    flashBg2 = G_addSp3(self.panelBg, ccp(sd_w - 60, sd_h - 320), "crazypet_flashbg.png", {anchorCcp = ccp(0.5, 0)})

    --图鉴
    local handbookBtn, handbookMenu = G_createBotton(self.panelBg, ccp(G_getPx(flashBg2), G_getPy(flashBg2) + 35), nil, "crazypet_bookbtn.png", "crazypet_bookbtn.png", "crazypet_bookbtn.png", function (...)
        crazytankVoApi:openPetPicDialog(self.layerNum + 1)
    end, 1, priority)

    self.handbookBtn = handbookBtn

    local handbookLb = G_addWrapLb2(self.panelBg, ccp(G_getPx(handbookMenu), G_getPy(handbookMenu) - 40), getlocal("crazytank_pet_handbook"), fontSize, fontWidth, {anchorCcp = ccp(0.5, 1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})

    --属性关联
    if not G_isOnlyCrazyTank() then
        local sxglBtn, sxglMenu = G_createBotton(self.panelBg, ccp(G_getPx(flashBg1), G_getPy(flashBg1) + 35), nil, "crazypet_sxglbtn.png", "crazypet_sxglbtn.png", "crazypet_sxglbtn.png", function (...)

            if not G_checkGoMainBase() then
                do return end
            end
            
            local crazytankPetSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankPetSmallDialog")
            crazytankPetSmallDialog:showPetTanksxglDialog(self.layerNum + 1)

        end, 1, priority)

        local sxglLb = G_addWrapLb2(self.panelBg, ccp(G_getPx(sxglMenu), G_getPy(sxglMenu) - 40), getlocal("crazypet_tank_sxglTitle"), fontSize, fontWidth, {anchorCcp = ccp(0.5, 1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})
    end
    
    local peteggPosY = 118
    local peteggPriority = -(self.layerNum - 1) * 20 - 4
    local iconSize, numFontSize = 30, G_getLS(22, 22)
    local petopen = self.petcfg.petopen

    local lotteryPetPosTb = {ccp(self.bgSize.width * 0.5 - 168, peteggPosY), ccp(self.bgSize.width * 0.5 - 10, peteggPosY)}

    --普通抽奖
    self.customLotteryPetSp = G_addSp3(self.panelBg, lotteryPetPosTb[1], "crazypet_unkown1.png", {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

        if crazyTankGuideMgr.isGuiding then
            if crazyTankGuideMgr.curStep == 256 or crazyTankGuideMgr.curStep == 257 then
                crazyTankGuideMgr:hidingGuild()
            end
        end

        if not self:isPetGridCanUse() then 
            do return end
        end

        if self.isPetLotterying then
            self:petGainCallback()
            self.isPetLotterying = false
        end

        local eggid = 1

        local eggnum = crazytankVoApi:getPeteggNum(1)
        if eggnum > 0 then

            crazytankVoApi:sockRequest("pet.gain", {t = eggid}, function (...)
                self.isComposeing = true
                self:playPetLotteryAnim(eggid, function (...)
                    self:petGainCallback(eggid)
                end)

                if crazyTankGuideMgr.isGuiding then
                    crazyTankGuideMgr:displayGuild()
                    if crazyTankGuideMgr.curStep == 256 then
                        crazyTankGuideMgr:setGuideStepField(257, self.customLotteryPetSp)
                        crazyTankGuideMgr:toNextStep()
                    elseif crazyTankGuideMgr.curStep == 257 then
                        crazyTankGuideMgr:setGuideStepField(258)
                        crazyTankGuideMgr:setGuideStepField(259)
                        crazyTankGuideMgr:toNextStep()
                    end
                end
            end)
            do return end
        else
            if crazyTankGuideMgr.isGuiding then
                if crazyTankGuideMgr.curStep == 256 or crazyTankGuideMgr.curStep == 257 then
                    crazyTankGuideMgr:endNewGuid()
                end
            end
        end

        eggid = 2

        local petopen = self.petcfg.petopen
        local costNum, ownNum = petopen[eggid].costnum, 0
        local ownNum = crazytankVoApi:getB1()
        local costPropNameStr = getlocal("commonPropName_crazytank_p1")

        if ownNum < costNum then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {costPropNameStr}))
            do return end
        end

        local descTb = {getlocal("crazytank_petegg_buytip", {costNum, costPropNameStr, getlocal(string.format("crazypet_quality%d", petopen[eggid].ra))}), {nil, G_ColorGreen, nil, G_ColorGreen, nil, G_ColorGreen, nil}}

        local function petgain()
            crazytankVoApi:sockRequest("pet.gain", {t = eggid}, function (...)

                if petopen[eggid].cost == "b1" then
                    -- playerVoApi:setB1(crazytankVoApi:getB1() - costNum)
                    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                end
                self.isComposeing = true
                self:playPetLotteryAnim(eggid, function (...)
                    self:petGainCallback(eggid)
                end)
            end)
        end

        G_dailyConfirm("crazypet.eggbuy1", descTb, petgain, self.layerNum + 1,nil,"crazyTank")

    end, priority = peteggPriority, clickWait = true, scale = 1})

    self.customCostBg = G_addScale9Sp2(self.panelBg, ccp(lotteryPetPosTb[1].x, lotteryPetPosTb[1].y - 60), "crazypet_costbg.png", CCRect(22, 0, 2, 24), CCSizeMake(160, 24), {anchorCcp = Anchor.MiddleCenter})
    local customCostPic = "commonPropIcon_crazytank_p1.png"
    self.customCostSp = G_addSp3(self.customCostBg, ccp(0, 0), customCostPic, {anchorCcp = ccp(0, 0.5)})
    self.customCostSp:setScale(iconSize / G_getH(self.customCostSp))
    self.customCostLb = G_addLb(self.customCostBg, ccp(0, 0), petopen[2].costnum, numFontSize, {anchorCcp = ccp(0, 0.5)})

    local eggnum, isFreeMax = crazytankVoApi:getPeteggNum(1)

    self.freeEggNumBg = G_addSp3(self.panelBg, ccp(lotteryPetPosTb[1].x + 45, lotteryPetPosTb[1].y - 20), "crazypet_numbg.png", {anchorCcp = ccp(0.5, 0.5)})
    self.freeEggNumLb = G_addLb(self.freeEggNumBg, getCenterPoint(self.freeEggNumBg), eggnum, 16, {anchorCcp = ccp(0.5, 0.5)})
    self.freeAcquireTimeLb = G_addLb(self.panelBg, ccp(G_getPx(self.customCostBg), G_getPy(self.customCostBg) - 25), getlocal("crazytank_petegg_refreshtip"), 16, {anchorCcp = ccp(0.5, 0.5), fColor = G_ColorGreen})

    if isFreeMax then
        self.freeAcquireTimeLb:setVisible(false)
    else
        self.freeAcquireTimeLb:setVisible(true)
        local refresh_et = 0
        if self.vo.pet and self.vo.pet.ref and self.vo.pet.ref > 0 then
            refresh_et = self.vo.pet.ref + self.petcfg.petfree.ref
        end
        self.freeAcquireTimeLb:setString(getlocal("crazytank_petegg_refreshtip", {GetTimeStrForFleetSlot(refresh_et - base.serverTime)}))
    end

    --高级抽奖
    self.advanceLotteryPetSp = G_addSp3(self.panelBg, lotteryPetPosTb[2], "crazypet_unkown2.png", {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

        if not self:isPetGridCanUse() then 
            do return end
        end

        if self.isPetLotterying then
            self:petGainCallback()
            self.isPetLotterying = false
        end

        local eggid = 3
        local petopen = self.petcfg.petopen
        local costNum, ownNum = petopen[eggid].costnum, 0
        local ownNum = crazytankVoApi:getPropNum(petopen[eggid].cost)
        local costPropNameStr = getlocal(string.format("commonPropName_crazytank_%s", petopen[eggid].cost))

        if ownNum < costNum then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {costPropNameStr}))
            do return end
        end

        local descTb = {getlocal("crazytank_petegg_buytip2", {costNum, costPropNameStr, getlocal(string.format("crazypet_quality%d", petopen[eggid].ra))}), {nil, G_ColorGreen, nil, G_ColorGreen, nil, G_ColorGreen, nil}}
        local function petgain()
            crazytankVoApi:sockRequest("pet.gain", {t = eggid}, function (...)

                -- crazytankVoApi:consumeProp(petopen[eggid].cost, costNum)
                self.isComposeing = true
                self:playPetLotteryAnim(eggid, function (...)
                    self:petGainCallback(eggid)
                end)

            end)
        end

        G_dailyConfirm("crazypet.eggbuy2", descTb, petgain, self.layerNum + 1,nil,"crazyTank")

    end, priority = peteggPriority, clickWait = true, scale = 1})

    self.advanceCostBg = G_addScale9Sp2(self.panelBg, ccp(lotteryPetPosTb[2].x, lotteryPetPosTb[2].y - 60), "crazypet_costbg.png", CCRect(22, 0, 2, 24), CCSizeMake(120, 24), {anchorCcp = Anchor.MiddleCenter})
    local advanceCostPic = string.format("crazytank_%s.png", petopen[3].cost)
    self.advanceCostSp = G_addSp3(self.advanceCostBg, ccp(0, 0), advanceCostPic, {anchorCcp = ccp(0, 0.5)})
    self.advanceCostSp:setScale(iconSize / G_getH(self.advanceCostSp))
    self.advanceCostLb = G_addLb(self.advanceCostBg, ccp(0, 0), petopen[3].costnum, numFontSize, {anchorCcp = ccp(0, 0.5)})

    self:refreshPetLotteryCost()

    local mysteryRewardSp = G_addSp3(self.panelBg, ccp(sd_w * 0.5 - 140, sd_h - 350), "crazypet_shenmi.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

        local pet = self.vo.pet or {}
        local curPoint = pet.c or 0
        if curPoint < self.petcfg.petsnum[1] then
            G_showTipsDialog(getlocal("crazypet_point_lack"))
            do return end
        end

        if not self:isPetGridCanUse() then 
            do return end
        end

        crazytankVoApi:sockRequest("pet.patmerge", {}, function (data)

            if data.reward then
                local rewardList = crazytankVoApi:FormatItem(data.reward)
                G_takeReward(rewardList, data, true)
            end

            self:refreshAllPetsInGrid()
            self:refreshPoint()

        end)

    end, priority = -(self.layerNum - 1) * 20 - 5, clickWait = true})

    local pointProgressBg = G_addSp3(self.panelBg, ccp(sd_w * 0.5, G_getPy(mysteryRewardSp)), "crazypet_expbar_bg.png", {anchorCcp = Anchor.MiddleCenter})

    local pointProgressTimer = AddProgramTimer(pointProgressBg, ccp(0, 0), 24, 25, string.format("%d/%d", 0, 0), nil, "crazypet_expbar.png", 26, nil, nil, nil, nil, 18)
    pointProgressTimer:setAnchorPoint(Anchor.MiddleCenter)
    pointProgressTimer:setPosition(getCenterPoint(pointProgressBg))
    self.pointProgressTimer = pointProgressTimer
    self.pointProgressLb = tolua.cast(pointProgressTimer:getChildByTag(25), "CCLabelTTF")

    local realw = G_getW(mysteryRewardSp) + G_getW(pointProgressBg) + 5
    G_setP(mysteryRewardSp, ccp((sd_w - realw) * 0.5 + G_getW(mysteryRewardSp) * 0.5, G_getPy(mysteryRewardSp)))
    G_setP(pointProgressBg, ccp(G_getPx(mysteryRewardSp) + G_getW(mysteryRewardSp) * 0.5 + G_getW(pointProgressBg) * 0.5 + 5, G_getPy(pointProgressBg)))

    self.mysteryRewardSp = mysteryRewardSp

    self:refreshPoint()
    self:refreshExp()

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    --首充活动
    local _, firstAcFlag = crazytankVoApi:getPetFirstGiftData()
    if not firstAcFlag then
        local onClickFirst = function()
            crazytankVoApi:openPetFirstDialog(self.layerNum + 1)
        end
        local acBtn = G_createBotton(self.uiLayer, ccp(sd_w - 55, sd_h - 105), nil, "crazypet_ac_first_icon.png", "crazypet_ac_first_icon.png", "crazypet_ac_first_icon.png", onClickFirst, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))

        G_addWrapLb2(acBtn, ccp(G_getW(acBtn) * 0.5, 20), getlocal("crazytank_pet_acfirst"), G_getLS(18, 16), G_getW(acBtn) + 40,
        { zorder = 10, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    

        do --礼包上特效
            local anctionSp = G_addSp3(acBtn, getCenterPoint(acBtn), "acCrazytankMountFirst_iconEffect1.png", { anchorCcp = ccp(0.5, 0.5)})
            local sArr = CCArray:create()
            for kk = 1, 10 do
                local nameStr = "acCrazytankMountFirst_iconEffect"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                sArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(sArr)
            animation:setDelayPerUnit(0.1)
            anctionSp:runAction( CCRepeatForever:create(CCAnimate:create(animation) ) ) 
        end
    end

    local wc, gc, rc = G_ColorWhite, G_ColorGreen, G_ColorYellowPro
    --合成规则
    local infoBtn = G_addMenuInfo2(self.panelBg, self.layerNum, ccp(G_getPx(self.titleLb) + G_getW(self.titleLb) + 40, self.bgSize.height - 25), {}, nil, 0.8, G_getLS(22, 22), function ()

        local petsus = crazytankVoApi:getPetCfg().petsus
        local strTb, formatTb = {}, {}
        for k = 1, 13 do
            local args, format = {}, {}
            if k == 1 or k == 2 or k == 3 then
                format = {richFlag = true, richColor = {wc, gc, wc}}
            elseif k == 6 then
                format = {richFlag = true, richColor = {wc, gc, wc, gc, wc}}
            elseif k >= 8 and k <= 12 then
                args = {(petsus[k - 7] * 100) .. "%%"}
                format = {richFlag = true, richColor = {wc, gc, wc}}
            elseif k == 13 then
                format = {richFlag = true, richColor = {wc, rc, wc}}
            end
            table.insert(strTb, getlocal(string.format("crazypet_compose_rule%d", k), args))
            table.insert(formatTb, format)
        end
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("crazypet_compose_ruleTitle"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 4, zorder = 5})

    self.refreshListener = function(event, data)
        local edata = data or {}
        if edata.action == "exp.refresh" then
            self:refreshExp()
        elseif edata.action == "lotterycost.refresh" then
            self:refreshPetLotteryCost()
        elseif edata.action == "pet.petlock" then
            local isIn, composeIdx = self:isInCompose(edata.slotId)
            if isIn then
                self.composeTb[composeIdx] = nil
                self:refreshPetComposeView(composeIdx)
            end
            self:refreshTouchedPet(edata.slotId)
        else
            self:refreshAllPetsInGrid()
        end
    end
    eventDispatcher:addEventListener("crazytank.pet.refresh", self.refreshListener)

    --技能列表展示，用于查看所有技能详情
    -- local skillBtn, skillMenu = G_createBotton(self.panelBg, ccp(sd_w * 0.5 + 80, sd_h - 30), nil, "crazypet_bookbtn.png", "crazypet_bookbtn.png", "crazypet_bookbtn.png", function (...)
    --     local crazytankPetSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankPetSmallDialog")
    --     crazytankPetSmallDialog:showPetSkillListDialog(self.layerNum + 1)
    -- end, 0.85, priority)

    local jixiebi1 = self:createJixiebi1()
    jixiebi1:setAnchorPoint(ccp(0.5, 0))
    jixiebi1:setPosition(ccp(300, 95))
    self.panelBg:addChild(jixiebi1)
    self.jixiebi1 = jixiebi1
    local jixiebi2 = self:createJixiebi2()
    jixiebi2:setAnchorPoint(ccp(0.5, 0))
    jixiebi2:setPosition(ccp(210, 52))
    self.panelBg:addChild(jixiebi2)
    self.jixiebi2 = jixiebi2
    local jixiebi3 = self:createJixiebi3()
    jixiebi3:setAnchorPoint(ccp(0.5, 0))
    jixiebi3:setPosition(ccp(140, 105))
    self.panelBg:addChild(jixiebi3)
    self.jixiebi3 = jixiebi3
    local jixiebi4 = self:createJixiebi4()
    jixiebi4:setAnchorPoint(ccp(0.5, 0))
    jixiebi4:setPosition(ccp(75, 65))
    self.panelBg:addChild(jixiebi4)
    self.jixiebi4 = jixiebi4

    local statusBg = G_addScale9Sp2(self.uiLayer, ccp(435, lotteryPetPosTb[2].y - 60), "crazypet_costbg.png", CCRect(22, 0, 2, 24), CCSizeMake(120, 24), {anchorCcp = Anchor.MiddleCenter, zorder = 3})

    self.statusLb = G_addLb(statusBg, getCenterPoint(statusBg), getlocal("crazypet_infight_tip1"), G_getLS(22, 16), {anchorCcp = ccp(0.5, 0.5), fColor = G_ColorYellowPro2})

    self:refreshFightStationStatus()

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 255 then
        if crazytankVoApi:isHasPet() then
            crazyTankGuideMgr:endNewGuid()
        else
            crazyTankGuideMgr:setGuideStepField(256, self.customLotteryPetSp)
            crazyTankGuideMgr:toNextStep()
            self.haveGuide = true
        end
    end

    self.guideStepListener = function(event, data)
        if data and data.step and data.step == 259 then --主位置
            local gridSp = self.petGrid[1]
            local beginPos = gridSp:getParent():convertToWorldSpace(ccp(gridSp:getPosition()))
            self:playFingerAction(beginPos, self.mainComposeGuidePos)
        elseif data and data.step and data.step == 260 then
            local gridSp = self.petGrid[2]
            if ( self.composeTb[1] and self.composeTb[1] == 1) or (self.composeTb[2] and self.composeTb[2] == 1) then
                gridSp = self.petGrid[2]
            else
                gridSp = self.petGrid[1]
            end

            local beginPos = gridSp:getParent():convertToWorldSpace(ccp(gridSp:getPosition()))
            self:playFingerAction(beginPos, self.subComposeGuidePos)
        end
    end
    eventDispatcher:addEventListener("crazytank.guide.pet", self.guideStepListener)
end

function crazytankPetMainDialog:playFingerAction(beginPos, endPos)
    self:removeFingerAction()
    local fingerSp = G_addSp3(sceneGame, beginPos, "guidFingerClick1.png", {zorder = self.layerNum, anchorCcp = ccp(0.4, 0.9)})
    local seq = CCSequence:createWithTwoActions(CCMoveTo:create(1, endPos), CCCallFunc:create(function()
        fingerSp:setPosition(beginPos)
    end))
    fingerSp:runAction(CCRepeatForever:create(seq))

    self.fingerSp = fingerSp
end

function crazytankPetMainDialog:removeFingerAction()
    if self.fingerSp then
        self.fingerSp:removeFromParentAndCleanup(true)
    end
    self.fingerSp = nil
end

function crazytankPetMainDialog:refreshPetInGrid(id)
    self.pets = nil
    if self.vo.pet and self.vo.pet.li then
        self.pets = self.vo.pet.li
    end

    local petGridSp = self.petGrid[id]
    if petGridSp and tolua.cast(petGridSp, "CCSprite") then
        if petGridSp.petview and tolua.cast(petGridSp.petview, "CCNode") then
            petGridSp.petview:removeFromParentAndCleanup(true)
            petGridSp.petview = nil
        end
        if petGridSp.petinfoview and tolua.cast(petGridSp.petinfoview, "CCNode") then
            petGridSp.petinfoview:removeFromParentAndCleanup(true)
            petGridSp.petinfoview = nil
        end
        petGridSp:removeFromParentAndCleanup(true)
        petGridSp = nil
        self.petGrid[id] = nil
    end

    if id <= self.petmax then --已解锁的槽位
        if self.pets and self.pets[id] and next(self.pets[id]) then
            local petId, level = self.pets[id][1], self.pets[id][2]
            local tankId = self.petcfg.petlist[petId].id
            local ra = self.petcfg.petlist[petId].ra

            petGridSp = G_addSp3(self.petLayer, self.gridPosTb[id], string.format("crazypet_dk_quality%d.png", self.petcfg.petlist[petId].ra), {anchorCcp = ccp(0.5, 0.5)})

            local petview = G_addNode(self.petLayer, self.gridPosTb[id], {anchorCcp = ccp(0.5, 0.5), size = CCSizeMake(G_getW(petGridSp, true), G_getH(petGridSp, true))})
            local petIconSp = G_addSp3(petview, getCenterPoint(petview), string.format("cttank_icon_t%d.png", tankId), {anchorCcp = ccp(0.5, 0.5)})
            petIconSp:setScale(57 / G_getH(petIconSp))

            petGridSp.petview = petview

            local petinfoview = G_addNode(self.petLayer, self.gridPosTb[id], {anchorCcp = ccp(0.5, 0.5), size = CCSizeMake(G_getW(petGridSp, true), G_getH(petGridSp, true))})

            petGridSp.petinfoview = petinfoview

            --宠物合成锁定
            if self.pets[id][5] == 1 then
                local lockSp = G_addSp3(petinfoview, ccp(0, 0), "crazypet_lock.png", {anchorCcp = ccp(0.5, 0.5), scale = 1})
                G_setP(lockSp, ccp(G_getW(petinfoview) - G_getW(lockSp, true) * 0.5 + 8, G_getH(petinfoview) - G_getH(lockSp, true) * 0.5))
            end

            local qualityBg = G_addSp3(petinfoview, ccp(10, G_getH(petinfoview) - 6), string.format("crazypet_jb_quality%d.png", ra), {anchorCcp = ccp(0.5, 0.5)})
            local qualityIconSp = G_addSp3(qualityBg, getCenterPoint(qualityBg), string.format("crazypet_zimu_quality%d.png", ra), {anchorCcp = ccp(0.5, 0.5), scale = 0.9})

            --已被选中等待合成
            if (self.composeTb[1] == id) or (self.composeTb[2] == id) then
                local bg = G_addScale9Sp2(petinfoview, getCenterPoint(petinfoview), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(petGridSp), 20), {anchorCcp = Anchor.MiddleCenter, opacity = 255 * 0.7, zorder = 2})
                local lb = G_addWrapLb2(bg, getCenterPoint(bg), getlocal("crazytank_pet_hasselected"), G_getLS(16, 16), G_getW(bg), {anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor = G_ColorGreen})
            end

            G_addLb(petinfoview, ccp(G_getW(petinfoview) * 0.5, 10), getlocal("fightLevel", {level}), 20, {anchorCcp = ccp(0.5, 0.5)})
        else
            petGridSp = G_addSp3(self.petLayer, self.gridPosTb[id], "crazypet_dk_null.png", {anchorCcp = ccp(0.5, 0.5)})
        end
    else --格子没有解锁
        petGridSp = G_addSp3(self.petLayer, self.gridPosTb[id], "crazypet_dk_null.png", {anchorCcp = ccp(0.5, 0.5)})
        petGridSp.lockSp = G_addSp3(petGridSp, ccp(G_getW(petGridSp) * 0.5 + 5, G_getH(petGridSp) * 0.5), "crazypet_lock.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

            local ownNum = crazytankVoApi:getB1()
            local costNum = self.petcfg.petpos.costnum
            local costPropNameStr = getlocal("commonPropName_crazytank_p1")
            local descTb = {getlocal("crazytank_petgrid_buytip", {costNum, costPropNameStr}), {nil, G_ColorGreen, nil, G_ColorGreen, nil, G_ColorGreen, nil}}
            G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), descTb, false, function ()

                if ownNum < costNum then
                    G_showTipsDialog(getlocal("crazytank_material_notenough", {costPropNameStr}))
                    do return end
                end

                crazytankVoApi:sockRequest("pet.opencell", {}, function (...)

                    self:refreshCurrentPetInBattle()

                    local _, max = crazytankVoApi:getPetLeftGrid()

                    self.petLeftNum, self.petmax = crazytankVoApi:getPetLeftGrid()

                    if self.petmax >= crazytankVoApi:getPetCfg().petpos.maxpos then
                        G_showTipsDialog(getlocal("crazytank_petgrid_notenough2"))
                    end

                    self:refreshPetInGrid(self.petmax)

                    -- playerVoApi:setB1(crazytankVoApi:getB1() - costNum)

                    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

                end)

            end,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,"crazyTank")

        end, priority = -(self.layerNum - 1) * 20 - 5, scale = 1.5, clickWait = true})
    end

    self.petGrid[id] = petGridSp
end

function crazytankPetMainDialog:refreshAllPetsInGrid()
    local id = 0
    for m = 1, 4 do
        for n = 1, 4 do
            id = (m - 1) * 4 + n
            self:refreshPetInGrid(id)
        end
    end
end

function crazytankPetMainDialog:refreshCurrentPetInBattle()
    if self.selectedPetview and tolua.cast(self.selectedPetview, "CCSprite") then
        self.selectedPetview:removeFromParentAndCleanup(true)
        self.selectedPetview = nil

        self.fightPetInfoView:removeFromParentAndCleanup(true)
        self.fightPetInfoView = nil
    end
    local rect = self.fightStationTouchRect
    local x, y, width, height = rect.origin.x, rect.origin.y, rect.size.width, rect.size.height
    local pet = crazytankVoApi:getCurrentPet()
    local petId, level, exp, stationId, isLock = pet[1], pet[2], pet[3], pet[4], pet[5]
    if petId then
        local petview = G_addNode(self.petLayer, ccp(x + width * 0.5, y + height * 0.5), {anchorCcp = ccp(0.5, 0.5), size = CCSizeMake(width, height)})

        local tankId = self.petcfg.petlist[petId].id
        local petIconSp = G_addSp3(petview, getCenterPoint(petview), string.format("cttank_icon_t%d.png", tankId), {anchorCcp = ccp(0.5, 0.5), noTouch = true})

        self.selectedPetview = petview

        self.fightPetInfoView = CCNode:create()
        self.fightPetInfoView:setPosition(ccp(x + width * 0.5, y + height * 0.5))
        self.petLayer:addChild(self.fightPetInfoView)

        local fightStationInfoBg = G_addSp3(self.fightPetInfoView, ccp(80, -15), string.format("crazypet_stationbg%d.png", stationId), {anchorCcp = ccp(0.5, 0.5), noTouch = true})
        G_addLb(fightStationInfoBg, getCenterPoint(fightStationInfoBg), getlocal(string.format("crazytank_pet_station%d", stationId)), G_getLS(18, 18), {anchorCcp = ccp(0.5, 0.5)})

        local ra = self.petcfg.petlist[petId].ra
        local infoBg = G_addSp3(self.fightPetInfoView, ccp(-width * 0.5, 65), "crazypet_qualitybg.png", {anchorCcp = ccp(0, 0.5)})
        local qualitySp = G_addSp3(infoBg, ccp(18, 20), string.format("crazypet_zimu_quality%d.png", ra), {anchorCcp = ccp(0.5, 0.5), scale = 1})
        local petLevelLb = G_addLb(infoBg, ccp(45, 20), getlocal("fightLevel", {level}), G_getLS(22, 22), {anchorCcp = ccp(0, 0.5)})
    end

    -- self:refreshBtns()
    self:refreshFightStationStatus()
end

function crazytankPetMainDialog:refreshPetComposeView(composeIdx)
    self.pets = nil
    if self.vo.pet and self.vo.pet.li then
        self.pets = self.vo.pet.li
    end
    for k = 1, 2 do
        if (composeIdx and k == composeIdx) or (not composeIdx) then
            local petview = self.composePetTb[k]
            if petview and tolua.cast(petview, "CCNode") then
                petview:removeFromParentAndCleanup(true)
                self.composePetTb[k] = nil
            end

            local petQualityDizuoSp = self.petQualityDizuoTb[k]

            local id = self.composeTb[k]

            if id ~= nil and self.pets[id] and self.pets[id][1] then
                local rect = (k == 1) and self.mainComposeTouchRect or self.subComposeTouchRect
                local x, y, width, height = rect.origin.x, rect.origin.y, rect.size.width, rect.size.height

                local petId, level = self.pets[id][1], self.pets[id][2]
                local tankId = self.petcfg.petlist[petId].id
                local ra = self.petcfg.petlist[petId].ra

                petview = G_addNode(self.petLayer, ccp(x + width * 0.5, y + height * 0.5), {anchorCcp = ccp(0.5, 0.5)})

                petview.petIconSp = G_addSp3(petview, getCenterPoint(petview), string.format("cttank_icon_t%d.png", tankId), {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

                    local id = self.composeTb[k]
                    self.composeTb[k] = nil
                    self:refreshPetComposeView()
                    self:refreshPetInGrid(id)

                    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 262 then
                        crazyTankGuideMgr:setGuideStepField(263)
                        crazyTankGuideMgr:toNextStep()
                        self.guide263Step = true
                        --播放
                        local pedId = nil
                        if self.pets[1][1] then
                            pedId = 1
                        else
                            pedId = 2
                        end
                        local gridSp = self.petGrid[pedId]
                        local beginPos = gridSp:getParent():convertToWorldSpace(ccp(gridSp:getPosition()))
                        self:playFingerAction(beginPos, self.fightStationGuidePos)
                    end

                end, priority = -(self.layerNum - 1) * 20 - 4, clickWait = true})

                self.composePetTb[k] = petview

                local infoBg = G_addSp3(petview, ccp(-width * 0.5, height * 0.5 + 30), "crazypet_qualitybg.png", {anchorCcp = ccp(0, 0.5)})
                local qualitySp = G_addSp3(infoBg, ccp(18, 20), string.format("crazypet_zimu_quality%d.png", ra), {anchorCcp = ccp(0.5, 0.5), scale = 1})
                local petLevelLb = G_addLb(infoBg, ccp(45, 20), getlocal("fightLevel", {level}), G_getLS(22, 22), {anchorCcp = ccp(0, 0.5)})

                if petQualityDizuoSp and tolua.cast(petQualityDizuoSp, "CCSprite") then
                    petQualityDizuoSp:setVisible(true)
                    petQualityDizuoSp:setOpacity(255)
                    petQualityDizuoSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("crazypet_gh_quality%d.png", ra)))
                end
            else
                local petQualityDizuoSp = self.petQualityDizuoTb[k]
                if petQualityDizuoSp and tolua.cast(petQualityDizuoSp, "CCSprite") then
                    petQualityDizuoSp:setVisible(false)
                end
            end
        end
    end
end

function crazytankPetMainDialog:refreshPetLotteryCost()
    local petopen = self.petcfg.petopen

    local realw, ownNum, costNum = 0, 0, 0

    ownNum, costNum = crazytankVoApi:getB1(), petopen[2].costnum

    self.customCostLb:setString(petopen[2].costnum)

    realw = G_getW(self.customCostSp, true) + G_getW(self.customCostLb) + 5
    G_setP(self.customCostSp, ccp(G_getW(self.customCostBg) * 0.5 - realw * 0.5, G_getH(self.customCostBg) * 0.5))
    G_setP(self.customCostLb, ccp(G_getPx(self.customCostSp) + G_getW(self.customCostSp, true) + 5, G_getPy(self.customCostSp)))

    if ownNum < costNum then
        self.customCostLb:setColor(G_ColorRed)
    else
        self.customCostLb:setColor(G_ColorWhite)
    end

    ownNum, costNum = crazytankVoApi:getPropNum(petopen[3].cost), petopen[3].costnum

    self.advanceCostLb:setString(string.format("%d/%d", ownNum, petopen[3].costnum))

    realw = G_getW(self.advanceCostSp, true) + G_getW(self.advanceCostLb) + 5
    G_setP(self.advanceCostSp, ccp(G_getW(self.advanceCostBg) * 0.5 - realw * 0.5, G_getH(self.advanceCostBg) * 0.5))
    G_setP(self.advanceCostLb, ccp(G_getPx(self.advanceCostSp) + G_getW(self.advanceCostSp, true) + 5, G_getPy(self.advanceCostSp)))

    if ownNum < costNum then
        self.advanceCostLb:setColor(G_ColorRed)
    else
        self.advanceCostLb:setColor(G_ColorWhite)
    end
end

function crazytankPetMainDialog:refreshPoint()
    if self.pointProgressTimer and self.pointProgressLb then
        local pet = self.vo.pet or {}
        local curPoint, needPoint = pet.c or 0, self.petcfg.petsnum[1]
        self.pointProgressTimer:setPercentage(curPoint / needPoint * 100)
        self.pointProgressLb:setString(string.format("%d/%d", curPoint, needPoint))
        if curPoint >= needPoint then
            if not self.mysteryUnkownEffectSp or not tolua.cast(self.mysteryUnkownEffectSp, "CCSprite") then
                self.mysteryUnkownEffectSp = G_addSp3(self.mysteryRewardSp, getCenterPoint(self.mysteryRewardSp), "pet_shenmi_frame1.png", {anchorCcp = ccp(0.5, 0.5)})
                G_playFrame(self.mysteryUnkownEffectSp, {frmn = 10, perdelay = 0.1, frname = "pet_shenmi_frame", forever = {0}})
            end
        else
            if self.mysteryUnkownEffectSp and tolua.cast(self.mysteryUnkownEffectSp, "CCSprite") then
                self.mysteryUnkownEffectSp:stopAllActions()
                self.mysteryUnkownEffectSp:removeFromParentAndCleanup(true)
                self.mysteryUnkownEffectSp = nil
            end
        end
    end
end

function crazytankPetMainDialog:refreshExp()
    local pet = self.vo.pet
    if self.expNumLb and tolua.cast(self.expNumLb, "CCLabelTTF") then
        self.expNumLb:setString(pet.exp or 0)
    end
end

function crazytankPetMainDialog:refreshBtns()
    -- if self.upgradeBtn then
    --     local pet = crazytankVoApi:getCurrentPet()
    --     if pet and pet[1] and pet[1] > 0 then
    --         self.upgradeBtn:setEnabled(true)
    --     else
    --         self.upgradeBtn:setEnabled(false)
    --     end
    -- end
end

function crazytankPetMainDialog:refreshFightStationStatus()
    if self.statusLb and tolua.cast(self.statusLb, "CCLabelTTF") then
        local pet = crazytankVoApi:getCurrentPet()
        if pet and pet[1] then
            self.statusLb:setString(getlocal("crazypet_infight_tip2"))
        else
            self.statusLb:setString(getlocal("crazypet_infight_tip1"))
        end
    end
end

function crazytankPetMainDialog:petGainCallback(eggid)
    self:refreshCurrentPetInBattle()
    self:refreshAllPetsInGrid()
    self:refreshPetLotteryCost()
    if self.freeEggNumLb and tolua.cast(self.freeEggNumLb, "CCLabelTTF") then
        local eggnum, isFreeMax = crazytankVoApi:getPeteggNum(1)
        self.freeEggNumLb:setString(eggnum)
    end
    self.isComposeing = false
end

function crazytankPetMainDialog:touchEvent(fn, x, y, touch)
    if self.isComposeing == true then
        do return end
    end
    if fn == "began" then
        if type(self.touchArr) ~= "table" then
            self.touchArr = {}
        end
        if self.touchEnable == false or SizeOfTable(self.touchArr) >= 1 or self.touchRect:containsPoint(ccp(x, y)) == false then
            return 0
        end

        local flag, gridId = self:isHasPetGridTouched(x, y)
        if not flag then
            return 0
        end

        if gridId == 0 then
            local pet = crazytankVoApi:getCurrentPet()
            if (not pet) or (not next(pet)) or pet[1] == 0 then
                return 0
            end
        end

        if gridId > 0 and (not self:isHasPet(gridId)) then
            return 0
        end

        self.touchedGridId = gridId
        if gridId == 0 then
            self.touchedPetview = self.selectedPetview
        elseif gridId > 0 then
            self.touchedPetview = tolua.cast(self.petGrid[gridId].petview, "CCSprite")
        end

        if (not self.touchedPetview) and (not tolua.cast(self.touchedPetview, "CCSprite")) then
            return 0
        end

        self.isMoved = false
        self.touchArr[touch] = touch
        local touchIndex = 0
        for k, v in pairs(self.touchArr) do
            local temTouch = tolua.cast(v, "CCTouch")
            if self and temTouch then
                if touchIndex == 0 then
                    self.firstOldPos = CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                    self.secondOldPos = CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
            end
            touchIndex = touchIndex + 1
        end
        if touchIndex == 1 then
            self.secondOldPos = nil
            self.lastTouchDownPoint = self.firstOldPos
        end
        if SizeOfTable(self.touchArr) > 1 then
            self.multTouch = true
        else
            self.multTouch = false
        end
        return 1
    elseif fn == "moved" then
        if self.touchEnable == false then
            do
                return
            end
        end

        self.isMoved = true
        if self.multTouch == true then --双点触摸

        else --单点触摸
            local curPos = CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos = ccpSub(curPos, self.firstOldPos)
            -- 部分安卓设备可能存在灵敏度问题
            local moveDisTmp = ccpSub(curPos, self.lastTouchDownPoint)
            if G_isIOS() == false then
                if (math.abs(moveDisTmp.y) + math.abs(moveDisTmp.x)) < 13 then
                    self.isMoved = false
                    do return end
                end
            else
                if (math.abs(moveDisTmp.y) + math.abs(moveDisTmp.x)) < 30 then
                    self.isMoved = false
                    do return end
                end
            end
            local tmpPos = ccpAdd(ccp(G_getPx(self.touchedPetview), G_getPy(self.touchedPetview)), ccp(moveDisPos.x, moveDisPos.y))
            self.touchedPetview:setPosition(tmpPos)

            self.firstOldPos = curPos

            if self.isMoving == false then
                self.petLayer:reorderChild(self.touchedPetview, 3)
            end
            self.isMoving = true
        end
    elseif fn == "ended" then
        if self.touchEnable == false then
            do return end
        end
        self:removeFingerAction()
        if self.touchArr[touch] ~= nil then
            self.touchArr[touch] = nil
            local touchIndex = 0
            for k, v in pairs(self.touchArr) do
                if touchIndex == 0 then
                    self.firstOldPos = CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                    self.secondOldPos = CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex = touchIndex + 1
            end
            if touchIndex == 1 then
                self.secondOldPos = nil
            end
            if SizeOfTable(self.touchArr) > 1 then
                self.multTouch = true
            else
                self.multTouch = false
            end
        end
        if self.isMoving == true then
            self.isMoving = false
            local px, py = G_getPx(self.touchedPetview), G_getPy(self.touchedPetview)
            local flag, targetGridId = self:isHasPetGridTouched(px, py)
            -- print("flag, touchedGridId, targetGridId ==== ", flag, self.touchedGridId, targetGridId)
            if flag then
                if targetGridId ~= self.touchedGridId then
                    if self.touchedGridId > 0 and self:isHasPet(self.touchedGridId) and (targetGridId == self.mainComposeId or targetGridId == self.subComposeId) then
                        local slotid1, slotid2 = self.composeTb[1], self.composeTb[2]
                        if not self.isComposeing and self:checkPetCompose(self.touchedGridId, targetGridId) then
                            self:refreshTouchedPet(targetGridId)
                            if slotid1 then
                                self:refreshTouchedPet(slotid1)
                            end
                            if slotid2 then
                                self:refreshTouchedPet(slotid2)
                            end

                            if self.haveGuide then
                                local guideMergeFunc = function()
                                    if self.composeTb[1] and self.composeTb[2] then
                                        --合成
                                        crazyTankGuideMgr:setGuideStepField(261, self.composeBtn)
                                        crazyTankGuideMgr:showGuide(261)
                                        self.haveGuide = nil
                                        self.guide259Step = nil
                                        self.guide260Step = nil                                        
                                    end
                                end
                                if self:isMainComposeId(targetGridId) then
                                    self.guide259Step = true

                                    if self.guide259Step and not self.guide260Step then
                                        --开启 260 引导
                                        crazyTankGuideMgr:setGuideStepField(260)
                                        crazyTankGuideMgr:showGuide(260)
                                    else
                                        guideMergeFunc()
                                    end
                                end

                                if self:isSubComposeId(targetGridId) then
                                    self.guide260Step = true

                                    guideMergeFunc()
                                end
                            end
                        end
                        self:refreshTouchedPet(self.touchedGridId)
                    elseif self.touchedGridId > 0 and targetGridId > 0 and self:isHasPet(self.touchedGridId) and self:isHasPet(targetGridId) then
                        self:refreshTouchedPet(self.touchedGridId)
                        self:refreshTouchedPet(targetGridId)
                    elseif not self:isComposeGridId(self.touchedGridId) and not self:isComposeGridId(targetGridId) then
                        if targetGridId > 0 and not crazytankVoApi:isPetGridUnlock(targetGridId) then
                            self:refreshTouchedPet(self.touchedGridId)
                        elseif (self.touchedGridId == 0 and targetGridId > 0 and self:isInCompose(targetGridId)) or (self.touchedGridId > 0 and targetGridId == 0 and self:isInCompose(self.touchedGridId)) then
                            self:refreshTouchedPet(self.touchedGridId)
                            G_showTipsDialog(getlocal("crazypet_compose_hasincompose2"))
                        else
                            self:updatePetInBattle(self.touchedGridId, targetGridId, function (...)
                                self:resetComposeSelected(self.touchedGridId, targetGridId)
                                self:refreshTouchedPet(self.touchedGridId)
                                self:refreshTouchedPet(targetGridId)

                                if self.touchedGridId > 0 and targetGridId == 0 then
                                    if self.guide263Step then
                                        self.guide263Step = nil
                                        crazyTankGuideMgr:setGuideStepField(264, self.fightStationAreaSp)
                                        crazyTankGuideMgr:showGuide(264)
                                    end
                                end
                            end)
                        end
                    else
                        self:refreshTouchedPet(self.touchedGridId)
                    end
                else
                    self:refreshTouchedPet(targetGridId)
                end
            else
                self:refreshTouchedPet(self.touchedGridId)
                if targetGridId ~= nil then
                    self:refreshTouchedPet(targetGridId)
                end
            end
        else
            --PlayEffect(audioCfg.mouseClick)
            self:petTouchedHandle(self.touchedGridId)
        end
    else
        self:clearTouchData()
    end
end

function crazytankPetMainDialog:clearTouchData()
    self.touchedGridId = nil
    self.isMoved = false
    self.isMoving = false
    self.multTouch = false
    self.firstOldPos = nil
    self.secondOldPos = nil
    self.lastTouchDownPoint = nil
    self.touchedPetview = nil
    self.touchArr = nil
    self.touchArr = {}
end

--当前触摸点是否在已解锁的宠物格中
function crazytankPetMainDialog:isHasPetGridTouched(x, y)
    if self.fightStationTouchRect:containsPoint(ccp(x, y)) == true then
        return true, 0
    end

    if self.mainComposeTouchRect:containsPoint(ccp(x, y)) == true then
        return true, self.mainComposeId
    end

    if self.subComposeTouchRect:containsPoint(ccp(x, y)) == true then
        return true, self.subComposeId
    end

    for k, v in pairs(self.petGrid) do
        local petGridSp = tolua.cast(self.petGrid[k], "CCSprite")
        if petGridSp then
            px, py = G_getPx(petGridSp), G_getPy(petGridSp)
            pw, ph = G_getW(petGridSp, true), G_getH(petGridSp, true)
            rect = CCRect(px - pw * 0.5, py - ph * 0.5, pw, ph)
            if rect:containsPoint(ccp(x, y)) == true then
                return true, k
            end
        end
    end

    return false
end

--设置宠物上阵，下阵
function crazytankPetMainDialog:updatePetInBattle(p, w, callback)
    crazytankVoApi:sockRequest("pet.petgowar", {p = p, w = w}, function (...)

        if callback and type(callback) == "function" then
            callback()
        end

        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "otherfunc.refresh"})
        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "attributes"})

    end)
end

function crazytankPetMainDialog:refreshTouchedPet(id)
    if id == 0 then
        self:refreshCurrentPetInBattle()
    elseif self:isComposeGridId(id) then
        self:refreshPetComposeView()
    else
        self:refreshPetInGrid(id)
    end
end

function crazytankPetMainDialog:petTouchedHandle(id)
    if id == 0 then
        local pet = crazytankVoApi:getPetByGridId(id)
        crazytankVoApi:showPetGrowupDialog(pet, id, false, true, self.layerNum + 1, function (...)

            self:refreshTouchedPet(id)
            self:refreshExp()

        end)
        do return end
    end
    if self.pets and self.pets[id] then
        if self.pets[id][1] then --格子中有占位的宠物
            local pet = crazytankVoApi:getPetByGridId(id)
            crazytankVoApi:showPetGrowupDialog(pet, id, false, true, self.layerNum + 1, function (...)

                self:refreshTouchedPet(id)
                self:refreshExp()

            end)
        end
    end
end

function crazytankPetMainDialog:isHasPet(id)
    if self.pets and self.pets and self.pets[id] and self.pets[id][1] then
        return true
    end
    return false
end

function crazytankPetMainDialog:isComposeGridId(id)
    if id == self.mainComposeId or id == self.subComposeId then
        return true
    end
end

function crazytankPetMainDialog:isInCompose(id)
    if id == self.composeTb[1] then
        return true, 1
    elseif id == self.composeTb[2] then
        return true, 2
    end
    return false
end

function crazytankPetMainDialog:isMainComposeId(id)
    if id == self.mainComposeId then
        return true
    end
    return false
end

function crazytankPetMainDialog:isSubComposeId(id)
    if id == self.subComposeId then
        return true
    end
    return false
end

function crazytankPetMainDialog:resetComposeSelected(id, targetId)
    for k, v in pairs(self.composeTb) do
        if v == id then
            self.composeTb[k] = targetId
        end
    end
end

function crazytankPetMainDialog:checkPetCompose(id, targetId)
    if not self:isHasPet(id) then
        do return end
    end

    local petId = self.pets[id][1]

    --高品质宠物无法合成
    local ra = self.petcfg.petlist[petId].ra
    if ra >= 6 then
        G_showTipsDialog(getlocal("crazypet_compose_advancenot"))
        return false
    end

    if self:isInCompose(id) then
        G_showTipsDialog(getlocal("crazypet_compose_hasincompose"))
        return false
    end

    --是否锁定合成
    local isLockCompose = self.pets[id][5]
    if isLockCompose == 1 then
        G_showTipsDialog(getlocal("crazytank_pet_lock"))
        return false
    end

    if targetId == self.mainComposeId then
        local slotid2 = self.composeTb[2]
        if slotid2 then
            local petId = self.pets[slotid2][1]
            if ra ~= self.petcfg.petlist[petId].ra then --跟主副宠物品质不同不能选
                G_showTipsDialog(getlocal("crazypet_compose_illegal"))
                return false
            end
        end
        self.composeTb[1] = id
    elseif targetId == self.subComposeId then
        local slotid1 = self.composeTb[1]
        if slotid1 then
            local petId = self.pets[slotid1][1]
            if ra ~= self.petcfg.petlist[petId].ra then --跟主副宠物品质不同不能选
                G_showTipsDialog(getlocal("crazypet_compose_illegal"))
                return false
            end
        end
        self.composeTb[2] = id
    end

    return true
end

function crazytankPetMainDialog:isCanCompose()
    if (not self.composeTb[1]) or (not self.composeTb[2]) then
        G_showTipsDialog(getlocal("crazytank_pet_compose_error"))
        return false
    end

    if self.composeTb[1] == self.composeTb[2] then
        return false
    end

    for k, v in pairs(self.composeTb) do
        local petId, isLockCompose = self.pets[v][1], self.pets[v][5]
        local ra = self.petcfg.petlist[petId].ra
        --高品质宠物无法合成
        if ra >= 6 then
            G_showTipsDialog(getlocal("crazypet_compose_advancenot"))
            return false
        end
        --是否锁定合成
        if isLockCompose == 1 then
            G_showTipsDialog(getlocal("crazypet_compose_haslock"))
            return false
        end
    end

    return true
end

function crazytankPetMainDialog:refreshRedTip( )
    --图鉴红点
    local isHasPetPic = crazytankVoApi:getPetPicRedPointTipSpType()
    if self.handbookBtn then
        local petPicRed = self.redpointTb["petPic"]
        if isHasPetPic then
            if petPicRed and tolua.cast(petPicRed, "CCSprite") then
                petPicRed:setVisible(true)
            else
                petPicRed = G_addSp3(self.handbookBtn,ccp(45,30), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
                self.redpointTb["petPic"] = petPicRed
            end
        else
            if petPicRed and tolua.cast(petPicRed, "CCSprite") then
                petPicRed:setVisible(false)
            end
        end
    end
end

function crazytankPetMainDialog:tick()
    if self.freeAcquireTimeLb and tolua.cast(self.freeAcquireTimeLb, "CCLabelTTF") and self.freeEggNumLb and tolua.cast(self.freeEggNumLb, "CCLabelTTF") then
        local eggnum, isFreeMax = crazytankVoApi:getPeteggNum(1)
        self.freeEggNumLb:setString(eggnum)
        if isFreeMax then
            self.freeAcquireTimeLb:setVisible(false)
        else
            self.freeAcquireTimeLb:setVisible(true)
            local refresh_et = 0
            if self.vo.pet and self.vo.pet.ref and self.vo.pet.ref > 0 then
                refresh_et = self.vo.pet.ref + self.petcfg.petfree.ref
            end
            if refresh_et <= base.serverTime then
                self.vo.pet.ref = base.serverTime

                crazytankVoApi:sockRequest("pet.entry", {}, function (...)
                    self:tick()
                end)
            end
            self.freeAcquireTimeLb:setString(getlocal("crazytank_petegg_refreshtip", {GetTimeStrForFleetSlot(refresh_et - base.serverTime)}))
        end
    end
    
    self:refreshRedTip()
end
--SimpleAudioEngine:sharedEngine():stopEffect(soundId)
function crazytankPetMainDialog:showComposeEffectLayer(ret, callback, layerNum)
    --PlayEffect(audioCrazypetCfg.tankCompose)
    self:closeComposeEffectLayer()
    self.composeEffectLayer = CCLayer:create()
    self.composeEffectLayer:setTouchEnabled(true)
    self.composeEffectLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 9999)
    self.composeEffectLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.composeEffectLayer, 5)

    self.isComposeing = true

    local clipperNodeSize = CCSizeMake(525, self.bgSize.height - 52)
    local clipperNode = CCClippingNode:create()
    local stencil = CCDrawNode:getAPolygon(clipperNodeSize, 1, 1)
    stencil:setPosition(0, 0)
    clipperNode:setStencil(stencil)

    clipperNode:setAnchorPoint(ccp(0.5, 0.5))
    clipperNode:setContentSize(clipperNodeSize)
    clipperNode:setPosition(ccp(G_SW * 0.5, G_SH * 0.5 - 52))
    self.composeEffectLayer:addChild(clipperNode)

    local eposTb = {140, 420}

    for k = 1, 2 do
        self:playJixiebi(clipperNode, ccp(eposTb[k], G_getH(clipperNode)), function (...)
            if k == 1 then
                if ret == 1 then
                    --PlayEffect(audioCrazypetCfg.tankComposeSucess)
                    self:refreshPetComposeView(1)

                    local successFrameSp = G_addSp3(clipperNode, ccp(eposTb[k], G_getH(clipperNode) - 195), "pet_hceffect_success1.png", {anchorCcp = ccp(0.5, 0)})
                    G_setBlendFunc(successFrameSp, GL_SRC_ALPHA, GL_ONE)
                    G_playFrame(successFrameSp, {frmn = 10, perdelay = 0.1, frname = "pet_hceffect_success", forever = {-1}})
                else
                    --PlayEffect(audioCrazypetCfg.tankComposeFales)
                    local failFrameSp = G_addSp3(clipperNode, ccp(eposTb[k], G_getH(clipperNode) - 195), "pet_hceffect_fail1.png", {anchorCcp = ccp(0.5, 0)})
                    G_setBlendFunc(failFrameSp, GL_SRC_ALPHA, GL_ONE)
                    G_playFrame(failFrameSp, {frmn = 10, perdelay = 0.1, frname = "pet_hceffect_fail", forever = {-1}})
                end

                local petview = self.composePetTb[2]
                if petview and petview.petIconSp and tolua.cast(petview.petIconSp, "CCSprite") then
                    petview.petIconSp:runAction(CCFadeTo:create(0.33, 0))
                end

                local petQualityDizuoSp = self.petQualityDizuoTb[2]
                if petQualityDizuoSp and tolua.cast(petQualityDizuoSp, "CCSprite") then
                    petQualityDizuoSp:runAction(CCFadeTo:create(0.33, 0))
                end

                clipperNode:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1), CCCallFunc:create(function (...)
                    if callback then
                        callback()
                        if self.composeEffectLayer then
                            self.composeEffectLayer:setTouchEnabled(false)
                        end
                    end
                end)))
            end
        end, function (...)
            local dipanLightSp = G_addSp3(clipperNode, ccp(eposTb[k], G_getH(clipperNode) - 185), "pet_hcdz_frame1.png", {anchorCcp = ccp(0.5, 0)})
            G_setBlendFunc(dipanLightSp, GL_SRC_ALPHA, GL_ONE)
            if k == 1 then
                G_playFrame(dipanLightSp, {frmn = 10, perdelay = 0.1, frname = "pet_hcdz_frame", forever = {0}})
            else
                G_playFrame(dipanLightSp, {frmn = 10, perdelay = 0.1, frname = "pet_hcdz_frame", forever = {-1}, callback = function (...)
                    dipanLightSp:removeFromParentAndCleanup(true)
                    dipanLightSp = nil
                end})
            end
        end)
    end
end

function crazytankPetMainDialog:playJixiebi(jxbParent, jxbPos, callback, jxbMoveEndCallback)
    local jxbnode = CCNode:create()
    jxbnode:setAnchorPoint(ccp(0.5, 1))
    jxbnode:setPosition(jxbPos)
    jxbParent:addChild(jxbnode)
    local ft = 1 / 30
    for i = 1, 2 do
        local jxb2Anchor, jxb2Pos, lightPos = ccp(0.5, 0.5), ccp(0, 0), ccp(0, 0)
        local startRotation, targetRotation = 0, 0
        local singlexbnode = CCNode:create()
        singlexbnode:setAnchorPoint(ccp(0.5, 1))
        singlexbnode:setContentSize(CCSizeMake(92, 110))
        if i == 1 then
            singlexbnode:setPosition(ccp(-84, G_getH(jxbnode) + 109))
            jxb2Anchor, jxb2Pos = ccp(47 / 92, 10 / 110), ccp(47, 10)
            startRotation, targetRotation = 40, 35
            lightPos = ccp(jxb2Pos.x + 45, 0)
        else
            singlexbnode:setPosition(ccp(84, G_getH(jxbnode) + 109))
            jxb2Anchor, jxb2Pos = ccp(45 / 92, 10 / 110), ccp(45, 10)
            startRotation, targetRotation = -40, -35
            lightPos = ccp(jxb2Pos.x - 47, 0)
        end
        jxbnode:addChild(singlexbnode)

        local flipX = i == 2 and true or false
        local jxb1 = G_addSp3(singlexbnode, getCenterPoint(singlexbnode), "pet_hc_jixiebi5_1.png", {anchorCcp = ccp(0.5, 0.5), flipX = flipX})
        local jxb2 = G_addSp3(singlexbnode, jxb2Pos, "pet_hc_jixiebi5_2.png", {anchorCcp = jxb2Anchor, flipX = flipX, rotate = startRotation})
        local jxb3 = G_addSp3(jxb2, getCenterPoint(jxb2), "pet_hc_jixiebi5_3.png", {anchorCcp = ccp(0.5, 0.5), flipX = flipX})

        jxb2:runAction(CCRotateTo:create(0.5, startRotation))

        --机械臂入场
        singlexbnode:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5, ccp(0, -109)), CCCallFunc:create(function (...)

            local arr = CCArray:create()
            arr:addObject(CCRotateTo:create(3 * ft, targetRotation))
            arr:addObject(CCRotateTo:create(3 * ft, startRotation))
            jxb2:runAction(CCRepeatForever:create(CCSequence:create(arr)))

            local lightSp = G_addSp3(singlexbnode, lightPos, "pet_dianha_light1.png", {anchorCcp = ccp(0.5, 0.5), flipX = flipX})
            G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
            G_playFrame(lightSp, {frmn = 10, perdelay = 0.1, frname = "pet_dianha_light", forever = {0}})

            if jxbMoveEndCallback then
                jxbMoveEndCallback()
            end

            --机械臂操作 0.5 秒后，停止操作
            jxb2:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.5), CCCallFunc:create(function (...)

                jxb2:stopAllActions()

                lightSp:stopAllActions()

                jxbnode:removeFromParentAndCleanup(true)

                if i == 1 then
                    callback()
                end

            end)))

        end)))
    end
end

function crazytankPetMainDialog:closeComposeEffectLayer()
    if self.composeEffectLayer and tolua.cast(self.composeEffectLayer, "CCNode") then
        self.composeEffectLayer:removeFromParentAndCleanup(true)
        self.composeEffectLayer = nil
    end
end

function crazytankPetMainDialog:createJixiebi1()
    local jixiebi = CCNode:create()
    jixiebi:setContentSize(CCSizeMake(37, 76))

    jixiebi.jxb3 = G_addSp3(jixiebi, getCenterPoint(jixiebi), "pet_hc_jixiebi1_3.png", {anchorCcp = ccp(16 / 37, 39 / 76)})

    jixiebi.jxb2 = G_addSp3(jixiebi.jxb3, ccp(28, 62), "pet_hc_jixiebi1_2.png", {anchorCcp = ccp(28 / 37, 57 / 76)})

    jixiebi.jxb1 = G_addSp3(jixiebi.jxb2, ccp(17, 70), "pet_hc_jixiebi1_1.png", {anchorCcp = ccp(20 / 37, 73 / 76)})

    jixiebi.jxb4 = G_addSp3(jixiebi, getCenterPoint(jixiebi), "pet_hc_jixiebi1_4.png", {anchorCcp = ccp(0.5, 0.5)})

    return jixiebi
end

function crazytankPetMainDialog:createJixiebi2()
    local jixiebi = CCNode:create()
    jixiebi:setContentSize(CCSizeMake(46, 88))

    jixiebi.jxb1 = G_addSp3(jixiebi, ccp(8, 54), "pet_hc_jixiebi2_1.png", {anchorCcp = ccp(5 / 46, 52 / 88)})

    jixiebi.jxb2 = G_addSp3(jixiebi, getCenterPoint(jixiebi), "pet_hc_jixiebi2_2.png", {anchorCcp = ccp(0.5, 0.5)})

    return jixiebi
end

function crazytankPetMainDialog:createJixiebi3()
    local jixiebi = CCNode:create()
    jixiebi:setContentSize(CCSizeMake(56, 74))

    jixiebi.jxb1 = G_addSp3(jixiebi, ccp(33, 54), "pet_hc_jixiebi3_1.png", {anchorCcp = ccp(36 / 56, 54 / 74)})

    jixiebi.jxb2 = G_addSp3(jixiebi, getCenterPoint(jixiebi), "pet_hc_jixiebi3_2.png", {anchorCcp = ccp(0.5, 0.5)})

    return jixiebi
end

function crazytankPetMainDialog:createJixiebi4()
    local jixiebi = CCNode:create()
    jixiebi:setContentSize(CCSizeMake(69, 70))

    jixiebi.jxb2 = G_addSp3(jixiebi, ccp(30, 52), "pet_hc_jixiebi4_2.png", {anchorCcp = ccp(31 / 69, 51 / 70)})

    jixiebi.jxb1 = G_addSp3(jixiebi, getCenterPoint(jixiebi), "pet_hc_jixiebi4_1.png", {anchorCcp = ccp(0.5, 0.5)})

    return jixiebi
end

function crazytankPetMainDialog:playPetLotteryAnim(eggid, callback)
    self:removePetLotteryAnim(eggid, true)

    self.isPetLotterying = true

    local ft = 1 / 30 * 0.5
    if eggid == 1 or eggid == 2 then
        local jxbAnimArr3_1 = CCArray:create()
        jxbAnimArr3_1:addObject(CCDelayTime:create(15 * ft))
        jxbAnimArr3_1:addObject(CCEaseSineInOut:create(CCRotateTo:create(15 * ft, -30)))
        jxbAnimArr3_1:addObject(CCCallFunc:create(function (...)
            self.jixiebi3.jxb1:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCEaseSineInOut:create(CCRotateTo:create(3 * ft, -25)), CCEaseSineInOut:create(CCRotateTo:create(3 * ft, -30)))))

            local lightSp = G_addSp3(self.jixiebi3, ccp(6, 40), "pet_dianha_light1.png", {anchorCcp = ccp(0.5, 0.5), flipX = true, scale = 0.5})
            G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
            G_playFrame(lightSp, {frmn = 10, perdelay = 0.1, frname = "pet_dianha_light", forever = {0}})

            self.jixiebi3.lightSp = lightSp

            self.jixiebi3.jxb1:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1), CCCallFunc:create(function (...)

                self:removePetLotteryAnim(eggid, false, 3)

                self.isPetLotterying = false

                if callback then
                    callback()
                end
            end)))
        end))

        self.jixiebi3.jxb1:runAction(CCSequence:create(jxbAnimArr3_1))

        local jxbAnimArr4_2 = CCArray:create()
        jxbAnimArr4_2:addObject(CCDelayTime:create(30 * ft))
        jxbAnimArr4_2:addObject(CCCallFunc:create(function (...)
            self.jixiebi4.jxb2:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCEaseSineInOut:create(CCRotateTo:create(3 * ft, 5)), CCEaseSineInOut:create(CCRotateTo:create(3 * ft, 0)))))

            local lightSp = G_addSp3(self.jixiebi4, ccp(52, 55), "pet_dianha_light1.png", {anchorCcp = ccp(0.5, 0.5), scale = 0.5})
            G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
            G_playFrame(lightSp, {frmn = 10, perdelay = 0.1, frname = "pet_dianha_light", forever = {0}})

            self.jixiebi4.lightSp = lightSp

            self.jixiebi4.jxb2:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1), CCCallFunc:create(function (...)

                self:removePetLotteryAnim(eggid, false, 4)

            end)))
        end))
        self.jixiebi4.jxb2:runAction(CCSequence:create(jxbAnimArr4_2))
    else
        local jxbAnimArr1_3 = CCArray:create()
        jxbAnimArr1_3:addObject(CCDelayTime:create(5 * ft))
        jxbAnimArr1_3:addObject(CCEaseSineInOut:create(CCRotateTo:create(10 * ft, -25)))
        self.jixiebi1.jxb3:runAction(CCSequence:create(jxbAnimArr1_3))

        local jxbAnimArr1_2 = CCArray:create()
        jxbAnimArr1_2:addObject(CCDelayTime:create(10 * ft))
        jxbAnimArr1_2:addObject(CCEaseSineInOut:create(CCRotateTo:create(10 * ft, -25)))
        self.jixiebi1.jxb2:runAction(CCSequence:create(jxbAnimArr1_2))

        local jxbAnimArr1_1 = CCArray:create()
        jxbAnimArr1_1:addObject(CCDelayTime:create(20 * ft))
        jxbAnimArr1_1:addObject(CCEaseSineInOut:create(CCRotateTo:create(10 * ft, -25)))
        jxbAnimArr1_1:addObject(CCCallFunc:create(function (...)
            self.jixiebi1.jxb1:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCEaseSineInOut:create(CCRotateTo:create(3 * ft, 30)), CCEaseSineInOut:create(CCRotateTo:create(3 * ft, 25)))))

            local lightSp = G_addSp3(self.jixiebi1, ccp(-15, 35), "pet_dianha_light1.png", {anchorCcp = ccp(0.5, 0.5), flipX = true, scale = 0.5})
            G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
            G_playFrame(lightSp, {frmn = 10, perdelay = 0.1, frname = "pet_dianha_light", forever = {0}})

            self.jixiebi1.lightSp = lightSp

            self.jixiebi1.jxb1:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1), CCCallFunc:create(function (...)

                self:removePetLotteryAnim(eggid, false, 1)

                self.isPetLotterying = false

                if callback then
                    callback()
                end

            end)))
        end))
        self.jixiebi1.jxb1:runAction(CCSequence:create(jxbAnimArr1_1))

        local jxbAnimArr2_1 = CCArray:create()
        jxbAnimArr2_1:addObject(CCDelayTime:create(15 * ft))
        jxbAnimArr2_1:addObject(CCEaseSineInOut:create(CCRotateTo:create(15 * ft, 20)))
        jxbAnimArr2_1:addObject(CCCallFunc:create(function (...)
            self.jixiebi2.jxb1:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCEaseSineInOut:create(CCRotateTo:create(3 * ft, 30)), CCEaseSineInOut:create(CCRotateTo:create(3 * ft, 25)))))

            local lightSp = G_addSp3(self.jixiebi2, ccp(55, 65), "pet_dianha_light1.png", {anchorCcp = ccp(0.5, 0.5), scale = 0.5})
            G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
            G_playFrame(lightSp, {frmn = 10, perdelay = 0.1, frname = "pet_dianha_light", forever = {0}})

            self.jixiebi2.lightSp = lightSp

            self.jixiebi2.jxb1:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1), CCCallFunc:create(function (...)

                self:removePetLotteryAnim(eggid, false, 2)

            end)))
        end))
        self.jixiebi2.jxb1:runAction(CCSequence:create(jxbAnimArr2_1))
    end
end

function crazytankPetMainDialog:removePetLotteryAnim(eggid, jxbAll, jxbIdx)
    if eggid == 1 or eggid == 2 then
        if jxbIdx == 3 or jxbAll == true then
            self.jixiebi3.jxb1:stopAllActions()
            self.jixiebi3.jxb1:setRotation(0)

            if self.jixiebi3.lightSp and tolua.cast(self.jixiebi3.lightSp, "CCSprite") then
                self.jixiebi3.lightSp:stopAllActions()
                self.jixiebi3.lightSp:removeFromParentAndCleanup(true)
            end

            self.jixiebi3.lightSp = nil
        end

        if jxbIdx == 4 or jxbAll == true then
            self.jixiebi4.jxb2:stopAllActions()
            self.jixiebi4.jxb2:setRotation(0)

            if self.jixiebi4.lightSp and tolua.cast(self.jixiebi4.lightSp, "CCSprite") then
                self.jixiebi4.lightSp:stopAllActions()
                self.jixiebi4.lightSp:removeFromParentAndCleanup(true)
            end

            self.jixiebi4.lightSp = nil
        end
    else
        if jxbIdx == 1 or jxbAll == true then
            self.jixiebi1.jxb1:stopAllActions()
            self.jixiebi1.jxb1:setRotation(0)
            self.jixiebi1.jxb2:setRotation(0)
            self.jixiebi1.jxb3:setRotation(0)

            if self.jixiebi1.lightSp and tolua.cast(self.jixiebi1.lightSp, "CCSprite") then
                self.jixiebi1.lightSp:stopAllActions()
                self.jixiebi1.lightSp:removeFromParentAndCleanup(true)
            end

            self.jixiebi1.lightSp = nil
        end

        if jxbIdx == 2 or jxbAll == true then
            self.jixiebi2.jxb1:stopAllActions()
            self.jixiebi2.jxb1:setRotation(0)

            if self.jixiebi2.lightSp and tolua.cast(self.jixiebi2.lightSp, "CCSprite") then
                self.jixiebi2.lightSp:stopAllActions()
                self.jixiebi2.lightSp:removeFromParentAndCleanup(true)
            end

            self.jixiebi2.lightSp = nil
        end
    end
end

function crazytankPetMainDialog:isPetGridCanUse( )
    local petLeftGridNum = crazytankVoApi:getPetLeftGrid()--可使用的剩余槽位
    if petLeftGridNum == 0 then
        G_showTipsDialog(getlocal("crazytank_petgrid_notenough"))
        return false
    end
    return true
end

function crazytankPetMainDialog:closePetLotteryAnim()

end

function crazytankPetMainDialog:dispose()
    self:removeFingerAction()
    if self.refreshListener then
        eventDispatcher:removeEventListener("crazytank.pet.refresh", self.refreshListener)
    end
    self.refreshListener = nil

    if self.guideStepListener then
        eventDispatcher:removeEventListener("crazytank.guide.pet", self.guideStepListener)
    end
    self.guideStepListener = nil

    -- G_rp("public/crazytank/crazypet_imgs")
    -- G_rp("public/crazytank/crazypet_imgs2")
    -- G_rp("public/crazytank/crazypet_imgs3")
    -- G_rp("public/crazytank/crazypet_skill_icons")
    -- G_rp("public/crazytank/acCrazytankMountFirst_iconEffect", 1)
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/crazypet_mainbg.jpg")

    self.redpointTb = nil
    self.handbookBtn = nil
    self.selectedPetview = nil
    self.peteggTb = {}
    self.petGrid = {}
    self.selectedPetIconSp = nil
    self.composePetTb = {}
    self.petQualityDizuoTb = {}
    self.upgradeBtn = nil
    self.freeAcquireTimeLb = nil
    self.freeEggNumLb = nil
    self.jixiebi1 = nil
    self.jixiebi2 = nil
    self.jixiebi3 = nil
    self.jixiebi4 = nil
    self.isComposeing = false
    self.mysteryUnkownEffectSp = nil

    base:removeFromNeedRefresh(self)

    crazytankVoApi:removeShowedDialog(self)
end

return crazytankPetMainDialog
