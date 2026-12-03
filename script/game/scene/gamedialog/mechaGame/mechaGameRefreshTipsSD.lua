-- 领地玩法 刷新次数提示弹板
mechaGameRefreshTipsSD=newSmallDialog:new()

function mechaGameRefreshTipsSD:new(callFunc)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.callFunc = callFunc
	return nc
end

function mechaGameRefreshTipsSD:disposeOther()
	if self.callFunc then
		self.callFunc()
	end
	base:removeFromNeedRefresh(self)
end

function mechaGameRefreshTipsSD:initContent()
	base:addNeedRefresh(self)

	-- 文字背景
	local txtBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-60), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, 115), {anchorCcp=ccp(0.5, 1), chilNum=1})

	-- 一行描述
	local topDescLb = G_addWrapLb(txtBg, ccp(G_getW(txtBg)/2, G_getH(txtBg)/2), getlocal("mechaGame_lb_refreshDesc", {mechaGameVoApi:getConfig("boxNum")}), G_getLS(20, 20), G_getW(txtBg) - 120, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

	local freeTime,leftTime = mechaGameVoApi:getNextRefreshLeftTime()
	self.lastFreeTime = freeTime -- 上次剩余点的免费次数

	-- 刷新按钮
	self.btnY = 70
	self:refreshShowBtn()
	-- 下次出现免费次数的剩余时间
	self.refreshTimeLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, 30), "", G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorGreenNew, childNum=4})

	-- 当前剩余的免费刷新次数
	self.refreshNumLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, 120), "", G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=4})
	self:tick()

	if freeTime <= 0 then
		self:refreshGemCostNode()
	end
end

function mechaGameRefreshTipsSD:refreshShowBtn()
	if self.btnNode and G_isNull(self.btnNode) == false then
		self.btnNode:removeFromParentAndCleanup(true)
		self.btnNode = nil
	end
	self.btnNode = CCNode:create()
	self.btnNode:setAnchorPoint(ccp(0.5,0.5))
	self.bgLayer:addChild(self.btnNode, 4)

	local freeTime,leftTime = mechaGameVoApi:getNextRefreshLeftTime()
	local function refreshFunc()
		if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)

		-- 领地的资源箱子满了的话不让刷
		local selfDomainData = mechaGameVoApi:getDomainData(true)
		local curBoxNum = 0
		if selfDomainData and selfDomainData.boxList then
			for k, v in pairs(selfDomainData.boxList) do
				if next(v) then
					curBoxNum = curBoxNum + 1
				end
			end
		end
		if curBoxNum >= mechaGameVoApi:getConfig("boxNum") then
			G_showTipsDialog(getlocal("mechaGame_lb_tipsBoxNumLimit", {mechaGameVoApi:getConfig("boxNum")}))
			do return end
		end

		local freeTime,leftTime = mechaGameVoApi:getNextRefreshLeftTime()

		local gemNeedNum = 0
		local refreshType = 1
		if freeTime <= 0 then
			refreshType = 2
			gemNeedNum = mechaGameVoApi:getGemCost()
		end

		local function refreshCallBack()
			G_showTipsDialog(getlocal("mechaGame_lb_tipsRefreshSuccess"))
			self:close()
		end

		local function refreshConfirm()
			mechaGameVoApi:refreshRes(refreshCallBack, refreshType, gemNeedNum)
		end
		if freeTime > 0 then
			smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), refreshConfirm, getlocal("dialog_title_prompt"), getlocal("mechaGame_lb_tipsRefreshConfirm"), nil, self.layerNum + 1)
		else
			local function closeFun()
				self:close()
			end
			G_checkGem(gemNeedNum,getlocal("mechaGame_lb_refreshTips",{gemNeedNum}),self.layerNum,refreshConfirm,closeFun)
		end

	end
	local btnPic = "newUI_btn5.png"
	if freeTime > 0 then
		btnPic = "newUI_btn6.png"
	end
	local btnRefresh = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, self.btnY), getlocal("dailyTaskFlush"), btnPic, btnPic, refreshFunc, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4})
end

function mechaGameRefreshTipsSD:refreshGemCostNode()
	-- if self.costNode and G_isNull(self.costNode) == false then
	-- 	self.costNode:removeFromParentAndCleanup(true)
	-- 	self.costNode = nil
	-- end
	self.costNode = CCNode:create()
	self.costNode:setAnchorPoint(ccp(0.5,0.5))
	self.bgLayer:addChild(self.costNode, 4)

	local nodeW = 0
	local gemIcon = G_addSp(self.costNode, ccp(nodeW, 0), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=1})
	nodeW = nodeW + G_getW(gemIcon) + 5

	local gemNeedNum = mechaGameVoApi:getGemCost()
	local numLb = G_addLb(self.costNode, ccp(nodeW, 0), "x"..gemNeedNum, G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
	if playerVoApi:getGems() < gemNeedNum then
		numLb:setColor(G_ColorRed)
	end
	nodeW = nodeW + G_getW(numLb)

	self.costNode:setContentSize(CCSizeMake(nodeW,1))
	self.costNode:setPosition(ccp(self.dialogWidth/2, 120))
end

function mechaGameRefreshTipsSD:tick()
	local freeTime,leftTime = mechaGameVoApi:getNextRefreshLeftTime()
	local maxFreeTime = mechaGameVoApi:getMaxFreeRefreshTime()
	if self.refreshTimeLb then
		if leftTime > 0 and maxFreeTime > freeTime then
			local timeStr = GetTimeStrForFleetSlot(leftTime)
			self.refreshTimeLb:setString(getlocal("mechaGame_lb_timeLeft", {timeStr}))
		else
			self.refreshTimeLb:setString("")
		end
	end
	if self.refreshNumLb then
		if freeTime > 0 then
			local maxNum = mechaGameVoApi:getMaxFreeRefreshTime()

			self.refreshNumLb:setString(getlocal("mechaGame_lb_refreshNumLeft", {freeTime, maxNum}))
		else
			self.refreshNumLb:setString("")
		end

		if freeTime > 0 then
			if self.costNode and G_isNull(self.costNode) == false then
				self.costNode:removeFromParentAndCleanup(true)
				self.costNode = nil
			end
		end
	end
	if self.lastFreeTime <= 0 and freeTime > 0 then -- 出现的免费次数
		self:refreshShowBtn()
	elseif self.lastFreeTime > 0 and freeTime <= 0 then -- 免费次数用光了
		self:refreshShowBtn()
	end
	self.lastFreeTime = freeTime
end