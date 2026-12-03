-- 军装制作技术 节点等级信息的弹板
armyUniformTechNodeLvSD=newSmallDialog:new()

function armyUniformTechNodeLvSD:new(posIdx, nodeIdx)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.pIndex = posIdx
    nc.nIndex = nodeIdx

	return nc
end

function armyUniformTechNodeLvSD:initContent()
    -- 标题
    local titleLbY = self.dialogHeight-73
    self.lbX1 = 48
    self.lbX2 = self.dialogWidth/2
    self.lbX3 = 462
    local tColor = ccc3(243, 209, 92)
    -- 节点
    G_addLb(self.bgLayer, ccp(self.lbX1, titleLbY), getlocal("auProduct_lb_titleNode"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=tColor})
    -- 加成属性类型
    G_addLb(self.bgLayer, ccp(self.lbX2, titleLbY), getlocal("auProduct_lb_titleAttType"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=tColor})
    -- 加成数值
    G_addLb(self.bgLayer, ccp(self.lbX3, titleLbY), getlocal("auProduct_lb_titleAttValue"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=tColor})

    -- tv
    self.keyTb = armyUniformTechVoApi:getIdTbByPos(self.pIndex, self.nIndex)

    self.cellHeight = 50

    local tvY = 30
    local tvH = self.dialogHeight - 100 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)
end

function armyUniformTechNodeLvSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.keyTb)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgH = self.cellHeight - 5
        local nodeIdx = idx+1
        local nodeKey = self.keyTb[nodeIdx]
        local lbY = self.cellHeight/2
        local nodeCfg = armyUniformTechVoApi:getPointCfg(nodeKey)
        local attType = nodeCfg.attrType
        local attValue = nodeCfg.attr[attType]
        local attNameStr, attValueStr = armyUniformTechVoApi:formatAttInfo(attType, attValue)

        -- 背景
        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, lbY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, bgH), {anchorCcp=ccp(0.5, 0.5), chilNum=1} )

        -- 节点
        G_addLb(cell, ccp(self.lbX1, lbY), nodeIdx, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=2})
        -- 加成属性类型
        G_addLb(cell, ccp(self.lbX2, lbY), attNameStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=2})
        -- 加成数值
        G_addLb(cell, ccp(self.lbX3, lbY), attValueStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=2})

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end