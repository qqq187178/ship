-- 天梯科技 选资源弹板
warTechSelectResourceSD=newSmallDialog:new()

function warTechSelectResourceSD:new(needExpProp, seletCallBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.needExpProp = needExpProp
    nc.expKey = needExpProp.key
    nc.needExpNum = needExpProp.num

    nc.seletCallBack = seletCallBack
    nc.selectTb = {}

    nc.sliderTb = {}
    nc.numLbTb = {}

	return nc
end

function warTechSelectResourceSD:disposeOther()
    self.selectTb = {}

end

-- 可以选择的资源的范围
function warTechSelectResourceSD:getResRange()
    local resTb = {}
    local sortTb = {r4=1, gold=2}
    for k, v in pairs(self.exchangeCfg) do
        local hasNum = playerVoApi:getResByType(k)
        local minNum = self.exchangeCfg[k].needNums
        if hasNum >= minNum then
            table.insert(resTb, {k, sortTb[k] or 1})
        end
    end

    --按sortId排序
    local sortTb=function(a,b)
        return a[2]<b[2]
    end
    table.sort(resTb,sortTb)

    return resTb
end

function warTechSelectResourceSD:initContent()
    self.exchangeCfg = warTechVoApi:getExchangeCfg(self.expKey)

    -- 描述
    self.topDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-60), getlocal("warTech_lb_selectDesc2"), G_getLS(20,18), self.dialogWidth - 20, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="center"})

    -- 船的展示
    self.resTb = self:getResRange() -- 可以以选择的船的范围
    self:addResContent()

    -- 当前选中的船可兑换的exp值
    local curAddExp = self:getAddExp()
    self.expNumLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, 96), getlocal("warTech_lb_exchange", {curAddExp, self.needExpNum}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.expNumLb:setColor(curAddExp >= self.needExpNum and G_ColorWhite or G_ColorRed)

    -- 选择按钮
    local function sureHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local curAddExp = self:getAddExp()
        if curAddExp < self.needExpNum then
            G_showTipsDialog(getlocal("warTech_lb_tipsExpNotEnough"))
            do return end
        end

        if self.seletCallBack then
            self.seletCallBack(self.selectTb)
        end
        self:close()
    end

    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 55), getlocal("ac_zzft_lb_btnSelect"), G_UI_Btn4, G_UI_Btn4, sureHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=9})
end

-- 计算当前增加的exp值
function warTechSelectResourceSD:getAddExp()
    local addExp = 0
    for k,v in pairs(self.selectTb) do
        -- 兑换比例
        local cfgEach = self.exchangeCfg[k]
        local eachAdd = cfgEach.getNums * (v/cfgEach.needNums)
        addExp = addExp + eachAdd
    end
    return addExp
end

--设置对话框里的tableView
function warTechSelectResourceSD:addResContent()
    local tvY = 110
    local tvH = self.dialogHeight - tvY - 95

    self.cellWidth = self.dialogWidth
    self.cellHeight = 130
    self.cellNum = SizeOfTable(self.resTb)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, tvH), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(ccp(0, tvY))
    self.bgLayer:addChild(self.tv, 2)
    self.tv:setMaxDisToBottomOrTop(80)
    
    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0,tvY+tvH), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=0, layerNum=self.layerNum, callFun=function()end, touchNum=6, opacity=0})
    G_addScale9Sp(self.bgLayer, ccp(0,tvY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=0, layerNum=self.layerNum, callFun=function()end, touchNum=6, opacity=0})
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function warTechSelectResourceSD:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx+1

        -- 背景
        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-15, self.cellHeight - 10), {anchorCcp=ccp(0.5, 1), childNum=1})
        
        local resData = self.resTb[cellIdx]
        local resKey = resData[1]
        -- 资源图标
        local pData = {u={}}
        pData.u[resKey] = 1
        local pInfo = FormatItem(pData)[1]
        local iconW=100

        local resIcon=G_getItemIcon(pInfo,iconW,true,self.layerNum)
        resIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        resIcon:setPosition(ccp(60, G_getH(cellBg)/2))
        cellBg:addChild(resIcon, 2)

        local iconBg = G_addSp(cellBg, ccp(resIcon:getPositionX(), resIcon:getPositionY()), "iconBg_blue.png", {anchorCcp = ccp(0.5, 0.5), childNum = 1})

        -- 兑换比例
        local minCostNum = self.exchangeCfg[resKey].needNums
        local getNums = self.exchangeCfg[resKey].getNums
        local exchangeRate = G_addLb(cellBg, ccp(resIcon:getPositionX()+iconW/2+15, G_getH(cellBg)-35), getlocal("warTech_lb_exchangeRate2", {pInfo.name, FormatNumber(minCostNum), getNums}), 20, {anchorCcp=ccp(0, 0.5), childNum=2})


        local hasNum = playerVoApi:getResByType(resKey) -- 资源拥有数量
        -- 选中数量
        local function touchNumBg(object, name, tag)
        end
        local contentBg = G_addScale9Sp(cellBg, ccp(G_getW(cellBg)-65, G_getH(cellBg)-30), "newUI_numBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(110, 34), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        self.numLbTb[cellIdx] = G_addLb(contentBg, getCenterPoint(contentBg), getlocal("ac_redbagback_lb3", {0, FormatNumber(hasNum)}), 18, {anchorCcp=ccp(0.5, 0.5)})

        -- 滑动条
        local function resetSliderValue(valueNum)
            if valueNum and valueNum >= 0 and self.sliderTb[cellIdx] then
                self.sliderTb[cellIdx]:setValue(valueNum)
            end
        end

        local function sliderTouch(handler, object)
            local maxExchangeNum = self:countMaxCost(resKey)

            local valueNum = tonumber(string.format("%.2f", object:getValue()))
            local count = math.floor(math.ceil(valueNum)/minCostNum) * minCostNum -- 处理成整数倍
            count = math.min(maxExchangeNum, count)
            
            self.selectTb[resKey] = count
            
            local numLb = self.numLbTb[cellIdx]
            if numLb and tolua.cast(numLb, "CCLabelTTF") then
                numLb:setString(getlocal("ac_redbagback_lb3", {FormatNumber(count), FormatNumber(hasNum)}))
            end

            if self.expNumLb then
                local curAddExp = self:getAddExp()
                self.expNumLb:setString(getlocal("warTech_lb_exchange", {curAddExp, self.needExpNum}))
                self.expNumLb:setColor(curAddExp >= self.needExpNum and G_ColorWhite or G_ColorRed)
            end
                
        end
        local slider, sliderLb, numBkg=G_GetSlider(cellBg, self.layerNum, 7, ccp(275, 25), 1, 1, sliderTouch, {barPic="newUI_pro2.png", bgPic="newUI_proBkg2.png", scaleX=0.8, scaleY=0.8, multiNum=minCostNum})
        slider:setMinimumValue(0)
        slider:setValue(0)
        numBkg:setVisible(false)
        self.sliderTb[cellIdx] = slider



        -- 当前已经选择兑换的经验
        local maxExchangeNum = self:countMaxCost(resKey)

        if minCostNum >= hasNum then
            slider:setMaximumValue(0)
        else
            slider:setMaximumValue(maxExchangeNum)
        end

        -- 最大按钮
        local function selectMax(tag, obj)
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local resData = self.resTb[tag]
            local resKey = resData[1]
            local hasNum = playerVoApi:getResByType(resKey)

            local minCostNum = self.exchangeCfg[resKey].needNums
            local getNums = self.exchangeCfg[resKey].getNums

            local maxSelectNum = self:countMaxCost(resKey)
            if self.sliderTb[tag] then
                self.sliderTb[tag]:setValue(maxSelectNum)
            end

            self.selectTb[resKey] = maxSelectNum

            if self.expNumLb then
                local curAddExp = self:getAddExp()
                self.expNumLb:setString(getlocal("warTech_lb_exchange", {curAddExp, self.needExpNum}))
                self.expNumLb:setColor(curAddExp >= self.needExpNum and G_ColorWhite or G_ColorRed)
            end
        end
    
        local btnMax = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg) - 50, 25), getlocal("prop_use_max_num"), "newUI_btn16.png", "newUI_btn16.png", selectMax, {anchorCcp=ccp(0.5, 0.5), touchNum=7, tag=cellIdx, lbTag=111, fsize=G_getLS(20, 18)})
        local btnLb = tolua.cast(btnMax:getChildByTag(111),"CCLabelTTF")
        btnLb:setColor(ccc3(0, 0, 0))

        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

-- 获取某种资源当前需要消耗的最大数量
function warTechSelectResourceSD:countMaxCost(resKey)
    local otherAddNum = 0
    for k, v in pairs(self.selectTb) do
        -- 兑换比例
        if k ~= resKey then
            local cfgEach = self.exchangeCfg[k]
            local eachAdd = cfgEach.getNums * (v/cfgEach.needNums)
            otherAddNum = otherAddNum + eachAdd
        end
    end

    local leftNeedExp = math.max(0, self.needExpNum - otherAddNum)

    local hasNum = playerVoApi:getResByType(resKey) -- 资源拥有数量
    local minCostNum = self.exchangeCfg[resKey].needNums
    local getNums = self.exchangeCfg[resKey].getNums

    local maxCost = math.min(math.floor(hasNum/minCostNum)*minCostNum, leftNeedExp*minCostNum/getNums)
    return maxCost
end