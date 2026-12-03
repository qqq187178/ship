--装备附魔
local crazytankEquipEnchantmentSmallDialog = class("crazytankEquipEnchantmentSmallDialog", smallDialog:new())

function crazytankEquipEnchantmentSmallDialog:ctor()
    crazytankVoApi:addShowedDialog(self)
end

function crazytankEquipEnchantmentSmallDialog:showEquipEnchantmentDialog(fumoIndex, layerNum)
    crazytankEquipEnchantmentSmallDialog:create():initEquipEnchantmentDialog(fumoIndex, layerNum)
end

function crazytankEquipEnchantmentSmallDialog:initEquipEnchantmentDialog(fumoIndex, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "equip_enchantment"

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    base:addNeedRefresh(self)

    self.fumoIndex = fumoIndex

    self:createEquipEnchantmentView()

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    self.refreshListener = function (event, data)
        if data.action == "fumoexchange" then
            self:createEquipEnchantmentView()
        end
    end
    eventDispatcher:addEventListener("crazytank.fumo.dialog", self.refreshListener)
end

function crazytankEquipEnchantmentSmallDialog:createEquipEnchantmentView()
    local sd_w, sd_h = 546, 850
    local namefont, numfont, fonth = G_getLS(20, 16), G_getLS(18, 18), 5

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.cfg = crazytankVoApi:getCfg()
    self.vo = crazytankVoApi:getVo()

    local fmdata = crazytankVoApi:getFumoData(self.fumoIndex)
    local fumoLv, fumoJd, fumoActivedEt = (fmdata[1] or 0), (fmdata[2] or 0), (fmdata[3] or 0)

    self.fumoLv = fumoLv
    self.isActived = false

    self.isMaxFumo = false
    if self.fumoLv >= self.cfg.eclv then
        self.isMaxFumo = true
    end

    if base.serverTime < fumoActivedEt then
        self.isActived = true
    end

    local titleCfg = { getlocal("crazytank_enchantment")  }
    self.bgLayer, self.titleLb = G_CreateCrazytank_SmallDialog1(self.bgSize, titleCfg, handler(self, self.close) , self.layerNum,{addBlackBg = true})

    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local titleW = G_getW(self.titleLb)
    local infoBtn = G_addMenuInfo2(self.bgLayer, self.layerNum, ccp(G_getPx(self.titleLb) + titleW + 23, G_getPy(self.titleLb)), {}, nil, 0.8, G_getLS(22, 22), function ()

        local strTb, formatTb = {}, {}
        for k = 1, 8 do
            table.insert(strTb, getlocal(string.format("crazytank_fumo_rule%d", k)))
        end
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("activity_baseLeveling_ruleTitle"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 5})

    local cailiaoBg = G_addSp3(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, sd_h - 72), "crazytank_fumotitlebg.png", { zorder = 1, scaleY = 1.1, anchorCcp = ccp(0.5, 0.5) })
    local fumocailiaoLb = G_addLb(self.bgLayer, ccp(40, sd_h - 72), getlocal("crazytank_fumocailiao"), G_getLS(22, 20), { zorder = 1, anchorCcp = Anchor.MiddleLeft})
    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, sd_h - 72 + G_getH(cailiaoBg) * 0.5), "crazytank_newUIBg5.png", CCRect(40, 40, 2, 2),
                         CCSizeMake(G_getW(cailiaoBg), 220), {anchorCcp = ccp(0.5, 1)})
    
    self.fumoPropLbTb = {}
    local res_kw, res_kh = 118, 31
    local sx = G_getCenterSx(sd_w, res_kw, 4, 3)
    local res_tb = {"p2", "p3", "p4", "p5"}
    for k = 1, 4 do
        local res_kbg = G_addScale9Sp2(self.bgLayer, ccp(sx + (k - 1) * (res_kw + 3), sd_h - 140), "crazytank_check_btn_un.png", CCRect(10, 10, 2, 2), CCSizeMake(res_kw, res_kh), {anchorCcp = ccp(0.5, 0.5)})
        local res_icon = crazytankVoApi:getPropSimpleIcon(res_tb[k], function (...)

        end)
        res_icon:setAnchorPoint(ccp(0.5, 0.5))
        res_icon:setPosition(ccp(20, res_kh * 0.5))
        res_icon:setScale(res_kh / G_getW(res_icon))
        res_kbg:addChild(res_icon)

        local res_numlb = G_addLb(res_kbg, ccp(res_kw - 10, res_kh * 0.5), crazytankVoApi:getPropNum(res_tb[k]), 22, {anchorCcp = Anchor.MiddleRight})

        self.fumoPropLbTb[res_tb[k]] = res_numlb
    end

    local jihuoBg = G_addSp3(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, sd_h - 205), "crazytank_fumotitlebg2.png", { anchorCcp = ccp(0.5, 0.5) })
    --激活状态
    self.fumoActivateStatusLb = G_addLb(self.bgLayer, ccp(40, sd_h - 205), (self.isActived == true) and getlocal("crazytank_fumoactiving") or getlocal("not_activated"), G_getLS(22, 20), {anchorCcp = Anchor.MiddleLeft})

    --激活数量
    self.fumoActivatedNumLb = G_addLb(self.bgLayer, ccp(40, sd_h - 250) , getlocal("acTechUp_skillState2", {crazytankVoApi:getFumoNum(), self.cfg.ecnum}), G_getLS(22, 20), { fColor =ccc3(140, 140,140), anchorCcp = Anchor.MiddleLeft})

    local fumotimeBg = CCNode:create()
    self.bgLayer:addChild(fumotimeBg)
    fumotimeBg:setPosition( G_getW(self.bgLayer) , G_getPy(self.fumoActivateStatusLb))

    --生效剩余时间
    self.fumoTimeLb = G_addLb(fumotimeBg, ccp(-150, G_getH(fumotimeBg) * 0.5), (self.isActived == true) and GetTimeStrForFleetSlot(fumoActivedEt - base.serverTime) or GetTimeStrForFleetSlot(0), G_getLS(22, 22), {anchorCcp = ccp(1, 0.5) })

    local fumotimeIconSp = G_addSp3(fumotimeBg, ccp( G_getPx(self.fumoTimeLb) - G_getW(self.fumoTimeLb) - 20 , G_getH(fumotimeBg) * 0.5), "crazytank_fumotime.png", {anchorCcp = ccp(1, 0.5)})


    self.cancelFumoBtnPos = ccp(sd_w - 80, G_getPy(fumotimeBg))
    self.cancelFumoBtn, self.cancelFumoMenu = G_createBotton(self.bgLayer, self.cancelFumoBtnPos, {getlocal("cancel"), G_getLS(20, 18)}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

        local fmdata = crazytankVoApi:getFumoData(self.fumoIndex)
        local fumoActivedEt = fmdata[3] or 0
        if fumoActivedEt < base.serverTime then
            do return end
        end

        G_dailyConfirm("equip.enchant.cancel", getlocal("crazytank_fumo_canceltip"), function ( ... )
            
            crazytankVoApi:sockRequest("equip.enchant", {id = self.fumoIndex, cancel = true}, function (data)

                self:createEquipEnchantmentView()

                eventDispatcher:dispatchEvent("equip.refresh", {action = "cancelfumo", eid = "e"..self.fumoIndex})

            end)

        end, self.layerNum + 1,nil,"crazyTank")

    end, 0.5, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

    if self.isActived then
        self.cancelFumoMenu:setPosition(self.cancelFumoBtnPos)
        self.cancelFumoBtn:setEnabled(true)
    else
        self.cancelFumoMenu:setPosition(ccp(99999, 0))
        self.cancelFumoBtn:setEnabled(false)
    end

    local infoBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 285), "crazytank_newUIBg5.png", CCRect(40, 40, 2, 2), CCSizeMake(G_getW(cailiaoBg), 400), {anchorCcp = Anchor.UpperCenter})

    local fumoiconSp = G_addSp3(infoBg, ccp(70, G_getH(infoBg) - 65), "crazytank_fumoicon.png", {anchorCcp = Anchor.MiddleCenter})
    local fumotypeBg = G_addSp3(fumoiconSp, ccp(0, G_getH(fumoiconSp)), "crazytank_fumoetype.png", {anchorCcp = Anchor.MiddleLeft})
    local fumotypeLb = G_addLb(fumotypeBg, ccp(5, G_getH(fumotypeBg) * 0.5), getlocal(string.format("crazytank_epe%d_name", self.fumoIndex)), G_getLS(18, 16), {anchorCcp = Anchor.MiddleLeft})

    local fumoLevelOffsetY = 0
    if not G_isZhCNorZhTW() then
        fumoLevelOffsetY = -10
    end

    self.fumoLevelLb = G_addLb(infoBg, ccp(0, 0), getlocal("crazytank_fumolevel", {fumoLv, self.cfg.eclv}), namefont, {anchorCcp = Anchor.MiddleLeft})
    G_setP(self.fumoLevelLb, ccp(130, G_getH(infoBg) - G_getH(self.fumoLevelLb) * 0.5 - 20 + fumoLevelOffsetY))

    local fumoCfg = self.cfg.ecsx[self.fumoIndex]
    local sxtype, lvsx = fumoCfg.sxtpye, fumoCfg.lvsx
    local curv = crazytankVoApi:formatAttributeValue(sxtype, lvsx[fumoLv + 1])
    local nextv = ""
    if self.isMaxFumo then
        nextv = getlocal("donatePointMax")
    else
        nextv = crazytankVoApi:formatAttributeValue(sxtype, lvsx[fumoLv + 2])
    end

    local nameLb = G_addLb(infoBg, ccp(0, 0), string.format("%s%s", getlocal(string.format("crazytank_property_%s", sxtype), {""}), curv), namefont, {anchorCcp = Anchor.MiddleLeft})

    G_setP(nameLb, ccp(G_getPx(self.fumoLevelLb), G_getPy(self.fumoLevelLb) - G_getH(self.fumoLevelLb) * 0.5 - G_getH(nameLb) * 0.5 - fonth))

    G_addSp3(infoBg, ccp(G_getPx(nameLb) + G_getW(nameLb) + 30, G_getPy(nameLb)), "crazytank_greenarrow.png", {anchorCcp = Anchor.MiddleCenter})

    local nextValueLb = G_addLb(infoBg, ccp(G_getPx(nameLb) + G_getW(nameLb) + 60, G_getPy(nameLb)), nextv, namefont, {anchorCcp = Anchor.MiddleLeft})

    local descLb = G_addWrapLb2(infoBg, ccp(0, 0), crazytankVoApi:getAttributeSimpleDesc(sxtype), namefont, 320, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})
    G_setP(descLb, ccp(G_getPx(self.fumoLevelLb), G_getPy(nameLb) - G_getH(nameLb) * 0.5 - G_getH(descLb) * 0.5 - fonth))

    local fumpprogressPosY = G_getLS(G_getH(infoBg) - 150, G_getH(infoBg) - 180)
    local fumoprogressBg = G_addScale9Sp2(infoBg, ccp(G_getW(infoBg) * 0.5, G_getH(infoBg) - 150), "crazytank_newPro1Bg.png", CCRect(160, 6, 2, 2), CCSizeMake(316, 23), {anchorCcp = Anchor.MiddleCenter})
    fumoprogressBg:setScaleX(1.2)

    local fumoprogressTimer = AddProgramTimer(fumoprogressBg, ccp(0, 0), 24, 25, "", nil, "crazytank_newPro1.png", 26, nil, nil, nil, nil, 18)
    fumoprogressTimer:setAnchorPoint(Anchor.MiddleCenter)
    fumoprogressTimer:setPosition(getCenterPoint(fumoprogressBg))
    self.fumoprogressTimer = fumoprogressTimer
    self.fumoprogressLb = tolua.cast(fumoprogressTimer:getChildByTag(25), "CCLabelTTF")
    self.fumoprogressLb:setScaleX(1/1.2)
    self.fumoprogressLb:setPositionY(G_getPy(self.fumoprogressLb) + 25)
    self.fumoprogressLb:setColor(ccc3(150, 150, 150))
    if self.isMaxFumo then
        self.fumoprogressLb:setString(getlocal("donatePointMax"))
        fumoprogressTimer:setPercentage(100)
    else
        local needJd = self.cfg.ecexp[fumoLv + 1]
        self.fumoprogressLb:setString(string.format("%d/%d", fumoJd, needJd))
        fumoprogressTimer:setPercentage((fumoJd / needJd) * 100)
    end

    local materialsCostPanelBg = G_addScale9Sp2(infoBg, ccp(G_getW(infoBg) * 0.5, G_getH(infoBg) - 190), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(440, 188), {anchorCcp = Anchor.UpperCenter, opacity = 255 * 0.2})
    materialsCostPanelBg:setOpacity(0)

    local materialsCostTitleBg = G_addScale9Sp2(materialsCostPanelBg, ccp(G_getW(materialsCostPanelBg) * 0.5, G_getH(materialsCostPanelBg)), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(cailiaoBg), 35), {anchorCcp = Anchor.UpperCenter, opacity = 255 * 0.3})
    local materialsCostTitleLb = G_addLb(materialsCostTitleBg, getCenterPoint(materialsCostTitleBg), getlocal("alien_tech_consume_material"), G_getLS(24, 22), {anchorCcp = Anchor.MiddleCenter})

    local r1, cost = crazytankVoApi:getFumoCost(self.fumoIndex, (self.isMaxFumo == true) and fumoLv or (fumoLv + 1))

    local cn, cw, cs = SizeOfTable(cost), 80, 10

    sx = G_getCenterSx(G_getW(materialsCostPanelBg), cw, cn, cs)

    self.fumoCostInfoTb = {}
    self.isMaterialsEnough = true

    local ridx = 0
    for k, v in pairs(res_tb) do
        if cost[v] then
            ridx = ridx + 1

            local icon = crazytankVoApi:getItemIcon("ct", v)
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setScale(cw / G_getW(icon))
            icon:setPosition(ccp(sx + (ridx - 1) * (cw + cs), 80))
            materialsCostPanelBg:addChild(icon)

            local own = crazytankVoApi:getPropNum(v)
            local costLb = G_addLb(materialsCostPanelBg, ccp(0, 0), tostring(cost[v]), numfont, {anchorCcp = Anchor.MiddleLeft})
            local ownLb = G_addLb(materialsCostPanelBg, ccp(0, 0), string.format("/%d", own), numfont, {anchorCcp = Anchor.MiddleLeft})
            local tw = G_getW(costLb) + G_getW(ownLb)
            G_setP(costLb, ccp(G_getPx(icon) - tw * 0.5, G_getPy(icon) - cw * 0.5 - 10))
            G_setP(ownLb, ccp(G_getPx(costLb) + G_getW(costLb), G_getPy(costLb)))
            if cost[v] > own then
                costLb:setColor(G_ColorRed)
                self.isMaterialsEnough = false
            end
            self.fumoCostInfoTb[v] = {icon, costLb, ownLb}
        end
    end

    local r1_sprite = G_addSp3(self.bgLayer, ccp(0, 0), "commonPropIcon_crazytank_p2.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.4})
    local r1_numlb = G_addLb(self.bgLayer, ccp(0, 0), r1, numfont, {anchorCcp = Anchor.MiddleLeft})
    local rw = G_getW(r1_sprite, true) + G_getW(r1_numlb)
    G_setP(r1_sprite, ccp(sd_w * 0.5 - rw * 0.5, 110))
    G_setP(r1_numlb, ccp(G_getPx(r1_sprite) + G_getW(r1_sprite, true), G_getPy(r1_sprite)))

    if self.vo.r1 < r1 then
        r1_numlb:setColor(G_ColorRed)
    end
    self.r1_numlb = r1_numlb

    local fumoBtn, fumoMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 65), {getlocal("crazytank_enchantment"), G_getLS(22, 20), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)
        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 232 then
            crazyTankGuideMgr:endNewGuid()
        end

        self.vo = crazytankVoApi:getVo()
        if self.vo.r1 < r1 then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("commonPropName_crazytank_p2")}))
            do return end
        elseif not self.isMaterialsEnough then
            G_showTipsDialog(getlocal("crazytank_material_notenough2"))
            do return end
        end

        local fumoNum, maxNum = crazytankVoApi:getFumoNum(), self.cfg.ecnum
        if fumoNum >= maxNum then
            local fmdata = crazytankVoApi:getFumoData(self.fumoIndex)
            local fumoActivedEt = fmdata[3] or 0
            if base.serverTime > fumoActivedEt then
                G_showTipsDialog(getlocal("crazytank_fumomax"))
                do return end
            end
        end

        crazytankVoApi:sockRequest("equip.enchant", {id = self.fumoIndex}, function (data)

            self:refreshEquipEnchantmentView()

            eventDispatcher:dispatchEvent("equip.refresh", {action = "fumo", eid = "e"..self.fumoIndex})

        end)

    end, 0.8, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

    local exchangeBtn = G_addSp3(self.bgLayer, ccp(85, 95), "crazytank_exchaneicon.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

        crazytankEquipEnchantmentSmallDialog:showEnchantmentMaterialsExchangeDialog(self.layerNum + 1)

    end, priority = -(self.layerNum - 1) * 20 - 4})

    local exchangeLb = G_addLb(self.bgLayer, ccp(0, 0), getlocal("crazytank_exchange"), G_getLS(20, 18), {anchorCcp = Anchor.MiddleCenter})
    G_setP(exchangeLb, ccp(G_getPx(exchangeBtn), G_getPy(exchangeBtn) - G_getH(exchangeBtn) * 0.5 - G_getH(exchangeLb) * 0.5))

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 231 then
        crazyTankGuideMgr:setGuideStepField(232, fumoBtn)
        crazyTankGuideMgr:showGuide(232)
    end

end

function crazytankEquipEnchantmentSmallDialog:refreshEquipEnchantmentView()
    self.vo = crazytankVoApi:getVo()
    local fmdata = crazytankVoApi:getFumoData(self.fumoIndex)
    local fumoLv, fumoJd, fumoActivedEt = (fmdata[1] or 0), (fmdata[2] or 0), (fmdata[3] or 0)
    if self.fumoLv ~= fumoLv then
        self:createEquipEnchantmentView()
    else
        self.fumoLv = fumoLv

        self.isActived = false
        if base.serverTime < fumoActivedEt then
            self.isActived = true
        end

        for k, v in pairs(self.fumoPropLbTb) do
            local num = crazytankVoApi:getPropNum(k)
            local propLb = tolua.cast(v, "CCLabelTTF")
            if propLb then
                propLb:setString(num)
            end
        end

        self.fumoActivateStatusLb:setString((self.isActived == true) and getlocal("crazytank_fumoactiving") or getlocal("not_activated"))
        self.fumoActivatedNumLb:setString(getlocal("acTechUp_skillState2", {crazytankVoApi:getFumoNum(), self.cfg.ecnum}))
        self.fumoTimeLb:setString((self.isActived == true) and GetTimeStrForFleetSlot(fumoActivedEt - base.serverTime) or GetTimeStrForFleetSlot(0))
        if not self.isMaxFumo then
            local needJd = self.cfg.ecexp[fumoLv + 1]
            self.fumoprogressTimer:setPercentage((fumoJd / needJd) * 100)
            self.fumoprogressLb:setString(string.format("%d/%d", fumoJd, needJd))
        end

        if self.isActived then
            self.cancelFumoMenu:setPosition(self.cancelFumoBtnPos)
            self.cancelFumoBtn:setEnabled(true)
        else
            self.cancelFumoMenu:setPosition(ccp(99999, 0))
            self.cancelFumoBtn:setEnabled(false)
        end

        self.isMaterialsEnough = true

        local r1, cost = crazytankVoApi:getFumoCost(self.fumoIndex, (self.isMaxFumo == true) and fumoLv or (fumoLv + 1))

        local own, tw = 0, 0
        for k, v in pairs(self.fumoCostInfoTb) do
            local icon, costLb, ownLb = tolua.cast(v[1], "CCSprite"), tolua.cast(v[2], "CCLabelTTF"), tolua.cast(v[3], "CCLabelTTF")

            own = crazytankVoApi:getPropNum(k)

            costLb:setString(tostring(cost[k]))
            ownLb:setString(string.format("/%d", own))

            tw = G_getW(costLb) + G_getW(ownLb)

            G_setPx(costLb, G_getPx(icon) - tw * 0.5)
            G_setPx(ownLb, G_getPx(costLb) + G_getW(costLb))

            if cost[k] > own then
                costLb:setColor(G_ColorRed)
                self.isMaterialsEnough = false
            else
                costLb:setColor(G_ColorWhite)
            end
        end

        if self.vo.r1 < r1 then
            self.r1_numlb:setColor(G_ColorRed)
        end
    end
end

function crazytankEquipEnchantmentSmallDialog:showEnchantmentMaterialsExchangeDialog(layerNum)
    crazytankEquipEnchantmentSmallDialog:create():initEnchantmentMaterialsExchangeDialog(layerNum)
end

function crazytankEquipEnchantmentSmallDialog:initEnchantmentMaterialsExchangeDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "materials_exchange"

    local sd_w, sd_h = 570, 650

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local titleCfg = {getlocal("crazytank_cailiaoex")}
    self.bgLayer = G_CreateCrazytank_SmallDialog3(CCSizeMake(sd_w, sd_h), titleCfg, handler(self, self.close), self.layerNum ,{addBlackBg = true})

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local fumocailiaoLb = G_addLb(self.bgLayer, ccp(20, sd_h - 60), getlocal("crazytank_fumocailiao"), G_getLS(24, 22), { fColor =ccc3(160, 160, 160), anchorCcp = Anchor.MiddleLeft})

    self.fumoPropLbTb = {}
    local res_kw, res_kh = 118, 31
    local sx = G_getCenterSx(sd_w, res_kw, 4, 18)
    local res_tb = {"p2", "p3", "p4", "p5"}
    for k = 1, 4 do
        local res_kbg = G_addScale9Sp2(self.bgLayer, ccp(sx + (k - 1) * (res_kw + 18), sd_h - 100), "crazytank_check_btn_un.png", CCRect(10, 10, 2, 2), CCSizeMake(res_kw, res_kh), {anchorCcp = ccp(0.5, 0.5)})
        local res_icon = crazytankVoApi:getPropSimpleIcon(res_tb[k], function (...)

        end)
        res_icon:setAnchorPoint(ccp(0.5, 0.5))
        res_icon:setPosition(ccp(20, res_kh * 0.5))
        res_icon:setScale(res_kh / G_getW(res_icon))
        res_kbg:addChild(res_icon)

        local res_numlb = G_addLb(res_kbg, ccp(res_kw - 10, res_kh * 0.5), crazytankVoApi:getPropNum(res_tb[k]), 22, {anchorCcp = Anchor.MiddleRight})

        self.fumoPropLbTb[res_tb[k]] = res_numlb
    end

    local expanelBg = G_addScale9Sp2(self.bgLayer, ccp(20, sd_h - 130), "crazytank_check_btn_un.png", CCRect(10, 10, 2, 2), CCSizeMake(sd_w - 40, 350), { anchorCcp = ccp(0, 1)})

    local exres_posy = G_getH(expanelBg) - 70
    local exres_iconw = 68
    local exres_tb = {"p3", "p4", "p5"}
    local ids = {p3 = 0, p4 = 0, p5 = 0}
    for k, v in pairs(exres_tb) do
        local res_icon = crazytankVoApi:getItemIcon("ct", v, function (...)

        end)
        res_icon:setAnchorPoint(ccp(0.5, 0.5))
        res_icon:setPosition(ccp(102, exres_posy))
        res_icon:setScale(exres_iconw / G_getW(res_icon))
        expanelBg:addChild(res_icon)

        local editBoxBg, editBox, numLb

        numLb = G_addLb(expanelBg, ccp(326, G_getPy(res_icon)), 0, 22, {anchorCcp = Anchor.MiddleCenter, zorder = 3})

        editBoxBg = G_addScale9Sp2(expanelBg, ccp(326, G_getPy(res_icon)), "crazytank_newUIBg8.png", CCRect(24, 10, 1, 1), CCSizeMake(218, 33), {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

            if editBox then
                editBox:setVisible(true)
            end

        end, priority = -(self.layerNum - 1) * 20 - 4})

        local xbox = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_newUIBg8.png", CCRect(24, 10, 1, 1), function () end)
        editBox = G_editBoxWithNumberShow(expanelBg, 1, ccp(G_getPx(editBoxBg), G_getPy(editBoxBg)), xbox, CCSizeMake(218, 33), 0, 100000, 0, numLb, function (inputstr)

            ids[v] = tonumber(inputstr)
            numLb:setString(inputstr)
            local cost = crazytankVoApi:getFumoMaterialsExchangeCost(ids)
            self.materialCostLb:setString(tostring(cost))

        end)
        editBox:setAnchorPoint(ccp(0.5, 0.5))

        local minusBtn = G_createBotton(expanelBg, ccp(G_getPx(editBoxBg) - 138, G_getPy(editBoxBg)), {}, "crazytank_minbtn.png", "crazytank_minbtn_down.png", "crazytank_minbtn.png", function (...)

            ids[v] = ids[v] - 1
            if ids[v] <= 0 then
                ids[v] = 0
            end
            numLb:setString(tostring(ids[v]))

            local cost = crazytankVoApi:getFumoMaterialsExchangeCost(ids)
            self.materialCostLb:setString(tostring(cost))

        end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))

        local addBtn = G_createBotton(expanelBg, ccp(G_getPx(editBoxBg) + 138, G_getPy(editBoxBg)), {}, "crazytank_addbtn.png", "crazytank_addbtn_down.png", "crazytank_addbtn.png", function (...)

            ids[v] = ids[v] + 1
            numLb:setString(tostring(ids[v]))
            local cost = crazytankVoApi:getFumoMaterialsExchangeCost(ids)
            self.materialCostLb:setString(tostring(cost))

        end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))

        exres_posy = exres_posy - 95
    end


    local costTextLb = G_addLb(self.bgLayer, ccp(180, 130), getlocal("crazytank_materialcost", {""}), G_getLS(24, 22), {anchorCcp = Anchor.MiddleLeft})

    local materialSp = crazytankVoApi:getPropSimpleIcon("p2")
    materialSp:setAnchorPoint(ccp(0, 0.5))
    materialSp:setPosition(ccp(G_getPx(costTextLb) + G_getW(costTextLb) - 5, G_getPy(costTextLb)))
    materialSp:setScale(45 / G_getW(materialSp))
    self.bgLayer:addChild(materialSp)

    local materialCostLb = G_addLb(self.bgLayer, ccp(G_getPx(materialSp) + G_getW(materialSp, true) + 5, G_getPy(materialSp)), 0, 22, {anchorCcp = ccp(0, 0.5)})

    self.materialCostLb = materialCostLb

    --转化按钮
    local exchangeBtn, exchangeMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 60), {getlocal("crazytank_exchange"), G_getLS(30, 25), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

        local p2num = crazytankVoApi:getPropNum("p2")
        local cost = crazytankVoApi:getFumoMaterialsExchangeCost(ids)
        if cost == 0 then
            G_showTipsDialog(getlocal("crazytank_fumomaterialexnull"))
            do return end
        end
        if cost > p2num then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("crazytank_name_p2")}))
            do return end
        end

        crazytankEquipEnchantmentSmallDialog:showMaterialsExchangeConfirmDialog(ids, self, self.layerNum + 1)

    end, 1, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankEquipEnchantmentSmallDialog:showMaterialsExchangeConfirmDialog(ids, parent, layerNum)
    crazytankEquipEnchantmentSmallDialog:create():initMaterialsExchangeConfirmDialog(ids, parent, layerNum)
end

function crazytankEquipEnchantmentSmallDialog:initMaterialsExchangeConfirmDialog(ids, parent, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "materials_exchange_confirm"

    local sd_w, sd_h = 500, 365

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local titleCfg = {getlocal("crazytank_material_exconfirm") }

    self.bgLayer =G_CreateCrazytank_SmallDialog3(CCSizeMake(sd_w, sd_h), titleCfg, handler(self, self.close), self.layerNum, {addBlackBg = true})
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local expanelBg = G_addScale9Sp2(self.bgLayer, ccp(20, sd_h - 100), "crazytank_newUIBg1.png", CCRect(6, 6, 2, 2), CCSizeMake(sd_w - 40, 120), {anchorCcp = ccp(0, 1)})

    local iconw, spacew = 75, 20
    local restb = {"p3", "p4", "p5"}
    for k, v in pairs(ids) do
        if v == 0 then
            for mk, mv in pairs(restb) do
                if mv == k then
                    table.remove(restb, mk)
                    do break end
                end
            end
        end
    end

    local sx = G_getCenterSx(G_getW(expanelBg), iconw, #restb, spacew)
    for k, v in pairs(restb) do
        local item = getItemFromServer(string.format("crazytank_%s", v), ids[v])
        local icon = G_getItemIcon2(item, iconw, true, self.layerNum + 1)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(ccp(sx + (k - 1) * (iconw + spacew), G_getH(expanelBg) * 0.5))
        expanelBg:addChild(icon)
    end

    --转化按钮
    local confirmBtn, confirmMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 55), {getlocal("confirm"), G_getLS(22, 20), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

        local p2num = crazytankVoApi:getPropNum("p2")
        local cost = crazytankVoApi:getFumoMaterialsExchangeCost(ids)
        if cost > p2num then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("crazytank_name_p2")}))
            do return end
        end

        local realids = {}
        for k, v in pairs(ids) do
            if v > 0 then
                realids[k] = v
            end
        end
        crazytankVoApi:sockRequest("equip.exchange", {ids = realids}, function (...)
            G_showTipsDialog(getlocal("crazytank_material_exsuccess"))
            self:close()
            if parent and parent.close then
                parent:close()
            end
            eventDispatcher:dispatchEvent("crazytank.fumo.dialog", {action = "fumoexchange"})
        end)

    end, 0.75, -(self.layerNum - 1) * 20 - 4, 3, nil, ccp(0.5, 0.5))

    local materialSp = crazytankVoApi:getPropSimpleIcon("p2")
    materialSp:setAnchorPoint(ccp(0, 0.5))
    materialSp:setScale(45 / G_getW(materialSp))
    self.bgLayer:addChild(materialSp)

    local p2cost = crazytankVoApi:getFumoMaterialsExchangeCost(ids)

    local materialCostLb = G_addLb(self.bgLayer, ccp(0, 0), tostring(p2cost), 22, {anchorCcp = Anchor.MiddleLeft})

    local sw = G_getW(materialSp, true) + G_getW(materialCostLb)
    G_setP(materialSp, ccp(sd_w * 0.5 - sw * 0.5, G_getPy(confirmMenu) + 50))
    G_setP(materialCostLb, ccp(G_getPx(materialSp) + G_getW(materialSp, true), G_getPy(materialSp)))

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankEquipEnchantmentSmallDialog:tick()
    if self.sd_type == "equip_enchantment" then
        local fmdata = crazytankVoApi:getFumoData(self.fumoIndex)
        local fumoActivedEt = fmdata[3] or 0
        if self.isActived == true then
            if fumoActivedEt > 0 and base.serverTime < fumoActivedEt then
                if self.fumoTimeLb and tolua.cast(self.fumoTimeLb, "CCLabelTTF") then
                    self.fumoTimeLb:setString(GetTimeStrForFleetSlot(fumoActivedEt - base.serverTime))
                end
            else
                self.isActived = false
                self:refreshEquipEnchantmentView()
            end
        end
    end
end

function crazytankEquipEnchantmentSmallDialog:dispose()
    self.fumoPropLbTb = nil
    self.fumoActivateStatusLb = nil
    self.fumoActivatedNumLb = nil
    self.fumoTimeLb = nil
    self.cancelFumoBtn, self.cancelFumoMenu = nil, nil
    self.fumoCostInfoTb = nil
    self.fumoprogressTimer, self.fumoprogressLb = nil, nil
    if self.sd_type == "equip_enchantment" then
        base:removeFromNeedRefresh(self)
        if self.refreshListener then
            eventDispatcher:removeEventListener("crazytank.fumo.dialog", self.refreshListener)
            self.refreshListener = nil
        end
    end
    self.sd_type = nil
    crazytankVoApi:removeShowedDialog(self)
end

return crazytankEquipEnchantmentSmallDialog
