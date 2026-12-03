-- 负熵主界面
entropyMainDialog=commonDialog:new()

function entropyMainDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.selectShipType = 0
	nc.btnY = 205
	G_ap("public/entropy/entropyImage")
	G_ap("public/entropy/entropyEff")

	self.upEffPos = {}

	return nc
end

function entropyMainDialog:dispose()
	G_rp("public/entropy/entropyImage")
	G_rp("public/entropy/entropyImage")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function entropyMainDialog:initTableView()
	if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
	self.topIconY = G_SH-100
    -- 背景
    G_addSp_noPlist(self.bgLayer, "public/entropy/entropy_mainBg.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
	G_addOneEff(self.bgLayer, ccp(G_SW/2, G_SH-438), 9, "entropy_bgEff_", {delay = 0.1, childNum=1, startIdx = 0,scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum=1})
	-- i
	G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-140), 4, "entropy_info", {touchNum=9, childNum=4})

	-- 当前的负熵点数
	local eIcon = G_addSp(self.bgLayer,ccp(30, self.topIconY),"entropy_expIcon.png",{anchorCcp = ccp(0.5,0.5), scale=0.3, childNum=4})
    local lb_top = G_addLb(self.bgLayer, ccp(G_getPx(eIcon)+25, G_getPy(eIcon)), "", 18, {anchorCcp=ccp(0,0.5), fColor=ccc3(255, 255, 255), childNum=4})

	self.showPosCfg = {
		{shipType=1, bgPos=ccp(486.5, G_SH-(1136-558)), lvPos=ccp(492, G_SH-(1136-515)), iconPos=ccp(490.5, G_SH-(1136-581.5))},
		{shipType=4, bgPos=ccp(144.5, G_SH-(1136-558)), lvPos=ccp(149, G_SH-(1136-515)), iconPos=ccp(143.5, G_SH-(1136-579))},
		{shipType=8, bgPos=ccp(571.5, G_SH-(1136-811)), lvPos=ccp(578, G_SH-(1136-768)), iconPos=ccp(572.5, G_SH-(1136-835.5))},
		{shipType=2, bgPos=ccp(62.5, G_SH-(1136-811)), lvPos=ccp(68, G_SH-(1136-768)), iconPos=ccp(68, G_SH-(1136-829))},
		{shipType=0, bgPos=ccp(316.5, G_SH-(1136-946)), lvPos=ccp(320, G_SH-(1136-903)), iconPos=ccp(318.5, G_SH-(1136-981))},
	}

	local function refreshCallFunc()
		if G_checkCanRrefreshAfterRequest(self) == true then
			self:initMainContent()

			local eValue = entropyVoApi:getEntropyValue()
			lb_top:setString(eValue)
		end
	end
	entropyVoApi:refreshData(refreshCallFunc)
	
    -- 属性
	local function showAtt()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)

		entropyVoApi:showAttSD(self.layerNum + 1, self.selectShipType)
	end
	local btnAtt = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-55, self.btnY), "", "entropy_btnAtt.png", "entropy_btnAttt.png", showAtt, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3, fsize=G_getLS(20, 18)})
end

function entropyMainDialog:initMainContent()
    if self.mainLayer and  G_isNull(self.mainLayer) == false then
        self.mainLayer:removeFromParentAndCleanup(true)
        self.mainLayer = nil
    end

    self.mainLayer = CCLayer:create()
    self.mainLayer:setAnchorPoint(ccp(0,0))
    self.mainLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.mainLayer, 3)

	-- 几种需要消耗的道具
	local itemBg = G_addScale9Sp(self.mainLayer, ccp(G_SW*0.5, self.topIconY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 40), {anchorCcp=ccp(0.5, 0.5), childNum=4})

	local allCost = FormatItem(entropyVoApi:getCfg("cost"), nil, true)
	local beginX = 100
	local iconW = 30
	for k, v in pairs(allCost) do
		local itemIcon = G_addItem(self.mainLayer, self.layerNum, ccp(beginX, self.topIconY), iconW, v, {anchorCcp=ccp(0,0.5),isNoBg=true, touchNum=3, childNum=5})
		beginX = beginX + iconW + 5

		local ownValue = bagVoApi:getItemNumId(v.id)
		local lb_prop = G_addLb(self.mainLayer, ccp(beginX, self.topIconY), ownValue, 18, {anchorCcp=ccp(0,0.5), childNum=4})
		beginX = beginX + G_getW(lb_prop) + 20
	end

	local function iconTouch(a, b, tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)

		if self.selectShipType == tag then
			do return end
		end
		self.selectShipType = tag

		self:refreshUI()
	end

	for k, v in pairs(self.showPosCfg) do
		local shipType = v.shipType
		local cfgIndex = entropyVoApi:getUpgradeCostIndex(shipType)
		local iconBg = G_addSp(self.mainLayer, v.bgPos, "entropy_iconBg.png", {layerNum=self.layerNum, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=shipType, touchNum=3, callFun=iconTouch})

		self.upEffPos[cfgIndex] = v.bgPos

		local iconStr = "entropy_ship1_"..shipType..".png"
		if self.selectShipType == shipType then
			iconStr = "entropy_ship2_"..shipType..".png"

			G_addSp(self.mainLayer, v.bgPos, "entropy_select.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
		end
		local icon = G_addSp(self.mainLayer, v.iconPos, iconStr, {anchorCcp=ccp(0.5,0.5), childNum=3})

		-- 等级
		local lvBg = G_addSp(self.mainLayer, v.lvPos, "entropy_lvBg.png", {layerNum=self.layerNum, anchorCcp=ccp(0.5, 0.5), childNum=4})
		local cfgIndex = entropyVoApi:getUpgradeCostIndex(shipType)
		local curLv = entropyVoApi:getNodeLv(cfgIndex)
		G_addLb(lvBg, getCenterPoint(lvBg), G_LV()..curLv, 18, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255, 255, 255)})
	end
	self:refreshCostInfo()
end

function entropyMainDialog:refreshCostInfo()
	if self.btnNode and G_isNull(self.btnNode) == false then
		self.btnNode:removeFromParentAndCleanup(true)
		self.btnNode = nil
	end
	self.btnNode = CCNode:create()
	self.btnNode:setAnchorPoint(ccp(0.5,0.5))
	self.btnNode:setPosition(ccp(G_SW/2, self.btnY))
	self.btnNode:setContentSize(CCSizeMake(G_SW, 1))
	self.bgLayer:addChild(self.btnNode, 2)

	local cfgIndex = entropyVoApi:getUpgradeCostIndex(self.selectShipType)

	local allCostCfg = entropyVoApi:getLvCfg(self.selectShipType)
	
	local curLv = entropyVoApi:getNodeLv(cfgIndex)
	local maxLv = #allCostCfg

	local eValue = entropyVoApi:getEntropyValue()

	if curLv >= maxLv then -- 到最大等级了
		G_addLb(self.btnNode, ccp(G_SW/2, 0), getlocal("infoStation_mInfo_max"), 22, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255, 255, 255)})
		do return end
	end

	local nextLv = curLv + 1
	local nextLvCfg = allCostCfg[nextLv]

	-- 升级消耗
	local needEntropy = nextLvCfg.et
	local needProp = FormatItem(nextLvCfg.cost, nil, true)
	local costNode = CCNode:create()
	costNode:setAnchorPoint(ccp(0.5,0.5))
	costNode:setPosition(ccp(G_SW/2, 55))

	local nodeW = 0
	local iconW = 40
	local canUpLv = true
	local iconY = 0
	-- 负熵
	-- local eIcon = G_addSp(costNode,ccp(nodeW, 0),"entropy_expIcon.png",{anchorCcp = ccp(0,0.5)})
	-- eIcon:setScale(iconW/G_getW(eIcon))
	-- nodeW = nodeW + iconW + 5

    -- local lb_entropy = G_addLb(costNode, ccp(nodeW, iconY), needEntropy, 18, {anchorCcp=ccp(0,0.5), fColor=ccc3(255, 255, 255)})
	
	if eValue < needEntropy then
		-- lb_entropy:setColor(G_ColorRed)
		canUpLv = false
	end
	-- nodeW = nodeW + G_getW(lb_entropy) + 20

	-- 道具消耗
	for k, v in pairs(needProp) do
		local propIcon = G_addItem(costNode, self.layerNum, ccp(nodeW,iconY), iconW, v, {anchorCcp=ccp(0,0.5),isNoBg=true, touchNum=3})
		nodeW = nodeW + iconW + 5

		local ownValue = bagVoApi:getItemNumId(v.id)
		local lb_prop = G_addLb(costNode, ccp(nodeW, iconY), v.num, 18, {anchorCcp=ccp(0,0.5), fColor=ccc3(255, 255, 255)})
		
		if ownValue < v.num then
			lb_prop:setColor(G_ColorRed)
			canUpLv = false
		end

		nodeW = nodeW + G_getW(lb_prop)
		if k < #needProp then
			nodeW = nodeW + 20
		end
	end

	costNode:setContentSize(CCSizeMake(nodeW, 1))
	self.btnNode:addChild(costNode, 2)

	local function upLv()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)

		if canUpLv == false then
			if eValue < needEntropy then
				G_showTipsDialog(getlocal("entropy_tips1"))
			else
				G_showTipsDialog(getlocal("noenough_prop1"))
			end
		else
			local function refreshFunc()
				G_addOneEff(self.bgLayer, self.upEffPos[cfgIndex], 9, "entropy_upEff_", {delay = 0.1, childNum=1, startIdx = 0, blendInfo={GL_SRC_ALPHA,GL_ONE},childNum=3, isOne=true})

				-- 刷新背包道具数量
				local info = needProp[1]
				if info and info.type == "p" then
					bagVoApi:useItemNumId(info.id, info.num)
				end
				-- 刷新界面
				self:refreshUI()
			end

			entropyVoApi:upLv(refreshFunc, cfgIndex, 1)
		end
	end
	local btnUp = G_addBtn(self.btnNode, self.layerNum, ccp(G_SW/2, 0), getlocal("upgradeBuild"), "entropy_btnUp.png", "entropy_btnUp.png", upLv, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3, fsize=G_getLS(20, 18)})
end

function entropyMainDialog:refreshUI()
	if G_checkCanRrefreshAfterRequest(self) == true then
		self:refreshCostInfo()
		self:initMainContent()
	end
end