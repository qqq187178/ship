-- 活动星外来客 第3页
acXwlkDialogTab3={}

function acXwlkDialogTab3:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acXwlkDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acXwlkDialogTab3:initContent()
	
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/acXwlk/acXwlk_banner_task.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

	local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-170), 1, "acXwlk_tab3_info", {touchNum=6, anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

	local tvY = 15
	local tvH = G_getPy(bgSp) - G_getH(bgSp) - 20
	self.cellHeight = 163
	self.taskList = self:getSortTaskList()
	self.tvNum = #self.taskList

	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd1= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, tvH),nil)
	self.tv:setPosition(ccp(0, tvY))
	self.tv:setMaxDisToBottomOrTop(50)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(self.tv,2)

	-- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, touchNum=5})
	touchBlockTop:setVisible(false)
end

function acXwlkDialogTab3:getSortTaskList()
	local list = G_clone(acXwlkVoApi:getCfg("taskList"))
	local function sortFunc(a, b)
        if a and b and a.index and b.index then
			local as = acXwlkVoApi:getTaskStatus(a.index)
			local bs = acXwlkVoApi:getTaskStatus(b.index)
			as = (as + 1) % 3
			bs = (bs + 1) % 3
			if as == bs then
				return a.index < b.index
			else
				return as > bs
			end
        end
        return false
    end
    table.sort(list, sortFunc)
	return list
end

function acXwlkDialogTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgH = self.cellHeight - 5
		local cellIdx = idx + 1
		local cellData = self.taskList[cellIdx]
  
        -- 背景 
        local cellBg = G_addSp(cell,ccp(G_SW/2,self.cellHeight/2),"acXwlk_taskCellBg.png",{anchorCcp=ccp(0.5,0.5), noTouch=true})

		local taskSchedule = acXwlkVoApi:getTaskSchedule(cellData.index)
		local taskNeed = cellData.value

		local taskStatus, leftTimes = acXwlkVoApi:getTaskStatus(cellData.index)
		-- 任务描述
		local param3 = cellData.value2 ~= nil and getlocal("acXwlk_task_aicDesc"..cellData.value2) or ""
		if taskStatus == 2 then
			taskSchedule = taskNeed
		end
		local taskName = G_getTaskName(cellData.type, {FormatNumber(taskSchedule),FormatNumber(taskNeed),param3})
		local titleLb = G_addLb(cellBg, ccp(20, G_getH(cellBg)-21), taskName, G_getLS(20, 16), {anchorCcp=ccp(0,0.5), childNum=1})

		if cellData.limit > 1 and leftTimes then
			local taskNumLb = G_addLb(cellBg, ccp(G_getW(cellBg)-15, G_getPy(titleLb)), getlocal("ac_jsct_task_pro",{leftTimes,cellData.limit}), G_getLS(20, 16), {fColor=ccc3(168,168,168),anchorCcp=ccp(1,0.5), childNum=1})
		end

		-- 奖励
		local rd = FormatItem(cellData.r, nil, true)
		local itemW1 = 90
		local posXTb = G_getIconSequencePosx(1,100,20,#rd)
		for k,v in pairs(rd) do
			local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
			G_addItem(cellBg, self.layerNum, ccp(posXTb[k],60), itemW1, v, {showFdj=showFangDaJing, touchNum=touchPriority, anchorCcp=ccp(0,0.5),touchNum=2,isShowNum=true})
		end
		
		local function clickHandler()
			if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				if taskStatus == 1 then
					local function requestCallBack(fn,data)
						local ret,sData=base:checkServerData(data)
						if ret==true then 
							if sData.data and sData.data.xwlk then
								acXwlkVoApi:updateData(sData.data.xwlk)
								if sData.data.xwlk.reward then
									FormatItem2(sData.data.xwlk.reward,true,true)
								end
							end
							self:refreshTv()
							G_dadian2("acXwlk_task_index_"..cellData.index, math.floor(taskSchedule/taskNeed))
						end
					end
					socketHelper:acXwlk_TaskReward(requestCallBack,cellData.index)
				elseif taskStatus == 0 then
					local taskType = cellData.type
					if taskType == "aic" and (cellData.value2 == 5 or cellData.value2 == 6) then
						taskType = "pdn"
					end
					G_goToDialog(taskType, 3, true)
				end
			end
		end
		local btnStr = getlocal("activity_heartOfIron_goto")
		local btnPic = "newUI_btn5.png"
		local btnClick = true
		if taskStatus == 1 then
			btnStr = getlocal("daily_scene_get")
			btnPic = "newUI_btn6.png"
		elseif taskStatus == 2 then
			btnClick = false
			btnStr = getlocal("activity_hadReward")
		end
		local btnItem = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-20,60), btnStr, btnPic, btnPic, clickHandler, {touchNum=3,anchorCcp=ccp(1,0.5),childNum=1})
		btnItem:setEnabled(btnClick)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function acXwlkDialogTab3:refreshTv()
	if self.parent and  self.parent:checkCanRefresh() == true then
		G_showLoginLoading()
		self.taskList = self:getSortTaskList()
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
		G_cancleLoginLoading()
    end
end

function acXwlkDialogTab3:dispose()
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

	G_rj("public/acXwlk/acXwlk_banner_task.jpg")
end
