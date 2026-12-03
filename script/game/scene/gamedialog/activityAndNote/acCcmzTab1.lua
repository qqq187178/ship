acCcmzTab1=commonDialog:new()
local GLOW_FADE_TAG = 9137
local COST_NODE_OFFSET_X = -10

function acCcmzTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    return nc
end 

function acCcmzTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acCcmzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.qbNodeList = {}
    self.btnArr = {}
    self.isJumpAni = false  --是否跳过动画
    self.recordReward = nil
    self.cReward = {}
    self:initTableView()
    return self.bgLayer
end

function acCcmzTab1:initTableView()

    --打磨工具道具
    self.vo = acCcmzVoApi:getAcVo()
    local drawProp = acCcmzVoApi:getAcCfg("drawProp")
    self.costData = FormatItem(drawProp,nil,true)[1]
    self.refreshCostData = acCcmzVoApi:getRefreshCostItem() or self.costData
    self.drawMax = 5

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acCcmz/ac_ccmz_yl_bg.jpg", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})
    local tips_f = G_addSp(self.bkg,ccp(G_SW/2,G_getH(self.bkg) - 126),"ac_ccmz_tips_f.png", {childNum = 2,anchorCcp=ccp(0.5,1)})
    G_addWrapLb(tips_f, getCenterPoint(tips_f), getlocal("ac_ccmz_tips_lb"), G_getLS(20,18), 540, {lbType = "center", anchorCcp = ccp(0.5,0.5)})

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
end

function acCcmzTab1:tick()
end

function acCcmzTab1:updateUI(effect)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self.vo = acCcmzVoApi:getAcVo()
    self:refreshBtnState()
    self:refreshBoxList()
end

--点击跳过
function acCcmzTab1:clickMaskFunc()
    if self.isJumpAni then
        return
    end
    self.vo = acCcmzVoApi:getAcVo()
    self.isJumpAni = true
   
    self:updateUI(false)
end

function acCcmzTab1:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0,0))
    else
        self.isJumpAni = false
        self.maskLayer:setPosition(ccp(9999,0))
    end
end

function acCcmzTab1:refreshProNum()
    if not self.proNum or tolua.isnull(self.proNum) or not self.costData then
        return
    end
    local owned = acCcmzVoApi:getProNum(self.costData.key)
    -- local consume = tonumber(self.costData.num) or 0
    self.proNum:setString(owned)
    -- if consume > 0 then
    --     self.proNum:setString(owned .. "/" .. consume)
    --     self.proNum:setColor(owned >= consume and G_ColorWhite or G_ColorRed)
    -- else
    --     self.proNum:setString(tostring(owned))
    --     self.proNum:setColor(G_ColorWhite)
    -- end
end

function acCcmzTab1:buyItem(defaultBuyNum)
    if not self.costData then
        return
    end
    local onePrice = tonumber(acCcmzVoApi:getBuyCost() or 0) or 0
    if onePrice <= 0 then
        return
    end

    local gemNum = playerVoApi:getGems()
    local buyLimit = tonumber(acCcmzVoApi:getAcCfg("buyLimit") or 0) or 0
    local canNum = math.floor(gemNum / onePrice)
    local maxNum = math.min(canNum, buyLimit)

    local function gotoPayHandler()
        G_goToDialog("gb", self.layerNum + 1, true)
    end

    if maxNum <= 0 then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoPayHandler, getlocal("dialog_title_prompt"), getlocal("alliance_createAllianceNoGem"), nil, self.layerNum + 1, nil, nil, nil, getlocal("confirm"), getlocal("cancel"))
        return
    end

    local function confirmFunc(selectNum)
        local buyNum = tonumber(selectNum) or 0
        if buyNum <= 0 then
            return
        end
        local function callback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data then
                if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == true then
                    if sData.data.ccmz then
                        acCcmzVoApi:updateData(sData.data.ccmz)
                    end
                    local rewardData = sData.data.reward or (sData.data.ccmz and sData.data.ccmz.reward)
                    if rewardData then
                        FormatItem2(rewardData, true, true)
                    end
                    playerVoApi:setGems(playerVoApi:getGems() - buyNum * onePrice)
                    self:updateUI()
                end
            end
        end
        socketHelper:ccmz_buy(buyNum, callback)
    end

    local params = {}
    params.layerNum = self.layerNum + 1
    params.titleStr = " "
    params.width = 540
    params.height = 500
    params.jpgBg = true

    params.dataTb = {}
    params.dataTb.selectCallBack = confirmFunc
    local showItem = G_clone(self.costData)
    showItem.num = 1
    params.dataTb.item = showItem
    params.dataTb.btn = {pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    local targetBuyNum = tonumber(defaultBuyNum or 0) or 0
    if params.dataTb.selectMax > 0 then
        targetBuyNum = math.min(targetBuyNum, params.dataTb.selectMax)
        targetBuyNum = math.max(targetBuyNum, params.dataTb.selectMin)
    else
        targetBuyNum = params.dataTb.selectMin
    end
    params.dataTb.defaultNum = targetBuyNum
    params.dataTb.costItem = {pic = "IconGold.png", num = onePrice, scale = 1}
    G_showSelectNumNewSD(params)
end

function acCcmzTab1:refreshBtnState()
    self.vo = acCcmzVoApi:getAcVo()
    self:refreshProNum()
    if self.btnArr then
        local isFirstOpenFree = acCcmzVoApi:isFirstOpenFree()
        local isFreeRefresh = acCcmzVoApi:isFreeRefresh()
        local remainBoxNum = acCcmzVoApi:getRemainBoxNum()
        local drawPropNum = acCcmzVoApi:getProNum(self.costData.key)
        local oneKeyNeed = acCcmzVoApi:getOneKeyNeedPropNum(self.costData.num)
        local freeStr = getlocal("ac_flzk_btn_free")

        for _, v in ipairs(self.btnArr) do
            if isFirstOpenFree then
                if v.menu and G_isNull(v.menu) == false then
                    v.menu:setVisible(false)
                    v.menu:setPosition(ccp(999333, -999333))
                end
                if v.btn and G_isNull(v.btn) == false then
                    v.btn:setEnabled(false)
                    v.btn:setVisible(false)
                    v.btn:setScale(v.btnScale or 1)
                end
                if v.node and G_isNull(v.node) == false then
                    v.node:setVisible(false)
                    v.node:setScale(v.nodeScale or 1)
                    v.node:setPosition(ccp(v.nodePosX or v.node:getPositionX(), v.nodePosY or v.node:getPositionY()))
                end
            else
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
                if v.costLb then
                    if v.type == "refresh" then
                        local refreshCostItem = v.costItemData or self.refreshCostData or self.costData
                        local refreshNeed = tonumber(refreshCostItem and refreshCostItem.num or 0) or 0
                        local refreshOwn = 0
                        if refreshCostItem and refreshCostItem.key then
                            refreshOwn = acCcmzVoApi:getProNum(refreshCostItem.key)
                        end
                        if v.titleLb then
                            v.titleLb:setString(getlocal("dailyTaskFlush"))
                        end
                        if v.itemSp then
                            v.itemSp:setVisible(not isFreeRefresh)
                            v.itemSp:setScale((not isFreeRefresh) and (v.itemScale or 1) or 0)
                        end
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
                        if v.node then
                            v.node:setVisible(true)
                        end
                        local refreshAble = isFreeRefresh or (refreshNeed <= 0) or (refreshOwn >= refreshNeed)
                        if isFreeRefresh then
                            v.costLb:setString(freeStr)
                            v.costLb:setColor(G_ColorWhite)
                        else
                            v.costLb:setString(tostring(refreshNeed))
                            v.costLb:setColor(refreshAble and G_ColorWhite or G_ColorRed)
                        end
                        if v.btn then
                            v.btn:setEnabled(refreshAble)
                        end
                        self:refreshCostNodeLayout(v.node, v.itemSp, v.costLb, v.btn)
                    elseif v.type == "oneKey" then
                        if v.titleLb then
                            v.titleLb:setString(getlocal("dormitory_yjfj"))
                        end
                        if v.itemSp then
                            v.itemSp:setVisible(true)
                            v.itemSp:setScale(v.itemScale or 1)
                        end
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
                        if v.node then
                            v.node:setVisible(true)
                        end
                        local oneKeyAble = remainBoxNum > 0 and drawPropNum >= oneKeyNeed and oneKeyNeed > 0
                        v.costLb:setString(tostring(drawPropNum) .. "/" .. tostring(oneKeyNeed))
                        v.costLb:setColor(oneKeyAble and G_ColorWhite or G_ColorRed)
                        if v.btn then
                            v.btn:setEnabled(oneKeyAble)
                        end
                        self:refreshCostNodeLayout(v.node, v.itemSp, v.costLb, v.btn)
                    end
                end
            end
        end
    end
end

function acCcmzTab1:refreshCostNodeLayout(node, iconSp, costLb, btn, preLb, preLine)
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
    node:setPositionX(G_getW(btn) * 0.5 + COST_NODE_OFFSET_X)
end

function acCcmzTab1:getBoxTouchIndex(tag)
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

function acCcmzTab1:getBoxLevel(boxData)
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

function acCcmzTab1:isBoxUnopened(boxData)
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

function acCcmzTab1:getBoxRewardItem(boxData)
    if type(boxData) ~= "table" then
        return nil
    end
    if boxData.type and boxData.key then
        return boxData
    end
    local itemTb = FormatItem(boxData, nil, true) or {}
    return itemTb[1]
end

function acCcmzTab1:parseRewardToItem(rewardData)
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

function acCcmzTab1:getSingleOpenRewardData(boxIndex, newAcData, rawRewardData)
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

function acCcmzTab1:clearBoxRewardIcon(boxInfo)
    if boxInfo and boxInfo.rewardIcon and G_isNull(boxInfo.rewardIcon) == false then
        boxInfo.rewardIcon:removeFromParentAndCleanup(true)
    end
    boxInfo.rewardIcon = nil
end

function acCcmzTab1:getBoxVisualRoots(boxInfo)
    if boxInfo == nil then
        return {}
    end
    -- 底座不参与透明度变化
    return {boxInfo.boxSp, boxInfo.effSp, boxInfo.rewardIcon, boxInfo.openEff, boxInfo.glowEff}
end

function acCcmzTab1:forEachNodeDeep(node, handler)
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

function acCcmzTab1:setBoxVisualOpacity(boxInfo, opacity)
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

function acCcmzTab1:runBoxFade(boxInfo, duration, opacity)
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

function acCcmzTab1:runBoxMoveAnim(boxInfo)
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

function acCcmzTab1:getBoxNodeOffset(boxInfo)
    if boxInfo == nil or boxInfo.node == nil or G_isNull(boxInfo.node) == true then
        return 0, 0
    end
    local mw = boxInfo.mw or (G_getW(boxInfo.node) * 0.5)
    local mh = boxInfo.mh or (G_getH(boxInfo.node) * 0.5)
    return mw, mh
end

function acCcmzTab1:getCreatorFixPos(boxInfo, x, y)
    local mw, mh = self:getBoxNodeOffset(boxInfo)
    return ccp((x or 0) + mw, (y or 0) + mh)
end

function acCcmzTab1:createBoxRewardIcon(boxInfo, boxData, withAnim)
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

function acCcmzTab1:refreshSingleBox(boxInfo, boxData)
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

function acCcmzTab1:refreshBoxList()
    local vo = acCcmzVoApi:getAcVo() or {}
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

function acCcmzTab1:playBoxOpenAnim(boxIndex, boxLevel, boxData, finishCall, keepOpenState)
    local function onAnimFinish()
        if finishCall then
            finishCall(boxIndex)
        end
        if keepOpenState ~= true then
            self.isBoxOpening = false
        end
    end
    local boxInfo = self.qbNodeList and self.qbNodeList[boxIndex]
    if boxInfo == nil or boxInfo.node == nil or G_isNull(boxInfo.node) == true then
        self:refreshBoxList()
        onAnimFinish()
        return
    end
    boxLevel = self:getBoxLevel(boxLevel)

    self:clearBoxRewardIcon(boxInfo)
    if boxInfo.boxSp and G_isNull(boxInfo.boxSp) == false then
        G_changeSprite(boxInfo.boxSp, "ac_ccmz_box" .. boxLevel .. ".png")
        boxInfo.boxSp:setVisible(true)
        boxInfo.boxSp:setOpacity(255)
    end
    if boxInfo.effSp and G_isNull(boxInfo.effSp) == false then
        G_changeSprite(boxInfo.effSp, "ac_ccmz_box" .. boxLevel .. "_eff1.png")
        boxInfo.effSp:setVisible(false)
    end
    if boxInfo.clickSp and G_isNull(boxInfo.clickSp) == false then
        boxInfo.clickSp:setVisible(false)
    end

    local effPos = self:getCreatorFixPos(boxInfo, -2, 26)
    local glowEff = G_addOneEff(boxInfo.node, effPos, 10, "ac_ccmz_boxg_eff", {delay = 0.05, anchorCcp = ccp(0.5,0.5), childNum = 3, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}})
    boxInfo.glowEff = glowEff
    if glowEff and G_isNull(glowEff) == false then
        glowEff:setOpacity(0)
        local gArr = CCArray:create()
        gArr:addObject(CCFadeTo:create(0.5, 255))
        gArr:addObject(CCDelayTime:create(0.5))
        gArr:addObject(CCFadeTo:create(0.5, 0))
        gArr:addObject(CCCallFunc:create(function()
            if boxInfo.glowEff and G_isNull(boxInfo.glowEff) == false then
                boxInfo.glowEff:removeFromParentAndCleanup(true)
            end
            boxInfo.glowEff = nil
        end))
        glowEff:runAction(CCSequence:create(gArr))
    end

    boxInfo.openEff = G_addOneEff(boxInfo.node, effPos, 10, "ac_ccmz_box" .. boxLevel .. "_eff", {delay = 0.05, anchorCcp = ccp(0.5,0.5), childNum = 4, isOne = true, isblend = false})

    local function showReward()
        if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == false then
            onAnimFinish()
            return
        end
        if boxInfo.boxSp and G_isNull(boxInfo.boxSp) == false then
            boxInfo.boxSp:setVisible(true)
            boxInfo.boxSp:setOpacity(255)
        end
        if boxInfo.effSp and G_isNull(boxInfo.effSp) == false then
            boxInfo.effSp:setVisible(false)
        end
        self:createBoxRewardIcon(boxInfo, boxData, true)
        local finishArr = CCArray:create()
        finishArr:addObject(CCDelayTime:create(0.3))
        finishArr:addObject(CCCallFunc:create(onAnimFinish))
        boxInfo.node:runAction(CCSequence:create(finishArr))
    end
    local arr = CCArray:create()
    arr:addObject(CCDelayTime:create(0.5))
    arr:addObject(CCCallFunc:create(showReward))
    boxInfo.node:runAction(CCSequence:create(arr))
end

function acCcmzTab1:getOneKeyRewardQueue(rewardData)
    local rewardQueue = {}
    if type(rewardData) ~= "table" then
        return rewardQueue
    end

    local idx = 1
    while rewardData[idx] ~= nil do
        local oneReward = rewardData[idx]
        if type(oneReward) == "table" then
            table.insert(rewardQueue, oneReward)
        end
        idx = idx + 1
    end
    if #rewardQueue > 0 then
        return rewardQueue
    end

    local flatItems = FormatItem(rewardData, nil, true) or {}
    if #flatItems > 0 then
        for _, item in ipairs(flatItems) do
            table.insert(rewardQueue, item)
        end
        return rewardQueue
    end

    table.insert(rewardQueue, rewardData)
    return rewardQueue
end

function acCcmzTab1:playOneKeyOpenAnimAndRefresh(oldBoxList, newAcData, rewardData)
    local openList = {}
    local rewardQueue = self:getOneKeyRewardQueue(rewardData)
    local rewardIdx = 1
    for i = 1, 9 do
        local oldData = oldBoxList and oldBoxList[i]
        local isUnopened = self:isBoxUnopened(oldData)
        if isUnopened then
            local rewardItem = nil
            local newBoxList = newAcData and newAcData.b
            if newBoxList and type(newBoxList[i]) == "table" then
                rewardItem = newBoxList[i]
            elseif rewardQueue[rewardIdx] then
                rewardItem = rewardQueue[rewardIdx]
                rewardIdx = rewardIdx + 1
            end
            table.insert(openList, {idx = i, lv = self:getBoxLevel(oldData), reward = rewardItem})
        end
    end

    if SizeOfTable(openList) <= 0 then
        if newAcData then
            acCcmzVoApi:updateData(newAcData)
        end
        if rewardData then
            FormatItem2(rewardData, true, true)
        end
        self:refreshBtnState()
        self:updateUI()
        return
    end

    self.isBoxOpening = true
    local remain = SizeOfTable(openList)
    local function oneFinish()
        remain = remain - 1
        if remain <= 0 then
            if self.bottomNodeLayer == nil or G_isNull(self.bottomNodeLayer) == true then
                self.isBoxOpening = false
                return
            end
            local function doRefresh()
                if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == false then
                    self.isBoxOpening = false
                    return
                end
                if newAcData then
                    acCcmzVoApi:updateData(newAcData)
                end
                if rewardData then
                    FormatItem2(rewardData, true, true)
                end
                self:refreshBtnState()
                self:playBoxRefreshAnim()
                self.isBoxOpening = false
            end
            local delayArr = CCArray:create()
            delayArr:addObject(CCDelayTime:create(0.2))
            delayArr:addObject(CCCallFunc:create(doRefresh))
            self.bottomNodeLayer:runAction(CCSequence:create(delayArr))
        end
    end

    for _, oneData in ipairs(openList) do
        self:playBoxOpenAnim(oneData.idx, oneData.lv, oneData.reward, oneFinish, true)
    end
end

function acCcmzTab1:playBoxRefreshAnim(pendingAcData, pendingRewardData)
    if self.qbNodeList == nil then
        if pendingAcData then
            acCcmzVoApi:updateData(pendingAcData)
        end
        if pendingRewardData then
            FormatItem2(pendingRewardData, true, true)
        end
        self:refreshBtnState()
        self:refreshBoxList()
        return
    end

    for i = 1, 9 do
        local boxInfo = self.qbNodeList[i]
        if boxInfo and boxInfo.node and G_isNull(boxInfo.node) == false then
            boxInfo.node:stopAllActions()
            self:setBoxVisualOpacity(boxInfo, 255)
            self:runBoxFade(boxInfo, 0.4, 0)
        end
    end

    local function showNewState()
        if pendingAcData then
            acCcmzVoApi:updateData(pendingAcData)
        end
        if pendingRewardData then
            FormatItem2(pendingRewardData, true, true)
        end
        self:refreshBtnState()
        self:refreshBoxList()
        local vo = acCcmzVoApi:getAcVo() or {}
        local boxList = vo.b or {}
        for i = 1, 9 do
            local boxInfo = self.qbNodeList[i]
            local boxData = boxList[i]
            local isUnopened = self:isBoxUnopened(boxData)
            if isUnopened and boxInfo and boxInfo.node and G_isNull(boxInfo.node) == false then
                self:setBoxVisualOpacity(boxInfo, 0)
                self:runBoxMoveAnim(boxInfo)
                self:runBoxFade(boxInfo, 0.6, 255)
            end
        end
    end
    local seqArr = CCArray:create()
    seqArr:addObject(CCDelayTime:create(0.4))
    seqArr:addObject(CCCallFunc:create(showNewState))
    self.bottomNodeLayer:runAction(CCSequence:create(seqArr))
end

function acCcmzTab1:onClickBox(tag)
    if self.isBoxOpening then
        return
    end
    local isFirstOpenFree = acCcmzVoApi:isFirstOpenFree()
    local needNum = tonumber(self.costData and self.costData.num or 0) or 0
    if needNum > 0 and isFirstOpenFree ~= true then
        local ownNum = acCcmzVoApi:getProNum(self.costData.key)
        if ownNum < needNum then
            G_showTipsDialog(getlocal("ac_ccmz_noProp_tips"))
            self:buyItem(needNum - ownNum)
            return
        end
    end
    local idx = self:getBoxTouchIndex(tag)
    if idx <= 0 then
        return
    end
    local vo = acCcmzVoApi:getAcVo() or {}
    local boxList = vo.b or {}
    local boxData = boxList[idx]
    local isUnopened = self:isBoxUnopened(boxData)
    if not isUnopened then
        return
    end
    local oldLevel = self:getBoxLevel(boxData)
    local remainBeforeOpen = acCcmzVoApi:getRemainBoxNum()
    self.isBoxOpening = true

    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data then
                if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == true then
                    local newAcData = sData.data.ccmz
                    local rewardForAnim = self:getSingleOpenRewardData(idx, newAcData, sData.data.reward)

                    local needAutoRefresh = (remainBeforeOpen <= 1) and (newAcData ~= nil)
                if needAutoRefresh then
                    local function onOpenFinish()
                        if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == false then
                            self.isBoxOpening = false
                            return
                        end
                        if self.bottomNodeLayer and G_isNull(self.bottomNodeLayer) == false then
                            local delayArr = CCArray:create()
                            delayArr:addObject(CCDelayTime:create(0.2))
                            delayArr:addObject(CCCallFunc:create(function()
                                if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == false then
                                    self.isBoxOpening = false
                                    return
                                end
                                self:playBoxRefreshAnim(newAcData)
                                self.isBoxOpening = false
                            end))
                            self.bottomNodeLayer:runAction(CCSequence:create(delayArr))
                        else
                            self:playBoxRefreshAnim(newAcData)
                            self.isBoxOpening = false
                        end
                    end
                    self:playBoxOpenAnim(idx, oldLevel, rewardForAnim, onOpenFinish, true)
                else
                    if newAcData then
                        acCcmzVoApi:updateData(newAcData)
                    end
                    self:refreshBtnState()
                    self:playBoxOpenAnim(idx, oldLevel, rewardForAnim)
                end
            else
                self.isBoxOpening = false
            end
        else
            self.isBoxOpening = false
        end
    end
    socketHelper:ccmz_open(idx, (isFirstOpenFree == true) and true or nil, callback)
end

function acCcmzTab1:initBoxList()
    if self.bottomNodeLayer == nil then
        return
    end
    if self.bottomSp and G_isNull(self.bottomSp) == false then
        self.bottomSp:removeFromParentAndCleanup(true)
        self.bottomSp = nil
    end
    self.qbNodeList = {}
    local rootW, rootH = 640, 1136
    local rootX = (G_SW - rootW) * 0.5
    local rootY = G_SH - rootH
    self.bottomSp = G_addNode(self.bottomNodeLayer, ccp(rootX, rootY), {anchorCcp = ccp(0,0), size = CCSizeMake(rootW, rootH), childNum = 0})
    local boxCfg = {
        [1] = {x = -199, y = -146.5, scale = 1},
        [2] = {x = 1.251, y = -146.5, scale = 1},
        [3] = {x = 198.543, y = -146.5, scale = 1},
        [4] = {x = -171.988, y = 7.069, scale = 0.9},
        [5] = {x = 0.669, y = 7.069, scale = 0.9},
        [6] = {x = 170.383, y = 7.069, scale = 0.9},
        [7] = {x = -132.899, y = 125.321, scale = 0.8},
        [8] = {x = 3.439, y = 125.321, scale = 0.8},
        [9] = {x = 152.298, y = 125.321, scale = 0.8},
    }
    local childCfg = {
        base = {x = 0, y = 6.488, scale = 1, w = 300, h = 300},
        box = {x = -2, y = 26, scale = 1, w = 300, h = 300},
        eff = {x = -2, y = 26, scale = 1, w = 300, h = 300},
        click = {x = -6, y = 24, scale = 1, w = 170, h = 131},
    }

    local function clickFunc(t1,t2,tag)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:onClickBox(tag)
    end

    for i = 1, 9 do
        local cfg = boxCfg[i]
        local boxPos = ccp(rootW * 0.5 + cfg.x, rootH * 0.5 + cfg.y)
        local zorder = 1
        if i <= 3 then
            zorder = 3
        elseif i <= 6 then
            zorder = 2
        end
        local boxNode = G_addNode(self.bottomSp, boxPos, {anchorCcp = ccp(0.5,0.5), size = CCSizeMake(236, 273), scale = cfg.scale, childNum = zorder})
        local mw = G_getW(boxNode) * 0.5
        local mh = G_getH(boxNode) * 0.5
        local baseCfg = childCfg.base
        local baseSp = G_addSp(boxNode, ccp(baseCfg.x + mw, baseCfg.y + mh), "ac_ccmz_box_fl.png", {anchorCcp = ccp(0.5,0.5), scale = baseCfg.scale, childNum = 1})
        local boxCfg2 = childCfg.box
        local boxSp = G_addSp(boxNode, ccp(boxCfg2.x + mw, boxCfg2.y + mh), "ac_ccmz_box3.png", {anchorCcp = ccp(0.5,0.5), scale = boxCfg2.scale, childNum = 2})
        local effCfg = childCfg.eff
        local effSp = G_addSp(boxNode, ccp(effCfg.x + mw, effCfg.y + mh), "ac_ccmz_box3_eff1.png", {anchorCcp = ccp(0.5,0.5), scale = effCfg.scale, childNum = 3})
        local clickCfg = childCfg.click
        local clickSp = G_addScale9Sp(boxNode, ccp(clickCfg.x + mw, clickCfg.y + mh), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(clickCfg.w, clickCfg.h), {anchorCcp = ccp(0.5,0.5), childNum = 4, opacity = 0, layerNum = self.layerNum, touchNum = 2, callFun = clickFunc, tag = i})
        clickSp:setScale(clickCfg.scale)

        self.qbNodeList[i] = {
            node = boxNode,
            baseSp = baseSp,
            boxSp = boxSp,
            effSp = effSp,
            clickSp = clickSp,
            index = i,
            pos = boxPos,
            defaultPos = boxPos,
            scale = cfg.scale,
            mw = mw,
            mh = mh,
        }
    end
    self:refreshBoxList()
end

function acCcmzTab1:initBottomNode()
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
    self:initBoxList()
    local polishBtnY = G_isIPad(50,140)

    local function getWay()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        self:buyItem()
    end

    local pbg = G_addSp(self.bottomNodeLayer, ccp(G_SW / 2 + 2, polishBtnY + 92), "common_numbg.png", {
        anchorCcp = ccp(0.5, 0)
    })
    self.buyBtn = G_addBtn(pbg, self.layerNum, ccp(G_getW(pbg), G_getH(pbg) / 2), "", "newUI_plus1.png", "newUI_plus1.png", getWay, {
        anchorCcp = ccp(1, 0.5),
        touchNum = 8,
        scale = 0.5
    })
    G_addItem(pbg, self.layerNum + 1, ccp(-3, G_getH(pbg) / 2), 50, self.costData, {
        isNoBg = true,
        isShowNum = false,
        callFun = nil,
        anchorCcp = ccp(0, 0.5)
    })
    self.proNum = G_addLb(pbg, ccp(G_getW(pbg) / 2 + 5, G_getH(pbg) / 2), "", 20, {
        anchorCcp = ccp(0.5, 0.5)
    })

    local function refreshFunc()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        local isFreeRefresh = acCcmzVoApi:isFreeRefresh()
        local refreshCostItem = self.refreshCostData or self.costData
        local refreshNeed = tonumber(refreshCostItem and refreshCostItem.num or 0) or 0
        if not isFreeRefresh and refreshNeed > 0 then
            local refreshOwn = 0
            if refreshCostItem and refreshCostItem.key then
                refreshOwn = acCcmzVoApi:getProNum(refreshCostItem.key)
            end
            if refreshOwn < refreshNeed then
                G_showTipsDialog(getlocal("ac_ccmz_noProp_tips"))
                self:buyItem()
                return
            end
        end

        local function doRefresh()
            local function callback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data then
                    if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == true then
                        local newAcData = sData.data.ccmz
                        local rewardData = sData.data.reward or (newAcData and newAcData.reward)
                        self:playBoxRefreshAnim(newAcData, rewardData)
                    end
                end
            end
            socketHelper:ccmz_refresh(isFreeRefresh and 1 or nil, callback)
        end

        if acCcmzVoApi:hasRemainQualityBox(3) then
            local sureFun = function()
                doRefresh()
            end
            local params = {}
            params.content = getlocal("ac_ccmz_tips_lab2")
            params.name = "ac_ccmz_refresh"
            if G_checkNeedPrompt(params.name) == true then
                G_showDailyPromptSmallDialog(self.layerNum + 1, params, sureFun)
            else
                sureFun()
            end
            return
        end

        doRefresh()
    end

    local function oneKeyDecomposeFunc()

        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        local remainBoxNum = acCcmzVoApi:getRemainBoxNum()
        local needNum = acCcmzVoApi:getOneKeyNeedPropNum(self.costData.num)
        local ownNum = acCcmzVoApi:getProNum(self.costData.key)
        if remainBoxNum <= 0 or needNum <= 0 then
            return
        end
        if ownNum < needNum then
             G_showTipsDialog(getlocal("ac_ccmz_noProp_tips"))
                self:buyItem()
                return
        end
        local oldVo = acCcmzVoApi:getAcVo() or {}
        local oldBoxList = {}
        if oldVo.b then
            for i = 1, 9 do
                oldBoxList[i] = oldVo.b[i]
            end
        end

        local function callback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data then
                if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == true then
                    local newAcData = sData.data.ccmz
                    local rewardData = sData.data.reward or (newAcData and newAcData.reward)
                    self:playOneKeyOpenAnimAndRefresh(oldBoxList, newAcData, rewardData)
                end
            end
        end
        -- 不传id表示一键打开全部剩余宝箱
        socketHelper:ccmz_open(nil, nil,callback)
    end

    local btnData = {
        {x = G_SW / 2 - 35 - 105, bstr = "newUI_btn4.png", titleStr = getlocal("dailyTaskFlush"), cb = refreshFunc, type = "refresh"},
        {x = G_SW / 2 + 35 + 105, bstr = "newUI_btn5.png", titleStr = getlocal("dormitory_yjfj"), cb = oneKeyDecomposeFunc, type = "oneKey"},
    }
    for i, v in ipairs(btnData) do
        local oneBtn, bnu, blb = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(v.x, polishBtnY + 11), v.titleStr, v.bstr, v.bstr, v.cb, {fsize = G_getLS(20, 18), anchorCcp = ccp(0.5,0)})

        local node_gem = G_addNode(oneBtn, ccp(0, G_getH(oneBtn) + 18), {
            anchorCcp = ccp(0.5, 0.5),
        })

        local costItemData = v.type == "refresh" and (self.refreshCostData or self.costData) or self.costData
        local rd = G_addItem(node_gem, self.layerNum + 1, ccp(0, 0), 50, costItemData, {isNoBg = true, isShowNum = false, callFun = nil, anchorCcp = ccp(0,0.5)})
        local gemSp = G_addSp(node_gem, ccp(0, 0), "IconGold.png", {anchorCcp = ccp(0,0.5), scale = 1})
        local preLb = G_addLb(node_gem, ccp(0, 0), "0", G_getLS(20,20), {anchorCcp = ccp(0,0.5), fColor = G_ColorRed})
        local preLine = G_addLb(preLb, ccp(G_getW(preLb) * 0.6, G_getH(preLb) * 0.6), "-", G_getLS(20, 18), {fColor = G_ColorRed, scaleY = 1.3, anchorCcp = ccp(0.5, 0.5)})
        preLb:setVisible(false)
        preLine:setVisible(false)
        local ctLb = G_addLb(node_gem, ccp(0, 0), "0", G_getLS(20,20), {anchorCcp = ccp(0,0.5)})

        node_gem:setContentSize(CCSizeMake(1, 1))
        node_gem:setPositionX(G_getW(oneBtn) * 0.5)
        node_gem:setAnchorPoint(ccp(0.5, 0.5))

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
            gemScale = gemSp:getScale(),
            btnScale = oneBtn:getScale(),
            nodeScale = node_gem:getScale(),
            nodePosX = node_gem:getPositionX(),
            nodePosY = node_gem:getPositionY(),
        }
    end

    local openNeedNum = tonumber(self.costData and self.costData.num or 0) or 0
    local btnBottomY = polishBtnY 
    self.openTipsLb = G_addWrapLb(self.bottomNodeLayer, ccp(G_SW * 0.5, btnBottomY), getlocal("ac_ccmz_cz_tips2", {openNeedNum}), G_getLS(18,16), G_SW - 20, {anchorCcp = ccp(0.5,1), lbType = "center", fColor = ccc3(255,153,102), childNum = 2, lbTypeV = "center"})

    --抽奖记录
    local function recordFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acCcmzVoApi:showLogSD(self.layerNum + 1,self)
        -- local function callback(fn,data)
        --     local ret,sData = base:checkServerData(data)
        --     if ret == true then
        --         if sData.data then
        --             if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
        --                 require "luascript/script/game/scene/gamedialog/activityAndNote/qbqq/acQbqqLogSD"
        --                 local td=acQbqqLogSD:new()
        --                 local params = {cellTitle = "ac_mmpy_logTitle",layerNum=self.layerNum + 1, parent=self, titleStr=getlocal("ac_xnqf_lb5"), width=530, height=650, logList=sData.data.log}
        --                 td:init(params)
        --             end
        --         end
        --     end
        -- end
        -- socketHelper:ccmz_getlog(callback)
    end
    local recordBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(15, 180),"","adj_icon_record.png","adj_icon_record.png",recordFunc,{anchorCcp=ccp(0,0), touchNum=7,childNum = 2})

    --奖励预览
    local function tqFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acCcmzVoApi:showRewardDialog(self.layerNum)
    end
    local tqBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(G_SW- 15, 180),"","common_btn_reward.png","common_btn_reward.png",tqFunc,{anchorCcp=ccp(1,0), touchNum=7,childNum = 2})
    self:refreshBtnState()
    self:refreshBoxList()
end
