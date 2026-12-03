acMidAutumnTask={}

function acMidAutumnTask:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.bgLayer=nil
	nc.parent=nil
	nc.infoHeight=150
	nc.fixedTaskList=nil
	nc.changedTaskList=nil
    nc.isTodayFlag=true
    nc.isEnd=false
    nc.cellHeight=nil

	G_ap("public/acXwlk/acXwlkImage")
	return nc
end

function acMidAutumnTask:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self.version=acMidAutumnVoApi:getVersion()
	self.fixedTaskList=acMidAutumnVoApi:getFixedTaskList()
	self.changedTaskList=acMidAutumnVoApi:getChangedTaskList()
	self.fixedTaskNum=SizeOfTable(self.fixedTaskList)
	self.changedTaskNum=SizeOfTable(self.changedTaskList)
    self.isEnd=acMidAutumnVoApi:acIsStop()

	local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-45, G_SH-180), 4, "midautumn_task_rule",{touchNum=8,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    local timeWordLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-155), getlocal("activity_timeLabel"), G_getLS(22,18), 500, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top", fColor=G_subTitleColor})
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_getPy(timeWordLb)-G_getH(timeWordLb)), acMidAutumnVoApi:getTimeStr(), G_getLS(22,18), 500, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top"})

	self:initTableView()
	-- base:addNeedRefresh(self)

	return self.bgLayer
end

function acMidAutumnTask:initTableView()
    local tvH=G_SH-210-15
	local function eventHandler( ... )
		return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(eventHandler)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,tvH),nil)
    self.tv:setPosition(ccp(0,15))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)
end

function acMidAutumnTask:getCellHeight(idx)
	if self.cellHeight==nil then
		self.cellHeight={}
	end
	if self.cellHeight[idx]==nil then
		local height=0
		if idx==2 then
			height=50
		else
			height=160
		end
		self.cellHeight[idx]=height
	end
	return self.cellHeight[idx]
end

function acMidAutumnTask:eventHandler(handler,fn,idx,cel)
  	if fn=="numberOfCellsInTableView" then
  		 return self.changedTaskNum+self.fixedTaskNum+1
  	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		local height=self:getCellHeight(idx+1)
		tmpSize=CCSizeMake(G_SW,height)
		return  tmpSize
  	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local cellWidth=G_SW
		local cellHeight=self.cellHeight[idx+1]
		local function cellClick()
		end
		local taskType --任务类型
		local reward={} --任务完成奖励
		local level=1 --任务的品阶
		local state,cur,max --当前任务状态
		local backSprite
		local taskId=1
		if idx==0 or idx==2 then
			local task=self.fixedTaskList[(idx == 2 and 1 or 0)+1]
			taskType=task.key --任务类型
			reward=FormatItem(task.reward,false,true) --任务完成奖励
			level=1 --任务的品阶
			taskId=idx+1
			state,cur,max=acMidAutumnVoApi:getFixedTaskState(taskType) --当前任务状态
		elseif idx==1 then
			local orangeMask=G_addSp(cell, ccp(cellWidth/2,cellHeight/2), "acMidAutumn_new_titleBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
			G_addWrapLb(orangeMask, getCenterPoint(orangeMask), getlocal("midautumn_dailytask_title"), G_getLS(24,20), 220,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

		    --刷新任务列表
		    local function refreshHandler()
				if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
					if G_checkClickEnable()==false then
						do return end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
					local function refreshTask()
						local function callback()
							self:refresh()
							local cost=acMidAutumnVoApi:getRefreshCost()
							playerVoApi:setGems(playerVoApi:getGems()-cost)
						end
						acMidAutumnVoApi:midAutumnRequest(1,1,callback)
					end
					--刷新之前先判断当前任务有没有未领取的奖励
					local title=getlocal("dialog_title_prompt")
					local content=getlocal("midautumn_refresh_tip2")
					local flag=acMidAutumnVoApi:hasReward()
					if flag==true then
						content=getlocal("midautumn_refresh_tip")
					end
					local tipDialog=smallDialog:new()
					tipDialog:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0,0,400,350),CCRect(168,86,10,10),refreshTask,title,content,nil,self.layerNum+1)
				end
		    end
			local refreshItem,refreshBtn=G_addBtn(orangeMask, self.layerNum, ccp(cellWidth-100,G_getH(orangeMask)/2), nil, "newUI_replaceFlag.png", "newUI_replaceFlag.png", refreshHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=3, scale=1.8})

			if self.isEnd==true then
				refreshItem:setEnabled(false)
			end

			local costNumLb = G_addLb(orangeMask, ccp(refreshBtn:getPositionX()+25,G_getH(orangeMask)/2), acMidAutumnVoApi:getRefreshCost(), 20, {anchorCcp=ccp(0,0.5), childNum=1})
			G_addSp(orangeMask, ccp(G_getPx(costNumLb)+G_getW(costNumLb), G_getPy(costNumLb)), "IconGold.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
		else
			local task=self.changedTaskList[idx-2]
			taskType=task[1] --任务类型
			taskId=idx-2
			state,cur,max,level=acMidAutumnVoApi:getChangedTaskState(idx-2) --当前任务状态
			if state and cur and max then
				local changedTaskCfg=acMidAutumnVoApi:getChangedTaskCfg()
				for k,v in pairs(changedTaskCfg) do
					if v.key==taskType then
						--遍历获取任务的品级，以及对应品级的奖励
						reward=FormatItem(v.reward[level],false,true)
						do break end
					end
				end
			end
		end

		if idx~=1 then
			local backSprite=G_addSp(cell, ccp(cellWidth/2,cellHeight/2), "acXwlk_taskCellBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

			local starPosXTb = G_getIconSequencePosx(2,45,533,level)
			if level and idx>=3 then
				for i=1,level do
				    local starSp=G_addSp(backSprite, ccp(starPosXTb[i],90), "acMidAutumn_new_star.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
				end
			end

			if taskType and level and reward and state and cur and max and taskId then
				local task={taskType=taskType,taskId=taskId,cur=cur,max=max,level=level,reward=reward,state=state}
				if idx==0 then
					self:cellIdx0(backSprite,task)
				else
					self:cellNotIdx0(backSprite,task)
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

function acMidAutumnTask:cellIdx0(backSprie,task)

	if G_isNull(backSprie) == true then
		do return end
	end

	backSprie:setOpacity(0)

	local cellBgSp = G_addSp(backSprie, getCenterPoint(backSprie), "acMidAutumn_new_cellBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

	local titleLb=G_addWrapLb(cellBgSp, ccp(G_getW(cellBgSp)/2, G_getH(cellBgSp)-19), getlocal("midautumn_gu_title"), G_getLS(24,20), G_getW(cellBgSp)-100, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

	local function checkTvScroll()
		if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			return true
		else
			return false
		end
	end

	local iconWidth = 80
	local posXTb = G_getIconSequencePosx(1,iconWidth+10,15,SizeOfTable(task.reward))
	for k, v in pairs(task.reward) do
		G_addItem(backSprie, self.layerNum, ccp(posXTb[k],iconWidth/2+15), iconWidth, v, {anchorCcp=ccp(0,0.5), touchNum=3, isShowNum=true, childNum=1, callFun=checkTvScroll})
	end

	local cost=task.max
	local taskType=task.taskType
	local state=task.state
	if state==1 or state==2 then
		local function purLibao()
			if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
				    do return end
				else
				    base.setWaitTime=G_getCurDeviceMillTime()
				end

				local function callback(num)
					playerVoApi:setGems(playerVoApi:getGems()-cost*num)
				end

				local function selectHandler(num)
					if playerVoApi:getGems()<(cost*num) then
						GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost*num)
						do return end
					end
					local function confirm()
						acMidAutumnVoApi:midAutumnRequest(2,1,callback,true,num)
					end
					local tips = getlocal("midautumn_libao_desc",{cost*num,num})
					G_showSureAndCancle2(self.layerNum+2,tips,confirm)
				end

				local costItem = {pic="IconGold.png",num=cost}
				G_showSelectNumNewSDQuick(self.layerNum+1,selectHandler,nil,99,costItem,1,nil,nil,{height=350,btnStr=getlocal("buy")})
			end
		end
		local purItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",purLibao,nil,getlocal("buy"),G_getLS(20,16))
		purItem:setAnchorPoint(ccp(0.5,0.5))
		local purBtn=CCMenu:createWithItem(purItem)
		purBtn:setTouchPriority(-(self.layerNum-1)*20-3)
		purBtn:setPosition(ccp(cellBgSp:getContentSize().width-90,45))
		cellBgSp:addChild(purBtn)
		if self.isEnd==true then
			purItem:setEnabled(false)
		end

		local costLabel=GetTTFLabel(tostring(cost),G_getLS(20,16))
		costLabel:setAnchorPoint(ccp(0,0))
		costLabel:setPosition(purItem:getContentSize().width/2-25,purItem:getContentSize().height+5)
		costLabel:setColor(G_ColorYellowPro)
		purItem:addChild(costLabel)

		local tenGem=CCSprite:createWithSpriteFrameName("IconGold.png")
		tenGem:setAnchorPoint(ccp(0,0.5))
		tenGem:setPosition(costLabel:getContentSize().width,costLabel:getContentSize().height/2)
		costLabel:addChild(tenGem)
	elseif state==3 then
		local btnSp = G_addSp(cellBgSp, ccp(cellBgSp:getContentSize().width-90,45), "newUI_btn5.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, isGray=true})
		G_addWrapLb(btnSp, getCenterPoint(btnSp), getlocal("hasBuy"), G_getLS(20,16), G_getW(btnSp),{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
	end
end

function acMidAutumnTask:cellNotIdx0(backSprie,task)
	local lbWidth=400
	local taskType=task.taskType
	local cur=task.cur
	local max=task.max
	local titleStr1
	local titleStr2
	if cur>max then
		cur=max
	end
	local offsetH=0
	local isRichLabel=false
	if taskType=="gb" then
		titleStr1=getlocal("activity_fqdzz_list_gb",{cur,max})

		local labelBgSp = G_addSp(backSprie, ccp(G_getW(backSprie)+3,G_getH(backSprie)-5), "acMidAutumn_new_labelBg.png", {noTouch=true, anchorCcp=ccp(1,1), childNum=6})

		G_addWrapLb(labelBgSp, ccp(65, G_getH(labelBgSp)-16), getlocal("acMidAutumn_new_aways"), G_getLS(20,16), 90,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
	else
		titleStr1=getlocal("activity_chunjiepansheng_" .. taskType .. "_title",{cur,max})
	end
	local lbStarWidth=15

	local titleLb = G_addWrapLb(backSprie, ccp(lbStarWidth, G_getH(backSprie)-20), titleStr1, G_getLS(20,16), lbWidth,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center",childNum=1})
	
	local function checkTvScroll()
		if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			return true
		else
			return false
		end
	end

	local iconWidth = 80
	local posXTb = G_getIconSequencePosx(1,iconWidth+10,lbStarWidth,SizeOfTable(task.reward))
	for k, v in pairs(task.reward) do
		G_addItem(backSprie, self.layerNum, ccp(posXTb[k],iconWidth/2+15), iconWidth, v, {anchorCcp=ccp(0,0.5), touchNum=3, isShowNum=true, childNum=1, callFun=checkTvScroll})
	end

	local state=task.state
	if state==1 then
		local function goTiantang()
			if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
				    do return end
				else
				    base.setWaitTime=G_getCurDeviceMillTime()
				end
				G_goToDialog(taskType,4,true)
			end
		end
		local goItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",goTiantang,nil,getlocal("activity_heartOfIron_goto"),G_getLS(20,16))
		local goBtn=CCMenu:createWithItem(goItem)
		goBtn:setTouchPriority(-(self.layerNum-1)*20-3)
		goBtn:setPosition(ccp(backSprie:getContentSize().width-90,45))
		backSprie:addChild(goBtn)
		if self.isEnd==true then
			goItem:setEnabled(false)
		end
	elseif state==2 then
		local function rewardHandler()
			if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
				    do return end
				else
				    base.setWaitTime=G_getCurDeviceMillTime()
				end

				local action=2
				if taskType=="gb" then
					action=2
				else
					action=3
				end
				local function callback()
					self:refresh()
				end
				acMidAutumnVoApi:midAutumnRequest(action,task.taskId,callback)
			end
		end
		local rewardItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",rewardHandler,nil,getlocal("daily_scene_get"),G_getLS(20,16))
		local rewardBtn=CCMenu:createWithItem(rewardItem)
		rewardBtn:setTouchPriority(-(self.layerNum-1)*20-3)
		rewardBtn:setPosition(ccp(backSprie:getContentSize().width-90,45))
		backSprie:addChild(rewardBtn)
		if self.isEnd==true then
			rewardItem:setEnabled(false)
		end
	elseif state==3 then
		local btnSp = G_addSp(backSprie, ccp(backSprie:getContentSize().width-90,45), "newUI_btn5.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, isGray=true})
		G_addWrapLb(btnSp, getCenterPoint(btnSp), getlocal("activity_hadReward"), G_getLS(20,16), G_getW(btnSp),{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
	end
end

--领奖时刷新
function acMidAutumnTask:refreshTvAndProgress()
	self:refresh()
end

function acMidAutumnTask:refresh()
	if self.tv then
		self.changedTaskList=acMidAutumnVoApi:getChangedTaskList()
		self.changedTaskNum=SizeOfTable(self.changedTaskList)
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end
end

function acMidAutumnTask:tick()
    local isEnd=acMidAutumnVoApi:acIsStop()
    if isEnd~=self.isEnd and isEnd==true then
    	self.isEnd=isEnd
    	self:refresh()
    end
    --跨天刷新任务
    local todayFlag=acMidAutumnVoApi:isToday()
    if self.isTodayFlag==true and todayFlag==false and isEnd==false then
        self.isTodayFlag=false
        local function refreshTask()
            self:refresh()
        end
        acMidAutumnVoApi:midAutumnRequest(1,0,refreshTask)
    end
end

function acMidAutumnTask:dispose()
	-- base:removeFromNeedRefresh(self)
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self.parent=nil
	self.infoHeight=150
	self.fixedTaskList=nil
	self.changedTaskList=nil
    self.isTodayFlag=true
    self.isEnd=false
    self.cellHeight=nil

	G_rp("public/acXwlk/acXwlkImage")
end