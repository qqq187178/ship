-- 许愿池 奖励出售弹板
acXycRewardSaleSD=newSmallDialog:new()

function acXycRewardSaleSD:new(tabIndex)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.selectedTabIndex = 1
	if tabIndex then
		nc.selectedTabIndex = tabIndex
	end
    nc.eachLineNum = 4
    nc.iconW = 100
    nc.iconInterval = 20
    nc.cellH = 145

	return nc
end

function acXycRewardSaleSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bottomDeco then
        self.bottomDeco = params.bottomDeco
    end

    if params.closeBtnPic then
        self.closeBtnPic = params.closeBtnPic
    end
end

function acXycRewardSaleSD:initContent()
	self.callFunc = self.dataTb.confirmFun
    self.allTabs = nil

	local tabArr = {getlocal("ac_xyc_lb_rTab1"), getlocal("ac_xyc_lb_rTab2")}
	-- 页签按钮
	self:initTabBtn(tabArr)
end

function acXycRewardSaleSD:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

    local btnW1=260
    local midW1=5
    local sx=G_getCenterSx(self.conW, btnW1, 2, midW1)
	local tabPosY = self.conH - 28
	for k,v in pairs(tabArr) do
		local btnX = sx + (k-1)*(btnW1 + midW1)
		local function tabClick()
			return self:tabClick(k)
		end
        local tabBtnItem = CCMenuItemImage:create("ac_xyc_sdTab.png","ac_xyc_sdTabDown.png","ac_xyc_sdTabDown.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 0.5))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabPosY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)

	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	tabBtn:setPosition(ccp(0,0))
	self.contentBg:addChild(tabBtn, 3)

	self.layerHeight = self.conH


    local bgY = 120
    local bgH = self.conH - bgY - 55
    self.tvBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2, bgY), "ac_xyc_cellBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.conW-20, bgH), {anchorCcp=ccp(0.5, 0), childNum=1})

    self.tvY = 120 + 10
    self.tvH = bgH - 20

	self:initLayerTb()

	if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.contentBg, ccp(self.conW, self.tvY+self.tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.conW, G_SH), {anchorCcp=ccp(0.5,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.contentBg, ccp(self.conW, self.tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.conW, G_SH), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end

function acXycRewardSaleSD:initLayerTb()

	if self.layerTb==nil then
		self.layerTb = {}
		local layerCount = 2

	    for kk=1,layerCount do
            self["tab"..kk.."Reward"] = acXycVoApi:getPropTb(kk)

	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(self.conW, self.layerHeight))
	        layer:setAnchorPoint(ccp(0, 0))
            layer:setPosition(-9999, 0)
            
	        layer:setVisible(false)
	        self.contentBg:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectedTabIndex then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end
            if kk == 1 then -- 凡品
				self:initTab1Layer()
            elseif kk == 2 then -- 极品
				self:initTab2Layer()
			end
	    end
	end
end

-- 凡品奖励
function acXycRewardSaleSD:initTab1Layer()
	local parentLayer = self.layerTb[1]
	-- tv1
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.conW, self.tvH),nil)
    self.tv1:setPosition(ccp(0, self.tvY))
    self.tv1:setMaxDisToBottomOrTop(5)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
	parentLayer:addChild(self.tv1,1)

    -- 出售按钮
    local function sale()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local hasProp = false
        for k, v in pairs(self.tab1Reward) do
            local num = acXycVoApi:getPropNum(v)
            if num > 0 then
                hasProp = true
                do break end
            end
        end
        if hasProp == false then
            G_showTipsDialog(getlocal("notenoughprop"))
            do return end
        end

        local function refresh()
            if self.tv1 then
                self.tv1:reloadData()
            end
        end
        acXycVoApi:exchangeCoins(refresh)
    end
    G_addBtn(parentLayer, self.layerNum, ccp(self.conW/2, 55), getlocal("ac_xyc_lb_sale"), "newUI_btn5.png", "newUI_btn5.png", sale, {anchorCcp=ccp(0.5, 0.5), touchNum=8})

end

function acXycRewardSaleSD:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.tab1Reward)/self.eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.conW, self.cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconBeginX = (self.conW - (self.eachLineNum*self.iconW) - (self.eachLineNum-1)*self.iconInterval)/2 + self.iconW/2

        local iconY = self.cellH
        for i = 1, self.eachLineNum, 1 do
            local itemIndex = idx*self.eachLineNum + i
            if self.tab1Reward[itemIndex] then
                local itemKey = self.tab1Reward[itemIndex]
                local rCfg = {xyc={}}
                rCfg.xyc[itemKey] = acXycVoApi:getPropNum(itemKey)

                local rFormat = FormatItem(rCfg)[1]
                local iconX, iconY = iconBeginX+(i-1)*(self.iconW+self.iconInterval), self.cellH - 50
                local icon = G_addItem(cell, self.layerNum, ccp(iconX, iconY), self.iconW, rFormat, {anchorCcp=ccp(0.5,0.5),touchNum=3, isShowNum=true})

                -- 出售价格
                local pCfg = acXycVoApi:getAcPropCfg(itemKey)
                if pCfg.exType == 1 then
                    local getP = FormatItem(pCfg.exchange)
                    
                    local itemNode=CCNode:create()
                    itemNode:setAnchorPoint(ccp(0.5, 0.5))
                    itemNode:setPosition(ccp(iconX, iconY-70))
                    cell:addChild(itemNode, 4)
                    local nodeW = 0
            
                    local iconSize = 40

                    for k, v in pairs(getP) do
                        local itemIcon = G_addItem(itemNode, self.layerNum, ccp(nodeW, 0), iconSize, v, {anchorCcp=ccp(0,0.5),touchNum=3, isNoBg=true})
                        nodeW = nodeW + iconSize + 5
            
                        local getLb = G_addLb(itemNode, ccp(nodeW, 0), v.num, 20, {anchorCcp=ccp(0,0.5)})
                        nodeW = nodeW + G_getW(getLb)
                        
                        if k < #getP then
                            nodeW = nodeW + 30
                        end
                    end
                    itemNode:setContentSize(CCSizeMake(nodeW,1))
                end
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

-- 极品奖励
function acXycRewardSaleSD:initTab2Layer()
	local parentLayer = self.layerTb[2]
	-- tv2
    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.conW, self.tvH),nil)
    self.tv2:setPosition(ccp(0, self.tvY))
    self.tv2:setMaxDisToBottomOrTop(5)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	parentLayer:addChild(self.tv2, 2)

    -- 前往按钮
    local function jumpFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local shopVo = activityVoApi:getActivityVo("activeShop")
        if shopVo == nil or activityVoApi:isStart(shopVo) == false or not(acActiveShopVoApi) then
            G_showTipsDialog(getlocal("acOver"))
        elseif (playerVoApi:getPlayerLevel() < shopVo.acCfg.levelLimit) then
            G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {shopVo.acCfg.levelLimit}))
        else
            acActiveShopVoApi:showDialog(self.layerNum+1, nil, nil, 2)
            self:close()
        end
    end
    G_addBtn(parentLayer, self.layerNum, ccp(self.conW/2, 55), getlocal("activity_heartOfIron_goto"), "newUI_btn5.png", "newUI_btn5.png", jumpFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=8})

end

function acXycRewardSaleSD:eventHandler2(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.tab2Reward)/self.eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.conW, self.cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconBeginX = (self.conW - (self.eachLineNum*self.iconW) - (self.eachLineNum-1)*self.iconInterval)/2 + self.iconW/2

        local iconY = self.cellH
        for i = 1, self.eachLineNum, 1 do
            local itemIndex = idx*self.eachLineNum + i
            if self.tab2Reward[itemIndex] then
                local itemKey = self.tab2Reward[itemIndex]
                local rCfg = {xyc={}}
                rCfg.xyc[itemKey] = acXycVoApi:getPropNum(itemKey)

                local rFormat = FormatItem(rCfg)[1]
                local iconX, iconY = iconBeginX+(i-1)*(self.iconW+self.iconInterval), self.cellH - 50
                local icon = G_addItem(cell, self.layerNum, ccp(iconX, iconY), self.iconW, rFormat, {anchorCcp=ccp(0.5,0.5),touchNum=3, isShowNum=true})

                -- 出售价格
                local pCfg = acXycVoApi:getAcPropCfg(pId)
                if pCfg.exType == 1 then
                    local getP = FormatItem(pCfg.exchange)
                    
                    local itemNode=CCNode:create()
                    itemNode:setAnchorPoint(ccp(0.5, 0.5))
                    itemNode:setPosition(ccp(iconX, iconY-70))
                    cell:addChild(itemNode, 4)
                    local nodeW = 0
            
                    local iconSize = 40

                    for k, v in pairs(getP) do
                        local itemIcon = G_addItem(cell, self.layerNum, ccp(nodeW, 0), iconSize, v, {anchorCcp=ccp(0,0.5),touchNum=3, isNoBg=true})
                        nodeW = nodeW + iconSize + 5
            
                        local getLb = G_addLb(itemNode, ccp(nodeW, 0), v.num, 20, {anchorCcp=ccp(0,0.5)})
                        nodeW = nodeW + G_getW(getLb)
                        
                        if k < #getP then
                            nodeW = nodeW + 30
                        end
                    end
                    itemNode:setContentSize(CCSizeMake(nodeW,1))
                end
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

function acXycRewardSaleSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            -- local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            -- if tabBtnLabel then
                
            --     tabBtnLabel:setColor(ccc3(205, 253, 255))
            -- end
        else
            v:setEnabled(true)
            -- local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            -- if tabBtnLabel then
            --     tabBtnLabel:setColor(ccc3(205, 253, 255))
            -- end
        end
    end
    self:switchTab(idx)
end

function acXycRewardSaleSD:switchTab(tabIdx)
    if tabIdx==nil then
        tabIdx=1
    end
    for i=1,self.allTabNum do
        if(i==tabIdx)then
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(0, 0))
                self.layerTb[i]:setVisible(true)
            end
        else
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(999333,0))
                self.layerTb[i]:setVisible(false)
            end
        end
    end
end


function acXycRewardSaleSD:dispose()
	if self.closeCallBack then
		self.closeCallBack()
	end
	
    self.layerNum = nil
    for k=1,self.allTabNum do
        if self.layerTb[k]~=nil then
            self.layerTb[k] = nil
        end
    end

    self.allTabs = nil
    self.allTabNum = nil
    self.layerTb = nil
    self.selectedTabIndex = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end
