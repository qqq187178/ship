-- 活动云春游 第2页 任务
acYcyDialogTab2={}

function acYcyDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tv = nil

	return nc
end

function acYcyDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()

	return self.bgLayer
end

function acYcyDialogTab2:refreshTaskData()
	self.taskList = G_clone(acYcyVoApi:getTaskList())
	local function sortFunc(a,b)
		local aStatus = acYcyVoApi:getTaskInfo(a.index).status
		local bStatus = acYcyVoApi:getTaskInfo(b.index).status
		if aStatus == bStatus then
			return a.index < b.index
		else
			return aStatus < bStatus
		end
	end
	table.sort(self.taskList,sortFunc)
    self.tvNum = SizeOfTable(self.taskList)
end

function acYcyDialogTab2:initTableView()

	self:refreshTaskData()
	local acVo = acYcyVoApi:getAcVo()
	local topH = acYcyVoApi:getTopH()

	if self.tv==nil then

		local posY = acYcyVoApi:getContentPosY()
        
        self.cellWidth = G_VisibleSizeWidth
        self.cellHeight = 140

		local function tvCallBack(...)
		   	return self:eventHandler(...)
		end
		local hd=LuaEventHandler:createHandler(tvCallBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_SH-topH-70),nil)
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
		self.tv:setPosition(0,60)
		self.bgLayer:addChild(self.tv)
		self.tv:setMaxDisToBottomOrTop(50)

		local bottomDescLb = GetTTFLabelWrap(getlocal("ac_hdlz_lb3_v3"),G_getLS(22,18),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    bottomDescLb:setAnchorPoint(ccp(0.5,0.5))
	    bottomDescLb:setPosition(G_VisibleSizeWidth/2,30)
	    self.bgLayer:addChild(bottomDescLb)
	else
		local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acYcyDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
       	
       	local cellIdx = idx+1
		local cellData = self.taskList[cellIdx]
		if cellData then

			-- local cellBg = CCSprite:createWithSpriteFrameName("acJnbsd_cellBg"..((cellData.type=="gb" or cellData.type=="gs") and 2 or 1)..".png")
			local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("newCellBg_"..((cellData.type=="gb" or cellData.type=="gs") and "gold" or "gray")..".png",CCRect(10, 10, 1, 1),function ()end)
			cellBg:setContentSize(CCSizeMake(582, 135))
			cellBg:setAnchorPoint(ccp(0.5,0.5))
		    cellBg:setPosition(self.cellWidth/2,self.cellHeight/2)
		    cell:addChild(cellBg)
			G_addSp(cellBg, ccp(0,G_getH(cellBg)-2), "newTextBg_"..((cellData.type=="gb" or cellData.type=="gs") and "gold" or "gray")..".png", {anchorCcp=ccp(0,1),childNum=0})

		    local taskInfo = acYcyVoApi:getTaskInfo(cellData.index)

			local nameLb = GetTTFLabelWrap(acYcyVoApi:getTaskName(cellData.index,{FormatNumber(taskInfo.schedule)}),G_getLS(22,18),CCSizeMake(cellBg:getContentSize().width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		    nameLb:setAnchorPoint(ccp(0,0.5))
		    nameLb:setPosition(20,cellBg:getContentSize().height-20)
		    -- if cellData.type=="gb" or cellData.type=="gs" then
		    -- 	nameLb:setColor(G_PropertyColor23)
		    -- else
			--     nameLb:setColor(G_subTitleColor)
			-- end
		    cellBg:addChild(nameLb)

		    local limitLb = GetTTFLabelWrap(getlocal("ac_oneshot_lb1",{taskInfo.completeTimes,cellData.limit}),G_getLS(22,16),CCSizeMake(150,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
		    limitLb:setAnchorPoint(ccp(1,0.5))
		    limitLb:setPosition(cellBg:getContentSize().width-20,nameLb:getPositionY())
		    cellBg:addChild(limitLb)

		    local reward = FormatItem(cellData.r, nil, true)
		    local rewardNum = #reward
		    local posXTb = G_getIconSequencePosx(1,95,nameLb:getPositionX(),rewardNum)
			local function checkTvScroll()
				if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
					return true
				else
					return false
				end
			end
			for k,v in pairs(reward) do
				local iconSp = G_getItemIcon(v,80,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,true,nil,nil,nil,nil,nil,true)
				iconSp:setAnchorPoint(ccp(0,1))
				iconSp:setPosition(posXTb[k],cellBg:getContentSize().height-45)
				iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
				cellBg:addChild(iconSp)
				if v.type=="p" then
					G_showPropDetail2(v.key,iconSp,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
				end
			end

			local taskStatus = taskInfo.status
			local function operateHandler()
				if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			        PlayEffect(audioCfg.mouseClick)
			        if taskStatus==1 then
			        	local layerNumNew = 3
			        	if cellData.type=="xt" then
			        		layerNumNew = layerNumNew + 1
			        	end
			        	G_goToDialog(cellData.type,layerNumNew,true)
			        elseif taskStatus==0 then
			        	local function requestCallBack(fn,data)
				            local ret,sData=base:checkServerData(data)
				            if ret==true then
				            	acYcyVoApi:updateData(sData.data.ycy)
				            	self:initTableView()
				            	FormatItem2(sData.data.ycy.reward,true,true)
				            end
				        end
				        socketHelper:ycy_task(requestCallBack,cellData.index)
			        end
		        end
		    end

		    local btnPic1,btnPic2 = "newUI_btn1.png","newUI_btn1.png"
		    if taskStatus==0 then
		    	btnPic1,btnPic2 = "newUI_btn2.png","newUI_btn2.png"
		    end

			local btnStr = getlocal("acYcy_taskBtn_"..taskStatus)
			if cellData.type == "dl2" and taskStatus == 1 then
				btnStr = getlocal("local_war_incomplete")
			end 
		    local btnItem=GetButtonItem(btnPic1,btnPic2,btnPic2,operateHandler,13,btnStr,G_getLS(22,18))
		    btnItem:setAnchorPoint(ccp(1,0.5))
		    btnItem:setPosition(cellBg:getContentSize().width-20,(cellBg:getContentSize().height-40)/2)
		    if taskStatus==2 or (cellData.type == "dl2" and taskStatus == 1) then
		    	btnItem:setEnabled(false)
		    end

		    local btnMenu=CCMenu:createWithItem(btnItem)
		    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
		    btnMenu:setPosition(ccp(0,0))
		    cellBg:addChild(btnMenu)
		end

		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function acYcyDialogTab2:tick()
	if self.pauseTick==true then
		do return end
	end
	if acYcyVoApi:isToday()==false then
		self.pauseTick = true
		local function requestCallBack()
			self:initTableView()
			self.pauseTick = nil
		end
		acYcyVoApi:requestInitData(requestCallBack)
	end
end

function acYcyDialogTab2:dispose()
	
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil
end
