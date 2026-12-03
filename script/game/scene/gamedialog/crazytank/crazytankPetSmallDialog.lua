local crazytankPetSmallDialog = class("crazytankPetSmallDialog", smallDialog:new())

function crazytankPetSmallDialog:ctor()
    crazytankVoApi:addShowedDialog(self)
end

--宠物属性详情
function crazytankPetSmallDialog:showAttributesDetailDialog(pet, layerNum)
    crazytankPetSmallDialog:create():initAttributesDetailDialog(pet, layerNum)
end

function crazytankPetSmallDialog:initAttributesDetailDialog(pet, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.pet = pet

    local fontSize, nameWidth = G_getLS(18, 16), 150

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    -- self.bgLayer = G_addSp_noPlist(self.dialogLayer, "public/crazytank/crazytank_attridetailbg.png", ccp(G_SW * 0.5, G_SH * 0.5), {anchorCcp = ccp(0.5, 0.5), childNum = 2})
    local bgSprite,titleLb,closeBtn,closeMenu = G_CreateCrazytank_SmallDialog3(CCSize(395,674), {getlocal("planeRefit_attributeDetails")}, function ()
        self:close()
    end, self.layerNum,{addBlackBg = true})
    self.bgLayer = bgSprite
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.bgSize = CCSize(G_getW(self.bgLayer), G_getH(self.bgLayer))

    local titleW = G_getW(titleLb)

    self.petcfg = crazytankVoApi:getPetCfg()

    local petId, level = self.pet[1], self.pet[2]

    local sortkey = crazytankVoApi.attributesKeySort

    local attributes = crazytankVoApi:getPetAttributes(self.pet)

    local attributeList = {}
    for k, v in pairs(sortkey) do
        if attributes[v] then
            table.insert(attributeList, {getlocal(string.format("crazytank_property_%s", v), {""}), crazytankVoApi:formatAttributeValue(v, attributes[v])})
        end
    end
    for k, v in pairs(self.petcfg.petlist[petId].extend) do
        table.insert(attributeList, {getlocal(string.format("crazytank_pet_extend_%s", k), {""}), (v * 100) .. "%"})
    end

    local tvWidth, tvHeight = self.bgSize.width - 40,590
    local attrinum = 2

    local cellHeightTb = {}
    cellHeightTb[1] = 60
    cellHeightTb[2] = 60
    local textHTb = {}
    for i = 1, 4, 1 do
        local nameLb = GetTTFLabelWrap(attributeList[i][1], fontSize, CCSizeMake(nameWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        cellHeightTb[1] = cellHeightTb[1] + G_getH(nameLb) + 10
        textHTb[i] = G_getH(nameLb) + 10
    end
    for i = 5, #attributeList, 1 do
        local nameLb = GetTTFLabelWrap(attributeList[i][1], fontSize, CCSizeMake(nameWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        cellHeightTb[2] = cellHeightTb[2] + G_getH(nameLb) + 10
        textHTb[i] = G_getH(nameLb) + 10
    end

    self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), attrinum, function (idx)
        return CCSizeMake(tvWidth, cellHeightTb[idx + 1]+5)
    end, function (cell, cellSize, idx, cellNum)
        if idx == 0 then
            local cellBg = G_addScale9Sp2(cell, ccp(0,0), "crazytank_newUIBg6.png", CCRect(5, 17, 1, 1), CCSizeMake(tvWidth, cellHeightTb[1]), {anchorCcp = ccp(0,0), opacity = 255*0.3,zorder=0})
            local textPosY = cellHeightTb[1] - 60
            local titleBg = G_addSp3(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)-25), "crazytank_newTitleBg2.png", {anchorCcp = ccp(0.5, 0.5)})
            G_addLb(titleBg, getCenterPoint(titleBg), getlocal("crazytank_newUI_lb1"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5),fColor = ccc3(145,145,145)})
            for i = 1, 4, 1 do
                local ek = attributeList[i]
                local nameLb = G_addWrapLb2(cellBg, ccp(30, textPosY), ek[1], fontSize, nameWidth, {anchorCcp = ccp(0,0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter,fColor = ccc3(145,145,145)})
                local valueLb = G_addLb(cellBg, ccp(tvWidth - 30, G_getPy(nameLb)), ek[2], fontSize, {anchorCcp = ccp(1,0.5)})
                textPosY = textPosY - textHTb[i]
            end
        elseif idx == 1 then
            local cellBg = G_addScale9Sp2(cell, ccp(0,0), "crazytank_newUIBg6.png", CCRect(5, 17, 1, 1), CCSizeMake(tvWidth, cellHeightTb[2]), {anchorCcp = ccp(0,0), opacity = 255*0.3,zorder=0})
            local textPosY = cellHeightTb[2] - 60
            local titleBg = G_addSp3(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)-25), "crazytank_newTitleBg2.png", {anchorCcp = ccp(0.5, 0.5)})
            G_addLb(titleBg, getCenterPoint(titleBg), getlocal("crazytank_newUI_lb2"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5),fColor = ccc3(145,145,145)})
            for i = 5, #attributeList, 1 do
                local ek = attributeList[i]
                local nameLb = G_addWrapLb2(cellBg, ccp(30, textPosY), ek[1], fontSize, nameWidth, {anchorCcp = ccp(0,0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter,fColor = ccc3(145,145,145)})
                local valueLb = G_addLb(cellBg, ccp(tvWidth - 30, G_getPy(nameLb)), ek[2], fontSize, {anchorCcp = ccp(1,0.5)})
                textPosY = textPosY - textHTb[i]
            end
        end
    end)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(20,40))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 2)

    self.dirArrowSp = G_addSp3(self.bgLayer, ccp(self.bgSize.width * 0.5, 25), "crazytank_newArrowDown.png", {anchorCcp = Anchor.MiddleCenter})

    --属性描述详情
    local infoBtn = G_addMenuInfo2(self.bgLayer, self.layerNum, ccp(G_getPx(titleLb) + titleW * 0.5 + 24, G_getPy(titleLb)), {}, nil, 0.8, G_getLS(22, 22), function ()

        local strTb, formatTb = {}, {}
        for k = 1, 10 do
            table.insert(strTb, getlocal(string.format("crazypet_attribute_desc%s", k), args))
            table.insert(formatTb, format)
        end
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("crazypet_attribute_introduce"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 12, zorder = 5})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

-- function crazytankPetSmallDialog:initAttributesDetailDialog(pet, layerNum)
--     self.layerNum = layerNum
--     self.isUseAmi = true
--     self.pet = pet

--     local fontSize, nameWidth = G_getLS(22, 18), 220

--     self.dialogLayer = CCLayer:create()
--     self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
--     self.dialogLayer:setBSwallowsTouches(true)

--     -- self.bgLayer = G_addSp_noPlist(self.dialogLayer, "public/crazytank/crazytank_attridetailbg.png", ccp(G_SW * 0.5, G_SH * 0.5), {anchorCcp = ccp(0.5, 0.5), childNum = 2})
--     local bgSprite,titleLb,closeBtn,closeMenu = G_CreateCrazytank_SmallDialog3(CCSize(395,674), {getlocal("planeRefit_attributeDetails")}, function ()
--         self:close()
--     end, self.layerNum)
--     self.bgLayer = bgSprite
--     self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
--     self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
--     self.dialogLayer:addChild(self.bgLayer, 2)

--     self.bgSize = CCSize(G_getW(self.bgLayer), G_getH(self.bgLayer))

--     local titleW = G_getW(titleLb)

--     self.petcfg = crazytankVoApi:getPetCfg()

--     local petId, level = self.pet[1], self.pet[2]

--     local sortkey = crazytankVoApi.attributesKeySort

--     local attributes = crazytankVoApi:getPetAttributes(self.pet)

--     local attributeList = {}
--     for k, v in pairs(sortkey) do
--         if attributes[v] then
--             table.insert(attributeList, {getlocal(string.format("crazytank_property_%s", v), {""}), crazytankVoApi:formatAttributeValue(v, attributes[v])})
--         end
--     end
--     for k, v in pairs(self.petcfg.petlist[petId].extend) do
--         table.insert(attributeList, {getlocal(string.format("crazytank_pet_extend_%s", k), {""}), (v * 100) .. "%"})
--     end

--     local tvWidth, tvHeight = self.bgSize.width - 100, 538
--     local attrinum = #attributeList

--     local cellHeightTb = {}

--     for k, v in pairs(attributeList) do
--         local nameLb = GetTTFLabelWrap(v[1], fontSize, CCSizeMake(nameWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
--         cellHeightTb[k] = G_getH(nameLb) + 5
--     end

--     self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), attrinum, function (idx)
--         return CCSizeMake(tvWidth, cellHeightTb[idx + 1])
--     end, function (cell, cellSize, idx, cellNum)
--         local atr = attributeList[idx + 1]
--         local nameLb = G_addWrapLb2(cell, ccp(0, cellHeightTb[idx + 1]), atr[1], fontSize, nameWidth, {anchorCcp = Anchor.UpperLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop})

--         local valueLb = G_addLb(cell, ccp(tvWidth, G_getPy(nameLb)), atr[2], fontSize, {anchorCcp = Anchor.UpperRight})
--     end)
--     self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
--     self.tv:setPosition(ccp(50, 75))
--     self.tv:setMaxDisToBottomOrTop(80)
--     self.bgLayer:addChild(self.tv, 2)

--     self.dirArrowSp = G_addSp3(self.bgLayer, ccp(self.bgSize.width * 0.5, 43), "acDbsc_arrow.png", {anchorCcp = Anchor.MiddleCenter})

--     local scale = 0.64
--     local closeBtn, closeMenu = G_createBotton(self.bgLayer, ccp(0, 0), {}, "closeBtn.png", "closeBtn_Down.png", "closeBtn_Down.png", function (...)

--         self:close()

--     end, scale, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 0.5))
--     G_setP(closeMenu, ccp(self.bgSize.width - G_getW(closeBtn) * scale * 0.5, self.bgSize.height - G_getH(closeBtn) * scale * 0.5))

--     --属性描述详情
--     local infoBtn = G_addMenuInfo2(self.bgLayer, self.layerNum, ccp(G_getPx(titleLb) + titleW * 0.5 + 24, G_getPy(titleLb)), {}, nil, 0.8, G_getLS(22, 22), function ()

--         local strTb, formatTb = {}, {}
--         for k = 1, 10 do
--             table.insert(strTb, getlocal(string.format("crazypet_attribute_desc%s", k), args))
--             table.insert(formatTb, format)
--         end
--         require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
--         tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("crazypet_attribute_introduce"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

--     end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 12, zorder = 5})

--     G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

--     end, opacity = 255 * 0.7, priority = -(self.layerNum - 1) * 20 - 1})

--     sceneGame:addChild(self.dialogLayer, self.layerNum)
-- end

--宠物养成详情
function crazytankPetSmallDialog:showPetGrowupDetailDialog(pet, slotId, isPreview, isPlayer, layerNum, callback)
    crazytankPetSmallDialog:create():initPetGrowupDetailDialog(pet, slotId, isPreview, isPlayer, layerNum, callback)
end

function crazytankPetSmallDialog:initPetGrowupDetailDialog(pet, slotId, isPreview, isPlayer, layerNum, callback)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "pet_growup_detail"
    self.callback = callback
    self.pet = pet
    self.slotId = slotId
    self.isPreview = isPreview
    self.isPlayer = isPlayer

    self.callback = callback

    self.vo = crazytankVoApi:getVo()

    -- G_ap("public/crazytank/crazytank_mount", 1, true)

    local sd_w, sd_h = 546, 860

    if self.isPreview then
        sd_h = 690
    end

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local bgSprite,closeBtn,closeBtnMenu =  G_CreateCrazytank_SmallDialog1(CCSizeMake(sd_w, sd_h), {getlocal("crazytank_pet_title")},function ()
        self:close()
    end, self.layerNum,{addBlackBg = true})
    self.bgLayer = bgSprite
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local mainBg = G_addSp_noPlist(self.bgLayer, "public/crazytank/crazypet_growup_banner.jpg", ccp(sd_w * 0.5, sd_h - 55), {anchorCcp = ccp(0.5, 1)})

    self.petcfg = crazytankVoApi:getPetCfg()

    self.maxLv = #self.petcfg.petlv + 1

    local petId, level, exp, stationId, isLock = self.pet[1], self.pet[2], self.pet[3], self.pet[4], self.pet[5]

    local tankId = self.petcfg.petlist[petId].id

    local ra = self.petcfg.petlist[petId].ra

    local nameStr = getlocal(string.format("crazypet_name%d", petId))

    local petQualityDizuoSp = G_addSp3(mainBg, ccp(139.5, 74.5), string.format("crazypet_gh_quality%d.png", ra), {anchorCcp = ccp(0.5, 0.5)})
    petQualityDizuoSp:setScale(0.9)

    local petIconSp = G_addSp3(mainBg, ccp(139.5, 30), string.format("cttank_icon_t%d.png", tankId), {anchorCcp = ccp(0.5, 0)})

    local infoBg = G_addSp3(mainBg, ccp(65, G_getH(mainBg) - 43), "crazypet_qualitybg.png", {anchorCcp = ccp(0, 0.5)})
    local qualitySp = G_addSp3(infoBg, ccp(18, 20), string.format("crazypet_zimu_quality%d.png", ra), {anchorCcp = ccp(0.5, 0.5), scale = 1})
    local petNameLb = G_addWrapLb2(infoBg, ccp(45, 20), nameStr, G_getLS(22, 16), 200, {anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})
    local tempNameLb = GetTTFLabel(nameStr, G_getLS(22, 16))
    local nameLbWidth = G_getW(tempNameLb)
    if nameLbWidth > G_getW(petNameLb) then
        nameLbWidth = G_getW(petNameLb)
    end

    self.petLevelLb = G_addLb(mainBg, ccp(139, 26), getlocal("fightLevel", {level}), G_getLS(20, 20), {anchorCcp = ccp(0.5, 0.5)})

    if not self.isPreview then
        local lockPos = ccp(G_getPx(petNameLb) + nameLbWidth + 20, 20)

        local lockSp, unlockSp

        local function refreshLockStatus(isLock)
            if isLock == 0 then
                unlockSp:setVisible(true)
                unlockSp:setPosition(lockPos)
                lockSp:setVisible(false)
                lockSp:setPosition(ccp(9999, 0))
            elseif isLock == 1 then
                lockSp:setVisible(true)
                lockSp:setPosition(lockPos)
                unlockSp:setVisible(false)
                unlockSp:setPosition(ccp(9999, 0))
            end
        end

        lockSp = G_addSp3(infoBg, lockPos, "crazypet_lock.png", {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

            crazytankVoApi:sockRequest("pet.petlock", {t = 0, p = self.slotId}, function (...)

                self.pet = crazytankVoApi:getPetByGridId(self.slotId)
                local isLock = self.pet[5]
                if isLock == 0 then
                    G_showTipsDialog(getlocal("crazytank_pet_unlock"))
                    refreshLockStatus(isLock)
                end

                eventDispatcher:dispatchEvent("crazytank.pet.refresh", {action = "pet.petlock", slotId = self.slotId})

            end)

        end, priority = -(self.layerNum - 1) * 20 - 4, clickWait = true, scale = 1})

        unlockSp = G_addSp3(infoBg, lockPos, "crazypet_unlock.png", {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

            crazytankVoApi:sockRequest("pet.petlock", {t = 1, p = self.slotId}, function (...)

                self.pet = crazytankVoApi:getPetByGridId(self.slotId)
                local isLock = self.pet[5]
                if isLock == 1 then
                    G_showTipsDialog(getlocal("crazytank_pet_lock"))
                    refreshLockStatus(isLock)
                end

                eventDispatcher:dispatchEvent("crazytank.pet.refresh", {action = "pet.petlock", slotId = self.slotId})

            end)

        end, priority = -(self.layerNum - 1) * 20 - 4, clickWait = true, scale = 1})

        refreshLockStatus(isLock)
    end
    
    self:refreshFightStation()

    self:createPetGrowupDetailView()

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 264 then
        crazyTankGuideMgr:setGuideStepField(265)
        crazyTankGuideMgr:setGuideStepField(266, self.upgradeBtn)
        crazyTankGuideMgr:toNextStep()
    end

end

function crazytankPetSmallDialog:createPetGrowupDetailView()
    if self.uiLayer and tolua.cast(self.uiLayer, "CCLayer") then
        self.uiLayer:removeFromParentAndCleanup(true)
        self.uiLayer = nil
    end
    self.uiLayer = CCLayer:create()
    self.uiLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.uiLayer)

    if not self.isPreview then
        self.pet = crazytankVoApi:getPetByGridId(self.slotId)    
    end
    
    local sd_w, sd_h = self.bgSize.width, self.bgSize.height

    local px, customFontSize, smallFontSize, expbarw = 130, G_getLS(20, 18), G_getLS(18, 16), 200

    local petId, level, exp, stationId, isLock = self.pet[1], self.pet[2], self.pet[3], self.pet[4], self.pet[5]

    if self.petLevelLb and tolua.cast(self.petLevelLb, "CCLabelTTF") then
        self.petLevelLb:setString(getlocal("fightLevel", {level}))
    end

    local isMax = false
    if level >= self.maxLv then
        isMax = true
    end

    local tankId = self.petcfg.petlist[petId].id

    local petIntelligenceTitleBg = G_addSp3(self.uiLayer, ccp(295, sd_h - 100), "crazypet_titlebg3.jpg", {anchorCcp = ccp(0, 0.5)})
    --宠物资质
    local petIntelligenceLb = G_addWrapLb2(petIntelligenceTitleBg, ccp(15, G_getH(petIntelligenceTitleBg) * 0.5), getlocal("crazytank_pet_zizhi"), customFontSize, 240, {anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    local petIntelligencePanelBg = G_addScale9Sp2(self.uiLayer, ccp(G_getPx(petIntelligenceTitleBg), G_getPy(petIntelligenceTitleBg) - G_getH(petIntelligenceTitleBg) * 0.5), "crazypet_kuang2.png", CCRect(4, 4, 2, 2), CCSizeMake(219, 130), {anchorCcp = ccp(0, 1)})

    local zizhiTb = {"spd", "hp", "atk", "def", "ignore"}
    local ziposX, ziposY = G_getW(petIntelligencePanelBg) * 0.5, G_getH(petIntelligencePanelBg) - 10
    local ziFontSize = G_getLS(18, 18)
    local zizhiAttributes = crazytankVoApi:getPetAttributes(self.pet, true)

    --忽视属性的解锁等级
    local igridx = 0
    for k, v in pairs(self.petcfg.petlist[petId].igrgup) do
        if level < v then
            do break end
        end
        igridx = k
    end

    for k = 1, 3 do
        local bg = G_addSp3(petIntelligencePanelBg, ccp(ziposX, ziposY), "crazypet_blackbg1.png", {anchorCcp = ccp(0.5, 1)})

        for m = 1, 2 do
            local i = (k - 1) * 2 + m
            local zkey = zizhiTb[i]
            if zkey then
                local zvalue = zizhiAttributes[zkey]
                if zkey == "ignore" then
                    zvalue = self.petcfg.petlist[petId].igrvalue[igridx] * 100 .. "%"
                end
                local zicon = G_addSp3(bg, ccp(20 + (m - 1) * 100, G_getH(bg) * 0.5), string.format("crazypet_attricon_%s.png", zkey), {anchorCcp = ccp(0.5, 0.5)})
                local zvlabel = G_addLb(bg, ccp(G_getPx(zicon) + G_getW(zicon, true) * 0.5 + 5, G_getPy(zicon)), zvalue, ziFontSize, {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite})
            end
        end

        ziposY = ziposY - G_getH(bg) - 5
    end

    --宠物属性
    local petAttributesTitleBg = G_addSp3(self.uiLayer, ccp(sd_w * 0.5, sd_h - 280), "crazytank_newTitleBg1.jpg", {anchorCcp = ccp(0.5, 1), zorder = 2})

    local petAttributesLb = G_addWrapLb2(petAttributesTitleBg, ccp(22, G_getH(petAttributesTitleBg) * 0.5), getlocal("crazytank_pet_shuxing"), customFontSize, 350, {anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    --属性详情
    local propertyDetailLb = G_addLb(petAttributesTitleBg, ccp(0, 0), getlocal("crazytank_pet_attridetail"), G_getLS(18, 16), {anchorCcp = ccp(0, 0.5), fColor = ccc3(255, 211, 93), zorder = 2})
    G_setP(propertyDetailLb, ccp(G_getW(petAttributesTitleBg) - G_getW(propertyDetailLb) - 20, G_getH(petAttributesTitleBg) * 0.5))

    local underline = G_addSp3(propertyDetailLb, ccp(G_getW(propertyDetailLb) * 0.5, 0), "croodsline.png", {anchorCcp = ccp(0.5, 0.5), color = ccc3(255, 211, 93), zorder = 2})
    underline:setScaleX(G_getW(propertyDetailLb) / G_getW(underline))

    local attributesDetailBg = G_addScale9Sp2(petAttributesTitleBg, ccp(G_getPx(propertyDetailLb), G_getPy(propertyDetailLb)), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(propertyDetailLb), G_getH(propertyDetailLb)), {anchorCcp = ccp(0, 0.5),clickWait=true, callFun = function (...)

        local crazytankPetSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankPetSmallDialog")
        crazytankPetSmallDialog:showAttributesDetailDialog(self.pet, self.layerNum + 1)

    end, opacity = 0, priority = -(self.layerNum - 1) * 20 - 4})

    --基础属性
    local attributesBg = G_addScale9Sp2(self.uiLayer, ccp(sd_w * 0.5, G_getPy(petAttributesTitleBg) - G_getH(petAttributesTitleBg)), "crazytank_newUIBg1.png", CCRect(6, 6, 2, 2), CCSizeMake(523, 118), {anchorCcp = ccp(0.5, 1)})

    local attributes = crazytankVoApi:getPetAttributes(self.pet)
    local baseAttriTb = {"spd", "hp", "atk", "def"}
    self.baseAttributesLbTb = {}

    local fColor = ccc3(201, 201, 201)
    local px, py = G_getW(attributesBg) * 0.5, G_getH(attributesBg) - 32
    local eakey
    for m = 1, 2 do
        py = py - (m - 1) * 46

        G_addSp3(attributesBg, ccp(px, py), "crazytank_titlebg4.png", {anchorCcp = ccp(0.5, 0.5)})

        for n = 1, 2 do
            eakey = baseAttriTb[(m - 1) * 2 + n]
            local apx = n == 1 and 70 or 350
            if not G_isZhCNorZhTW() then
                apx = n == 1 and 40 or 320
            end
            local attributeNameLb = G_addLb(attributesBg, ccp(apx, py), getlocal(string.format("crazytank_property_%s", eakey), {""}), smallFontSize, {anchorCcp = ccp(0, 0.5)})

            local attributeValueLb = G_addLb(attributesBg, ccp(G_getPx(attributeNameLb) + G_getW(attributeNameLb), G_getPy(attributeNameLb)), string.format("%d(%s)", attributes[eakey], (self.petcfg.petlist[petId].extend[eakey] * 100) .. "%"), smallFontSize, {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite})

            self.baseAttributesLbTb[eakey] = attributeValueLb
        end
    end

    --技能列表
    local petSkillTitleBg = G_addSp3(self.uiLayer, ccp(sd_w * 0.5, sd_h - 440), "crazytank_newTitleBg1.jpg", {anchorCcp = ccp(0.5, 1), zorder = 2})

    local petSkillLb = G_addWrapLb2(petSkillTitleBg, ccp(22, G_getH(petSkillTitleBg) * 0.5), getlocal("crazytank_pet_skill"), customFontSize, 350, {anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    local skillListBg = G_addScale9Sp2(self.uiLayer, ccp(sd_w * 0.5, G_getPy(petSkillTitleBg) - G_getH(petSkillTitleBg)), "crazytank_newUIBg1.png", CCRect(6, 6, 2, 2), CCSizeMake(523, 196), {anchorCcp = ccp(0.5, 1)})

    if self.petcfg.petlist[petId].skills and next(self.petcfg.petlist[petId].skills) then
        local skillNum = #self.petcfg.petlist[petId].skills
        local skillIconSize, skillIconSpaceW = 78, 36
        local sx, sy = G_getCenterSx(G_getW(skillListBg), skillIconSize, skillNum, skillIconSpaceW), G_getH(skillListBg) * 0.5

        for k, v in pairs(self.petcfg.petlist[petId].skills) do

            local unlockFlag, unlockLv = crazytankVoApi:isPetSkillUnlock(petId, level, v)
            if self.isPreview and not self.isPlayer then --预览模式固定解锁，显示1级技能
                unlockFlag = true
            end

            local skillLv = 0
            for k, i in pairs(self.petcfg.petskills[v].slv) do
                if level >= i then
                    skillLv = k
                else
                    do break end
                end
            end

            local skillIconSp = crazytankVoApi:getPetSkillIcon(v, function (...)
                --PlayEffect(audioCfg.mouseClick)
                if not unlockFlag then
                    -- G_showTipsDialog(getlocal("crazypet_skill_unlocktip", {unlockLv}))
                    -- do return end
                end

                crazytankPetSmallDialog:showPetSkillDetailDialog(v, skillLv, self.layerNum + 1)

            end, {shadow = not unlockFlag})

            skillIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            skillIconSp:setPosition(ccp(sx + (k - 1) * (skillIconSize + skillIconSpaceW), sy))
            skillListBg:addChild(skillIconSp)

            if not unlockFlag then
                -- G_addSp3(skillIconSp, ccp(G_getW(skillIconSp) * 0.5 + 8, G_getH(skillIconSp) * 0.5), "crazypet_lock.png", {anchorCcp = ccp(0.5, 0.5), scale = 1.35})
            end

            if not self.isPreview then
                local skillLevelLb = G_addLb(skillListBg, ccp(G_getPx(skillIconSp), G_getPy(skillIconSp) - skillIconSize * 0.5 - 5), getlocal("fightLevel", {skillLv}), 20, {anchorCcp = ccp(0.5, 1)})
            end 
        end
    else
        G_addWrapLb2(skillListBg, getCenterPoint(skillListBg), getlocal("crazypet_petskill_null"), customFontSize, 500, {anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor = G_ColorGray2})
    end

    local costNum = crazytankVoApi:getPetGrowupCost(self.slotId)
    local ownNum = 0
    if self.vo.pet and self.vo.pet.exp then
        ownNum = self.vo.pet.exp
    end

    if not self.isPreview then
        local btnStr, btnColor = getlocal("hero_upgrade_x", {1}), G_ColorBlack
        if isMax then
            btnStr, btnColor = getlocal("decorateMax"), G_ColorGray2
        end
        --升级
        self.upgradeBtn, self.upgradeMenu = G_createBotton(self.uiLayer, ccp(sd_w * 0.5, 80), {btnStr, G_getLS(24, 18), btnColor}, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", function (...)

            if isMax then
                do return end
            end

            if ownNum < costNum then
                G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("crazypet_name_exp")}))
                do return end
            end

            crazytankVoApi:sockRequest("pet.uplv", {p = self.slotId, e = costNum}, function (data)

                self:createPetGrowupDetailView()

                --PlayEffect(audioCrazypetCfg.tankComposeSucess)

                local successFrameSp = G_addSp3(self.bgLayer, ccp(sd_w * 0.28,sd_h * 0.8), "pet_hceffect_success1.png", {anchorCcp = ccp(0.5, 0.5)})
                    G_setBlendFunc(successFrameSp, GL_SRC_ALPHA, GL_ONE)
                    G_playFrame(successFrameSp, {frmn = 10, perdelay = 0.08, frname = "pet_hceffect_success", forever = {-1},callback=function ()
                        if successFrameSp then 
                            successFrameSp:removeFromParentAndCleanup(true)
                        end
                    end})

                if self.callback and type(self.callback) == "function" then
                    self.callback()
                end

                if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 266 and self.stationBg then
                    crazyTankGuideMgr:setGuideStepField(267, self.stationBg)
                    crazyTankGuideMgr:toNextStep()
                end

            end)

        end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))

        if not isMax then
            local costSp = G_addSp3(self.uiLayer, ccp(0, 0), "crazypet_exp.png", {anchorCcp = ccp(0, 0.5), scale = 0.3})
            local ownLb = G_addLb(self.uiLayer, ccp(0, 0), ownNum, 20, {anchorCcp = ccp(0, 0.5)})
            local costLb = G_addLb(self.uiLayer, ccp(0, 0), string.format("/%d", costNum), 20, {anchorCcp = ccp(0, 0.5)})
            local realw = G_getW(costSp, true) + G_getW(costLb) + G_getW(ownLb)
            G_setP(costSp, ccp(sd_w * 0.5 - realw * 0.5, 120))
            G_setP(ownLb, ccp(G_getPx(costSp) + G_getW(costSp, true), G_getPy(costSp)))
            G_setP(costLb, ccp(G_getPx(ownLb) + G_getW(ownLb), G_getPy(ownLb)))

            if ownNum < costNum then
                costLb:setColor(G_ColorRed)
                ownLb:setColor(G_ColorRed)
            end 
        else
            self.upgradeBtn:setEnabled(false)
        end
    end
end

function crazytankPetSmallDialog:refreshFightStation()
    if self.fightStationPanel and tolua.cast(self.fightStationPanel, "CCNode") then
        self.fightStationPanel:removeFromParentAndCleanup(true)
        self.fightStationPanel = nil
    end

    local stationId = self.pet[4] or 2
    local secondStationId = 1
    if stationId == 1 then
        secondStationId = 2
    end

    self.fightStationPanel = G_addNode(self.bgLayer, ccp(245, self.bgSize.height - 225), {anchorCcp = ccp(0.5, 0.5)})

    local curStationBg = G_addSp3(self.fightStationPanel, getCenterPoint(self.fightStationPanel), string.format("crazypet_stationbg%d.png", stationId), {anchorCcp = ccp(0.5, 0.5), zorder = 2})
    local curStationLb = G_addLb(curStationBg, getCenterPoint(curStationBg), getlocal(string.format("crazytank_pet_station%d", stationId)), G_getLS(18, 18), {anchorCcp = ccp(0.5, 0.5)})

    if not self.isPreview then
        local secondStationBg = G_addSp3(self.fightStationPanel, ccp(G_getPx(curStationBg) + 15, G_getPy(curStationBg) + 1), string.format("crazypet_stationbg%d.png", secondStationId), {anchorCcp = ccp(0.5, 0.5)})
        local secondStationLb = G_addLb(secondStationBg, getCenterPoint(secondStationBg), getlocal(string.format("crazytank_pet_station%d", secondStationId)), G_getLS(18, 18), {anchorCcp = ccp(0.5, 0.5)})

        local changeBtn = G_addSp3(self.fightStationPanel, ccp(G_getPx(secondStationBg) + 10, G_getPy(secondStationBg) + 10), "crazypet_fight_change.png", {anchorCcp = ccp(0.5, 0.5)})

        --站位切换信息
        local stationBg = G_addScale9Sp2(self.fightStationPanel, getCenterPoint(self.fightStationPanel), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(65, 65), {anchorCcp = ccp(0.5, 0.5),clickWait=true, callFun = function (...)
            if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 267 then
                crazyTankGuideMgr:setGuideStepField(268)
                crazyTankGuideMgr:toNextStep()
            end

            crazytankVoApi:sockRequest("pet.petlock", {t = 2, p = self.slotId}, function (...)

                self.pet = crazytankVoApi:getPetByGridId(self.slotId)
                local stationId = self.pet[4]
                self:refreshFightStation()

                G_showTipsDialog(getlocal(string.format("crazytank_pet_station_ex%d", stationId)))

            end)

        end, priority = -(self.layerNum - 1) * 20 - 4, opacity = 0})

        local changeLb = G_addLb(self.fightStationPanel, ccp(G_getPx(curStationBg), G_getPy(curStationBg) - 15), getlocal("crazypet_station_change"), G_getLS(16, 16), {anchorCcp = ccp(0.5, 1)})    
        self.stationBg = stationBg
    end
end

--宠物升级确认，批量选择经验点进行升级
function crazytankPetSmallDialog:showConfirmUpgradeDialog(pet, slotId, callback, layerNum)
    crazytankPetSmallDialog:create():initConfirmUpgradeDialog(pet, slotId, callback, layerNum)
end

function crazytankPetSmallDialog:initConfirmUpgradeDialog(pet, slotId, callback, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "pet_upgrade_confirm"

    -- G_ap("public/crazytank/crazytank_mount", 1, true)

    self.pet = pet
    self.slotId = slotId
    self.petcfg = crazytankVoApi:getPetCfg()
    self.vo = crazytankVoApi:getVo()
    self.crazypet = self.vo.pet or {}
    self.maxLv = #self.petcfg.petlv + 1

    local petId, level, exp = self.pet[1], self.pet[2], self.pet[3]
    local needexp = self.petcfg.petlv[level + 1]

    local totalexp = self.crazypet.exp or 0

    local sd_w, sd_h = 550, 350

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_getNewDialogBg2(CCSizeMake(sd_w, sd_h), self.layerNum)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local ownTextLb = G_addWrapLb2(self.bgLayer, ccp(30, sd_h - 60), getlocal("crazytank_pet_expown"), G_getLS(20, 18), 200, {anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    self.expStatusLb = G_addLb(self.bgLayer, ccp(G_getPx(ownTextLb) + G_getW(ownTextLb), G_getPy(ownTextLb)), string.format("%d/%d", 0, totalexp), G_getLS(20, 18), {anchorCcp = ccp(0, 0.5)})

    local startLvStr = string.format("%s(%d/%d)", getlocal("fightLevel", {level}), exp, needexp)
    self.curLevelLb = G_addLb(self.bgLayer, ccp(sd_w * 0.5 - 120, sd_h - 170), startLvStr, G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5)})

    self.targetLevelLb = G_addLb(self.bgLayer, ccp(sd_w * 0.5 + 120, sd_h - 170), startLvStr, G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5)})

    self.targetLvStr = startLvStr

    self.useexp = 0
    self.maxexp = crazytankVoApi:getPetExpNeedMax(self.slotId)
    self.maxexp = math.min(self.maxexp, totalexp)

    self.targetLv, self.targetExp, self.targetNeedExp = 0, 0, 0

    local slider = G_addSlider(self.bgLayer, ccp(sd_w * 0.5, sd_h - 120), function (count)

        self.useexp = count

        self.targetLv, self.targetExp = crazytankVoApi:getPetGrowupByAddExp(self.slotId, self.useexp)
        if self.targetLv >= self.maxLv then
            self.useexp = self.maxexp
            self.targetNeedExp = self.petcfg.petlv[self.maxLv]
        else
            self.targetNeedExp = self.petcfg.petlv[self.targetLv + 1]
        end

        self.targetLvStr = string.format("%s(%d/%d)", getlocal("fightLevel", {self.targetLv}), self.targetExp, self.targetNeedExp)
        self.targetLevelLb:setString(self.targetLvStr)
        self.expStatusLb:setString(string.format("%d/%d", self.useexp, totalexp))

        if self.useexp > 0 then
            self.confirmBtn:setEnabled(true)
        end

    end, {anchorCcp = ccp(0.5, 0.5), minValue = 0, maxValue = self.maxexp, startValue = 0, priority = -(self.layerNum - 1) * 20 - 3, scale = 1})

    self.confirmBtn, self.confirmMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 65), {getlocal("confirm"), G_getLS(24, 22), G_ColorBlack}, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", function (...)

        crazytankVoApi:sockRequest("pet.uplv", {p = self.slotId, e = self.useexp}, function (data)

            if callback and type(callback) == "function" then
                callback()
            end

        end)

        self:close()

    end, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))

    self.confirmBtn:setEnabled(false)

    local closeBtn = G_addSp3(self.bgLayer, ccp(0, 0), "crazytank_redclosebtn.png", {anchorCcp = Anchor.MiddleCenter, flipY = true, callFun = function (...)

        self:close()

    end, priority = -(self.layerNum - 1) * 20 - 6, clickWait = true})

    G_setP(closeBtn, ccp(sd_w - G_getW(closeBtn) * 0.5 - 2, sd_h - G_getH(closeBtn) * 0.5 - 2))

    G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

    end, opacity = 255 * 0.7, priority = -(self.layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

--宠物兑换
function crazytankPetSmallDialog:showPetExchangeDialog(layerNum)
    crazytankPetSmallDialog:create():initPetExchangeDialog(layerNum)
end

function crazytankPetSmallDialog:initPetExchangeDialog(layerNum)
    self.callback = callback
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "pet_exchange"

    local sd_w, sd_h = 570, 870

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_getNewDialogBg(CCSizeMake(sd_w, sd_h), getlocal("crazypet_extitle"), G_getLS(30, 25), nil, self.layerNum, true, function (...)

        self:close()

    end)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.petcfg = crazytankVoApi:getPetCfg()
    local cellNum = #self.petcfg.petdebris

    --ra 品质 对应品质 宠物蛋的道具id
    local parr = {"p17", "p24", "p25", "p26", "p27", "p28", "p29"}

    local tvWidth, tvHeight = sd_w - 30, 790
    local cellHeight = 90
    local rIconWidth = 75

    self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), cellNum, function ()
        return CCSizeMake(tvWidth, tvHeight)
    end, function (cell, cellSize, idx, cellNum)

        local w = idx + 1

        local exinfo = self.petcfg.petdebris[w]

        local costItem = getItemFromServer(string.format("crazytank_%s", exinfo.cost), exinfo.costnum)
        local targetItem
        if exinfo.re then
            targetItem = FormatItem(exinfo.re)[1]
        else
            targetItem = getItemFromServer(string.format("crazytank_%s", parr[exinfo.ra]), 1)
        end

        local targetIconSp = G_getItemIcon2(targetItem, rIconWidth, true, self.layerNum + 1, nil, {priority = -(self.layerNum - 1) * 20 - 2, isNumShow = false})
        targetIconSp:setAnchorPoint(ccp(0.5, 0.5))
        targetIconSp:setPosition(ccp(rIconWidth * 0.5 + 10, cellHeight * 0.5))
        cell:addChild(targetIconSp)

        local costIconSp = G_getItemIcon2(costItem, rIconWidth, true, self.layerNum + 1, nil, {priority = -(self.layerNum - 1) * 20 - 2, isNumShow = false})
        costIconSp:setAnchorPoint(ccp(0.5, 0.5))
        costIconSp:setPosition(ccp(G_getPx(targetIconSp) + rIconWidth + 45, cellHeight * 0.5))
        cell:addChild(costIconSp)

        local ownNum = crazytankVoApi:getPropNum(costItem.key)
        local ownLb = G_addLb(cell, ccp(250, cellHeight * 0.5), ownNum, G_getLS(20, 20), {anchorCcp = ccp(0, 0.5)})
        local costLb = G_addLb(cell, ccp(G_getPx(ownLb) + G_getW(ownLb), cellHeight * 0.5), string.format("/%d", costItem.num), G_getLS(20, 20), {anchorCcp = ccp(0, 0.5)})

        local confirmBtn, confirmMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 65), {getlocal("confirm"), G_getLS(24, 22), G_ColorBlack}, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", function (...)

            crazytankVoApi:sockRequest("pet.uplv", {p = self.slotId, e = self.useexp}, function (data)

                if callback and type(callback) == "function" then
                    callback()
                end

            end)

            self:close()

        end, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))
    end)
    self.tv:setPosition(ccp(0, 3))
    self.tv:setTableViewTouchPriority(priority - 2)
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:recoverToRecordPoint(ccp(0, 0))
    self.bgLayer:addChild(self.tv)

    G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

    end, opacity = 255 * 0.7, priority = -(self.layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

--宠物影响的坦克属性关联详情
function crazytankPetSmallDialog:showPetTanksxglDialog(layerNum)
    crazytankPetSmallDialog:create():initPetTanksxglDialog(layerNum)
end

function crazytankPetSmallDialog:initPetTanksxglDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "pet_tank_sxgl"
    -- G_ap("public/crazytank/crazytank_mount", 1, true)

    local sd_w, sd_h = 546, 850

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local bgSprite,closeBtn,closeBtnMenu =  G_CreateCrazytank_SmallDialog1(CCSizeMake(sd_w, sd_h), {getlocal("crazypet_tank_sxglTitle")},function ()
        self:close()
    end, self.layerNum,{addBlackBg = true})
    self.bgLayer = bgSprite
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    -- local mainBg = G_addSp_noPlist(self.bgLayer, "public/crazytank/crazypet_sxgl_banber.jpg", ccp(sd_w * 0.5, sd_h - 68), {anchorCcp = ccp(0.5, 1)})

    self.petcfg = crazytankVoApi:getPetCfg()

    local tankhb = self.petcfg.tankhb

    local maxLv = crazytankVoApi:getCurrentPetMaxLv()

    local unlockLv, nextMaxLv = 0, maxLv
    for k, v in pairs(tankhb) do
        if maxLv >= v.num then
            unlockLv = k
        end
    end

    local max = #tankhb
    if unlockLv >= max then
        unlockLv = max
        nextMaxLv = tankhb[unlockLv].num
    else
        nextMaxLv = tankhb[unlockLv + 1].num
    end

    local starNum = unlockLv % 3 --徽章星级
    if unlockLv > 0 and starNum == 0 then
        starNum = 3
    end

    local badgeLv = unlockLv == 0 and 1 or math.ceil(unlockLv / 3) --徽章等级

    local badgeProgressBg = G_addSp3(mainBg, ccp(G_getW(mainBg) * 0.5, G_getH(mainBg) - 260), "crazytank_newPro2Bg.png", {anchorCcp = Anchor.MiddleCenter,scale = 1.1})

    local badgeProgressTimer = AddProgramTimer(badgeProgressBg, ccp(0, 0), 24, 25, unlockLv >= max and getlocal("donatePointMax") or string.format("%d/%d", maxLv, nextMaxLv), nil, "crazytank_newPro2.png", 26, nil, nil, nil, nil, 18)
    badgeProgressTimer:setAnchorPoint(ccp(0.5, 0.5))
    badgeProgressTimer:setPosition(getCenterPoint(badgeProgressBg))
    badgeProgressTimer:setPercentage(maxLv / nextMaxLv * 100)

    local badgeIconSp = G_addSp3(mainBg, ccp(G_getW(mainBg) * 0.5, G_getH(mainBg) - 100), string.format("crazypet_hz_icon%d.png", badgeLv), {anchorCcp = ccp(0.5, 0.5),childNum = 1})

    if starNum then
        local sx, sy = G_getCenterSx(G_getW(mainBg), 28, starNum, 4), G_getH(mainBg) - 185
        for k = 1, starNum do
            G_addSp3(mainBg, ccp(sx + (k - 1) * (28 + 4), sy), "crazytank_newStar.png", {anchorCcp = ccp(0.5, 0.5)})
        end
    end

    local unlockLvLb = G_addLb(mainBg, ccp(G_getW(mainBg) * 0.5, G_getH(mainBg) - 239), getlocal("fightLevel", {unlockLv}), G_getLS(18, 18), {anchorCcp = ccp(0.5, 0.5)})

    G_setP(unlockLvLb, ccp(G_getW(mainBg) * 0.5, G_getPy(badgeProgressBg) + 30))
    G_setP(badgeProgressBg, ccp(G_getW(mainBg) * 0.5, G_getPy(badgeProgressBg)))

    local tipIconSp = G_addSp3(mainBg, ccp(0, 0), "crazypet_tipinfo.png", {anchorCcp = ccp(0, 0.5)})

    local tipStr = getlocal("crazypet_tank_sxgltip", {nextMaxLv - maxLv})
    local tipLb = G_addWrapLb2(mainBg, ccp(0, 0), tipStr, G_getLS(18, 16), 450, {anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})
    local tmtipLb = GetTTFLabel(tipStr, G_getLS(18, 16))
    local tipw = G_getW(tmtipLb)
    if tipw >= G_getW(tipLb) then
        tipw = G_getW(tipLb)
    end
    local realw = G_getW(tipIconSp, true) + tipw
    G_setP(tipIconSp, ccp(G_getW(mainBg) * 0.5 - realw * 0.5, G_getH(mainBg) - 320))
    G_setP(tipLb, ccp(G_getPx(tipIconSp) + G_getW(tipIconSp, true), G_getPy(tipIconSp)))

    -- -455 -422
    local tvkuangSp = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 422), "crazytank_newTitleBg1.png", CCRect(150, 80, 1, 1), CCSizeMake(514, 376+33), {anchorCcp = ccp(0.5, 1)})
    local titleBg = G_addSp3(self.bgLayer, ccp(sd_w * 0.5, sd_h - 422), "crazypet_titlebg5.jpg", {anchorCcp = ccp(0.5, 1),opacity=0,childNum=9})
    local idxPos, valuePos = ccp(92, G_getH(titleBg) * 0.5), ccp(390, G_getH(titleBg) * 0.5)

    G_addWrapLb2(titleBg, idxPos, getlocal("crazypet_tank_sxgl_title1"), G_getLS(22, 20), 150, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    G_addWrapLb2(titleBg, valuePos, getlocal("crazypet_tank_sxgl_title2"), G_getLS(22, 20), 300, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    local tvWidth, tvHeight, cellHeight, cellNum = G_getW(tvkuangSp), G_getH(tvkuangSp) - 10 - 33, 76, #tankhb

    self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), cellNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local isUnlock = false
        if unlockLv >= (idx + 1) then
            isUnlock = true
        end

        local itemBg = G_addSp3(cell, ccp(tvWidth * 0.5, cellHeight), "crazytank_newCellBg"..((isUnlock == true) and 1 or 2)..".png", {anchorCcp = Anchor.UpperCenter, isgray = (isUnlock == false) and true or false})

        local idxLb = G_addLb(itemBg, ccp(83, G_getH(itemBg) * 0.5), idx + 1, G_getLS(18, 16), {anchorCcp = ccp(0.5, 0.5)})

        local attriname = getlocal(buffEffectCfg[buffKeyMatchCodeCfg[tankhb[idx + 1].bf]].name)
        local attrivalueLb = G_addWrapLb2(itemBg, ccp(380, G_getH(itemBg) * 0.5), string.format("%s+%s", attriname, tankhb[idx + 1].vl), G_getLS(18, 16), 220, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

        if unlockLv >= (idx + 1) then
            idxLb:setColor(ccc3(255,255,255))
            attrivalueLb:setColor(ccc3(255,255,255))
        else
            idxLb:setColor(G_ColorGray2)
            attrivalueLb:setColor(G_ColorGray2)
        end
    end)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(0, 5))
    self.tv:setMaxDisToBottomOrTop(80)

    local showCurCellIdx = unlockLv == 0 and unlockLv or ( unlockLv < cellNum - 4 and unlockLv - 1 or cellNum - 5 )
    local recordPoint = self.tv:getRecordPoint()
    self.tv:recoverToRecordPoint(ccp(recordPoint.x, recordPoint.y + showCurCellIdx * cellHeight))

    tvkuangSp:addChild(self.tv, 2)

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankPetSmallDialog:showPetSkillDetailDialog(sid, level, layerNum)
    crazytankPetSmallDialog:create():initPetSkillDetailDialog(sid, level, layerNum)
end

function crazytankPetSmallDialog:initPetSkillDetailDialog(sid, level, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "pet_skill_detail"

    local skillCfg = crazytankVoApi:getPetCfg().petskills[sid]

    local sd_w, sd_h = 370, 500

    local iconSize = 65

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local bgSprite,closeBtn,closeBtnMenu =  G_CreateCrazytank_SmallDialog2(CCSizeMake(sd_w, sd_h), function ()
        self:close()
    end, self.layerNum,{addBlackBg = true})
    self.bgLayer = bgSprite
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local skillIconSp = crazytankVoApi:getPetSkillIcon(sid, function (...) end)
    skillIconSp:setAnchorPoint(ccp(0.5, 0.5))
    skillIconSp:setPosition(ccp(sd_w/2, sd_h - 80 + G_getLS(0,30)))
    skillIconSp:setScale(iconSize / G_getW(skillIconSp))
    self.bgLayer:addChild(skillIconSp)
    G_addSp3(skillIconSp, ccp(G_getW(skillIconSp)/2, G_getH(skillIconSp)/2), "crazytank_newSkillBg.png", {anchorCcp = ccp(0.5, 0.5),childNum = -1})

    local namePosX, namePosY = G_getPx(skillIconSp) + G_getW(skillIconSp, true) + 10, G_getPy(skillIconSp) - G_getH(skillIconSp, true) * 0.5 - 15

    local nameLb = G_addWrapLb2(self.bgLayer, ccp(sd_w/2, namePosY), getlocal("fightLevel", {level}).." "..getlocal(string.format("crazypet_skill_name_%d", sid)), G_getLS(22, 18), 250, {anchorCcp = ccp(0.5, 1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})

    -- local skillLevelLb = G_addLb(self.bgLayer, ccp(namePosX, G_getPy(skillIconSp) - 15), getlocal("fightLevel", {level}), 20, {anchorCcp = ccp(0, 1)})

    local skillDescTvBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, 15), "crazytank_equipSelNewBg1.png", CCRect(6, 6, 2, 2), CCSizeMake(350, 316), {anchorCcp = ccp(0.5, 0)})

    local tvWidth, tvHeight = G_getW(skillDescTvBg) - 10, G_getH(skillDescTvBg) - 10
    local skillMaxLv = #skillCfg.slv

    local w, g, f = G_ColorWhite, G_ColorGreen, G_ColorGray2
    local descColorTb = {w, g, w, g, w, g, w, g, w, g}
    local descGrayColorTb = {f, f, f, f, f, f, f, f, f, f}

    local descFontSize, descWidth = G_getLS(18, 16), 270

    self.cellHeightTb = {}
    
    for k = 1, skillMaxLv do
        local str = crazytankVoApi:getPetSkillDesc(sid, k)
        local descLb, height = G_getRichTextLabel(str, {}, descFontSize, descWidth, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        height = height + 15

        if k > level then
            local descLb = GetTTFLabelWrap(str, descFontSize, CCSizeMake(descWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, nil, true)

            height = G_getH(descLb) + 15

            local tipStr = getlocal("crazypet_skill_unlocklv", {skillCfg.slv[k]})
            local unlockLb = GetTTFLabelWrap(tipStr, descFontSize, CCSizeMake(descWidth, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
            height = height + G_getH(unlockLb)
        end

        self.cellHeightTb[k] = height
    end


    local descTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), skillMaxLv, function (idx, cellCount)
        return CCSizeMake(tvWidth, self.cellHeightTb[idx + 1])
    end, function(cell, cellSize, idx, cellNum)
        
        local cellHeight = self.cellHeightTb[idx + 1]
        local posFixX = 10
        local skillLvLb = G_addLb(cell, ccp(10, cellHeight - 5), getlocal("fightLevel", {idx + 1}), descFontSize, {anchorCcp = ccp(0, 1)})
        G_addSp3(skillLvLb, ccp(G_getW(skillLvLb)/2, G_getH(skillLvLb)/2), "crazytank_newLvbg1.png", {anchorCcp = ccp(0.5, 0.5),childNum = -1})

        local str = crazytankVoApi:getPetSkillDesc(sid, idx + 1)
        local descLb, height = G_getRichTextLabel(str, (idx + 1) > level and descGrayColorTb or descColorTb, descFontSize, descWidth, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0, 1))
        descLb:setPosition(ccp(tvWidth/2, cellHeight - 5))
        cell:addChild(descLb)

        local tempNameLb = GetTTFLabel(str, descFontSize)
        local tempLbWidth = G_getW(tempNameLb)
        if tempLbWidth > descWidth then
            tempLbWidth = descWidth
        end
        skillLvLb:setPositionX(tvWidth/2-(G_getW(skillLvLb) + 18 + tempLbWidth)/2+posFixX)
        descLb:setPositionX(skillLvLb:getPositionX() + G_getW(skillLvLb) + 18)
    
        if (idx + 1) > level then
            local tipStr = getlocal("crazypet_skill_unlocklv", {skillCfg.slv[idx + 1]})
            local unlockLb = GetTTFLabelWrap(tipStr, descFontSize, CCSizeMake(descWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            unlockLb:setAnchorPoint(ccp(0, 1))
            unlockLb:setPosition(ccp(skillLvLb:getPositionX() + G_getW(skillLvLb) + 18, G_getPy(descLb) - height - 3))
            unlockLb:setColor(G_ColorRed)
            cell:addChild(unlockLb)
        end

    end)
    descTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    descTv:setPosition(ccp(5, 5))
    descTv:setMaxDisToBottomOrTop(80)
    skillDescTvBg:addChild(descTv)

    sceneGame:addChild(self.dialogLayer, self.layerNum)

end

function crazytankPetSmallDialog:showPetSkillListDialog(layerNum)
    crazytankPetSmallDialog:create():initPetSkillListDialog(layerNum)
end

function crazytankPetSmallDialog:initPetSkillListDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true

    local sd_w, sd_h = 570, 900

    local iw = 75

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_getNewDialogBg2(CCSizeMake(sd_w, sd_h), self.layerNum)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local sx, sy = G_getCenterSx(sd_w, iw, 6, 5), sd_h - 70

    for m = 1, 8 do
        for n = 1, 6 do
            local sid = (m - 1) * 6 + n
            if sid >= 3 then
                local skillIconSp = crazytankVoApi:getPetSkillIcon(sid, function ( ... )
                    crazytankPetSmallDialog:showPetSkillDetailDialog(sid, 1, self.layerNum + 1)
                end)
                skillIconSp:setAnchorPoint(ccp(0.5, 0.5))
                skillIconSp:setPosition(ccp(sx + (n - 1) * 80, sy))
                skillIconSp:setScale(iw / G_getW(skillIconSp))
                skillIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                self.bgLayer:addChild(skillIconSp)
            end
        end

        sy = sy - 80
    end

    local closeBtn = G_addSp3(self.bgLayer, ccp(0, 0), "crazytank_redclosebtn.png", {anchorCcp = Anchor.MiddleCenter, flipY = true, callFun = function (...)

        self:close()

    end, priority = -(self.layerNum - 1) * 20 - 6, clickWait = true})

    G_setP(closeBtn, ccp(sd_w - G_getW(closeBtn) * 0.5 - 2, sd_h - G_getH(closeBtn) * 0.5 - 2))

    G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

        self:close()

    end, opacity = 255 * 0.7, priority = -(self.layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    G_addArrowPrompt(self.bgLayer, nil, -70)
end

function crazytankPetSmallDialog:tick()

end

function crazytankPetSmallDialog:dispose()
    if self.callback and type(self.callback) == "function" then
        self.callback()
    end

    if self.sd_type == "pet_upgrade_confirm" then
        G_rp("public/crazytank/crazytank_mount", 1)
    elseif self.sd_type == "pet_growup_detail" then
        G_rp("public/crazytank/crazytank_mount", 1)
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/crazypet_growup_banner.jpg")
    elseif self.sd_type == "pet_tank_sxgl" then
        G_rp("public/crazytank/crazytank_mount", 1)
    end

    self.sd_type = nil
    self.composeTb = {}

    crazytankVoApi:removeShowedDialog(self)
end

return crazytankPetSmallDialog
