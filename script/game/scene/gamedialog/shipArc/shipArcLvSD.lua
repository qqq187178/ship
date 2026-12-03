-- 档案、勋章等级预览
shipArcLvSD=newSmallDialog:new()

function shipArcLvSD:new(docIdx)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.selectedTabIndex = 1
	nc.docIdx = docIdx

	return nc
end

function shipArcLvSD:initContent()
    self.allTabs = nil

	local tabArr = {getlocal("shipArc_lb_arcPreview"), getlocal("shipArc_lb_medalPreview")}
	-- 页签按钮
	self:initTabBtn(tabArr)
end

function shipArcLvSD:initTabBtn(tabArr)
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

	self.layerWidth = self.dialogWidth
	self.layerHeight = self.dialogHeight - 105

    local allDocLvCfg = shipArcVoApi:getDocCfg(self.docIdx)
    self.shipType = allDocLvCfg[1].shiptype
    self.medalTitleX = {184, 315, 445}

	self:initLayerTb()

	if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end
end

function shipArcLvSD:initLayerTb()
	if self.layerTb==nil then
		self.layerTb = {}
		local layerCount = 2

	    for kk=1,layerCount do
	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(self.layerWidth, self.layerHeight))
	        layer:setAnchorPoint(ccp(0, 0))
            layer:setPosition(-9999, 0)
            
	        layer:setVisible(false)
	        self.bgLayer:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectedTabIndex then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end
            if kk == 1 then -- 档案等级
				self:initTab1Layer()
            elseif kk == 2 then -- 勋章等级
				self:initTab2Layer()
			end
	    end
	end
end

-- 档案等级
function shipArcLvSD:initTab1Layer()
	local parentLayer = self.layerTb[1]
	local tvY = 20
    local tvH = self.layerHeight - 5 - tvY

	-- tv1
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.layerWidth, tvH),nil)
    self.tv1:setPosition(ccp(0, tvY))
    self.tv1:setMaxDisToBottomOrTop(5)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
	parentLayer:addChild(self.tv1,1)

end

function shipArcLvSD:eventHandler1(handler,fn,idx,cel)
	local cellH = 240
    local qualityNum = 6
    if fn=="numberOfCellsInTableView" then
        return qualityNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.layerWidth, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local quality = idx + 1

        local bg = G_addScale9Sp(cell, ccp(self.layerWidth/2, cellH), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-15, cellH-4), {anchorCcp=ccp(0.5, 1), childNum=1})
        local titleBg = G_addSp(bg, ccp(G_getW(bg)/2, G_getH(bg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5, 1)})
        G_addLb(titleBg, getCenterPoint(titleBg), getlocal("plane2_color_"..quality), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})

        local docBeginX = (G_getW(bg) - 5*105 + 19)/2 + 43
        for i = 1, 5, 1 do
            local bgSp = G_addSp(bg, ccp(docBeginX+(i-1)*105, G_getH(bg)-110), "shipArc_docBg"..quality..".png", {anchorCcp=ccp(0.5, 0.5), scale=0.7})

            -- 档案名字
            local docName = getlocal("ac_hllx_ship_name"..self.shipType)
            local docNameLb = G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, 26), docName, G_getLS(18,16), G_getW(bgSp)-20, {anchorCcp=ccp(0.5, 0.5), childNum=2,lbType="center", fColor = ccc3(116, 47, 13)})
        
            -- 船图标
            local shipPic = "shipArc_shipGray_"..self.shipType..".png"
            G_addSp(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)-85), shipPic, {anchorCcp=ccp(0.5, 0.5)})
        
            -- 星级
            local starBg = G_addScale9Sp(bg, ccp(bgSp:getPositionX(), G_getH(bg)-187), "shipArc_starBg.png", CCRect(40, 12, 1, 1), CCSizeMake(100, 25), {anchorCcp=ccp(0.5, 0.5), childNum=3})
            local starY = G_getH(starBg)/2
            local spW2 = 18
            local spInterval2 = 0
            local beginPosX2 = (G_getW(starBg) - i*(spW2+spInterval2) + spInterval2)/2 + spW2/2
            for ii = 1, i, 1 do
                G_addSp(starBg, ccp(beginPosX2+(ii-1)*(spW2+spInterval2), starY), "shipArc_star.png", {anchorCcp=ccp(0.5, 0.5), scale=0.4})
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

-- 勋章等级
function shipArcLvSD:initTab2Layer()
	local parentLayer = self.layerTb[2]
    local titleBg = G_addScale9Sp(parentLayer, ccp(self.layerWidth/2, self.layerHeight-5), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-15, 35), {anchorCcp=ccp(0.5, 1), childNum=1})
    for i = 1, 3, 1 do
        local medalPic, medalBgPic, medalName = shipArcVoApi:getMedalPic(self.docIdx, i)
        local nameLb = G_addWrapLb(parentLayer, ccp(self.medalTitleX[i], titleBg:getPositionY()-G_getH(titleBg)/2), medalName, G_getLS(18,16), 130, {anchorCcp=ccp(0.5, 0.5), childNum=2,lbType="center", fColor = ccc3(166, 166, 166)})
    end
    -- tv2
	local tvY = 20
	local tvH = titleBg:getPositionY()-G_getH(titleBg)-5-tvY

    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.layerWidth, tvH),nil)
    self.tv2:setPosition(ccp(0, tvY))
    self.tv2:setMaxDisToBottomOrTop(5)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	parentLayer:addChild(self.tv2,1)
end

function shipArcLvSD:eventHandler2(handler,fn,idx,cel)
	local cellH = 120
    local maxMedalLv = 15
    if fn=="numberOfCellsInTableView" then
        return maxMedalLv
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.layerWidth, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bg = G_addSp(cell, ccp(self.layerWidth/2, cellH), "shipArc_lvBg.png", {anchorCcp=ccp(0.5, 1)})
        -- 等级
        local lv = idx+1
        G_addLb(bg, ccp(55, G_getH(bg)/2), G_LV()..lv, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
        -- 勋章图标
        for i = 1, 3, 1 do
            local medalPic, bgPic = shipArcVoApi:getMedalPic(self.docIdx, i, lv)
            local mBg = G_addSp(cell, ccp(self.medalTitleX[i], bg:getPositionY()-G_getH(bg)/2), bgPic, {anchorCcp=ccp(0.5, 0.5), scale=0.84})
            G_addSp(mBg, getCenterPoint(mBg), medalPic, {anchorCcp=ccp(0.5, 0.5), childNum=3})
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

function shipArcLvSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:switchTab(idx)
end

function shipArcLvSD:switchTab(tabIdx)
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


function shipArcLvSD:dispose()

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
