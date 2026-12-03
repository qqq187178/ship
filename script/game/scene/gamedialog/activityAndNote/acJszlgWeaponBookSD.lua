-- 军事展览馆 武器图鉴
acJszlgWeaponBookSD=newSmallDialog:new()

function acJszlgWeaponBookSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acJszlgWeaponBookSD:initContent()
    self.allTabs = nil -- 页签1 普通武器  页签2 彩蛋武器
    self.selectedTabIndex = 1
	self.tv = nil

	local tabArr = self.dataTb.tabArr
	-- 页签按钮
	self:initTabBtn(tabArr)
end

function acJszlgWeaponBookSD:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

	local btnW1=(self.dialogWidth - 20)/tabNum - 10
	local midW1=10
	local sx=G_getCenterSx(self.dialogWidth, btnW1, tabNum, midW1)
	local tabPosY = self.dialogHeight - 50
	for k,v in pairs(tabArr) do
		local btnX = sx + (k-1)*(btnW1 + midW1)
		local function tabClick()
			return self:tabClick(k)
		end
		local picName,picNameDown = "ac_jszlg_tabBtn.png", "ac_jszlg_tabBtnDown.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(tabClick)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
		tabBtn:addChild(tabBtnItem)
		tabBtnItem:setScaleX(btnW1/G_getW(tabBtnItem))
		tabBtnItem:setScaleY(60/G_getH(tabBtnItem))
		self.allTabs[k]=tabBtnItem

		local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(ccp(btnX,self.dialogHeight-76))
		self.bgLayer:addChild(lb, 3)
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 2)

	self:tabClick(self.selectedTabIndex)

    -- tableView
    local topH = 115
    local tvY = 20
    local tvH = self.dialogHeight - topH - tvY
    self.showTb = self:getWeaponList()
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


function acJszlgWeaponBookSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return #self.showTb
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth, self.cellHight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local weaponIndex = idx + 1

        local weaponInfo = self.showTb[weaponIndex]
        local wCfg = weaponInfo.cfg
        local isUnlock = weaponInfo.unlock
        local weaponId = weaponInfo.id
        local iconBeginX = 195
        local weaponName = acJszlgVoApi:getWeaponName(weaponId)
        local weaponpIconPic = acJszlgVoApi:getWeaponIconStr(weaponId)
        local scaleValue = 0.3

        -- 背景
        local bkgStr = "ac_jszlg_lockBg.png"
        if isUnlock == true then
            bkgStr = "ac_jszlg_unlcokBg.png"
        end

        if (self.selectedTabIndex == 2 and isUnlock == false) then
            weaponpIconPic = "ac_jszlg_unknown.png"
            scaleValue = 1
        end
        local cellBkg = G_addSp(cell, ccp(self.dialogWidth/2, self.cellHight), bkgStr, {anchorCcp=ccp(0.5, 1), childNum=1})

        -- 描述
        local taskTitleStr = getlocal("ac_jszlg_lb_weaponBookTitle", {weaponName})
        G_addWrapLb(cellBkg, ccp(10, G_getH(cellBkg)-5), taskTitleStr, G_getLS(20,16), G_getW(cellBkg)-20, {anchorCcp=ccp(0, 1), childNum=0, lbType="left"})

        -- 武器图标底
        local weaponIconBg = G_addSp(cellBkg, ccp(0, 0), "ac_jszlg_weaponBg"..self.selectedTabIndex..".png", {anchorCcp=ccp(0, 0), childNum=1})

        -- 武器图标
        local weaponIcon = G_addSp(weaponIconBg, getCenterPoint(weaponIconBg), weaponpIconPic, {anchorCcp=ccp(0.5, 0.5),childNum=1, scale=scaleValue})

        -- 首次获得的奖励
        local rewardInfo = FormatItem(wCfg.firstR, nil, true)
        local iconSize = 70
        local iconInterval = 10
        local iconY = iconSize/2 + 10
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
        -- 放大镜按钮
        local btnPic = "ac_jszlg_magnifier.png"
        if wCfg.quality == 2 then
            local acVo = acJszlgVoApi:getAcVo()
            local materialUnlockInfo = acVo.list[weaponId] or {}
            local unlockNum = 0
            for k, v in pairs(materialUnlockInfo) do
                if v ~= -1 then
                    unlockNum = unlockNum + 1
                end
            end
            if unlockNum >=1 then
                btnPic = "ac_jszlg_magnifier2.png"
            end
        end
        local btnStr = " "
        local function btnHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            -- 合成材料数量展示
            acJszlgVoApi:showWeaponFormulaSD(self.layerNum+1, weaponId)
        end
        local btnMirror = G_addBtn(weaponIconBg, self.layerNum, ccp(G_getW(weaponIconBg)-5, G_getH(weaponIconBg)-5), btnStr, btnPic, btnPic, btnHandler, {anchorCcp=ccp(1, 1), touchNum=4, childNum=2})
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acJszlgWeaponBookSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:refreshUI()
end

function acJszlgWeaponBookSD:refreshUI()
    self.showTb = self:getWeaponList()

	if self.tv ~= nil then
		self.tv:reloadData()
	end
end

function acJszlgWeaponBookSD:getWeaponList()
    local weaponList = acJszlgVoApi:getWeaponInfo(self.selectedTabIndex)
	return weaponList
end

function acJszlgWeaponBookSD:dispose()
    self.layerNum = nil
    self.allTabNum = nil
	self.cellHight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
