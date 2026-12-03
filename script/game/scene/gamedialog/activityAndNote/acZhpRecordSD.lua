-- 杂货铺 贝壳收入记录弹板
acZhpRecordSD=newSmallDialog:new()

function acZhpRecordSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acZhpRecordSD:initContent()
    self.showTb = {}
    if self.dataTb and self.dataTb.recordList then
        self.showTb = self.dataTb.recordList
    end

    self.noDataLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.noDataLb:setVisible(SizeOfTable(self.showTb) <= 0)

    -- 标题栏
    local lbY = self.dialogHeight-70
    local timeLb = G_addWrapLb(self.bgLayer, ccp(72, lbY), getlocal("alliance_event_time"), G_getLS(20, 18), 120, {anchorCcp=ccp(0.5, 0.5),lbType="center",fColor=G_subTitleColor})
    local wayLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, lbY), getlocal("ac_nqct_lb9"), G_getLS(20, 18), 200, {anchorCcp=ccp(0.5, 0.5),lbType="center",fColor=G_subTitleColor})
    local numLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-65, lbY), getlocal("num"), G_getLS(20, 18), 120, {anchorCcp=ccp(0.5, 0.5),lbType="center",fColor=G_subTitleColor})

    -- tableView
    local topH = 100
    local tvY = 120
    local tvH = self.dialogHeight - topH - tvY
	self.cellHight = 55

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

    local coinNum = self:getTotalCoinNum()

    -- 领取按钮
    local function getHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local coinNum = self:getTotalCoinNum()
        if coinNum > 0 then
            local function getCallBack()
                if self:checkLayerValid() == true then
                    if self.closeCallBack then
                        self.closeCallBack()
                    end
                    self.showTb = {}
                    self:refreshTv()
                    self:refreshItemNode()
                end
            end

            acZhpVoApi:receiveCoin(getCallBack)
        else
            local version = acZhpVoApi:getAppear()
            local coinItemInfo = acZhpVoApi:getShopPropInfo()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zhp_lb_tipsNoCoin", {coinItemInfo.name}),30)
        end
    end
    local getBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(self.dialogWidth/2, 20),getlocal("daily_scene_get"),"newUI_btn5.png","newUI_btn5.png",getHandler,{anchorCcp=ccp(0.5, 0)})
    self.getBtn = getBtn
    -- 代币数量展示
    self:refreshItemNode()
end

function acZhpRecordSD:refreshItemNode()
    if self.itemNode and tolua.cast(self.itemNode, "CCNode") then
        self.itemNode:removeFromParentAndCleanup(true)
        self.itemNode = nil
    end

    -- 相关道具
    local itemNode=CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5, 0.5))
    itemNode:setPosition(ccp(G_getW(self.getBtn)/2, G_getH(self.getBtn) + 20))
    self.getBtn:addChild(itemNode, 1)

    self.itemNode = itemNode

    local nodeW = 0
    -- 代币
    local iconSize = 40
    local shopPropInfo = acZhpVoApi:getShopPropInfo()    
    local shopIcon,scale=G_getItemIcon(shopPropInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    if shopIcon then
        -- 图标
        shopIcon:setAnchorPoint(ccp(0, 0.5))
        shopIcon:setPosition(ccp(nodeW, 0))
        shopIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        itemNode:addChild(shopIcon,1)
        nodeW = nodeW + iconSize + 5
        
        -- 数量
        local coinNum = self:getTotalCoinNum()
        local numLb = G_addLb(itemNode, ccp(nodeW, shopIcon:getPositionY()), FormatNumber(coinNum), 20, {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(numLb) + 5
    end

    itemNode:setContentSize(CCSizeMake(nodeW,1))
end

function acZhpRecordSD:getTotalCoinNum()
    local coinNum = 0
    if #self.showTb > 0 then
        for k, v in pairs(self.showTb) do
            coinNum = coinNum + v[2]
        end
    end
    return coinNum
end

function acZhpRecordSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return #self.showTb
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth, self.cellHight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rIndex = idx+1
        local name = self.showTb[rIndex][1]
        local coinNum = self.showTb[rIndex][2]
        local ts = self.showTb[rIndex][3]

        -- 背景
        local cellBkg = G_addScale9Sp(cell,ccp(self.dialogWidth/2, self.cellHight),"newUI_bkg6.png",CCRect(0,0,0,0),CCSizeMake(self.dialogWidth-15, self.cellHight-5),{anchorCcp=ccp(0.5, 1), childNum=1})

        local lbY = G_getH(cellBkg)/2
        -- 时间
        local timeStr = G_getDataTimeStr(ts)
        G_addWrapLb(cell, ccp(72, lbY), timeStr, G_getLS(20, 14), 120, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=2})
        -- 方式
        G_addWrapLb(cell, ccp(self.dialogWidth/2, lbY), getlocal("ac_zhpV1_lb_getWay1", {name}), G_getLS(20, 14), 200, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=2})
        -- 数量
        G_addWrapLb(cell, ccp(self.dialogWidth-65, lbY), FormatNumber(coinNum), G_getLS(20, 14), 120, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=2})

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acZhpRecordSD:refreshTv()
    if self.tv then
        self.tv:reloadData()
    end
end

function acZhpRecordSD:dispose()
    self.layerNum = nil
	self.cellHight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end