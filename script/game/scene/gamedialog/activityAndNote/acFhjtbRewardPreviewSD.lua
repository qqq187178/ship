-- 活动复活节探宝 百合花进度奖励弹板
acFhjtbRewardPreviewSD=newSmallDialog:new()

function acFhjtbRewardPreviewSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acFhjtbRewardPreviewSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)

    self:initRewardInfo()
end

function acFhjtbRewardPreviewSD:initRewardInfo()
	self.scheduleCfg = acFhjtbVoApi:getAcCfg("rewardList")

    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgSize.width, self.bgSize.height - 75), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acFhjtbRewardPreviewSD:eventHandler(handler, fn, idx, cel)
    local cellHeight = 160
    local cellW = self.bgSize.width
    if fn == "numberOfCellsInTableView" then
        return #self.scheduleCfg
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(cellW, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local rewardIndex = idx + 1
        local cfgInfo = self.scheduleCfg[rewardIndex]
        local needItemNum = cfgInfo.need

        -- 背景
        local rBg = G_addScale9Sp(cell, ccp(cellW/2, cellHeight), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(cellW-10, cellHeight - 10), {anchorCcp=ccp(0.5, 1), chilNum=1} )

        -- 进度道具展示
        local nodeY = G_getH(rBg) - 20
        local nodeW = 0
        local sNode = CCNode:create()
        sNode:setAnchorPoint(ccp(0.5, 0.5))
    
        local itemIconSize = 30
        local itemCfg = acFhjtbVoApi:getAcCfg("acProp2")
        local sItemInfo = FormatItem(itemCfg)[1]
        local itemSp = G_getItemIcon(sItemInfo,itemIconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        if itemSp then
            itemSp:setAnchorPoint(ccp(0, 0.5))
            itemSp:setPosition(nodeW, 0)
            itemSp:setTouchPriority(-(self.layerNum-1)*20-3)
            sNode:addChild(itemSp)
            nodeW = nodeW + itemIconSize
        end
        local boxSceduleLb = G_addLb(sNode, ccp(nodeW, 0), needItemNum, 18, {anchorCcp=ccp(0,0.5)})
        nodeW = nodeW + G_getW(boxSceduleLb)
    
        sNode:setContentSize(CCSizeMake(nodeW,1))
        sNode:setPosition(ccp(G_getW(rBg)/2, nodeY))
        rBg:addChild(sNode, 1)

        -- 奖励展示
        local rewrdInfo = FormatItem(cfgInfo.r, nil, true)
        local rewardNum = SizeOfTable(rewrdInfo)
        local iconSize = 100
        local iconInterval = 20
        local rewardIconY = 65

        local iconBeginX = (G_getW(rBg) - rewardNum*iconSize - (rewardNum-1)*iconInterval)/2
        for k, v in pairs(rewrdInfo) do
            local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            itemIcon:setAnchorPoint(ccp(0, 0.5))
            itemIcon:setPosition(ccp(iconBeginX + (k-1)*(iconSize + iconInterval), rewardIconY))
            rBg:addChild(itemIcon, 2)

            if v.type == "p" then
                G_showPropDetail2(v.key, itemIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
            end
    
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
            numLb:setAnchorPoint(ccp(1, 0))
            numLb:setPosition(itemIcon:getContentSize().width-5,5)
            itemIcon:addChild(numLb)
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