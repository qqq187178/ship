acQdzlShowRwdSD=newSmallDialog:new()

function acQdzlShowRwdSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acQdzlShowRwdSD:disposeOther()
    if self.operateCallBack then
        self.operateCallBack()
    end
    self.layerNum = nil
    self.allTabNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end

function acQdzlShowRwdSD:initOtherParams(params)
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function acQdzlShowRwdSD:initContent()
    local vo = acQdzlVoApi:getAcVo()
    local cfg = acQdzlVoApi:getCfg()

    self.allTabs = nil -- 页签1 普通武器  页签2 彩蛋武器
    self.selectedTabIndex = 1
    self.rowNum = 5
	self.tv = nil

	local tabArr = {getlocal("acQdzl_rType1"),getlocal("acQdzl_rType2"),getlocal("acQdzl_rType3")}
    if vo.cfgVersion == 2 then
        table.insert(tabArr, getlocal("acQdzl_rType4"))
    end
	-- 页签按钮
	self:initTabBtn(tabArr)
end

function acQdzlShowRwdSD:initTabBtn(tabArr)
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
		local picName,picNameDown = "acQdzl_tab1X.png", "acQdzl_tab1.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(tabClick)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
		tabBtn:addChild(tabBtnItem)
		tabBtnItem:setScaleX(btnW1/G_getW(tabBtnItem))
		tabBtnItem:setScaleY(60/G_getH(tabBtnItem))
		self.allTabs[k]=tabBtnItem

		local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(btnW1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

function acQdzlShowRwdSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return 2
    elseif fn=="tableCellSizeForIndex" then
        local vo = acQdzlVoApi:getAcVo()
        local cfg = acQdzlVoApi:getCfg()
        local tmpSize
        self.itemW = 85
        self.itemS = 12
        local rwdTb1 = FormatItem(cfg["bigR"][self.selectedTabIndex])
        for k, v in pairs(FormatItem(cfg["rp"..self.selectedTabIndex])) do
            table.insert(rwdTb1,v)
        end
        local rwdTb2 = FormatItem(cfg["sp"..self.selectedTabIndex])
        self.cellHightTb = {}
        self.cellHightTb[1] = math.ceil(#rwdTb1 / self.rowNum) * (self.itemW + self.itemS) - self.itemS + 60
        self.cellHightTb[2] = math.ceil(#rwdTb2 / self.rowNum) * (self.itemW + self.itemS) - self.itemS + 60
        tmpSize = CCSizeMake(self.dialogWidth,self.cellHightTb[idx+1])
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acQdzlVoApi:getAcVo()
        local cfg = acQdzlVoApi:getCfg()

        -- 背景
        local cellBkg = G_addScale9Sp(cell, ccp(10, self.cellHightTb[idx+1]), "acQdzl_bg1.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-20, self.cellHightTb[idx+1]-4), {anchorCcp=ccp(0, 1)} )

        local titleBg = G_addSp(cellBkg, ccp(G_getW(cellBkg)/2, G_getH(cellBkg)), "acQdzl_bg2.png", {anchorCcp=ccp(0.5,1),childNum=1})
        G_addLb(titleBg, getCenterPoint(titleBg), getlocal("acQdzl_lb10_"..idx,{}), G_getLS(18,16), {anchorCcp=ccp(0.5,0.5), childNum=1})
        local rwdTb = cfg["bigR"][self.selectedTabIndex]
        if idx == 1 then
            rwdTb = cfg["sp"..self.selectedTabIndex]
        end
        -- 奖励展示
        local rewardInfo = FormatItem(rwdTb, nil, true)
        if idx == 0 then
            for k, v in pairs(FormatItem(cfg["rp"..self.selectedTabIndex], nil, true)) do
                table.insert(rewardInfo,v)
            end
        end
        local iconSize = self.itemW
        local iconInterval = self.itemS
        local iconY = G_getH(cellBkg) - 40
        local iconBeginX = 22
        local iconX = iconBeginX

        for i = 1, SizeOfTable(rewardInfo), 1 do
            local itemInfo = rewardInfo[i]
            -- 图标
            local itemIcon, iconScale = G_getItemIcon(itemInfo, iconSize, true, self.layerNum)
            itemIcon:setAnchorPoint(ccp(0, 1))
            itemIcon:setPosition(ccp(iconX, iconY))
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            cellBkg:addChild(itemIcon,1)
            if itemInfo.type=="p" then
                G_showPropDetail2(itemInfo.key,itemIcon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum - 1) * 20 - 4)
            end

            -- 数量
            local itemNumLb = G_addLb(itemIcon, ccp(G_getW(itemIcon) - 5, 5), "x"..itemInfo.num, 20/iconScale, {anchorCcp=ccp(1, 0), childNum=1})

            iconX = iconX + iconSize + iconInterval
            if i%self.rowNum == 0 then
                iconX = iconBeginX
                iconY = iconY - iconSize - iconInterval
            end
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

function acQdzlShowRwdSD:tabClick(idx)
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

function acQdzlShowRwdSD:refreshUI()
	if self.tv ~= nil then
		self.tv:reloadData()
	end
end