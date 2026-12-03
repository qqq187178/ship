-- 活动进化骰子 第1页 抽奖
acJhszDialogTab1={}

function acJhszDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.playingTurn = nil -- 当前播放到第几轮抽奖动画
	nc.playSkipFlag = nil -- 跳过动画的标识
	nc.playingSpTb = {}
	nc.cellW = 46
	nc.tempLotteryRange = nil -- 临时的中奖范围，为了展示十连抽每次的抽奖范围动画

	G_ap("public/acXytz/acXytzImages")
	return nc
end

function acJhszDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	local st, et = acJhszVoApi:getActiveDate()
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-180), str, G_getLS(22,18), 450, {anchorCcp=ccp(0.5,0.5), childNum=10, lbType="center", lbTypeV="center"})

	local function clickDisplayHandler()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		local rewardTb = FormatItem(acJhszVoApi:getCfg("p2"),nil,true)
		G_showRewardSmallDialog2(self.layerNum+1, rewardTb, nil, getlocal("acJhsz_loseReward"), nil, nil, nil, {cellHeight=120})
	end
	G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-45, G_SH-580), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickDisplayHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=10, touchNum=8})

	G_addSp_noPlist(self.bgLayer, "public/acJhsz/acJhsz_bkg1.jpg", ccp(G_SW/2,G_SH-410), {anchorCcp=ccp(0.5,1), childNum=0})

	self:initContent()

	return self.bgLayer
end

function acJhszDialogTab1:initContent()
    self:initRecharge()
	self:initLight()
	self:initDice()
	self:initBtn()
end

function acJhszDialogTab1:initRecharge()

	if G_isNull(self.bgLayer) == true then
		do return end
	end
	
	if G_isNull(self.rechargeLayer) == false then
        self.rechargeLayer:removeFromParentAndCleanup(true)
        self.rechargeLayer = nil
    end

    self.rechargeLayer = CCLayer:create()
    self.rechargeLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.rechargeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.rechargeLayer,4)

	local bg = G_addSp(self.rechargeLayer, ccp(G_SW/2,G_SH-210), "acJhsz_rechargeBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

	local rechargeCfg = acJhszVoApi:getCfg("dim")
	local propItem = FormatItem(acJhszVoApi:getCfg("prop"),nil,true)[1]
	if propItem then
		propItem.num = rechargeCfg[2]
		local iconWidth = 80
		local iconSp = G_addItem(bg, self.layerNum, ccp(30,G_getH(bg)/2), iconWidth, propItem, {anchorCcp=ccp(0,0.5),touchNum=8,isShowNum=true, childNum=1})
	
		G_addWrapLb(bg, ccp(G_getPx(iconSp)+iconWidth+20,G_getPy(iconSp)), getlocal("acJhsz_rechargeDesc",{acJhszVoApi:getRechageNum(),rechargeCfg[1],rechargeCfg[2]}), G_getLS(20,16), 310, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="center"})

		local function clickBtnHandler()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)
			if acJhszVoApi:checkIsDisplayStatus() == true then
				G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
				do return end
			end
			if acJhszVoApi:checkCanRechargeRwdNum() > 0 then
				local function rCallBack()
					self:initRecharge()
					self:initBtn()
				end
				acJhszVoApi:requestRechargeRwd(rCallBack)
			else
				G_closeAllCommonDialog()
            	vipVoApi:showRechargeDialog(3)
			end
		end
	
		local btnPic = "newUI_btn5.png"
		local btnStr = getlocal("activity_bindcontinueRecharge_recharge")
		if acJhszVoApi:checkCanRechargeRwdNum() > 0 then
			btnPic = "newUI_btn6.png"
			btnStr = getlocal("acJhsz_rechargeGet",{acJhszVoApi:checkCanRechargeRwdNum()})
		end
		local btnItem, btnMenu = G_addBtn(bg, self.layerNum, ccp(G_getW(bg)-20, G_getPy(iconSp)), btnStr, btnPic, btnPic, clickBtnHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=8, fsize=G_getLS(20,16)})
	end
end

function acJhszDialogTab1:initLight()

	if G_isNull(self.bgLayer) == true then
		do return end
	end
	
	if G_isNull(self.lightLayer) == true then
		self.lightLayer = CCLayer:create()
		self.lightLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
		self.lightLayer:setPosition(0, 0)
		self.bgLayer:addChild(self.lightLayer,5)

		local bg = G_addSp(self.lightLayer, ccp(G_SW/2,G_SH-340), "acJhsz_lightBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1, tag=10})

		local runLightActionSp = G_addSp(bg, ccp(G_getW(bg)/2,G_getH(bg)/2+15), "acJhsz_roundLight_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10, scale=2, tag=17})
		G_setBlendFunc(runLightActionSp, GL_SRC_ALPHA, GL_ONE)
		runLightActionSp:setVisible(false)

		local rwdItemPosY = 150
		local propActionSp = G_addSp(bg, ccp(G_getW(bg)/2,rwdItemPosY), "acJhsz_propLight_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=20, tag=18})
		G_setBlendFunc(propActionSp, GL_SRC_ALPHA, GL_ONE)
		propActionSp:setVisible(false)
		
		local lightSpTb = {}
		lightSpTb[1] = G_addSp(bg, ccp(G_getW(bg)/2,G_getH(bg)), "acJhsz_light1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
		lightSpTb[2] = G_addSp(bg, ccp(G_getPx(lightSpTb[1]),G_getPy(lightSpTb[1])), "acJhsz_light2.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
		lightSpTb[2]:setVisible(false)

		local time = 0.7
		for k, v in pairs(lightSpTb) do
			local function cb1()
				v:setVisible(k == 2)
			end
			local func1 = CCCallFunc:create(cb1)
			local function cb2()
				v:setVisible(k == 1)
			end
			local func2 = CCCallFunc:create(cb2)
			local delayT1 = CCDelayTime:create(time)
			local delayT2 = CCDelayTime:create(time)
			local seq = G_getActionSequence({func1, delayT1, func2, delayT2})
			v:runAction(CCRepeatForever:create(seq))
		end

		local tvWidth = G_SW - 64
		local rwdTb = FormatItem(acJhszVoApi:getCfg("p1"), nil, true)
		local cellWidth = 95
		self.rwdItemPosXTb = G_getIconSequencePosx(2,cellWidth,G_getW(bg)/2,#rwdTb)
		for k, v in pairs(rwdTb) do
			G_addItem(bg, self.layerNum, ccp(self.rwdItemPosXTb[k],rwdItemPosY), 80, v, {anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=true, showFdj=true})
		end

		local barBg = G_addSp(bg, ccp(G_getW(bg)/2,100), "acJhsz_greenBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1, tag=11})
		G_addSp(barBg, ccp(0,G_getH(barBg)/2), "acJhsz_forbid.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})

		local greenSp = G_addSp(barBg, ccp(G_getW(barBg)/2,G_getH(barBg)/2), "acJhsz_green.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=5, tag=12})
		greenSp:setVisible(false)
		local greenBlinkSp = G_addSp(barBg, ccp(G_getW(barBg)/2,G_getH(barBg)/2), "acJhsz_greenBlink.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=6, tag=14})
		greenBlinkSp:setVisible(false)

		local redBgSp = G_addSp(barBg, ccp(G_getW(barBg)/2,G_getH(barBg)/2), "acJhsz_redBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, tag=15})
		redBgSp:setVisible(false)

		local redBlinkSp = G_addSp(barBg, ccp(G_getW(barBg)/2,G_getH(barBg)/2), "acJhsz_redBlink.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3, tag=16})
		redBlinkSp:setVisible(false)
		
		for i = 0, 12, 1 do
			if i <= 11 and i > 0 then
				G_addSp(barBg, ccp(i * self.cellW,G_getH(barBg)/2), "acJhsz_split.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=7})
			end

			G_addLb(barBg, ccp(i * self.cellW,-1), i, 20, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", fColor=ccc3(32,99,51)})
		end

		local flagSp = G_addSp(barBg, ccp(G_getW(barBg)/2,G_getH(barBg)/2), "acJhsz_flag.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10, tag=13})
		flagSp:setVisible(false)
    end

	local bg = tolua.cast(self.lightLayer:getChildByTag(10), "CCSprite")
	if bg then
		local barBg = tolua.cast(bg:getChildByTag(11), "CCSprite")
		if barBg then
			local greenSp = tolua.cast(barBg:getChildByTag(12), "CCSprite")
			if greenSp then
				local num1, num2 = self:getLotteryRwdRange()
				if num1 and num2 then
					self:setLotteryRwdRange({num1, num2})
					greenSp:setVisible(true)
					greenSp:setScaleX((num2 - num1) * self.cellW / G_getW(greenSp))
					greenSp:setPositionX(num1 * self.cellW)
				else
					greenSp:setVisible(false)
				end
			end

			local flagSp = tolua.cast(barBg:getChildByTag(13), "CCSprite")
			if flagSp then
				local dice = acJhszVoApi:getCurLotteryDiceTotal()
				if dice > 0 then
					flagSp:setVisible(true)
					flagSp:setPositionX(dice * self.cellW)
				else
					flagSp:setVisible(false)
				end
			end
		end
	end
end

function acJhszDialogTab1:initDice()

	if G_isNull(self.bgLayer) == true then
		do return end
	end

	if G_isNull(self.diceLayer) == true then
		self.diceLayer = CCLayer:create()
		self.diceLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
		self.diceLayer:setPosition(0, 0)
		self.bgLayer:addChild(self.diceLayer,1)

		local posTb = {ccp(160, G_SH-710),ccp(G_SW-160, G_SH-710)}
		for i = 1, 2, 1 do
			G_addSp(self.diceLayer, posTb[i], "ac_xytz_dice1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, tag=10+i, scale=0.7})
			G_addSp(self.diceLayer, ccp(posTb[i].x,posTb[i].y-40), "acJhsz_shadow.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
		end
	end

	local diceNum1, diceNum2 = acJhszVoApi:getCurLotteryDice()
	local diceNumTb = {diceNum1 or 1, diceNum2 or 1}
	for i = 1, 2, 1 do
		local diceSp = tolua.cast(self.diceLayer:getChildByTag(10+i), "CCSprite")
		if diceSp then
			G_changeSprite(diceSp, "ac_xytz_dice"..diceNumTb[i]..".png")
		end
	end
end

function acJhszDialogTab1:initBtn()

	if G_isNull(self.bgLayer) == true then
		do return end
	end

	if G_isNull(self.lotteryMenu) == false then
        self.lotteryMenu:removeFromParentAndCleanup(true)
        self.lotteryMenu = nil
    end

	local propItem = FormatItem(acJhszVoApi:getCfg("prop"),nil,true)[1]
	
	local function lotteryHandler(tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		if acJhszVoApi:checkIsDisplayStatus() == true then
			G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
			do return end
		end
		local function toLottery(num, gem, free)
			local function lotteryCallBack(playData)
				if playData then
					self:playHandler(playData)
				else
					self:refreshLottery()
				end
			end
			acJhszVoApi:requestLottery(lotteryCallBack, num, gem, free)
		end
		local lotteryNum = tag - 10
		local costPropNum = propItem.num * lotteryNum
		local costGems = nil
		local freeFlag = acJhszVoApi:getLotteryFreeNum() > 0 and 1 or nil
		if lotteryNum == 1 and freeFlag == 1 then -- 只有单抽有免费
			toLottery(lotteryNum, nil, freeFlag)
			do return end
		end
		if acJhszVoApi:getLotteryPropNum() >= costPropNum then
			toLottery(lotteryNum)
		else
			costGems = (costPropNum - acJhszVoApi:getLotteryPropNum()) * acJhszVoApi:getCfg("buy")
			local function confirm()
				if costGems > playerVoApi:getGems() then
					GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+2,costGems)
				else
					toLottery(lotteryNum, costGems)
				end
			end
			G_showSureAndCancle2(self.layerNum+1,getlocal("acJhsz_lotteryPrompt",{propItem.name, costGems}),confirm)
		end
	end

	local btnPic = "newUI_btn5.png"
	local btnStr = getlocal("acJhsz_lotteryBtnName",{1})
	local isFree = false
	if acJhszVoApi:getLotteryFreeNum() > 0 then
		isFree = true
		btnStr = getlocal("daily_lotto_tip_2")
		btnPic = "newUI_btn6.png"
	end
	local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0,0), btnStr, btnPic, btnPic, lotteryHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), childNum=10, touchNum=8, tag=11})
	self.lotteryMenu = btnMenu
	btnItem1:setPosition(G_SW/4+20, G_is5x(110, 30))

	local btnItem2 = GetButtonItem6("newUI_btn4.png",lotteryHandler,getlocal("acJhsz_lotteryBtnName",{10}),G_getLS(20,16))
	btnMenu:addChild(btnItem2)
	btnItem2:setTag(20)
	btnItem2:setPosition(G_SW/4*3-20, G_getPy(btnItem1))

	local function addCost(btnItem, num)
		
		local iconSp = G_addItem(btnItem, self.layerNum, ccp(G_getW(btnItem)/2-15,G_getH(btnItem)+20), 40, propItem, {anchorCcp=ccp(1,0.5),touchNum=8, isShowNum=false, childNum=1, isNoBg=true})
		
		local costNum = propItem.num * num
		local costLb = G_addLb(btnItem, ccp(G_getPx(iconSp)+5,G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{acJhszVoApi:getLotteryPropNum(), costNum}), 20, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

		if acJhszVoApi:getLotteryPropNum() < costNum then
			costLb:setColor(G_ColorRedFlower)
		end
	end

	if isFree == false then
		addCost(btnItem1, 1)
	end
	addCost(btnItem2, 10)
end

function acJhszDialogTab1:refreshLottery()
	if G_isNull(self.bgLayer) == true then
		do return end
	end
	self:initDice()
	self:initBtn()
	self:initLight()
end

function acJhszDialogTab1:skipLotteryAction()

	self.playSkipFlag = true
	if self.playingSpTb then
		for k, v in pairs(self.playingSpTb) do
			if G_isNull(v) == false then
				v:stopAllActions()
			end
		end
		self.playingSpTb = {}
	end

	self:hideActionSp()

	local needShowRwd = {}
	for i = self.playingTurn, #self.playingData, 1 do
		local turnData = self.playingData[i]
		if turnData and turnData[3] then
			local rewardList = FormatItem(turnData[3],nil,true)
			for k, v in pairs(rewardList) do
				table.insert(needShowRwd, v)
			end
		end
	end
	FormatItem2(needShowRwd,false,true,nil,self.bgLayer,nil,true)

	self.playingTurn = nil
	self.playingData = nil

	if G_isNull(self.actionLayer) == false then
		self.actionLayer:removeFromParentAndCleanup(true)
		self.actionLayer = nil
	end

	self:refreshLottery()
end

function acJhszDialogTab1:playHandler(playData)
	if playData == nil or #playData < 1 then
		do return end
	end

	if G_isNull(self.actionLayer) == false then
        self.actionLayer:removeFromParentAndCleanup(true)
        self.actionLayer = nil
    end

	self.actionLayer = CCLayer:create()
    self.actionLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.actionLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.actionLayer, 10)

	local function clickHandler()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:skipLotteryAction()
	end
	local touchBg = G_addScale9Sp(self.actionLayer, ccp(0,0), "BlackBg.png", CCRect(2, 2, 1, 1), CCSizeMake(G_SW, G_SH), {layerNum=self.layerNum, touchNum=20, anchorCcp=ccp(0,0), childNum=-1, callFun=clickHandler})
	touchBg:setVisible(false)

	self.playSkipFlag = nil
	self.playingTurn = 0
	self.playingData = playData
	self:playOnce()
end

function acJhszDialogTab1:playOnce()
	if G_isNull(self.bgLayer) == true then
		do return end
	end
	if self.playSkipFlag == true then
		do return end
	end
	if self.playingTurn ~= nil and self.playingData ~= nil then
		self.playingTurn = self.playingTurn + 1
		local turnData = self.playingData[self.playingTurn]
		if turnData then
			local function callBack()
				self:playOnce()
			end
			self:playLotteryAction(turnData,callBack)
		else
			self:skipLotteryAction()
		end
	end
end

function acJhszDialogTab1:playLotteryAction(turnData,cb)
	if G_isNull(self.bgLayer) == true then
		do return end
	end

	if G_isNull(self.diceLayer) == true then
		do return end
	end

	local isRwd = turnData[1] -- 是否中大奖
	local diceNumTb = turnData[2] -- 摇出来的数字
	local rewardList = turnData[3] -- 此次奖励
	local lotteryRange = turnData[4] -- 摇完之后的数字范围
	local bigRwdIdx = turnData[5] -- 大奖在奖池中的idx

	self:cursorHandler(0,false)

	local function rwdEffCallBack()
		self:setLotteryRwdRange(lotteryRange)
		self:refreshLotteryRange()
		if rewardList then
			FormatItem2(rewardList,false,true,nil,self.bgLayer)
		end
		if cb then
			cb()
		end
	end

	local function playResultAction()
		if G_isNull(self.lightLayer) == true then
			do return end
		end
		local bgSp = tolua.cast(self.lightLayer:getChildByTag(10), "CCSprite")
		if bgSp then
			if isRwd == 1 then -- 成功，中大奖
				self:blinkHandler(isRwd)
				local actionSp = tolua.cast(bgSp:getChildByTag(17), "CCSprite")
				if actionSp then
					actionSp:setVisible(true)
					local action1 = G_getImageSequenceAnimate("acJhsz_roundLight_",1,10,0.1,false)
					local action2 = G_getImageSequenceAnimate("acJhsz_roundLight_",1,10,0.08,false)
					local action3 = G_getImageSequenceAnimate("acJhsz_roundLight_",1,10,0.05,false)
					local seq = G_getActionSequence({action1,action2,action3})
					actionSp:runAction(seq)
					table.insert(self.playingSpTb, actionSp)

					local propActionSp = tolua.cast(bgSp:getChildByTag(18), "CCSprite")
					if propActionSp then
						propActionSp:setVisible(true)
						propActionSp:setOpacity(0)
						propActionSp:setPositionX(self.rwdItemPosXTb[bigRwdIdx]) 
						local function actionCallBack()
							if G_isNull(actionSp) == false then
								actionSp:setVisible(false)
							end
							if G_isNull(propActionSp) == false then
								propActionSp:setVisible(false)
							end
							rwdEffCallBack()
						end
						local delayT1 = CCDelayTime:create(0.1*10 + 0.08*10 + 0.05*6)
						local fade1 = CCFadeIn:create(0.01)
						local action4 = G_getImageSequenceAnimate("acJhsz_propLight_",1,8,0.1,false)
						local fade2 = CCFadeOut:create(0.01)
						local actionFunc = CCCallFunc:create(actionCallBack)
						propActionSp:runAction(G_getActionSequence({delayT1,fade1,action4,fade2,actionFunc}))
						table.insert(self.playingSpTb, propActionSp)
					else
						rwdEffCallBack()
					end
				else
					rwdEffCallBack()
				end
			else
				self:blinkHandler(isRwd,rwdEffCallBack)
			end
		end
	end

	-- 两个骰子，随即将转动次数
	local randNumTb = {math.random(1,4), math.random(1,4)}
	-- 如果两个骰子转动次数一样，则随机给一个次数+1
	if randNumTb[1] == randNumTb[2] then
		local idx = math.random(1,2)
		print("次数一样，第"..idx.."个骰子转动次数+1")
		randNumTb[idx] = randNumTb[idx] + 1
	end
	local maxNum = math.max(randNumTb[1], randNumTb[2])
	local diceNumTmp = nil
	for k, v in pairs(randNumTb) do
		local diceSp = tolua.cast(self.diceLayer:getChildByTag(10+k), "CCSprite")
		if diceSp then
			local acArr = {}
			for i = 1, v, 1 do
				local action = G_getImageSequenceAnimate("ac_xytz_dicePlay_", 1, 10, 0.1, false)
				table.insert(acArr, action)
			end
			
			local function endFunc()
				if self.playSkipFlag == true then
					do return end
				end
				-- 骰子转出数字
				G_changeSprite(diceSp, "ac_xytz_dice"..diceNumTb[k]..".png")
				local function cursorCallback()
					if v == maxNum then -- 所有骰子转动完成，需要播放结果数据
						playResultAction()
					end
				end
				if diceNumTmp == nil then
					diceNumTmp = diceNumTb[k]
				else
					diceNumTmp = diceNumTmp + diceNumTb[k]
				end
				-- 移动游标
				self:cursorHandler(diceNumTmp,true,cursorCallback)
			end
			local callFunc = CCCallFunc:create(endFunc)
			table.insert(acArr, callFunc)
			
			local seq = G_getActionSequence(acArr)
			diceSp:runAction(seq)
			table.insert(self.playingSpTb, diceSp)
		end
	end
end

function acJhszDialogTab1:cursorHandler(dice,useAction,cb)
	if G_isNull(self.lightLayer) == true then
		do return end
	end
	local bg = tolua.cast(self.lightLayer:getChildByTag(10), "CCSprite")
	if bg then
		local barBg = tolua.cast(bg:getChildByTag(11), "CCSprite")
		if barBg then
			local flagSp = tolua.cast(barBg:getChildByTag(13), "CCSprite")
			if flagSp then
				if dice >= 0 then
					flagSp:setVisible(true)
					local posX = dice * self.cellW
					if useAction == true then
						local acMove = CCMoveTo:create(0.4, ccp(posX,G_getPy(flagSp)))
						local function funcHandler()
							if cb then
								cb()
							end
						end
						local acFunc = CCCallFunc:create(funcHandler)
						flagSp:runAction(G_getActionSequence({acMove,acFunc}))
						table.insert(self.playingSpTb, flagSp)
					else
						flagSp:setPositionX(posX)
						if cb then
							cb()
						end
					end
				else
					flagSp:setVisible(false)
					if cb then
						cb()
					end
				end
			end
		end
	end
end

function acJhszDialogTab1:hideActionSp()
	if G_isNull(self.lightLayer) == true then
		do return end
	end
	local bg = tolua.cast(self.lightLayer:getChildByTag(10), "CCSprite")
	if bg then
		local barBg = tolua.cast(bg:getChildByTag(11), "CCSprite")
		if barBg then
			for i = 12, 18, 1 do
				if i ~= 13 then
					local parentSp = i > 16 and bg or barBg
					local sp = tolua.cast(barBg:getChildByTag(i), "CCSprite")
					if sp then
						sp:setVisible(false)
					end
				end
			end
		end
	end
end

function acJhszDialogTab1:blinkHandler(isRwdFlag,cb)
	if G_isNull(self.lightLayer) == true then
		do return end
	end
	local bg = tolua.cast(self.lightLayer:getChildByTag(10), "CCSprite")
	if bg then
		local barBg = tolua.cast(bg:getChildByTag(11), "CCSprite")
		if barBg then
			if isRwdFlag == 0 then
				local redBgSp = tolua.cast(barBg:getChildByTag(15), "CCSprite")
				if redBgSp then
					redBgSp:setVisible(true)
				end
				local redBlinkSp = tolua.cast(barBg:getChildByTag(16), "CCSprite")
				if redBlinkSp then
					redBlinkSp:setVisible(true)
					redBlinkSp:setOpacity(0)
					local function acCallBack()
						if G_isNull(redBgSp) == false then
							redBgSp:setVisible(false)
						end
						if cb then
							cb()
						end
					end
					local acFunc = CCCallFunc:create(acCallBack)
					local seq = G_getActionSequence({CCFadeIn:create(0.1),CCFadeOut:create(0.1),CCFadeIn:create(0.1),CCFadeOut:create(0.1),CCFadeIn:create(0.1),CCFadeOut:create(0.5),acFunc})
					redBlinkSp:runAction(seq)
					table.insert(self.playingSpTb, redBlinkSp)
				end
			elseif isRwdFlag == 1 then
				local greenSp = tolua.cast(barBg:getChildByTag(12), "CCSprite")
				if greenSp then
					greenSp:setVisible(true)
					local greenBlinkSp = tolua.cast(barBg:getChildByTag(14), "CCSprite")
					if greenBlinkSp then
						greenBlinkSp:setVisible(true)
						greenBlinkSp:setOpacity(0)
						local num1, num2 = self:getLotteryRwdRange()
						if num1 and num2 then
							greenBlinkSp:setScaleX((num2 - num1) * self.cellW / G_getW(greenBlinkSp))	
							greenBlinkSp:setPositionX(G_getPx(greenSp))
						end
						local function acCallBack()
							if cb then
								cb()
							end
						end
						local acFunc = CCCallFunc:create(acCallBack)
						local seq = G_getActionSequence({CCFadeIn:create(0.1),CCFadeOut:create(0.1),CCFadeIn:create(0.1),CCFadeOut:create(0.1),CCFadeIn:create(0.1),CCFadeOut:create(0.5),acFunc})
						greenBlinkSp:runAction(seq)
						table.insert(self.playingSpTb, greenBlinkSp)
					end
				end
			end
		end
	end
end

function acJhszDialogTab1:refreshLotteryRange()
	if G_isNull(self.lightLayer) == true then
		do return end
	end
	local bg = tolua.cast(self.lightLayer:getChildByTag(10), "CCSprite")
	if bg then
		local barBg = tolua.cast(bg:getChildByTag(11), "CCSprite")
		if barBg then
			local greenSp = tolua.cast(barBg:getChildByTag(12), "CCSprite")
			if greenSp then
				local num1, num2 = self:getLotteryRwdRange()
				if num1 and num2 then
					greenSp:setVisible(true)
					greenSp:setScaleX((num2 - num1) * self.cellW / G_getW(greenSp))
					greenSp:setPositionX(num1 * self.cellW)
				else
					greenSp:setVisible(false)
				end
			end
		end
	end
end

function acJhszDialogTab1:getLotteryRwdRange()
	if self.playingTurn == nil then -- 没有播放动画,取服务器的数据
		self.tempLotteryRange = nil
		local m, n = acJhszVoApi:getLotteryRwdRange()
		return m, n
	else
		if self.tempLotteryRange then
			return self.tempLotteryRange[1], self.tempLotteryRange[2]
		end
	end
end

function acJhszDialogTab1:setLotteryRwdRange(data)
	self.tempLotteryRange = data
end

function acJhszDialogTab1:tick()
end

function acJhszDialogTab1:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil
end
