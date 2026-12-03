-- 领地玩法 关卡列表弹板
mechaGameChallengeListSD=newSmallDialog:new()

function mechaGameChallengeListSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function mechaGameChallengeListSD:disposeOther()
	if self.dataTb.closeFun then
		self.dataTb.closeFun()
	end
end

function mechaGameChallengeListSD:initContent()
	self.challengeCfg = mechaGameVoApi:getConfig("challenge")
	
	-- tv
	local tvY = 20
	local tvH = self.dialogHeight - 50 - tvY
	self.cellHeight = 150

	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd1= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
	self.tv:setPosition(ccp(0, tvY))
	self.tv:setMaxDisToBottomOrTop(80)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
	self.bgLayer:addChild(self.tv,2)

	-- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=8})
    local touchBlockBot=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=8})
end

function mechaGameChallengeListSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.challengeCfg)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgH = self.cellHeight - 5
		local cellIdx = idx+1
		local cellData = self.challengeCfg[cellIdx]
  
        -- 背景
        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, bgH), {anchorCcp=ccp(0.5, 1), chilNum=1} )

		-- 标题
		local titleBg = G_addSp(cellBg,ccp(0,G_getH(cellBg)-7),"newUI_taskTitleBg.png",{anchorCcp=ccp(0,1)})
		local titleLb = G_addLb(titleBg, ccp(25, G_getH(titleBg)/2), getlocal("mechaGame_lb_challengeTitle", {cellIdx}), G_getLS(20, 18), {anchorCcp=ccp(0,0.5), childNum=1})

		-- 奖励
		local rd = FormatItem(cellData.r, nil, true)
		local itemW1 = 60
        local midW1 = 10
        local iconX = 10
		local iconY = 25+itemW1/2

		-- buff
		local function formatBuffData(bCfg)
			local tb = {}
			for k, v in pairs(bCfg) do
				local hxBuff = hxbuffCfg.paraList[v]
				local bKey = hxBuff.buffid
				local addRate = hxBuff.rate

				tb[k] = {bid=bKey, icon="mechaGame_buffIcon_"..bKey..".png", rate=addRate}
				-- if tb[bKey] then
				-- 	tb[bKey].rate = tb[bKey].rate + addRate
				-- else
				-- 	tb[bKey] = {bid=bKey, icon="mechaGame_buffIcon_"..bKey..".png", rate=addRate}
				-- end
			end

			return tb
			-- local retTb = {}
			-- local sortTb = {"b95", "b96", "b97"}
			-- for kk, vv in pairs(sortTb) do
			-- 	if tb[vv] then
			-- 		table.insert(retTb, tb[vv])
			-- 	end
			-- end

			-- return retTb
		end

		local bCfg = cellData.buffid
		local bFormat = formatBuffData(bCfg)

		for k, v in pairs(bFormat) do
			local pData = {mechaGame={}}
			pData.mechaGame[v.bid] = v.rate

			local rFormat=FormatItem(pData)[1]
			table.insert(rd, rFormat)
		end

		-- 船
		local addShipNum = cellData.addCargo
		local shipR = {mechaGame={}}
		shipR.mechaGame["ship"]=addShipNum
		local shipFormat = FormatItem(shipR)[1]
		table.insert(rd, shipFormat)

		local function addRewardIcon(parent)
			for k,v in pairs(rd) do
				local numberStr = "x"..FormatNumber(v.num)
				local subType = string.sub(v.key,1,1)
				if subType == "b" then
					numberStr = getlocal("armorMatrix_suit_add_attr", {v.num*100})
				end
	
				local icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum)
				icon:setTouchPriority(-(self.layerNum-1)*20-3)
				icon:setAnchorPoint(ccp(0, 0.5))
				icon:setPosition(ccp(iconX,iconY))
				parent:addChild(icon, 1)

				local numLb=GetTTFLabel(numberStr,16)
				numLb:setAnchorPoint(ccp(1,0))
				numLb:setPosition(icon:getPositionX()+itemW1-2, iconY-itemW1/2+2)
				parent:addChild(numLb, 2)
		
				if v.type == "p" then
					G_showPropDetail2(v.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
				end
	
				iconX = iconX+(itemW1+midW1)
			end
	
		end
		
		local rNum = SizeOfTable(rd)
		if rNum > 5 then -- 滑动列表
			local function eventHandler(handler, fn, index, cel)
				if fn == "numberOfCellsInTableView" then
					return 1
				elseif fn == "tableCellSizeForIndex" then
					local tmpSize
					tmpSize = CCSizeMake(iconX * 2 + (rNum)*(itemW1+midW1), G_getH(cellBg))
					return tmpSize
				elseif fn == "tableCellAtIndex" then
					local cell = CCTableViewCell:new()
					cell:autorelease()

					addRewardIcon(cell)

					return cell
				elseif fn == "ccTouchBegan" then
					return true
				elseif fn == "ccTouchMoved" then
				elseif fn == "ccTouchEnded" then
				end
			end
			local function callback(...)
				return eventHandler(...)
			end
			local hd = LuaEventHandler:createHandler(callback)
			rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(370, G_getH(cellBg)), nil)
			rewardTv:setPosition(ccp(0, 0))
			rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
			cellBg:addChild(rewardTv, 2)
			rewardTv:setMaxDisToBottomOrTop(50)
		else
			addRewardIcon(cellBg)
		end

		-- 通关状态
		local lbX = 455
		local lbY = iconY
		local curPassNum = mechaGameVoApi:getChallengStage() or 0
		local passFlag = 0 -- 0 未解锁 1 已通关 2 可攻打
		if cellIdx == curPassNum + 1 then
			passFlag = 2
		elseif cellIdx <= curPassNum then
			passFlag = 1
		elseif cellIdx > curPassNum + 1 then
			passFlag = 0
		end

		if passFlag == 0 then
			G_addWrapLb(cellBg, ccp(lbX, lbY), getlocal("mechaGame_lb_challenge"..passFlag), G_getLS(20,18), 125, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
		elseif passFlag == 1 then
			G_addWrapLb(cellBg, ccp(lbX, lbY), getlocal("mechaGame_lb_challenge"..passFlag), G_getLS(20,18), 125, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = G_ColorGreenNew})
		else
			local function fightFunc()
				if G_checkClickEnable()==false then
					do
						return
					end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)

				-- 进攻
				local function reqCallBack(sData)
					-- if self.dataTb.refreshFun then
					-- 	self.dataTb.refreshFun()
					-- end
					-- self:close()
					if G_checkCanRrefreshAfterRequest(self) == true then
						local battleData={}
						battleData.data={}
						battleData.data.report=sData.data.report
						battleData.battleType=G_FIGHT_TYPE_MECHAGAME
						if sData.data.report.r == 1 then
							battleData.data.report.r = cellData.r

							FormatItem2(cellData.r, true, false)
						end
						-- battleData.battleType = G_warDirector_battleType
						battleScene:initData(battleData)

						-- if self.tv then
						-- 	local recordPoint=self.tv:getRecordPoint()
						-- 	self.tv:reloadData()
						-- 	self.tv:recoverToRecordPoint(recordPoint)
						-- end
						self:close()
					end
				end
				mechaGameVoApi:challenge(reqCallBack)
			end
			local btnFight = G_addBtn(cellBg, self.layerNum, ccp(lbX, lbY), getlocal("sham_fightTitle"), "mechaGame_btnRed.png", "mechaGame_btnRed.png", fightFunc, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4})		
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