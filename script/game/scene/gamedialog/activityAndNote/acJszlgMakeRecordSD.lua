-- 军事展览馆 活动主界面进去的组装记录
acJszlgMakeRecordSD=newSmallDialog:new()

function acJszlgMakeRecordSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acJszlgMakeRecordSD:initContent()

    -- 一行描述
    local lbY = 20
    local botDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, lbY), getlocal("activity_xinchunhongbao_repordMax",{10}), G_getLS(20, 18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0),lbType="center"})

    self.showTb = {}
    if self.dataTb and self.dataTb.recordList then
        self.showTb = self.dataTb.recordList
    end

    self.noDataLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.noDataLb:setVisible(SizeOfTable(self.showTb) <= 0)

    -- tableView
    local topH = 50
    local tvY = botDescLb:getPositionY() + G_getH(botDescLb) + 10
    local tvH = self.dialogHeight - topH - tvY
	self.cellHight = 130

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 1)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvH+tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})

end


function acJszlgMakeRecordSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return #self.showTb
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth, self.cellHight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local recordIndex = idx + 1

        local recordInfo = self.showTb[recordIndex]
        local weaponId = recordInfo[2]
        local wCfg = acJszlgVoApi:getWeaponCfg(weaponId)

        local iconBeginX = 195
        local weaponName = acJszlgVoApi:getWeaponName(weaponId)
        local weaponpIconPic = acJszlgVoApi:getWeaponIconStr(weaponId)
        local scaleValue = 0.3
        local quality = wCfg.quality
        local isFirst = false -- 是不是首次获得
        if recordInfo[3] and recordInfo[3][1] and next(recordInfo[3][1]) ~= nil then
            isFirst = true
        end

        -- 背景
        local bkgStr = "ac_jszlg_lockBg.png"
        local cellBkg = G_addSp(cell, ccp(self.dialogWidth/2, self.cellHight), bkgStr, {anchorCcp=ccp(0.5, 1), childNum=1})

        -- 描述
        local titleStr = getlocal("ac_jszlg_lb_recordDesc", {weaponName})
        G_addWrapLb(cellBkg, ccp(10, G_getH(cellBkg)-5), titleStr, G_getLS(20, 14), G_getW(cellBkg)-10, {anchorCcp=ccp(0, 1),lbType="left"})

        -- 武器图标底
        local weaponIconBg = G_addSp(cellBkg, ccp(0, 0), "ac_jszlg_weaponBg"..quality..".png", {anchorCcp=ccp(0, 0), childNum=1})

        -- 武器图标
        local weaponIcon = G_addSp(weaponIconBg, getCenterPoint(weaponIconBg), weaponpIconPic, {anchorCcp=ccp(0.5, 0.5),childNum=1, scale=scaleValue})

        -- 首次获得的奖励
        local iconSize = 70
        local iconInterval = 10
        local iconY = iconSize/2 + 10
        if isFirst == true then
            local rewardInfo = FormatItem(wCfg.firstR, nil, true)
            for i = 1, SizeOfTable(rewardInfo), 1 do
                local itemInfo = rewardInfo[i]
                local itemIcon, iconScale = G_getItemIcon(itemInfo, iconSize, true, self.layerNum)
                -- 图标
                itemIcon:setAnchorPoint(ccp(0, 0.5))
                itemIcon:setPosition(ccp(iconBeginX, iconY))
                itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
                cellBkg:addChild(itemIcon,1)
                if itemInfo.type=="p" then
                    G_showPropDetail2(itemInfo.key,itemIcon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum - 1) * 20 - 4)
                end
    
                -- 数量
                local itemNumLb = G_addLb(itemIcon, ccp(G_getW(itemIcon) - 5, 5), "x"..itemInfo.num, 20/iconScale, {anchorCcp=ccp(1, 0), childNum=1})
                
                -- 首次的标志
                local firstLbBg = G_addSp(cellBkg, ccp(iconBeginX+iconSize/2, iconY+iconSize/2), "ac_jszlg_firstGet.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
                local firstLb = G_addWrapLb(firstLbBg, getCenterPoint(firstLbBg), getlocal("first_join_all_title1"), G_getLS(20, 12), iconSize-10, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=1})
    
                iconBeginX = iconBeginX + (iconSize + iconInterval)
            end    
        end

        -- 常规奖励
        local commonR = FormatItem(wCfg.r, nil, true)
        for i = 1, SizeOfTable(commonR), 1 do
            local itemInfo = commonR[i]
            local itemIcon, iconScale = G_getItemIcon(itemInfo, iconSize, true, self.layerNum)
            -- 图标
            itemIcon:setAnchorPoint(ccp(0, 0.5))
            itemIcon:setPosition(ccp(iconBeginX, iconY))
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            cellBkg:addChild(itemIcon,1)
            if itemInfo.type=="p" then
                G_showPropDetail2(itemInfo.key,itemIcon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum - 1) * 20 - 4)
            end

            -- 数量
            local itemNumLb = G_addLb(itemIcon, ccp(G_getW(itemIcon) - 5, 5), "x"..itemInfo.num, 20/iconScale, {anchorCcp=ccp(1, 0), childNum=1})
            iconBeginX = iconBeginX + (iconSize + iconInterval)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acJszlgMakeRecordSD:dispose()
    self.layerNum = nil
    self.allTabNum = nil
	self.cellHight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
