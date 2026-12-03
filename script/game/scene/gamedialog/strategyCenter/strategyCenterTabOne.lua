--[[
	基础战略
]]
strategyCenterTabOne = {}

function strategyCenterTabOne:create(parent, topPosY)
	self.layerNum = parent.layerNum
	self.topPosY = topPosY
	
	G_ap("public/strategyCenter/acyswj_images2",1)
	G_ap("boatImage/newUI2/newUI_iconFlicker")
	self.bgLayer = CCLayer:create()
	self:initUI()
	return self.bgLayer
end

function strategyCenterTabOne:initUI()
	local function onLoadWebImage(fn, webImage)
        if self and self.bgLayer and tolua.cast(self.bgLayer, "CCLayer") then
            webImage:setAnchorPoint(ccp(0.5, 1))
            webImage:setPosition(G_VisibleSizeWidth / 2, self.topPosY)
            self.bgLayer:addChild(webImage)
        end
    end
	-- LuaCCWebImage:createWithURL(G_downloadUrl("function/strategyCenter_bg1.jpg"), onLoadWebImage)

    -- local spaceLine = LuaCCScale9Sprite:createWithSpriteFrameName("sci_spaceLine1.png", CCRect(0, 2, 640, 4), function()end)
    local spaceLine = LuaCCSprite:createWithSpriteFrameName("sc_tab1_mid_bg.png",function()end)
	-- spaceLine:setContentSize(CCSizeMake(spaceLine:getContentSize().width, 355))
    spaceLine:setAnchorPoint(ccp(0,0))
    spaceLine:setPosition(ccp(0,G_SH - 452))
    self.bgLayer:addChild(spaceLine, 1)
    local spaceBg = CCNode:create()--CCLayerColor(ccc4(0, 0, 0, 255))
    spaceBg:setContentSize(CCSizeMake(spaceLine:getContentSize().width,305))
    spaceBg:setAnchorPoint(ccp(0, 0))
    spaceBg:setPosition(ccp(0,0))
    spaceLine:addChild(spaceBg)

	local topLevelBg = CCSprite:createWithSpriteFrameName("newUI_line6.png")
	topLevelBg:setAnchorPoint(ccp(0.5, 1))
	topLevelBg:setPosition(ccp(spaceBg:getContentSize().width / 2, spaceBg:getContentSize().height - 3))
	spaceBg:addChild(topLevelBg)
	self.scMaxLevel = strategyCenterVoApi:getMaxLevel(1)
	local scLevel = strategyCenterVoApi:getLevel(1)
	local levelLb = GetTTFLabel(getlocal("fightLevel", {scLevel}), 24, true)
	levelLb:setAnchorPoint(ccp(0.5, 1))
	levelLb:setPosition(ccp(topLevelBg:getContentSize().width / 2, topLevelBg:getContentSize().height - 8))
	topLevelBg:addChild(levelLb)

	local function playUpgradeEffect(callback)
		local firstFrameSp = CCSprite:createWithSpriteFrameName("sce_upgradeEffect_one_1.png")
	    G_setBlendFunc(firstFrameSp, GL_SRC_ALPHA, GL_ONE)
		firstFrameSp:setScale(2)
	    local frameArray = CCArray:create()
	    for i = 1, 10 do
	        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("sce_upgradeEffect_one_" .. i .. ".png")
	        frameArray:addObject(frame)
	    end
	    local animation = CCAnimation:createWithSpriteFrames(frameArray, 0.1)
	    local animate = CCAnimate:create(animation)
	    firstFrameSp:runAction(CCSequence:createWithTwoActions(animate, CCCallFunc:create(function()
	    	firstFrameSp:removeFromParentAndCleanup(true)
	    	firstFrameSp = nil
	    	if type(callback) == "function" then
	    		callback()
	    	end
	    end)))
	    firstFrameSp:setPosition(ccp(topLevelBg:getPositionX(), topLevelBg:getPositionY() - topLevelBg:getContentSize().height / 2))
	    spaceBg:addChild(firstFrameSp, 3)
	end

	-- local function onClickInfoBtn(tag, obj)
    --     if G_checkClickEnable() == false then
    --         do return end
    --     else
    --         base.setWaitTime = G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     local tabStr = { getlocal("strategyCenter_basicsDesc1"), 
    --     				getlocal("strategyCenter_newBasicsDesc2"), 
    --     				getlocal("strategyCenter_basicsDesc3"), 
    --     				getlocal("strategyCenter_basicsDesc4")  }
    --     require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
    --     tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("activity_baseLeveling_ruleTitle"), tabStr, nil, 25)
    -- end
    -- local infoBtn = GetButtonItem("i_sq_Icon1.png", "i_sq_Icon2.png", "i_sq_Icon1.png", onClickInfoBtn)
    -- local infoMenu = CCMenu:createWithItem(infoBtn)
    -- infoMenu:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
    -- infoMenu:setPosition(ccp(0, 0))
    -- infoBtn:setAnchorPoint(ccp(1, 1))
    -- infoBtn:setScale(0.8)
    -- infoBtn:setPosition(ccp(spaceBg:getContentSize().width - 20, spaceBg:getContentSize().height - 20))
    -- spaceBg:addChild(infoMenu)

	local progressBarSp = CCSprite:createWithSpriteFrameName("sci_progressBar.png")
	local progressBarBg = LuaCCScale9Sprite:createWithSpriteFrameName("sci_progressBarBg.png", CCRect(10, 10, 2, 2), function()end)
	progressBarBg:setContentSize(CCSizeMake(spaceBg:getContentSize().width - 30, progressBarSp:getContentSize().height + 2))
	progressBarBg:setAnchorPoint(ccp(0.5, 1))
	progressBarBg:setPosition(ccp(spaceBg:getContentSize().width / 2, 248))
	spaceBg:addChild(progressBarBg)

	local progressBar = CCProgressTimer:create(progressBarSp)
	progressBar:setType(kCCProgressTimerTypeBar)
	progressBar:setBarChangeRate(ccp(1, 0))
	progressBar:setMidpoint(ccp(0, 1))
	progressBar:setPosition(progressBarBg:getContentSize().width / 2, progressBarBg:getContentSize().height / 2)
	progressBar:setScaleX(progressBarBg:getContentSize().width / progressBar:getContentSize().width)
	progressBarBg:addChild(progressBar)
	local curExp, maxExp = strategyCenterVoApi:getExp(1), strategyCenterVoApi:getExpMax(scLevel, 1)
	progressBar:setPercentage(curExp / maxExp * 100)
	local expLabel = GetTTFLabel(curExp .. "/" .. maxExp, 18, true)
	expLabel:setPosition(progressBarBg:getContentSize().width / 2, progressBarBg:getContentSize().height / 2)
	progressBarBg:addChild(expLabel)


	--技能点相关
	local skillPointBg = CCSprite:createWithSpriteFrameName("newUI_bkg24.png")
	skillPointBg:setAnchorPoint(ccp(0, 0))
	skillPointBg:setPosition(0, G_SH - 492)
	self.bgLayer:addChild(skillPointBg)

	local skillPoint = strategyCenterVoApi:getSkillPoint(1)
	local jcSkillProp = strategyCenterVoApi:getStrategyCenterCfg().strategy1.jcSkillProp
	local cost = FormatItem(jcSkillProp,nil,true)[1]
	local skillPointIcon = G_addItem(skillPointBg, self.layerNum + 1,G_getPosByParentCenter(skillPointBg,ccp(-134,-0.5)),50, cost, {isHideInfoPanelNum = true,isHideHasNum = true,isNoBg = true,anchorCcp=ccp(0.5,0.5), touchNum=5})
	
	local skillPointNumLb = GetTTFLabel(tostring(skillPoint), 26, true)
	skillPointNumLb:setAnchorPoint(ccp(0, 0.5))
	skillPointNumLb:setPosition(G_getPx(skillPointIcon) + 35 ,G_getPy(skillPointIcon))
	skillPointNumLb:setColor(ccc3(254,194,54))
	skillPointBg:addChild(skillPointNumLb, 1)

	local function playSkillPointEffect(newSkillPoint)
		local seqArr = CCArray:create()
		seqArr:addObject(CCScaleTo:create(0.2, 3.0))
		seqArr:addObject(CCScaleTo:create(0.2, 1.0))
		seqArr:addObject(CCCallFunc:create(function()
			skillPointNumLb:setString(tostring(newSkillPoint))
			self.resetPointBtn:setPositionX(skillPointNumLb:getPositionX() + skillPointNumLb:getContentSize().width + 10)
		end))
		skillPointNumLb:runAction(CCSequence:create(seqArr))
	end
	local function onClickResetPoint(tag, obj)
		if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local costNum = strategyCenterVoApi:getResetPointCost(1)
		local buyAirshipHandler = function()
			local gems = playerVoApi:getGems()
			if gems < costNum then
				GemsNotEnoughDialog(nil, nil, costNum - gems, self.layerNum + 1, costNum)
				do return end
			end
			strategyCenterVoApi:requestResetPoint(function()
				playerVoApi:setGems(playerVoApi:getGems() - costNum)
				skillPoint = strategyCenterVoApi:getSkillPoint(1)
				playSkillPointEffect(skillPoint)
				-- skillPointNumLb:setString(tostring(skillPoint))
				self.resetPointBtn:setEnabled(strategyCenterVoApi:getCostSkillPoint(1) > 0)
				if self.skillTv then
					self.skillTv:reloadData()
				end
			end, 1)
		end
		-- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyAirshipHandler,getlocal("dialog_title_prompt"),getlocal("strategyCenter_resetPointTips", {costNum}),nil,self.layerNum + 1)
		local cost = FormatItem({u={gem=costNum}})[1]
		strategyCenterVoApi:showUseDialog(self.layerNum,cost,buyAirshipHandler)
	end
	
	local resetPointBtn = GetButtonItem("hcgc_refreshBtn.png", "hcgc_refreshBtn.png", "hcgc_refreshBtn.png", onClickResetPoint)
	resetPointBtn:setAnchorPoint(ccp(0, 0.5))
	resetPointBtn:setPosition(G_getPx(skillPointNumLb) + G_getW(skillPointNumLb,true) + 10,G_getPy(skillPointNumLb))
	local resetPointMenu = CCMenu:createWithItem(resetPointBtn)
	resetPointMenu:setPosition(ccp(0, 0))
	resetPointMenu:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
	skillPointBg:addChild(resetPointMenu)
	self.resetPointBtn = resetPointBtn
	self.resetPointBtn:setEnabled(strategyCenterVoApi:getCostSkillPoint(1) > 0)

	local contentLeftBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2), function()end)
	contentLeftBg:setContentSize(CCSizeMake(298, 200))
	contentLeftBg:setAnchorPoint(ccp(0, 0))
	contentLeftBg:setPosition(ccp(20,16))
	-- contentLeftBg:setOpacity(255 * 0.6)
	spaceBg:addChild(contentLeftBg)
	local contentRightBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2), function()end)
	contentRightBg:setContentSize(CCSizeMake(298, 200))
	contentRightBg:setAnchorPoint(ccp(0, 0))
	contentRightBg:setPosition(ccp(322,16))
	-- contentRightBg:setOpacity(255 * 0.6)
	spaceBg:addChild(contentRightBg)

	G_addSp(contentLeftBg,ccp(149,186.5),"sc_title_xs.png",{anchorCcp=ccp(0.5,0.5)})
	local titleLb1 = GetTTFLabel(getlocal("strategyCenter_expTransform"), G_isAsia() and 20 or 18, true)
	-- local titleLine1Left = CCSprite:createWithSpriteFrameName("sci_titleLine1.png")
	-- local titleLine1Right = CCSprite:createWithSpriteFrameName("sci_titleLine1.png")
	-- titleLine1Left:setAnchorPoint(ccp(0, 0.5))
	-- titleLine1Left:setPosition(5, contentLeftBg:getContentSize().height - 5 - titleLb1:getContentSize().height / 2)
	-- titleLine1Right:setFlipX(true)
	-- titleLine1Right:setAnchorPoint(ccp(1, 0.5))
	-- titleLine1Right:setPosition(contentLeftBg:getContentSize().width - 5, contentLeftBg:getContentSize().height - 5 - titleLb1:getContentSize().height / 2)
	-- contentLeftBg:addChild(titleLine1Left)
	-- contentLeftBg:addChild(titleLine1Right)
	titleLb1 = nil
	local titleLb1Width = contentLeftBg:getContentSize().width - 10 --- titleLine1Left:getContentSize().width - titleLine1Right:getContentSize().width
	titleLb1 = GetTTFLabel(getlocal("strategyCenter_expTransform"), G_isAsia() and 20 or 18, CCSizeMake(titleLb1Width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-bold")
	titleLb1:setPosition(149.5,186.5)
	titleLb1:setColor(ccc3(254,194,54))
	contentLeftBg:addChild(titleLb1,1)

	self.ownResLbTb, self.costResLbTb = {}, {}
	local resPosY = titleLb1:getPositionY() - titleLb1:getContentSize().height / 2 - 10
	self.costResTb, self.costResNum = strategyCenterVoApi:getBasicsCostRes(scLevel)

	for k, resKey in ipairs(self.costResTb) do
		local resIcon = CCSprite:createWithSpriteFrameName(G_getResourceIcon(resKey))
		resIcon:setAnchorPoint(ccp(0, 0.5))
		resIcon:setPositionX(30)

		resIcon:setPositionY(resPosY - resIcon:getContentSize().height / 2)
		resPosY = resPosY - resIcon:getContentSize().height - 3

		contentLeftBg:addChild(resIcon)
		local ownResNum = playerVoApi:getResByrkey(resKey)
		local ownResLb = GetTTFLabel(FormatNumber(ownResNum), 18)
		local costResLb = GetTTFLabel("/" .. FormatNumber(self.costResNum[k]), 18)
		if ownResNum < self.costResNum[k] then
			ownResLb:setColor(G_ColorRed)
		end
		ownResLb:setAnchorPoint(ccp(0, 0.5))
		ownResLb:setPosition(ccp(resIcon:getPositionX() + resIcon:getContentSize().width, resIcon:getPositionY()))
		contentLeftBg:addChild(ownResLb)
		costResLb:setAnchorPoint(ccp(0, 0.5))
		costResLb:setPosition(ccp(ownResLb:getPositionX() + ownResLb:getContentSize().width, resIcon:getPositionY()))
		contentLeftBg:addChild(costResLb)
		self.ownResLbTb[k] = ownResLb
		self.costResLbTb[k] = costResLb
	end
	local curTransformCount = strategyCenterVoApi:getExpTransformCount()
	local maxTransformCount = strategyCenterVoApi:getExpTransformMaxCount()
	local function onClickTransform(tag, obj)
		if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        for k, resKey in ipairs(self.costResTb) do
			local ownResNum = playerVoApi:getResByrkey(resKey)
			if self.realNeed then
				if ownResNum < self.realNeed then
					G_showTipsDialog(getlocal("resourcelimit"))
					do return end
				end
			else
				if ownResNum < self.costResNum[k] then
					G_showTipsDialog(getlocal("resourcelimit"))
					do return end
				end
			end
		end
        strategyCenterVoApi:requestExpTransform(function(args)
        	if self.realNeed then
	        	for k, resKey in ipairs(self.costResTb) do
	        		playerVoApi:useResNum(resKey, self.realNeed)
	        	end
        	else
	        	for k, resKey in ipairs(self.costResTb) do
	        		playerVoApi:useResNum(resKey, self.costResNum[k])
	        	end
        	end

        	G_showTipsDialog(getlocal("strategyCenter_basicsDonateTips", {strategyCenterVoApi:getTransformExp()}))
        	if args and args.tranexpbr then
        		G_showRewardTip(args.tranexpbr)
        	end
			curTransformCount = strategyCenterVoApi:getExpTransformCount()
			if curTransformCount >= maxTransformCount then
				self.transformBtn:setEnabled(false)
				self.transformCountLb:setString(getlocal("strategyCenter_notCountTips"))
			else
				self.transformCountLb:setString(getlocal("exchangeNum", {curTransformCount, maxTransformCount}))
			end
			local oldSCLevel = scLevel
			scLevel = strategyCenterVoApi:getLevel(1)

			self:refreshResChange(scLevel)

			curExp, maxExp = strategyCenterVoApi:getExp(1), strategyCenterVoApi:getExpMax(scLevel, 1)
			progressBar:setPercentage(curExp / maxExp * 100)
			expLabel:setString(curExp .. "/" .. maxExp)
			if scLevel > oldSCLevel then
				if scLevel == self.scMaxLevel then
					self.transformBtn:setEnabled(false)
				end
				playUpgradeEffect(function() levelLb:setString(getlocal("fightLevel", {scLevel})) end)
				skillPoint = strategyCenterVoApi:getSkillPoint(1)
				playSkillPointEffect(skillPoint)
	        	-- skillPointNumLb:setString(tostring(skillPoint))
	        	if self.skillTv then
	    			self.skillTv:reloadData()
	    		end
			end
        end)
	end
	local transformBtnScale = 0.75
	local transformBtn = GetButtonItem("newUI_btn3.png", "newUI_btn3.png", "newUI_btn3.png", onClickTransform, 11, getlocal("nbSkill_exchange"), (G_isAsia() and 22 or 20) / transformBtnScale)
	transformBtn:setScale(transformBtnScale)
	transformBtn:setAnchorPoint(ccp(0.5, 0.5))
	transformBtn:setPosition(230,28.5)
	local transformMenu = CCMenu:createWithItem(transformBtn)
	transformMenu:setPosition(ccp(0,0))
	transformMenu:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
	contentLeftBg:addChild(transformMenu)

	local transformCountLbStr = getlocal("ac_dbzb_task_limit", {curTransformCount, maxTransformCount})
	if curTransformCount >= maxTransformCount then
		transformBtn:setEnabled(false)
		transformCountLbStr = getlocal("strategyCenter_notCountTips")
	end
	local transformCountLb = GetTTFLabelWrap(transformCountLbStr, 18, CCSizeMake(145, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
	transformCountLb:setAnchorPoint(ccp(0, 0.5))
	transformCountLb:setPosition(ccp(32,27))
	contentLeftBg:addChild(transformCountLb)

	self.transformBtn = transformBtn
	self.transformCountLb = transformCountLb
	if scLevel == self.scMaxLevel then
		self.transformBtn:setEnabled(false)
	end

	G_addSp(contentRightBg,ccp(149,186.5),"sc_title_xs.png",{anchorCcp=ccp(0.5,0.5)})
	local titleLb2 = GetTTFLabel(getlocal("strategyCenter_heroDispatch"), G_isAsia() and 20 or 18, true)
	-- local titleLine2Left = CCSprite:createWithSpriteFrameName("sci_titleLine1.png")
	-- local titleLine2Right = CCSprite:createWithSpriteFrameName("sci_titleLine1.png")
	-- titleLine2Left:setAnchorPoint(ccp(0, 0.5))
	-- titleLine2Left:setPosition(5, contentRightBg:getContentSize().height - 5 - titleLb2:getContentSize().height / 2)
	-- titleLine2Right:setFlipX(true)
	-- titleLine2Right:setAnchorPoint(ccp(1, 0.5))
	-- titleLine2Right:setPosition(contentRightBg:getContentSize().width - 5, contentRightBg:getContentSize().height - 5 - titleLb2:getContentSize().height / 2)
	-- contentRightBg:addChild(titleLine2Left)
	-- contentRightBg:addChild(titleLine2Right)
	titleLb2 = nil
	local titleLb2Width = contentRightBg:getContentSize().width - 10 -- titleLine2Left:getContentSize().width - titleLine2Right:getContentSize().width
	titleLb2 = GetTTFLabelWrap(getlocal("strategyCenter_heroDispatch"), G_isAsia() and 20 or 18, CCSizeMake(titleLb2Width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-bold")
	titleLb2:setPosition(149.5,186.5)
	titleLb2:setColor(ccc3(254,194,54))
	contentRightBg:addChild(titleLb2,1)

	local iconBg = LuaCCScale9Sprite:createWithSpriteFrameName("alien_stone_icon_bg.png", CCRect(45, 45, 1, 1), function()
		local dispatchState = strategyCenterVoApi:getHeroDispatchState()
		if dispatchState == 0 then
			strategyCenterVoApi:showHeroDispatchSmallDialog(self.layerNum + 1, function()
				self:refreshHeroDispatch()
			end)
		elseif dispatchState == 1 then --正在派遣中
			G_showTipsDialog(getlocal("strategyCenter_dispatchingTips"))
		elseif dispatchState == 2 then --领取派遣奖励
			local rewardTb = strategyCenterVoApi:getHeroDispatchReward()
			strategyCenterVoApi:requestRewardDispatch(function(rewardList)
				G_showTipsDialog(getlocal("receivereward_received_success"))
				for k, v in pairs(rewardTb) do
					if v.key == "strategyBasicExp" then
						table.insert(rewardList, v)
						do break end
					end
				end
				for k, v in pairs(rewardList) do
					if v.key and v.id then
						G_addPlayerAward(v.type, v.key, v.id, v.num, nil, true)
					end
				end
				G_showRewardTip(rewardList)
				self:refreshHeroDispatch()
				local oldSCLevel = scLevel
				scLevel = strategyCenterVoApi:getLevel(1)
	        	curExp, maxExp = strategyCenterVoApi:getExp(1), strategyCenterVoApi:getExpMax(scLevel, 1)
				progressBar:setPercentage(curExp / maxExp * 100)
				expLabel:setString(curExp .. "/" .. maxExp)
				if scLevel > oldSCLevel then
					playUpgradeEffect(function() levelLb:setString(getlocal("fightLevel", {scLevel})) end)
					skillPoint = strategyCenterVoApi:getSkillPoint(1)
					playSkillPointEffect(skillPoint)
	        		-- skillPointNumLb:setString(tostring(skillPoint))
	        		self:refreshResChange(scLevel)

					if self.skillTv then
	        			self.skillTv:reloadData()
	        		end
	        	end
			end)
		elseif dispatchState == 3 then
			G_showTipsDialog(getlocal("strategyCenter_dispatchCompleteTips"))
		end
	end)
	iconBg:setContentSize(CCSizeMake(90, 90))
	iconBg:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
	iconBg:setPosition(ccp(contentRightBg:getContentSize().width / 2, contentRightBg:getContentSize().height / 2))
	contentRightBg:addChild(iconBg)
	local addSp = CCSprite:createWithSpriteFrameName("newUI_plusBtn1.png")
	addSp:setPosition(45,45)
	iconBg:addChild(addSp)
	addSp:setOpacity(100)
	local heroTipsLb = GetTTFLabelWrap(getlocal("strategyCenter_clickDispatch"), G_isAsia() and 22 or 20, CCSizeMake(contentRightBg:getContentSize().width - 10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-bold")
	heroTipsLb:setAnchorPoint(ccp(0.5, 0.5))
	heroTipsLb:setPosition(ccp(150,28.5))
	contentRightBg:addChild(heroTipsLb)
	self.iconBg = iconBg
	self.heroTipsLb = heroTipsLb
	self:refreshHeroDispatch()

        -- G_showSureAndCancle(getlocal("strategyCenter_resetPointTips", {costNum}), function()
        -- 	local gems = playerVoApi:getGems()
	    --     if gems < costNum then
	    --         GemsNotEnoughDialog(nil, nil, costNum - gems, self.layerNum + 1, costNum)
	    --         do return end
	    --     end
        -- 	strategyCenterVoApi:requestResetPoint(function()
        -- 		playerVoApi:setGems(playerVoApi:getGems() - costNum)
        -- 		skillPoint = strategyCenterVoApi:getSkillPoint(1)
        -- 		playSkillPointEffect(skillPoint)
        -- 		-- skillPointNumLb:setString(tostring(skillPoint))
        -- 		self.resetPointBtn:setEnabled(strategyCenterVoApi:getCostSkillPoint(1) > 0)
        -- 		if self.skillTv then
        -- 			self.skillTv:reloadData()
        -- 		end
        -- 	end, 1)
        -- end)
	-- end

	local skillList, skadd1 = strategyCenterVoApi:getSkillList(1)
	local skillTvSize = CCSizeMake(G_VisibleSizeWidth,G_SH - 512)
	local skillTv = G_createTableView(skillTvSize, SizeOfTable(skillList), CCSizeMake(skillTvSize.width, 150), function(cell, cellSize, idx, cellNum)
		local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2), function()end)
		cellBg:setContentSize(CCSizeMake(skillTvSize.width,145))
		cellBg:setPosition(ccp(cellSize.width / 2, cellSize.height / 2))
		cellBg:setAnchorPoint(ccp(0.5, 0.5))
		cell:addChild(cellBg)

		local titleBg = G_addSp(cellBg,ccp(0,145),"newUI_bkg25.png",{anchorCcp=ccp(0,1)})
		
		local cellTitleLb = GetTTFLabel(getlocal("strategyCenter_basicsSkillTitle",{idx+1}),G_getLS(20,18), true)
		cellTitleLb:setPosition(ccp(G_getW(titleBg) / 2,G_getH(titleBg) / 2))
		titleBg:addChild(cellTitleLb)

		for k, skillId in pairs(skillList[idx + 1]) do
			local skillCfgData = strategyCenterVoApi:getSkillCfgData(skillId)
			if skillCfgData then
				local skillIcon = LuaCCSprite:createWithSpriteFrameName(skillCfgData.icon, function()
					strategyCenterVoApi:showSkillDetailsSmallDialog(self.layerNum + 1, skillId, function()
						skillPoint = strategyCenterVoApi:getSkillPoint(1)
						playSkillPointEffect(skillPoint)
        				-- skillPointNumLb:setString(tostring(skillPoint))
        				self.resetPointBtn:setEnabled(strategyCenterVoApi:getCostSkillPoint(1) > 0)
        				if self.skillTv then
		        			self.skillTv:reloadData()
		        		end
					end)
				end)
				skillIcon:setTouchPriority( - (self.layerNum - 1) * 20 - 2)
				-- skillIcon:setScale(90 / skillIcon:getContentSize().width)
				skillIcon:setScale(0.7)
				skillIcon:setAnchorPoint(ccp(0.5, 1))
				if k == 1 then
					skillIcon:setPositionX(cellBg:getContentSize().width * 0.38 - skillIcon:getContentSize().width * skillIcon:getScale() - G_getLS(50, 65))
				elseif k == 2 then
					skillIcon:setPositionX(cellBg:getContentSize().width * 0.38)
				elseif k == 3 then
					skillIcon:setPositionX(cellBg:getContentSize().width * 0.38 + skillIcon:getContentSize().width * skillIcon:getScale() + G_getLS(50, 65))
				end
				skillIcon:setPositionY(cellBg:getContentSize().height - 46)
				cellBg:addChild(skillIcon)
				local skillLevel = strategyCenterVoApi:getSkillLevel(skillId)
				local skillLevelBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(4, 4, 1, 1), function()end)
				skillLevelBg:setContentSize(CCSizeMake(skillIcon:getContentSize().width - 6, 22))
				skillLevelBg:setAnchorPoint(ccp(0.5, 0))
				skillLevelBg:setPosition(ccp(skillIcon:getContentSize().width / 2, 3))
				skillLevelBg:setOpacity(255 * 0.55)
				skillIcon:addChild(skillLevelBg, 1)
				local skillLevelLb = GetTTFLabel(getlocal("fightLevel", {skillLevel}), 18)
				skillLevelLb:setPosition(ccp(skillLevelBg:getContentSize().width / 2, skillLevelBg:getContentSize().height / 2))
				skillLevelBg:addChild(skillLevelLb)
				local canUp = strategyCenterVoApi:isCanUpgrade(skillId, skillLevel)
				if skillLevel <= 0 and not canUp then
					skillLevelLb:setString("")
					skillLevelBg:setVisible(false)
					local skillIconGray = GraySprite:createWithSpriteFrameName(skillCfgData.icon)
					skillIconGray:setPosition(ccp(skillIcon:getContentSize().width / 2, skillIcon:getContentSize().height / 2))
					skillIcon:addChild(skillIconGray)
					G_addSp(skillIcon, ccp(G_getW(skillIcon), G_getH(skillIcon)), "newUI_lock.png", {scale = 0.7,anchorCcp=ccp(1,1), childNum=2}) 
				end
				local skillNameLb = GetTTFLabel(getlocal(skillCfgData.skillName), G_getLS(18, 16))
				skillNameLb:setAnchorPoint(ccp(0.5, 1))
				skillNameLb:setPosition(ccp(skillIcon:getPositionX(), skillIcon:getPositionY() - skillIcon:getContentSize().height * skillIcon:getScale()))
				cellBg:addChild(skillNameLb)
				if canUp then
					-- local canUpgradeBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(4, 4, 1, 1), function()end)
					-- canUpgradeBg:setContentSize(CCSizeMake(skillIcon:getContentSize().width - 6, 22))
					-- canUpgradeBg:setAnchorPoint(ccp(0.5, 1))
					-- canUpgradeBg:setPosition(ccp(skillIcon:getContentSize().width / 2, skillIcon:getContentSize().height - 3))
					-- canUpgradeBg:setOpacity(255 * 0.55)
					-- skillIcon:addChild(canUpgradeBg, 1)
					-- local canUpgradeLb = GetTTFLabel(getlocal("strategyCenter_canUpgradeText"), 18)
					-- canUpgradeLb:setPosition(ccp(canUpgradeBg:getContentSize().width / 2, canUpgradeBg:getContentSize().height / 2))
					-- canUpgradeLb:setColor(ccc3(24, 255, 0))
					-- canUpgradeBg:addChild(canUpgradeLb)
					local canSp = G_addSp(skillIcon, ccp(G_getW(skillIcon), G_getH(skillIcon)), "newUI_arrow4.png", {scale = 2,anchorCcp=ccp(0.5,0.5), childNum=2}) 

					canSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(
						CCMoveBy:create(0.3,CCPointMake(0,-6)), CCMoveBy:create(0.3,CCPointMake(0,6))
					)))
				end
			end
		end

		local addSkillBg = G_addSp(cellBg,ccp(G_SW,0),"sc_tab1_cell_bg.png",{anchorCcp=ccp(1,0)})

		--新加的技能 
		local addSkillId = "sk" .. (idx + 1)
		local picName = "strategy_skill_" .. addSkillId .. ".png"
		local scale = 1
		local skillSp =G_addSp(cellBg, ccp(G_getW(cellBg) - 70, G_getH(cellBg) * 0.5 + 10), 
                            picName, { callFun = function ()
                            	strategyCenterVoApi:showNormalExSkillSmallDialog(self.layerNum + 1, addSkillId, 1, function()
			        				if self.skillTv then
					        			self.skillTv:reloadData()
					        		end
                            	end)
                            end, layerNum = self.layerNum,  scale = scale, anchorCcp = ccp(0.5, 0.5)} )

        G_addLb(addSkillBg, ccp(G_getW(addSkillBg) * 0.5 + 13,15), getlocal("strategyCenter_ex_name_sk" .. (idx + 1)), 20, 
                    { scale = 1/scale, anchorCcp = ccp(0.5, 0.5), fColor = G_ColorWhite })
          
	end)
	skillTv:setTableViewTouchPriority( - (self.layerNum - 1) * 20 - 3)
	skillTv:setPosition(ccp((G_VisibleSizeWidth - skillTvSize.width) / 2, 15))
	self.bgLayer:addChild(skillTv, 1)
	self.skillTv = skillTv

	--资源转换刷新
  	self.resChangeListener = function(eventKey, eventData)
  		self:refreshResChange()
 	end
  	eventDispatcher:addEventListener("strategy.center.reschange", self.resChangeListener)

  	self:refreshResChange()
end

--刷新资源转换的显示 
function strategyCenterTabOne:refreshResChange()
	local scLevel = strategyCenterVoApi:getLevel(1)
	self.costResTb, self.costResNum = strategyCenterVoApi:getBasicsCostRes(scLevel)
	self.realNeed = nil

	for k, resKey in ipairs(self.costResTb) do

		local ownResNum = playerVoApi:getResByrkey(resKey)
		local ownResLb = tolua.cast(self.ownResLbTb[k], "CCLabelTTF")
		local costResLb = tolua.cast(self.costResLbTb[k], "CCLabelTTF")
		if ownResLb and costResLb then

			local costResNum = self.costResNum[k]
		    local zyfsVoApi = nil --G_getVoApi("zyfs") 
		    local realNeed = nil --zyfsVoApi:haveEffect(2, resKey, costResNum)

			ownResLb:setString(FormatNumber(ownResNum))
			costResLb:setString("/" .. FormatNumber(costResNum))
			costResLb:setPositionX(ownResLb:getPositionX() + ownResLb:getContentSize().width)
			costResLb:removeAllChildrenWithCleanup(true)

			if realNeed then
                --加上斜线
                -- local line = G_addSp(costResLb, ccp(G_getW(costResLb) * 0.5, G_getH(costResLb) * 0.5), "zyfs_line.png", {anchorCcp = ccp(0.5, 0.5)})
                -- line:setScale( 40 / G_getW(line) )
                -- line:setRotation(40)

                local realLb = GetTTFLabel(FormatNumber(realNeed), 18)
                realLb:setAnchorPoint(ccp(0, 0.5))
                costResLb:addChild(realLb)
                realLb:setPosition(G_getW(costResLb) + 15, G_getH(costResLb) * 0.5)
                realLb:setColor(costResLb:getColor())
			end
			self.realNeed = realNeed
			if realNeed then
				if ownResNum < realNeed then
					ownResLb:setColor(G_ColorRed)
				else
					ownResLb:setColor(G_ColorGreen)
				end
			else
				if ownResNum < self.costResNum[k]then
					ownResLb:setColor(G_ColorRed)
				else
					ownResLb:setColor(G_ColorGreen)
				end
			end
		end
	end
end

function strategyCenterTabOne:refreshHeroDispatch()
	if self then
		-- G_removeFlicker2(self.iconBg)
		if self.flickEff then
			self.flickEff:removeFromParentAndCleanup(true)
			self.flickEff = nil
		end
		local tempSp = tolua.cast(self.iconBg:getChildByTag(10), "CCSprite")
		if tempSp then
			tempSp:removeFromParentAndCleanup(true)
		end
		local heroTipsLb = tolua.cast(self.heroTipsLb, "CCLabelTTF")
		local dispatchState, timer = strategyCenterVoApi:getHeroDispatchState()
		if dispatchState == 0 then
			if heroTipsLb then
				heroTipsLb:setString(getlocal("strategyCenter_clickDispatch"))
			end
		elseif dispatchState == 1 or dispatchState == 2 then
			tempSp = CCSprite:createWithSpriteFrameName("yswj_box.png")
			tempSp:setScale(self.iconBg:getContentSize().width / tempSp:getContentSize().width)
			tempSp:setPosition(ccp(self.iconBg:getContentSize().width / 2, self.iconBg:getContentSize().height / 2))
			tempSp:setTag(10)
			self.iconBg:addChild(tempSp, 1)
			if heroTipsLb then
				if dispatchState == 1 then
					heroTipsLb:setString(getlocal("strategyCenter_dispatchingText", {GetTimeStr(timer)}))
				else
					-- G_addRectFlicker2(self.iconBg, 1.15, 1.15, 1, "y", nil, 10)
					self.flickEff = G_addRectFlicker3(self.iconBg,5,90,90,ccp(45,45),5)
					heroTipsLb:setString(getlocal("canReward"))
				end
			end
		elseif dispatchState == 3 then
			if heroTipsLb then
				heroTipsLb:setString(getlocal("strategyCenter_dispatchCompleteTips"))
			end
		end
	end
end

function strategyCenterTabOne:overDayEvent()
	if self then
		strategyCenterVoApi:requestInit(function()
			self:refreshHeroDispatch()
			if self.transformBtn and self.transformCountLb then
				local curTransformCount = strategyCenterVoApi:getExpTransformCount()
				local maxTransformCount = strategyCenterVoApi:getExpTransformMaxCount()
				self.transformBtn:setEnabled(curTransformCount < maxTransformCount)
				if curTransformCount >= maxTransformCount then
					self.transformCountLb:setString(getlocal("strategyCenter_notCountTips"))
				else
					self.transformCountLb:setString(getlocal("exchangeNum", {curTransformCount, maxTransformCount}))
				end
			end
		end)
	end
end

function strategyCenterTabOne:tick()
	if self then
		local dispatchState, timer = strategyCenterVoApi:getHeroDispatchState()
		if dispatchState == 1 then
			self.dispatchState = dispatchState
			local heroTipsLb = tolua.cast(self.heroTipsLb, "CCLabelTTF")
			heroTipsLb:setString(getlocal("strategyCenter_dispatchingText", {GetTimeStr(timer)}))
		elseif self.dispatchState == 1 and dispatchState == 2 then
			self.dispatchState = dispatchState
			self:refreshHeroDispatch()
		end
	end
end

function strategyCenterTabOne:dispose()
	if self.resChangeListener then
  		eventDispatcher:removeEventListener("strategy.center.reschange", self.resChangeListener)
  		self.resChangeListener = nil
  	end
	G_rp("public/strategyCenter/acyswj_images2",1)
	G_rp("boatImage/newUI2/newUI_iconFlicker")
	self = nil
end