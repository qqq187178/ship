-- 奖励预览
acTzjhRewardSD=newSmallDialog:new()

function acTzjhRewardSD:new(docIdx)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.selectedTabIndex = 1
	nc.docIdx = docIdx

	return nc
end

function acTzjhRewardSD:initContent()
    self.allTabs = nil

	local tabArr = {getlocal("ac_tzjh_plan1"), getlocal("ac_tzjh_plan2")}
	-- 页签按钮
	self:initTabBtn(tabArr)
end

function acTzjhRewardSD:initTabBtn(tabArr)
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

	if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end
end

function acTzjhRewardSD:updateUI()
    local cfg = acTzjhVoApi:getAcCfg()
    self.giftList = cfg.boxList
    if self.tv == nil then
        local tvY = 20
        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, self.dialogHeight - 100 - tvY),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(ccp(0, tvY))
        self.bgLayer:addChild(self.tv,5)
    else
        self.tv:reloadData()
    end
end

function acTzjhRewardSD:eventHandler(handler,fn,idx,cel)
	local cellH = 250
    if fn=="numberOfCellsInTableView" then

        return SizeOfTable(self.giftList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local maxNum = SizeOfTable(self.giftList)
        local cfg = acTzjhVoApi:getAcCfg()

        local bIdx = maxNum - idx

        local bkgH = 244
        local rBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellH), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-10, bkgH), {anchorCcp=ccp(0.5, 1)})
        -- 标题
        local titleBg = G_addSp(rBg, ccp(G_getW(rBg)/2, bkgH), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1), childNum=1})
        local titleStr = getlocal("ac_tzjh_boxTitle"..bIdx)
        G_addLb(titleBg, getCenterPoint(titleBg), titleStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        G_addWrapLb(rBg, ccp(G_getW(rBg)/2, bkgH-48), getlocal("ac_cszx_sjhdyxjl"), G_getLS(20,18), G_getW(rBg)-10, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1, fColor=ccc3(227, 139, 105)})
        -- 箱子
        local boxBg = G_addSp(rBg, ccp(0, 105), "ac_tzjh_boxBg.png", {anchorCcp=ccp(0, 0.5), childNum=1, noTouch=true})
        local boxSP = G_addSp(boxBg, ccp(93, G_getH(boxBg)/2), "acTzjh_box_b"..bIdx..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
        -- 概率
        local rate = cfg.showRate[self.selectedTabIndex][bIdx]
        local rateBg = G_addSp(boxSP, ccp(G_getW(boxSP)/2, 5), "ac_tzjh_titleBg2.png", {anchorCcp=ccp(0.5, 1), childNum=1, noTouch=true})
        G_addLb(rateBg, getCenterPoint(rateBg), getlocal("ac_ghost_lb3", {rate*100}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        -- 奖励
        local rCfg = cfg["bp"..bIdx] 
        local rTb = FormatItem(rCfg, nil, true)
        local iconW = 60
        local iconNum = 4
        for k, v in pairs(rTb) do
            local iconX = 253 + ((k%iconNum == 0 and iconNum or (k%iconNum)) - 1)*(iconW+14)
            local iconY = bkgH - 100 - (math.ceil(k/iconNum) - 1)*(iconW+14)

            G_addItem(rBg, self.layerNum, ccp(iconX, iconY), iconW, v, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3,numSize=17})
        end

        -- -- 等级
        -- local lv = idx+1
        -- G_addLb(bg, ccp(55, G_getH(bg)/2), G_LV()..lv, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
        -- -- 勋章图标
        -- for i = 1, 3, 1 do
        --     local medalPic, bgPic = shipArcVoApi:getMedalPic(self.docIdx, i, lv)
        --     local mBg = G_addSp(cell, ccp(self.medalTitleX[i], bg:getPositionY()-G_getH(bg)/2), bgPic, {anchorCcp=ccp(0.5, 0.5), scale=0.84})
        --     G_addSp(mBg, getCenterPoint(mBg), medalPic, {anchorCcp=ccp(0.5, 0.5), childNum=3})
        -- end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acTzjhRewardSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:updateUI(idx)
end