-- 领地玩法 采集日志弹板
mechaGameCollectLogSD=newSmallDialog:new()

function mechaGameCollectLogSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function mechaGameCollectLogSD:disposeOther() 
end

function mechaGameCollectLogSD:initContent()
	-- 一行描述
	local topDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-57), getlocal("allianceWar2_limitNumLog", {20}), G_getLS(20,18), self.dialogWidth - 20, {anchorCcp=ccp(0.5, 1), lbType="center", fColor = G_subTitleColor})
	self.logData = mechaGameVoApi:getCollectLog()
	
	-- 关闭按钮
	local function closeFunc()
		if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:close()
	end
	local btnClose = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 45), getlocal("fight_close"), "newUI_btn5.png", "newUI_btn5.png", closeFunc, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4})
	-- tv
	local tvY = 90
	local tvH = topDescLb:getPositionY() - G_getH(topDescLb) - 7 - tvY
	self.cellHeight = 150

	-- self.logData = {
	-- 	{1800869967, 1, "b21", 261031693, "小黄人", 1, "", ""},
	-- 	{1800869967, 2, "b21", 261031693, {1, 2, 3}, 1, "", ""}
	-- }

	if #self.logData <= 0 then
		G_addLb(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH/2), getlocal("serverWarLocal_noData"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
	else
		local function callBack(...)
			return self:eventHandler(...)
		end
		local hd1= LuaEventHandler:createHandler(callBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
		self.tv:setPosition(ccp(0, tvY))
		self.tv:setMaxDisToBottomOrTop(80)
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
		self.bgLayer:addChild(self.tv,2)
	end
end

function mechaGameCollectLogSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.logData)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgH = self.cellHeight - 5
		local cellIdx = idx+1
		local cellData = self.logData[cellIdx]
  
        -- 背景
        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, bgH), {anchorCcp=ccp(0.5, 1), chilNum=1} )

		-- 玩家头像
		local photoX = 65
		local photoY = G_getH(cellBg)-60
		local photoW = 80
		local params = {posX=photoX, posY=photoY, headWidth=photoW, parent=cellBg, pic=cellData[6], border=cellData[7], add=cellData[8]}
		G_addPhotoCommon(params, true)

		-- 时间
		local timeStr = G_getDataTimeStr(cellData[1])
		local timeLb = G_addWrapLb(cellBg, ccp(photoX, photoY-photoW/2 - 25), timeStr, G_getLS(20,18),photoX*2-10 , {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = ccc3(89, 192, 110)})

		-- 领地标题
		local nameStr = ""
		if type(cellData[5]) == "table" then
			nameStr = G_getRobotName(cellData[5][1], cellData[5][2], cellData[5][3])
		elseif type(cellData[5]) == "string" then
			nameStr = cellData[5]
		end

		local titleStr = getlocal("mechaGame_lb_domainTitle", {nameStr})
		if cellData[2] == 2 then
			titleStr = getlocal("mechaGame_lb_domainTitle1")
		end
		local titleLb = G_addWrapLb(cellBg, ccp(photoX + photoW/2 + 10, photoY+photoW/2), titleStr, G_getLS(20,18), 300, {anchorCcp=ccp(0, 1), lbType="left"})

		-- 描述
		local boxNameStr = mechaGameVoApi:getBoxName(cellData[3])
		local descLb = G_addWrapLb(cellBg, ccp(titleLb:getPositionX(), titleLb:getPositionY()-G_getH(titleLb)-15), getlocal("mechaGame_lb_collectDesc"..cellData[2], {nameStr, boxNameStr}), G_getLS(18,16), 300, {anchorCcp=ccp(0, 1), lbType="left", fColor=ccc3(243, 209, 92)})

		-- 被抢资源后前往别人领地的入口
		if cellData[2] == 2 then
			local function goFunc()
				if G_checkClickEnable()==false then
					do
						return
					end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)

				-- 获取别人的领地信息
				local function reqCallBack()
					mechaGameVoApi:setCurUid(cellData[4])

					if self.dataTb.refreshFun then
						self.dataTb.refreshFun()
					end
					self:close()
				end
				mechaGameVoApi:getResDetail(cellData[4], reqCallBack)
			end
			local btnGo = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-55, G_getH(cellBg)/2), nil, "mechaGame_btnHome.png", "mechaGame_btnHome.png", goFunc, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4})		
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