-- 银龙部队 奖励总览弹板
acYlbdRewardSD=newSmallDialog:new()

function acYlbdRewardSD:new(tabIndex)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.selectedTabIndex = 1
	if tabIndex then
		nc.selectedTabIndex = tabIndex
	end
    nc.eachLineNum = 5
    nc.iconW = 80
    nc.iconInterval = 10

	return nc
end

function acYlbdRewardSD:initContent()
	self.callFunc = self.dataTb.confirmFun
    self.allTabs = nil

	local tabArr = {getlocal("ac_ylbd_lb_rewardTitle1"), getlocal("ac_ylbd_lb_bossName")}
	-- 页签按钮
	self:initTabBtn(tabArr)
end

function acYlbdRewardSD:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

    local btnW1=260
    local midW1=5
    local sx=G_getCenterSx(self.dialogWidth, btnW1, 2, midW1)
	local tabPosY = self.dialogHeight - 50
	for k,v in pairs(tabArr) do
		local btnX = sx + (k-1)*(btnW1 + midW1)
		local function tabClick()
			return self:tabClick(k)
		end
        local tabBtnItem = CCMenuItemImage:create("newUI_tab_gold_1.png","newUI_tab_gold_2.png","newUI_tab_gold_2.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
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
	self.bgLayer:addChild(tabBtn, 3)

	self.layerHeight = self.dialogHeight

	self:initLayerTb()

	if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end
end

function acYlbdRewardSD:initLayerTb()
	if self.layerTb==nil then
		self.layerTb = {}
		local layerCount = 2

	    for kk=1,layerCount do
	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(self.dialogWidth, self.layerHeight))
	        layer:setAnchorPoint(ccp(0, 0))
            layer:setPosition(-9999, 0)
            
	        layer:setVisible(false)
	        self.bgLayer:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectedTabIndex then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end
            if kk == 1 then -- 搜查部队奖励
				self:initTab1Layer()
            elseif kk == 2 then -- 银龙部队进攻奖励
				self:initTab2Layer()
			end
	    end
	end
end

-- 搜查部队奖励
function acYlbdRewardSD:initTab1Layer()
	local parentLayer = self.layerTb[1]
	local tvY = 10
    local tvH = self.layerHeight - 115
    local eachLineH = 90

    self.tv1CellHTb = {}
    self.tab1Reward = {}

    local rp1Format = FormatItem(acYlbdVoApi:getAcCfg("rp1"), nil, true)
    self.tab1Reward[1] = rp1Format
    
    local rp2 = acYlbdVoApi:getAcCfg("rp2")
    local temTb = {}
    local r2Format = FormatItem(rp2, true, true)
    temTb[1] = FormatItem(acYlbdVoApi:getAcCfg("pointProp"))[1]
    for k, v in pairs(r2Format) do
        table.insert(temTb, v)
    end
    self.tab1Reward[2] = temTb
    
    self.tv1CellHTb[1] = math.ceil(#rp1Format/self.eachLineNum)*eachLineH + 60
    self.tv1CellHTb[2] = math.ceil(#temTb/self.eachLineNum)*eachLineH + 60

	-- 防止点穿
    local touchBlockTop=G_addScale9Sp(parentLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(parentLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

	-- tv1
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv1:setPosition(ccp(0, tvY))
    self.tv1:setMaxDisToBottomOrTop(5)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
	parentLayer:addChild(self.tv1,1)

end

function acYlbdRewardSD:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.tab1Reward)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, self.tv1CellHTb[idx+1])
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellH = self.tv1CellHTb[idx+1]

        local cellIdx = idx + 1
        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellH), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.dialogWidth-10, cellH-10), {anchorCcp=ccp(0.5,1), childNum=1})
        
        local titleBg = G_addSp(cellBg, ccp(G_getW(cellBg)*0.5, G_getH(cellBg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        local titleLb = G_addLb(titleBg, getCenterPoint(titleBg), getlocal("ac_ylbd_lb_rewardDesc1"..cellIdx), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})

        local iconBeginX = (self.dialogWidth - (self.eachLineNum*self.iconW) - (self.eachLineNum-1)*self.iconInterval)/2 + self.iconW/2
        local lineNum = math.ceil(#self.tab1Reward[cellIdx]/self.eachLineNum)

        local iconBeginY = titleBg:getPositionY()-G_getH(titleBg)-10-self.iconW/2
        for i1 = 1, lineNum, 1 do
            for i2 = 1, self.eachLineNum, 1 do
                local itemIndex = (i1-1)*self.eachLineNum + i2
                if self.tab1Reward[cellIdx][itemIndex] then
                    local award = self.tab1Reward[cellIdx][itemIndex]
                    local icon, iconScale = G_getItemIcon(award, self.iconW, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil,true)
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                    icon:setAnchorPoint(ccp(0.5, 0.5))
                    icon:setPosition(ccp(iconBeginX + (i2-1)*(self.iconW+self.iconInterval), iconBeginY))
                    cell:addChild(icon, 2)
                    
                    if cellIdx == 2 and itemIndex == 1 then
                        local itemNumTb = acYlbdVoApi:getAcCfg("showPoint")
                        local numLb = G_addLb(icon, ccp(G_getW(icon) - 10, 5), itemNumTb[1].."~"..itemNumTb[2], G_getLS(20, 18), {anchorCcp=ccp(1, 0)})
                        numLb:setScale(1/iconScale)
                    end

                end
            end
            iconBeginY = iconBeginY - (self.iconW + self.iconInterval)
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

-- 银龙部队进攻奖励
function acYlbdRewardSD:initTab2Layer()
	local parentLayer = self.layerTb[2]
    self.tab2Reward = FormatItem(acYlbdVoApi:getAcCfg("bossRP1"), nil, true)
    
    local rtb2 = FormatItem(acYlbdVoApi:getAcCfg("bossRP2"), nil, true)
    for k, v in pairs(rtb2) do
        table.insert(self.tab2Reward, v)
    end

    local tvBg = G_addScale9Sp(parentLayer, ccp(self.dialogWidth/2, 20), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.dialogWidth-10, self.layerHeight-125), {anchorCcp=ccp(0.5,0), childNum=1})
	-- 标题
    local titleBg = G_addSp(tvBg, ccp(G_getW(tvBg)*0.5, G_getH(tvBg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5, 1), childNum=1})
	local titleLb = G_addLb(titleBg, getCenterPoint(titleBg), getlocal("ac_ylbd_lb_rewardDesc2"), 20, {anchorCcp=ccp(0.5,0.5)})
    -- local topDescLb = G_addWrapLb(parentLayer, ccp(self.dialogWidth/2, self.layerHeight), descStr, G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=1})

    local tvY = 10
	local tvH = G_getH(tvBg) - G_getH(titleBg) - 10 - tvY

	-- 防止点穿
    local touchBlockTop=G_addScale9Sp(parentLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(parentLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

	-- tv2
    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv2:setPosition(ccp(0, tvY))
    self.tv2:setMaxDisToBottomOrTop(5)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	tvBg:addChild(self.tv2, 2)

end

function acYlbdRewardSD:eventHandler2(handler,fn,idx,cel)
	local cellH = 90
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.tab2Reward)/self.eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconBeginX = (self.dialogWidth - (self.eachLineNum*self.iconW) - (self.eachLineNum-1)*self.iconInterval)/2 + self.iconW/2

        for i = 1, self.eachLineNum, 1 do
            local itemIndex = idx*self.eachLineNum + i
            if self.tab2Reward[itemIndex] then
                local award = self.tab2Reward[itemIndex]
                local icon, iconScale = G_getItemIcon(award, self.iconW, true, self.layerNum)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(ccp(iconBeginX + (i-1)*(self.iconW+self.iconInterval), cellH-self.iconW/2))
                cell:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(award.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon) - 10, 5)
                icon:addChild(numLabel, 1)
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

function acYlbdRewardSD:tabClick(idx)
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

function acYlbdRewardSD:switchTab(tabIdx)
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


function acYlbdRewardSD:dispose()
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
