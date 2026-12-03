championshipWarReplayDialog = commonDialog:new()

function championshipWarReplayDialog:new(rid, round, report, layerNum)
    local nc = {
        rid = rid, 
        round = round, 
        report = report, 
        layerNum = layerNum, 
        playerIconSize = 100,  --玩家头像大小
        animSpeed = 1,  --动画的倍数
        animMaxSpeed = 2,  --动画的最大倍数
        animFrame = { {15, 0.042}, {5, 0.03}, {20, 0.042} }, 
        isTouchScroll = true, -- TableView是否允许触摸滚动
        cellHeight = 95, 
    }
    setmetatable(nc, self)
    self.__index = self

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/championshipWar/championshipAnim1.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/championshipWar/championshipAnim2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/championshipWar/championshipAnim3.plist")

    G_ap("public/killRace/killRaceImage")

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimize/reportOptimizeImage.plist")
    
    return nc
end

function championshipWarReplayDialog:initData()
    local bInfo = championshipWarVoApi:getAllianceWarBattleInfo()
    local alliance = allianceVoApi:getSelfAlliance()
    local selfZoneAid = base.curZoneID .. "-" .. (alliance and alliance.aid or "nil")

    self.allianceInfo = {}
    local tempIndex = 1
    self.membersData = {}
    for k, v in pairs(self.report.members) do
        local tempTb = {
            sortData = {}, 
            infoData = {}, 
        }
        local index = 1
        for m, n in pairs(v) do
            tempTb.sortData[tostring(n[1])] = index
            tempTb.infoData[index] = n
            index = index + 1
        end
        local aInfoTemp = { k, (bInfo and bInfo.ainfo) and bInfo.ainfo[k][1] or "" }
        -- table.insert(self.membersData, tempTb)
        -- 以下判断逻辑主要遵循自己的军团靠右显示，即存放在self.membersData中的第2条数据，否则按照后端发来的顺序显示
        -- if tempIndex == 1 and k == selfZoneAid then
        --     self.membersData[2] = tempTb
        --     self.allianceInfo[2] = aInfoTemp
        if tempIndex == 2 and k == selfZoneAid then
            local tempTb2 = self.membersData[1]
            local aInfoTemp2 = self.allianceInfo[1]

            self.membersData[1] = tempTb
            self.allianceInfo[1] = aInfoTemp

            self.membersData[2] = tempTb2
            self.allianceInfo[2] = aInfoTemp2
        else
            if self.membersData[tempIndex] == nil then
                self.membersData[tempIndex] = tempTb
            end
            if self.allianceInfo[tempIndex] == nil then
            	self.allianceInfo[tempIndex] = aInfoTemp
        	end
            tempIndex = tempIndex + 1
        end
    end
    
    self.battleData = {}
    for k, v in pairs(self.report.report) do
        local tempTb = {}
        for m, n in pairs(v) do
            local index = nil
            for i = 1, 2 do
                if self.membersData[i].sortData[m] then
                    index = i
                    tempTb[i] = { m, n }
                    break
                end
            end
        end
        table.insert(self.battleData, tempTb)
    end
end

function championshipWarReplayDialog:initTableView()
    self:initData()
    
    self.panelLineBg:setVisible(false)

    self:initTopUI(true)
    self:initCenterUI()
    self:initBottomUI()
end

function championshipWarReplayDialog:initTopUI(isInit)
    if self.topBg == nil then
        self.topBg = CCSprite:createWithSpriteFrameName("killRace_marry_bg.png")
        self.topBg:setAnchorPoint(ccp(0.5, 1))
        self.topBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 100)
        self.bgLayer:addChild(self.topBg)
        
        local titleBg = CCSprite:createWithSpriteFrameName("killRace_marry_title.png")
        titleBg:setAnchorPoint(ccp(0.5, 1))
        titleBg:setPosition(G_VisibleSizeWidth / 2, self.topBg:getContentSize().height)
        self.topBg:addChild(titleBg)
        
        local titleLb = GetTTFLabel(championshipWarVoApi:getRoundTitle(self.round), 24, true)
        titleLb:setPosition(titleBg:getContentSize().width / 2, titleBg:getContentSize().height / 2)
        titleBg:addChild(titleLb)

        local blueBg = CCSprite:createWithSpriteFrameName("champ_alliance_blueIconBg.png")
        blueBg:setAnchorPoint(ccp(0.5,0.5))
        self.topBg:addChild(blueBg)
        blueBg:setPosition(ccp(self.topBg:getContentSize().width * 0.25, self.topBg:getContentSize().height/2))

        -- 中间vs
        local vsSp = CCSprite:createWithSpriteFrameName("killRace_marry_vs.png")
        vsSp:setAnchorPoint(ccp(0.5,0.5))
        vsSp:setPosition(ccp(self.topBg:getContentSize().width/2,self.topBg:getContentSize().height/2))
        self.topBg:addChild(vsSp)

        local redBg = CCSprite:createWithSpriteFrameName("champ_alliance_redIconBg.png")
        redBg:setAnchorPoint(ccp(0.5,0.5))
        self.topBg:addChild(redBg)
        redBg:setPosition(ccp(self.topBg:getContentSize().width * 0.75, self.topBg:getContentSize().height/2))

        self.topBgNode = CCNode:create()
        self.topBgNode:setContentSize(self.topBg:getContentSize())
        self.topBgNode:setAnchorPoint(ccp(0, 0))
        self.topBgNode:setPosition(0, 0)
        self.topBg:addChild(self.topBgNode)
    else
        self.topBgNode:removeAllChildrenWithCleanup(true)
    end
    
    if isInit == true then
        self.battleIndex = 1
    end
    
    self.playerIconTb = {}
    for i = 1, 2 do
        local battleData = self.battleData[self.battleIndex][i]
        local uid = battleData[1]
        local blood = 100
        if self.battleData[self.battleIndex - 1] then
    		local pervBattleData = self.battleData[self.battleIndex - 1][i]
    		if pervBattleData[2] > 0 then
    			blood = pervBattleData[2]
    		end
    	end
        local membersIndex = self.membersData[i].sortData[tostring(uid)]
        local data = self.membersData[i].infoData[membersIndex]
        local name = data[2] or ""
        local headId = data[3] or playerVoApi:getDefaultPic(1)
        local troopsNum = data[5] or 0
        local addTroopsNum = data[6] or 0
        if self.tvTb then
            local tv = tolua.cast(self.tvTb[i], "LuaCCTableView")
            if tv then
                local tvSize = tv:getViewSize()
                local itemSize = SizeOfTable(self.membersData[i].infoData)
                local tvPoint = tv:getRecordPoint()
                tvPoint.y = tvSize.height - self.cellHeight * (itemSize - (membersIndex - 1))
                tv:recoverToRecordPoint(tvPoint)
                if not isInit then
                    if self.tvCellTb and self.tvCellTb[i] and self.tvCellTb[i][membersIndex] then
                        local tvCell = self.tvCellTb[i][membersIndex]
                        tvCell:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.2, 1.2), CCScaleTo:create(0.2, 1)))
                    end
                end
            end
        end

        local posX = self.topBg:getContentSize().width / 4 * ((i == 1) and 1 or 3)
        local nameLb = GetTTFLabel(name, 24)
        nameLb:setPosition(posX, self.topBg:getContentSize().height/2 + 80)
        self.topBgNode:addChild(nameLb)

        local troopsStr = getlocal("player_leader_troop_num",{troopsNum}) .. "(+" .. addTroopsNum .. ")"
        local troopsLbColor = { nil, G_ColorGreen, nil }
        local troopsLb = GetTTFLabelWrap(troopsStr, G_t5, CCSizeMake(self.topBg:getContentSize().width/2 - 40,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        troopsLb:setAnchorPoint(ccp(0.5, 0.5))
        troopsLb:setPosition(posX, self.topBg:getContentSize().height/2 - 100)
        self.topBgNode:addChild(troopsLb)

        local playerIcon = playerVoApi:getPlayerPhotoSpGroup(headId,nil,nil,nil,nil,"playerPhoto_defaultBox.png")
        playerIcon:setPosition(posX, self.topBg:getContentSize().height / 2)
        playerIcon:setScale(self.playerIconSize / playerIcon:getContentSize().width)
        self.topBgNode:addChild(playerIcon)

        AddProgramTimer(playerIcon,ccp(playerIcon:getContentSize().width / 2, 3),823,825,string.format("%0.2f", blood) .. "%","champ_bloodBarBg.png","champ_bloodBar.png",824,0.8,0.8,nil,12)
        local bloodBar = tolua.cast(playerIcon:getChildByTag(823),"CCProgressTimer")
        bloodBar:setPercentage(blood)

        table.insert(self.playerIconTb, playerIcon)
    end
    
end

function championshipWarReplayDialog:initCenterUI()
    local function nilFunc( ... )
        -- body
    end
    local tvBgY = self.topBg:getPositionY() - self.topBg:getContentSize().height - 15
    local tvBgW = self.topBg:getContentSize().width/2
    local tvBgH = self.topBg:getPositionY() - self.topBg:getContentSize().height - 210
    self.tvTb = {}
    self.tvCellTb = {}
    local tvSize = CCSizeMake(tvBgW - 3, tvBgH - 63)
    for i = 1, 2 do
        local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName((i == 1) and "report_bgBlue.png" or "report_bgRed.png",CCRect(1,1,1,1),nilFunc)
        tvBg:setContentSize(CCSizeMake(tvBgW,tvBgH))
        if i == 1 then
            tvBg:setAnchorPoint(ccp(1, 1))
        else
            tvBg:setAnchorPoint(ccp(0, 1))
        end
        tvBg:setPosition(G_VisibleSizeWidth / 2, tvBgY)
        self.bgLayer:addChild(tvBg)

        local allianceName,nameFontSize = "",G_t19
        if self.allianceInfo and self.allianceInfo[i] then
            allianceName = self.allianceInfo[i][2] or ""
        end
        if i == 2 then
            nameFontSize = G_t22
        end
        local allianceNameLb = GetTTFLabelWrap(allianceName, nameFontSize, CCSizeMake(tvBgW - 10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        allianceNameLb:setPosition(tvBg:getContentSize().width/2, tvBgH - 30)
        tvBg:addChild(allianceNameLb)

        self.tvCellTb[i] = {}
        local cellNum = SizeOfTable(self.membersData[i].infoData)
        local function tvCallBack(handler, fn, index, cel)
            if fn == "numberOfCellsInTableView" then
                return cellNum
            elseif fn == "tableCellSizeForIndex" then
                return CCSizeMake(tvSize.width, self.cellHeight)
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                local cellW, cellH = tvSize.width, self.cellHeight

                local cellNode = CCNode:create()
                cellNode:setContentSize(CCSizeMake(cellW, cellH))
                cellNode:setAnchorPoint(ccp(0.5, 0.5))
                cellNode:setPosition(cellW / 2, cellH / 2)
                cell:addChild(cellNode)

                local focusBg = CCSprite:createWithSpriteFrameName((i == 2) and "champ_alliance_redBg.png" or "champ_alliance_blueBg.png")
                focusBg:setScaleX(cellW / focusBg:getContentSize().width)
                focusBg:setScaleY((cellH-4) / focusBg:getContentSize().height)
                focusBg:setPosition(cellW / 2, cellH / 2)
                cellNode:addChild(focusBg)
                focusBg:setOpacity(255 * 0.2)
                focusBg:setTag(11)
                
                local numBg = CCSprite:createWithSpriteFrameName("champ_numBg.png")
                numBg:setPosition(15 + numBg:getContentSize().width / 2, cellH / 2)
                cellNode:addChild(numBg)
                local numLb = GetTTFLabel(tostring(index + 1), G_t6)
                numLb:setPosition(numBg:getContentSize().width / 2, numBg:getContentSize().height / 2)
                numBg:addChild(numLb)
                
                local data = self.membersData[i].infoData[index + 1]
                local name = data[2] or ""
                local fight = data[4] or 0
                
                local nameLb = GetTTFLabel(name, G_t6)
                local fightLb = GetTTFLabel(tostring(FormatNumber(fight)), G_t6)
                nameLb:setAnchorPoint(ccp(0.5, 0))
                fightLb:setAnchorPoint(ccp(0.5, 1))
                local lbPosX = numBg:getPositionX() + numBg:getContentSize().width / 2 + (cellW - (numBg:getPositionX() + numBg:getContentSize().width / 2)) / 2
                nameLb:setPosition(lbPosX, cellH / 2)
                fightLb:setPosition(lbPosX, cellH / 2)
                cellNode:addChild(nameLb)
                cellNode:addChild(fightLb)

                self.tvCellTb[i][index + 1] = cellNode
                return cell
            elseif fn == "ccTouchBegan" then
                return true
            elseif fn == "ccTouchMoved" then
            elseif fn == "ccTouchEnded" then
            end
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        local tv = LuaCCTableView:createWithEventHandler(hd, tvSize, nil)
        if self.isTouchScroll == true then
            tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
            tv:setMaxDisToBottomOrTop(80)
        end
        tv:setPosition(3, 3)
        tvBg:addChild(tv)
        self.tvTb[i] = tv

        local focusBg = CCSprite:createWithSpriteFrameName((i == 2) and "champ_alliance_redBg.png" or "champ_alliance_blueBg.png")
        focusBg:setScaleX(tvSize.width / focusBg:getContentSize().width)
        focusBg:setScaleY(self.cellHeight / focusBg:getContentSize().height)
        focusBg:setPosition(tvBg:getContentSize().width / 2, tv:getPositionY() + tvSize.height - self.cellHeight / 2)
        tvBg:addChild(focusBg)
    end
    
    if self.isTouchScroll == true then
		--添加上、下、左、右的触摸屏蔽层
		local top = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
		top:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - (tvBgY - 63)))
		top:setAnchorPoint(ccp(0.5, 0))
		top:setPosition(G_VisibleSizeWidth / 2, tvBgY - 63)
		self.bgLayer:addChild(top)
		top:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
		top:setVisible(false)

		local bottom = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
		bottom:setContentSize(CCSizeMake(G_VisibleSizeWidth, tvBgY - tvBgH + 3))
		bottom:setAnchorPoint(ccp(0.5, 1))
		bottom:setPosition(G_VisibleSizeWidth / 2, tvBgY - tvBgH + 3)
		self.bgLayer:addChild(bottom)
		bottom:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
		bottom:setVisible(false)

		local left = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
		left:setContentSize(CCSizeMake(left:getContentSize().width, top:getPositionY() - bottom:getPositionY()))
		left:setAnchorPoint(ccp(1, 0.5))
		left:setPosition(G_VisibleSizeWidth/2-tvBgW + 3, bottom:getPositionY() + left:getContentSize().height / 2)
		self.bgLayer:addChild(left)
		left:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
		left:setVisible(false)

		local right = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
		right:setContentSize(CCSizeMake(right:getContentSize().width, top:getPositionY() - bottom:getPositionY()))
		right:setAnchorPoint(ccp(0, 0.5))
		right:setPosition(G_VisibleSizeWidth/2+tvBgW - 3, bottom:getPositionY() + right:getContentSize().height / 2)
		self.bgLayer:addChild(right)
		right:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
		right:setVisible(false)
	end
end

function championshipWarReplayDialog:initBottomUI()
	local mySignUpOrder, signUpOrder, winningStreak = self:getSelfSignUpOrder()

    local function onClickHandler(tag, obj)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 10 then
        	if signUpOrder == 0 then
        		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notJoinBattle"), 30)
        		do return end
        	else
        		self.battleIndex = signUpOrder
        		self:initTopUI()
                self:playAnim(true)
        	end
        elseif tag == 11 then
        	if self.selfBtn:isEnabled() == false then
        		local btnState = tolua.cast(self.replayBtn:getChildByTag(55), "CCSprite")
        		self.animSpeed = self.animSpeed + 1
        		if self.animSpeed > self.animMaxSpeed then
        			self.animSpeed = 0
        			btnState:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("champ_pause.png"))
        		else
        			btnState:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("champ_play_speed" .. self.animSpeed .. ".png"))
        		end
		        if self.animSpeedTb then
		            for k, v in pairs(self.animSpeedTb) do
		                if v and tolua.cast(v, "CCSpeed") then
		                    local speed = tolua.cast(v, "CCSpeed")
		                    speed:setSpeed(self.animSpeed)
		                end
		            end
		        end
        	else
	            self:playAnim(true)
        	end
        elseif tag == 12 then
        	championshipWarVoApi:showReportDialog(self.rid, self.round, self.layerNum + 1, function() self:resetReplay() end)
        end
    end
    local selfBtn = GetButtonItem("champ_alliance_selfBtn.png", "champ_alliance_selfBtnDown.png", "champ_alliance_selfBtnDown.png", onClickHandler, 10)
    local replayBtn = GetButtonItem("champ_blockBtn.png","champ_blockBtn_down.png","champ_blockBtn_down.png", onClickHandler, 11)
    local reportBtn = GetButtonItem("letterBtnSend.png","letterBtnSend_Down.png","letterBtnSend_Down.png", onClickHandler, 12)
    local menuArr = CCArray:create()
    menuArr:addObject(selfBtn)
    menuArr:addObject(replayBtn)
    menuArr:addObject(reportBtn)
    local btnMenu = CCMenu:createWithArray(menuArr)
    btnMenu:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
    btnMenu:setPosition(ccp(0, 0))
    self.bgLayer:addChild(btnMenu)
    replayBtn:setPosition(G_VisibleSizeWidth / 2, 30 + replayBtn:getContentSize().height / 2)
    selfBtn:setPosition(G_VisibleSizeWidth / 2 - replayBtn:getContentSize().width / 2 - 60 - selfBtn:getContentSize().width / 2, replayBtn:getPositionY())
    reportBtn:setPosition(G_VisibleSizeWidth / 2 + replayBtn:getContentSize().width / 2 + 60 + reportBtn:getContentSize().width / 2, replayBtn:getPositionY())
    
    local btnState = CCSprite:createWithSpriteFrameName("champ_play_speed1.png")
    btnState:setPosition(replayBtn:getContentSize().width / 2, replayBtn:getContentSize().height / 2)
    btnState:setTag(55)
    replayBtn:addChild(btnState)
    if mySignUpOrder == 0 then
    	reportBtn:setEnabled(false)
    end

    self.selfBtn = selfBtn
    self.replayBtn = replayBtn
    
    local function onTouchInfo()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = { getlocal("championshipWar_battleReport_rule1"), getlocal("championshipWar_battleReport_rule2"), getlocal("championshipWar_battleReport_rule3") }
        local titleStr = getlocal("activity_baseLeveling_ruleTitle")
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, titleStr, tabStr, nil, 25)
    end
    local infoBtn = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", onTouchInfo)
    local infoMenu = CCMenu:createWithItem(infoBtn)
    infoMenu:setPosition(ccp(G_VisibleSizeWidth - 35 - infoBtn:getContentSize().width / 2, replayBtn:getPositionY() + replayBtn:getContentSize().height / 2 + 15 + 10 + infoBtn:getContentSize().height / 2))
    infoMenu:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(infoMenu)

    local lbW = G_VisibleSizeWidth - infoBtn:getContentSize().width - 100
    local mySignUpOrderLb = GetTTFLabelWrap(getlocal("championshipWar_mySignUpOrder", {mySignUpOrder}), 24, CCSizeMake(lbW, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
    local myWinningStreakLb = GetTTFLabelWrap(getlocal("championshipWar_myWinningStreak", {winningStreak}), 24, CCSizeMake(lbW, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    mySignUpOrderLb:setAnchorPoint(ccp(0, 0))
    myWinningStreakLb:setAnchorPoint(ccp(0, 1))
    mySignUpOrderLb:setPosition(50, infoMenu:getPositionY())
    myWinningStreakLb:setPosition(50, infoMenu:getPositionY())
    self.bgLayer:addChild(mySignUpOrderLb)
    self.bgLayer:addChild(myWinningStreakLb)
end

function championshipWarReplayDialog:resetReplay()
    if self then
        self.animSpeedTb = nil
        self.selfBtn:setEnabled(true)
        self.animSpeed = 1
        local btnState = tolua.cast(self.replayBtn:getChildByTag(55), "CCSprite")
        btnState:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("champ_play_speed" .. self.animSpeed .. ".png"))
        self:initTopUI(true)
    end
end

--获取自己的出场顺序
function championshipWarReplayDialog:getSelfSignUpOrder()
    local mySignUpOrder = 0 --出场顺序
	local signUpOrder = 0 --出战顺序
	local winningStreak = 0 --连胜
    if self.battleData then
    	local selfUid = playerVoApi:getUid()
        for k, bData in pairs(self.battleData) do
	        for i = 1, 2 do
	            local uid = bData[i][1]
	            local blood = bData[i][2]
	            if tostring(selfUid) == tostring(uid) then
	                if signUpOrder == 0 then
	                	signUpOrder = k
                        mySignUpOrder = self.membersData[i].sortData[tostring(uid)]
	                end
	                if blood > 0 then
	                	winningStreak = winningStreak + 1
	                end
	            end
	        end
    	end
    end
    return mySignUpOrder, signUpOrder, winningStreak
end

function championshipWarReplayDialog:createAnim(animId, callback)
    local firstFrameSp = CCSprite:createWithSpriteFrameName("csa_anim" .. animId .. "_1.png")
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE_MINUS_SRC_COLOR
    firstFrameSp:setBlendFunc(blendFunc)
    local frameArray = CCArray:create()
    for i = 1, self.animFrame[animId][1] do
        local frameName = "csa_anim" .. animId .. "_" .. i .. ".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(frameName)
        frameArray:addObject(frame)
    end
    local animation = CCAnimation:createWithSpriteFrames(frameArray, self.animFrame[animId][2])
    local animate = CCAnimate:create(animation)
    local animArray = CCArray:create()
    animArray:addObject(animate)
    animArray:addObject(CCCallFunc:create(function() if callback then callback() end end))
    local speed = CCSpeed:create(CCSequence:create(animArray), self.animSpeed)
    return firstFrameSp, speed
end

function championshipWarReplayDialog:playAnim(isFirst)
    self.animSpeedTb = nil
    self.selfBtn:setEnabled(false)
    self.animSpeedTb = {}
    
    local function iconAction2(iconSp, rightFlag, winFlag, index)
        local x, y = iconSp:getPosition()
        
        local seqArr = CCArray:create()
        
        local arr1 = CCArray:create()
        arr1:addObject(CCMoveBy:create(0.043, rightFlag and ccp(34, 2) or ccp( - 34, 2)))
        arr1:addObject(CCRotateBy:create(0.043, rightFlag and 5 or - 5))
        local spawn1 = CCSpawn:create(arr1)
        seqArr:addObject(spawn1)
        
        local arr2 = CCArray:create()
        arr2:addObject(CCMoveBy:create(0.1, rightFlag and ccp( - 147, 11) or ccp(147, 11)))
        arr2:addObject(CCRotateBy:create(0.1, rightFlag and - 3 or 3))
        local spawn2 = CCSpawn:create(arr2)
        seqArr:addObject(spawn2)
        
        --播放碰撞动画
        seqArr:addObject(CCCallFunc:create(function()
                local animSp, speed
                animSp, speed = self:createAnim(2, function()
                        animSp:stopAllActions()
                        animSp:removeFromParentAndCleanup(true)
                        --播放血条掉血动画
                        local bloodPer = self.battleData[self.battleIndex][index][2]
                        local bloodBarBg = iconSp:getChildByTag(824)
                        if bloodBarBg and tolua.cast(bloodBarBg, "CCSprite") then
                            bloodBarBg = tolua.cast(bloodBarBg, "CCSprite")
                            local bloodBar = iconSp:getChildByTag(823)
                            if bloodBar and tolua.cast(bloodBar, "CCProgressTimer") then
                                bloodBar = tolua.cast(bloodBar, "CCProgressTimer")
                                -- bloodBar:setPercentage(bloodPer)
                                local progressFromTo = CCProgressFromTo:create(0.21, bloodBar:getPercentage(), bloodPer)
                                local progressCallFunc = CCCallFunc:create(function()
                                	local bloodPerLb = bloodBar:getChildByTag(825)
		                            if bloodPerLb and tolua.cast(bloodPerLb, "CCLabelTTF") then
		                                bloodPerLb = tolua.cast(bloodPerLb, "CCLabelTTF")
		                                bloodPerLb:setString(string.format("%0.2f", bloodPer) .. "%")
		                            end
                                end)
                                local progressSeq = CCSequence:createWithTwoActions(progressFromTo, progressCallFunc)
                                local progressSpeed = CCSpeed:create(progressSeq, self.animSpeed)
        						table.insert(self.animSpeedTb, progressSpeed)
                                bloodBar:runAction(progressSpeed)
                            end
                        end
                    end)
                table.insert(self.animSpeedTb, speed)
                animSp:setPosition(self.topBg:getContentSize().width / 2, self.topBg:getContentSize().height / 2 + 50)
                self.topBgNode:addChild(animSp, 10)
                animSp:runAction(speed)
        end))
        
        local arr3 = CCArray:create()
        arr3:addObject(CCMoveBy:create(0.2, rightFlag and ccp(129, - 12) or ccp( - 129, - 12)))
        local rotate = 0
        if rightFlag == true then
            if winFlag == true then
                rotate = 5
            else
                rotate = - 11
            end
        else
            if winFlag == true then
                rotate = - 5
            else
                rotate = 11
            end
        end
        arr3:addObject(CCRotateBy:create(0.2, rotate))
        local spawn3 = CCSpawn:create(arr3)
        seqArr:addObject(spawn3)
        
        if winFlag == true then
            local delay = CCDelayTime:create(0.13)
            seqArr:addObject(delay)
            
            local arr4 = CCArray:create()
            arr4:addObject(CCMoveTo:create(0.5, ccp(x, y)))
            arr4:addObject(CCRotateTo:create(0.5, 0))
            local spawn4 = CCSpawn:create(arr4)
            seqArr:addObject(spawn4)
        else
            seqArr:addObject(CCRotateBy:create(0.13, rightFlag and 9 or - 9))
            seqArr:addObject(CCRotateBy:create(0.13, rightFlag and - 7 or 7))
            seqArr:addObject(CCRotateBy:create(0.13, rightFlag and 5 or - 5))
            seqArr:addObject(CCCallFunc:create(function()
                    local animSp, speed
                    animSp, speed = self:createAnim(3, function()
                    		if self then
	                            animSp:stopAllActions()
	                            animSp:removeFromParentAndCleanup(true)
	                            self.animSpeedTb = nil
	                            if self.battleIndex == SizeOfTable(self.battleData) then
	                                -- 整场战斗的动画播放完成
	                                self:resetReplay()
	                            else
	                                -- 一个回合战斗的动画播放完成
	                                self.battleIndex = self.battleIndex + 1
	                                self:initTopUI()
	                                self:playAnim()
	                            end
	                        end
                        end)
                    table.insert(self.animSpeedTb, speed)
                    animSp:setPosition(iconSp:getPosition())
                    animSp:setRotation(iconSp:getRotation())
                    self.topBgNode:addChild(animSp, 10)
                    animSp:runAction(speed)
            end))
            seqArr:addObject(CCDelayTime:create(self.animFrame[3][2] * 8))
            seqArr:addObject(CCCallFunc:create(function()
                    iconSp:setVisible(false)
            end))
        end
        
        local speed = CCSpeed:create(CCSequence:create(seqArr), self.animSpeed)
        table.insert(self.animSpeedTb, speed)
        iconSp:runAction(speed)
    end
    
    --入场缩放动作
    local function iconAction1(iconSp, callback)
        if iconSp == nil then
            return
        end

        iconSp:setVisible(false)
        iconSp:setScale((self.topBg:getContentSize().height + 40) / iconSp:getContentSize().width)
        local scaleTo = CCScaleTo:create(0.3, 100 / iconSp:getContentSize().width)
        local seqArr = CCArray:create()
        seqArr:addObject(CCDelayTime:create(0.1))
        seqArr:addObject(CCCallFunc:create(function()
                iconSp:setVisible(true)
        end))
        seqArr:addObject(scaleTo)
        seqArr:addObject(CCCallFunc:create(function()
                iconSp:stopAllActions()
                local animSp, speed
                animSp, speed = self:createAnim(1, function()
                        animSp:stopAllActions()
                        animSp:removeFromParentAndCleanup(true)
                        if callback then
                            callback()
                        end
                    end)
                table.insert(self.animSpeedTb, speed)
                animSp:setPosition(iconSp:getContentSize().width / 2, iconSp:getContentSize().height / 2)
                animSp:runAction(speed)
                iconSp:addChild(animSp)
        end))
        local speed = CCSpeed:create(CCSequence:create(seqArr), self.animSpeed)
        table.insert(self.animSpeedTb, speed)
        iconSp:runAction(speed)
    end
    
    local function runIconAction2(winIndex)
        for i = 1, 2 do
            iconAction2(self.playerIconTb[i], (i == 2) and true or nil, (winIndex == i) and true or nil, i)
        end
    end
    
    local winIndex
    for i = 1, 2 do
        --判断胜负
        if self.battleData[self.battleIndex][i][2] > 0 then
            winIndex = i
        end
    end
    if isFirst == true then
        for i = 1, 2 do
            iconAction1(self.playerIconTb[i], (i == 2) and function() runIconAction2(winIndex) end or nil)
        end
    else
        local iconIndex
        for i = 1, 2 do
            if self.battleData[self.battleIndex - 1][i][2] == 0 then
                iconIndex = i
            end
        end
        iconAction1(self.playerIconTb[iconIndex], function() runIconAction2(winIndex) end)
    end
end

function championshipWarReplayDialog:dispose()

    G_rp("public/killRace/killRaceImage")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/optimize/reportOptimizeImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimize/reportOptimizeImage.pvr.ccz")
    self.tvCellTb = nil
	self.tvTb = nil
    self = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/championshipWar/championshipAnim1.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/championshipWar/championshipAnim1.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/championshipWar/championshipAnim2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/championshipWar/championshipAnim2.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/championshipWar/championshipAnim3.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/championshipWar/championshipAnim3.png")
end
