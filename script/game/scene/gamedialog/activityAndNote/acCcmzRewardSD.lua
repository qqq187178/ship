-- 沉船秘藏 奖励预览弹板
acCcmzRewardSD = newSmallDialog:new()

function acCcmzRewardSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    nc.cellH = 244
    nc.bgH = 240
    nc.previewList = {}
    nc.useTzjhRes = false

    return nc
end

function acCcmzRewardSD:initOtherParams(params)
    local cfg = acCcmzVoApi:getAcCfg() or {}
    local boxRate = cfg.boxRate or {}
    local orderTb = {3, 2, 1} -- 高级到低级
    self.previewList = {}

    for idx, boxIdx in ipairs(orderTb) do
        local rewardCfg = cfg["bp" .. boxIdx]
        local rewards = FormatItem(rewardCfg, nil, true) or {}
        local rate = tonumber(boxRate[boxIdx]) or 0
        local titleStr = getlocal("ac_ccmz_rd_title" .. idx)
        table.insert(self.previewList, {boxIdx = boxIdx, rewards = rewards, rate = rate, title = titleStr})
    end
end

function acCcmzRewardSD:initContent()
    G_ap("public/acTzjh/acTzjhImages")
    self.useTzjhRes = true

    local tvY = 20
    local tvH = self.dialogHeight - 50 - tvY

    local function callBack(...)
        return self:eventHandler(...)
    end

    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(0, tvY))
    self.bgLayer:addChild(self.tv)

    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth / 2, tvY + tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp = ccp(0.5, 0), childNum = 1, layerNum = self.layerNum, opacity = 0, touchNum = 7})
    G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth / 2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp = ccp(0.5, 1), childNum = 1, layerNum = self.layerNum, opacity = 0, touchNum = 7})
end

function acCcmzRewardSD:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return #self.previewList
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.dialogWidth, self.cellH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local data = self.previewList[idx + 1]
        if data == nil then
            return cell
        end

        local rBg = G_addScale9Sp(cell, ccp(self.dialogWidth / 2, self.cellH), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth - 10, self.bgH), {anchorCcp = ccp(0.5, 1)})
        local titleBg = G_addSp(rBg, ccp(G_getW(rBg) / 2, self.bgH), "newUI_titleBkg3.png", {anchorCcp = ccp(0.5, 1), childNum = 1})
        G_addLb(titleBg, getCenterPoint(titleBg), data.title, G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5), childNum = 1})
        G_addWrapLb(rBg, ccp(G_getW(rBg) / 2, self.bgH - 48), getlocal("ac_cszx_sjhdyxjl"), G_getLS(20, 18), G_getW(rBg) - 10, {anchorCcp = ccp(0.5, 0.5), lbType = "center", lbTypeV = "center", childNum = 1, fColor = ccc3(227, 139, 105)})

        -- 左侧宝箱图标与概率
        local boxBg = G_addSp(rBg, ccp(0, 105), "ac_tzjh_boxBg.png", {anchorCcp = ccp(0, 0.5), childNum = 1, noTouch = true})
        local boxSp = G_addSp(boxBg, ccp(93, G_getH(boxBg) / 2), "ac_ccmz_yl_box" .. data.boxIdx .. ".png", {anchorCcp = ccp(0.5, 0.5), childNum = 1, noTouch = true})
        local rateBg = G_addSp(boxSp, ccp(G_getW(boxSp) / 2, 5), "ac_tzjh_titleBg2.png", {anchorCcp = ccp(0.5, 1), childNum = 1, noTouch = true})
        local rateValue = data.rate * 100
        if math.floor(rateValue) == rateValue then
            rateValue = math.floor(rateValue)
        end
        G_addLb(rateBg, getCenterPoint(rateBg), getlocal("ac_ghost_lb3", {rateValue}), G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5), childNum = 1})

        -- 奖励列表
        local iconW = 60
        local iconNum = 4
        for k, v in ipairs(data.rewards) do
            local iconX = 253 + ((k % iconNum == 0 and iconNum or (k % iconNum)) - 1) * (iconW + 14)
            local iconY = self.bgH - 100 - (math.ceil(k / iconNum) - 1) * (iconW + 14)
            G_addItem(rBg, self.layerNum, ccp(iconX, iconY), iconW, v, {isShowNum = true, anchorCcp = ccp(0.5, 0.5), childNum = 2, showFdj = true, touchNum = 3, numSize = 17})
        end

        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acCcmzRewardSD:dispose()
    if self.useTzjhRes == true then
        G_rp("public/acTzjh/acTzjhImages")
        self.useTzjhRes = false
    end
    self.previewList = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
