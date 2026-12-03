acXyggqTab1=commonDialog:new()

function acXyggqTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/acXytz/acXytzImages")
    G_ap("public/acXytz/acXytzEffImages")
    return nc
end 

function acXyggqTab1:dispose()
    G_rj("public/acXyggq/ac_xyggq_bg.jpg")
    G_rp("public/acXytz/acXytzImages")
    G_rp("public/acXytz/acXytzEffImages")
    self.dice1Sp = nil
    self.dice2Sp = nil
    self.dice1Num = nil
    self.dice2Num = nil
    self.diceY = nil
    self.isDrawing = nil
    self.chooseChangeLock = nil
    self.pendingOpenData = nil
    self.animState = nil
    self.resultContainer = nil
    self.resultArrow = nil
    self.resultLb = nil
    self.arrowBeginPos = nil
    self.openReqSeq = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acXyggqTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.qbNodeList = {}
    self.btnArr = {}
    self.isJumpAni = false  --是否跳过动画
    self.recordReward = nil
    self.cReward = {}
    self.isDrawing = false
    self.chooseChangeLock = false
    self.pendingOpenData = nil
    self.animState = nil
    self.resultContainer = nil
    self.resultArrow = nil
    self.resultLb = nil
    self.arrowBeginPos = nil
    self.openReqSeq = 0
    self.dice1Num = 0
    self.dice2Num = 0
    self.diceY = G_SH - 800 + 150
    self:initTableView()
    return self.bgLayer
end

function acXyggqTab1:initTableView()
    self.vo = acXyggqVoApi:getAcVo()
    self.chooseChangeLock = acXyggqVoApi:hasDrawOnceInRound(self.vo)
    local diceValueTb = acXyggqVoApi:getCurDiceValueTb()
    if type(diceValueTb) == "table" then
        self.dice1Num = tonumber(diceValueTb[1] or 0) or 0
        self.dice2Num = tonumber(diceValueTb[2] or 0) or 0
    end
    self.costData = {
        pic = "IconGold.png",
        num = acXyggqVoApi:getOpenGemCost(),
    }
    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acXyggq/ac_xyggq_bg.jpg", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})

    self:initTopNode()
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

     -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acXyggqVoApi:getJumpFlag()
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
        acXyggqVoApi:setJumpFlag(setValue)
    end
    local by = 161
    local oy = G_isIPad(20,45)
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5 - 12,by - oy ), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(200, 50), {anchorCcp=ccp(0.5, 0.5), opacity=0, touchNum=2, layerNum=self.layerNum, callFun=jumpTouch})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_select2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_select1.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(22, 20), {anchorCcp=ccp(0,0.5), childNum=3})

    local temp = acXyggqVoApi:getJumpFlag()
    if temp == nil or temp == "" or tonumber(temp) == 0 then
        showSp1:setVisible(true)
        showSp2:setVisible(false)
    else
        showSp1:setVisible(false)
        showSp2:setVisible(true)
    end
end

function acXyggqTab1:updateChooseChangeLockByAcData(acData)
    if type(acData) == "table" and acData.o ~= nil then
        self.chooseChangeLock = acXyggqVoApi:hasDrawOnceInRound(acData)
    end
end

function acXyggqTab1:getOpenRewardData(acData, rewardData, sData)
    if rewardData ~= nil then
        return rewardData
    end
    if type(acData) == "table" then
        if acData.reward ~= nil then
            return acData.reward
        end
        if acData.r ~= nil then
            return acData.r
        end
    end
    local sd = sData and sData.data
    if type(sd) == "table" then
        if sd.reward ~= nil then
            return sd.reward
        end
        local xyggqData = sd.xyggq
        if type(xyggqData) == "table" then
            if xyggqData.reward ~= nil then
                return xyggqData.reward
            end
            if xyggqData.r ~= nil then
                return xyggqData.r
            end
        end
    end
    return nil
end

function acXyggqTab1:applyOpenReward(rewardData)
    if rewardData then
        FormatItem2(rewardData, true, true)
    end
end

function acXyggqTab1:tick()
end

function acXyggqTab1:updateUI(effect)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self.vo = acXyggqVoApi:getAcVo()
    self:refreshTopNode()
    self:refreshBtnState()
end

function acXyggqTab1:isSkipAnim()
    local temp = acXyggqVoApi:getJumpFlag()
    return temp ~= nil and temp ~= "" and tonumber(temp) ~= 0
end

function acXyggqTab1:stopOpenReqWatchdog()
    if self.bottomNodeLayer and G_isNull(self.bottomNodeLayer) == false then
        self.bottomNodeLayer:stopActionByTag(793104)
    end
end

function acXyggqTab1:startOpenReqWatchdog(reqSeq)
    self:stopOpenReqWatchdog()
    if self.bottomNodeLayer == nil or G_isNull(self.bottomNodeLayer) == true then
        return
    end
    local seq = G_getActionSequence({
        CCDelayTime:create(10),
        CCCallFunc:create(function()
            if self and self.isDrawing == true and tonumber(self.openReqSeq or 0) == tonumber(reqSeq or 0) then
                self.isDrawing = false
                self:refreshBtnState()
            end
        end)
    })
    seq:setTag(793104)
    self.bottomNodeLayer:runAction(seq)
end

function acXyggqTab1:getHitMapDebugStr(hitMap)
    if type(hitMap) ~= "table" then
        return ""
    end
    local tb = {}
    for _, slotRef in ipairs(self.rewardSlotRefTb or {}) do
        if slotRef and hitMap[slotRef.index] == true then
            table.insert(tb, tostring(slotRef.index))
        end
    end
    return table.concat(tb, ",")
end

function acXyggqTab1:clearDiceActions()
    if self.dice1Sp and G_isNull(self.dice1Sp) == false then
        self.dice1Sp:stopAllActions()
    end
    if self.dice2Sp and G_isNull(self.dice2Sp) == false then
        self.dice2Sp:stopAllActions()
    end
    if self.topNodeLayer and G_isNull(self.topNodeLayer) == false then
        self.topNodeLayer:stopAllActions()
    end
end

function acXyggqTab1:finishPendingOpenResult()
    local pending = self.pendingOpenData
    if pending == nil or pending.done == true then
        return false
    end
    pending.done = true
    self.pendingOpenData = nil
    self.animState = nil
    self:clearDiceActions()
    self:setMaskLayer(false)

    local d1 = tonumber(pending.d1 or 0) or 0
    local d2 = tonumber(pending.d2 or 0) or 0
    if d1 > 0 and d2 > 0 then
        self:initDiceNode(d1, d2)
    end
    if self.gbSp and G_isNull(self.gbSp) == false then
        self.gbSp:setVisible(false)
    end

    self:updateChooseChangeLockByAcData(pending.acData)
    if pending.acData then
        acXyggqVoApi:updateData(pending.acData)
    end
    self:applyOpenReward(pending.rewardData)
    self:refreshTopNode()
    self:refreshBtnState()
    if pending.finishCall then
        pending.finishCall()
    end
    return true
end

function acXyggqTab1:beginOpenResultFlow(d1, d2, acData, rewardData, finishCall)
    self.pendingOpenData = {
        d1 = tonumber(d1 or 0) or 0,
        d2 = tonumber(d2 or 0) or 0,
        acData = acData,
        rewardData = rewardData,
        finishCall = finishCall,
        done = false,
    }
    if self:isSkipAnim() then
        self:finishPendingOpenResult()
        return
    end

    self.animState = "dice"
    self.isJumpAni = false
    self:setMaskLayer(true)
    self:playDiceAnim(d1, d2, function(realNum1, realNum2)
        local pending = self.pendingOpenData
        if pending == nil or pending.done == true then
            return
        end
        self.animState = nil
        self:setMaskLayer(false)
        local showD1 = tonumber(realNum1 or pending.d1 or 0) or 0
        local showD2 = tonumber(realNum2 or pending.d2 or 0) or 0
        self:playOpenResultFlow(showD1, showD2, pending.acData, pending.rewardData, function()
            local p = self.pendingOpenData
            if p and p.done ~= true then
                p.done = true
                self.pendingOpenData = nil
                if p.finishCall then
                    p.finishCall()
                end
            end
        end)
    end)
end

--点击跳过
function acXyggqTab1:clickMaskFunc()
    if self.isJumpAni then
        return
    end
    if self.animState ~= "dice" then
        return
    end
    self.isJumpAni = true
    self:finishPendingOpenResult()
end

function acXyggqTab1:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0,0))
    else
        self.isJumpAni = false
        self.maskLayer:setPosition(ccp(9999,0))
    end
end

function acXyggqTab1:refreshProNum()
    if not self.proNum or tolua.isnull(self.proNum) or not self.costData then
        return
    end
    local owned = playerVoApi:getGems()
    self.proNum:setString(owned)
end

function acXyggqTab1:buyItem(defaultBuyNum)
    G_goToDialog("gb", self.layerNum + 1, true)
end

function acXyggqTab1:refreshBtnState()
    self.vo = acXyggqVoApi:getAcVo()
    if self.btnArr then
        local isFreeRefresh = acXyggqVoApi:isFree()
        local freeStr = getlocal("ac_flzk_btn_free")

        for _, v in ipairs(self.btnArr) do
            if v.menu and G_isNull(v.menu) == false then
                v.menu:setVisible(true)
                v.menu:setPosition(ccp(v.defaultX or v.menu:getPositionX(), v.defaultY or v.menu:getPositionY()))
            end
            if v.btn and G_isNull(v.btn) == false then
                v.btn:setVisible(true)
                v.btn:setScale(v.btnScale or 1)
            end
            if v.node and G_isNull(v.node) == false then
                v.node:setVisible(true)
                v.node:setScale(v.nodeScale or 1)
                v.node:setPosition(ccp(v.nodePosX or v.node:getPositionX(), v.nodePosY or v.node:getPositionY()))
            end
            if v.costLb and v.type == "refresh" then
                local refreshCostItem = v.costItemData or self.costData
                local refreshNeed = tonumber(acXyggqVoApi:getOpenGemCost() or (refreshCostItem and refreshCostItem.num) or 0) or 0
                if v.costItemData then
                    v.costItemData.num = refreshNeed
                end
                local refreshOwn = tonumber(playerVoApi:getGems() or 0) or 0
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
                local refreshAble = isFreeRefresh or (refreshNeed <= 0) or (refreshOwn >= refreshNeed)
                if isFreeRefresh then
                    if v.titleLb then
                        v.titleLb:setString(freeStr)
                    end
                    if v.itemSp then
                        v.itemSp:setVisible(false)
                        v.itemSp:setScale(0)
                    end
                    if v.node then
                        v.node:setVisible(false)
                    end
                    v.costLb:setString("")
                else
                    if v.titleLb then
                        v.titleLb:setString(getlocal("ac_xyggq_btn_title"))
                    end
                    if v.itemSp then
                        v.itemSp:setVisible(true)
                        v.itemSp:setScale(v.itemScale or 1)
                    end
                    if v.node then
                        v.node:setVisible(true)
                    end
                    v.costLb:setString(tostring(refreshNeed) .. "/" .. FormatNumber(refreshOwn))
                    v.costLb:setColor(refreshAble and G_ColorWhite or G_ColorRed)
                    self:refreshCostNodeLayout(v.node, v.itemSp, v.costLb, v.btn)
                end
                if v.btn then
                    v.btn:setEnabled(refreshAble)
                end
            end
        end
    end
end

function acXyggqTab1:getRspAcData(sData)
    if sData == nil or sData.data == nil then
        return nil
    end
    return sData.data.xyggq
end

function acXyggqTab1:getDiceFacePic(dice1Num, dice2Num)
    local n1 = tonumber(dice1Num) or 0
    local n2 = tonumber(dice2Num) or 0
    local cur1 = tonumber(self and self.dice1Num or 0) or 0
    local cur2 = tonumber(self and self.dice2Num or 0) or 0
    if n1 == 0 and n2 == 0 then
        if cur1 >= 1 and cur1 <= 6 and cur2 >= 1 and cur2 <= 6 then
            return "ac_xytz_dice" .. cur1 .. ".png", "ac_xytz_dice" .. cur2 .. ".png", cur1, cur2
        end
        return "ac_xytz_dice2.png", "ac_xytz_dice4.png", 2, 4
    end
    if n1 < 1 or n1 > 6 then
        if cur1 >= 1 and cur1 <= 6 then
            n1 = cur1
        else
            n1 = 2
        end
    end
    if n2 < 1 or n2 > 6 then
        if cur2 >= 1 and cur2 <= 6 then
            n2 = cur2
        else
            n2 = 4
        end
    end
    return "ac_xytz_dice" .. n1 .. ".png", "ac_xytz_dice" .. n2 .. ".png", n1, n2
end

function acXyggqTab1:createDicePlayAnimate()
    local frameArr = CCArray:create()
    local frameCount = 0
    for i = 1, 6 do
        local frameName = "ac_xytz_dicePlay_" .. i .. ".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(frameName)
        if frame then
            frameArr:addObject(frame)
            frameCount = frameCount + 1
        end
    end
    if frameCount <= 0 then
        return nil
    end
    local animation = CCAnimation:createWithSpriteFrames(frameArr)
    animation:setDelayPerUnit(0.1)
    return CCAnimate:create(animation)
end

function acXyggqTab1:createDiceSprite(picName, posX)
    local diceSp = CCSprite:createWithSpriteFrameName(picName)
    diceSp:setAnchorPoint(ccp(0.5, 0.5))
    diceSp:setScale(0.8)
    diceSp:setPosition(ccp(posX, self.diceY))
    self.topNodeLayer:addChild(diceSp, 6)
    return diceSp
end

function acXyggqTab1:initDiceNode(dice1Num, dice2Num)
    if self.topNodeLayer == nil or G_isNull(self.topNodeLayer) == true then
        return
    end
    local dice1Pic, dice2Pic, realNum1, realNum2 = self:getDiceFacePic(dice1Num, dice2Num)
    self.dice1Num = realNum1
    self.dice2Num = realNum2
    if self.dice1Sp and G_isNull(self.dice1Sp) == false then
        self.dice1Sp:removeFromParentAndCleanup(true)
    end
    if self.dice2Sp and G_isNull(self.dice2Sp) == false then
        self.dice2Sp:removeFromParentAndCleanup(true)
    end
    self.dice1Sp = self:createDiceSprite(dice1Pic, G_SW * 0.5 - 120)
    self.dice2Sp = self:createDiceSprite(dice2Pic, G_SW * 0.5 + 120)
end

function acXyggqTab1:playDiceAnim(dice1Num, dice2Num, finishCall)
    if self.topNodeLayer == nil or G_isNull(self.topNodeLayer) == true then
        if finishCall then
            finishCall()
        end
        return
    end
    local dice1Pic, dice2Pic, realNum1, realNum2 = self:getDiceFacePic(dice1Num, dice2Num)
    self.dice1Num = realNum1
    self.dice2Num = realNum2
    if self.dice1Sp == nil or G_isNull(self.dice1Sp) == true or self.dice2Sp == nil or G_isNull(self.dice2Sp) == true then
        self:initDiceNode(realNum1, realNum2)
    end
    if self.dice1Sp and G_isNull(self.dice1Sp) == false then
        self.dice1Sp:stopAllActions()
    end
    if self.dice2Sp and G_isNull(self.dice2Sp) == false then
        self.dice2Sp:stopAllActions()
    end

    local function onPlayEnd()
        if finishCall then
            finishCall(realNum1, realNum2)
        end
    end

    local function dice2EndFunction()
        if self.dice2Sp and G_isNull(self.dice2Sp) == false then
            self.dice2Sp:removeFromParentAndCleanup(true)
        end
        self.dice2Sp = self:createDiceSprite(dice2Pic, G_SW * 0.5 + 120)
        onPlayEnd()
    end

    local function dice2Play()
        local animate2 = self:createDicePlayAnimate()
        if animate2 == nil then
            dice2EndFunction()
            return
        end
        local actionArr2 = CCArray:create()
        actionArr2:addObject(animate2)
        actionArr2:addObject(CCCallFunc:create(dice2EndFunction))
        self.dice2Sp:runAction(CCSequence:create(actionArr2))
    end

    local function dice1EndFunction()
        if self.dice1Sp and G_isNull(self.dice1Sp) == false then
            self.dice1Sp:removeFromParentAndCleanup(true)
        end
        self.dice1Sp = self:createDiceSprite(dice1Pic, G_SW * 0.5 - 120)
        dice2Play()
    end

    local animate1 = self:createDicePlayAnimate()
    if animate1 == nil then
        dice1EndFunction()
        return
    end
    local actionArr1 = CCArray:create()
    actionArr1:addObject(animate1)
    actionArr1:addObject(CCCallFunc:create(dice1EndFunction))
    self.dice1Sp:runAction(CCSequence:create(actionArr1))
end

function acXyggqTab1:getDiceValueTbFromAcData(acData, sData)
    local function parseDiceFromTb(tb)
        if type(tb) ~= "table" then
            return nil
        end
        local d1 = tonumber(tb[1] or tb["1"] or tb.d1 or 0) or 0
        local d2 = tonumber(tb[2] or tb["2"] or tb.d2 or 0) or 0
        if d1 >= 1 and d1 <= 6 and d2 >= 1 and d2 <= 6 then
            return {d1, d2}
        end
        return nil
    end

    if type(acData) == "table" then
        local diceTb = parseDiceFromTb(acData.dice) or parseDiceFromTb(acData.d)
        if diceTb then
            return diceTb
        end
    end

    local sd = sData and sData.data
    if type(sd) == "table" then
        local diceTb = parseDiceFromTb(sd.dice) or parseDiceFromTb(sd.d)
        if diceTb then
            return diceTb
        end
        local xyggqData = sd.xyggq
        if type(xyggqData) == "table" then
            diceTb = parseDiceFromTb(xyggqData.dice) or parseDiceFromTb(xyggqData.d)
            if diceTb then
                return diceTb
            end
        end
    end

    local vo = self.vo or acXyggqVoApi:getAcVo() or {}
    local voDice = parseDiceFromTb(vo.dice) or parseDiceFromTb(vo.d)
    if voDice then
        return voDice
    end
    return {0, 0}
end

function acXyggqTab1:refreshCostNodeLayout(node, iconSp, costLb, btn, preLb, preLine)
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
        costLb:setPosition(ccp(costW * 0.5, centerY - 4))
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
    costLb:setPosition(ccp(x, centerY - 5))
    node:setPositionX(G_getW(btn) * 0.5 - 10)
end

function acXyggqTab1:getBoxTouchIndex(tag)
    local idx = tonumber(tag)
    if idx == nil and tag ~= nil then
        local ok, ret = pcall(function()
            return tag:getTag()
        end)
        if ok then
            idx = tonumber(ret)
        end
    end
    return idx or 0
end

function acXyggqTab1:getBoxLevel(boxData)
    local lv = tonumber(boxData)
    if lv == nil then
        lv = 3
    end
    if lv < 1 then
        lv = 1
    elseif lv > 3 then
        lv = 3
    end
    return lv
end

function acXyggqTab1:isBoxUnopened(boxData)
    if boxData == nil then
        return true
    end
    if type(boxData) == "number" then
        return true
    end
    if type(boxData) == "string" and tonumber(boxData) ~= nil then
        return true
    end
    return false
end

function acXyggqTab1:getBoxRewardItem(boxData)
    if type(boxData) ~= "table" then
        return nil
    end
    if boxData.type and boxData.key then
        return boxData
    end
    local itemTb = FormatItem(boxData, nil, true) or {}
    return itemTb[1]
end

function acXyggqTab1:parseRewardToItem(rewardData)
    if rewardData == nil then
        return nil
    end
    if type(rewardData) == "table" and rewardData.type and rewardData.key then
        return rewardData
    end
    local itemTb = FormatItem(rewardData, nil, true) or {}
    if itemTb[1] then
        return itemTb[1]
    end
    if type(rewardData) == "table" then
        for _, oneData in pairs(rewardData) do
            if type(oneData) == "table" then
                local subItemTb = FormatItem(oneData, nil, true) or {}
                if subItemTb[1] then
                    return subItemTb[1]
                end
            end
        end
    end
    return nil
end

function acXyggqTab1:getSingleOpenRewardData(boxIndex, newAcData, rawRewardData)
    if newAcData and newAcData.b and type(newAcData.b[boxIndex]) == "table" then
        return newAcData.b[boxIndex]
    end
    local rewardItem = self:parseRewardToItem(newAcData and newAcData.reward)
    if rewardItem then
        return rewardItem
    end
    rewardItem = self:parseRewardToItem(rawRewardData)
    if rewardItem then
        return rewardItem
    end
    return nil
end

function acXyggqTab1:clearBoxRewardIcon(boxInfo)
    if boxInfo and boxInfo.rewardIcon and G_isNull(boxInfo.rewardIcon) == false then
        boxInfo.rewardIcon:removeFromParentAndCleanup(true)
    end
    boxInfo.rewardIcon = nil
end

function acXyggqTab1:getBoxVisualRoots(boxInfo)
    if boxInfo == nil then
        return {}
    end
    -- 底座不参与透明度变化
    return {boxInfo.boxSp, boxInfo.effSp, boxInfo.rewardIcon, boxInfo.openEff, boxInfo.glowEff}
end

function acXyggqTab1:forEachNodeDeep(node, handler)
    if node == nil or G_isNull(node) == true or handler == nil then
        return
    end
    handler(node)
    if node.getChildren == nil then
        return
    end
    local children = node:getChildren()
    if children == nil then
        return
    end
    local count = children:count()
    for i = 0, count - 1 do
        local child = children:objectAtIndex(i)
        if child and G_isNull(child) == false then
            self:forEachNodeDeep(child, handler)
        end
    end
end

function acXyggqTab1:setBoxVisualOpacity(boxInfo, opacity)
    if boxInfo == nil then
        return
    end
    local targets = self:getBoxVisualRoots(boxInfo)
    for _, root in pairs(targets) do
        self:forEachNodeDeep(root, function(sp)
            if sp and G_isNull(sp) == false and sp.setOpacity then
                sp:setOpacity(opacity)
            end
        end)
    end
end

function acXyggqTab1:runBoxFade(boxInfo, duration, opacity)
    if boxInfo == nil then
        return
    end
    local targets = self:getBoxVisualRoots(boxInfo)
    for _, root in pairs(targets) do
        self:forEachNodeDeep(root, function(sp)
            if sp and G_isNull(sp) == false and sp.setOpacity and (sp.isVisible == nil or sp:isVisible()) then
                sp:runAction(CCFadeTo:create(duration, opacity))
            end
        end)
    end
end

function acXyggqTab1:runBoxMoveAnim(boxInfo)
    if boxInfo == nil then
        return
    end
    local targets = {boxInfo.boxSp, boxInfo.effSp, boxInfo.rewardIcon, boxInfo.openEff, boxInfo.glowEff}
    for _, sp in pairs(targets) do
        if sp and G_isNull(sp) == false and (sp.isVisible == nil or sp:isVisible()) then
            sp:stopAllActions()
            local posX = sp:getPositionX()
            local posY = sp:getPositionY()
            sp:setPosition(ccp(posX, posY - 10))
            local acArr = CCArray:create()
            acArr:addObject(CCMoveBy:create(0.4, ccp(0, 25)))
            acArr:addObject(CCMoveTo:create(0.2, ccp(posX, posY)))
            sp:runAction(CCSequence:create(acArr))
        end
    end
end

function acXyggqTab1:getBoxNodeOffset(boxInfo)
    if boxInfo == nil or boxInfo.node == nil or G_isNull(boxInfo.node) == true then
        return 0, 0
    end
    local mw = boxInfo.mw or (G_getW(boxInfo.node) * 0.5)
    local mh = boxInfo.mh or (G_getH(boxInfo.node) * 0.5)
    return mw, mh
end

function acXyggqTab1:getCreatorFixPos(boxInfo, x, y)
    local mw, mh = self:getBoxNodeOffset(boxInfo)
    return ccp((x or 0) + mw, (y or 0) + mh)
end

function acXyggqTab1:createBoxRewardIcon(boxInfo, boxData, withAnim)
    if boxInfo == nil or boxInfo.node == nil or G_isNull(boxInfo.node) == true then
        return
    end
    local rewardItem = self:getBoxRewardItem(boxData)
    if rewardItem == nil then
        return
    end
    self:clearBoxRewardIcon(boxInfo)
    -- 奖励点位按初始化资源一致的坐标修正方式换算（等价于300*300父节点中的x=150,y=240）
    local rewardRawX, rewardRawY = 0, 90
    local pos = self:getCreatorFixPos(boxInfo, rewardRawX, rewardRawY)
    local rewardIcon = G_addItem(boxInfo.node, self.layerNum + 1, pos, 80, rewardItem, {isNoBg = false, isShowNum = true, callFun = nil, anchorCcp = ccp(0.5, 0.5), childNum = 6})
    boxInfo.rewardIcon = rewardIcon
    if withAnim and rewardIcon and G_isNull(rewardIcon) == false then
        local targetScale = rewardIcon:getScale()
        rewardIcon:setScale(0)
        rewardIcon:runAction(CCScaleTo:create(0.3, targetScale))
    end
end

function acXyggqTab1:refreshSingleBox(boxInfo, boxData)
    if boxInfo == nil or boxInfo.node == nil or G_isNull(boxInfo.node) == true then
        return
    end
    if boxInfo.openEff and G_isNull(boxInfo.openEff) == false then
        boxInfo.openEff:removeFromParentAndCleanup(true)
    end
    boxInfo.openEff = nil
    if boxInfo.glowEff and G_isNull(boxInfo.glowEff) == false then
        boxInfo.glowEff:removeFromParentAndCleanup(true)
    end
    boxInfo.glowEff = nil

    local isUnopened = self:isBoxUnopened(boxData)
    if isUnopened then
        local boxLv = self:getBoxLevel(boxData)
        if boxInfo.boxSp and G_isNull(boxInfo.boxSp) == false then
            G_changeSprite(boxInfo.boxSp, "ac_ccmz_box" .. boxLv .. ".png")
            boxInfo.boxSp:setVisible(true)
        end
        if boxInfo.effSp and G_isNull(boxInfo.effSp) == false then
            G_changeSprite(boxInfo.effSp, "ac_ccmz_box" .. boxLv .. "_eff1.png")
            boxInfo.effSp:setVisible(true)
        end
        if boxInfo.clickSp and G_isNull(boxInfo.clickSp) == false then
            boxInfo.clickSp:setVisible(true)
        end
        self:clearBoxRewardIcon(boxInfo)
    else
        if boxInfo.boxSp and G_isNull(boxInfo.boxSp) == false then
            boxInfo.boxSp:setVisible(true)
            boxInfo.boxSp:setOpacity(255)
        end
        if boxInfo.effSp and G_isNull(boxInfo.effSp) == false then
            boxInfo.effSp:setVisible(false)
        end
        if boxInfo.clickSp and G_isNull(boxInfo.clickSp) == false then
            boxInfo.clickSp:setVisible(false)
        end
        self:createBoxRewardIcon(boxInfo, boxData, false)
    end
    self:setBoxVisualOpacity(boxInfo, 255)
end

function acXyggqTab1:refreshBoxList()
    local vo = acXyggqVoApi:getAcVo() or {}
    local boxList = vo.b or {}
    if self.qbNodeList == nil then
        return
    end
    for i = 1, 9 do
        local boxInfo = self.qbNodeList[i]
        if boxInfo and boxInfo.node and G_isNull(boxInfo.node) == false then
            boxInfo.node:stopAllActions()
            if boxInfo.defaultPos then
                boxInfo.node:setPosition(boxInfo.defaultPos)
            end
            self:refreshSingleBox(boxInfo, boxList[i])
        end
    end
end

function acXyggqTab1:getAcNumList()
    local cfgNum = acXyggqVoApi:getAcCfg("acNum") or {}
    local numList = {}
    for i, v in ipairs(cfgNum) do
        numList[i] = tonumber(v) or v
    end
    if #numList <= 0 then
        for i = 1, 12 do
            numList[i] = i
        end
    end
    return numList
end

function acXyggqTab1:isChoosePoolItem(poolItem)
    if poolItem == nil then
        return false
    end
    return poolItem.type == "xyggq" and poolItem.key == "p1"
end

function acXyggqTab1:canChangeChooseReward()
    if self.chooseChangeLock == true then
        return false
    end
    local vo = self.vo or acXyggqVoApi:getAcVo() or {}
    return acXyggqVoApi:hasDrawOnceInRound(vo) ~= true
end

function acXyggqTab1:openChooseRewardDialog()
    if self:canChangeChooseReward() ~= true then
        return
    end
    if G_checkClickEnable() == false then
        do return end
    else
        base.setWaitTime = G_getCurDeviceMillTime()
    end
    PlayEffect(audioCfg.mouseClick)
    acXyggqVoApi:showSelectRwdSD(self.layerNum + 1, self, 1)
end

function acXyggqTab1:setTopRewardSlotData(slotRef, itemData, isChoose)
    if slotRef == nil or slotRef.root == nil or G_isNull(slotRef.root) == true then
        return
    end
    if slotRef.itemSp and G_isNull(slotRef.itemSp) == false then
        slotRef.itemSp:removeFromParentAndCleanup(true)
    end
    slotRef.itemSp = nil
    slotRef.itemData = itemData
    local canChange = (isChoose == true) and self:canChangeChooseReward()
    local showPlus = isChoose == true and canChange and itemData == nil
    if slotRef.plusSp and G_isNull(slotRef.plusSp) == false then
        slotRef.plusSp:setVisible(showPlus)
    end
    if slotRef.touchSp and G_isNull(slotRef.touchSp) == false then
        slotRef.touchSp:setVisible(isChoose == true and canChange and itemData == nil)
    end
    if slotRef.changeSp and G_isNull(slotRef.changeSp) == false then
        slotRef.changeSp:setVisible(isChoose == true and canChange and itemData ~= nil)
    end
    local centerX = slotRef.centerX or (slotRef.w and slotRef.w * 0.5) or 0
    local centerY = slotRef.centerY or 0
    if itemData then
        slotRef.itemSp = G_addItem(slotRef.root, self.layerNum + 1, ccp(centerX, centerY), 80, itemData, {isNoBg = true, isShowNum = true, callFun = nil, anchorCcp = ccp(0.5,0.5), childNum = 3, touchNum = 0})
    end
end

function acXyggqTab1:getTopHitRewardIdxMap(vo)
    local hitMap = {}
    vo = vo or self.vo or acXyggqVoApi:getAcVo() or {}
    if type(vo.p) ~= "table" then
        return hitMap
    end
    for k, v in pairs(vo.p) do
        local idx = tonumber(k)
        if idx and idx > 0 and type(v) == "number" then
            hitMap[idx] = true
        end
    end
    return hitMap
end

function acXyggqTab1:setTopRewardCheckStateByMap(hitMap)
    for _, slotRef in ipairs(self.rewardSlotRefTb or {}) do
        local isHit = (type(hitMap) == "table" and hitMap[slotRef.index] == true)
        if slotRef and slotRef.maskSp and G_isNull(slotRef.maskSp) == false then
            slotRef.maskSp:setVisible(isHit)
        end
        if slotRef and slotRef.checkSp and G_isNull(slotRef.checkSp) == false then
            slotRef.checkSp:setVisible(isHit)
        end
    end
end

function acXyggqTab1:getTopHitCountByMap(hitMap)
    if type(hitMap) ~= "table" then
        return 0
    end
    local count = 0
    for _, slotRef in ipairs(self.rewardSlotRefTb or {}) do
        if hitMap[slotRef.index] == true then
            count = count + 1
        end
    end
    return count
end

function acXyggqTab1:mergeTopHitMap(baseMap, appendMap)
    local hitMap = {}
    if type(baseMap) == "table" then
        for k, v in pairs(baseMap) do
            if v == true then
                hitMap[k] = true
            end
        end
    end
    if type(appendMap) == "table" then
        for k, v in pairs(appendMap) do
            if v == true then
                hitMap[k] = true
            end
        end
    end
    return hitMap
end

function acXyggqTab1:isSameTopRewardItem(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    local typeA = tostring(a.type or "")
    local typeB = tostring(b.type or "")
    if typeA == "" or typeB == "" or typeA ~= typeB then
        return false
    end
    local keyA = tostring(a.key or a.eType or "")
    local keyB = tostring(b.key or b.eType or "")
    if keyA == "" or keyB == "" or keyA ~= keyB then
        return false
    end
    local idA = tonumber(a.id or 0) or 0
    local idB = tonumber(b.id or 0) or 0
    if idA > 0 or idB > 0 then
        return idA == idB
    end
    return true
end

function acXyggqTab1:guessNewHitRewardIdx(oldHitMap, rewardData)
    if rewardData == nil then
        return nil
    end
    local rewardItemList = FormatItem(rewardData, nil, true) or {}
    if SizeOfTable(rewardItemList) <= 0 then
        local rewardItem = self:parseRewardToItem(rewardData)
        if rewardItem then
            rewardItemList = {rewardItem}
        end
    end
    if SizeOfTable(rewardItemList) <= 0 then
        return nil
    end
    for _, slotRef in ipairs(self.rewardSlotRefTb or {}) do
        if slotRef and oldHitMap[slotRef.index] ~= true then
            for _, rewardItem in ipairs(rewardItemList) do
                if self:isSameTopRewardItem(slotRef.itemData, rewardItem) == true then
                    return slotRef.index
                end
            end
        end
    end
    return nil
end

function acXyggqTab1:getSingleMissingTopRewardIdx(hitMap)
    local missIdx = nil
    local missNum = 0
    for _, slotRef in ipairs(self.rewardSlotRefTb or {}) do
        if slotRef and hitMap[slotRef.index] ~= true then
            missNum = missNum + 1
            missIdx = slotRef.index
        end
    end
    if missNum == 1 then
        return missIdx
    end
    return nil
end

function acXyggqTab1:isRoundResetAfterOpen(oldVo, acData)
    if type(acData) ~= "table" then
        return false
    end
    if acData.p ~= nil then
        local oldCount = self:getTopHitCountByMap(self:getTopHitRewardIdxMap(oldVo))
        local newCount = self:getTopHitCountByMap(self:getTopHitRewardIdxMap(acData))
        if newCount < oldCount then
            return true
        end
    end
    return false
end

function acXyggqTab1:refreshTopRewardCheckState(vo)
    local hitMap = self:getTopHitRewardIdxMap(vo)
    self:setTopRewardCheckStateByMap(hitMap)
end

function acXyggqTab1:getLightValueMap(vo)
    local lightMap = {}
    if vo and type(vo.b) == "table" then
        for _, value in pairs(vo.b) do
            local num = tonumber(value)
            if num then
                lightMap[num] = true
            end
        end
    end
    return lightMap
end

function acXyggqTab1:getDiceTotal(diceData)
    local d1, d2 = 0, 0
    if type(diceData) == "table" then
        d1 = tonumber(diceData[1] or 0) or 0
        d2 = tonumber(diceData[2] or 0) or 0
    end
    if d1 <= 0 or d2 <= 0 then
        return nil, d1, d2
    end
    return d1 + d2, d1, d2
end

function acXyggqTab1:setTopLightState(idx, state)
    local lightRef = self.lightRefTb and self.lightRefTb[idx]
    if lightRef == nil or lightRef.bgSp == nil or G_isNull(lightRef.bgSp) == true then
        return
    end
    local cellState = tonumber(state) or 1
    if cellState < 1 then
        cellState = 1
    elseif cellState > 3 then
        cellState = 3
    end
    if lightRef.state ~= cellState then
        G_changeSprite(lightRef.bgSp, "ac_xyggq_linght" .. cellState .. ".png")
        lightRef.state = cellState
    end
    if lightRef.numLb and G_isNull(lightRef.numLb) == false then
        if cellState == 3 then
            lightRef.numLb:setColor(ccc3(255, 236, 147))
        elseif cellState == 2 then
            lightRef.numLb:setColor(ccc3(239, 252, 255))
        else
            lightRef.numLb:setColor(ccc3(147, 159, 199))
        end
    end
end

function acXyggqTab1:refreshTopRewardNode()
    local chooseList = FormatItem(acXyggqVoApi:getAcCfg("chooseProp"), nil, true) or {}
    local poolList = FormatItem(acXyggqVoApi:getAcCfg("pool"), nil, true) or {}
    self.chooseRewardList = chooseList
    self.poolRewardList = poolList

    if self.rewardSlotRefTb == nil or #self.rewardSlotRefTb ~= #poolList then
        self:initTopNode()
        return
    end

    local vo = self.vo or acXyggqVoApi:getAcVo()
    local chooseIdx = tonumber(vo and vo.r or 0) or 0
    self.selectedChooseIdx = chooseIdx

    self.chooseRef = nil
    self.fixRewardRefTb = {}
    for i, slotRef in ipairs(self.rewardSlotRefTb) do
        local poolItem = poolList[i]
        local isChoose = self:isChoosePoolItem(poolItem)
        slotRef.isChoose = isChoose
        slotRef.poolItem = poolItem
        if isChoose then
            self.chooseRef = slotRef
            self:setTopRewardSlotData(slotRef, chooseList[chooseIdx], true)
        else
            table.insert(self.fixRewardRefTb, slotRef)
            self:setTopRewardSlotData(slotRef, poolItem, false)
        end
    end
    self:refreshTopRewardCheckState(vo)
end

function acXyggqTab1:refreshTopLightNode()
    local vo = self.vo or acXyggqVoApi:getAcVo()
    local lightMap = self:getLightValueMap(vo)
    local curNum = self:getDiceTotal(vo and vo.dice)
    local curRef = nil
    for i, lightRef in ipairs(self.lightRefTb or {}) do
        local state = 1
        local lightValue = tonumber(lightRef and lightRef.value)
        if lightValue and lightMap[lightValue] then
            state = 2
        end
        if lightValue and curNum and lightValue == curNum then
            state = 3
            curRef = lightRef
        end
        self:setTopLightState(i, state)
    end
    self.curLightRef = curRef
    if self.gbSp and G_isNull(self.gbSp) == false then
        if curRef and curRef.bgSp and G_isNull(curRef.bgSp) == false then
            self.gbSp:setVisible(true)
            self.gbSp:setPosition(ccp(G_getPx(curRef.bgSp) + G_getW(curRef.bgSp) * 0.5, G_getPy(curRef.bgSp)))
        else
            self.gbSp:setVisible(false)
        end
    end
    if self.resultArrow and G_isNull(self.resultArrow) == false then
        self.resultArrow:stopAllActions()
        self.resultArrow:setVisible(false)
    end
end

function acXyggqTab1:initTopResultNode()
    if self.resultArrow and G_isNull(self.resultArrow) == false then
        self.resultArrow:removeFromParentAndCleanup(true)
    end
    if self.topbg == nil or G_isNull(self.topbg) == true then
        return
    end

    local beginRef = self.lightRefTb and self.lightRefTb[1]
    local arrowBeginX = 0
    local arrowBeginY = 0
    if beginRef and beginRef.bgSp and G_isNull(beginRef.bgSp) == false then
        arrowBeginX = G_getPx(beginRef.bgSp) + G_getW(beginRef.bgSp) * 0.5
        arrowBeginY = G_getPy(beginRef.bgSp)
    end
    self.arrowBeginPos = ccp(arrowBeginX, arrowBeginY)
    self.resultContainer = self.topbg

    local arrowSp = G_addSp(self.topbg, self.arrowBeginPos, "ac_xyggq_gb.png", {anchorCcp=ccp(0.5, 0.5), childNum=6})
    arrowSp:setVisible(false)
    self.resultArrow = arrowSp
    self.resultLb = nil
end

function acXyggqTab1:getResultArrowPosByLightRef(lightRef)
    if lightRef and lightRef.bgSp and G_isNull(lightRef.bgSp) == false then
        local y = 0
        if self.arrowBeginPos then
            y = self.arrowBeginPos.y
        end
        return ccp(G_getPx(lightRef.bgSp) + G_getW(lightRef.bgSp) * 0.5, y)
    end
    return self.arrowBeginPos or ccp(0, 0)
end

function acXyggqTab1:playResultArrowFire(beginPos, endPos, fireScaleValue)
    local parent = self.topbg
    if parent == nil or G_isNull(parent) == true then
        return
    end
    local fireSp = CCSprite:createWithSpriteFrameName("ac_xytz_arrow_move_1.png")
    if fireSp == nil then
        return
    end
    --火花偏移
    fireSp:setPosition(ccp(beginPos.x + 10, beginPos.y))
    local scaleValue = tonumber(fireScaleValue) or 1
    if scaleValue <= 0 then
        scaleValue = 1
    end
    fireSp:setScaleX(scaleValue / 3)
    parent:addChild(fireSp, 5)

    local frameArr = CCArray:create()
    local frameCount = 0
    for i = 1, 16 do
        local frameName = "ac_xytz_arrow_move_" .. i .. ".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(frameName)
        if frame then
            frameArr:addObject(frame)
            frameCount = frameCount + 1
        end
    end
    if frameCount <= 0 then
        fireSp:removeFromParentAndCleanup(true)
        return
    end
    local animation = CCAnimation:createWithSpriteFrames(frameArr)
    animation:setDelayPerUnit(0.03)
    local function fireEndFunc()
        if fireSp and G_isNull(fireSp) == false then
            fireSp:stopAllActions()
            fireSp:removeFromParentAndCleanup(true)
        end
    end
    local seq = G_getActionSequence({CCAnimate:create(animation), CCCallFunc:create(fireEndFunc)})
    fireSp:runAction(seq)
end

function acXyggqTab1:playResultArrowMove(lightRef, total, moveEndCall)
    if self.resultArrow == nil or G_isNull(self.resultArrow) == true then
        if moveEndCall then
            moveEndCall()
        end
        return
    end
    local beginPos = self.arrowBeginPos or ccp(0, 0)
    local endPos = self:getResultArrowPosByLightRef(lightRef)
    self.resultArrow:stopAllActions()
    self.resultArrow:setVisible(true)
    self.resultArrow:setPosition(beginPos)
    local fireScaleValue = tonumber(lightRef and lightRef.index or 1) or 1
    self:playResultArrowFire(beginPos, endPos, fireScaleValue)

    local function moveEndFunc()
        if self.resultArrow and G_isNull(self.resultArrow) == false then
            self.resultArrow:setPosition(endPos)
        end
        if moveEndCall then
            moveEndCall()
        end
    end
    local seq = G_getActionSequence({CCMoveTo:create(0.5, endPos), CCCallFunc:create(moveEndFunc)})
    self.resultArrow:runAction(seq)
end

function acXyggqTab1:refreshTopNode()
    if self.topNodeLayer == nil or G_isNull(self.topNodeLayer) == true then
        return
    end
    self.vo = acXyggqVoApi:getAcVo()
    self.chooseChangeLock = acXyggqVoApi:hasDrawOnceInRound(self.vo)
    self:refreshTopRewardNode()
    self:refreshTopLightNode()
end

function acXyggqTab1:getRoundSwitchEffPos()
    local x = G_SW * 320 / 640
    local y = G_SH - (G_SH * 292 / 1136)
    if self.topNodeLayer and G_isNull(self.topNodeLayer) == false then
        return self.topNodeLayer:convertToNodeSpace(ccp(x, y))
    end
    return ccp(x, y)
end

function acXyggqTab1:playRoundSwitchEffect(finishCall)
    if self:isSkipAnim() == true then
        if finishCall then
            finishCall()
        end
        return
    end
    local parent = self.topNodeLayer
    if parent == nil or G_isNull(parent) == true then
        if finishCall then
            finishCall()
        end
        return
    end

    local function playEffect()
        if parent == nil or G_isNull(parent) == true then
            if finishCall then
                finishCall()
            end
            return
        end
        local effPos = self:getRoundSwitchEffPos()
        G_addOneEff(parent, effPos, 10, "ac_xyggq_eff", {delay = 0.1, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 12, isOne = true})

        local maxDelay = 0
        for i, slotRef in ipairs(self.rewardSlotRefTb or {}) do
            local oneDelay = (i - 1) * 0.1
            if oneDelay > maxDelay then
                maxDelay = oneDelay
            end
            local oneRef = slotRef
            if oneRef and oneRef.root and G_isNull(oneRef.root) == false then
                local function clearOne()
                    if oneRef.maskSp and G_isNull(oneRef.maskSp) == false then
                        oneRef.maskSp:setVisible(false)
                    end
                    if oneRef.checkSp and G_isNull(oneRef.checkSp) == false then
                        oneRef.checkSp:setVisible(false)
                    end
                end
                oneRef.root:runAction(G_getActionSequence({CCDelayTime:create(oneDelay), CCCallFunc:create(clearOne)}))
            end
        end

        local effTime = 10 * 0.1
        local waitTime = math.max(maxDelay, effTime) + 0.05
        parent:runAction(G_getActionSequence({CCDelayTime:create(waitTime), CCCallFunc:create(function()
            if finishCall then
                finishCall()
            end
        end)}))
    end

    parent:runAction(G_getActionSequence({CCDelayTime:create(0.3), CCCallFunc:create(playEffect)}))
end

function acXyggqTab1:playOpenResultFlow(dice1Num, dice2Num, acData, rewardData, finishCall)
    local vo = self.vo or acXyggqVoApi:getAcVo() or {}
    local lightMap = self:getLightValueMap(vo)
    local oldHitMap = self:getTopHitRewardIdxMap(vo)
    local total = (tonumber(dice1Num) or 0) + (tonumber(dice2Num) or 0)
    local hitRef = nil
    local hitIdx = nil
    for i, lightRef in ipairs(self.lightRefTb or {}) do
        local state = 1
        local lightValue = tonumber(lightRef and lightRef.value)
        if lightValue and lightMap[lightValue] then
            state = 2
        end
        if total > 0 and lightValue and lightValue == total then
            hitRef = lightRef
            hitIdx = i
        end
        self:setTopLightState(i, state)
    end

    local acHitMap = self:getTopHitRewardIdxMap(acData)
    local mergedHitMap = self:mergeTopHitMap(oldHitMap, acHitMap)
    local guessedIdx = self:guessNewHitRewardIdx(oldHitMap, rewardData)
    if guessedIdx and oldHitMap[guessedIdx] ~= true then
        mergedHitMap[guessedIdx] = true
    end
    local slotTotal = #(self.rewardSlotRefTb or {})
    local oldHitCount = self:getTopHitCountByMap(oldHitMap)
    local mergedHitCount = self:getTopHitCountByMap(mergedHitMap)
    local isRoundReset = self:isRoundResetAfterOpen(vo, acData)
    local missIdx = self:getSingleMissingTopRewardIdx(oldHitMap)
    local isRoundComplete = false
    if slotTotal > 0 and mergedHitCount >= slotTotal then
        isRoundComplete = true
    elseif slotTotal > 0 and oldHitCount == slotTotal - 1 and isRoundReset == true then
        -- 服务端最后一抽可能直接切轮并重置p，优先按奖励匹配唯一缺口；匹配不到时按重置兜底
        if missIdx then
            if guessedIdx and tonumber(missIdx) == tonumber(guessedIdx) then
                mergedHitMap[missIdx] = true
                isRoundComplete = true
            elseif guessedIdx == nil then
                mergedHitMap[missIdx] = true
                isRoundComplete = true
            end
        end
    end
   

    if self.gbSp and G_isNull(self.gbSp) == false then
        self.gbSp:setVisible(false)
    end
    if self.resultArrow and G_isNull(self.resultArrow) == false then
        self.resultArrow:stopAllActions()
        self.resultArrow:setVisible(false)
    end

    local function showHitResult()
        if hitIdx then
            self:setTopLightState(hitIdx, 3)
        end
        self:setTopRewardCheckStateByMap(mergedHitMap)
        if self.gbSp and G_isNull(self.gbSp) == false then
            if hitRef and hitRef.bgSp and G_isNull(hitRef.bgSp) == false then
                self.gbSp:setVisible(true)
                self.gbSp:setPosition(ccp(G_getPx(hitRef.bgSp) + G_getW(hitRef.bgSp) * 0.5, G_getPy(hitRef.bgSp)))
            else
                self.gbSp:setVisible(false)
            end
        end
    end

    local function finishRound()
        if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == false then
            if finishCall then
                finishCall()
            end
            return
        end
        if self.gbSp and G_isNull(self.gbSp) == false then
            self.gbSp:setVisible(false)
        end
        if self.resultArrow and G_isNull(self.resultArrow) == false then
            self.resultArrow:stopAllActions()
            self.resultArrow:setVisible(false)
        end
        self:updateChooseChangeLockByAcData(acData)
        if acData then
            acXyggqVoApi:updateData(acData)
        end
        self:applyOpenReward(rewardData)
        self:refreshTopNode()
        self:refreshBtnState()
        if finishCall then
            finishCall()
        end
    end

    local function delayFinishRound()
        if isRoundComplete == true then
            if self:isSkipAnim() == true then
                finishRound()
            else
                self:playRoundSwitchEffect(finishRound)
            end
            return
        end
        if self.topNodeLayer and G_isNull(self.topNodeLayer) == false then
            local seqArr = CCArray:create()
            seqArr:addObject(CCDelayTime:create(1))
            seqArr:addObject(CCCallFunc:create(finishRound))
            self.topNodeLayer:runAction(CCSequence:create(seqArr))
        else
            finishRound()
        end
    end

    local function arrowMoveEnd()
        showHitResult()
        delayFinishRound()
    end

    if hitRef and total > 0 then
        self:playResultArrowMove(hitRef, total, arrowMoveEnd)
    else
        arrowMoveEnd()
    end
end

function acXyggqTab1:initTopNode()
    if self.topNodeLayer and  G_isNull(self.topNodeLayer) == false then
        self.topNodeLayer:removeFromParentAndCleanup(true)
        self.topNodeLayer = nil
    end
    self.topNodeLayer = CCLayer:create()
    self.topNodeLayer:setAnchorPoint(ccp(0,0))
    self.topNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.topNodeLayer)

    local topbg = G_addSp(self.topNodeLayer,  ccp(0, G_SH - 469),"ac_xyggq_floor.png", {anchorCcp=ccp(0, 0)})
    local mw,mh = G_getW(topbg), G_getH(topbg)
    self.topbg = topbg
    self.chooseRef = nil
    self.fixRewardRefTb = {}
    self.rewardSlotRefTb = {}
    self.lightRefTb = {}
    self.poolRewardList = FormatItem(acXyggqVoApi:getAcCfg("pool"), nil, true) or {}

    local slotCellW = 80
    local slotGap = 14
    local slotStep = slotCellW + slotGap
    local slotCount = #self.poolRewardList
    local slotTotalW = 0
    if slotCount > 0 then
        slotTotalW = slotCellW * slotCount + slotGap * (slotCount - 1)
    end
    local slotStartX = math.floor((mw - slotTotalW) * 0.5 + 0.5)
    local slotY = mh - 81
    local function createOneSlot(poolItem, idx)
        local isChoose = self:isChoosePoolItem(poolItem)
        local slotX = slotStartX + (idx - 1) * slotStep
        local node = G_addNode(topbg, ccp(slotX, slotY), {anchorCcp = ccp(0, 0.5), size = CCSizeMake(80, 80), childNum = 2})
        local bgSp = G_addSp(node,getCenterPoint(node), "iconBg_blue.png", {anchorCcp = ccp(0.5, 0.5), scale = 0.8, childNum = 1})
        local slotW, slotH = G_getW(bgSp, true), G_getH(bgSp, true)
        local plusSp = G_addSp(bgSp, getCenterPoint(bgSp), "newUI_plusBtn3.png", {anchorCcp = ccp(0.5, 0.5), scale = 1, childNum = 4})
        plusSp:setVisible(isChoose == true)
        local mask = G_addScale9Sp(node, ccp(slotW * 0.5, slotH * 0.5), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(slotW, slotH), {anchorCcp = ccp(0.5, 0.5), childNum = 7, opacity = 135})
        mask:setVisible(false)
        -- 已抽中过的大奖勾选，居中显示；与右上角“更换”角标是独立元素
        local checkSp = G_addSp(node, ccp(slotW * 0.5, slotH * 0.5), "ac_xyggq_ok.png", {anchorCcp = ccp(0.5, 0.5), childNum = 10, scale = 1})
        checkSp:setVisible(false)
        local slotRef = {root = node, bgSp = bgSp, plusSp = plusSp, maskSp = mask, checkSp = checkSp, w = slotW, h = slotH, centerX = slotW * 0.5, centerY = slotH * 0.5, index = idx, isChoose = isChoose, poolItem = poolItem}
        table.insert(self.rewardSlotRefTb, slotRef)
        if isChoose then
            local function chooseClick()
                self:openChooseRewardDialog()
            end
            local touchSizeW = math.max(slotW, G_getW(node))
            local touchSizeH = math.max(slotH, G_getH(node))
            local touchSp = G_addScale9Sp(node, getCenterPoint(node), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(touchSizeW, touchSizeH), {anchorCcp = ccp(0.5, 0.5), childNum = 8, opacity = 0, layerNum = self.layerNum, touchNum = 2, callFun = chooseClick})
            slotRef.touchSp = touchSp
            -- keep change button touch priority above item detail touch on the choose icon
            local changeSp = G_addTouchSprite(node, ccp(slotW + 8, slotH + 6), "ac_xyggq_change.png", {anchorCcp = ccp(1, 1), layerNum = self.layerNum + 1, touchNum = 3, callFun = chooseClick, childNum = 9})
            changeSp:setVisible(false)
            slotRef.changeSp = changeSp
            self.chooseRef = slotRef
        else
            table.insert(self.fixRewardRefTb, slotRef)
        end
    end
    for i = 1, slotCount do
        createOneSlot(self.poolRewardList[i], i)
    end

    local lightCellW = 53
    local lightGap = -4
    local lightStep = lightCellW + lightGap
    local lightStartX = 50
    local lightY = 57
    self.acNumTb = self:getAcNumList()
    local lightCount = #self.acNumTb
    if lightCount <= 0 then
        lightCount = 12
    end
    for i = 1, lightCount do
        local lx = lightStartX + (i - 1) * lightStep
        local bgSp = G_addSp(topbg, ccp(lx, lightY), "ac_xyggq_linght1.png", {anchorCcp = ccp(0, 0.5), childNum = 1})
        local displayValue = self.acNumTb[i]
        if displayValue == nil then
            displayValue = i
        end
        local numLb = G_addLb(bgSp, ccp(G_getW(bgSp) * 0.5, G_getH(bgSp) * 0.5), tostring(displayValue), 22, {anchorCcp = ccp(0.5, 0.5), childNum = 2, fColor = ccc3(147, 159, 199)})
        self.lightRefTb[i] = {bgSp = bgSp, numLb = numLb, state = 1, index = i, value = displayValue}
    end

    self:initTopResultNode()

    local firstLightRef = self.lightRefTb and self.lightRefTb[1]
    local gbPos = ccp(0, lightY)
    if firstLightRef and firstLightRef.bgSp and G_isNull(firstLightRef.bgSp) == false then
        gbPos = ccp(G_getPx(firstLightRef.bgSp) + G_getW(firstLightRef.bgSp) * 0.5, G_getPy(firstLightRef.bgSp))
    end
    self.gbSp = G_addSp(topbg, gbPos, "ac_xyggq_gb.png", {anchorCcp = ccp(0.5, 0.5), childNum = 3})
    self.curLightRef = firstLightRef
    self.gbSp:setVisible(false)
    self:initDiceNode(self.dice1Num, self.dice2Num)
    self:refreshTopNode()
end

function acXyggqTab1:initBottomNode()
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
    self.proIcon = nil
    self.proNum = nil
    local polishBtnY = G_isIPad(50,140)

    local function refreshFunc()
        if acXyggqVoApi:checkHadSelectRwd() ~= true then
            G_showTipsDialog(getlocal("ac_xyggq_tips2"))
            do return end
        end
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        if self.isDrawing == true then
            do return end
        end
        local isFreeOpen = acXyggqVoApi:isFree()
        local openNeedGem = tonumber(acXyggqVoApi:getOpenGemCost() or 0) or 0
        if isFreeOpen ~= true and openNeedGem > 0 then
            local ownGem = tonumber(playerVoApi:getGems() or 0) or 0
            if ownGem < openNeedGem then
                G_goToDialog("gb", self.layerNum + 1, true)
                return
            end
        end

        self.openReqSeq = (tonumber(self.openReqSeq) or 0) + 1
        local reqSeq = self.openReqSeq
        self.isDrawing = true
        self:startOpenReqWatchdog(reqSeq)
        local function openCallBack(ret, acData, rewardData, sData)
            if tonumber(self.openReqSeq or 0) ~= tonumber(reqSeq or 0) then
                return
            end
            self:stopOpenReqWatchdog()
            if ret ~= true then
                self.isDrawing = false
                self:refreshBtnState()
                return
            end
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
                self.isDrawing = false
                return
            end
            playerVoApi:setGems(playerVoApi:getGems() - (isFreeOpen == true and 0 or openNeedGem))
            self.chooseChangeLock = true
            self:refreshTopRewardNode()
            local diceTb = self:getDiceValueTbFromAcData(acData, sData)
            local openRewardData = self:getOpenRewardData(acData, rewardData, sData)
            local d1 = tonumber(diceTb[1] or 0) or 0
            local d2 = tonumber(diceTb[2] or 0) or 0
            local ok, err = xpcall(function()
                self:beginOpenResultFlow(d1, d2, acData, openRewardData, function()
                    if tonumber(self.openReqSeq or 0) == tonumber(reqSeq or 0) then
                        self.isDrawing = false
                    end
                end)
            end, debug.traceback)
            if ok ~= true then
                self.isDrawing = false
                self:refreshBtnState()
            end
        end
        acXyggqVoApi:requestOpen(openCallBack, isFreeOpen)
    end

    local btnData = {
        {x = G_SW / 2, bstr = "newUI_btn4.png", titleStr = getlocal("ac_xyggq_btn_title"), cb = refreshFunc, type = "refresh"},
    }
    for i, v in ipairs(btnData) do
        local oneBtn, bnu, blb = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(v.x, polishBtnY + 42), v.titleStr, v.bstr, v.bstr, v.cb, {fsize = G_getLS(20, 18), anchorCcp = ccp(0.5,0)})

        local node_gem = G_addNode(oneBtn, ccp(0, G_getH(oneBtn) + 18), {
            anchorCcp = ccp(0.5, 0.5),
        })

        local costItemData = {
            pic = self.costData and self.costData.pic or "IconGold.png",
            num = tonumber(acXyggqVoApi:getOpenGemCost() or 0) or 0
        }
        local rd = G_addSp(node_gem, ccp(0, 0), "IconGold.png", {anchorCcp = ccp(0,0.5), scale = 1})
        local gemSp = nil
        local preLb = G_addLb(node_gem, ccp(0, 0), "0", G_getLS(20,20), {anchorCcp = ccp(0,0.5), fColor = G_ColorRed})
        local preLine = G_addLb(preLb, ccp(G_getW(preLb) * 0.6, G_getH(preLb) * 0.6), "-", G_getLS(20, 18), {fColor = G_ColorRed, scaleY = 1.3, anchorCcp = ccp(0.5, 0.5)})
        preLb:setVisible(false)
        preLine:setVisible(false)
        local ctLb = G_addLb(node_gem, ccp(0, 0), "0", G_getLS(20,20), {anchorCcp = ccp(0,0.5)})

        node_gem:setContentSize(CCSizeMake(1, 1))
        node_gem:setPositionX(G_getW(oneBtn) * 0.5)
        node_gem:setAnchorPoint(ccp(0.5, 0.5))
        node_gem:setVisible(false)

        self.btnArr[i] = {
            btn = oneBtn,
            menu = bnu,
            defaultX = v.x,
            defaultY = polishBtnY + 11,
            costLb = ctLb,
            itemSp = rd,
            gemSp = gemSp,
            preLb = preLb,
            preLine = preLine,
            node = node_gem,
            titleLb = blb,
            type = v.type,
            costItemData = costItemData,
            itemScale = rd:getScale(),
            gemScale = 0,
            btnScale = oneBtn:getScale(),
            nodeScale = node_gem:getScale(),
            nodePosX = node_gem:getPositionX(),
            nodePosY = node_gem:getPositionY(),
        }
    end

    local openNeedNum = tonumber(self.costData and self.costData.num or 0) or 0
    local btnBottomY = polishBtnY 
    self.openTipsLb = G_addWrapLb(self.bottomNodeLayer, ccp(G_SW * 0.5, btnBottomY + 160), getlocal("ac_xyggq_tips1", {openNeedNum}), G_getLS(18,16), G_SW - 20, {anchorCcp = ccp(0.5,1), lbType = "center", fColor = ccc3(255,153,102), childNum = 2, lbTypeV = "center"})

    --抽奖记录
    local function recordFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acXyggqVoApi:showLogSD(self.layerNum + 1,self)
    end
    local recordBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(15, 180),"","adj_icon_record.png","adj_icon_record.png",recordFunc,{anchorCcp=ccp(0,0), touchNum=7,childNum = 2})

    --重置
    local function tqFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.isDrawing == true then
            do
                return
            end
        end
        local vo = acXyggqVoApi:getAcVo() or {}
        local refLimit = tonumber(acXyggqVoApi:getRefreshLimit() or 0) or 0
        -- local drawTimes = tonumber(vo.v or 0) or 0
        if acXyggqVoApi:hasDrawOnceInRound(vo) ~= true then
            G_showTipsDialog(getlocal("ac_xyggq_tips3", {refLimit}))
            do
                return
            end
        end
        local refreshNeedGem = tonumber(acXyggqVoApi:getRefreshGemCost() or 0) or 0

        local function refreshCallBack(ret, acData)
            if ret ~= true then
                do
                    return
                end
            end
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
                do
                    return
                end
            end
            playerVoApi:setGems(playerVoApi:getGems() - refreshNeedGem)
            self:updateChooseChangeLockByAcData(acData)
            self:refreshTopNode()
            self:refreshBtnState()
        end
        local function refreshHandler()
            acXyggqVoApi:requestRefresh(refreshCallBack)
        end
        local function confirm()
            if refreshNeedGem > 0 and refreshNeedGem > playerVoApi:getGems() then
                local function gotoChargeFun()
                    G_goToDialog("gb", self.layerNum + 1, true)
                end
                G_showSureAndCancle2(self.layerNum + 1, getlocal("ac_xrqd_lab24", {refreshNeedGem}), gotoChargeFun)
            else
                refreshHandler()
            end
        end
        if refreshNeedGem > 0 then
            G_showSureAndCancle2(self.layerNum + 1, getlocal("ac_xyggq_tips4", {refreshNeedGem}), confirm)
        else
            confirm()
        end
    end
    local tqBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(G_SW- 15, 180),"","ac_xyggq_refresh.png","ac_xyggq_refresh.png",tqFunc,{anchorCcp=ccp(1,0), touchNum=7,childNum = 2})
    self:refreshBtnState()
end

-- 位置信息以640*1136为基准

-- glow位置：320，G_SH - 292  ac_xyggq_eff1 - ac_xyggq_eff10

-- glow播放同时，已开奖图标从左到右(带对号遮罩的)，间隔0.1秒，切换成未开奖图标(移除对号遮罩)
