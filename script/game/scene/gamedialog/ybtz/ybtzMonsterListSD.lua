-- 佣兵挑战 军团成员小怪进攻信息列表
ybtzMonsterListSD=newSmallDialog:new()

function ybtzMonsterListSD:new(mList)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.mList = self:sortList(mList)

	G_ap("public/ybtz/ybtzImages")
	return nc
end

function ybtzMonsterListSD:disposeOther()
	G_rp("public/ybtz/ybtzImages")
    if self.refreshList then
        eventDispatcher:removeEventListener("ybtz.refresh.monsterList",self.refreshList)
        self.refreshList = nil
    end
end

-- 自己的数据置顶
function ybtzMonsterListSD:sortList(tempList)
	local list = {}
	for k, v in pairs(tempList) do
		local uid = v[1]
		local sortIdx = k
		if G_checkIsSameString(playerVoApi:getUid(), uid) then
			sortIdx = -1
		end
		v[14] = sortIdx

		table.insert(list, v)
	end

	local function sortFunc(a,b)
		if a and b and a[14] and b[14] then
			return a[14] < b[14]
		end
	end

	table.sort(list, sortFunc)
	return list
end

function ybtzMonsterListSD:initContent()

	-- 帮助信息同步
    local function refreshFunc(event,data)
        if G_checkCanRrefreshAfterRequest(self) == true then

			if data then -- 和初始数据的格式保持一致
				local selfUid = playerVoApi:getUid()
				local finder = data.finderUid


				if G_checkIsSameString(selfUid, finder) then -- 自己是召唤者
				-- elseif G_checkIsSameString(selfUid, helper) then -- 自己是协助者
				else
					for k, v in pairs(self.mList) do
						if v[1] == finder then
							for kk, vv in pairs(data.info) do
								if vv then
									v[kk] = vv
								end
							end
							do break end
						end
					end

					local recordPoint = self.tv:getRecordPoint()
					self.tv:reloadData()
					self.tv:recoverToRecordPoint(recordPoint)
				end
			end
        end
    end
    self.refreshList = refreshFunc
    eventDispatcher:addEventListener("ybtz.refresh.monsterList",self.refreshList)

	-- 军团人数
	local numBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-65), "ybtz_memberNumBg.png", CCRect(25, 14, 2, 2), CCSizeMake(self.dialogWidth-15, 30), {anchorCcp=ccp(0.5, 0.5), childNum=0})
	local memebersNumLb = G_addWrapLb(numBg, getCenterPoint(numBg), getlocal("ybtz_lb_membersNum", {#self.mList}), G_getLS(20,16), G_getW(numBg)-20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
	-- 帮助奖励
	local btnY = 65
	local function showHelpR()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

		ybtzVoApi:showHelpRewardSD(self.layerNum+1)
	end
	G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("ybtz_lb_helpReward"), "newUI_btn4.png", "newUI_btn4.png", showHelpR, {anchorCcp=ccp(0.5, 0.5), touchNum=7, childNum=4, tag=1})
	-- tv
	self.cellHeight = 105
	local tvY = btnY + 60
	local tvH = self.dialogHeight - 85 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function ybtzMonsterListSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.mList
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1

		local cellInfo = self.mList[cellIdx]
		local mUid = cellInfo[1]
		local selfUid = playerVoApi:getUid()
		local isSelf = G_checkIsSameString(selfUid, mUid)

		local backSprite = G_addSp(cell, ccp(self.dialogWidth/2, self.cellHeight), "ybtz_infoBg"..(isSelf == true and 1 or 2)..".png", {anchorCcp=ccp(0.5,1), childNum=0})
		local bgH = G_getH(backSprite)
		local bgW = G_getW(backSprite)
        -- 头像
        local params = {}
        params.posX = 45
        params.posY = bgH/2
        params.headWidth = 75
        params.parent = backSprite

        params.pic = cellInfo[3] or 1
        params.border = cellInfo[5] or ""
        params.add = cellInfo[4] or ""

        G_addPhotoCommon(params, true, 2)

        -- 玩家名字
		local nameLbX = 95
        local nameLb = G_addWrapLb(backSprite, ccp(nameLbX, bgH-15), cellInfo[2], G_getLS(20, 18), 260, {anchorCcp=ccp(0, 1), lbType="left", childNum=2})
    
		-- 击杀信息
		local det = cellInfo[8]
		local mGrade = cellInfo[6] or 0
		local mLv = math.max(cellInfo[7], 1)
		local showLv = math.max(0, mLv-1)
		if (det > base.serverTime) then -- 没有小怪
			showLv = mLv
		end
		if showLv <= 0 then
			G_addWrapLb(backSprite, ccp(nameLbX, nameLb:getPositionY()-G_getH(nameLb)-15), getlocal("ybtz_lb_noMonster"), G_getLS(20, 18), 400, {anchorCcp=ccp(0, 1), lbType="left", childNum=2, fColor=G_ColorRed})
		else
			local gName = ybtzVoApi:getMGradeName(mGrade)
			local q = ybtzVoApi:getGradeQualityIdx(mGrade)
			local gradeBg = G_addSp(backSprite, ccp(nameLbX, nameLb:getPositionY()-G_getH(nameLb)-27), "ybtz_gradeBg"..q..".png", {anchorCcp=ccp(0, 0.5), childNum=1})
			local gradeNameLb = G_addLb(gradeBg, ccp(10, G_getH(gradeBg)/2), gName, G_getLS(20, 16), {anchorCcp = ccp(0, 0.5),childNum=2})
			local lvLb = G_addLb(gradeBg, ccp(gradeNameLb:getPositionX()+G_getW(gradeNameLb)+10, gradeNameLb:getPositionY()), G_LV()..showLv, G_getLS(20, 16), {anchorCcp = ccp(0, 0.5),childNum=2})
		end
		if (det <= base.serverTime) then -- 没有小怪

		else
			local mGrade = math.max(cellInfo[6], 1)

			local mPosX = cellInfo[10]
			local mPosY = cellInfo[11]

			-- 按钮 || 提示
			local function jumpToWorld()
				if G_checkClickEnable()==false then
					do
						return
					end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				
				-- 领奖期
				if ybtzVoApi:isRewardTime(true) == true then
					do return end
				end
	
				if mainUI:changeToWorld()==true and mPosX and mPosY then
					worldScene:focus(mPosX, mPosY)
				end
				self:close()
				G_closeAllCommonDialog()
			end
			local helpFlag = cellInfo[9]
			if helpFlag == 0 or isSelf then -- 没有被协助
				if isSelf then -- 自己的怪
					G_addBtn(backSprite, self.layerNum, ccp(bgW-28, bgH/2), "", "ybtz_btnGo.png", "ybtz_btnGo.png", jumpToWorld, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=4})
				else -- 别人的（没请求协助的）
				end
			else
				if G_checkIsSameString(selfUid, helpFlag) then -- 自己帮助的
					G_addBtn(backSprite, self.layerNum, ccp(bgW-28, bgH/2), "", "ybtz_btnGo.png", "ybtz_btnGo.png", jumpToWorld, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=4})
				elseif helpFlag == 1 and isSelf == false then -- 可以帮助的
					-- 帮别人
					local function helpFunc()
						if G_checkClickEnable()==false then
							do
								return
							end
						else
							base.setWaitTime=G_getCurDeviceMillTime()
						end
						PlayEffect(audioCfg.mouseClick)
						
						-- 领奖期
						if ybtzVoApi:isRewardTime(true) == true then
							do return end
						end
	
						-- 判断自己能不能打
						local isUnlock, maxLv = ybtzVoApi:checkMGradeUnlock(mGrade)
						if isUnlock == false or (isUnlock == true and maxLv < mLv) then
							G_showTipsDialog(getlocal("ybtz_tips_canNotHelp"))
							do return end
						end

						local function refreshTv(list)
							self.mList = list
							
							local recordPoint = self.tv:getRecordPoint()
							self.tv:reloadData()
							self.tv:recoverToRecordPoint(recordPoint)
						end

						local function realHelp()
							ybtzVoApi:helpOther(mUid, refreshTv, cellInfo)
						end

						smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), realHelp, getlocal("dialog_title_prompt"), getlocal("yblz_tips_confirmHelp"), nil, self.layerNum + 1)
					end
					G_addBtn(backSprite, self.layerNum, ccp(bgW-50, bgH/2), "", "ybtz_btnHelp.png", "ybtz_btnHelp.png", helpFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=4, scale=0.7, childNum=4})
				else -- 别人帮助的
					local otherName = self:getMemberName(helpFlag)
					if otherName then
						G_addWrapLb(backSprite, ccp(bgW-15, bgH/2), getlocal("ybtz_lb_helper").." "..otherName, G_getLS(20,16), 150, {anchorCcp=ccp(1, 0.5), lbType="right", fColor=ccc3(227, 139, 105)})
					end
				end
			end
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

-- 获取某个uid的团员对应的名字
function ybtzMonsterListSD:getMemberName(uid)
	local nameStr
	for k, v in pairs(self.mList) do
		if G_checkIsSameString(v[1], uid) then
			nameStr = v[2]
			do break end
		end
	end
	return nameStr
end
