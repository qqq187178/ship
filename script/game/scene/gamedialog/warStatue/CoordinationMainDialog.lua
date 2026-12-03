-- 协同指挥主界面
CoordinationMainDialog=commonDialog:new()

function CoordinationMainDialog:new(callFunc)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.selectPosIndex = nil
	nc.slotLvLbTb={}
	nc.slotSelectSpTb={}
	nc.attData={}
	nc.callFunc=callFunc

	G_ap("public/warStatue/coordinationImages")
	G_ap("public/warStatue/coordinationEff")

	return nc
end

function CoordinationMainDialog:dispose()
	G_rp("public/warStatue/coordinationImages")
	G_rp("public/warStatue/coordinationEff")

	if self.callFunc then
		self.callFunc()
	end

	self.selectPosIndex = nil
	self.slotBgTb={}
	self.slotSelectSpTb={}
	self.attData={}
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function CoordinationMainDialog:initTableView()
	if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

	self.attTvH = 120

	-- 背景
	local topBg = G_addSp_noPlist(self.bgLayer, "public/warStatue/coordination_topBg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

	-- 图标
	local function iconTouch()
		self.selectPosIndex = nil
		self:refreshAttContent(true)
	end
	local iconTop = G_addSp(topBg, ccp(G_getW(topBg)/2, G_getH(topBg)-85), "coordination_xzy_bg.png", {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum, callFun=iconTouch})
	-- 入口图标上的动画
	local effSp = G_addOneEff(iconTop, ccp(G_getW(iconTop)/2, G_getH(iconTop)/2+10), 32, "coordination_xzy_", {delay = 0.07, childNum=2, startIdx=0, scale=2.0, isblend=false})

	local lvBg = G_addScale9Sp(iconTop, ccp(G_getW(iconTop)/2, 30), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(100, 40), {anchorCcp=ccp(0.5,0), childNum=1, opacity=180} )

	local centerLv = coordinationCommandVoApi:getCenterLv()
	G_addLb(lvBg, getCenterPoint(lvBg), G_LV()..centerLv, 20, {anchorCcp=ccp(0.5, 0.5), childNum=1})

	-- i
	G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 145, G_SH-105), 5, "coordination_info_", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}}})

	-- 格子位置的配置
	self.slotPosCfg={
		ccp(G_SW-77, G_SH-155),
		ccp(G_SW-77, G_SH-300),
		ccp(G_SW-77, G_SH-455),
		ccp(77, G_SH-155),
		ccp(77, G_SH-300),
		ccp(77, G_SH-455),
	}

	local function refreshCallFunc()
		self:showMainContent()
		self:refreshAttContent(true)
	end
	refreshCallFunc()
	-- 刷新数据
	-- coordinationCommandVoApi:refreshData(refreshCallFunc)

	-- 引导点第一个位置
	if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
		if otherGuideMgr.curStep==155 then
			otherGuideMgr:toNextStep()
		end
	end
end

function CoordinationMainDialog:showMainContent()
	-- 6个位置的部队格子
	for i = 1, 6, 1 do
		-- 背景
		local function bgTouch(object, name, tag)
			if G_checkClickEnable()==false then
				do
					return
				end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)

			if tag == 1 then
				if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
					if otherGuideMgr.curStep==157 then
						otherGuideMgr:toNextStep()
					end
				end
			end

			if (self.selectPosIndex ~= nil and self.selectPosIndex == tag) then
			else -- 刷新底部的属性展示信息以及操作按钮
				self.selectPosIndex = tag	
				self:refreshAttContent()
			end
		end
		local slotBgSp = G_addSp(self.bgLayer, self.slotPosCfg[i], "coordination_iconBg2.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=bgTouch, touchNum=1, tag=i, childNum=2})
		-- 标题
		local titleLb = G_addLb(slotBgSp, ccp(10, G_getH(slotBgSp)-3), getlocal("coordination_lb_fleet"), G_getLS(20, 18), {anchorCcp=ccp(0, 1), childNum=1})

		-- 位置数字
		G_addSp(slotBgSp, ccp(G_getW(slotBgSp)/2, G_getH(slotBgSp)/2 - 10), "coordination_posNum_"..i..".png", {anchorCcp=ccp(0.5,0.5), childNum=1})

		-- 等级
		local curLv = coordinationCommandVoApi:getCellLv(i)
		local lvLb = G_addLb(slotBgSp, ccp(G_getW(slotBgSp)-5, 3), G_LV()..curLv, G_getLS(20, 18), {anchorCcp=ccp(1, 0), childNum=1})
		table.insert(self.slotLvLbTb, lvLb)

		-- 选中框
		local selectFrame = G_addSp(slotBgSp, getCenterPoint(slotBgSp), "coordination_selectBg.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
		selectFrame:setOpacity(0)
		table.insert(self.slotSelectSpTb, selectFrame)

	end
	
	-- 协同中心以及某位置的属性信息tv
	self.attData = coordinationCommandVoApi:getMainAttInfo()
	-- local tvH = self.attTvH
	-- local tvY = G_SH - G_is5x(680, 620) - tvH
	-- local function tvCallBack(...)
	-- 	return self:eventHandler(...)
	-- end
	-- local hd = LuaEventHandler:createHandler(tvCallBack)
	-- self.attTv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvH),nil)
	-- self.attTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	-- self.attTv:setPosition(ccp(0, tvY))
	-- self.bgLayer:addChild(self.attTv, 2)

	-- self.noDataLb = G_addLb(self.bgLayer, ccp(G_SW/2, tvY+tvH/2), getlocal("tactical_pos_addAtt_no"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
    -- self.noDataLb:setVisible(false)
	-- if SizeOfTable(self.attData.cur) <=0 then
	-- 	self.noDataLb:setVisible(true)
	-- end
end

-- 刷新属性信息 showMainAtt -- 是不是展示协同中心带着的属性
function CoordinationMainDialog:refreshAttContent(showMainAtt)
    if self.attBg and tolua.cast(self.attBg, "LuaCCScale9Sprite") then
        self.attBg:removeFromParentAndCleanup(true)
        self.attBg = nil
    end
    self.attBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW, G_SH-G_is5x(560, 500)), {anchorCcp=ccp(0.5, 0), childNum=1, opacity=0})
	local bgW, bgH = G_getW(self.attBg), G_getH(self.attBg)
	local centerLvCfg = coordinationCommandVoApi:getCenterCfg()
	local mainLv = coordinationCommandVoApi:getCenterLv()
	local curLvCfg = centerLvCfg[mainLv]
	local maxCenterLv = SizeOfTable(centerLvCfg)
	local titleBg = G_addScale9Sp(self.attBg, ccp(bgW/2, bgH), "coordination_lbBg2.png", CCRect(320,110,1,1), CCSizeMake(bgW, bgH), {anchorCcp=ccp(0.5, 1), childNum=1})
	local titleStr
	local subTitleStr
	local limitLv
	if showMainAtt == true then -- 协同中心
		limitLv = coordinationCommandVoApi:getCanUpgradeLv()
		titleStr = getlocal("coordination_lb_mainTitle", {mainLv, limitLv})
		subTitleStr = getlocal("coordination_lb_attTitle")
		self.attData = coordinationCommandVoApi:getMainAttInfo(mainLv)
	elseif self.selectPosIndex ~= nil then -- 各个位置
		limitLv = curLvCfg and curLvCfg.locMaxLv or 0
		local cellLv = coordinationCommandVoApi:getCellLv(self.selectPosIndex)
		titleStr = getlocal("coordination_lb_mainTitle1", {self.selectPosIndex, cellLv, limitLv})
		subTitleStr = getlocal("coordination_lb_attTitle1", {self.selectPosIndex})
		self.attData = coordinationCommandVoApi:getAttInfoByPos(self.selectPosIndex, cellLv)
	end
	local titleLb = G_addLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg) - 50), titleStr, G_getLS(22, 20), {anchorCcp=ccp(0.5, 1), childNum=1})
	local subTitleBg = G_addSp(titleBg, ccp(G_getW(titleBg)/2, titleLb:getPositionY() - G_getH(titleLb) - 10), "newUI_titleBkg1.png", {anchorCcp=ccp(0.5, 1), childNum=1})
	local subTitleLb = G_addLb(subTitleBg, getCenterPoint(subTitleBg), subTitleStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})

	-- 属性展示的tv
	if self.attTv ~= nil then
		self.attTv:reloadData()
	end

	-- 属性展示的部分
	self:refreshAttValue()

	-- if self.noDataLb and SizeOfTable(self.attData.cur) <= 0 then
	-- 	self.noDataLb:setVisible(true)
	-- else
	-- 	self.noDataLb:setVisible(false)
	-- end

	local lbX = G_getW(titleBg)/2

	local btnBg = G_addScale9Sp(titleBg, ccp(lbX, 0), "coordination_bottomBkg.png", CCRect(110, 52, 1, 1), CCSizeMake(G_SW, 110), {anchorCcp=ccp(0.5, 0)})

	-- 进度条的背景
	local proBg = G_addScale9Sp(titleBg, ccp(lbX, subTitleBg:getPositionY()-G_getH(subTitleBg)-self.attTvH), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW, 140), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=100})

	if showMainAtt == true then -- 协同中心相关信息
		local btnStr = getlocal("coordination_lb_btnSelectSoul")
		local btnEnabled = true
		local btnPic, btnPic1 = "newUI_btn1.png", "newUI_btn1.png"
		local nextMainLv = mainLv+1
		local nextMainLvCfg = centerLvCfg[nextMainLv]
		local curExp = coordinationCommandVoApi:getTotalExp()
		local curTotalStarNum = coordinationCommandVoApi:getTotalStarNum()
		local curLvNeedExp = curLvCfg and curLvCfg.exp or 0

		-- 所有部队等级上限
		local posLvLimit = coordinationCommandVoApi:getCellMaxLv()
		local getMax, maxNeedExp = coordinationCommandVoApi:checkCenterLvGetMax()
		local cellLvMaxLb = G_addWrapLb(proBg, ccp(lbX, G_getH(proBg) - 10), getlocal("coordination_lb_cellLvLimit", {posLvLimit}), G_getLS(18,16), G_getW(proBg)-20, {anchorCcp=ccp(0.5, 1), lbType="center"})

		local proLb = G_addWrapLb(proBg, ccp(lbX, cellLvMaxLb:getPositionY()-G_getH(cellLvMaxLb)-20), " ", G_getLS(18,16), G_SW-30, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})
		
		-- 进度条
		local proY = proLb:getPositionY() - G_getH(proLb)/2 - 25

		local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("coordination_bar.png"));
		loadingProgress:setType(kCCProgressTimerTypeBar);
		loadingProgress:setMidpoint(ccp(0,0));
		loadingProgress:setBarChangeRate(ccp(1,0));
		loadingProgress:setAnchorPoint(ccp(0.5, 0.5));
		loadingProgress:setPosition(lbX, proY);
		proBg:addChild(loadingProgress,5)
	
		local loadingBg = CCSprite:createWithSpriteFrameName("coordination_barBg.png");
		loadingBg:setAnchorPoint(ccp(0.5, 0.5));
		loadingBg:setPosition(lbX, proY);
		proBg:addChild(loadingBg,4);
		
		-- 已经满级了
		if getMax == true then
			loadingProgress:setPercentage(100)
			btnStr = getlocal("alliance_lvmax")
			btnEnabled = false
		else
			local proStr
			local proLbColor = G_ColorWhite
			if curTotalStarNum < nextMainLvCfg.needStatueStars then -- 战争塑像星级的限制
				proLbColor = G_ColorRed
				proStr = getlocal("coordination_lb_nextLvNeedStarsNum", {nextMainLv, nextMainLvCfg.needStatueStars})
			else -- 经验没达到需求
				proStr = getlocal("coordination_lb_nextLvNeedExp", {curExp-curLvNeedExp, nextMainLvCfg.exp-curLvNeedExp})
			end
			proLb:setString(proStr)
			proLb:setColor(proLbColor)

			local per = (curExp-curLvNeedExp)/(nextMainLvCfg.exp-curLvNeedExp)*100
			loadingProgress:setPercentage(per)
		end

		-- 选择将魂的按钮
		local function selectSoul()
			if G_checkClickEnable()==false then
				do
					return
				end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)

			-- 战争塑像星级的限制
			if curTotalStarNum < nextMainLvCfg.needStatueStars then
				local tipStr = getlocal("coordination_tips_starNumLimit")
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
				do return end
			end

			local function upLvCallFunc()
				if G_checkCanRrefreshAfterRequest(self) == true then
					self:refreshAttContent(true)
				end
			end
			coordinationCommandVoApi:showSelectSoulSD(self.layerNum, upLvCallFunc)
		end
		local selectSoulBtn = G_addBtn(btnBg, self.layerNum, getCenterPoint(btnBg), btnStr, btnPic, btnPic1, selectSoul, {childNum=1, touchNum=1, enabled=btnEnabled, anchorCcp=ccp(0.5, 0.5)})
	elseif self.selectPosIndex ~= nil then
		proBg:setOpacity(0)
		local btnStr = getlocal("upgradeBuild")
		local btnEnabled = true
		local btnPic, btnPic1 = "newUI_btn2.png", "newUI_btn2.png"
		local cellLv = coordinationCommandVoApi:getCellLv(self.selectPosIndex)
		local maxLv = SizeOfTable(coordinationCommandVoApi:getCfg("locList")[self.selectPosIndex])
		local nextLv = math.min(maxLv, cellLv+1)
		local nextLvCfg =  coordinationCommandVoApi:getPosCfgByLv(self.selectPosIndex, nextLv)
		-- 需要消耗的道具信息
		local upProp = coordinationCommandVoApi:getCfg("upProp")
		local upItem = FormatItem(nextLvCfg.upProp)[1]
		local needNum = upItem.num
		-- 当前拥有的道具数量
		local ownPropNum = coordinationCommandVoApi:getItemNum(upItem.key)

		-- 升级按钮
		local function upLv()
			if G_checkClickEnable()==false then
				do
					return
				end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)

			-- 到了协同中心限制的等级上限
			if curLvCfg and curLvCfg.locMaxLv and cellLv >= curLvCfg.locMaxLv then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("coordination_tips_cellLvLimit"),30)
				do return end
			end

			if mainLv < nextLvCfg.cLv then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("coordination_tips_centerLvNotEnough",{nextLvCfg.cLv}),30)
				do return end
			end

			local function upLvCallFunc()
				if G_checkCanRrefreshAfterRequest(self) == true then
					self:refreshAttContent()
					self:refreshCellLv(self.selectPosIndex)
				end
			end
			coordinationCommandVoApi:upgradeCell(self.selectPosIndex, upLvCallFunc)
		end
		local upgardeCellBtn = G_addBtn(btnBg, self.layerNum, getCenterPoint(btnBg), btnStr, btnPic, btnPic1, upLv, {childNum=1, touchNum=1, enabled=btnEnabled, anchorCcp=ccp(0.5, 0.5)})
		if cellLv >= maxLv then -- 最大等级
			upgardeCellBtn:setEnabled(false)
		elseif cellLv < maxLv and ownPropNum < needNum then -- 道具不够
			upgardeCellBtn:setEnabled(false)
		end

		-- 一行标题
		local titleBg1 = G_addSp(proBg, ccp(G_getW(proBg)/2, G_getH(proBg)), "newUI_titleBkg1.png", {anchorCcp=ccp(0.5, 0), childNum=1})
		local subTitleLb1 = G_addLb(titleBg1, getCenterPoint(titleBg1), getlocal("plane_skill_info"), 20, {anchorCcp=ccp(0.5, 0.5), childNum=1})

		-- 技能展示
		local skillIconW = 120
		local skillIconBeginXTb = {G_getW(proBg)/2 - 120, G_getW(proBg)/2, G_getW(proBg)/2 + 120}
		local iconY = G_getH(proBg) - 15 - 40
		local skillTb = coordinationCommandVoApi:getSkillCfgInfoByPos(self.selectPosIndex)
		for i = 1, SizeOfTable(skillTb), 1 do
			local skillKeyTb = Split(skillTb[i], "_")
			local sId = skillKeyTb[1]
			local sLv = skillKeyTb[2]
			local skillIconStr = coordinationCommandVoApi:getSkillIcon(sId)
			local skillCfg = coordinationCommandVoApi:getSkillCfg(skillTb[i])
			local unlockNeedPosLv = skillCfg.lLv

			local function iconTouch(object, name, tag)
				local skillId = skillTb[i]
				self:showSkillInfo(skillId)
			end

			-- 图标底
			local iconBg = G_addSp(proBg, ccp(skillIconBeginXTb[i], iconY), "coordination_skillIconBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=2, layerNum=self.layerNum, callFun=iconTouch, tag=i})
			-- 技能图标
			local skillIcon = CCSprite:createWithSpriteFrameName(skillIconStr)
			skillIcon:setPosition(getCenterPoint(iconBg))
			skillIcon:setAnchorPoint(ccp(0.5, 0.5))
			skillIcon:setScale(0.7)
			iconBg:addChild(skillIcon, 1)

			local lvBkg=G_addScale9Sp(iconBg, ccp(G_getW(iconBg)/2, 0), "coordination_lvBg1.png", CCRect(5,8,1,8), CCSizeMake(50, 24), {anchorCcp=ccp(0.5, 0), childNum=2})
			if cellLv >= unlockNeedPosLv then -- 技能解锁了 (显示当前等级)
				local lvLb=G_addLb(lvBkg, G_getC(lvBkg), sLv, 16, {anchorCcp=ccp(0.5,0.5)})
			else -- 没解锁
				skillIcon:setColor(ccc3(192, 192, 192))

				local needLvLb=G_addLb(lvBkg, G_getC(lvBkg), G_LV()..unlockNeedPosLv, 16, {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
				-- 锁的图标
				G_addSp(iconBg, ccp(G_getW(iconBg)/2, G_getH(iconBg)/2), "coordination_lockIcon.png", {anchorCcp=ccp(0.5, 0.5), childNum=4})
			end

		end
		-- 道具消耗展示
		if cellLv < maxLv then
			local iconSize = 50
			local itemIcon = G_getItemIcon(upItem, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
			itemIcon:setAnchorPoint(ccp(0, 0.5))
			itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
			itemIcon:setPosition(ccp(G_getW(btnBg)/2 + 120, G_getH(btnBg)/2))
			btnBg:addChild(itemIcon, 1)

			-- 拥有数量
			local ownLb = G_addLb(btnBg, ccp(itemIcon:getPositionX()+iconSize, itemIcon:getPositionY()), getlocal("ac_redbagback_lb3", {FormatNumber(ownPropNum), FormatNumber(needNum)}), 20, {anchorCcp=ccp(0, 0.5)})
			if ownPropNum < needNum then
				ownLb:setColor(G_ColorRed)
			end
		end

	end

	for k, v in pairs(self.slotSelectSpTb) do
		v:setOpacity(0)
		if self.selectPosIndex ~= nil and self.selectPosIndex == k then
			v:setOpacity(255)
		end
	end
end

-- 技能信息展示部分
function CoordinationMainDialog:showSkillInfo(skillKey)
	local function skillBgTouch() -- 关掉
		if self.skillBg and tolua.cast(self.skillBg, "LuaCCScale9Sprite") then
			self.skillBg:removeFromParentAndCleanup(true)
			self.skillBg = nil
		end
	end
    self.skillBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=5, opacity=0, touchNum=10, layerNum=self.layerNum, callFun=skillBgTouch})
	local skillInfoBg = G_addScale9Sp(self.skillBg, ccp(G_SW - 25, G_SH-800), "coordination_skillBg.png", CCRect(92,15,30,30), CCSizeMake(400, 280), {anchorCcp=ccp(1, 0), chilNum=1, opacity=255, layerNum=self.layerNum, touchNum=11})
	
	local cellLv = coordinationCommandVoApi:getCellLv(self.selectPosIndex)

	local keyTb = Split(skillKey, "_")
	local skillId = keyTb[1]
	local skillLv = tonumber(keyTb[2])
	local skillCfg = coordinationCommandVoApi:getSkillCfg(skillKey)
	local unlockNeedPosLv = skillCfg.lLv
	local showValueIndex = skillCfg.changeIndex
	local skillDescStr, attValueTb = coordinationCommandVoApi:getSkillDesc(skillId, skillLv)

	-- 图标
	local skillIconStr, skillNameStr = coordinationCommandVoApi:getSkillIcon(skillId)
	local skillIcon = G_addSp(skillInfoBg, ccp(10, G_getH(skillInfoBg)-10), skillIconStr, {anchorCcp=ccp(0, 1), childNum=1})
	local iconScale = 70/G_getW(skillIcon)
	skillIcon:setScale(iconScale)
	-- 等级
	local lvBkg=G_addSp(skillIcon, ccp(G_getW(skillIcon), 0), "coordination_lvBg.png", {anchorCcp=ccp(1, 0), childNum=1, scale=1/iconScale})
	local lvLb=G_addLb(lvBkg, G_getC(lvBkg), skillLv, 20, {anchorCcp=ccp(0.5,0.5)})
	-- 名字
	local beginY = G_getH(skillInfoBg) - 10
	local nameLbX = 80
	local nameLb = G_addLb(skillInfoBg, ccp(nameLbX, beginY), skillNameStr, G_getLS(20, 16), {anchorCcp=ccp(0, 1)})
	beginY = beginY - G_getH(nameLb) - 5
	-- 等级、是否解锁的一行描述
	local lvLb = G_addLb(skillInfoBg, ccp(nameLbX, beginY), G_LV()..skillLv, 20, {anchorCcp=ccp(0, 1)})
	local unlockLb
	if cellLv < unlockNeedPosLv and skillLv == 1 then -- 没解锁
		unlockLb = G_addWrapLb(skillInfoBg, ccp(lvLb:getPositionX()+G_getW(lvLb)+5, beginY), getlocal("coordination_lb_skillUnlockDesc", {self.selectPosIndex, unlockNeedPosLv}), G_getLS(20, 18), 260, {anchorCcp=ccp(0, 1), fColor=G_ColorRed, lbType="left"})
	end
	if unlockLb ~= nil then
		beginY = beginY - G_getH(unlockLb) - 5
	else
		beginY = beginY - G_getH(lvLb) - 5
	end

	-- 技能描述
	local lbViewY = 110
	local lbViewW = G_getW(skillInfoBg)-nameLbX-5
	local skillDescLbView = G_addLabelView(skillInfoBg, self.layerNum, ccp(nameLbX, lbViewY), CCSizeMake(lbViewW, beginY-lbViewY), skillDescStr, {fontsize=18, lbType="left", touchNum=12})
	-- 技能解锁需要格子等级的展示
	local maxLv = 3
	local bgBeginX = G_getW(skillInfoBg) - 15
	local bgY = 35

	for i = maxLv, 1, -1 do
		-- 等级
		local lvBg = G_addSp(skillInfoBg, ccp(bgBeginX, bgY), "coordination_lvBg.png", {anchorCcp=ccp(1, 0.5), childNum=1})
		local levelLb = G_addLb(lvBg, getCenterPoint(lvBg), i, 18, {anchorCcp=ccp(0.5, 0.5)})

		-- 需要的解锁等级
		local key = skillId.."_"..i
		local sCfg = coordinationCommandVoApi:getSkillCfg(key)
		local needCellV = sCfg.lLv
		local needLvLb = G_addLb(lvBg, ccp(G_getW(lvBg)/2, 0), G_LV()..needCellV, 14, {anchorCcp=ccp(0.5, 1)})
		if cellLv < needCellV then
			needLvLb:setColor(G_ColorRed)
		end

		bgBeginX = bgBeginX - 40
	end

	-- 属性值展示
	local descLb = G_addWrapLb(skillInfoBg, ccp(nameLbX, lbViewY - 5), getlocal("coordination_lb_skillChangeValue"), G_getLS(20, 18), lbViewW, {anchorCcp=ccp(0, 1), lbType="left"})
	local attNumLbY = descLb:getPositionY() - G_getH(descLb) - 5
	local showValueTb = {}
	local beginX = nameLbX
	for i = 1, maxLv, 1 do
		local showDesc, valueTb = coordinationCommandVoApi:getSkillDesc(skillId, i)
		local sCfg = coordinationCommandVoApi:getSkillCfg(skillId.."_"..i)
		local needCellV = sCfg.lLv
		if valueTb and valueTb[showValueIndex] then
			local lbColor

			if skillLv == i and cellLv >= sCfg.lLv then
				lbColor = ccc3(243, 209, 92)
			else
				lbColor = ccc3(77, 192, 255)
			end

			local valueLb = G_addLb(skillInfoBg, ccp(beginX, attNumLbY), valueTb[showValueIndex], 18, {anchorCcp=ccp(0, 1), fColor=lbColor})
			beginX = beginX + G_getW(valueLb)
			if i ~= maxLv then
				local split = G_addLb(skillInfoBg, ccp(beginX, attNumLbY), "/ ", 18, {anchorCcp=ccp(0, 1), fColor=ccc3(77, 192, 255)})
				beginX = beginX + G_getW(split)
			end
		end
	end	
end

function CoordinationMainDialog:refreshAttValue()
	local bgH = self.attTvH
	local bgY = G_SH - G_is5x(680, 620) - bgH

    if self.attValueBg and tolua.cast(self.attValueBg, "LuaCCScale9Sprite") then
        self.attValueBg:removeFromParentAndCleanup(true)
        self.attValueBg = nil
    end
    local attValueBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, bgY), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW, bgH), {anchorCcp=ccp(0.5, 0), childNum=2, opacity=0})
	self.attValueBg = attValueBg
	local cellHeight = 35
	local attInfo = coordinationCommandVoApi:formatAttInfo(self.attData.cur, self.attData.next)
	local lineNum = math.ceil(SizeOfTable(attInfo)/2)
	for i = 1, lineNum, 1 do
		local attBg = G_addScale9Sp(attValueBg, ccp(G_SW/2, bgH - (i-1)*cellHeight), "coordination_attBg.png", CCRect(10,19,1,1), CCSizeMake(G_SW, cellHeight), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=255})
		if i%2 ~= 0 then
			attBg:setOpacity(0)
		end

		local eachLineAttNum = 2
		for ii = 1, eachLineAttNum, 1 do
			local attIndex = (i-1)*eachLineAttNum + ii
			if attInfo[attIndex] then
				local attData = attInfo[attIndex]
				local nameLbX, valueLbx = 10, 150
				if ii == 2 then
					nameLbX, valueLbx = 320, 460
				end
				local lb1 = G_addWrapLb(attBg, ccp(nameLbX, G_getH(attBg)/2), attData.nStr..attData.vStr, G_getLS(18, 16), 170, {anchorCcp=ccp(0, 0.5), lbType="left"})
				if attData.vStr_next then -- 下一级属性值
					G_addWrapLb(attBg, ccp(valueLbx, G_getH(attBg)/2), attData.vStr_next, G_getLS(18, 14), 170, {anchorCcp=ccp(0, 0.5), lbType="left", fColor=G_ColorGreenNew})
				end
			end
		end
	end
end

-- 刷新格子
function CoordinationMainDialog:refreshCellLv(posIndex)
	local function refreshLb(idx)
		if self.slotLvLbTb and self.slotLvLbTb[idx] then
			-- 等级
			if tolua.cast(self.slotLvLbTb[idx], "CCLabelTTF") then
				local curLv = coordinationCommandVoApi:getCellLv(idx)
				self.slotLvLbTb[idx]:setString(G_LV()..curLv)
			end
		end
	end
	if posIndex then -- 刷新某一个
		refreshLb(posIndex)
	else -- 全部刷新
		for i=1, 6, 1 do
			refreshLb(i)
		end
	end
end


