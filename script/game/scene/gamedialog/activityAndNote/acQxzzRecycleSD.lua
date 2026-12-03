acQxzzRecycleSD=newSmallDialog:new()

function acQxzzRecycleSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.cellHeightTb = {}
    nc.selectNumTb = {}  -- 每个零件选择的回收数量
    nc.sliderTb = {}     -- 滑动条引用
    nc.numLbTb = {}      -- 数量标签引用
    nc.totalScore = 0    -- 总积分
    
	return nc
end

function acQxzzRecycleSD:initOtherParams(params)

end

function acQxzzRecycleSD:initContent()
    self:getRankList()

    -- 底部区域高度
    local bottomH = 110
    local tvY = bottomH
    local tvH = self.dialogHeight - 55 - tvY

    local function callBack(...)
        return self:eventHandler(...)
    end

    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0, tvY))
    self.bgLayer:addChild(self.tv)

    -- 防止点穿
    local touchBlockTop = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY + tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

    -- 底部：积分显示和回收按钮
    self:initBottomArea()
end

function acQxzzRecycleSD:initBottomArea()
    -- 积分数值标签
    self.totalScoreLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, 101), getlocal("ac_qxzz_hs_score",{0}), G_getLS(18, 16), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(204, 153, 102)})

    -- 回收按钮
    local function onRecycleClick()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:doRecycle()
    end
    local recycleBtn = GetButtonItem6("newUI_btn4.png", onRecycleClick, getlocal("ac_qxzz_btn_hs"), G_getLS(22, 18))
    recycleBtn:setAnchorPoint(ccp(0.5, 0))
    recycleBtn:setPosition(self.dialogWidth/2, 30)
    local menu = CCMenu:createWithItem(recycleBtn)
    menu:setPosition(0, 0)
    menu:setTouchPriority(-(self.layerNum-1)*20-8)
    self.bgLayer:addChild(menu, 3)
end

function acQxzzRecycleSD:getRankList()
    self.recList = acQxzzVoApi:getRecycleList()
    -- 初始化选择数量
    self.selectNumTb = {}
    for i, data in ipairs(self.recList) do
        self.selectNumTb[data.key] = 0
    end
end

function acQxzzRecycleSD:eventHandler(handler,fn,idx,cel)
    local rankList = self.recList
    if fn=="numberOfCellsInTableView" then
        if rankList == nil or next(rankList) == nil then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.dialogWidth, 127)
    elseif fn=="tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local index = idx + 1
        local data = rankList[index]
        if data then
            self:createCell(cell, data, index)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded" then

    end
end

function acQxzzRecycleSD:createCell(cell, data, index)
    local cellW = self.dialogWidth
    local cellH = 127

    -- 行背景
    local cellBg = CCSprite:createWithSpriteFrameName("ac_qxzz_hslb_f.png")
    cellBg:setAnchorPoint(ccp(0.5, 0.5))
    cellBg:setPosition(cellW/2, cellH/2 + 3)
    cell:addChild(cellBg, 1)

    local bgW = cellBg:getContentSize().width
    local bgH = cellBg:getContentSize().height

    -- 零件图标
    local iconSp = G_addItem(cellBg,self.layerNum,ccp(58, bgH - 9), 80,data.rd,{anchorCcp=ccp(0.5,1), childNum=2})

    -- 拥有数量标签
    local ownLb = G_addLb(cellBg, ccp(G_getPx(iconSp), 18), getlocal("ac_qxzz_hs_own") .. data.num, G_getLS(18, 16), {anchorCcp=ccp(0.5, 0.5)})

    -- 单个积分标签
    -- local scoreLb = G_addLb(cellBg, ccp(110, bgH/2 - 5), getlocal("ac_qxzz_hs_unit_score") .. data.score, G_getLS(16, 14), {anchorCcp=ccp(0, 0.5), fColor=ccc3(180, 180, 180)})

    -- 滑动条区域
    self:createSlider(cellBg, data, index, bgW, bgH)
end

function acQxzzRecycleSD:createSlider(cellBg, data, index, bgW, bgH)
    local sliderCenterX = 189 + 140
    local sliderY = bgH/2 + 7

    local key = data.key
    local maxNum = data.num
    local minNum = 0

    -- 滑动条回调
    local function sliderTouch(handler, object)
        if self.sliderTb[key] then
            local curVal = math.floor(self.sliderTb[key]:getValue())
            self.selectNumTb[key] = curVal
            if self.numLbTb[key] then
                self.numLbTb[key]:setString(curVal .. "/" .. maxNum)
            end
            self:updateTotalScore()
        end
    end

    -- 创建滑动条
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg3.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro33.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg, spPr, spPr1, sliderTouch)
    slider:setTouchPriority(-(self.layerNum+1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(minNum)
    slider:setMaximumValue(maxNum)
    slider:setValue(minNum)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(sliderCenterX, sliderY)
    cellBg:addChild(slider, 3)
    self.sliderTb[key] = slider

    -- 加号按钮
    local function touchAdd()
        if self.sliderTb[key] then
            local curVal = self.sliderTb[key]:getValue()
            if curVal + 1 <= maxNum then
                self.sliderTb[key]:setValue(curVal + 1)
            end
        end
    end
    local addSp = LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png", touchAdd)
    addSp:setAnchorPoint(ccp(0, 0.5))
    addSp:setPosition(sliderCenterX + 10 + 140, sliderY + 2)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)
    cellBg:addChild(addSp, 3)

    -- 减号按钮
    local function touchMinus()
        if self.sliderTb[key] then
            local curVal = self.sliderTb[key]:getValue()
            if curVal - 1 >= minNum then
                self.sliderTb[key]:setValue(curVal - 1)
            end
        end
    end
    local minusSp = LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png", touchMinus)
    minusSp:setAnchorPoint(ccp(1, 0.5))
    minusSp:setPosition(sliderCenterX - 20 - 140, sliderY + 2)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)
    cellBg:addChild(minusSp, 3)

    -- 数量显示背景
    -- local numBg = G_addScale9Sp(cellBg, ccp(sliderCenterX, bgH/2 + 20), "newUI_lbBkg.png", CCRect(40,10,2,2), CCSizeMake(120, 30), {anchorCcp=ccp(0.5, 0.5), childNum=3})

    -- 数量标签
    local numLb = GetTTFLabel("0/" .. maxNum, 18)
    numLb:setAnchorPoint(ccp(0, 0.5))
    numLb:setPosition(189, 38)
    cellBg:addChild(numLb, 2)
    self.numLbTb[key] = numLb
end

function acQxzzRecycleSD:updateTotalScore()
    local totalScore = 0
    for i, data in ipairs(self.recList) do
        local selectNum = self.selectNumTb[data.key] or 0
        totalScore = totalScore + selectNum * data.score
    end

    self.totalScore = totalScore
    
    if self.totalScoreLb then
        self.totalScoreLb:setString(getlocal("ac_qxzz_hs_score",{totalScore}))
    end
end

function acQxzzRecycleSD:doRecycle()
    -- 构建回收参数
    local itb = {}
    local hasSelect = false
    for i, data in ipairs(self.recList) do
        local selectNum = self.selectNumTb[data.key] or 0
        if selectNum > 0 then
            itb[data.key] = tonumber(selectNum)
            hasSelect = true
        end
    end

    if hasSelect == false then
        G_showTipsDialog(getlocal("ac_qxzz_hs_noselect"))
        do return end
    end

    -- 调用后端接口
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            acQxzzVoApi:updateData(sData.data.qxzz)
            local scoreStr = tostring(self.totalScore)
            G_showTipsDialog(getlocal("ac_qxzz_hs_success",{scoreStr}))
            if self.dataTb.callback then
                self.dataTb.callback()
            end
            self:close()
        end
    end
    socketHelper:qxzz_recycle(callback, itb)
end

function acQxzzRecycleSD:dispose()
    self.sliderTb = {}
    self.numLbTb = {}
    self.selectNumTb = {}
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end