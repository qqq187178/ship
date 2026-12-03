-- 领地玩法 资源信息弹板
mechaGameResInfoSD=newSmallDialog:new()

function mechaGameResInfoSD:new(isSelf, resIndex, closeCallFunc)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.isSelf = isSelf
    nc.resIndex = resIndex
	nc.closeCallFunc = closeCallFunc
	nc.curUseShipNum = 0
	nc.mySpeed = 0
	nc.enemySpeed = 0

	return nc
end

function mechaGameResInfoSD:disposeOther() 
	eventDispatcher:removeEventListener("mechaGame.res.sync",self.refreshListener)
    self.refreshListener = nil

    base:removeFromNeedRefresh(self)
end

function mechaGameResInfoSD:initContent()
	base:addNeedRefresh(self)

	local domainInfo = mechaGameVoApi:getDomainData(self.isSelf)
	self.domainInfo = domainInfo
	self.boxInfo = domainInfo.boxList[self.resIndex]
	self.boxY = self.dialogHeight-130

	local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1), childNum=0})

	-- 箱子配置信息
	self:addBoxShowInfo()

	-- 当前使用的船的数量
	local bid = self.boxInfo[2]
	local boxCfg = mechaGameVoApi:getBoxCfg(bid)
	local leftShipNum = mechaGameVoApi:getFreeFleetNum() -- 剩余的空闲的船的数量
	local curUseNum = self:getUsingShipNum() -- 当前已经上阵的船队数量
	local canUseNum = leftShipNum + curUseNum -- 当前可用的船队数量
	local maxCanUseNum = math.min(canUseNum, boxCfg.cargoLimit) -- 可上阵的最多船队数量
	if maxCanUseNum > 0 then
		self.curUseShipNum = math.max(1, curUseNum)
	end

	self.mySpeed = mechaGameVoApi:countSelfSpeed(self.boxInfo[2], self.curUseShipNum, self.isSelf, self.boxInfo[1])
	if self.isSelf == true then
		self.enemySpeed = self.boxInfo[7] and self.boxInfo[7][1] or 0
	else
		self.enemySpeed = self.boxInfo[6] and self.boxInfo[6][1] or 0
	end

	-- 抢夺双方的信息
	if self.isSelf == true then
		self:refreshRobL(self.curUseShipNum)
		self:refreshRobR()
	else
		self:refreshRobL()
		self:refreshRobR(self.curUseShipNum)
	end

	-- 两个箭头
	-- 归属防守方
	self.arrow0 = G_addSp(self.bgLayer, ccp(75, self.boxY), "mechaGame_arrow0.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
	-- 归属抢夺方
	self.arrow1 = G_addSp(self.bgLayer, ccp(self.dialogWidth-75, self.boxY), "mechaGame_arrow1.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
	
	self:refreshArrowShow()

	-- 上阵数量、时间、按钮
	self:refreshTimeInfo()

	-- 资源状态变化的监听
    local function onRefresh(event,data)
        self:updateUI()
	end
	self.refreshListener=onRefresh
	eventDispatcher:addEventListener("mechaGame.res.sync",self.refreshListener)

end

-- 当前正在使用的船的数量
function mechaGameResInfoSD:getUsingShipNum()
	local curUsing = 0
	if self.isSelf == true then
		if next(self.boxInfo[6]) then
			curUsing = self.boxInfo[6][2]
		end
	else
		if next(self.boxInfo[7]) then
			curUsing = self.boxInfo[7][2]
		end
	end
	return curUsing
end

function mechaGameResInfoSD:refreshTimeInfo()
    if self.botBg then
        self.botBg:removeFromParentAndCleanup(true)
        self.botBg = nil
    end
	self.botBg=CCLayer:create()
    self.botBg:setContentSize(CCSizeMake(self.dialogWidth,210))
    self.botBg:setAnchorPoint(ccp(0,0))
    self.botBg:setPosition(0,0)
    self.bgLayer:addChild(self.botBg, 3)

	local bid = self.boxInfo[2]
	local boxCfg = mechaGameVoApi:getBoxCfg(bid)

	local function btnNumTouch(tag, obj)
		-- if G_checkClickEnable()==false then
		-- 	do
		-- 		return
		-- 	end
		-- else
		-- 	base.setWaitTime=G_getCurDeviceMillTime()
		-- end
		PlayEffect(audioCfg.mouseClick)

		local curUseNum = self:getUsingShipNum() -- 当前已经上阵的船队数量
		local leftShipNum = mechaGameVoApi:getFreeFleetNum() -- 剩余的空闲的船的数量

		local canUseNum = leftShipNum + curUseNum -- 当前可用的船队数量
		local maxCanUseNum = math.min(canUseNum, boxCfg.cargoLimit) -- 可上阵的最多船队数量
		
		if tag == 111 then
			local minUseNum = 1
			if curUseNum > 0 then
				minUseNum = 0
			end
			self.curUseShipNum = math.max(minUseNum, self.curUseShipNum-1)
		elseif tag == 222 then
			local tempNum = math.min(maxCanUseNum, self.curUseShipNum+1)
			self.curUseShipNum = math.min(tempNum, canUseNum)
		end
		local numStr = ""
		if self.curUseShipNum then
			numStr = getlocal("ac_redbagback_lb3", {self.curUseShipNum, maxCanUseNum})
		end
		self.useNumLb:setString(numStr)

		self.mySpeed = mechaGameVoApi:countSelfSpeed(self.boxInfo[2], self.curUseShipNum, self.isSelf, self.boxInfo[1])

		if self.isSelf == true then
			self:refreshRobL(self.curUseShipNum)
			self:refreshRobR()
		else
			self:refreshRobL()
			self:refreshRobR(self.curUseShipNum)
		end

		self:refreshArrowShow()
		self:refreshTimeInfo()
	end

	local btnTb = {} -- 333 采集 444锁定 555确定 666抢夺
	local btnY = 50
	local addTimeFlag = 0 -- 0 可抢夺  1 没船  2 正在被其他人抢夺
	local curUseNum = self:getUsingShipNum() -- 当前已经上阵的船队数量
	local leftShipNum = mechaGameVoApi:getFreeFleetNum() -- 剩余的空闲的船的数量
	local canUseNum = leftShipNum + curUseNum -- 当前可用的船队数量

	if self.isSelf == true then -- 自己的领地
		if canUseNum > 0 then
			addTimeFlag = 0
			-- 采集按钮
			table.insert(btnTb, {pos=ccp(self.dialogWidth/2-115, btnY), strKey="allianceDomain_collect", pic="newUI_btn5.png", tag=333})
		else
			addTimeFlag = 1
			table.insert(btnTb, {pos=ccp(self.dialogWidth/2-115, btnY), strKey="confirm", pic="newUI_btn5.png", tag=555})
		end
		-- 锁定按钮
		if self.boxInfo[3] == 0 then -- 没锁
			table.insert(btnTb, {pos=ccp(self.dialogWidth/2+115, btnY), strKey="skill_lock_btn1", pic="newUI_btn4.png", tag=444})
		else
			table.insert(btnTb, {pos=ccp(self.dialogWidth/2+115, btnY), strKey="mechaGame_btn_locked", pic="newUI_btn4.png", tag=444, enabled=false})
		end
	else
		if self.boxInfo[7] and self.boxInfo[7][3] then -- 有人在抢
			local uid = self.boxInfo[7][3][1]
			if uid and G_checkIsSameNumber(uid, playerVoApi:getUid()) == true then -- 自己在抢别人的资源
				addTimeFlag = 0
				-- 采集按钮
				table.insert(btnTb, {pos=ccp(self.dialogWidth/2, btnY), strKey="mechaGame_lb_rob", pic="newUI_btn5.png", tag=666})
			else
				addTimeFlag = 2

				-- 确定按钮
				table.insert(btnTb, {pos=ccp(self.dialogWidth/2, btnY), strKey="confirm", pic="newUI_btn5.png", tag=555})
			end
		else -- 没人抢
			if canUseNum > 0 then
				addTimeFlag = 0
				-- 采集按钮
				table.insert(btnTb, {pos=ccp(self.dialogWidth/2, btnY), strKey="mechaGame_lb_rob", pic="newUI_btn5.png", tag=666})
			else
				addTimeFlag = 1
				table.insert(btnTb, {pos=ccp(self.dialogWidth/2, btnY), strKey="confirm", pic="newUI_btn5.png", tag=555})
			end
		end
	end

	if addTimeFlag == 0 then
		local curUseNum = self:getUsingShipNum() -- 当前已经上阵的船队数量
		local leftShipNum = mechaGameVoApi:getFreeFleetNum() -- 剩余的空闲的船的数量

		local canUseNum = leftShipNum + curUseNum -- 当前可用的船队数量
		local maxCanUseNum = math.min(canUseNum, boxCfg.cargoLimit) -- 可上阵的最多船队数量
		-- 上阵数量展示、加减号
		local shipNumBg = G_addSp(self.botBg,ccp(self.dialogWidth/2, 175),"newUI_numBkg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true, childNum=1})
		self.useNumLb = G_addLb(shipNumBg, ccp(G_getW(shipNumBg)/2, G_getH(shipNumBg)/2), getlocal("ac_redbagback_lb3", {self.curUseShipNum, maxCanUseNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
		local btnNumY = G_getH(shipNumBg)/2

		local btnMin = G_addBtn(shipNumBg, self.layerNum, ccp(5,btnNumY), nil, "newUI_minBtn.png", "newUI_minBtn.png", btnNumTouch, {anchorCcp=ccp(1,0.5), touchNum=4, tag=111})
		local btnPlus = G_addBtn(shipNumBg, self.layerNum, ccp(G_getW(shipNumBg)-5,btnNumY), nil, "newUI_plusBtn.png", "newUI_plusBtn.png", btnNumTouch, {anchorCcp=ccp(0,0.5), touchNum=4, tag=222})

		-- 剩余采集时间
		self.timeLb = G_addLb(shipNumBg, ccp(G_getW(shipNumBg)/2, -15), "", G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
		self:tick()
	else
		local tipsStr = getlocal("mechaGame_lb_tipsRob"..addTimeFlag)
		G_addWrapLb(self.botBg, ccp(self.dialogWidth/2, 155), tipsStr, G_getLS(20,16), self.dialogWidth - 15, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = G_ColorRed})
	end


	local lockPInfo = mechaGameVoApi:getLockProp()-- 锁定道具
	local function btnFunc(tag, obj)
        if math.abs(G_getCurDeviceMillTime()-base.setWaitTime)<=200 then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		PlayEffect(audioCfg.mouseClick)

		local function reqCallBack()
			if self.closeCallFunc then
				self.closeCallFunc(self.isSelf)
			end

			self:close()
		end

		local curUseNum = self:getUsingShipNum() -- 当前已经上阵的船队数量
		if self.curUseShipNum <= 0 and (tag == 333 or tag == 666) then
			if curUseNum > 0 then
				-- 召回
				mechaGameVoApi:callFleet(reqCallBack, self.boxInfo[1])
				do return end
			else
				self:close()
				do return end
			end
		end

		if tag == 333 then -- 采集
			mechaGameVoApi:gatherRes(reqCallBack, self.resIndex, self.curUseShipNum)
		elseif tag == 444 then -- 锁定
			-- 判断锁定道具够够不够
			local ownNum = mechaGameVoApi:getItemNum(lockPInfo.key)
			if ownNum <= 0 then				
				G_showTipsDialog(getlocal("ac_gpsj_lb8", {lockPInfo.name}))
				do return end
			end

			local function lockConfirm()
				mechaGameVoApi:lockRes(reqCallBack, self.resIndex)
			end

			smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), lockConfirm, getlocal("dialog_title_prompt"), getlocal("mechaGame_lb_lockConfirm", {lockPInfo.name}), nil, self.layerNum + 1)
		elseif tag == 555 then
			self:close()
		elseif tag == 666 then -- 抢别人的资源
			local uid = self.domainInfo.uinfo[1]
			local leftRobTime, maxRobNum = mechaGameVoApi:getLeftRobTime()
			if leftRobTime <= 0 then -- 抢夺次数达到上限
				G_showTipsDialog(getlocal("mechaGame_lb_tipsRobLimit"))
				do return end
			end

			-- 正在抢这个人的别的资源
			local robNum = mechaGameVoApi:checkIsRob(uid, self.boxInfo[1])
			if robNum > 0 then
				G_showTipsDialog(getlocal("backstage37105"))
				do return end	
			end

			mechaGameVoApi:robRes(reqCallBack, uid, self.resIndex, self.curUseShipNum)
		end
	end

	for k, v in pairs(btnTb) do
		local funcBtn =  G_addBtn(self.botBg, self.layerNum, v.pos, getlocal(v.strKey), v.pic, v.pic, btnFunc, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, tag=v.tag})
		if v.enabled ~= nil then
			funcBtn:setEnabled(v.enabled)
		end
		if v.tag == 444 then
			-- 锁定道具
			local iconY = G_getH(funcBtn)+15
			local ownNum = mechaGameVoApi:getItemNum(lockPInfo.key)
			local pIcon = G_getItemIcon(lockPInfo, 40, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
			pIcon:setAnchorPoint(ccp(1, 0.5))
			pIcon:setPosition(ccp(G_getW(funcBtn)/2, iconY))
			pIcon:setTouchPriority(-(self.layerNum-1)*20-6)
			funcBtn:addChild(pIcon, 1)
			
			local pNumLb = G_addLb(funcBtn, ccp(G_getW(funcBtn)/2, iconY), getlocal("ac_redbagback_lb3", {ownNum, 1}), 18, {anchorCcp=ccp(0,0.5)})
			if ownNum <= 0 then
				pNumLb:setColor(G_ColorRed)
			else
				pNumLb:setColor(G_ColorWhite)
			end
		end
	end
end

function mechaGameResInfoSD:refreshArrowShow()
	if self.isSelf == true then
		self.arrow0:setVisible(self.mySpeed > self.enemySpeed)
		self.arrow1:setVisible(self.mySpeed < self.enemySpeed)
	else
		self.arrow1:setVisible(self.mySpeed > self.enemySpeed)
		self.arrow0:setVisible(self.mySpeed < self.enemySpeed)
	end
end

function mechaGameResInfoSD:addBoxShowInfo()
	local bid = self.boxInfo[2]
	local boxCfg = mechaGameVoApi:getBoxCfg(bid)
	
	-- 箱子图标
	local boxPicStr = mechaGameVoApi:getResPic(bid)
	local rCfg
	if boxCfg.pool then
		rCfg = mechaGameVoApi:getConfig(boxCfg.pool)
	elseif boxCfg.r then
		rCfg = boxCfg.r
	end

	local function boxTouch()
		if rCfg then
			-- if G_checkClickEnable()==false then
			-- 	do
			-- 		return
			-- 	end
			-- else
			-- 	base.setWaitTime=G_getCurDeviceMillTime()
			-- end
			PlayEffect(audioCfg.mouseClick)
	
			G_showReward4(self.layerNum+1, CCSizeMake(540, 560), getlocal("confirm"), nil, rCfg, getlocal("super_weapon_challenge_reward_preview"), true, getlocal("ac_cszx_sjhdyxjl"))
		end
	end

	local boxSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.boxY), boxPicStr, {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=boxTouch})
	-- 等级
	local bgStr = "newUI_lvBg.png"
	local bgReact = CCRect(22,11,1,8)
	local lbColorTb = {ccc3(103, 237, 113), ccc3(77, 192, 255), ccc3(177, 105, 243)}
	if boxCfg.bgQuality >= 2 then
		bgStr = "mechaGame_lvBg"..boxCfg.bgQuality..".png"
		bgReact = CCRect(5, 10, 1, 1)
	end
	local lvBkg=G_addScale9Sp(boxSp, ccp(G_getW(boxSp)/2, 10), bgStr, bgReact, CCSizeMake(75, 24), {anchorCcp=ccp(0.5, 1), childNum=1})
	G_addLb(lvBkg, G_getC(lvBkg), G_LV()..boxCfg.boxLv, 16, {anchorCcp=ccp(0.5,0.5), fColor=lbColorTb[boxCfg.lvQuality]})

	-- 可获得的奖励图标以及数量
	local rInfo = FormatItem(self.boxInfo[8])[1]
	if rInfo then
		-- local icon = G_getItemIcon(rInfo, 50, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
		-- icon:setAnchorPoint(ccp(1, 0.5))
		-- icon:setPosition(ccp(G_getW(boxSp)/2, -50))
		-- icon:setTouchPriority(-(self.layerNum-1)*20-6)
		-- boxSp:addChild(icon, 1)
	
		-- G_addLb(boxSp, ccp(G_getW(boxSp)/2+10, icon:getPositionY()), "x"..rInfo.num, 18, {anchorCcp=ccp(0,0.5)})	
	end

	-- 舰队数量上限
	local limitNum = boxCfg.cargoLimit
	local numLimitBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2, self.boxY-142),"newUI_numBkg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true, childNum=1})
	G_addSp(numLimitBg, ccp(0, G_getH(numLimitBg)/2), "mechaGame_fleet.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true, scale=0.5})
	G_addLb(numLimitBg, ccp(G_getW(numLimitBg)/2+10, G_getH(numLimitBg)/2), getlocal("mechaGame_lb_limit", {limitNum}), 16, {anchorCcp=ccp(0.5,0.5)})
end

-- 己方
function mechaGameResInfoSD:refreshRobL(useShipNumTemp)
	if self.shipSpL then
		self.shipSpL:removeFromParentAndCleanup(true)
		self.shipSpL = nil
	end

	if (self.boxInfo and next(self.boxInfo[6])) or useShipNumTemp then
		local shipNum = self.boxInfo[6][2]
		if useShipNumTemp then
			shipNum = useShipNumTemp
		end

		local selfInfo = {}
		if self.isSelf == false then -- 不是自己的领地
			selfInfo = self.domainInfo.uinfo
		else
			local pic2 = playerVoApi:getPicOther() -- 自己的头像框、挂件信息
			selfInfo = {playerVoApi:getUid(), playerVoApi:getPlayerName(), playerVoApi:getPic(), pic2[1] or "", pic2[2] or ""}
		end

		-- 上阵船数量
		local shipSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2-105, self.boxY-10), "mechaGame_fleet0.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
		local numBg = G_addSp(shipSp, ccp(G_getW(shipSp)-20, 10), "mechaGame_fleetNumBg.png", {anchorCcp=ccp(1, 0), childNum=1, noTouch=true})
		G_addLb(numBg, getCenterPoint(numBg), getlocal("fireLand_bloodNum", {shipNum}), 16, {anchorCcp=ccp(0.5,0.5)})

		-- 头像
		-- local picX, picY = -25, G_getH(shipSp)/2
		-- local params = {posX=picX, posY=picY, headWidth=40, parent=shipSp, pic=selfInfo[3], border=selfInfo[4], add=selfInfo[5]}
		-- G_addPhotoCommon(params, true)

		-- 名字
		G_addLb(shipSp, ccp(G_getW(shipSp)/2, G_getH(shipSp)/2-60), selfInfo[2], 16, {anchorCcp=ccp(0.5,0.5)})
		self.shipSpL = shipSp
		if shipNum <= 0 then
			self.shipSpL:setVisible(false)
		end
	end
end

-- 敌方
function mechaGameResInfoSD:refreshRobR(useShipNumTemp)
	if self.shipSpR then
		self.shipSpR:removeFromParentAndCleanup(true)
		self.shipSpR = nil
	end

	if self.boxInfo and next(self.boxInfo[7]) or useShipNumTemp then
		local shipNum = self.boxInfo[7][2]
		if useShipNumTemp then
			shipNum = useShipNumTemp
		end

		local enemyInfo = {}
		if self.isSelf == false then -- 不是自己的领地
			if next(self.boxInfo[7]) then
				enemyInfo = self.boxInfo[7][3]
			else
				local pic2 = playerVoApi:getPicOther() -- 自己的头像框、挂件信息
				enemyInfo = {playerVoApi:getUid(), playerVoApi:getPlayerName(), playerVoApi:getPic(), pic2[1] or "", pic2[2] or ""}
			end
		else
			enemyInfo = self.boxInfo[7][3]
		end

		-- 上阵船数量
		local shipSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2+105, self.boxY-10), "mechaGame_fleet1.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
		local numBg = G_addSp(shipSp, ccp(G_getW(shipSp)-10, 10), "mechaGame_fleetNumBg.png", {anchorCcp=ccp(1, 0), childNum=1, noTouch=true})
		self.numLbR = G_addLb(numBg, getCenterPoint(numBg), getlocal("fireLand_bloodNum", {shipNum}), 16, {anchorCcp=ccp(0.5,0.5)})

		-- 头像
		-- local picX, picY = 125, G_getH(shipSp)/2
		-- local params = {posX=picX, posY=picY, headWidth=40, parent=shipSp, pic=enemyInfo[3], border=enemyInfo[4], add=enemyInfo[5]}
		-- G_addPhotoCommon(params, true)

		-- 名字
		local enemyNameLb = G_addLb(shipSp, ccp(G_getW(shipSp)/2, G_getH(shipSp)/2-60), enemyInfo[2], 16, {anchorCcp=ccp(0.5,0.5)})
		self.shipSpR = shipSp

		if shipNum <= 0 then
			self.shipSpR:setVisible(false)
		end

		-- 挑战按钮
		local btnY = enemyNameLb:getPositionY()-G_getH(enemyNameLb)/2-8
		if self.isSelf == true then
			if self.boxInfo[9] == 0 or self.boxInfo[9] == -1 then
				local function challengeFunc()
					if G_checkClickEnable()==false then
						do
							return
						end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
					PlayEffect(audioCfg.mouseClick)
	
					local function fightCallBack(sData)
						self:close()
	
						local battleData={}
						battleData.data={}
						battleData.data.report=sData.data.report
						battleData.battleType=G_FIGHT_TYPE_MECHAGAME
						-- battleData.battleType = G_warDirector_battleType
						battleScene:initData(battleData)
					end
	
					mechaGameVoApi:fight(self.resIndex, fightCallBack)
				end
				local btnScale= 0.8
				local fightBtn = G_addBtn(shipSp, self.layerNum, ccp(G_getW(shipSp)/2, btnY), getlocal("alliance_challenge_fight"), "mechaGame_btnRed.png", "mechaGame_btnRed.png", challengeFunc, {anchorCcp=ccp(0.5, 1), touchNum=4, ftag=111, scale=btnScale})
	
				local btnLb = tolua.cast(fightBtn:getChildByTag(111),"CCLabelTTF")
				btnLb:setScale(1/btnScale)
			else
				G_addLb(shipSp, ccp(G_getW(shipSp)/2, btnY), getlocal("mechaGame_lb_challenge1"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 1)})
			end

		end
	end
end

function mechaGameResInfoSD:updateUI()
	if G_checkCanRrefreshAfterRequest(self) == true then
		local domainInfo = mechaGameVoApi:getDomainData(self.isSelf)
		self.domainInfo = domainInfo
		self.boxInfo = domainInfo.boxList[self.resIndex]

		if (self.boxInfo and next(self.boxInfo) == nil) then
			if self.closeCallFunc then
				self.closeCallFunc(self.isSelf)
			end
			
			self:close()
			do return end
		end

		if self.isSelf == true then
			self:refreshRobL(self.curUseShipNum)
			self:refreshRobR()
		else
			self:refreshRobL()
			self:refreshRobR(self.curUseShipNum)
		end
		self:refreshArrowShow()
		self:refreshTimeInfo()
	end
end

function mechaGameResInfoSD:tick()

	if (self.boxInfo and next(self.boxInfo) == nil) then
		if self.closeCallFunc then
			self.closeCallFunc(self.isSelf)
		end
		
		self:close()
		do return end
	end
	
	-- yPer 当前应该停留的位置
	local yPer = mechaGameVoApi:getBoxPosInfoNew(self.boxInfo[4], self.boxInfo[5], self.boxInfo[6], self.boxInfo[7], self.isSelf)
	if self.mySpeed ~= self.enemySpeed and yPer > 0 and yPer < 1 then
		local leftTime
		local absSpeed = math.abs(self.mySpeed - self.enemySpeed)

		local dirFlag
		if absSpeed > 0 then
			if self.isSelf == true then
				if self.mySpeed > self.enemySpeed then
					dirFlag = 0
				else
					dirFlag = 1
				end
			else
				if self.mySpeed < self.enemySpeed then
					dirFlag = 0
				else
					dirFlag = 1
				end
			end
		end
		
		if dirFlag == 0 then
			leftTime = math.ceil(yPer/absSpeed)
		elseif dirFlag == 1 then
			leftTime = math.ceil((1-yPer)/absSpeed)
		end

		if self.timeLb and leftTime and leftTime > 0 then
			self.timeLb:setString(GetTimeStrForFleetSlot(leftTime))
		elseif leftTime and leftTime <= 0 then
			if self.closeCallFunc then
				self.closeCallFunc(self.isSelf)
			end
			self:close()
		end
	end
end