-- 活动 军事展览馆 图鉴界面点放大镜出来的合成记录
acJszlgBookRecordDialog=commonDialog:new()

function acJszlgBookRecordDialog:new(weaponId)
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self
    nc.weaponId=weaponId
    nc.makeRecord={}
    return nc
end

function acJszlgBookRecordDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    local vo = acJszlgVoApi:getAcVo()
	if vo and vo.list then
        self.makeRecord = vo.list[self.weaponId] or {}
    end

    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=touchFunc, opacity=180})
    self:initRecord()
end

-- 获取底图的高度
function acJszlgBookRecordDialog:getPanelHeight()
    local panelH = 198
    local isOneLine = true -- 是不是只显示顶上那行
    local weaponCfgInfo = acJszlgVoApi:getWeaponCfg(self.weaponId)

    if weaponCfgInfo.quality ~= 2 then -- 品质为2的武器只有一种组装配方
        if self.makeRecord and SizeOfTable(self.makeRecord) > 0 then -- 有组装成功的记录
            panelH = panelH + 40
            local eachLineH = 115
            panelH = panelH + SizeOfTable(self.makeRecord)*eachLineH
            isOneLine = false
        else
            isOneLine = true 
        end
    end

    return panelH, isOneLine
end

function acJszlgBookRecordDialog:initRecord()
    local panelH, isOneLine = self:getPanelHeight()
    local weaponCfgInfo = acJszlgVoApi:getWeaponCfg(self.weaponId)
    local needMaterialInfo = weaponCfgInfo and weaponCfgInfo.need or nil
    local propList = acJszlgVoApi:getAcCfg("acProp")
    local propInfo = FormatItem(propList, nil, true)
    local iconSize = 80
    local recordLen = SizeOfTable(self.makeRecord)

    local UIPanel=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH/2), "ac_jszlg_recordBg.png", CCRect(257, 170, 2, 2), CCSizeMake(514, math.min(655, panelH)), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=2})

    -- 标题
    local titleLb = G_addWrapLb(UIPanel, ccp(G_getW(UIPanel)/2,  G_getH(UIPanel)-40), getlocal("ac_jszlg_lb_discuss"), G_getLS(22,16), G_getW(UIPanel) - 40,{anchorCcp=ccp(0.5, 0.5),lbType="center",fColor=ccc3(221, 221, 221)})

    -- 最顶上的一行材料数量展示
    local iconX = G_getW(UIPanel)/2
    local iconY = G_getH(UIPanel) - 117
    -- 材料1
    local propIcon1, iconScale1=G_getItemIcon(propInfo[1], iconSize, true, self.layerNum)
    propIcon1:setAnchorPoint(ccp(0.5, 0.5))
    propIcon1:setPosition(ccp(iconX - 65, iconY))
    propIcon1:setTouchPriority(-(self.layerNum-1)*20-3)
    UIPanel:addChild(propIcon1,1)
    local numLb1 = G_addLb(propIcon1, ccp(G_getW(propIcon1)-5, 5), " ", 16/iconScale1, {anchorCcp=ccp(1, 0), childNum=2})

    -- 加号
    local spAdd = G_addSp(UIPanel, ccp(iconX, iconY), "ac_jszlg_plus.png", {anchorCcp=ccp(0.5, 0.5),childNum=1})

    -- 材料2
    local propIcon2,iconScale2=G_getItemIcon(propInfo[2], iconSize, true, self.layerNum)
    propIcon2:setAnchorPoint(ccp(0.5, 0.5))
    propIcon2:setPosition(ccp(iconX+65, iconY))
    propIcon2:setTouchPriority(-(self.layerNum-1)*20-3)
    UIPanel:addChild(propIcon2,1)
    local numLb2 = G_addLb(propIcon2, ccp(G_getW(propIcon2)-5, 5), " ", 16/iconScale2, {anchorCcp=ccp(1, 0), childNum=2})

    if weaponCfgInfo.quality == 1 then
        numLb1:setString("???")
        numLb2:setString("???")
    elseif weaponCfgInfo.quality == 2 then
        if self.makeRecord[1] then
            if self.makeRecord[1] == -1 then
                numLb1:setString("???")
            else
                numLb1:setString("x"..self.makeRecord[1])
            end
        end
        if self.makeRecord[2] then
            if self.makeRecord[2] == -1 then
                numLb2:setString("???")
            else
                numLb2:setString("x"..self.makeRecord[2])
            end
        end
    end
    if (weaponCfgInfo.quality == 2) or (weaponCfgInfo.quality == 1 and recordLen == 0) then
        do return end
    end
    local subTitleBg = G_addSp(UIPanel, ccp(iconX, G_getH(UIPanel)-200), "ac_jszlg_titleBg2.png", {anchorCcp=ccp(0.5, 0.5),childNum=3})
    local subTitleLb = G_addLb(subTitleBg, getCenterPoint(subTitleBg), getlocal("ac_jszlg_lb_record"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=4})

    if recordLen <= 4 then
        local beginY = G_getH(UIPanel)-278
        for i = 1, recordLen, 1 do
            local recordInfo = self.makeRecord[i]

            -- 材料1
            local propIcon1, iconScale1=G_getItemIcon(propInfo[1], iconSize, true, self.layerNum)
            propIcon1:setAnchorPoint(ccp(0.5, 0.5))
            propIcon1:setPosition(ccp(iconX - 65, beginY))
            propIcon1:setTouchPriority(-(self.layerNum-1)*20-3)
            UIPanel:addChild(propIcon1,1)
            local numLb1 = G_addLb(propIcon1, ccp(G_getW(propIcon1)-5, 5), "x"..recordInfo[1], 16/iconScale1, {anchorCcp=ccp(1, 0), childNum=2})

            -- 加号
            local spAdd = G_addSp(UIPanel, ccp(iconX, beginY), "ac_jszlg_plus.png", {anchorCcp=ccp(0.5, 0.5),childNum=1})

            -- 材料2
            local propIcon2,iconScale2=G_getItemIcon(propInfo[2], iconSize, true, self.layerNum)
            propIcon2:setAnchorPoint(ccp(0.5, 0.5))
            propIcon2:setPosition(ccp(iconX+65, beginY))
            propIcon2:setTouchPriority(-(self.layerNum-1)*20-3)
            UIPanel:addChild(propIcon2,1)
            local numLb2 = G_addLb(propIcon2, ccp(G_getW(propIcon2)-5, 5), "x"..recordInfo[2], 16/iconScale2, {anchorCcp=ccp(1, 0), childNum=2})

            -- 分割线
            local lineSp = G_addSp(UIPanel, ccp(iconX, beginY - 50), "ac_jszlg_splitLine2.png", {anchorCcp=ccp(0.5, 0.5),childNum=1})
            
            beginY = beginY - 115
        end
    else
        local tvY = 20
        local tvH = math.min(panelH - 220 - tvY, 410)

        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_getW(UIPanel), tvH), nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.tv:setAnchorPoint(ccp(0, 0))
        self.tv:setPosition(ccp(0, tvY))
        self.tv:setMaxDisToBottomOrTop(120)
        UIPanel:addChild(self.tv, 2)
    end
end

function acJszlgBookRecordDialog:eventHandler(handler,fn,idx,cel)
    local cellHeight = 115
    local cellWidth = 514
    if fn=="numberOfCellsInTableView" then
        return #self.makeRecord
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local recordIndex = idx+1
        local recordData = self.makeRecord[recordIndex]
        local propList = acJszlgVoApi:getAcCfg("acProp")
        local propInfo = FormatItem(propList, nil, true)
        local iconSize = 80
        local iconX = cellWidth/2
        local iconY = 52

        -- 材料1
        local propIcon1, iconScale1=G_getItemIcon(propInfo[1], iconSize, true, self.layerNum)
        propIcon1:setAnchorPoint(ccp(0.5, 0.5))
        propIcon1:setPosition(ccp(iconX - 65, iconY))
        propIcon1:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(propIcon1,1)
        local numLb1 = G_addLb(propIcon1, ccp(G_getW(propIcon1)-5, 5), "x"..recordData[1], 16/iconScale1, {anchorCcp=ccp(1, 0), childNum=2})

        -- 加号
        local spAdd = G_addSp(cell, ccp(iconX, iconY), "ac_jszlg_plus.png", {anchorCcp=ccp(0.5, 0.5),childNum=1})

        -- 材料2
        local propIcon2,iconScale2=G_getItemIcon(propInfo[2], iconSize, true, self.layerNum)
        propIcon2:setAnchorPoint(ccp(0.5, 0.5))
        propIcon2:setPosition(ccp(iconX+65, iconY))
        propIcon2:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(propIcon2,1)
        local numLb2 = G_addLb(propIcon2, ccp(G_getW(propIcon2)-5, 5), "x"..recordData[2], 16/iconScale2, {anchorCcp=ccp(1, 0), childNum=2})

        -- 分割线
        local lineSp = G_addSp(cell, ccp(iconX, iconY - 50), "ac_jszlg_splitLine2.png", {anchorCcp=ccp(0.5, 0.5),childNum=1})
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acJszlgBookRecordDialog:tick()
    local vo=acJszlgVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then
        self:close()
        do return end
    end
end

function acJszlgBookRecordDialog:dispose()
    G_rj("public/acJszlg/ac_jszlg_bkg3.png")
    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end