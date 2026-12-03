-- 活动 火炮行军 第2页 
acHpxjDialogTab2={}

function acHpxjDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.initTime = nil

	G_ap("public/acXwlk/acXwlkImage")
	return nc
end

function acHpxjDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acHpxjDialogTab2:initContent()
	
	G_addSp_noPlist(self.bgLayer, "public/acHpxj/acHpxj_bkg_2.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

	local paramTb = {}
    local infoItem = G_addInfoBtn(self.bgLayer, self.layerNum, ccp(0,0), 4, "ac_hpxj_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5, labelCanScroll=true})
    infoItem:setPosition(G_SW-20, G_SH-190)

    local st1, et1 = acHpxjVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_getPy(infoItem)+2), getlocal("activity_timeLabel"), G_getLS(22,18), 450, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb),G_getPy(infoItem)-2), activityVoApi:getActivityTimeStr(st1, et1), G_getLS(22,18), G_getW(activeTimeLb), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top", isBold=true})

	-- local descBgSp = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-260), "acHpxj_descBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    -- G_addWrapLb(descBgSp, ccp(G_getW(descBgSp)/2,G_getH(descBgSp)-45), getlocal("ac_hpxj_desc"), G_getLS(20,16), G_getW(activeTimeLb), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

	self.dataList = acHpxjVoApi:getTaskList()
	self.tvNum = #self.dataList
	self.cellHeight = 160
	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, G_SH-400-60), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 60))
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv, 1)

	self.initTime = base.serverTime

	self.leftTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,30), "", G_getLS(20,16), 500, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true, fColor=G_weakWarningColor})
end

function acHpxjDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
		local cellData = self.dataList[cellIdx]

        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end

        local bgSp = G_addSp(cell,ccp(G_SW/2,self.cellHeight/2),"acXwlk_taskCellBg.png",{anchorCcp=ccp(0.5,0.5), noTouch=true})

		local taskSchedule = acHpxjVoApi:getTaskCurValue(cellData.i)
		local taskName = G_getTaskName(cellData.k, {FormatNumber(taskSchedule),FormatNumber(cellData.v1),cellData.v2})
		G_addWrapLb(bgSp, ccp(20,G_getH(bgSp)-21), taskName, G_getLS(20,16), 500, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", isBold=true})

		local rwdTb = FormatItem(cellData.r, nil, true)
		local iconWidth = 100
		local posXTb = G_getIconSequencePosx(1, iconWidth+10, 20, #rwdTb)
		for k, v in pairs(rwdTb) do
			local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
			G_addItem(bgSp, self.layerNum, ccp(posXTb[k],60), iconWidth, v, {showFdj=showFangDaJing, touchNum=touchPriority, anchorCcp=ccp(0,0.5), isShowNum=true, callFun=checkTvScroll})
		end

		local taskStatus = acHpxjVoApi:getTaskStatus(cellData.i)
		local function clickHandler()
			if checkTvScroll() then
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				local status = acHpxjVoApi:getTaskStatus(cellData.i)
				if status == 2 then
					local function rCallBack()
						self:refreshTv()
						if self.parent and self.parent.refreshTab1Btn then
							self.parent:refreshTab1Btn()
						end
					end
					acHpxjVoApi:requestTaskRwd(rCallBack)
				elseif status == 1 then
					if string.sub(cellData.k, 1, 2) == "dl" then
						G_closeAllCommonDialog()
					else
						G_goToDialog(cellData.k, 3, true)
					end
				end
			end
		end
		local btnStr = getlocal("activity_heartOfIron_goto")
		local btnPic = "newUI_btn5.png"
		local btnClick = true
		if taskStatus == 2 then -- 可领取
			btnStr = getlocal("daily_scene_get")
			btnPic = "newUI_btn6.png"
		elseif taskStatus == 0 then -- 已领完
			btnClick = false
			btnStr = getlocal("activity_hadReward")
		end
		local btnItem = G_addBtn(bgSp, self.layerNum, ccp(G_getW(bgSp)-20,60), btnStr, btnPic, btnPic, clickHandler, {touchNum=3,anchorCcp=ccp(1,0.5),childNum=1})
		btnItem:setEnabled(btnClick)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acHpxjDialogTab2:refreshTv()
	self.dataList = acHpxjVoApi:getTaskList()
	self.tvNum = #self.dataList
	self.tv:reloadData()
	self.initTime = base.serverTime
end

function acHpxjDialogTab2:tick()
	if self.initTime == nil then
		do return end
	end
	if self.pauseTick == true then
		do return end
	end
	if G_isNull(self.leftTimeLb) == false then
		local leftTime = G_getWeeTs(self.initTime) + 86400 - base.serverTime
		if leftTime > 0 then
			self.leftTimeLb:setString(getlocal("ac_hpxj_resetTime",{GetTimeStrForFleetSlot(leftTime)}))
		else
			self.pauseTick = true
			acHpxjVoApi:resetTaskData()
			G_showLoginLoading()
			self:refreshTv()
			G_cancleLoginLoading()
			self.pauseTick = nil
		end
	end
end

function acHpxjDialogTab2:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acHpxj/acHpxj_bkg_2.jpg")
	G_rp("public/acXwlk/acXwlkImage")
end