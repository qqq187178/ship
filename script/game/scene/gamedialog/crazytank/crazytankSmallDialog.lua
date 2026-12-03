local crazytankSmallDialog = class("crazytankSmallDialog", smallDialog:new())

function crazytankSmallDialog:ctor()
    crazytankVoApi:addShowedDialog(self)
end
--系统属性详情
function crazytankSmallDialog:showAttributesDetailDialog(vo, layerNum)
    crazytankSmallDialog:create():initAttributesDetailDialog(vo, layerNum)
end

function crazytankSmallDialog:initAttributesDetailDialog(vo, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "crazytank_attributes_detail"

    local fontSize, nameWidth = G_getLS(18, 16), 150

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local bgSprite,titleLb,closeBtn,closeMenu = G_CreateCrazytank_SmallDialog3(CCSize(395,674), {getlocal("planeRefit_attributeDetails")}, function ()
        self:close()
    end, self.layerNum,{addBlackBg = true})
    self.bgLayer = bgSprite
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.bgSize = CCSize(G_getW(self.bgLayer), G_getH(self.bgLayer))

    local titleW = G_getW(titleLb)

    local attributes = {}
    if vo.attributesDetail and type(vo.attributesDetail) == "table" then
        for k, v in pairs(vo.attributesDetail) do
            if v.role == 1 then
                attributes = v
                do break end
            end
        end
    else
        attributes = crazytankVoApi:getAttributes(vo)
    end

    local sortkey = crazytankVoApi.attributesKeySort

    local tvWidth, tvHeight = self.bgSize.width - 40, 590
    local attrinum = 2

    local cellHeightTb = {}
    cellHeightTb[1] = 60
    cellHeightTb[2] = 60
    local textHTb = {}
    for i = 1, 4, 1 do
        local nameLb = GetTTFLabelWrap(getlocal(string.format("crazytank_property_%s", sortkey[i]), {""}), fontSize, CCSizeMake(nameWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        cellHeightTb[1] = cellHeightTb[1] + G_getH(nameLb) + 10
        textHTb[i] = G_getH(nameLb) + 10
    end
    for i = 5, #sortkey, 1 do
        local nameLb = GetTTFLabelWrap(getlocal(string.format("crazytank_property_%s", sortkey[i]), {""}), fontSize, CCSizeMake(nameWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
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
            G_addLb(titleBg, getCenterPoint(titleBg), getlocal("crazytank_newUI_lb1"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5),fColor = ccc3(161,161,161)})
            for i = 1, 4, 1 do
                local ek = sortkey[i]
                local nameLb = G_addWrapLb2(cellBg, ccp(30, textPosY), getlocal(string.format("crazytank_property_%s", ek), {""}), fontSize, nameWidth, {anchorCcp = ccp(0,0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter,fColor = ccc3(161,161,161)})
                local valueLb = G_addLb(cellBg, ccp(tvWidth - 30, G_getPy(nameLb)), crazytankVoApi:formatAttributeValue(ek, (attributes[ek] or 0)), fontSize, {anchorCcp = ccp(1,0.5)})
                textPosY = textPosY - textHTb[i]
            end
        elseif idx == 1 then
            local cellBg = G_addScale9Sp2(cell, ccp(0,0), "crazytank_newUIBg6.png", CCRect(5, 17, 1, 1), CCSizeMake(tvWidth, cellHeightTb[2]), {anchorCcp = ccp(0,0), opacity = 255*0.3,zorder=0})
            local textPosY = cellHeightTb[2] - 60
            local titleBg = G_addSp3(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)-25), "crazytank_newTitleBg2.png", {anchorCcp = ccp(0.5, 0.5)})
            G_addLb(titleBg, getCenterPoint(titleBg), getlocal("crazytank_newUI_lb2"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5),fColor = ccc3(161,161,161)})
            for i = 5, #sortkey, 1 do
                local ek = sortkey[i]
                local nameLb = G_addWrapLb2(cellBg, ccp(30, textPosY), getlocal(string.format("crazytank_property_%s", ek), {""}), fontSize, nameWidth, {anchorCcp = ccp(0,0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter,fColor = ccc3(161,161,161)})
                local valueLb = G_addLb(cellBg, ccp(tvWidth - 30, G_getPy(nameLb)), crazytankVoApi:formatAttributeValue(ek, (attributes[ek] or 0)), fontSize, {anchorCcp = ccp(1,0.5)})
                textPosY = textPosY - textHTb[i]
            end
        end
    end)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(20, 40))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 2)

    self.dirArrowSp = G_addSp3(self.bgLayer, ccp(self.bgSize.width * 0.5, 25), "crazytank_newArrowDown.png", {anchorCcp = Anchor.MiddleCenter, scale = 1.2})

    --属性描述详情
    local infoBtn = G_addMenuInfo2(self.bgLayer, self.layerNum, ccp(G_getPx(titleLb) + titleW * 0.5 + 24, G_getPy(titleLb)), {}, nil, 0.8*0.8, G_getLS(22, 22), function ()

        local strTb, formatTb = {}, {}
        for k, v in pairs(crazytankVoApi.attributesKeySort) do
            local args, format = {}, {}
            table.insert(strTb, getlocal(string.format("crazytank_property_%s", v), {""}) .. getlocal(string.format("crazytank_propertydesc_%s", v), args))
            table.insert(formatTb, format)
        end
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:initStrInfo1(self.layerNum + 1, true, true, nil, getlocal("planeRefit_attributeDetails"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 12, zorder = 5})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

--装备属性详情
function crazytankSmallDialog:showEquipAttributesDetailDialog(equip, layerNum, isPreview, previewVo)
    crazytankSmallDialog:create():initEquipAttributesDetailDialog(equip, layerNum, isPreview, previewVo)
end

function crazytankSmallDialog:initEquipAttributesDetailDialog(equip, layerNum, isPreview, previewVo)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "equipattributes_detail"
    self.isPreview = isPreview
    self.previewVo = previewVo
    base:addNeedRefresh(self)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self:createEquipAttributesDetailView(equip)

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    if not self.isPreview then
        self.refreshListener = function (event, data)
            if data.action == "fumo" or data.action == "cancelfumo" then
                self:createEquipAttributesDetailView(equip)
            end
        end
        eventDispatcher:addEventListener("equip.refresh", self.refreshListener)    
    end
end

function crazytankSmallDialog:createEquipAttributesDetailView(equip)
    if self.bgLayer and tolua.cast(self.bgLayer, "CCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
        self.contentLayer = nil
        self.fumoStatusLb = nil

        self.changeTankBtn = nil
        self.equipRedPoint = nil
    end
    local sd_w, sd_h = 375, 0
    local fontSize, smallFontSize = G_getLS(22, 18), G_getLS(20, 16)

    self.contentLayer = CCNode:create()
    self.contentLayer:setAnchorPoint(Anchor.UpperCenter)
    self.contentLayer:setContentSize(CCSizeMake(sd_w, 0))

    local cfg = crazytankVoApi:getCfg()

    local itemposy = -45

    local eId, eLevel, eQuality, eAttributes = equip[1], equip[2], equip[3], equip[4]
    local equipIconSp = crazytankVoApi:getEquipIcon(eId, 0, eQuality)
    equipIconSp:setAnchorPoint(Anchor.UpperLeft)
    equipIconSp:setPosition(ccp(10, itemposy))
    self.contentLayer:addChild(equipIconSp)

    local eindex = tonumber(RemoveFirstChar(crazytankVoApi:getEquipIndexById(eId)))
    local fumodata = crazytankVoApi:getFumoData(eindex, self.previewVo)
    local fumoLv, fumoJd, fumoActivedEt = (fumodata[1] or 0), (fumodata[2] or 0), (fumodata[3] or 0)
    if fumoActivedEt > base.serverTime then
        local fumoMark = G_addSp3(equipIconSp, ccp(0, 0), "crazytank_fumomark.png", {anchorCcp = Anchor.MiddleLeft})
        if fumoLv > 0 then
            local fumoLvLb = G_addLb(equipIconSp, ccp(0, 0), tostring(fumoLv), 20, {anchorCcp = Anchor.MiddleLeft, bold = true, fColor = G_ColorBlue3})
            G_setP(fumoLvLb, ccp(G_getW(fumoLvLb) * 0.5 + 2, G_getH(equipIconSp) - 14))
            G_setP(fumoMark, ccp(G_getPx(fumoLvLb) + G_getW(fumoLvLb) - 4, G_getPy(fumoLvLb)))
        else
            G_setP(fumoMark, ccp(0, G_getH(equipIconSp) - 14))
        end
    end

    itemposy = itemposy - G_getH(equipIconSp) - 30

    local nameFontWidth = G_getLS(180, 280)
    local nameStr, color = crazytankVoApi:getEquipNameAndColor(eId, eQuality)
    local nameLb = G_addWrapLb2(self.contentLayer, ccp(G_getPx(equipIconSp) + G_getW(equipIconSp) + 10, G_getPy(equipIconSp)), nameStr, G_getLS(22, 16), nameFontWidth, {anchorCcp = Anchor.UpperLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop, fColor = color, bold = true})

    local equiplvBg = G_addSp3(self.contentLayer, ccp(0, 0), "crazytank_newLvbg.png", {anchorCcp = Anchor.MiddleLeft})
    local equipLvLb = G_addLb(equiplvBg, ccp(10, G_getH(equiplvBg) * 0.5), getlocal("fightLevel", {"  "..eLevel}), smallFontSize, {anchorCcp = Anchor.MiddleLeft})
    G_setP(equiplvBg, ccp(G_getPx(nameLb), G_getPy(equipIconSp) - G_getH(equipIconSp) + G_getH(equiplvBg) * 0.5 + 5))

    if not self.isPreview then
        local changeTankBtn, changeTankMenu = G_createBotton(self.contentLayer, ccp(G_getPx(equiplvBg) + 185, G_getPy(equiplvBg) + 32), {""}, "crazytank_newtankListIcon1.png", "crazytank_newtankListIcon1.png", "crazytank_newtankListIcon1.png", function (...)

            crazytankSmallDialog:showTankSelectDialog(self.layerNum + 1)

        end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))
        
        self.changeTankBtn = changeTankBtn

        local equipRedPoint = G_addSp3(self.changeTankBtn,ccp(40,36), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5),scale=0.7})
        equipRedPoint:setVisible(false)
        self.equipRedPoint = equipRedPoint

        G_addLb(changeTankBtn, ccp(G_getW(changeTankBtn)/2, 2), getlocal("crazytank_wg"), G_getLS(18,16), {anchorCcp = ccp(0.5,1)})

        if not G_isZhCNorZhTW() then
            changeTankMenu:setPosition(ccp(G_getPx(equiplvBg) + 190, G_getPy(equiplvBg) + 15))
        end
    end

    local kuangSp = G_addScale9Sp2(self.contentLayer, ccp(0, 0), "crazytank_newUIBg3.png", CCRect(75, 75, 1, 1), CCSizeMake(150, 150), {anchorCcp = Anchor.UpperCenter})

    local attriheight = 0
    local offsetx = 50
    --基础属性
    local baseAttributesTb = {"spd", "hp", "atk", "def"}
    for k, v in pairs(baseAttributesTb) do
        local attributeLb = G_addLb(self.contentLayer, ccp(offsetx, itemposy), getlocal(string.format("crazytank_property_%s", v), {""}), smallFontSize, {anchorCcp = Anchor.UpperLeft,fColor = ccc3(145,145,145)})

        local valueLb = G_addLb(self.contentLayer, ccp(sd_w - offsetx, itemposy), crazytankVoApi:formatAttributeValue(v, eAttributes[k]), smallFontSize, {anchorCcp = Anchor.UpperRight})

        itemposy = itemposy - G_getH(attributeLb) - 10
        attriheight = attriheight + G_getH(attributeLb) + 10
    end

    local attributesIndex = crazytankVoApi.attributesIndex
    --有特殊属性
    if eAttributes[5] and next(eAttributes[5]) then
        if #eAttributes[5] > 1 then
            table.sort(eAttributes[5], function (a, b)
                if attributesIndex[a[1]] < attributesIndex[b[1]] then
                    return true
                end
                return false
            end)
        end
        itemposy = itemposy - 30
        attriheight = attriheight + 30
        G_addScale9Sp2(self.contentLayer, ccp(sd_w * 0.5, itemposy + 15), "crazytank_cutLine.png", CCRect(1, 1, 1, 1), CCSizeMake(279, 3), {anchorCcp = ccp(0.5, 0.5)})

        for k, v in pairs(eAttributes[5]) do
            local attributeLb = G_addLb(self.contentLayer, ccp(offsetx, itemposy), getlocal(string.format("crazytank_property_%s", v[1]), {""}), smallFontSize, {anchorCcp = Anchor.UpperLeft,fColor = ccc3(145,145,145)})

            local valueLb = G_addLb(self.contentLayer, ccp(sd_w - offsetx, itemposy), crazytankVoApi:formatAttributeValue(v[1], v[2]), smallFontSize, {anchorCcp = Anchor.UpperRight})

            itemposy = itemposy - G_getH(attributeLb) - 10
            attriheight = attriheight + G_getH(attributeLb) + 10

            local descLb = G_addWrapLb2(self.contentLayer, ccp(G_getPx(attributeLb), itemposy), crazytankVoApi:getAttributeSimpleDesc(v[1]), smallFontSize, 250, {anchorCcp = Anchor.UpperLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop,fColor = ccc3(96,96,96)})

            itemposy = itemposy - G_getH(descLb) - 10
            attriheight = attriheight + G_getH(descLb) + 10
        end
    end

    local enchantmentBtn, enchantmentMenu = nil, nil
    if  cfg.ecsx and cfg.ecsx[eindex] then
        itemposy = itemposy - 10
        attriheight = attriheight + 10

        local enchantment = cfg.ecsx[eindex]
        local enchantmentInfoBg = G_addScale9Sp2(self.contentLayer, ccp(sd_w * 0.5, itemposy), "crazytank_newUIBg2.png", CCRect(50, 50, 2, 2), CCSizeMake(sd_w - 90, 120), {anchorCcp = ccp(0.5, 1)})

        local nameLb = G_addWrapLb2(enchantmentInfoBg, ccp(5, G_getH(enchantmentInfoBg) - 5), getlocal(string.format("crazytank_property_%s", enchantment.sxtpye), {""}), smallFontSize, 120, {anchorCcp = Anchor.UpperLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop,fColor = ccc3(145,145,145)})

        local descLb = G_addWrapLb2(enchantmentInfoBg, ccp(5, G_getPy(nameLb) - G_getH(nameLb) - 10), crazytankVoApi:getAttributeSimpleDesc(enchantment.sxtpye), G_getLS(18, 16), 250, {anchorCcp = Anchor.UpperLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop,fColor = ccc3(96,96,96)})

        local fumodata = crazytankVoApi:getFumoData(eindex, self.previewVo)
        local fumoLv, fumoJd, fumoActivedEt = (fumodata[1] or 0), (fumodata[2] or 0), (fumodata[3] or 0)

        local valueLb = G_addLb(enchantmentInfoBg, ccp(G_getW(enchantmentInfoBg) - 5, G_getPy(nameLb)), crazytankVoApi:formatAttributeValue(enchantment.sxtpye, enchantment.lvsx[fumoLv + 1]), smallFontSize, {anchorCcp = Anchor.UpperRight})

        itemposy = itemposy - G_getH(enchantmentInfoBg) - 10 - 70
        attriheight = attriheight + G_getH(enchantmentInfoBg) + 10

        local fumoStatusLb = G_addLb(enchantmentInfoBg, ccp(G_getW(enchantmentInfoBg) - 5, 5), getlocal("not_activated"), G_getLS(18, 16), {anchorCcp = Anchor.LowerRight})

        if fumoActivedEt > base.serverTime then --附魔激活中
            fumoStatusLb:setString(GetTimeStrForFleetSlot(fumoActivedEt - base.serverTime))
        end
        self.fumoStatusLb = fumoStatusLb
        self.fumoIndex = eindex

        --附魔
        enchantmentBtn, enchantmentMenu = G_createBotton(self.contentLayer, ccp(sd_w * 0.5, itemposy + 28), {getlocal("crazytank_enchantment"), G_getLS(22, 18),ccc3(0,0,0)}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)
            if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 290 then
                crazyTankGuideMgr:setGuideStepField(291)
                crazyTankGuideMgr:toNextStep()
            end

            if not crazytankVoApi:checkFuncOpen(2) then
                do return end
            end
            local crazytankEquipEnchantmentSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankEquipEnchantmentSmallDialog")
            crazytankEquipEnchantmentSmallDialog:showEquipEnchantmentDialog(eindex, self.layerNum + 1)

        end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))

        if self.isPreview then
            enchantmentBtn:setVisible(false)
            enchantmentBtn:setPositionX(10000000)
            if crazyTankGuideMgr.isGuiding and (crazyTankGuideMgr.curStep == 230 or crazyTankGuideMgr.curStep == 289) then
                crazyTankGuideMgr:endNewGuid()
            end 
        end

        if not crazytankVoApi:isFuncOpen(2, self.previewVo) then
            enchantmentBtn:setEnabled(false)
            G_addScale9Sp2(enchantmentBtn, ccp(G_getW(enchantmentBtn)/2, G_getH(enchantmentBtn)/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(enchantmentBtn), G_getH(enchantmentBtn)), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum-1)*20-5, callFun = function ()
                crazytankVoApi:checkFuncOpen(2)
            end})
            if crazyTankGuideMgr.isGuiding and (crazyTankGuideMgr.curStep == 230 or crazyTankGuideMgr.curStep == 289) then
                crazyTankGuideMgr:endNewGuid()
            end 

        end
    end

    kuangSp:setContentSize(CCSizeMake(sd_w - 20, attriheight + 20))
    kuangSp:setPosition(ccp(sd_w * 0.5, G_getPy(equipIconSp) - G_getH(equipIconSp) - 15))

    sd_h = sd_h + math.abs(itemposy) + 20

    local bgSprite,closeBtn,closeBtnMenu =  G_CreateCrazytank_SmallDialog2(CCSizeMake(sd_w, sd_h), function ()
        self:close()

        if self.refreshListener then
            eventDispatcher:removeEventListener("equip.refresh", self.refreshListener)
            self.refreshListener = nil    
        end
    end, self.layerNum,{addBlackBg = true})
    self.bgLayer = bgSprite
    -- self.bgLayer = G_getNewDialogBg2(CCSizeMake(sd_w, sd_h), self.layerNum)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.contentLayer:setPosition(ccp(sd_w * 0.5, sd_h))
    self.bgLayer:addChild(self.contentLayer)

    if cfg.ecsx and cfg.ecsx[eindex] and not self.isPreview and crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 230 then
        crazyTankGuideMgr:setGuideStepField(231, enchantmentBtn)
        crazyTankGuideMgr:showGuide(231)
    end

    if cfg.ecsx and cfg.ecsx[eindex] and not self.isPreview and crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 289 then
        crazyTankGuideMgr:setGuideStepField(290, enchantmentBtn)
        crazyTankGuideMgr:toNextStep()
    end

end

--宝箱概率详情、升级宝箱页面
function crazytankSmallDialog:showTreasureBoxDetailDialog(layerNum, callback)
    crazytankSmallDialog:create():initTreasureBoxDetailDialog(layerNum, callback)
end

function crazytankSmallDialog:initTreasureBoxDetailDialog(layerNum, callback)
    self.callback = callback
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "treasurebox_detail"

    base:addNeedRefresh(self)

    local sd_w, sd_h = 546, 759

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer, self.titleBg, self.titleLb, self.closeBtnItem, self.closeBtn = G_getNewDialogBg(CCSizeMake(sd_w, sd_h), "", G_getLS(30, 25), nil, self.layerNum, true, function (...)

        self:close()

    end)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setOpacity(0)
    self.titleBg:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    local bgSprie = G_addSp_noPlist(self.bgLayer, "public/crazytank/crazytank_boxProbg.jpg", getCenterPoint(self.bgLayer), {anchorCcp=ccp(0.5, 0.5), childNum=-1,layerNum=self.layerNum})
    G_addSp3(bgSprie, ccp(G_getW(bgSprie)-25,G_getH(bgSprie)-25), "crazytank_newclose.png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=10,clickWait=true,callFun=function () self:close() end})
    G_addWrapLb2(bgSprie, ccp(G_getW(bgSprie)/2,G_getH(bgSprie)-25), getlocal("chestText"), G_getLS(26, 18),210, {anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0, layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 0),callFun=handler(self, self.close)})

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0,layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 1),callFun=handler(self, self.close)})

    G_addScale9Sp2(bgSprie, ccp(sd_w/2, sd_h-55), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(sd_w-24, 350), {anchorCcp = ccp(0.5,1), opacity = 200})
    G_addScale9Sp2(bgSprie, ccp(sd_w/2, sd_h-420), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(sd_w-24, G_getLS(145,180)), {anchorCcp = ccp(0.5,1), opacity = 200})

    self:createTreasureBoxDetailView()

    G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackAlphaBg.png", CCRect(10, 10, 1, 1), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

    end, opacity = 255 * 0.6, priority = -(self.layerNum - 1) * 20 - 1})

    local propCfg = crazytankVoApi:getPropCfg().prop
    local cfg = crazytankVoApi:getCfg()
    local cellWidth,cellHeight = #cfg.boxdrop*85,G_getLS(145,180)
    local listTv
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local rewardCfg = cfg.boxdrop
            local itemPosX = -25--cellWidth-70
            for k, v in pairs(rewardCfg) do
                local item = FormatItem(v.display)[1]
                local itemProperty = 1
                if propCfg[item.key] then
                    itemProperty = propCfg[item.key].ra
                end
                local deDixPosY = 0
                G_addSp3(cell, ccp(itemPosX+(cellWidth)/(#rewardCfg)*k,cellHeight/2-G_getLS(0,deDixPosY)), "crazytank_boxQ_itemBg.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.9})
                G_addSp3(cell, ccp(itemPosX+(cellWidth)/(#rewardCfg)*k,cellHeight/2-G_getLS(0,deDixPosY)), "crazytank_boxQ_itemQ"..itemProperty..".png", {anchorCcp = Anchor.MiddleCenter, scale = 0.9})

                local item = G_addItem(cell, self.layerNum, ccp(itemPosX+(cellWidth)/(#rewardCfg)*k,cellHeight/2-G_getLS(0,deDixPosY)), 70*0.9, FormatItem(v.display)[1], {anchorCcp = ccp(0.5,0.5),isShowNum=false,touchNum=3})
                if FormatItem(v.display)[1].type == "ct" then
                    item:setOpacity(0)
                end
                if self.vo.boxlv < v.boxlv then
                    G_addWrapLb2(cell, ccp(itemPosX+(cellWidth)/(#rewardCfg)*k, G_getPy(item) - G_getH(item, true) * 0.5 - 5), getlocal("functionUnlockStr",{v.boxlv}), G_getLS(18, 16), 90, {anchorCcp = ccp(0.5, 1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop, fColor = ccc3(132,132,132)})
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(505,cellHeight),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    listTv:setAnchorPoint(ccp(0,1))
    listTv:setPosition(20,160 + G_getLS(30,0))
    listTv:setMaxDisToBottomOrTop(80)
    bgSprie:addChild(listTv,3)
    listTv:recoverToRecordPoint(ccp(-20,0))

    G_addWrapLb2(bgSprie, ccp(G_getW(bgSprie)/2,320), getlocal("crazytank_dropItemLb_new"), G_getLS(18, 16), 500, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter,fColor = G_ColorYellowPro})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankSmallDialog:createTreasureBoxDetailView()
    if self.v_panel and tolua.cast(self.v_panel, "CCNode") then
        self.v_panel:removeFromParentAndCleanup(true)
        self.v_panel = nil
    end

    local cfg = crazytankVoApi:getCfg()
    self.vo = crazytankVoApi:getVo()

    local sd_w, sd_h = self.bgSize.width, self.bgSize.height

    local v_panel = CCNode:create()
    v_panel:setContentSize(self.bgSize)

    self.isMaxLevel = false

    local curboxlvcfg = cfg.boxlv[self.vo.boxlv]
    local nextboxlvcfg = nil
    if self.vo.boxlv >= cfg.maxboxlv then
        nextboxlvcfg = cfg.boxlv[self.vo.boxlv]
        self.isMaxLevel = true
    else
        nextboxlvcfg = cfg.boxlv[self.vo.boxlv + 1]
    end

    local curboxlvBg = G_addSp3(v_panel, ccp(20, sd_h - 80), "crazytank_boxlvdetail_curbg_new.png", {anchorCcp = Anchor.MiddleLeft})
    local curboxlvLb = G_addWrapLb2(curboxlvBg, getCenterPoint(curboxlvBg), getlocal("crazytank_boxlv_cur", {self.vo.boxlv}), G_getLS(18, 16), 300, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    local nextboxlvBg = G_addSp3(v_panel, ccp(G_getPx(curboxlvBg) + 260, G_getPy(curboxlvBg)), "crazytank_boxlvdetail_nextbg_new.png", {anchorCcp = Anchor.MiddleLeft})
    local nextboxlvLb = G_addWrapLb2(nextboxlvBg, getCenterPoint(nextboxlvBg), "", G_getLS(18, 16), 160, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter,fColor = ccc3(132,132,132)})
    if self.isMaxLevel then
        nextboxlvLb:setString(getlocal("decorateMax"))
    else
        nextboxlvLb:setString(getlocal("crazytank_boxlv_next", {self.vo.boxlv + 1}))
    end

    local qualitypy = G_getPy(curboxlvBg) - G_getH(curboxlvBg) * 0.5 - 0

    local quality_num = #curboxlvcfg.ra

    for k = 1, quality_num do
        local curQualityBg = G_addScale9Sp2(v_panel, ccp(0, 0), string.format("crazytank_qualityc_%d_new.png", k), CCRect(5, 10, 2, 2), CCSizeMake(263, 33), {anchorCcp = Anchor.MiddleLeft})
        local curQualityRateLb = G_addLb(curQualityBg, getCenterPoint(curQualityBg), string.format("%.2f%%", curboxlvcfg.ra[k] * 100), G_getLS(20, 18), {anchorCcp = Anchor.MiddleCenter,childNum = 2})
        G_addLb(curQualityBg, ccp(G_getW(curQualityBg)/2,G_getH(curQualityBg)/2-2), string.format("%.2f%%", curboxlvcfg.ra[k] * 100), G_getLS(20, 18), {anchorCcp = Anchor.MiddleCenter,fColor = ccc3(0,0,0)})
        G_setP(curQualityBg, ccp(20, qualitypy - G_getH(curQualityBg) * 0.5))

        local nextQualityBg = G_addScale9Sp2(v_panel, ccp(0, 0), string.format("crazytank_qualityn_%d_new.png", k), CCRect(5, 10, 2, 2), CCSizeMake(244, 33), {anchorCcp = Anchor.MiddleLeft})
        local nextQualityRateLb = G_addLb(nextQualityBg, getCenterPoint(nextQualityBg), "", G_getLS(20, 18), {anchorCcp = Anchor.MiddleCenter,childNum = 2})
        if self.isMaxLevel then
            nextQualityRateLb:setString("--")
        else
            nextQualityRateLb:setString(string.format("%.2f%%", nextboxlvcfg.ra[k] * 100))
            G_addLb(nextQualityBg, ccp(G_getW(nextQualityBg)/2,G_getH(nextQualityBg)/2-2), string.format("%.2f%%", nextboxlvcfg.ra[k] * 100), G_getLS(20, 18), {anchorCcp = Anchor.MiddleCenter,fColor = ccc3(0,0,0)})
        end
        G_setP(nextQualityBg, ccp(G_getPx(curQualityBg) + G_getW(curQualityBg), G_getPy(curQualityBg)))

        qualitypy = qualitypy - G_getH(curQualityBg) + 0
    end

    local upgradePanelBg = G_addScale9Sp2(v_panel, ccp(sd_w * 0.5, sd_h - 575), "crazytank_kuang1.png", CCRect(20, 18, 2, 2), CCSizeMake(sd_w, 180), {anchorCcp = ccp(0.5, 1)})
    upgradePanelBg:setOpacity(0)

    local upgradePanelCenterPosY = (G_getH(upgradePanelBg) - 32) * 0.5 + 60

    --宝箱正在升级中
    local upgradeBtn, upgradeMenu = nil, nil
    local speedupBtn, speedupMenu = nil, nil
    self.upgradeBtn = nil
    if self.vo.boxup_et > base.serverTime then
        --加速券
        local p6viewbg = G_addScale9Sp2(upgradePanelBg, ccp(sd_w * 0.5, upgradePanelCenterPosY - 40), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(90, 23), {anchorCcp = ccp(0.5,0.5)})
        local p6sprite = G_addSp3(p6viewbg, ccp(0, G_getH(p6viewbg) * 0.5), "commonPropIcon_crazytank_p3.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.35})
        local p6numLb = G_addLb(p6viewbg, ccp(G_getW(p6viewbg) * 0.5, G_getH(p6viewbg) * 0.5), crazytankVoApi:getPropNum("p3"), 16, {anchorCcp = Anchor.MiddleCenter})
        
        G_createBotton(p6viewbg, ccp(G_getW(p6viewbg) + 1 , G_getH(p6viewbg) * 0.5 ), {}, "crazytank_addbtn.png", "crazytank_addbtn_down.png", "crazytank_addbtn.png", function (...)
            self:close()
            if not crazytankVoApi:checkFuncOpen(10) then
                do return end
            end
            crazytankVoApi:openShopDialog(self.layerNum + 1, 1)
        end, 0.7, -(self.layerNum - 1) * 20 - 5, 3, nil, ccp(0, 0.5))

        --剩余时间
        local upgradeTimeLb = G_addLb(upgradePanelBg, ccp(sd_w * 0.5, upgradePanelCenterPosY), getlocal("crazytank_upgraetime_new", {GetTimeStrForFleetSlot(self.vo.boxup_et - base.serverTime)}), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5), fColor = G_ColorWhite})

        --请求协助
        -- local seekhelpBtn, seekhelpMenu = G_createBotton(upgradePanelBg, ccp(G_getW(upgradePanelBg) - 80, 75), {getlocal("crazytank_seekhelp"), G_getLS(18, 16)}, "creatRoleBtn.png", "creatRoleBtn_Down.png", "creatRoleBtn.png", function (...)

        -- end, 0.5, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

        --加速升级
        speedupBtn, speedupMenu = G_createBotton(v_panel, ccp(sd_w * 0.5, 55), {getlocal("accelerateBuild"), G_getLS(22, 20),ccc3(0,0,0)}, "crazytank_btnT1.png", "crazytank_btnT1.png", "crazytank_btnT1.png", function (...)

            if self.vo.boxup_et < base.serverTime then
                do return end
            end

            crazytankSmallDialog:showSpeedupPropUseDialog(self.layerNum + 1, self.vo.boxup_et - base.serverTime, function (...)

                self:createTreasureBoxDetailView()

            end)

        end, 0.75, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

        self.upgradeTimeLb = upgradeTimeLb
    else
        if self.isMaxLevel then
            G_addLb(upgradePanelBg, ccp(sd_w * 0.5, upgradePanelCenterPosY), getlocal("forces_up_max_level"), G_getLS(24, 22), {anchorCcp = ccp(0.5,0.5)})
        else
            --升级所需时间
            -- local upgradeTimeLb = G_addLb(upgradePanelBg, ccp(sd_w/2, G_getH(upgradePanelBg) - 33), getlocal("crazytank_upgraetime_new", {GetTimeStrForFleetSlot(nextboxlvcfg.time)}), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5)})
            local upgradeTimeLb = G_addLb(upgradePanelBg, ccp(sd_w/2, G_getH(upgradePanelBg) - 33), "", G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5)})

            local lvup = nextboxlvcfg.lvup
            local startPosX = G_getW(upgradePanelBg)/2-(82*(lvup-1)+79+43)/2
            G_addSp3(upgradePanelBg, ccp(startPosX, upgradePanelCenterPosY), "crazytank_newbox.png", {anchorCcp = Anchor.MiddleLeft,scale = 1.3,childNum = 5})
            for k = 1, lvup do
                local duanBg = G_addSp3(upgradePanelBg, ccp(startPosX + 43 + (k - 1) * 82, upgradePanelCenterPosY), "crazytank_bpduanbg_new.png", {anchorCcp = Anchor.MiddleLeft})
                local duanSp = G_addSp3(duanBg, getCenterPoint(duanBg), "crazytank_bpduan_new.png", {anchorCcp = Anchor.MiddleCenter})
                if self.vo.boxup < k then
                    duanSp:setVisible(false)
                end
            end

            --升级消耗
            local r1_sprite = G_addSp3(upgradePanelBg, ccp(9999, 9999), "commonPropIcon_crazytank_p2.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.3})
            local r1_costlb = G_addLb(upgradePanelBg, ccp(9999, 9999), nextboxlvcfg.p2, 20, {anchorCcp = Anchor.MiddleCenter})
            local r1AddBtn,r1AddMenu = G_createBotton(upgradePanelBg, ccp(9999, 9999), {}, "crazytank_addbtn.png", "crazytank_addbtn_down.png", "crazytank_addbtn.png", function (...)
                self:close()
                if not crazytankVoApi:checkFuncOpen(10) then
                    do return end
                end
                crazytankVoApi:openShopDialog(self.layerNum + 1, 2)
            end, 0.7, -(self.layerNum - 1) * 20 - 5, 3, nil, ccp(0, 0.5))

            local rw = G_getW(r1_sprite, true) + G_getW(r1_costlb)

            local cost = nextboxlvcfg.p2
            if self.vo.p2 < cost then
                r1_costlb:setColor(G_ColorRed)
            end

            
            if self.vo.boxup < nextboxlvcfg.lvup then
                local totalW = G_getW(r1_sprite, true) + G_getW(r1_costlb, true)
                G_setP(r1_sprite, ccp(G_getW(upgradePanelBg)/2 - totalW/2 - 30, upgradePanelCenterPosY - 40))
                G_setP(r1_costlb, ccp(G_getW(upgradePanelBg)/2, G_getPy(r1_sprite)))
                G_setP(r1AddMenu, ccp(G_getPx(r1_sprite) + G_getW(r1_sprite, true) + G_getW(r1_costlb, true) + 40, G_getPy(r1_sprite)))

                --购买升级进度
                local buyBtn, buyMenu = G_createBotton(v_panel, ccp(sd_w * 0.5, 55), {getlocal("upgradeBuild"), G_getLS(22, 20),ccc3(0,0,0)}, "crazytank_btnT1.png", "crazytank_btnT1.png", "crazytank_btnT1.png", function (...)

                    self.vo = crazytankVoApi:getVo()

                    if self.vo.boxlv >= cfg.maxboxlv then
                        do return end
                    end

                    if self.vo.boxup >= nextboxlvcfg.lvup then
                        G_showTipsDialog(getlocal("crazytank_upgradefull"))
                        do return end
                    end

                    local cost = nextboxlvcfg.p2
                    if self.vo.p2 < cost then
                        G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("commonPropName_crazytank_p2")}))
                        do return end
                    end

                    crazytankVoApi:sockRequest("box.buyupgrade", {}, function (...)

                        self:createTreasureBoxDetailView()

                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

                        if crazyTankGuideMgr.curStep == 253 and self.upgradeBtn then
                            crazyTankGuideMgr:setGuideStepField(254, self.upgradeBtn)
                            crazyTankGuideMgr:toNextStep()
                        end

                    end)

                end, 0.75, -(self.layerNum - 1) * 20 - 5, 5, nil, ccp(0.5, 0.5))
            end
        end

        --升级宝箱
        upgradeBtn, upgradeMenu = G_createBotton(v_panel, ccp(sd_w * 0.5, 55), {getlocal("upgradeBuild"), G_getLS(22, 20),ccc3(0,0,0)}, "crazytank_btnT1.png", "crazytank_btnT1.png", "crazytank_btnT1.png", function (...)

            if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 237 then
                crazyTankGuideMgr:endNewGuid()
            end 
            crazytankVoApi:sockRequest("box.upgrade", {}, function (...)

                self:createTreasureBoxDetailView()


            end)

        end, 0.75, -(self.layerNum - 1) * 20 - 4, 4, nil, ccp(0.5, 0.5))

        self.upgradeBtn = upgradeBtn



        if self.vo.boxlv >= cfg.maxboxlv or self.vo.boxup < nextboxlvcfg.lvup then
            upgradeBtn:setEnabled(false)
            if crazyTankGuideMgr.isGuiding and (crazyTankGuideMgr.curStep == 235 or crazyTankGuideMgr.curStep == 236) then
                crazyTankGuideMgr:endNewGuid()
            end 
        end
    end

    v_panel:setAnchorPoint(ccp(0.5, 0.5))
    v_panel:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(v_panel,3)

    self.v_panel = v_panel

    if self.vo.boxup_et > base.serverTime then
        if crazyTankGuideMgr.isGuiding and (crazyTankGuideMgr.curStep == 235 or crazyTankGuideMgr.curStep == 236) then
            crazyTankGuideMgr:endNewGuid()
        end 
    else
        if crazyTankGuideMgr.isGuiding and (crazyTankGuideMgr.curStep == 235 or crazyTankGuideMgr.curStep == 236) then
            crazyTankGuideMgr:setGuideStepField(237, upgradeBtn)
            crazyTankGuideMgr:showGuide(237)
        end 
    end

    if crazyTankGuideMgr.isGuiding then

        if crazyTankGuideMgr.curStep == 252 and self.upgradeBtn then
            crazyTankGuideMgr:setGuideStepField(253, self.upgradeBtn)
            crazyTankGuideMgr:toNextStep()
        else
            crazyTankGuideMgr:endNewGuid()
        end

        if crazyTankGuideMgr.curStep == 254 and speedupBtn then
            crazyTankGuideMgr:setGuideStepField(277, speedupBtn)
            crazyTankGuideMgr:toNextStep()
        else
            crazyTankGuideMgr:endNewGuid()
        end
    end
end

--宝箱委托设置页面
function crazytankSmallDialog:showTreasureBoxAutoLotterySettingsDialog(layerNum)
    crazytankSmallDialog:create():initTreasureBoxAutoLotterySettingsDialog(layerNum)
end

function crazytankSmallDialog:initTreasureBoxAutoLotterySettingsDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "treasurebox_autolottery_settings"
    self.isAdvanced = false --是否是高级选项

    self.auto = crazytankVoApi:getTreasureBoxAutoLotterySettings()
    crazytankVoApi:setOnLyFirstRedPointType()
    --做一下修正
    self.auto.eq = self.auto.eq < 3 and 3 or self.auto.eq

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self:createTreasureBoxAutoLotterySettings()

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankSmallDialog:createTreasureBoxAutoLotterySettings()
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    local sd_w, sd_h = 546, 490
    if self.isAdvanced then
        sd_h = 940
    end

    local titleStr = getlocal("crazytank_boxautolottery")

    self.bgSize = CCSizeMake(sd_w, sd_h)
    local titleCfg = {titleStr, nil, G_getLS(30, 25) }

    self.bgLayer, self.titleLb, closeBtn, closeMenu, titleLbShadow =G_CreateCrazytank_SmallDialog1(self.bgSize, titleCfg, function()

        self:close()

        crazytankVoApi:setTreasureBoxAutoLotterySettings(self.auto)
    end , self.layerNum, {addBlackBg = true})


    --属性描述详情
    -- local infoBtn = G_addMenuInfo2(self.bgLayer, self.layerNum, ccp(G_getPx(self.titleLb) + G_getW(self.titleLb) + 23, G_getPy(self.titleLb)), {}, nil, 0.8, G_getLS(22, 22), function ()

    --     local strTb, formatTb = {}, {}
    --     for k = 1, 4 do
    --         local args, format = {}, {}
    --         if k == 3 then
    --             args = {playerImproveVoApi:getPICfg().node}
    --         end
    --         table.insert(strTb, getlocal(string.format("crazytank_autolottery_rule%d", k), args))
    --         table.insert(formatTb, format)
    --     end
    --     require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
    --     tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("activity_baseLeveling_ruleTitle"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    -- end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 12, zorder = 5})
    
    local tb = {paramTb = {}, anchorCcp = ccp(0.5, 0.5),childNum = 5,touchNum = 12}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getPx(self.titleLb) + G_getW(self.titleLb) + 23, G_getPy(self.titleLb)), 4, "crazytank_autolottery_rule",tb)



    local kuangbg_w, fontSize = sd_w - 60, G_getLS(24, 16)

    local equipSwitchBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 80), "crazytank_newUIBg4.png", CCRect(30, 30, 2, 2), CCSizeMake(kuangbg_w, 100), { opacity = 255, anchorCcp = Anchor.UpperCenter})

    local equipSwitchLb = G_addWrapLb2(equipSwitchBg, ccp(20, G_getH(equipSwitchBg) * 0.5), getlocal("crazytank_equipswitch"), fontSize, 300, { fColor = ccc3(141,140,140), anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    local handleTypeBtnPosX = kuangbg_w - 120

    local function refreshEquipHandleType()
        if self.auto.ew == 1 then --出售
            self.handleTypeBtn1:setVisible(true)
            self.handleTypeBtn1:setPositionX(handleTypeBtnPosX)
            self.handleTypeBtn2:setVisible(false)
            self.handleTypeBtn2:setPositionX(9999)
        else --分解
            self.handleTypeBtn2:setVisible(true)
            self.handleTypeBtn2:setPositionX(handleTypeBtnPosX)
            self.handleTypeBtn1:setVisible(false)
            self.handleTypeBtn1:setPositionX(9999)
        end
    end
    self.auto.ew = 1
    self.handleTypeBtn1 = G_addSp3(equipSwitchBg, ccp(handleTypeBtnPosX, G_getH(equipSwitchBg) * 0.5), "crazytank_newBtn3.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
        -- if not crazytankVoApi:checkFuncOpen(1) then
        --     do return end
        -- end
        -- self.auto.ew = 2
        -- refreshEquipHandleType()

    end, priority = -(self.layerNum - 1) * 20 - 4})
    self.handleTypeBtn2 = G_addSp3(equipSwitchBg, ccp(handleTypeBtnPosX, G_getH(equipSwitchBg) * 0.5), "crazytank_newBtn4.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

        self.auto.ew = 1
        refreshEquipHandleType()

    end, priority = -(self.layerNum - 1) * 20 - 4})

    local equipHandleTypeLb1 = G_addWrapLb2(self.handleTypeBtn1, ccp(G_getW(self.handleTypeBtn1) * 0.5, G_getH(self.handleTypeBtn1) * 0.5), getlocal("crazytank_btn_cs"), fontSize, 120, { fColor = G_ColorBlack, anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    local equipHandleTypeLb2 = G_addWrapLb2(self.handleTypeBtn2, ccp(56, G_getH(self.handleTypeBtn2) * 0.5), getlocal("decompose"), fontSize, 100, { fColor = G_ColorBlack, anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    -- G_addSp3(self.handleTypeBtn1, ccp(G_getW(self.handleTypeBtn1) * 0.5 + 20, G_getH(self.handleTypeBtn1) * 0.5), "crazytank_entrust_change.png", {anchorCcp = ccp(0, 0.5)} )
    G_addSp3(self.handleTypeBtn2, ccp(G_getW(self.handleTypeBtn2) * 0.5 + 20, G_getH(self.handleTypeBtn2) * 0.5), "crazytank_entrust_change.png", {anchorCcp = ccp(0, 0.5)} )

    refreshEquipHandleType()

    local equipAdvancePanel = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, G_getPy(equipSwitchBg) - G_getH(equipSwitchBg) - 15), "crazytank_newUIBg4.png", CCRect(30, 30, 2, 2), CCSizeMake(kuangbg_w, self.isAdvanced and (sd_h - 360) or 130), { opacity = 255, anchorCcp = Anchor.UpperCenter})

    local posY = G_getH(equipAdvancePanel) - 40

    local qualityLb = G_addWrapLb2(equipAdvancePanel, ccp(20, posY), getlocal("crazytank_equipquality"), fontSize, 300, { fColor = ccc3(141,140,140), anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    local eqSelectIdx = 1
    local eqTextList, eqValueList = {}, {9, 8, 7, 6, 5, 4, 3}
    local qualityColorTb = {}
    for k, v in pairs(eqValueList) do
        table.insert(eqTextList, getlocal(string.format("crazytank_quality%d_option", v)))
        if self.auto.eq == v then
            eqSelectIdx = k
        end
        table.insert(qualityColorTb, crazytankVoApi.ecolor[v])
    end

    --品质选项
    local qualityDropdownShow = false
    local qualityOptBtn, qualityOptArrowSp, qualitySelectedLb
    qualityOptBtn = G_addScale9Sp2(equipAdvancePanel, ccp(kuangbg_w - 125, G_getPy(qualityLb)), "crazytank_check_btn_un.png", CCRect(7, 7, 2, 2), CCSizeMake(195, 70), {anchorCcp = Anchor.MiddleCenter, opacity = 0, noWait=true, clickWait=true, callFun = function (...)

        qualityDropdownShow = true
        qualityOptArrowSp:setFlipY(qualityDropdownShow)

        local x, y = G_getSpriteWorldPosAndSize(qualityOptBtn, 1)
        local dropdownLayer = self:createDropdownList(eqTextList, eqSelectIdx, CCSizeMake(195, 35), ccp(x, y + G_getH(qualityOptBtn) + 2), function (selectIdx)

            qualityDropdownShow = false

            if selectIdx then
                self.auto.eq = eqValueList[selectIdx]
                qualitySelectedLb:setString(eqTextList[selectIdx])

                eqSelectIdx = selectIdx
            end
            qualityOptArrowSp:setFlipY(qualityDropdownShow)

        end, self.layerNum + 1, qualityColorTb)

    end, priority = -(self.layerNum - 1) * 20 - 4})

    local QualityOptShowBtnSp = G_addScale9Sp2(qualityOptBtn, getCenterPoint(qualityOptBtn), "crazytank_check_btn_un.png", CCRect(7, 7, 2, 2), CCSizeMake(195, 35), {anchorCcp = Anchor.MiddleCenter})

    qualitySelectedLb = G_addLb(qualityOptBtn, ccp(10, G_getH(qualityOptBtn) * 0.5), eqTextList[eqSelectIdx], fontSize, {anchorCcp = Anchor.MiddleLeft})
    qualityOptArrowSp = G_addSp3(qualityOptBtn, ccp(G_getW(qualityOptBtn) - 30, G_getH(qualityOptBtn) * 0.5), "crazytank_entrust_more.png", {anchorCcp = Anchor.MiddleCenter})

    if self.isAdvanced then
        posY = posY - 60
        local attributesIndex = crazytankVoApi.attributesIndex
        local attributesKeyTb1 = {"any", "bs", "ca", "da", "dg", "cr", "vt"}
        local attributesKeyTb2 = {"any", "abs", "aca", "ada", "adg", "acr", "avt", "hpa", "ata"}
        local dropdownShow = {{false, false}, {false, false}}
        local conSelectIdx = {{1, 1}, {1, 1}}
        for k = 1, 2 do
            local conditionLb = G_addWrapLb2(equipAdvancePanel, ccp(20, posY), getlocal(string.format("crazytank_filter_con%d", k)), fontSize, 300, { fColor = ccc3(141,140,140), anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

            posY = posY - 50

            local conditionTextTb = {{}, {}}
            local conditionValueTb = {{}, {}}

            local id, iv = 1, 0
            for m = 1, 7 do
                id = 7 - m + 1
                iv = (id == 1) and 0 or attributesIndex[attributesKeyTb1[id]]
                if iv and  attributesKeyTb1[id] then
                    table.insert(conditionTextTb[1], getlocal(string.format("crazytank_propertyname_%s", attributesKeyTb1[id])))
                    table.insert(conditionValueTb[1], iv)
                    if self.auto.con[k][1] == iv then
                        conSelectIdx[k][1] = m
                    end
                end
            end
            for m = 1, 9 do
                id = 9 - m + 1
                iv = (id == 1) and 0 or attributesIndex[attributesKeyTb2[id]]
                if iv and attributesKeyTb2[id] then
                    table.insert(conditionTextTb[2], getlocal(string.format("crazytank_propertyname_%s", attributesKeyTb2[id])))
                    table.insert(conditionValueTb[2], iv)
                    if self.auto.con[k][2] == iv then
                        conSelectIdx[k][2] = m
                    end
                end
            end

            local conditionOptBtn1, selectedConditionLb1, conditionArrowSp1
            conditionOptBtn1 = G_addScale9Sp2(equipAdvancePanel, ccp(125, posY), "crazytank_check_btn_un.png", CCRect(7, 7, 2, 2), CCSizeMake(195, 35), {anchorCcp = Anchor.MiddleCenter, clickWait=true,noWait =true, callFun = function (...)

                dropdownShow[k][1] = true
                conditionArrowSp1:setFlipY(dropdownShow[k][1])

                local x, y = G_getSpriteWorldPosAndSize(conditionOptBtn1, 1)
                local dropdownLayer = self:createDropdownList(conditionTextTb[1], conSelectIdx[k][1], CCSizeMake(195, 35), ccp(x, y + G_getH(conditionOptBtn1) + 2), function (selectIdx)

                    dropdownShow[k][1] = false

                    if selectIdx then
                        self.auto.con[k][1] = conditionValueTb[1][selectIdx]
                        selectedConditionLb1:setString(conditionTextTb[1][selectIdx])

                        conSelectIdx[k][1] = selectIdx
                    end
                    conditionArrowSp1:setFlipY(dropdownShow[k][1])

                end, self.layerNum + 1)

            end, priority = -(self.layerNum - 1) * 20 - 4})

            selectedConditionLb1 = G_addLb(conditionOptBtn1, ccp(10, G_getH(conditionOptBtn1) * 0.5), conditionTextTb[1][conSelectIdx[k][1]], fontSize, {anchorCcp = Anchor.MiddleLeft})
            conditionArrowSp1 = G_addSp3(conditionOptBtn1, ccp(G_getW(conditionOptBtn1) - 30, G_getH(conditionOptBtn1) * 0.5), "crazytank_entrust_more.png", {anchorCcp = Anchor.MiddleLeft})

            local conditionOptBtn2, selectedConditionLb2, conditionArrowSp2
            conditionOptBtn2 = G_addScale9Sp2(equipAdvancePanel, ccp(kuangbg_w - 125, posY), "crazytank_check_btn_un.png", CCRect(7, 7, 2, 2), CCSizeMake(195, 35), {anchorCcp = Anchor.MiddleCenter, clickWait=true, noWait =true, callFun = function (...)

                dropdownShow[k][2] = true
                conditionArrowSp2:setFlipY(dropdownShow[k][2])

                local x, y = G_getSpriteWorldPosAndSize(conditionOptBtn2, 1)
                local dropdownLayer = self:createDropdownList(conditionTextTb[2], conSelectIdx[k][2], CCSizeMake(195, 35), ccp(x, y + G_getH(conditionOptBtn2) + 2), function (selectIdx)

                    dropdownShow[k][2] = false

                    if selectIdx then
                        self.auto.con[k][2] = conditionValueTb[2][selectIdx]
                        selectedConditionLb2:setString(conditionTextTb[2][selectIdx])

                        conSelectIdx[k][2] = selectIdx
                    end
                    conditionArrowSp2:setFlipY(dropdownShow[k][2])

                end, self.layerNum + 1)

            end, priority = -(self.layerNum - 1) * 20 - 4})

            selectedConditionLb2 = G_addLb(conditionOptBtn2, ccp(10, G_getH(conditionOptBtn2) * 0.5), conditionTextTb[2][conSelectIdx[k][2]], fontSize, {anchorCcp = Anchor.MiddleLeft})
            conditionArrowSp2 = G_addSp3(conditionOptBtn2, ccp(G_getW(conditionOptBtn2) - 30, G_getH(conditionOptBtn2) * 0.5), "crazytank_entrust_more.png", {anchorCcp = Anchor.MiddleCenter})

            local con_checkBox, con_checkBoxItem = G_createCheckBox("crazytank_check_btn_un.png", "crazytank_check_btn.png", function (tag, obj)

                if obj and tolua.cast(obj, "CCMenuItemToggle") then
                    self.auto.con[k][3] = obj:getSelectedIndex()
                end

            end)
            con_checkBox:setPosition(ccp(kuangbg_w - 25 - 25, G_getPy(conditionLb)))
            con_checkBox:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            equipAdvancePanel:addChild(con_checkBox)
            con_checkBoxItem:setSelectedIndex(self.auto.con[k][3] or 0)

            posY = posY - 60
        end

        local conditionLb3 = G_addWrapLb2(equipAdvancePanel, ccp(20, posY), getlocal("crazytank_weituocon3"), fontSize, kuangbg_w - 40, { fColor = ccc3(141,140,140), anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})
        local con3_checkBox, con3_checkBoxItem = G_createCheckBox("crazytank_check_btn_un.png", "crazytank_check_btn.png", function (tag, obj)

            if obj and tolua.cast(obj, "CCMenuItemToggle") then
                self.auto.heq = obj:getSelectedIndex()
            end

        end)
        con3_checkBox:setPosition(ccp(kuangbg_w - 25 - 25, G_getPy(conditionLb3)))
        con3_checkBox:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        equipAdvancePanel:addChild(con3_checkBox)
        con3_checkBoxItem:setSelectedIndex(self.auto.heq or 0)

        posY = posY - 70

        --开启宝箱数量
        local conditionLb4 = G_addWrapLb2(equipAdvancePanel, ccp(20, posY), getlocal("crazytank_openboxnum"), fontSize, 260, {fColor = ccc3(141,140,140), anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

        local boxnumList = {}
        local boxnum = #crazytankVoApi:getCfg().kbt
        for k = boxnum, 1, -1 do
            table.insert(boxnumList, k)
        end
        local boxnumSelectIdx = #boxnumList - self.auto.bn + 1
        local boxnumDropdownShow = false
        local boxnumOptBtn, boxnumOptArrowSp, boxnumSelectedLb
        boxnumOptBtn = G_addScale9Sp2(equipAdvancePanel, ccp(kuangbg_w - 125, G_getPy(conditionLb4)), "crazytank_check_btn_un.png", CCRect(7, 7, 2, 2), CCSizeMake(195, 35), {anchorCcp = Anchor.MiddleCenter, clickWait=true,noWait =true, callFun = function (...)

            boxnumDropdownShow = true
            boxnumOptArrowSp:setFlipY(boxnumDropdownShow)

            local x, y = G_getSpriteWorldPosAndSize(boxnumOptBtn, 1)
            local dropdownLayer = self:createDropdownList(boxnumList, boxnumSelectIdx, CCSizeMake(195, 35), ccp(x, y + G_getH(boxnumOptBtn) + 2), function (selectIdx)

                boxnumDropdownShow = false

                if selectIdx then
                    self.vo = crazytankVoApi:getVo()
                    local kbt = crazytankVoApi:getCfg().kbt
                    local bn = boxnumList[selectIdx]
                    if self.vo.boxlv < kbt[bn] then
                        G_showTipsDialog(getlocal("crazytank_boxnumlvlimit", {kbt[bn]}))
                    else
                        self.auto.bn = bn
                        boxnumSelectedLb:setString(bn)
                        boxnumSelectIdx = selectIdx
                    end
                end
                boxnumOptArrowSp:setFlipY(boxnumDropdownShow)

            end, self.layerNum + 1)

        end, priority = -(self.layerNum - 1) * 20 - 4})

        boxnumSelectedLb = G_addLb(boxnumOptBtn, ccp(10, G_getH(boxnumOptBtn) * 0.5), boxnumList[boxnumSelectIdx], fontSize, {anchorCcp = Anchor.MiddleLeft})
        boxnumOptArrowSp = G_addSp3(boxnumOptBtn, ccp(G_getW(boxnumOptBtn) - 30, G_getH(boxnumOptBtn) * 0.5), "crazytank_entrust_more.png", {anchorCcp = Anchor.MiddleCenter})

        posY = posY - 50

        local dropEquipRateTipLb = G_addWrapLb2(equipAdvancePanel, ccp( G_getW(equipAdvancePanel) * 0.5, posY), getlocal("crazytank_multiopenrule"), fontSize, kuangbg_w - 40, 
                { fColor = ccc3(254,175,71), anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    end

    local advanceQualityOptBtn = G_addScale9Sp2(equipAdvancePanel, ccp(0, 0), "crazytank_entrust_high_bg.png", CCRect(7, 7, 2, 2), CCSizeMake(G_getW(equipAdvancePanel), 35), {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

        self.isAdvanced = not self.isAdvanced

        self:createTreasureBoxAutoLotterySettings()

    end, priority = -(self.layerNum - 1) * 20 - 4})
    G_setP(advanceQualityOptBtn, ccp(G_getW(advanceQualityOptBtn) * 0.5, G_getH(advanceQualityOptBtn) * 0.5))

    local advanceQualityOptLb = G_addLb(advanceQualityOptBtn, ccp(0, 0), getlocal("crazytank_advanceoption"), fontSize, {anchorCcp = Anchor.MiddleLeft})
    local advanceQualityOptArrowSp = G_addSp3(advanceQualityOptBtn, ccp(0, 0), "crazytank_newArrowDown.png", {anchorCcp = Anchor.MiddleLeft})
    local aw = G_getW(advanceQualityOptArrowSp) + G_getW(advanceQualityOptLb)
    G_setP(advanceQualityOptLb, ccp(G_getW(advanceQualityOptBtn) * 0.5 - aw * 0.5, G_getH(advanceQualityOptBtn) * 0.5))
    G_setP(advanceQualityOptArrowSp, ccp(G_getPx(advanceQualityOptLb) + G_getW(advanceQualityOptLb), G_getPy(advanceQualityOptLb)))
    self.advanceQualityOptArrowSp = advanceQualityOptArrowSp
    if self.isAdvanced then
        self.advanceQualityOptArrowSp:setFlipY(true)
    end

    local pkprop_checkBox, pkprop_checkBoxItem = G_createCheckBox("crazytank_check_btn_un.png", "crazytank_check_btn.png", function (tag, obj)

        if obj and tolua.cast(obj, "CCMenuItemToggle") then
            self.auto.tz = obj:getSelectedIndex()
        end

    end)
    pkprop_checkBox:setPosition(ccp(120, 120))
    pkprop_checkBox:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.bgLayer:addChild(pkprop_checkBox)
    pkprop_checkBoxItem:setSelectedIndex(self.auto.tz or 0)
    local pkpropTipLb = G_addWrapLb2(self.bgLayer, ccp(170, 120), getlocal("crazytank_pkpropstop"), fontSize, 350, { fColor = ccc3(141,140,140), anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    local startBtn, startMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 55), {getlocal("goStr2"), G_getLS(22, 20), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)
        
        if self.auto.tz == 1 then
            local p1num, p1max = crazytankVoApi:getResourceNum("p4"), crazytankVoApi:getpkpropMax()
            if p1num >= p1max then --委托挑战券数量已达上限
                G_showTipsDialog(getlocal("crazytank_pkpropfull"))
                return
            end
        end

        crazytankVoApi:setTreasureBoxAutoLotterySettings(self.auto)

        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "autolottery"})

        self:close()

    end, 0.75, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
end

function crazytankSmallDialog:createDropdownList(optionList, selectIdx, size, pos, onSelectedCallback, layerNum, optionColor)
    local dropdownLayer = CCLayer:create()

    local num = #optionList
    local maxshow = 7
    local tvHeight = num * size.height
    if maxshow < num then
        tvHeight = maxshow * size.height + 20
    end
    local tvContentHeight = num * size.height

    local priority = -(layerNum - 1) * 20 - 3

    local kuangSp = G_addScale9Sp2(dropdownLayer, pos, "crazytank_check_btn_un.png", CCRect(7, 7, 2, 2), CCSizeMake(size.width, tvHeight + 6), {anchorCcp = Anchor.LowerLeft})

    local dropdownListTv = G_createTableView(CCSizeMake(size.width, tvHeight), num, function ()
        return CCSizeMake(size.width, size.height)
    end, function (cell, cellSize, idx, cellNum)

        local pic, rect, targetTint, startTint = "BlackBg.png", CCRect(2, 2, 2, 2), 125, 0
        if selectIdx == (idx + 1) then
            pic, rect, targetTint, startTint = "crazytank_entrust_current.png", CCRect(28, 8, 2, 2), 255, 80
        end

        local menuItem

        menuItem = G_addScale9Sp2(cell, ccp(size.width * 0.5, size.height * 0.5), pic, rect, CCSizeMake(size.width, size.height), {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

            local arr = CCArray:create()
            arr:addObject(CCTintTo:create(0.1, targetTint, targetTint, targetTint))
            arr:addObject(CCTintTo:create(0.1, startTint, startTint, startTint))
            arr:addObject(CCCallFunc:create(function (...)

                if onSelectedCallback and type(onSelectedCallback) == "function" then
                    onSelectedCallback(idx + 1)
                end

                dropdownLayer:removeFromParentAndCleanup(true)
                dropdownLayer = nil

            end))
            menuItem:runAction(CCSequence:create(arr))

        end, priority = priority - 1, opacity = startTint})

        local color = G_colorWhite
        if optionColor and optionColor[idx + 1] then
            color = optionColor[idx + 1]
        end
        G_addWrapLb2(cell, ccp(20, size.height * 0.5), optionList[idx + 1], G_getLS(24, 16), size.width - 40, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter, fColor = color})

    end)
    dropdownListTv:setPosition(ccp(0, 3))
    dropdownListTv:setTableViewTouchPriority(priority - 2)
    dropdownListTv:setMaxDisToBottomOrTop(80)
    dropdownListTv:recoverToRecordPoint(ccp(0, 0))
    kuangSp:addChild(dropdownListTv)

    dropdownLayer:setAnchorPoint(ccp(0, 0))
    dropdownLayer:setPosition(ccp(0, 0))
    dropdownLayer:setBSwallowsTouches(true)
    dropdownLayer:setTouchPriority(priority)

    G_addScale9Sp2(dropdownLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter,noWait=true, clickWait=true, callFun = function (...)

        if onSelectedCallback and type(onSelectedCallback) == "function" then
            onSelectedCallback()
        end

        dropdownLayer:removeFromParentAndCleanup(true)
        dropdownLayer = nil

    end, opacity = 0, priority = priority})

    sceneGame:addChild(dropdownLayer, layerNum)
end

function crazytankSmallDialog:showMenuDialog(layerNum)
    crazytankSmallDialog:create():initMenuDialog(layerNum)
end

function crazytankSmallDialog:initMenuDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "menu_dialog"

    local sd_w, sd_h = 350, 250
    local fontSize, smallFontSize = G_getLS(22, 18), G_getLS(20, 16)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_getNewDialogBg2(CCSizeMake(sd_w, sd_h), self.layerNum)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local function serverListCallBack()
        -- --PlayEffect(audioCrazypetCfg.petClick)
        require "luascript/script/game/scene/gamedialog/settingsDialog/serverListDialog"
        local td = serverListDialog:new(self, 2)
        local tbArr = {getlocal("recentLogin"), getlocal("allServers")}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("serverListOpt"), false, self.layerNum + 1, nil, nil, 2)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end

    local function contactCallBack()
        -- --PlayEffect(audioCrazypetCfg.petClick)
        G_callCustomerService(self.layerNum + 1)
    end

    local buttonList = {
        {icon = "ServeIcon.png", name = "serverListOpt", callBack = serverListCallBack},
        {icon = "ContactBtn.png", name = "optContactUs", callBack = contactCallBack},
    }

    local btnPosX, btnPosY = sd_w * 0.5 + 30, sd_h - 80
    local btnTextSize = G_getLS(22, 18)

    for k, v in pairs(buttonList) do
        local buttonItem = GetButtonItem("AlllSetUpBtn.png", "AlllSetUpBtn_Down.png", "AlllSetUpBtn_Down.png", v.callBack, k, getlocal(v.name), btnTextSize, k + 100)

        local btnLabel = buttonItem:getChildByTag(k + 100)
        btnLabel = tolua.cast(btnLabel, "CCLabelTTF")
        btnLabel:setPosition(ccp(G_getW(buttonItem) * 0.5 + 10, G_getH(buttonItem) * 0.5))

        local buttonMenu = CCMenu:createWithItem(buttonItem)
        buttonMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        buttonMenu:setPosition(ccp(btnPosX, btnPosY))

        if v == "b7" then
            buttonMenu:setPosition(ccp(190, self.bgLayer:getContentSize().height - 100 - math.ceil(1 / 2) * 120))
            if G_curPlatName() == "51" then --巨兽崛起迁移账号先取消绑定账号
                buttonItem:setEnabled(false)
            end
        end

        self.bgLayer:addChild(buttonMenu)

        local icon = CCSprite:createWithSpriteFrameName(v.icon)
        icon:setPosition(ccp(-20, G_getH(buttonItem) * 0.5))
        buttonItem:addChild(icon, 2)

        btnPosY = btnPosY - G_getH(buttonItem) - 40
    end

    local closeBtn = G_addSp3(self.bgLayer, ccp(0, 0), "crazytank_redclosebtn.png", {anchorCcp = Anchor.MiddleCenter, flipY = true, clickWait = true,callFun = function (...)
        self:close()

    end, priority = -(self.layerNum - 1) * 20 - 6})

    G_setP(closeBtn, ccp(sd_w - G_getW(closeBtn) * 0.5 - 2, sd_h - G_getH(closeBtn) * 0.5 - 2))

    G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

    end, opacity = 255 * 0.7, priority = -(self.layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankSmallDialog:showSpeedupPropUseDialog(layerNum, needSpeedupTime, callback)
    crazytankSmallDialog:create():initSpeedupPropUseDialog(layerNum, needSpeedupTime, callback)
end

function crazytankSmallDialog:initSpeedupPropUseDialog(layerNum, needSpeedupTime, callback)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "speedup_propuse_dialog"

    local sd_w, sd_h = 485, 330
    local fontSize, smallFontSize = G_getLS(22, 18), G_getLS(20, 16)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_CreateCrazytank_SmallDialog3(CCSizeMake(sd_w, sd_h), {getlocal("accelerateBuild"),nil, G_getLS(27, 22)}, function ()
        self:close()
    end, self.layerNum,{addBlackBg = true})
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local p6sprite = G_addSp3(self.bgLayer, ccp(sd_w * 0.5, sd_h - 80), crazytankVoApi:getPropPic("p3"), {anchorCcp = Anchor.MiddleCenter})

    local numPosY = sd_h - 150
    local editBoxBg, editBox, numLb

    self.cfg = crazytankVoApi:getCfg()

    local needNum = math.ceil(needSpeedupTime / self.cfg.timeup[2])

    self.ownNum = crazytankVoApi:getPropNum("p3")
    self.maxNum = math.min(needNum, self.ownNum)
    self.num = self.maxNum

    self.numLb = G_addLb(self.bgLayer, ccp(sd_w * 0.5, numPosY), self.maxNum, 22, {anchorCcp = Anchor.MiddleCenter, zorder = 3})

    self.speedupTimeLb = G_addLb(self.bgLayer, ccp(sd_w * 0.5, sd_h - 210), getlocal("crazytank_speeduptime", {GetTimeStrForFleetSlot(0)}), 22, {anchorCcp = Anchor.MiddleCenter, zorder = 3, fColor = G_ColorGreen})

    local function refresh()
        self.numLb:setString(string.format("%d/%d", self.num, self.maxNum))
        self.speedupTimeLb:setString(getlocal("crazytank_speeduptime", {GetTimeStrForFleetSlot(self.num * self.cfg.timeup[2])}))
    end

    editBoxBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, numPosY), "crazytank_newUIBg13.png", CCRect(10, 10, 1, 1), CCSizeMake(120, 33), {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

        if editBox then
            editBox:setVisible(true)
        end

    end, priority = -(self.layerNum - 1) * 20 - 4})

    local xbox = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_newUIBg13.png", CCRect(10, 10, 1, 1), function () end)
    editBox = G_editBoxWithNumberShow(self.bgLayer, 1, ccp(G_getPx(editBoxBg), G_getPy(editBoxBg)), xbox, CCSizeMake(120, 33), 0, 100000, 0, self.numLb, function (inputstr)

        self.num = tonumber(inputstr)
        refresh()

    end)
    editBox:setAnchorPoint(ccp(0.5, 0.5))

    local minusBtn = G_createBotton(self.bgLayer, ccp(G_getPx(editBoxBg) - 90, G_getPy(editBoxBg)), {}, "crazytank_newMineus.png", "crazytank_newMineus.png", "crazytank_newMineus.png", function (...)

        self.num = math.max(self.num - 1, 0)
        refresh()

    end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))
    G_addScale9Sp2(self.bgLayer, ccp(G_getPx(editBoxBg) - 90, G_getPy(editBoxBg)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(50,50), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum - 1)*20-9, callFun = function (...)

        self.num = math.max(self.num - 1, 0)
        refresh()

    end})

    local addBtn = G_createBotton(self.bgLayer, ccp(G_getPx(editBoxBg) + 90, G_getPy(editBoxBg)), {}, "crazytank_newPlus.png", "crazytank_newPlus.png", "crazytank_newPlus.png", function (...)

        self.num = math.min(self.maxNum, self.num + 1)
        refresh()

    end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))
    G_addScale9Sp2(self.bgLayer, ccp(G_getPx(editBoxBg) + 90, G_getPy(editBoxBg)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(50,50), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum - 1)*20-9, callFun = function (...)

        self.num = math.min(self.maxNum, self.num + 1)
        refresh()

    end})
    refresh()

    local confirmBtn, confirmMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 60), {getlocal("confirm"), G_getLS(22, 18),ccc3(0,0,0)}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 278 then
            crazyTankGuideMgr:endNewGuid()
        end

        if self.num == 0 then
            G_showTipsDialog(getlocal("crazytank_speeduptip1"))
            do return end
        end

        local p6num = crazytankVoApi:getPropNum("p3")
        if p6num < self.num then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("commonPropName_crazytank_p3")}))
            do return end
        end

        crazytankVoApi:sockRequest("box.upgradespeedup", {num = self.num}, function (...)

            G_showTipsDialog(getlocal("crazytank_speedupsuccess"))

            self:close()

            if callback then
                callback()
            end

        end)

    end, 0.75, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))

    sceneGame:addChild(self.dialogLayer, self.layerNum)


    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 277 then
        crazyTankGuideMgr:setGuideStepField(278, confirmBtn)
        crazyTankGuideMgr:toNextStep()
    end
end

function crazytankSmallDialog:tick()
    if self.sd_type == "treasurebox_detail" then
        if self.vo.boxup_et > base.serverTime then
            self.up_flag = true
            if self.upgradeTimeLb and tolua.cast(self.upgradeTimeLb, "CCLabelTTF") then
                self.upgradeTimeLb:setString(getlocal("crazytank_upgraetime_new", {GetTimeStrForFleetSlot(self.vo.boxup_et - base.serverTime)}))
            end
        elseif self.up_flag then
            self.up_flag = false

            crazytankVoApi:sockRequest("get", {}, function (...)

                self:createTreasureBoxDetailView()

                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})

            end)
        end
    elseif self.sd_type == "equipattributes_detail" then
        if self.fumoStatusLb and tolua.cast(self.fumoStatusLb, "CCLabelTTF") then
            local fumodata = crazytankVoApi:getFumoData(self.fumoIndex, self.previewVo)
            local fumoActivedEt = fumodata[3] or 0
            if fumoActivedEt > base.serverTime then --附魔激活中
                self.fumoStatusLb:setString(GetTimeStrForFleetSlot(fumoActivedEt - base.serverTime))
            else
                self.fumoStatusLb:setString(getlocal("not_activated"))
            end
        end

        if self.changeTankBtn and self.equipRedPoint then
            local redPointType = crazytankVoApi:getEquipUnlockTipType()
            if redPointType ~= nil then
                self.equipRedPoint:setVisible(redPointType)
            end
        end
    end
end

function crazytankSmallDialog:showTankSelectDialog(layerNum)
    G_ap("public/crazytank/ct_beAttEff_icon",1)
    crazytankSmallDialog:create():initTankSelectDialog(layerNum)
end

function crazytankSmallDialog:initTankSelectDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "tank_select_dialog"

    self.redpointTb = {}

    self.cfg = crazytankVoApi:getCfg()
    self.acCfg = crazytankVoApi:getActivityCfg()

    local sd_w, sd_h = 546, 780
    local fontSize, smallFontSize = G_getLS(22, 18), G_getLS(20, 16)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local titleCfg = {}
          titleCfg[1] = getlocal("crazytank_changewg")
          titleCfg[3] =  G_getLS(30, 25)
    self.bgLayer = G_CreateCrazytank_SmallDialog1(CCSizeMake(sd_w, sd_h), titleCfg, handler(self, self.close) , self.layerNum, {addBlackBg = true})
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.selectTankId = crazytankVoApi:getMainTankId()

    self.selectedIdx = 1

    for k, v in pairs(self.cfg.tanklist) do
        if v.id == self.selectTankId then
            self.selectedIdx = k
            do break end
        end
    end

    self.selectBeAttEffId = crazytankVoApi:getCurBeAttEffId()
    -- self.selectedIdx2 = 1

    -- for k,v in pairs(self.acCfg.effectlist) do
    --     if v.id == self.selectBeAttEffId then
    --         self.selectedIdx2 = k
    --         do break end
    --     end
    -- end


    G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 57 ), "crazytank_newUIBg1.png", CCRect(4, 4, 1, 1), CCSizeMake(sd_w - 10, sd_h - 57 - 150 ), {anchorCcp = ccp(0.5,1), opacity = 50,zorder=0})
    local bannerSp = G_addSp_noPlist(self.bgLayer, "public/crazytank/ac_kxz_tankselect_banner.png", ccp(sd_w * 0.5, sd_h - 57), {anchorCcp = Anchor.UpperCenter})

    local function getReward()
        local function callBack(data)
            if self.rewardItem and tolua.cast(self.rewardItem, "CCSprite") then
                self.rewardItem:removeFromParentAndCleanup(true)
                self.rewardItem = nil
            end
            if self.redpointTb[self.selectedIdx] and tolua.cast(self.redpointTb[self.selectedIdx], "CCSprite") then
                self.redpointTb[self.selectedIdx]:removeFromParentAndCleanup(true)
                self.redpointTb[self.selectedIdx] = nil
            end
            -- if self.lightSp and tolua.cast(self.lightSp, "CCSprite") then
            --     self.lightSp:removeFromParentAndCleanup(true)
            --     self.lightSp = nil
            -- end
            if data.reward then
                FormatItem2(data.reward,true,true)
            end
        end
        if crazytankVoApi:isTankCanReward(self.selectTankId) then
            crazytankVoApi:sockRequest("equip.viewreward", {id = self.selectedIdx}, callBack)
        end
    end
    G_addScale9Sp2(bannerSp, ccp(G_getW(bannerSp) - 40, 60), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(80,80), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum - 1)*20-10, callFun = getReward})
    
    local function refreshSelectedTank()
        if self.selectedIdx then
            if self.rewardItem and tolua.cast(self.rewardItem, "CCSprite") then
                self.rewardItem:removeFromParentAndCleanup(true)
                self.rewardItem = nil
            end
            if self.mainTankSp and tolua.cast(self.mainTankSp, "CCSprite") then
                local tankId = self.mainTankSp.tankId
                self.mainTankSp:removeFromParentAndCleanup(true)
                self.mainTankSp.tankId = nil
                self.mainTankSp = nil

                -- G_rp(string.format("public/crazytank/CTB_Tk%d_Area2_Imgs", tonumber(tankId)))
            end

            -- G_ap(string.format("public/crazytank/CTB_Tk%d_Area2_Imgs", tonumber(self.selectTankId)))

            local mainTankSp = crazytankVoApi:createTank(self.selectTankId, true)
            if self.selectTankId == 35 then
                mainTankSp:setPosition(ccp(G_getW(bannerSp) * 0.5, G_getH(bannerSp) * 0.5 - 50))
            else
                mainTankSp:setPosition(ccp(G_getW(bannerSp) * 0.5, G_getH(bannerSp) * 0.5 + 20 - 50))
            end
            mainTankSp:setAnchorPoint(Anchor.MiddleCenter)
            mainTankSp:setScale(0.5)
            bannerSp:addChild(mainTankSp)
            mainTankSp.tankId = self.selectTankId

            self.mainTankSp = mainTankSp

            if crazytankVoApi:isTankUnlock(self.selectTankId) then
                if self.conditionLb and (tolua.cast(self.conditionLb, "CCLabelTTF") or tolua.cast(self.conditionLb, "CCRichText")) then
                    self.conditionLb:removeFromParentAndCleanup(true)
                    self.conditionLb = nil
                end
                self.conditionLb = G_addLb(bannerSp, ccp(G_getW(bannerSp) * 0.5, G_getH(bannerSp) - 2), getlocal("command_finish_tip"), G_getLS(22, 16), {anchorCcp = ccp(0.5,1), fColor = G_ColorGreen})
            else
                if self.conditionLb and (tolua.cast(self.conditionLb, "CCLabelTTF") or tolua.cast(self.conditionLb, "CCRichText")) then
                    self.conditionLb:removeFromParentAndCleanup(true)
                    self.conditionLb = nil
                end
                local cfg = crazytankVoApi:getCfg().tanklist[self.selectedIdx]
                local QCTb = crazytankVoApi.ecolor
                local colorTb = {nil,G_ColorGreen,nil,QCTb[cfg.condition1],nil}
                self.conditionLb = G_addRichLabel(bannerSp,ccp(G_getW(bannerSp) * 0.5, G_getH(bannerSp) - 2), crazytankVoApi:getTankUnlockConditionTip(self.selectTankId), {anchorCcp=ccp(0.5,1), color = colorTb, fw = G_getW(bannerSp) - 20, ft = G_getLS(22, 16), kAlignment = kCCTextAlignmentCenter})
            end

            if crazytankVoApi:isTankCanReward(self.selectTankId) then
                local cfg = crazytankVoApi:getCfg().tanklist[self.selectedIdx]
                self.rewardItem = G_addItem(bannerSp, self.layerNum, ccp(G_getW(bannerSp) - 40, 60), 60, FormatItem(cfg.r)[1], {childNum = 1,anchorCcp = ccp(0.5,0.5),touchNum=5,isShowNum=true,fontSize=18,lbColor=ccc3(255,255,255)})
                G_addShake(self.rewardItem, 20, nil, nil, 1)
            end
        end

        ----爆炸特效表现
        if self.mainBeAttEffSp and tolua.cast(self.mainBeAttEffSp, "CCSprite") then
            local beEffId = self.mainBeAttEffSp.beEffId
            self.mainBeAttEffSp:removeFromParentAndCleanup(true)
            self.mainBeAttEffSp.beEffId = nil
            self.mainBeAttEffSp = nil
            if beEffId ==1 then
                G_rp("public/crazytank/crazytank_battleimgs")
            else
                G_rp(string.format("public/crazytank/ct_beAttEff_%d", tonumber(beEffId)),1)
            end
        end

        if self.selectedIdx2 then
            if self.selectBeAttEffId == 1 then
                G_ap("public/crazytank/crazytank_battleimgs")
            elseif self.selectBeAttEffId then
                G_ap(string.format("public/crazytank/ct_beAttEff_%d", tonumber(self.selectBeAttEffId)),1,true)
            end

            local mainBeAttEffSp = crazytankVoApi:createBeAttEff(self.selectBeAttEffId)
            local subPosy = 20
            if self.selectBeAttEffId == 3 then
                subPosy = -10
            end
            mainBeAttEffSp:setPosition(ccp(G_getW(bannerSp) * 0.5, G_getH(bannerSp) * 0.5 - subPosy))
            mainBeAttEffSp:setAnchorPoint(Anchor.MiddleCenter)
            mainBeAttEffSp:setScale(self.selectBeAttEffId == 1 and 1 or 0.8)
            bannerSp:addChild(mainBeAttEffSp)
            mainBeAttEffSp.beEffId = self.selectBeAttEffId

            self.mainBeAttEffSp = mainBeAttEffSp
        end
    end

    refreshSelectedTank()

    local tankCount = #self.cfg.tanklist
    local cellCount = math.ceil(tankCount / 5)
    local cellHeight = cellCount * 100
    local tvWidth, tvHeight = 515, 340

    local sx = G_getCenterSx(tvWidth, 75, 5, 25)
    local sy = cellHeight

    self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), 1, function (idx)
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local selectSp = G_addScale9Sp2(cell, ccp(10000, 10000), "crazytank_tankselectbg.png", CCRect(30, 30, 2, 2), CCSizeMake(96, 96), {anchorCcp = Anchor.MiddleCenter})
        local selectSp2 = G_addScale9Sp2(cell, ccp(10000, 10000), "crazytank_tankselectbg.png", CCRect(30, 30, 2, 2), CCSizeMake(96, 96), {anchorCcp = Anchor.MiddleCenter,childNum = 2})
        sy = cellHeight
        
        for m = 1, cellCount do
            for n = 1, 5 do
                local i = (m - 1) * 5 + n
                if self.cfg.tanklist[i] then
                    local id = self.cfg.tanklist[i].id

                    local tankBg, tankSp

                    tankBg = G_addSp3(cell, ccp(sx + (n - 1) * (75 + 25), sy - 50), "crazytank_eq1.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (object, name, tag)

                        if self.selectedIdx == tag then
                            do return end
                        end

                        self.selectedIdx = tag
                        self.selectTankId = id

                        self.selectedIdx2 = nil
                        self.selectBeAttEffId = nil
                        if selectSp then
                            selectSp:setVisible(true)
                        end
                        if selectSp2 then
                            selectSp2:setVisible(false)
                        end

                        G_setP(selectSp, ccp(G_getPx(tankBg), G_getPy(tankBg)))

                        refreshSelectedTank()

                    end, priority = -(self.layerNum - 1) * 20 - 2, clickWait = true, tag = i})

                    -- tankSp = G_addSp3(tankBg, getCenterPoint(tankBg), string.format("cttank_icon_t%d.png", id), {anchorCcp = Anchor.MiddleCenter, scale = 0.5})
                    tankSp = crazytankVoApi:createTank(id, true)
                    tankSp:setPosition(ccp(G_getW(tankBg) * 0.5, G_getH(tankBg) * 0.5))
                    tankSp:setScale(0.25)
                    tankBg:addChild(tankSp)
                    -- tankSp:setFlipX(true)
                    if self.selectedIdx == i then
                        G_setP(selectSp, ccp(G_getPx(tankBg), G_getPy(tankBg)))
                    end

                    local mainTankId = crazytankVoApi:getMainTankId()
                    if mainTankId == id then
                        G_addSp3(tankBg, ccp(G_getW(tankBg) - 19, G_getH(tankBg) - 19), "crazytank_check_btn.png", {anchorCcp = Anchor.MiddleCenter})
                    end

                    if not crazytankVoApi:isTankUnlock(id) then
                        G_addScale9Sp2(tankBg, getCenterPoint(tankBg), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(tankBg), G_getH(tankBg)), {anchorCcp = Anchor.MiddleCenter, opacity = 0.35 * 255})
                        G_addSp3(tankBg, getCenterPoint(tankBg), "crazytank_fubenlock.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.35})
                    end
                    if crazytankVoApi:isTankCanReward(id) then
                        local rpicon = G_addSp3(tankBg, ccp(G_getW(tankBg), G_getH(tankBg)), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
                        self.redpointTb[i] = rpicon
                    end
                end
            end
            sy = sy - 90
        end

        --屏蔽爆炸特效
        -- local boomTitleBgSp = G_addSp3(cell,ccp(sx - 40,sy - 30),"crazytank_grayTitleBg.png",{anchorCcp=ccp(0,0.5)})
        -- G_addLb(boomTitleBgSp,ccp(20,13.5),getlocal("boomEffectStr"),G_getLS(20,17),{anchorCcp=ccp(0,0.5),bold=nil})

        -- local effNum = self.acCfg.effectlist and next(self.acCfg.effectlist) and SizeOfTable(self.acCfg.effectlist) < 6 and SizeOfTable(self.acCfg.effectlist) or 5
        -- for n = 1, effNum do
        --     local tankBg2, boomEffSp
        --     local id = 1 --self.acCfg.effectlist[1].id
        --     tankBg2 = G_addSp3(cell, ccp(sx + (n - 1) * (75 + 25), sy - 90), "crazytank_eq1.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (object, name, tag)

        --         if self.selectedIdx2 == tag then
        --             do return end
        --         end

        --         self.selectedIdx2 = tag
        --         self.selectBeAttEffId = id

        --         self.selectedIdx = nil
        --         if selectSp then
        --             selectSp:setVisible(false)
        --         end
        --         if selectSp2 then
        --             selectSp2:setVisible(true)
        --         end

        --         G_setP(selectSp2, ccp(G_getPx(tankBg2), G_getPy(tankBg2)))

        --         refreshSelectedTank()

        --     end, priority = -(self.layerNum - 1) * 20 - 2, clickWait = true, tag = n})


        --     boomEffSp = G_addSp3(tankBg2, getCenterPoint(tankBg2), string.format("ct_beAttEff_icon%d.png", id), {anchorCcp = Anchor.MiddleCenter, scale = 0.5})

        --     if self.selectedIdx2 == n then
        --         G_setP(selectSp2, ccp(G_getPx(tankBg2), G_getPy(tankBg2)))
        --     end

        --     local selectBeAttEffId = crazytankVoApi:getCurBeAttEffId()
        --     if selectBeAttEffId == id then
        --         G_addSp3(tankBg2, ccp(G_getW(tankBg2) - 19, G_getH(tankBg2) - 19), "crazytank_check_btn.png", {anchorCcp = Anchor.MiddleCenter})
        --     end

        --     if not crazytankVoApi:isBeAttEffUnlock(id) then
        --         G_addScale9Sp2(tankBg2, getCenterPoint(tankBg2), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(tankBg2), G_getH(tankBg2)), {anchorCcp = Anchor.MiddleCenter, opacity = 0.35 * 255})
        --         G_addSp3(tankBg2, getCenterPoint(tankBg2), "crazytank_fubenlock.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.35})
        --     end
        -- end
    end)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp((sd_w - tvWidth) * 0.5, 150))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 2)

    local confirmBtn, confirmMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 80), {getlocal("armorMatrix_change"), G_getLS(22, 18), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

        if self.selectedIdx then
            local curTankId = crazytankVoApi:getMainTankId()
            if curTankId == self.selectTankId then
                G_showTipsDialog(getlocal("crazytank_sametank"))
                do return end
            end

            if not crazytankVoApi:isTankUnlock(self.selectTankId) then
                G_showTipsDialog(getlocal("crazytank_tanklock"))
                do return end
            end
        end
        if self.selectedIdx2 then
            local curBeAttEffId = crazytankVoApi:getCurBeAttEffId()
            if curBeAttEffId == self.selectBeAttEffId then
                G_showTipsDialog(getlocal("crazytank_sameBeAttEff"))
                do return end
            end
            if not crazytankVoApi:isBeAttEffUnlock(self.selectedIdx2) then
                G_showTipsDialog(getlocal("crazytank_beAttEfflock"))
                do return end
            end
        end

        crazytankVoApi:sockRequest("equip.useview", {id = self.selectedIdx, id2=self.selectedIdx2 }, function (...)

            G_showTipsDialog(getlocal("crazytank_tankchange_success"))
            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "tank.refresh"})

            if not G_isTableviewNull(self.tv) then
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end

        end)

    end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

--军团签到
function crazytankSmallDialog:showAllianceSignDialog(layerNum)
    crazytankSmallDialog:create():initAllianceSignDialog(layerNum)
end

function crazytankSmallDialog:initAllianceSignDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "crazytank_alliance_sign"

    local activeVo = crazytankVoApi:getActiveVo()

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local bgSprite,titleLb,closeBtn,closeMenu = G_CreateCrazytank_SmallDialog2(CCSizeMake(380, 300), function ()
        self:close()
    end, self.layerNum,{addBlackBg = true})
    self.bgLayer = bgSprite
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local titleLb = LabelTTFWithOutline:create(getlocal("signBtn"), G_getLS(24,18), false, ccc3(255,165,0), G_ColorBlack)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 35))
    self.bgLayer:addChild(titleLb)

    -- local lb1 = LabelTTFWithOutline:create(getlocal("crazytank_alliance_sign_lb1"), G_getLS(16,16), false, ccc3(209,209,209), G_ColorBlack)
    -- lb1:setAnchorPoint(ccp(0.5, 0.5))
    -- lb1:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 65))
    -- self.bgLayer:addChild(lb1)

    local dialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_newUIBg16.png", CCRect(4, 6, 1, 1), function ()end)
    dialogBg2:setContentSize(CCSizeMake(350, 140))
    dialogBg2:setAnchorPoint(ccp(0.5, 0))
    dialogBg2:setPosition(self.bgLayer:getContentSize().width / 2, 100)
    self.bgLayer:addChild(dialogBg2)

    local reward = crazytankVoApi:FormatItem(crazytankVoApi:getAllianceCfg().signre.re)[1]

    local item = G_addItem(dialogBg2, self.layerNum, ccp(G_getW(dialogBg2)/2,45), 80, reward, {anchorCcp = ccp(0.5,0),isShowNum=true,touchNum=5,fontSize=18})

    G_addLb(dialogBg2, ccp(G_getW(dialogBg2) * 0.5, 20), reward.name, G_getLS(18,16), 
                            {childNum = 1,anchorCcp = ccp(0.5, 0), fColor = ccc3(209,209,209)} )

    local function signin()
        crazytankVoApi:sockRequest("army.sign", {}, function (data)
            if data.reward then
                FormatItem2(data.reward,false,true)
            end
            self:close()

            if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 286 then
                eventDispatcher:dispatchEvent("crazytank.alliance.guideshop")
            end
        end)
    end
    local str = getlocal("signBtn")
    local signBtn = G_createBotton(self.bgLayer, ccp(G_getW(self.bgLayer)/2, 48), {str, G_getLS(23, 18), G_ColorBlack},
        "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png",
    signin, 1, -(self.layerNum - 1) * 20 - 4, 5)

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    if G_isToday(activeVo.aSignTime) == true then
        signBtn:setEnabled(false)
        
        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 285 then
            crazyTankGuideMgr:endNewGuid()
        end
    else
        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 285 then
            crazyTankGuideMgr:setGuideStepField(286, signBtn)
            crazyTankGuideMgr:toNextStep()
        end
    end
end

function crazytankSmallDialog:allianceSearchDialog(layerNum,callBackHandler)
    crazytankSmallDialog:create():initAllianceSearchDialog(layerNum,callBackHandler)
end
function crazytankSmallDialog:initAllianceSearchDialog(layerNum,callBackHandler)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "crazytank_alliance_search"

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgSize = CCSizeMake(495, 320)

    local titleCfg = {getlocal("alliance_list_scene_search")}
    self.bgLayer = G_CreateCrazytank_SmallDialog3(self.bgSize, titleCfg, handler(self, self.close), self.layerNum ,{addBlackBg = true})
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local searchNameStr = getlocal("alliance_search_by_name")
    local searchLable = GetTTFLabelWrap(searchNameStr, 22, CCSizeMake(25 * 6, 0), kCCTextAlignmentLeft, kCCTextAlignmentCenter, "Helvetica-bold")
    searchLable:setAnchorPoint(ccp(0, 0.5))
    searchLable:setPosition(ccp(50, self.bgSize.height - 90))
    self.bgLayer:addChild(searchLable, 1)
    
    -- local searchStr=""
    local function callBackTargetHandler(fn, eB, str)
        -- if str==nil then
        -- searchStr=""
        -- do return end
        -- end
        -- searchStr=str
    end
    local function tthandler()
    end
    local editTargetBox = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_newUIBg22.png", CCRect(10, 10, 1, 1), tthandler)
    editTargetBox:setContentSize(CCSizeMake(self.bgSize.width - 230, 50))
    editTargetBox:setIsSallow(false)
    editTargetBox:setTouchPriority(-(layerNum - 1) * 20 - 4)
    editTargetBox:setAnchorPoint(ccp(0, 0.5))
    editTargetBox:setPosition(ccp(50 + 25 * 6, self.bgSize.height - 90))
    if not searchName then
        searchName = ""
    end
    local targetBoxLabel = GetTTFLabel(searchName, 22)
    targetBoxLabel:setAnchorPoint(ccp(0, 0.5))
    targetBoxLabel:setPosition(ccp(10, editTargetBox:getContentSize().height / 2))
    local customEditBox = customEditBox:new()
    local length = 12
    customEditBox:init(editTargetBox, targetBoxLabel, "rankKuang.png", nil, -(layerNum - 1) * 20 - 4, length, callBackTargetHandler, nil, nil)
    self.bgLayer:addChild(editTargetBox, 2)

    local decStr = getlocal("alliance_search_desc")
    local searchDescLable = GetTTFLabelWrap(decStr, 22, CCSize(self.bgSize.width - 100, 500), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-bold")
    searchDescLable:setAnchorPoint(ccp(0, 1))
    searchDescLable:setPosition(ccp(50, self.bgSize.height - 130))
    self.bgLayer:addChild(searchDescLable, 1)
    
    local function searchHandler()
        --PlayEffect(audioCfg.mouseClick)
        local searchStr = targetBoxLabel:getString()
        if searchStr == nil or searchStr == "" then
            self:close()
        else
            local searchNum = G_utfstrlen(searchStr, true)
            if searchNum and searchNum > 12 then
                self:close()
            else
                local function searchCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        if callBackHandler ~= nil then
                            callBackHandler(sData)
                        end
                        self:close()
                    end
                end
                
                allianceVoApi:clearSearchList()
                socketHelper:crazyallianceFind(searchStr, searchCallback)
            end
        end
    end
    local btnStr = getlocal("alliance_list_scene_searchs")
    G_createBotton(self.bgLayer, ccp(G_getW(self.bgLayer)/2, 48), {btnStr, G_getLS(23, 18), G_ColorBlack},
        "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png",
    searchHandler, 1, -(self.layerNum - 1) * 20 - 4, 5)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankSmallDialog:dispose()
    if self.callback and type(self.callback) == "function" then
        self.callback()
    end

    if self.sd_type == "treasurebox_detail" or self.sd_type == "equipattributes_detail" then
        base:removeFromNeedRefresh(self)
    end

    if self.sd_type == "crazytank_attributes_detail" then
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/crazytank_attridetailbg.png")
    end

    if self.sd_type == "tank_select_dialog" then
        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
    end

    self.sd_type = nil
    self.previewVo = nil
    self.isPreview = nil

    crazytankVoApi:removeShowedDialog(self)
end

function crazytankSmallDialog:showMineSpeedupPropUseDialog(layerNum, needSpeedupTime, callback)
    crazytankSmallDialog:create():initMineSpeedupPropUseDialog(layerNum, needSpeedupTime, callback)
end

function crazytankSmallDialog:initMineSpeedupPropUseDialog(layerNum, needSpeedupTime, callback)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "speedup_propuse_dialog"

    local sd_w, sd_h = 485, 330
    local fontSize, smallFontSize = G_getLS(22, 18), G_getLS(20, 16)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_CreateCrazytank_SmallDialog3(CCSizeMake(sd_w, sd_h), {getlocal("accelerateBuild"),nil, G_getLS(27, 22)}, function ()
        self:close()
    end, self.layerNum)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local p6sprite = G_addSp3(self.bgLayer, ccp(sd_w * 0.5, sd_h - 80), crazytankVoApi:getPropPic("p3"), {anchorCcp = Anchor.MiddleCenter})

    local numPosY = sd_h - 150
    local editBoxBg, editBox, numLb

    self.cfg = crazytankVoApi:getCfg()

    local needNum = math.ceil(needSpeedupTime / self.cfg.timeup[2])

    self.ownNum = crazytankVoApi:getPropNum("p3")
    self.maxNum = math.min(needNum, self.ownNum)
    self.num = self.maxNum

    self.numLb = G_addLb(self.bgLayer, ccp(sd_w * 0.5, numPosY), self.maxNum, 22, {anchorCcp = Anchor.MiddleCenter, zorder = 3})

    self.speedupTimeLb = G_addLb(self.bgLayer, ccp(sd_w * 0.5, sd_h - 210), getlocal("crazytank_speeduptime", {GetTimeStrForFleetSlot(0)}), 22, {anchorCcp = Anchor.MiddleCenter, zorder = 3, fColor = G_ColorGreen})

    local function refresh()
        self.numLb:setString(string.format("%d/%d", self.num, self.maxNum))
        self.speedupTimeLb:setString(getlocal("crazytank_speeduptime", {GetTimeStrForFleetSlot(self.num * self.cfg.timeup[2])}))
    end

    editBoxBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, numPosY), "crazytank_newUIBg13.png", CCRect(10, 10, 1, 1), CCSizeMake(120, 33), {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

        if editBox then
            editBox:setVisible(true)
        end

    end, priority = -(self.layerNum - 1) * 20 - 4})

    local xbox = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_newUIBg13.png", CCRect(10, 10, 1, 1), function () end)
    editBox = G_editBoxWithNumberShow(self.bgLayer, 1, ccp(G_getPx(editBoxBg), G_getPy(editBoxBg)), xbox, CCSizeMake(120, 33), 0, 100000, 0, self.numLb, function (inputstr)

        self.num = tonumber(inputstr)
        refresh()

    end)
    editBox:setAnchorPoint(ccp(0.5, 0.5))

    local minusBtn = G_createBotton(self.bgLayer, ccp(G_getPx(editBoxBg) - 90, G_getPy(editBoxBg)), {}, "crazytank_newMineus.png", "crazytank_newMineus.png", "crazytank_newMineus.png", function (...)

        self.num = math.max(self.num - 1, 0)
        refresh()

    end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))
    G_addScale9Sp2(self.bgLayer, ccp(G_getPx(editBoxBg) - 90, G_getPy(editBoxBg)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(50,50), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum - 1)*20-9, callFun = function (...)

        self.num = math.max(self.num - 1, 0)
        refresh()

    end})

    local addBtn = G_createBotton(self.bgLayer, ccp(G_getPx(editBoxBg) + 90, G_getPy(editBoxBg)), {}, "crazytank_newPlus.png", "crazytank_newPlus.png", "crazytank_newPlus.png", function (...)

        self.num = math.min(self.maxNum, self.num + 1)
        refresh()

    end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))
    G_addScale9Sp2(self.bgLayer, ccp(G_getPx(editBoxBg) + 90, G_getPy(editBoxBg)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(50,50), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum - 1)*20-9, callFun = function (...)

        self.num = math.min(self.maxNum, self.num + 1)
        refresh()

    end})
    refresh()

    local confirmBtn, confirmMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 60), {getlocal("confirm"), G_getLS(22, 18),ccc3(0,0,0)}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 278 then
            crazyTankGuideMgr:endNewGuid()
        end

        if self.num == 0 then
            G_showTipsDialog(getlocal("crazytank_speeduptip1"))
            do return end
        end

        local p6num = crazytankVoApi:getPropNum("p3")
        if p6num < self.num then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("crazytank_name_p3")}))
            do return end
        end

        G_showTipsDialog(getlocal("crazytank_speedupsuccess"))

        self:close()

        if callback then
            callback(self.num)
        end

    end, 0.75, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))

    G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

    end, opacity = 255 * 0.7, priority = -(self.layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

--挖矿养成线属性详情
function crazytankSmallDialog:showMineAttrsDialog(layerNum, vo)
    crazytankSmallDialog:create():initMineAttrsDialog(layerNum, vo)
end

function crazytankSmallDialog:initMineAttrsDialog(layerNum, vo)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "crazytank_mineattributes_detail"

    local fontSize, nameWidth = G_getLS(18, 16), 90
    local studyData = nil
    if vo then
        studyData = vo.studyData
    else
        studyData = crazytankMineVoApi:getVo().studyData
    end
    
    local specialAttrTb = {"dl","dr","sd","gd","zd","td"}
    local attrTb1,attrTb2,attrTb3,attrTb4 = {},{},{},{}

    if studyData and studyData.bf then
        for k, v in pairs(studyData.bf) do
            for kk, vv in pairs(v) do
                if G_table_contains(specialAttrTb,kk) then
                    attrTb2[kk] = (attrTb2[kk] or 0) + vv
                else
                    attrTb1[kk] = (attrTb1[kk] or 0) + vv
                end
            end
        end
    end

    local randsx={"abs","aca","ada","adg","acr","avt"}
    if studyData and studyData.qbf then
        for k, v in pairs(studyData.qbf) do
            for kk, vv in pairs(v) do
                if G_table_contains(specialAttrTb,kk) then
                    attrTb2[kk] = (attrTb2[kk] or 0) + vv
                else
                    if G_table_contains(randsx, kk) then
                        attrTb4[kk] = (attrTb4[kk] or 0) + vv
                    else
                        attrTb3[kk] = (attrTb3[kk] or 0) + vv    
                    end
                end
            end
        end
    end
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local bgSprite,titleLb,closeBtn,closeMenu = G_CreateCrazytank_SmallDialog3(CCSize(395,674), {getlocal("planeRefit_attributeDetails")}, function ()
        self:close()
    end, self.layerNum)
    self.bgLayer = bgSprite
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.bgSize = CCSize(G_getW(self.bgLayer), G_getH(self.bgLayer))

    local titleW = G_getW(titleLb)

    local tvWidth, tvHeight = self.bgSize.width - 40, 590
    local attrinum = 4
    nameWidth = self.bgSize.width - 40 - 120

    local cellHeightTb = {}
    cellHeightTb[1] = 20
    cellHeightTb[2] = 20
    cellHeightTb[3] = 20
    cellHeightTb[4] = 20

    for k, v in pairs(attrTb1) do
        local nameLb = GetTTFLabelWrap(getlocal(string.format("crazytank_mine_skillDesc_2_%s", k)), fontSize, CCSizeMake(nameWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        cellHeightTb[1] = cellHeightTb[1] + G_getH(nameLb) + 10
    end
    for k, v in pairs(attrTb2) do
        local nameLb = GetTTFLabelWrap(getlocal(string.format("crazytank_mine_skillDesc_2_%s", k)), fontSize, CCSizeMake(nameWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        cellHeightTb[2] = cellHeightTb[2] + G_getH(nameLb) + 10
    end
    for k, v in pairs(attrTb3) do
        local nameLb = GetTTFLabelWrap(getlocal(string.format("crazytank_mine_skillDesc_2_%s", k)), fontSize, CCSizeMake(nameWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        cellHeightTb[3] = cellHeightTb[3] + G_getH(nameLb) + 10
    end

    for k, v in pairs(attrTb4) do
        local nameLb = GetTTFLabelWrap(getlocal(string.format("crazytank_mine_skillDesc_2_%s", k)), fontSize, CCSizeMake(nameWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        cellHeightTb[4] = cellHeightTb[4] + G_getH(nameLb) + 10
    end

    local isbothNullData,hasChIdx = true,0
    if not next(attrTb1) then
        cellHeightTb[1] = 0
    end
    if not next(attrTb2) then
        cellHeightTb[2] = 0
    end
    if not next(attrTb3) then
        cellHeightTb[3] = 0
    end
    if not next(attrTb4) then
        cellHeightTb[4] = 0
    end
    for k,v in pairs(cellHeightTb) do
        if v > 0 then
            isbothNullData = false
            hasChIdx = hasChIdx + 1
            -- do break end
        end
    end

    self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), attrinum, function (idx)
        return CCSizeMake(tvWidth, cellHeightTb[idx + 1] > 0 and cellHeightTb[idx + 1]+5 or 0)
    end, function (cell, cellSize, idx, cellNum)
        if idx == 0 and next(attrTb1) then
            local cellBg = G_addScale9Sp2(cell, ccp(0,0), "crazytank_newUIBg6.png", CCRect(5, 17, 1, 1), CCSizeMake(tvWidth, cellHeightTb[1]), {anchorCcp = ccp(0,0), opacity = 255*0.3,zorder=0})
            local textPosY = cellHeightTb[1] - 15
            -- local titleBg = G_addSp3(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)-25), "crazytank_newTitleBg2.png", {anchorCcp = ccp(0.5, 0.5)})
            -- G_addLb(titleBg, getCenterPoint(titleBg), getlocal("crazytank_mine_study_lb6"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5),fColor = ccc3(145,145,145)})
            
            for k, v in pairs(attrTb1) do
                local vstr = string.format("+%s", crazytankVoApi:formatAttributeValue(k, v))
                local nameLb = G_addWrapLb2(cellBg, ccp(30, textPosY), getlocal(string.format("crazytank_mine_skillDesc_2_%s", k)), fontSize, nameWidth, {anchorCcp = ccp(0,1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop,fColor = ccc3(145,145,145)})
                local valueLb = G_addLb(cellBg,ccp(self.bgSize.width - 60,textPosY),vstr,fontSize,{anchorCcp=ccp(1,1),fColor = ccc3(145,145,145)})
                textPosY = textPosY - G_getH(nameLb) - 10
            end
        elseif idx == 1 and next(attrTb2) then
            local cellBg = G_addScale9Sp2(cell, ccp(0,0), "crazytank_newUIBg6.png", CCRect(5, 17, 1, 1), CCSizeMake(tvWidth, cellHeightTb[2]), {anchorCcp = ccp(0,0), opacity = 255*0.3,zorder=0})
            local textPosY = cellHeightTb[2] - 15
            -- local titleBg = G_addSp3(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)-25), "crazytank_newTitleBg2.png", {anchorCcp = ccp(0.5, 0.5)})
            -- G_addLb(titleBg, getCenterPoint(titleBg), getlocal("crazytank_mine_study_lb7"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5),fColor = ccc3(145,145,145)})
            for k, v in pairs(attrTb2) do
                local vstr = string.format("+%s", crazytankVoApi:formatAttributeValue(k, v))
                local nameLb = G_addWrapLb2(cellBg, ccp(30, textPosY), getlocal(string.format("crazytank_mine_skillDesc_2_%s", k)), fontSize, nameWidth, {anchorCcp = ccp(0,1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop,fColor = ccc3(145,145,145)})
                local valueLb = G_addLb(cellBg,ccp(self.bgSize.width - 60,textPosY),vstr,fontSize,{anchorCcp=ccp(1,1),fColor = ccc3(145,145,145)})
                textPosY = textPosY - G_getH(nameLb) - 10
            end
        elseif idx == 2 and next(attrTb3) then
            local cellBg = G_addScale9Sp2(cell, ccp(0,0), "crazytank_newUIBg6.png", CCRect(5, 17, 1, 1), CCSizeMake(tvWidth, cellHeightTb[3]), {anchorCcp = ccp(0,0), opacity = 255*0.3,zorder=0})
            local textPosY = cellHeightTb[3] - 15
            -- local titleBg = G_addSp3(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)-25), "crazytank_newTitleBg2.png", {anchorCcp = ccp(0.5, 0.5)})
            -- G_addLb(titleBg, getCenterPoint(titleBg), getlocal("crazytank_mine_study_lb8"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5),fColor = ccc3(145,145,145)})
            for k, v in pairs(attrTb3) do
                local vstr = string.format("+%s", crazytankVoApi:formatAttributeValue(k, v))
                local nameLb = G_addWrapLb2(cellBg, ccp(30, textPosY), getlocal(string.format("crazytank_mine_skillDesc_2_%s", k)), fontSize, nameWidth, {anchorCcp = ccp(0,1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop,fColor = ccc3(145,145,145)})
                local valueLb = G_addLb(cellBg,ccp(self.bgSize.width - 60,textPosY),vstr,fontSize,{anchorCcp=ccp(1,1),fColor = ccc3(145,145,145)})
                textPosY = textPosY - G_getH(nameLb) - 10
            end
        elseif idx == 3 and next(attrTb4) then
            local cellBg = G_addScale9Sp2(cell, ccp(0,0), "crazytank_newUIBg6.png", CCRect(5, 17, 1, 1), CCSizeMake(tvWidth, cellHeightTb[4]), {anchorCcp = ccp(0,0), opacity = 255*0.3,zorder=0})
            local textPosY = cellHeightTb[4] - 15

            for k, v in pairs(attrTb4) do
                local vstr = string.format("+%s", crazytankVoApi:formatAttributeValue(k, v))
                local nameLb = G_addWrapLb2(cellBg, ccp(30, textPosY), getlocal(string.format("crazytank_mine_skillDesc_2_%s", k)), fontSize, nameWidth, {anchorCcp = ccp(0,1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop,fColor = ccc3(145,145,145)})
                local valueLb = G_addLb(cellBg,ccp(self.bgSize.width - 60,textPosY),vstr,fontSize,{anchorCcp=ccp(1,1),fColor = ccc3(145,145,145)})
                textPosY = textPosY - G_getH(nameLb) - 10
            end
        end
    end)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(20, 40))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 2)
    if isbothNullData then
        G_addWrapLb2(self.bgLayer,ccp(self.bgSize.width * 0.5,self.bgSize.height * 0.5),getlocal("championshipWar_no_buff"),G_getLS(25,20),nameWidth,{anchorCcp=ccp(0.5,0.5),hAlignment = kCCTextAlignmentCenter,vAlignment = kCCVerticalTextAlignmentCenter,fColor=G_ColorGray})
    else
        if hasChIdx > 2 then
            self.dirArrowSp = G_addSp3(self.bgLayer, ccp(self.bgSize.width * 0.5, 25), "crazytank_newArrowDown.png", {anchorCcp = Anchor.MiddleCenter, scale = 1.2})
        end
    end

    G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

    end, opacity = 255 * 0.7, priority = -(self.layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankSmallDialog:showSkillStudyFinishedLayer(skillID, layerNum)
    crazytankSmallDialog:create():initSkillStudyFinishedLayer(skillID, layerNum)
end

function crazytankSmallDialog:initSkillStudyFinishedLayer(skillID, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = false
    self.sd_type = "crazywkskill_studyfinishedLayer"

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)

    G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

    end, opacity = 255 * 0.65, priority = -(self.layerNum - 1) * 20 - 1})

    self.fadeActionTargetTb = {} --存储需要播放特效的精灵

    local panelBg = G_addSp3(self.dialogLayer, ccp(G_SW * 0.5, G_SH * 0.5), "crazywks_skillcBg.png", {anchorCcp = ccp(0.5, 0.5), noTouch = true, opacity = 0})
    table.insert(self.fadeActionTargetTb, panelBg)
    self.bgLayer = panelBg

    local titleLb = G_addWrapLb2(panelBg, ccp(G_getW(panelBg) * 0.5, 266), getlocal("crazytank_mine_study_lb5"), G_getLS(25, 20), 210, {anchorCcp = ccp(0.5, 0), fColor = G_ColorWhite, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom, opacity = 0, bold = true})
    table.insert(self.fadeActionTargetTb, titleLb)

    G_addOneEff(panelBg, ccp(G_getW(panelBg) * 0.5, G_getH(panelBg) * 0.5), 10, "crazywks_ani1_", {delay = 0.1, childNum = 0, startIdx = 0, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, isOne = true})

    local skillCfg = crazytankMineVoApi:getStudyCfg()[skillID]
    local skillBgPic = "crazywks_buffBgc_"..skillCfg.ra..".png"
    local skillPic = "crazywks_buff_"..skillCfg.buff..".png"
    local name, color = crazytankMineVoApi:getSkillNameAndColor(skillID, "tree")

    local skillBg = G_addSp3(panelBg, ccp(G_getW(panelBg) * 0.5, 165), skillBgPic, {anchorCcp = ccp(0.5, 0.5), noTouch = false, opacity = 0})
    local iconSp = G_addSp3(skillBg, ccp(G_getW(skillBg) * 0.5 + 1, G_getH(skillBg) * 0.5 - 1), skillPic, {anchorCcp = ccp(0.5, 0.5), noTouch = false, opacity = 0})
    local nameLb = G_addLb(skillBg, ccp(G_getW(skillBg) * 0.5, G_getH(skillBg) + 30), name, G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5), fColor = color, opacity = 0})

    table.insert(self.fadeActionTargetTb, skillBg)
    table.insert(self.fadeActionTargetTb, iconSp)
    table.insert(self.fadeActionTargetTb, nameLb)

    local buffRate = 1
    local buffTb = {"dr","gd","sd","td","zd"}
    if G_table_contains(buffTb, skillCfg.buff) then
        buffRate = 100
    end
    --技能描述部分
    local skillLv = crazytankMineVoApi:getSkillLevelByID(skillID, "tree")
    local curDesc = ""
    if skillLv <= 0 then
        curDesc = getlocal("crazytank_mine_skillDesc_"..skillCfg.buff, {0})
    else
        curDesc = getlocal("crazytank_mine_skillDesc_"..skillCfg.buff, {skillCfg.buffnum[skillLv] * buffRate})
    end

    local curDescLb = G_addWrapLb2(panelBg, ccp(G_getW(panelBg) * 0.5, 120), curDesc, G_getLS(20, 18), 400,{anchorCcp = ccp(0.5, 1), fColor = G_ColorYellow, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop, opacity = 0, zorder = 2})
    table.insert(self.fadeActionTargetTb, curDescLb)

    local confirmBtn, confirmMenu = G_createBotton(panelBg, ccp(G_getW(panelBg) * 0.5, 45), {getlocal("confirm"), G_getLS(20, 18), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)
        
        self:close()

    end, 0.7, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))
    confirmMenu:setOpacity(0)
    table.insert(self.fadeActionTargetTb, confirmMenu)

    for k, v in pairs(self.fadeActionTargetTb) do
        if v and not tolua.isnull(v) then
            v:runAction(CCFadeTo:create(0.3, 255))
        end
    end

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankSmallDialog:showSkillAttributeExchangeDialog(skillID, exkey, layerNum)
    crazytankSmallDialog:create():initSkillAttributeExchangeDialog(skillID, exkey, layerNum)
end

function crazytankSmallDialog:initSkillAttributeExchangeDialog(skillID, exkey, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = false
    self.sd_type = "crazywkskill_attribute_exchange"

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)

    local bgSprite, titleLb,closeBtn,closeMenu = G_CreateCrazytank_SmallDialog3(CCSize(488, 468), {getlocal("crazywk_attri_exchange")}, function ()
        self:close()
    end, self.layerNum)
    self.bgLayer = bgSprite
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.bgSize = CCSize(G_getW(self.bgLayer), G_getH(self.bgLayer))

    local panelBg = G_addScale9Sp2(self.bgLayer, ccp(self.bgSize.width * 0.5, self.bgSize.height - 50), "crazywks_s9bg5.png", CCRect(10, 10, 1, 1), CCSizeMake(458, 310), {anchorCcp = Anchor.UpperCenter})

    G_addWrapLb2(panelBg, ccp(20, G_getH(panelBg) - 28), getlocal("crazywk_attri_exselect"), G_getLS(22, 18), 400,{anchorCcp = ccp(0, 0.5)})

    local studyData = crazytankMineVoApi:getVo().studyData
    local exValue = 0
    if studyData.qbf and studyData.qbf[skillID] then
        exValue = (studyData.qbf[skillID][exkey] or 0)
    end
    local randsx = G_clone(crazytankMineVoApi:getCfg().region[skillID].randsx)
    for k, v in pairs(randsx) do
        if v == exkey then
            table.remove(randsx, k)
        end
    end

    local posX = 10
    local posY = G_getH(panelBg) - 50
    
    local smallFontSize = G_getLS(18, 16)
    local attriWidth, attriHeight, spaceH = 436, 45, 5
    local buffRate = 1

    local selectIdx = 1
    local checkBoxTb = {}

    for k, v in pairs(randsx) do
        local attriPosY = posY - attriHeight * 0.5 - (k - 1) * (attriHeight + 2)
        local skillDescBg = G_addScale9Sp2(panelBg, ccp(G_getW(panelBg) * 0.5, attriPosY), "crazywks_s9bg4.png", CCRect(10, 10, 1, 1), CCSizeMake(attriWidth, attriHeight), {anchorCcp = ccp(0.5, 0.5)})

        local curValue = 0
        if studyData.qbf and studyData.qbf[skillID] then
            curValue = (studyData.qbf[skillID][v] or 0)
        end

        local curValueStr = string.format("%.2f", curValue * 100) .. "%"
        local lb1 = G_addLb(skillDescBg, ccp(posX, G_getH(skillDescBg) * 0.5), getlocal(string.format("crazytank_property_%s", v), {""}), smallFontSize, {anchorCcp = ccp(0, 0.5)})
        local lb2 = G_addLb(skillDescBg, ccp(G_getPx(lb1) + G_getW(lb1), G_getPy(lb1)), curValueStr, smallFontSize, {anchorCcp = ccp(0, 0.5), fColor = exValue > curValue and G_ColorRed or G_ColorGreen})

        local function onClickCheckBox(tag, obj)
            if obj and tolua.cast(obj, "CCMenuItemToggle") then
                local isSelected = (obj:getSelectedIndex() == 1)
                if isSelected then
                    selectIdx = k
                end

                for k, v in pairs(checkBoxTb) do
                    if k ~= selectIdx then
                        v:setSelectedIndex(0)
                    end
                end
            end
        end    
        local checkBox, checkBoxItem = G_createCheckBox("crazywk_attri_uncheck.png", "crazywk_attri_check.png", onClickCheckBox)
        checkBoxItem:setAnchorPoint(ccp(0.5, 0.5))
        checkBox:setPosition(ccp(G_getW(skillDescBg) - 30, G_getH(skillDescBg) * 0.5))
        checkBox:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        skillDescBg:addChild(checkBox)

        if selectIdx == k then
            checkBoxItem:setSelectedIndex(1)
        end

        checkBoxTb[k] = checkBoxItem
    end

    local mBtn, mMenu = G_createBotton(self.bgLayer, ccp(self.bgSize.width * 0.5, 45), {getlocal("confirm"), G_getLS(20, 18), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)
        local function requestCallback( fn, data )
            local ret, sData = base:checkServerData(data)
            if ret then
                local vo = crazytankMineVoApi:getVo()
                vo:updateSpecialData(sData.data.crazywk)
                crazytankVoApi:formatData(sData.data.crazytank)
                eventDispatcher:dispatchEvent("crazywks.refresh", {action = "skill.attribute.exchange"})

                self:close()
            end
        end
        local t1 = exkey
        local t2 = randsx[selectIdx]
        socketHelper:crazyTankMine_attriExchange(skillID, t1, t2, requestCallback)
    end, 0.85, -(self.layerNum - 1) * 20 - 6)

    local costPosY = 85
    local skillCfg = crazytankMineVoApi:getCfg().region[skillID]
    local costId = skillCfg.changecost
    local costNum = skillCfg.changenum
    local ownNum = crazytankVoApi:getPropNum(costId)
    local costSp = G_addSp3(self.bgLayer, ccp(0, 0), crazytankVoApi:getPropPic(costId), {anchorCcp = ccp(0, 0.5), scale = 0.35})
    local costLb = G_addLb(self.bgLayer, ccp(0, 0), costNum, 20, {anchorCcp = ccp(0, 0.5)})
    local ownLb = G_addLb(self.bgLayer, ccp(0, 0), string.format("/%d", ownNum), 20, {anchorCcp = ccp(0, 0.5)})
    local width = G_getW(costSp, true) + G_getW(costLb) + G_getW(ownLb)
    G_setP(costSp, ccp(self.bgSize.width * 0.5 - width * 0.5, costPosY))
    G_setP(costLb, ccp(G_getPx(costSp) + G_getW(costSp, true), costPosY))
    G_setP(ownLb, ccp(G_getPx(costLb) + G_getW(costLb), costPosY))
    if ownNum >= costNum then
        ownLb:setColor(G_ColorWhite)
    else
        ownLb:setColor(G_ColorRed)
        mBtn:setEnabled(false)
    end

    G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

    end, opacity = 255 * 0.65, priority = -(self.layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

return crazytankSmallDialog
