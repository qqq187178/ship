--疯狂小队军费直购页面
local crazytankJFPurchaseDialog = class("crazytankJFPurchaseDialog", commonDialog:new())

function crazytankJFPurchaseDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)
    -- G_ap("public/acDbsc_images", 1, true)
    -- G_ap("public/chat_image", 1)
    -- if G_isApplyVersion() then
    --     G_ap("public/crazytank/hxtextures/crazytank_newUIimgs1", 1, true)
    -- else
        G_ap("public/crazytank/crazytank_newUIimgs1", nil, true)
    -- end

    self.layerNum = layerNum
end

function crazytankJFPurchaseDialog:doUserHandler()
    self.props = {}
    self.shopRefreshTb = {}
    self.acCfg = crazytankVoApi:getActivityCfg()
    -- for k, v in pairs(self.acCfg.db) do
    --     self.props[k] = FormatItem(v.re, false, true)
    -- end
    self.moneySaveKey = "crazytank_jf"
    self.dbvo = crazytankVoApi:getActiveVo().db or {}
end

function crazytankJFPurchaseDialog:initTableView()
    -- self.panelLineBg:setVisible(false)
    -- self.panelShadeBg:setVisible(true)
    -- self.panelTopLine:setVisible(false)
    -- self.topShadeBg:setVisible(false)

    local titleBg = G_addSp3(self.bgLayer, ccp(G_SW * 0.5, G_SH), "crazytank_newCommonTitleBg.png", {anchorCcp = ccp(0.5, 1), zorder = 99})
    G_addSp3(self.bgLayer, ccp(G_SW, G_SH), "crazytank_newCommonCloseBtn.png", {anchorCcp = ccp(1, 1), zorder = 99})
    G_addLb(titleBg, ccp(G_getW(titleBg) * 0.5, G_getH(titleBg) * 0.5), getlocal("dbsc_militaryFei"), G_getLS(32, 25), {anchorCcp = Anchor.MiddleCenter})
    G_addScale9Sp2(self.bgLayer, ccp(G_SW, G_SH - 80), "crazytank_newBlack.png", CCRect(5, 5, 1, 1), CCSizeMake(G_SW, G_SH), {childNum = 0, anchorCcp = ccp(1, 1), opacity = 255})

    G_addSp3(self.bgLayer, ccp(G_SW * 0.5, 0), "acDbsc_zgbg.png", {anchorCcp = Anchor.LowerCenter, scaleX = 2, scaleY = 450 / 134})

    self:initShopList()

    self.refreshListener = function (event, data)
        self:doUserHandler()
        if self.buyTv and tolua.cast(self.buyTv, "LuaCCTableView") then
            local recordPoint = self.buyTv:getRecordPoint()
            self.buyTv:reloadData()
            self.buyTv:recoverToRecordPoint(recordPoint)
        end
    end
    eventDispatcher:addEventListener("crazytank.jf.recharge", self.refreshListener)
end

function crazytankJFPurchaseDialog:initShopList()
    local row = math.ceil(#self.acCfg.db / 2) --有一个热卖物品单独显示
    local propSize, spaceX = 30, 5
    local nameFontSize, numFontSize = G_getLS(24, 20), G_getLS(18, 16)
    local tvWidth, tvHeight, cellHeight = G_SW - 30, G_SH - 110, 330
    self.buyTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), row, function (idx, cellNum)
        return CCSizeMake(tvWidth, cellHeight)
    end, function(cell, cellSize, idx, cellNum)
        for k = 1, 2 do
            local dk = idx * 2 + k
            local db = self.acCfg.db[dk]
            if not db then
                do break end
            end

            local buyProps = self.props[dk]

            local itemBg = G_addSp3(cell, ccp(150 + (k - 1) * (300 + 10), cellHeight), "crazytank_newJFBg.png", {anchorCcp = Anchor.UpperCenter})

            G_addSp3(itemBg, ccp(G_getW(itemBg) * 0.5, G_getH(itemBg) - 175), string.format("acDbsc_typeIcon%d.png", dk), {anchorCcp = Anchor.MiddleCenter, scale = 1.2})

            if crazytankVoApi:isJFCanWeekGive(dk) then
                local mSendLb = LabelTTFWithOutline:create(getlocal("crazytank_jf_weekgive"), numFontSize, false, G_ColorWhite, G_ColorBlack)
                mSendLb:setAnchorPoint(ccp(0, 0.5))
                itemBg:addChild(mSendLb)

                local prop = buyProps[1]
                local propIcon = G_getItemIcon2(prop, propSize, true, self.layerNum, function (...)
                    return true
                end, {isNumShow = false, anchorCcp = Anchor.MiddleLeft, priority = -(self.layerNum - 1) * 20 - 2})
                itemBg:addChild(propIcon)

                local numLb = LabelTTFWithOutline:create(string.format("x%d", prop.num), numFontSize, false, G_ColorWhite, G_ColorBlack)
                numLb:setAnchorPoint(ccp(0, 0.5))
                itemBg:addChild(numLb)

                local wreal = G_getW(mSendLb) + propSize + G_getW(numLb) + 10
                G_setP(mSendLb, ccp((G_getW(itemBg) - wreal) * 0.5, 80))
                G_setP(propIcon, ccp(G_getPx(mSendLb) + G_getW(mSendLb) + 5, G_getPy(mSendLb)))
                G_setP(numLb, ccp(G_getPx(propIcon) + propSize + 5, G_getPy(mSendLb)))
            end

            local pid = db.pid
            if G_isGermony() then
                pid = db.depid
            end
            local buyBtn, buyMenu = G_createBotton(itemBg, ccp(G_getW(itemBg) * 0.5, 32 - 5), {G_getRechargeMoney(db.rmb, pid), 28, G_ColorBlack}, "acDbsc_buyBtn.png", "acDbsc_buyBtnDown.png", "acDbsc_buyBtn.png", function (...)

                G_saveMoneyPurchaseCT(self.moneySaveKey, pid)
                self.shopRefreshTb[dk].purchaseCT = G_getMoneyPurchaseCT(self.moneySaveKey, pid)
                self:checkPurchaseCooling(dk)

                G_rechargeHandler(pid, db.rmb, getlocal("dbsc_militaryFei"), self.layerNum)

            end, 1, -(self.layerNum - 1) * 20 - 2)

            local purchaseCT = G_getMoneyPurchaseCT(self.moneySaveKey, pid)
            self.shopRefreshTb[dk] = {buyBtn = buyBtn, purchaseCT = (purchaseCT > 0 and base.serverTime < purchaseCT) and purchaseCT or - 1}

            local first = self.dbvo["i"..dk] or 0 --第一次双倍
            if first == 0 then
                local doubleLb = LabelTTFWithOutline:create(getlocal("dbsc_firstrecharge_extra"), nameFontSize, false, G_ColorYellowPro2, G_ColorBlack)
                doubleLb:setAnchorPoint(ccp(0, 0.5))
                itemBg:addChild(doubleLb)

                local jfIconSp = G_addSp3(itemBg, ccp(0, 0), "commonPropIcon_crazytank_p1.png", {anchorCcp = ccp(0, 0.5), scale = 0.55})
                local jfNumLb = G_addBMLb(itemBg, ccp(0, 0), string.format("+%d", db.num), G_CrazytankPowerFontSrc, 22, {anchorCcp = ccp(0, 0.5), scale = 0.5})

                local realW = G_getW(doubleLb) + G_getW(jfIconSp, true) + G_getW(jfNumLb, true)

                G_setP(doubleLb, ccp((G_getW(itemBg) - realW) * 0.5, G_getH(itemBg) - 18))
                G_setP(jfIconSp, ccp(G_getPx(doubleLb) + G_getW(doubleLb), G_getPy(doubleLb)))
                G_setP(jfNumLb, ccp(G_getPx(jfIconSp) + G_getW(jfIconSp, true), G_getPy(jfIconSp)))
            end
            
            local jfNumBg = G_addSp3(itemBg, ccp(236, 200), "crazytank_saleBg.png", {anchorCcp = ccp(0.5, 0.5)})
            local jfNumLb = G_addBMLb(jfNumBg, ccp(40, 52), string.format("+%d", db.num), G_CrazytankPowerFontSrc, 22, {anchorCcp = ccp(0.5, 0.5), scale = 0.45})
            
        end
    end)
    self.buyTv:setPosition(15, 20)
    self.buyTv:setMaxDisToBottomOrTop(80)
    self.buyTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.bgLayer:addChild(self.buyTv)
end

function crazytankJFPurchaseDialog:tick()
    -- for k, v in pairs(self.acCfg.db) do
    --     self:checkPurchaseCooling(k)
    -- end
end

function crazytankJFPurchaseDialog:checkPurchaseCooling(dk)
    if (not self.shopRefreshTb) or (not self.shopRefreshTb[dk]) then
        do return end
    end

    local buyBtn, purchaseCT = self.shopRefreshTb[dk].buyBtn, self.shopRefreshTb[dk].purchaseCT
    if (not buyBtn) or (not tolua.cast(buyBtn, "CCMenuItemSprite")) then
        do return end
    end

    local db = self.acCfg.db[dk]
    if purchaseCT > 0 then
        local btnLb = tolua.cast(buyBtn:getChildByTag(101), "CCLabelTTF")
        if btnLb then
            if base.serverTime < purchaseCT then
                btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
                buyBtn:setEnabled(false)
            else
                self.shopRefreshTb[dk].purchaseCT = -1
                local pid = db.pid
                if G_isGermony() then
                    pid = db.depid
                end
                local costLb = G_getRechargeMoney(db.rmb, pid)
                btnLb:setString(costLb)
                buyBtn:setEnabled(true)
            end
        end
    end
end

function crazytankJFPurchaseDialog:dispose()
    -- G_rp("public/acDbsc_images", 1)
    G_rp("public/chat_image", 1)
    -- if G_isApplyVersion() then
    --     G_rp("public/crazytank/hxtextures/crazytank_newUIimgs1", 1, true)
    -- else
        G_rp("public/crazytank/crazytank_newUIimgs1", nil, true)
    -- end

    self.props = {}
    self.shopRefreshTb = {}
    if self.refreshListener then
        eventDispatcher:removeEventListener("crazytank.jf.recharge", self.refreshListener)
        self.refreshListener = nil
    end

    crazytankVoApi:removeShowedDialog(self)
end

return crazytankJFPurchaseDialog
