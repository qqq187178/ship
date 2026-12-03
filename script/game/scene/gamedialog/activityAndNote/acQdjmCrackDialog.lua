acQdjmCrackDialog = {}

function acQdjmCrackDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acQdjmCrackDialog:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acQdjmCrackDialog:initTableView()
    self.vo = acQdjmVoApi:getAcVo()
    -- -- 初始化底部区域（抽奖按钮、刷新按钮）
    self:initNode()

    -- 屏蔽层（用于抽奖动画期间）
    local function maskfunc()
        -- self:clickMaskFunc()
    end
    local maskLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), maskfunc)
    maskLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    maskLayer:setContentSize(CCSizeMake(G_SW, G_SH - 180))
    maskLayer:setVisible(false)
    maskLayer:setOpacity(0)
    maskLayer:setPosition(ccp(0, 0))
    maskLayer:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(maskLayer, 99)
    self.maskLayer = maskLayer
end

function acQdjmCrackDialog:initNode()
    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acQdjm/ac_qdjm_crack_bg.jpg", ccp(G_SW / 2,G_SH-83), {anchorCcp=ccp(0.5,1)})
    self.gdlEffectLayer = CCLayer:create()
    self.bkg:addChild(self.gdlEffectLayer, 1)
    local mw,mh = G_getW(self.bkg),G_getH(self.bkg)
    local dz_bg = G_addSp_noPlist(self.bgLayer, "public/acQdjm/ac_qdjm_czt_bg.png", ccp(G_SW / 2,G_SH-548), {anchorCcp=ccp(0.5,1)})
    self.effectLayer = CCLayer:create()
    self.bgLayer:addChild(self.effectLayer, 50)
    self.optionBtnList = {}

    local arrNode = {
        {pos = ccp(119,400),scale = 0.86},
        {pos = ccp(254,400),scale = 0.86},
        {pos = ccp(390,400),scale = 0.86},
        {pos = ccp(526,400),scale = 0.86},
        {pos = ccp(106,301),scale = 0.92},
        {pos = ccp(248,301),scale = 0.92},
        {pos = ccp(395,301),scale = 0.92},
        {pos = ccp(541,301),scale = 0.92},
        {pos = ccp(83,193),scale = 1.0},
        {pos = ccp(243,193),scale = 1.0},
        {pos = ccp(400,193),scale = 1.0},
        {pos = ccp(560,193),scale = 1.0},
    }

    local clickBtnFunc = function(t1,t2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.isPlayingEff then
            return
        end
        local blist = self.vo.blist or {}
        if G_table_contains(blist, tag) then
            do return end
        end
        local btnIdx = tag
        local btnInfo = self.optionBtnList[btnIdx]
        if btnInfo and btnInfo.node then
            self.clickEffDone = false
            self.lastClickBtnIdx = btnIdx
            self:playBtnClickEff(btnInfo.node, function()
                self:onBtnClickEffFinished(btnIdx)
            end)
        end
        self:setEffectLock(true)
        acQdjmVoApi:pressCrackBtn(btnIdx, function(reward)
            -- 先获取更新后的vo数据
            self.vo = acQdjmVoApi:getAcVo()
            self.pendingPress = {
                idx = btnIdx,
                reward = reward,
                orderKey = self:getOrderKeyByBtnIdx(btnIdx),
            }
            local lresult = self.vo and self.vo.lresult
            local isFinished = not lresult or next(lresult) == nil
            local btnType = self.pendingPress.orderKey and self:getBtnTypeByOrder(self.pendingPress.orderKey) or 0
            if isFinished and btnType == 0 then
                btnType = 1
            end
            self.pendingPress.btnType = btnType
            self.pendingPress.serverReady = true
            if self.clickEffDone then
                self:updateSingleBtnState(self.pendingPress.idx, self.pendingPress.btnType)
                self.pendingPress = nil
            end
            self:handleCrackResult(btnIdx, reward)
        end)
    end

    for k,v in ipairs(arrNode) do
        local node = G_addNode(dz_bg, v.pos, {size = CCSizeMake(149,116),anchorCcp = ccp(0.5,0.5), scale = v.scale})
        local sp = G_addSp(node,getCenterPoint(node),"ac_qdjm_btn1.png",{tag = k,touchNum = 6,callFun = clickBtnFunc, layerNum = self.layerNum, anchorCcp = ccp(0.5,0.5)})
        local icon= G_addSp(sp,ccp(G_getCx(sp),G_getCy(sp) + 14),"ac_qdjm_sign_type1.png",{anchorCcp = ccp(0.5,0.5)})
        icon:setVisible(false)
        self.optionBtnList[k] = {node = node,btn = sp, icon = icon}
    end

    --随机选取奖励的次数label
    self.randomLb = G_addLb(self.bkg, ccp(mw / 2 + 5,mh-365), "X1", G_getLS(22, 22), {fColor = ccc3(0,0,0),anchorCcp=ccp(0.5,0.5)})

    self.leftgdl = G_addSp(self.bkg, ccp(152,mh-464), "ac_qdjm_eff_gdl_10.png", {anchorCcp = ccp(0.5,0.5)})
    self.rightgdl = G_addSp(self.bkg, ccp(495,mh-464), "ac_qdjm_eff_gdl_10.png", {scaleX = -1,anchorCcp = ccp(0.5,0.5)})
    self.leftgdl:setVisible(false)
    self.rightgdl:setVisible(false)
    --开关提示灯
    self.kgbtn1 = G_addSp(self.bkg, ccp(206,mh-360), "ac_qdjm_light_btn1.png", {anchorCcp = ccp(0,1)})
    self.kgbtn2 = G_addSp(self.bkg, ccp(391,mh-360), "ac_qdjm_light_btn1.png", {anchorCcp = ccp(0,1)})

    local tipsfunc = function(t1,t2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if tag == 1 then
            G_addSmallTips(self.bkg, ccp(330, mh-320), getlocal("ac_qdjm_tips_lab1"), self.layerNum + 1)
        elseif tag == 2 then
            local counts = self:getTypeCounts()
            local upgradeCount = counts[2] or 0
            local remain = 2 - (upgradeCount % 2)
            G_addSmallTips(self.bkg, ccp(370, mh-390), getlocal("ac_qdjm_tips_lab2", {remain}), self.layerNum + 1)
        end
    end

    local tips1 = G_addSp(self.bkg, ccp(353,mh-344), "ac_qdjm_tips.png", {tag = 1, touchNum = 6, callFun = tipsfunc, layerNum = self.layerNum, anchorCcp = ccp(0,1)})

    local tips2 = G_addSp(self.bkg, ccp(366,mh-409), "ac_qdjm_tips.png", {tag = 2, touchNum = 6, callFun = tipsfunc, layerNum = self.layerNum, anchorCcp = ccp(0,1)})

    --品质提升label
    local pztsLb = G_addWrapLb(self.bkg, ccp(mw / 2,mh-420), getlocal("ac_qdjm_pzts_lab1"), G_getLS(20,16), 130, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center", fColor=ccc3(102,204,255)})

    self.up1 = G_addSp(self.bkg, ccp(260,mh-424), "ac_qdjm_jt1.png", {anchorCcp = ccp(0,1)})
    self.up2 = G_addSp(self.bkg, ccp(325,mh-424), "ac_qdjm_jt1.png", {anchorCcp = ccp(0,1)})

    self.boxIcon = G_addSp(self.bkg, ccp(345,mh-255), "ac_qdjm_box1_1.png", {anchorCcp = ccp(0.5,0.5)})
    self:refreshView()
end

function acQdjmCrackDialog:refreshView(force)
    if self.isPlayingEff and not force then
        return
    end
    self.vo = acQdjmVoApi:getAcVo()
    local lresult = self.vo and self.vo.lresult
    if self.bgLayer then
        self.bgLayer:setVisible(true)
    end
    local btnlist = lresult and lresult.btnlist or {}
    local blist = self.vo.blist or {}
    local function getClickOrderKey(idx)
        return G_table_valueByKey(blist, idx) or G_table_valueByKey(blist, tostring(idx))
    end
    local typeCount = {[1] = 0, [2] = 0, [3] = 0}
    for idx,info in ipairs(self.optionBtnList or {}) do
        local orderKey = getClickOrderKey(idx)
        local pressed = orderKey ~= nil
        local btnType = pressed and (btnlist[orderKey] or 0) or 0
        if pressed then
            G_changeSprite(info.btn, "ac_qdjm_btn2.png")
            if btnType >= 1 and btnType <= 3 then
                local iconName = string.format("ac_qdjm_sign_type%d.png", btnType)
                G_changeSprite(info.icon, iconName)
                info.icon:setVisible(true)
                typeCount[btnType] = typeCount[btnType] + 1
            else
                info.icon:setVisible(false)
            end
        else
            G_changeSprite(info.btn, "ac_qdjm_btn1.png")
            info.icon:setVisible(false)
        end
    end

    local counts = self:getTypeCounts()
    local keyCount = counts[1] or 0
    if self.kgbtn1 then
        local pic = keyCount >= 1 and "ac_qdjm_light_btn2.png" or "ac_qdjm_light_btn1.png"
        G_changeSprite(self.kgbtn1, pic)
    end
    if self.kgbtn2 then
        local pic = keyCount >= 2 and "ac_qdjm_light_btn2.png" or "ac_qdjm_light_btn1.png"
        G_changeSprite(self.kgbtn2, pic)
    end

    local rewardCount = counts[3] or 0
    if self.randomLb then
        local total = math.min(5, 1 + rewardCount)
        self.randomLb:setString("X" .. total)
    end
    if self.leftgdl then
        self.leftgdl:setVisible(keyCount >= 1)
    end
    if self.rightgdl then
        self.rightgdl:setVisible(keyCount >= 2)
    end

    local upgradeCount = counts[2] or 0
    local remainder = upgradeCount % 2
    self:updateArrowByRemainder(remainder)
    local level = math.min(4, math.max(1, 1 + math.floor(upgradeCount / 2)))
    if self.boxIcon then
        local subIdx = keyCount >= 2 and 2 or 1
        local boxPic = string.format("ac_qdjm_box%d_%d.png", level, subIdx)
        G_changeSprite(self.boxIcon, boxPic)
        self.boxLevel = level
        self.boxSubIdx = subIdx
    end

end

function acQdjmCrackDialog:setEffectLock(enable)
    self.isPlayingEff = enable and true or false
    if self.maskLayer then
        self.maskLayer:setVisible(self.isPlayingEff)
    end
end

function acQdjmCrackDialog:getEffectPos(x, y)
    return ccp(x, G_SH - y)
end

function acQdjmCrackDialog:getBkgEffectPos(x, y)
    local worldPos = self:getEffectPos(x, y)
    if self.bkg then
        return self.bkg:convertToNodeSpace(worldPos)
    end
    return worldPos
end

function acQdjmCrackDialog:playOneEff(pos, frameNum, name, ptb, callBack)
    local opt = ptb or {}
    opt.isOne = true
    opt.callBack = callBack
    return G_addOneEff(self.effectLayer or self.bgLayer, pos, frameNum, name, opt)
end

function acQdjmCrackDialog:playGdlEff(pos, frameNum, name, ptb, callBack)
    local opt = ptb or {}
    opt.isOne = true
    opt.callBack = callBack
    return G_addOneEff(self.gdlEffectLayer or self.bkg or self.bgLayer, pos, frameNum, name, opt)
end

function acQdjmCrackDialog:playDelayCall(delayTime, callBack)
    if not self.bgLayer or not callBack then
        return
    end
    local delay = CCDelayTime:create(delayTime)
    local callFunc = CCCallFunc:create(callBack)
    self.bgLayer:runAction(CCSequence:createWithTwoActions(delay, callFunc))
end

function acQdjmCrackDialog:getOrderKeyByBtnIdx(btnIdx)
    local blist = self.vo and self.vo.blist or {}
    return G_table_valueByKey(blist, btnIdx) or G_table_valueByKey(blist, tostring(btnIdx))
end

function acQdjmCrackDialog:getBtnTypeByOrder(orderKey)
    local lresult = self.vo and self.vo.lresult
    local btnlist = lresult and lresult.btnlist or {}
    return btnlist and btnlist[orderKey] or 0
end

function acQdjmCrackDialog:getTypeCountUpToOrder(typeValue, orderKey)
    local lresult = self.vo and self.vo.lresult
    local btnlist = lresult and lresult.btnlist or {}
    local count = 0
    for i = 1, orderKey do
        if tonumber(btnlist[i]) == tonumber(typeValue) then
            count = count + 1
        end
    end
    return count
end

function acQdjmCrackDialog:getTypeCounts()
    local lresult = self.vo and self.vo.lresult
    local btnlist = lresult and lresult.btnlist or {}
    local blist = self.vo and self.vo.blist or {}
    local counts = {[1] = 0, [2] = 0, [3] = 0}
    for orderKey, _ in ipairs(blist) do
        local btnType = btnlist[orderKey]
        if btnType and counts[btnType] ~= nil then
            counts[btnType] = counts[btnType] + 1
        end
    end
    return counts
end

function acQdjmCrackDialog:updateArrowByUpgradeCount(upgradeCount)
    local remainder = upgradeCount % 2
    if self.up1 then
        local on = upgradeCount > 0 and (remainder == 1 or remainder == 0)
        G_changeSprite(self.up1, on and "ac_qdjm_jt2.png" or "ac_qdjm_jt1.png")
    end
    if self.up2 then
        local on = upgradeCount >= 2 and remainder == 0
        G_changeSprite(self.up2, on and "ac_qdjm_jt2.png" or "ac_qdjm_jt1.png")
    end
end

function acQdjmCrackDialog:updateArrowByRemainder(remainder)
    local hasOne = tonumber(remainder) == 1
    if self.up1 then
        G_changeSprite(self.up1, hasOne and "ac_qdjm_jt2.png" or "ac_qdjm_jt1.png")
    end
    if self.up2 then
        G_changeSprite(self.up2, "ac_qdjm_jt1.png")
    end
end

function acQdjmCrackDialog:updateBoxIcon()
    if not self.boxIcon then
        return
    end
    local counts = self:getTypeCounts()
    local keyCount = counts[1] or 0
    local upgradeCount = counts[2] or 0
    local level = math.min(4, math.max(1, 1 + math.floor(upgradeCount / 2)))
    local subIdx = keyCount >= 2 and 2 or 1
    local boxPic = string.format("ac_qdjm_box%d_%d.png", level, subIdx)
    G_changeSprite(self.boxIcon, boxPic)
    self.boxLevel = level
    self.boxSubIdx = subIdx
end

function acQdjmCrackDialog:setBoxOpenState()
    if not self.boxIcon then
        return
    end
    local level = self.boxLevel or 1
    local boxPic = string.format("ac_qdjm_box%d_%d.png", level, 2)
    G_changeSprite(self.boxIcon, boxPic)
    self.boxSubIdx = 2
end

function acQdjmCrackDialog:playBtnClickEff(btnSp, callBack)
    if not btnSp then
        return
    end
    local pos = ccp(G_getW(btnSp) / 2, G_getH(btnSp) / 2 + 18)
    G_addOneEff(btnSp, pos, 6, "ac_qdjm_eff_andl_", {delay = 0.1, childNum = 10, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne = true, callBack = callBack})
end

function acQdjmCrackDialog:onBtnClickEffFinished(btnIdx)
    self.clickEffDone = true
    if self.pendingPress and self.pendingPress.serverReady and self.pendingPress.idx == btnIdx then
        self:updateSingleBtnState(self.pendingPress.idx, self.pendingPress.btnType)
        self.pendingPress = nil
    end
end

function acQdjmCrackDialog:updateSingleBtnState(btnIdx, btnType)
    local info = self.optionBtnList and self.optionBtnList[btnIdx]
    if not info or not info.btn or not info.icon then
        return
    end
    G_changeSprite(info.btn, "ac_qdjm_btn2.png")
    if btnType and btnType >= 1 and btnType <= 3 then
        local iconName = string.format("ac_qdjm_sign_type%d.png", btnType)
        G_changeSprite(info.icon, iconName)
        info.icon:setVisible(true)
    else
        info.icon:setVisible(false)
    end
end

function acQdjmCrackDialog:playOneEffOnNode(node, frameNum, name, ptb, callBack)
    if not node then
        return nil
    end
    local pos = ccp(G_getW(node) / 2, G_getH(node) / 2)
    local opt = ptb or {}
    opt.isOne = true
    opt.callBack = callBack
    return G_addOneEff(node, pos, frameNum, name, opt)
end

function acQdjmCrackDialog:playKeyEffect(orderKey)
    local keyCount = self:getTypeCountUpToOrder(1, orderKey)
    local isSecond = keyCount >= 2
    local glowPos = isSecond and self:getBkgEffectPos(495, 547) or self:getBkgEffectPos(152, 547)
    local glowScaleX = isSecond and -1 or nil
    self:playGdlEff(glowPos, 10, "ac_qdjm_eff_gdl_", {delay = 0.1, childNum = 3, isblend = false, scaleX = glowScaleX}, function()
        if isSecond then
            if self.rightgdl then
                self.rightgdl:setVisible(true)
            end
        else
            if self.leftgdl then
                self.leftgdl:setVisible(true)
            end
        end
        if isSecond then
            if self.kgbtn2 then
                G_changeSprite(self.kgbtn2, "ac_qdjm_light_btn2.png")
            end
            local openPos = self:getEffectPos(340, 330)
            self:playOneEff(openPos, 10, "ac_qdjm_eff_bxxdk_", {delay = 0.1, childNum = 4, isblend = false})
            self:playDelayCall(0.3, function()
                if self.parent and self.parent.onCrackFinished then
                    self.parent:onCrackFinished()
                end
            end)
        else
            self:refreshView(true)
            self:setEffectLock(false)
        end
    end)
end

function acQdjmCrackDialog:playUpgradeEffect(orderKey)
    local upgradeCount = self:getTypeCountUpToOrder(2, orderKey)
    local remainder = upgradeCount % 2
    local arrowNode = remainder == 0 and self.up2 or self.up1
    self:playDelayCall(0.3, function()
        self:updateArrowByUpgradeCount(upgradeCount)
    end)
    self:playOneEffOnNode(arrowNode, 7, "ac_qdjm_eff_jt_", {delay = 0.1, childNum = 3, isblend = false}, function()
        if remainder == 0 then
            local pztsPos = self:getEffectPos(320, 523)
            self:playOneEff(pztsPos, 10, "ac_qdjm_eff_pzts_", {delay = 0.1, childNum = 4, isblend = false}, function()
                local boxPos = self:getEffectPos(310, 305)
                self:playOneEff(boxPos, 10, "ac_qdjm_eff_bxxsj_", {delay = 0.1, childNum = 5, isblend = false}, function()
                    self:refreshView(true)
                    self:setEffectLock(false)
                end)
                self:playDelayCall(0.3, function()
                    self:updateBoxIcon()
                end)
            end)
        else
            self:refreshView(true)
            self:setEffectLock(false)
        end
    end)
end

function acQdjmCrackDialog:playRewardEffect(btnIdx, reward)
    local btnInfo = self.optionBtnList and self.optionBtnList[btnIdx]
    if not btnInfo or not btnInfo.btn or not self.randomLb then
        self:refreshView(true)
        self:setEffectLock(false)
        return
    end --
    local effParent = self.effectLayer or self.bgLayer
    local startPosWorld = btnInfo.btn:convertToWorldSpace(ccp(G_getW(btnInfo.btn) / 2, G_getH(btnInfo.btn) / 2))
    local endPosWorld = self.randomLb:getParent():convertToWorldSpace(ccp(self.randomLb:getPosition()))
    local startPos = effParent and effParent:convertToNodeSpace(startPosWorld) or startPosWorld
    local endPos = effParent and effParent:convertToNodeSpace(endPosWorld) or endPosWorld
    local eff = self:playOneEff(startPos, 10, "ac_qdjm_eff_type3_", {delay = 0.1, childNum = 6, isblend = false}, function()
        self:refreshView(true)
        self:setEffectLock(false)
        if reward then
            FormatItem2(reward, true, true)
        end
    end)
    if eff then
        eff:runAction(CCMoveTo:create(0.7, endPos))
    end
end

function acQdjmCrackDialog:playSecondKeyFinish(reward)
    local glowPos = self:getBkgEffectPos(495, 547)
    self:playGdlEff(glowPos, 10, "ac_qdjm_eff_gdl_", {delay = 0.1, childNum = 3, isblend = false, scaleX = -1}, function()
        if self.rightgdl then
            self.rightgdl:setVisible(true)
        end
        if self.kgbtn2 then
            G_changeSprite(self.kgbtn2, "ac_qdjm_light_btn2.png")
        end
        self:setBoxOpenState()
        local openPos = self:getEffectPos(340, 330)
        self:playOneEff(openPos, 10, "ac_qdjm_eff_bxxdk_", {delay = 0.1, childNum = 4, isblend = false})
        self:playDelayCall(0.8, function()
            if self.parent and self.parent.onCrackFinished then
                self.parent:onCrackFinished(reward)
            end
        end)
    end)
end

function acQdjmCrackDialog:handleCrackResult(btnIdx, reward)
    local lresult = self.vo and self.vo.lresult
    local isFinished = not lresult or next(lresult) == nil
    local orderKey = self:getOrderKeyByBtnIdx(btnIdx)
    local btnType = orderKey and self:getBtnTypeByOrder(orderKey) or 0

    if isFinished then
        -- 一轮结束通常是第二把钥匙，按需求走第二把钥匙特效流程
        self:playSecondKeyFinish(reward)
        return
    end

    if not btnType or btnType == 0 then
        self:refreshView(true)
        self:setEffectLock(false)
        return
    end
    if btnType == 1 then
        local keyCount = self:getTypeCountUpToOrder(1, orderKey)
        if keyCount >= 2 then
            self:playSecondKeyFinish(reward)
        else
            self:playKeyEffect(orderKey)
        end
    elseif btnType == 2 then
        self:playUpgradeEffect(orderKey)
    elseif btnType == 3 then
        self:playRewardEffect(btnIdx, reward)
    else
        self:refreshView(true)
        self:setEffectLock(false)
    end
end

-- 销毁
function acQdjmCrackDialog:dispose()
    G_rj("public/acQdjm/ac_qdjm_crack_bg.jpg")
    G_rj("public/acQdjm/ac_qdjm_czt_bg.png")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
