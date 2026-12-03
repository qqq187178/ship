-- 战争传记 关卡主界面
warTaleLevelDialog = commonDialog:new()

function warTaleLevelDialog:new(layerNum,isTask,taskType, preDialog, closeCallFunc)
    local nc = {
        layerNum = layerNum,
        tab = {},
        layerTab = {},
		countDown = 0,
		reFlag = false,
		isTask = isTask,
		taskType = taskType,
		preDialog = preDialog,
    }
    setmetatable(nc, self)
    self.__index = self

	nc.closeFunc = closeCallFunc

    return nc
end

--事件监听
function warTaleLevelDialog:initEvent()
	--这个事件用来刷新当前页面
    local function listener(event, data)
       self:updateUI(data)
    end
    self.listener = listener
    if(eventDispatcher:hasEventHandler("warTale.refreshLevelDialog", listener) == false) then
        eventDispatcher:addEventListener("warTale.refreshLevelDialog", listener)
    end	
end

function warTaleLevelDialog:removeEvent()
    if(eventDispatcher:hasEventHandler("warTale.refreshLevelDialog", self.listener) == true)then
        eventDispatcher:removeEventListener("warTale.refreshLevelDialog", self.listener)
    end
    self.listener = nil
end

function warTaleLevelDialog:dispose()
	if self.isTask and self.isTask == true then
		
	else
		if self.preDialog and self.preDialog.bgLayer then
			self.preDialog.bgLayer:setVisible(true)
		end
		-- warTaleVoApi:showMainDialog(self.layerNum)       
	end

	if self.closeFunc then
		self.closeFunc()
	end

	if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 165) then
		otherGuideMgr:toNextStep()
	end

	self.offsetY = nil
	self.tv = nil
	self.topBg  = nil
	self.leftTimeLb  = nil
	self.layerNum  = nil
	self.tvWidth  = nil
	self.headNode  = nil
	self.allStatePosConfig  = nil
	self.preDialog = nil

	self:removeEvent()

	G_rp("public/warTale/warTale_levelImages")
    G_rp("public/warTale/warTale1")

end

function warTaleLevelDialog:initTableView()
	self:initEvent() 

	--加载资源
	G_ap("public/warTale/warTale_levelImages")
	G_ap("public/warTale/warTale1")

    self:initUI()
	if self.taskType and self.taskType == "mea" then
		self.showStuFunc()
	end
end

--更新页面
function warTaleLevelDialog:updateUI(data)
	if self.tv then
		local recordPoint = self.tv:getRecordPoint()
		--刷新界面
		self.tv:reloadData()
	
		if self.passCount == warTaleVoApi:getPassStageCount() then
			self.offsetY = recordPoint.y --恢复旧的位置
		end
		self.passCount = warTaleVoApi:getPassStageCount()
	
		self:updateTableViewPos()
	end

    --当前关卡数更新
    self:updatePassCount()
end

function warTaleLevelDialog:updatePassCount()
	if self.levelLb then
		self.levelLb:removeFromParentAndCleanup(true)
		self.levelLb = nil
	end

	--当前通关关卡数
    local levelStr = getlocal("warTale_level_lb5",{self.passCount})
    local levelLb = G_addLb(self.curInfoBg, ccp(5, G_getH(self.curInfoBg)-2), levelStr, G_getLS(20, 18), {childNum=1,anchorCcp = ccp(0, 1)})
    self.levelLb = levelLb

	--平均战损
	if self.loseLb then
		self.loseLb:removeFromParentAndCleanup(true)
		self.loseLb = nil
	end
	local loseCount = warTaleVoApi:getAverageLose()
    local loseStr = getlocal("warTale_level_lb6",{loseCount}) 
	local loseLb = G_addLb(self.curInfoBg, ccp(5, self.levelLb:getPositionY()-G_getH(self.levelLb)-3), loseStr, G_getLS(20, 18), {childNum=1,anchorCcp = ccp(0, 1)})
   	self.loseLb = loseLb
end

function warTaleLevelDialog:initUI()
	self.curDay =  G_getDate(base.serverTime).day -- 当前日期
	self.passCount = warTaleVoApi:getPassStageCount()

	local vo = warTaleVoApi:getVo()
	local fontSize = G_getLS(20,18)
	local topBgHeight = G_getLS(110, 150)

	--倒计时 及描述
	local topBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-80), "warTale_level_loseDescBg.png", CCRect(65,25,1,1), CCSizeMake(G_SW, topBgHeight), {anchorCcp=ccp(0.5, 1)})
	local topBgPosY = topBg:getPositionY()

	local topBgWidth = G_getW(topBg)
	self.topBg = topBg
	--倒计时
	self.leftTimeLb = G_addWrapLb(topBg, ccp(topBgWidth * 0.5, topBgHeight - 5), warTaleVoApi:getTimer(), fontSize, topBgWidth-100,{childNum=2,anchorCcp = ccp(0.5, 1),lbType="center", fColor=ccc3(255, 255, 255)})

	--描述
	G_addWrapLb(topBg, ccp(30, topBgHeight * 0.45), getlocal("warTale_level_lb1"), fontSize, topBgWidth-100,{childNum=2,anchorCcp = ccp(0, 0.5),lbType="left", fColor=ccc3(255, 255, 255)})

	--玩法提示 i
	G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth - 40, topBgPosY - 50), 7, "warTale_level_info",{touchNum=5, childNum=3})

	local infoSize = CCSizeMake(300, 100)
	if G_getLS(1, 2) == 1 then
		infoSize = CCSizeMake(200, 100)
	end
	--当前信息
	local curInfoBg = G_addSp(self.bgLayer, ccp(0, topBgPosY - topBgHeight - 1), "warTale_level_topLbBg.png", {anchorCcp=ccp(0, 1), childNum=1})
	self.curInfoBg = curInfoBg
	--关卡数
	self:updatePassCount()

	--界面内框隐藏
	self.panelLineBg:setVisible(false)

	-- 界面初始化
	local tvWidth = G_VisibleSizeWidth
	local tvHeight = topBgPosY - topBgHeight
	local tvSize = CCSizeMake(tvWidth, tvHeight)
	local cellNum = 1
	local cellSize = CCSizeMake(tvWidth, 970 * 4) 
	self.tvWidth = tvWidth
	self.tvHeight = tvHeight	
	self.tv = G_createTableView(tvSize, cellNum, cellSize, function(...) return self:tableCellAtIndex(...) end )
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 0)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(self.tv)

    -- 研究
    local function showStuDialog()
        warTaleVoApi:showStuDialog(self.layerNum+2,self)
    end
	self.showStuFunc = showStuDialog
    local stuBtn = G_addSp(self.bgLayer, ccp(G_SW-60,200), "warTale_stuBtn.png", {anchorCcp=ccp(0.5,0),callFun=showStuDialog,layerNum=self.layerNum,touchNum=5})
    G_addLb(self.bgLayer, ccp(G_SW-60,200), getlocal("warTale_level_lb3"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5)})
	if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 161) then
		otherGuideMgr:toNextStep()
	end
	self.redPoint = G_addSp(stuBtn, ccp(G_getW(stuBtn)-10,G_getH(stuBtn)-10), "newNumBg.png", {childNum=9,anchorCcp=ccp(0.5,0.5)})
	self.redPoint:setVisible(false)

	-- 扫荡
    local function showRaidDialog()
        warTaleVoApi:showRaidDialog(self.layerNum+2)
    end
    G_addSp(self.bgLayer, ccp(G_SW-60,100), "warTale_raidBtn.png", {anchorCcp=ccp(0.5,0),callFun=showRaidDialog,layerNum=self.layerNum,touchNum=5})
    G_addLb(self.bgLayer, ccp(G_SW-60,100), getlocal("warTale_level_lb4"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5)})

    --跳到当前坦克处
    self:updateTableViewPos()
end

function warTaleLevelDialog:showCloudMove(parent)
    local effSpeed = 1/30
    local cloudPosCfg = {ccp(180, 800), ccp(300, 1300), ccp(400, 2000), ccp(210, 2400), ccp(400, 2800)}
    local scaleCfg = {0.6, 0.7, 0.4, 0.5, 0.6}
    for i = 1, #cloudPosCfg, 1 do
        -- 第一部分
        local cloudSp1 = CCSprite:createWithSpriteFrameName("warTale_level_cloud.png")
        cloudSp1:setOpacity(255)
        cloudSp1:setAnchorPoint(ccp(0.5, 0.5))
        cloudSp1:setPosition(ccp(cloudPosCfg[i].x-50, cloudPosCfg[i].y))
        cloudSp1:setScale(scaleCfg[i] or 1)
        parent:addChild(cloudSp1, 5)

        local acArr1 = CCArray:create()
        local fadeOut1 = CCFadeOut:create(effSpeed*75)
        local move1 = CCMoveBy:create(effSpeed*75, CCPointMake(-50, 0))
        local spawn1 = G_getActionSpawn({fadeOut1, move1})
        local delay1 = CCDelayTime:create((1500-75)*effSpeed)
        acArr1:addObject(spawn1)
        acArr1:addObject(delay1)
        local function moveEndFunc1()
            if cloudSp1 and tolua.cast(cloudSp1, "LuaCCSprite") then
                cloudSp1:setPosition(cloudPosCfg[i])
                cloudSp1:setOpacity(255)
            end
        end
        local moveEnd1 = CCCallFuncN:create(moveEndFunc1)
        acArr1:addObject(moveEnd1)
        local seq1=CCSequence:create(acArr1)
        cloudSp1:runAction(CCRepeatForever:create(seq1))

        -- 第二部分
        local cloudSp2 = CCSprite:createWithSpriteFrameName("warTale_level_cloud.png")
        cloudSp2:setOpacity(0)
        cloudSp2:setAnchorPoint(ccp(0.5, 0.5))
        cloudSp2:setPosition(cloudPosCfg[i])
        cloudSp2:setScale(scaleCfg[i] or 1)
        parent:addChild(cloudSp2, 5)

        local acArr2 = CCArray:create()
        for j = 1, 9, 1 do
            local fadeIn = CCFadeTo:create(75*effSpeed,255)
            local fadeOut = CCFadeTo:create(75*effSpeed,0)

            local function moveEndFunc()
                if cloudSp2 and tolua.cast(cloudSp2, "LuaCCSprite") then
                    cloudSp2:setPosition(cloudPosCfg[i])
                end
            end

            -- 渐显渐隐
            local fadeSeq = CCSequence:createWithTwoActions(fadeIn, fadeOut)
            local moveTo = CCMoveTo:create(150*effSpeed,CCPointMake(cloudPosCfg[i].x - 100, cloudPosCfg[i].y))
            local moveAndFade = CCSpawn:createWithTwoActions(moveTo,fadeSeq)
            local moveEndCall = CCCallFuncN:create(moveEndFunc)
            acArr2:addObject(moveAndFade)
            acArr2:addObject(moveEndCall)
        end

        local fadeIn2 = CCFadeIn:create(effSpeed*75)
        local move2 = CCMoveTo:create(effSpeed*75, CCPointMake(cloudPosCfg[i].x - 50, cloudPosCfg[i].y))
        local spawn2 = G_getActionSpawn({fadeIn2, move2})
        acArr2:addObject(spawn2)
        local delay2 = CCDelayTime:create(75*effSpeed)
        acArr2:addObject(delay2)
        local seq2=CCSequence:create(acArr2)
        cloudSp2:runAction(CCRepeatForever:create(seq2))

        -- 第三部分
        local cloudSp3 = CCSprite:createWithSpriteFrameName("warTale_level_cloud.png")
        cloudSp3:setOpacity(0)
        cloudSp3:setAnchorPoint(ccp(0.5, 0.5))
        cloudSp3:setPosition(cloudPosCfg[i])
        cloudSp3:setScale(scaleCfg[i] or 1)
        parent:addChild(cloudSp3, 5)

        local acArr3 = CCArray:create()
        local fadeIn3 = CCFadeIn:create(effSpeed*75)
        local move3 = CCMoveBy:create(effSpeed*75, CCPointMake(-50, 0))
        local spawn3 = G_getActionSpawn({fadeIn3, move3})
        local delay3 = CCDelayTime:create((1500-75)*effSpeed)
        acArr3:addObject(delay3)
        acArr3:addObject(spawn3)
        local function moveEndFunc3()
            if cloudSp3 and tolua.cast(cloudSp3, "LuaCCSprite") then
                cloudSp3:setPosition(cloudPosCfg[i])
                cloudSp3:setOpacity(0)
            end
        end
        local moveEnd3 = CCCallFuncN:create(moveEndFunc3)
        acArr3:addObject(moveEnd3)

        local seq3=CCSequence:create(acArr3)
        cloudSp3:runAction(CCRepeatForever:create(seq3))
    end
end

function warTaleLevelDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local tmpIcomTb = {} --存一些图标
	local fontSize = G_getLS(18,14)
	local vo = warTaleVoApi:getVo()
	--背景
	for i = 1, 4 do
		G_addSp_noPlist(cell, "public/warTale/warTale_levelBg.jpg", ccp(0, 969.5 * (i-1)), {anchorCcp = ccp(0,0)})
	end

	-- 出口的一个图标
	G_addSp(cell, ccp(120,970*4-150), "warTale_level_exitSp.png", {anchorCcp=ccp(0,0),childNum=2})

	-- 云彩的动画
	self:showCloudMove(cell)

	--我自己的坦克
	local passCount = 0
	local myTankNode = CCNode:create()
	myTankNode:setPosition(ccp(self.tvWidth * 0.5 + 20, 160))
	cell:addChild(myTankNode, 4)

	-- 当前位置的一个转圈动画
	local myTankLightNode = CCSprite:create()
	myTankNode:addChild(myTankLightNode)

	local pzArr=CCArray:create()
	for kk=1, 24 do
		local nameStr="warTale_circleEff_"..kk..".png"
		local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		pzArr:addObject(frame)
	end
	local animation=CCAnimation:createWithSpriteFrames(pzArr)
	animation:setDelayPerUnit(0.07)
	local animate=CCAnimate:create(animation)  
	local repeatForever=CCRepeatForever:create(animate)
	myTankLightNode:runAction(repeatForever)

	local myTank = G_addSp(myTankNode, ccp(0, 0), "warTale_level_shipSp.png",{anchorCcp = ccp(0.5, 0.5)})
	myTank:setScaleX(-1)
	self.allStatePosConfig = warTaleVoApi:getPassPosConfig() --图标
    local cfg = warTaleVoApi:getCfg()
	--关卡位置的配置
	for i = 1, #cfg.stage do
		local itemCfg = self.allStatePosConfig[i]

		--挂一个区域的图标的节点
		local stageNode = CCNode:create()
		cell:addChild(stageNode, 3)
		stageNode:setPosition(itemCfg.stagePos)
		--坦克
		local boxPos = ccp(110, -10)
		local scaleX = -1
		if i % 2 == 0 then
			scaleX = nil
			boxPos = ccp(-110, 0)
		end

		--上一个关卡没通过,不允许点击当前关卡,通过后的关卡可重复攻打
		local tankCanClick = false
		if i == 1 then --如果是第一关 肯定能打
			tankCanClick = true
		else
			local lastStage = warTaleVoApi:getStageInfo(i - 1)
			--第一个位置为攻打关卡状态
			if lastStage and lastStage[1] and lastStage[1] > 0 then
				tankCanClick = true
			end 
		end

		local enemyPic = "warTale_level_enemy1.png"
		if cfg.stage[i].stagePic then
			enemyPic = "warTale_level_enemy"..cfg.stage[i].stagePic..".png"
		end
		local tankBtn = G_createBotton(stageNode,
			ccp(0, 0), nil,
			enemyPic,enemyPic,enemyPic,
			function()
				--进入关卡布阵界面
				if tankCanClick then
					print("进入关卡布阵界面")
					warTaleVoApi:showXlyChallenge(i, self.layerNum + 1 )
				else
					G_showTipsDialog(getlocal("towerMission_passPreStage"))
				end
			end,
			1, -(self.layerNum - 1) * 20 - 3, 0, nil,ccp(0.5, 0.5) )

		if scaleX then
			tankBtn:setScaleX(scaleX)
		end

		-- 关卡数字的图标
		local stageNumIcon = G_addSp(stageNode, itemCfg.numPos, ("warTale_level_num" .. i .. ".png"), {anchorCcp = ccp(0.5, 0.5)})
		table.insert(tmpIcomTb, stageNumIcon)

		local alreadyPass = warTaleVoApi:isPassStage(i) --本关是否通关
		--损兵率 通过率
		local desSpIsGray = nil
		local probLbColor = G_ColorBlue3
		if not alreadyPass then
			desSpIsGray = true
			probLbColor = ccc3(200, 200, 200)
		end		
		local desSp = G_addSp(stageNode, itemCfg.desPos, "warTale_level_loseDescBg.png", {isgray = desSpIsGray, anchorCcp = ccp(0.5, 0.5)} )

		--损兵率
		local sunValue = "-"
		local curStage = warTaleVoApi:getStageInfo(i)
		if curStage and curStage[1] and curStage[1] > 0 and curStage[2] then --通关才显示
			sunValue = (curStage[2] * 100) .. "%"
		end
		local sunLb = G_addWrapLb(desSp, getCenterPoint(desSp),getlocal("warTale_level_damageRate") .. sunValue,fontSize, G_getW(desSp)-10,{lbType = "center", anchorCcp = ccp(0.5, 0.5), bold = true, fColor = probLbColor})

		--如果有奖励可以领取 宝箱和气泡晃动
		local needRock = false
		local bubbleShowType = -1   --气泡上显示奖励的类型： -1不显示， 1通关奖励第一个，2完美奖励第一个
		if curStage and curStage[1] and curStage[1] > 0 then
			if curStage[3] then
				if curStage[1] == 1 then --通关
					if curStage[3][1] == 0 then
						needRock = true
						bubbleShowType = 1
					end
				elseif curStage[1] == 2 then --完美
					if curStage[3][1] == 0 or curStage[3][2] == 0 then
						needRock = true
					end

					if curStage[3][2] == 0 then --完美奖励未领取
						bubbleShowType = 2
					elseif curStage[3][1] == 0 and curStage[3][2] == 1 then --通关奖励未领取，完美奖励领取了
						bubbleShowType = 1
					end
				end
			end

			--完美显示五角星
			if curStage[1] == 2 then
				-- G_addSp(tankBtn, ccp(G_getW(tankBtn) * 0.6, G_getH(tankBtn)), "warTale_skStar.png",{ anchorCcp = ccp(0.5, 0)})
			end
		end

		--宝箱 显示奖励奖励预览
		local function showRewardInfoCallback()
			if G_checkClickEnable()==false then
				do
					return
				end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
	        PlayEffect(audioCfg.mouseClick)
	        warTaleVoApi:showLevelPassReward(self.layerNum + 1, i)
		end
		local boxBtn
		if warTaleVoApi:getRewardAllGetFlag(i) == false then
			boxBtn = G_addBtn(stageNode, self.layerNum, boxPos, "", "warTale_level_box.png", "warTale_level_box.png", showRewardInfoCallback, {anchorCcp=ccp(0.5,0.5),childNum=1,touchNum=3})
		end
		--未完美通关时显示气泡	
		if needRock and boxBtn then
			local bubbleSp = G_addSp(boxBtn, ccp(G_getW(boxBtn)/2-3, 40), "warTale_level_bubble.png", {anchorCcp = ccp(0.5, 0), layerNum=self.layerNum, touchNum=3, callFun=showRewardInfoCallback})

			local needShow = nil
  			if bubbleShowType == 1 then --1通关奖励第一个
  				needShow = warTaleVoApi:getNormalFirstRewardByStageIdx(i)
  			elseif bubbleShowType == 2 then --2完美奖励第一个
  				--显示完美奖励
				needShow = warTaleVoApi:getPerfectFirstRewardByStageIdx(i)
  			end

  			if needShow then
				local icon,iconScale=G_getItemIcon(needShow, 31, false, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
				icon:setTouchPriority(-(self.layerNum-1)*20-3)
				icon:setAnchorPoint(ccp(0.5, 0.5))
				icon:setPosition( G_getW(bubbleSp) * 0.5 , G_getH(bubbleSp) * 0.5 + 10)
				bubbleSp:addChild(icon, 1)

				-- local numLb=GetTTFLabel("x"..FormatNumber(needShow.num),16/iconScale)
				-- numLb:setAnchorPoint(ccp(0.5,1))
				-- numLb:setPosition(icon:getContentSize().width/2, 10)
				-- icon:addChild(numLb, 1)
  			end


            local time = 0.15
            local rotate1 = CCRotateTo:create(time, 10)
            local rotate2 = CCRotateTo:create(time, -10)
            local rotate3 = CCRotateTo:create(time - 0.05, 6)
            local rotate4 = CCRotateTo:create(time - 0.05, -6)
            local rotate5 = CCRotateTo:create(time, 0)
            
            local delay = CCDelayTime:create(3)
            local acArr = CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            acArr:addObject(rotate3)
            acArr:addObject(rotate4)
            acArr:addObject(rotate5)
            acArr:addObject(delay)
            local seq = CCSequence:create(acArr)
            local repeatForever = CCRepeatForever:create(seq)
            bubbleSp:runAction(repeatForever)				
		end

		--计算当前自己通关到哪里
		if curStage and curStage[1] and curStage[1] > 0 then
			passCount = passCount + 1
		end
	end

	--指向箭头
	local arrowsIdx = passCount + 1 
	if arrowsIdx <= #cfg.stage then --创建箭头
		local stagePos = self.allStatePosConfig[arrowsIdx].stagePos
		local pos = ccp(stagePos.x, stagePos.y + 10)
		local arrowSp = G_addSp(cell,pos, "warTale_levelArrow.png", {anchorCcp = ccp(0.5, 0) ,childNum = 3 } )
		--上下的动画
		local move1=CCMoveBy:create(0.5,ccp(0,10))
		local move2=CCMoveBy:create(0.5,ccp(0,-10))
		local carray2=CCArray:create()
		carray2:addObject(move1)
		carray2:addObject(move2)
        local seq = CCSequence:create(carray2)
        local repeatForever = CCRepeatForever:create(seq)
        arrowSp:runAction(repeatForever)	
	end

	if passCount == 0 then --要跳到通关的下一个位置
	else
		passCount = passCount + 1
	end

	if passCount > 0 then --通过关卡了 挑战坦克位置
		local stageNumIcon = tmpIcomTb[passCount]
		if stageNumIcon then
			local wordPos = stageNumIcon:getParent():convertToWorldSpace(ccp(stageNumIcon:getPosition()) ) 
			local nodePos = cell:convertToNodeSpace(wordPos)
			if passCount == 16 then
				local off = self.tvHeight - (cSize.height - stageNumIcon:getPositionY()) 
				self.offsetY = nodePos.y * -1 + off
			elseif passCount == 15 then
				self.offsetY = nodePos.y * -1 + 800
			elseif passCount == 14 then
				self.offsetY = nodePos.y * -1 + 520
			elseif passCount == 13 then
				self.offsetY = nodePos.y * -1 + 400
			else
				self.offsetY = nodePos.y * -1 + 200 
			end
			if self.allStatePosConfig[passCount] then --去算偏移
				local tankOffsetPos = self.allStatePosConfig[passCount].tankOffsetPos
				nodePos = ccp( nodePos.x + tankOffsetPos.x , nodePos.y + tankOffsetPos.y )
			end
			myTankNode:setPosition(nodePos)
			if passCount % 2 == 0 then
				myTank:setScaleX(1)
			end				
		end
	end
end

--更新位置
function warTaleLevelDialog:updateTableViewPos()
    local recordPoint = self.tv:getRecordPoint()
    if self.offsetY then
    	recordPoint.y = self.offsetY 
    else
    	recordPoint.y = 0
    end
    self.tv:recoverToRecordPoint(recordPoint)
end

function warTaleLevelDialog:tick()
	local str,cd = warTaleVoApi:getTimer()
	if self.leftTimeLb then
		self.leftTimeLb:setString(str)
	end
	if cd <= 1 then
		self.reFlag = true
	end
	if self.redPoint then
        local vo = warTaleVoApi:getVo()
        if vo.stuTimes > 0 then
            self.redPoint:setVisible(true)
        else
            self.redPoint:setVisible(false)
        end
    end
	if self.reFlag == true then
		self.countDown = self.countDown + 1
		if self.countDown <= 3 then
			local function callBack()
				self:updateUI()
			end
			warTaleVoApi:refreshLevelData(callBack)
		else
			self.reFlag = false
			self.countDown = 0
		end
	end
end

function warTaleLevelDialog:showCompleted()
	if self.preDialog and self.preDialog.bgLayer then
		self.preDialog.bgLayer:setVisible(false)
	end
end