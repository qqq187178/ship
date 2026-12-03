taskDialogTab1={} -- 普通任务页签

function taskDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=nil
	self.cancelBtn=nil
    self.refreshBtn=nil
	self.resetBtn=nil
	self.resetCountLabel=nil
	self.mainBg=nil

	self.expandIdx={} -- 用于存储展开cell
	self.expandHeightHigh = 461 -- 展开时，包含标题的cell高度
	self.expandHeightLow = 416 -- 展开式，不包含标题的cell高度
	self.taskDetailHeight = 285 -- 任务详细面板的高度
    self.normalHeightHigh = 180 -- 关闭时，包含标题的cell高度
    self.normalHeightLow = 120 -- 关闭时，不包含标题的cell高度
    self.tvNum = 0 -- tableview的cell数量
    self.taskIconTab = {} -- 存储所有任务icon

    return nc
end

function taskDialogTab1:init(layerNum,parentDialog)
    self.layerNum=layerNum
    self.parentDialog=parentDialog
    self.bgLayer=CCLayer:create()
    -- self:initTableView()
    self:doUserHandler()
    
    return self.bgLayer
end

--设置对话框里的tableView
function taskDialogTab1:initTableView(height,posY)

	-- 主线任务的vo
	local mainTask=taskVoApi:getMainTask()
	local sid
	local taskCfg
	local isFinish
	local nameStr = ""
	local taskVo
	-- 主线任务进度
	local scheduleStr=""
	if mainTask~=nil then
		-- 任务id
		sid = mainTask.sid
		-- 主线任务配置
		taskCfg = taskVoApi:getTaskFromCfg(sid)
		-- 是否完成
		isFinish = taskVoApi:isCompletedTask(sid)
		-- 主线任务名
		nameStr = taskVoApi:getTaskInfoById(sid,true)
		if isFinish then
			scheduleStr=getlocal("hadCompleted")
		else
			scheduleStr=getlocal(taskCfg.schedule,{mainTask.num})
		end
		taskVo = taskVoApi:getTaskFromCfg(sid)
	end

	-- 起始x坐标
	local lbPosx = 128
	if self.mainBg==nil then

		-- 主线任务背景框
		
		-- self.mainBg = CCSprite:createWithSpriteFrameName("newUI_task_mainItem_bg.png")
		-- self.mainBg:ignoreAnchorPointForPosition(false)
		-- self.mainBg:setAnchorPoint(ccp(0.5,1))
		-- self.mainBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-212))--207
		-- self.bgLayer:addChild(self.mainBg,1)
		self.mainBg = G_addSp(self.bgLayer, ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-212), "newUI_taskBg.png", {anchorCcp=ccp(0.5,1)})

		if taskVo and taskVo.style then
			local taskSp=CCSprite:createWithSpriteFrameName(taskVo.style)
			self.taskSp = taskSp
			taskSp:setAnchorPoint(ccp(0.5,0.5))
			taskSp:setPosition(ccp(50,G_getH(self.mainBg)/2))
			if string.sub(taskVo.style,1,4)=="rank" then
				taskSp:setScale(55/G_getW(taskSp))
			elseif string.sub(taskVo.style,1,8)=="resourse" then
				taskSp:setScale(75/G_getW(taskSp))
			else
				taskSp:setScale(90/G_getW(taskSp))
			end
			self.mainBg:addChild(taskSp,1)
		end
		
		

		-- 主线任务标题栏  
		-- local mainTitleBgSp=CCSprite:createWithSpriteFrameName("newUI_task_title_bg.png")
        -- mainTitleBgSp:setAnchorPoint(ccp(0.5,0))
		-- mainTitleBgSp:setPosition(ccp(self.mainBg:getContentSize().width/2,self.mainBg:getContentSize().height+1))
		-- self.mainBg:addChild(mainTitleBgSp,1)
		local mainTitleBgSp=G_addSp(self.mainBg, ccp(self.mainBg:getContentSize().width/2,self.mainBg:getContentSize().height+10), "newUI_titleBkg.png", {anchorCcp=ccp(0.5,0),childNum=9})

		local textSize = G_subTitleSize
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage~="tw" then
			textSize = 25
		end
		-- 主线任务标题文字
		local mainTitleLb=GetTTFLabel(getlocal("main_task_title"),G_t4)
		mainTitleLb:setPosition(mainTitleBgSp:getContentSize().width/2,mainTitleBgSp:getContentSize().height/2)
		mainTitleBgSp:addChild(mainTitleLb,1)

		textSize = G_textSize
		local fontPosY = 5
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage~="tw" then
			textSize = 18
			fontPosY = 5
		end
		--任务名
		self.mtNameLb=GetTTFLabelWrap(nameStr,textSize,CCSizeMake(self.mainBg:getContentSize().width-240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		self.mtNameLb:setAnchorPoint(ccp(0,1))
		self.mtNameLb:setPosition(ccp(lbPosx,self.mainBg:getContentSize().height-fontPosY))
		self.mainBg:addChild(self.mtNameLb,1)

		--主线任务进度
		self.scheduleLb=GetTTFLabel(scheduleStr,textSize)
		self.scheduleLb:setAnchorPoint(ccp(1,1))
		self.scheduleLb:setColor(G_notOwnedColor)
		self.scheduleLb:setPosition(ccp(G_getW(self.mainBg)-20,self.mainBg:getContentSize().height-fontPosY))
		self.mainBg:addChild(self.scheduleLb,1)

		local btnPosY = 35

		-- local function touch(tag,object)
        --     if G_checkClickEnable()==false then
        --         do
        --             return
        --         end
        --     else
        --         base.setWaitTime=G_getCurDeviceMillTime()
        --     end
        --     PlayEffect(audioCfg.mouseClick)
        --     local mainTask=taskVoApi:getMainTask()
        --     if mainTask then 
		-- 		smallDialog:showTaskDescDialog("TankInforPanel.png",CCSizeMake(500,200),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,25,mainTask)
        -- 	end
        -- end
	    -- self.infoBtn=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,11,nil,0)
	    -- local menuInfo=CCMenu:createWithItem(self.infoBtn)
        -- menuInfo:setAnchorPoint(ccp(0,0))
        -- menuInfo:setPosition(ccp(410,btnPosY))
	    -- menuInfo:setTouchPriority(-(self.layerNum-1)*20-4)
	    -- self.mainBg:addChild(menuInfo,1)


	    local function rewardHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local mainTask=taskVoApi:getMainTask()
            if mainTask then
            	local sid=mainTask.sid
				local taskNumOld=taskVoApi:getCurrentTasksNum()
				local function taskFinishHandler(fn,data)
					if base:checkServerData(data)==true then
	                    taskVoApi:getAwardStr(sid)
						
                        if self and self.bgLayer and self.tv then
                            local recordPoint = self.tv:getRecordPoint()
                            self:refresh(false)
                            local taskNumNew=taskVoApi:getCurrentTasksNum()
                            local diffNum=taskNumOld-taskNumNew
                            -- if (taskNumNew>5 and taskNumOld>5) then
                                --if diffNum>1 then
                                    recordPoint.y=recordPoint.y+120*diffNum
                                --end
                                local step = guidMgrForTask:getCurrentStep()
                                if step ~= nil then
                                    self.tv:reloadData()
                                    guidMgrForTask:showGuid(self.layerNum + 1,step)
                                else
                                    self.tv:recoverToRecordPoint(recordPoint)
                                end
                            -- end
                        end
					end
	            end
				local taskid="t"..tostring(sid)
	            socketHelper:taskFinish(taskid,taskFinishHandler)
	        end
        end
	    self.rewardBtn=GetButtonItem("newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",rewardHandler,12,getlocal("daily_scene_get"),G_getLS(20,14))
	    self.rewardBtn:setScale(1)
	    local menuReward=CCMenu:createWithItem(self.rewardBtn)
        menuReward:setAnchorPoint(ccp(1,0))
        menuReward:setPosition(ccp(G_getW(self.mainBg)-80,btnPosY))
	    menuReward:setTouchPriority(-(self.layerNum-1)*20-4)
	    self.mainBg:addChild(menuReward,1)
	    -- self:iconFlicker(self.rewardBtn)

	    local function jumpHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local mainTask=taskVoApi:getMainTask()
            if mainTask then
	            local sid=mainTask.sid
				local taskCfg = taskVoApi:getTaskFromCfg(sid)
                G_taskJumpTo(taskCfg,self.parentDialog)
            end
        end
	    self.jumpBtn=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",jumpHandler,13,getlocal("activity_heartOfIron_goto"),G_getLS(20,14))
	    self.jumpBtn:setScale(1)
		local jumpMenu=CCMenu:createWithItem(self.jumpBtn)
        jumpMenu:setAnchorPoint(ccp(1,0))
        jumpMenu:setPosition(ccp(G_getW(self.mainBg)-80,btnPosY))
	    jumpMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	    self.mainBg:addChild(jumpMenu,1)

	 --    -- 显示主线任务奖励
	 --    local awardTab = taskVoApi:getAwardBySid(sid)
	 --    local iconSize = 80
	 --    local iconPosY = 20
		-- for k,v in pairs(awardTab) do
		-- 	if v and v.pic and v.name and v.num then
		-- 		local width = lbPosx+(k-1)*100
		-- 		-- 奖励icon
		-- 		local icon = G_getItemIcon(v,iconSize,true,self.layerNum+1,nil,nil,nil,nil,nil,true,20)
		--         icon:setAnchorPoint(ccp(0,0))
		--       	icon:setPosition(ccp(width,iconPosY))
		-- 		self.mainBg:addChild(icon,1)
		-- 	end
		-- end
	end

	-- 显示奖励图标
	if self.mainBg then
		local awardBg = tolua.cast(self.mainBg:getChildByTag(10010),"CCSprite")
   		if awardBg~=nil then
   			awardBg:removeFromParentAndCleanup(true)
   			awardBg = nil
   		end
   		local function nilFunc( ... )
        end
   		awardBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),nilFunc)
		awardBg:setContentSize(CCSizeMake(self.mainBg:getContentSize().width,100))
		awardBg:setAnchorPoint(ccp(0,0))
		awardBg:setPosition(ccp(0,0))
		awardBg:setTag(10010)
		awardBg:setOpacity(0)
		self.mainBg:addChild(awardBg,1)
        -- 显示主线任务奖励
	    local awardTab = taskVoApi:getAwardBySid(sid)
	    local iconSize = 60
	    local iconPosY = 5
		for k,v in pairs(awardTab) do
			if v and v.pic and v.name and v.num then
				local width = lbPosx+(k-1)*(iconSize+10)
				local isNoBg = 1
				-- 更改格式 不然不识别
				v.name = getlocal(v.name)
				--调整个别图标大小
				if v.key == "exp" then
					iconSize = 60 * 0.8
				end
				-- 奖励icon
				local icon = G_getItemIcon(v,iconSize,true,self.layerNum+1,nil,nil,nil,nil,nil,true,nil,15,nil,true,isNoBg)
		        icon:setAnchorPoint(ccp(0,0))
		      	icon:setPosition(ccp(width,iconPosY))
		      	icon:setTouchPriority(-(self.layerNum-1)*20-4)
				awardBg:addChild(icon,1)
			end
		end
	end

	local tvHeight=height or 180
	local hPos=posY or 30
    local function callBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    if newGuidMgr:isNewGuiding()==false and mainTask then
    	self.mainBg:setVisible(true)
    	-- self.infoBtn:setEnabled(true)
    	if isFinish then
			if isFinish==true then
				self.scheduleLb:setColor(G_ownedColor)
			else
				self.scheduleLb:setColor(G_notOwnedColor)
			end
    		self.rewardBtn:setVisible(true)
    		self.rewardBtn:setEnabled(true)
    		self.jumpBtn:setVisible(false)
    		self.jumpBtn:setEnabled(false)
    	else
    		self.rewardBtn:setVisible(false)
    		self.rewardBtn:setEnabled(false)
    		self.jumpBtn:setVisible(true)
    		self.jumpBtn:setEnabled(true)
    	end
    	-- 主线任务名称
			self.mtNameLb:setString(nameStr)
			-- 主线任务进度
			self.scheduleLb:setString(scheduleStr)
			if self.taskSp then
				self.taskSp:removeFromParentAndCleanup(true)
			end
			local taskSp=CCSprite:createWithSpriteFrameName(taskVo.style)
			self.taskSp = taskSp
			taskSp:setAnchorPoint(ccp(0.5,0.5))
			taskSp:setPosition(ccp(50,G_getH(self.mainBg)/2))
			if string.sub(taskVo.style,1,4)=="rank" then
				taskSp:setScale(55/G_getW(taskSp))
			elseif string.sub(taskVo.style,1,8)=="resourse" then
				taskSp:setScale(75/G_getW(taskSp))
			else
				taskSp:setScale(90/G_getW(taskSp))
			end
			self.mainBg:addChild(taskSp,1)
    	-- 初始化tableview
    	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-tvHeight-self.mainBg:getContentSize().height-63-10),nil) -- 43是主线任务标题栏的高度
    else
    	self.mainBg:setVisible(false)
    	-- self.infoBtn:setEnabled(false)
    	self.rewardBtn:setEnabled(false)
    	self.jumpBtn:setEnabled(false)
    	
    	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-tvHeight-15-20),nil)--
    end

    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,hPos))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function taskDialogTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		self.tvNum = taskVoApi:getCurrentTasksNum()
		local num = 5
		if G_VisibleSizeHeight<1136 then
			num = 4
		end
		if self.mainBg:isVisible()==true then
			num = num - 2
		end
		return (self.tvNum+num)
	elseif fn=="tableCellSizeForIndex" then
	    local tmpSize
	    local normalHeight,expandHeight = self:getCellHeight(idx)
	    if self.expandIdx["k"..idx]~=nil then
			tmpSize=CCSizeMake(600,expandHeight)
		else
			tmpSize=CCSizeMake(600,normalHeight)
		end
	    return tmpSize
	elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if idx < (self.tvNum) then
			self:loadCCTableViewCell(cell,idx,self.refresh)
		end
		return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        guidMgrForTask:clear()
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
		
    elseif fn=="ccScrollEnable" then
		if newGuidMgr:isNewGuiding()==true then
		     return 0
		else
		     return 1
		end
    end
end

--创建或刷新CCTableViewCell
function taskDialogTab1:loadCCTableViewCell(cell,idx,refresh)
	local completedNum = taskVoApi:getCompletedTasksLen()
    local normalHeight,expandHeight = self:getCellHeight(idx)
    local expanded=false
	if self.expandIdx["k"..idx]==nil then
	    expanded=false
	else
	    expanded=true
	end
	if expanded then
	    cell:setContentSize(CCSizeMake(600, expandHeight))
	else
	    cell:setContentSize(CCSizeMake(600, normalHeight))
	end

	local showTasks
	local numType1 = taskVoApi:getCurrentNumByType(1)
	local numType2 = taskVoApi:getCurrentNumByType(2)
	showTasks = taskVoApi:getCurrentTasks()

	if showTasks==nil or SizeOfTable(showTasks)==0 then
		do return cell end
	end
	
	local task = showTasks[tonumber(idx)+1]
	local taskVo = taskVoApi:getTaskFromCfg(task.sid)
	
	
    local function cellClick(hd,fn,idx)
    	-- self:cellClick(idx)
    end
	-- local backSprie = G_addSp(cell, ccp(G_SW/2,cell:getContentSize().height-100), "newUI_taskBg.png", {anchorCcp=ccp(0.5,0),tag=1000+idx})
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_taskBg.png",CCRect(300, 1, 1, 1),cellClick)
    backSprie:setContentSize(CCSizeMake(622, 114))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setTag(1000+idx)
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
	backSprie:setPosition(ccp(G_SW/2,cell:getContentSize().height-backSprie:getContentSize().height))
    cell:addChild(backSprie,1)
	self:showTaskReward(backSprie,task.sid)

    local namePosY = 12
    local fontSize = G_textSize
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
    	namePosY = 8
    	fontSize = 18
    end
	local taskNameStr=taskVoApi:getTaskInfoById(taskVo.sid,true)
	local taskName=GetTTFLabelWrap(taskNameStr,fontSize,CCSizeMake(backSprie:getContentSize().width-275,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	taskName:setAnchorPoint(ccp(0,1))
	taskName:setPosition(128,backSprie:getContentSize().height-namePosY)
	backSprie:addChild(taskName,1)

	-- 是否显示标题
	local titleBgSp = nil
	local comIdxTable = taskVoApi:getComIdx()
    if (completedNum ~= 0 and idx == 0) or idx==completedNum or idx==(numType1+completedNum) or idx==(numType1+numType2+completedNum) then
		
		titleBgSp=CCSprite:createWithSpriteFrameName("newUI_titleBkg.png")
        titleBgSp:ignoreAnchorPointForPosition(false)
        titleBgSp:setAnchorPoint(ccp(0,0))
		titleBgSp:setPosition(ccp(0,cell:getContentSize().height-titleBgSp:getContentSize().height-8))
		cell:addChild(titleBgSp,1)
		local function addNumBg(idx)
			local numHeight=25
			local iconWidth=36
			local iconHeight=36
			local newsNumLabel = GetTTFLabel(comIdxTable[idx],numHeight)
			newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+8,iconHeight/2))
			newsNumLabel:setTag(11)
			local capInSet1 = CCRect(17, 17, 1, 1)
			local function touchClick()
			end
			local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
			if newsNumLabel:getContentSize().width+10>iconWidth then
				iconWidth=newsNumLabel:getContentSize().width+10
			end
			newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
			newsIcon:ignoreAnchorPointForPosition(false)
			newsIcon:setAnchorPoint(CCPointMake(1,0.5))
			newsIcon:setPosition(ccp(titleBgSp:getContentSize().width-15,titleBgSp:getContentSize().height-15))
			newsIcon:addChild(newsNumLabel,1)
			newsNumLabel:setColor(G_ColorWhite)
			newsIcon:setTag(10)
			titleBgSp:addChild(newsIcon)
		end
		if idx == 0 then
			if comIdxTable[1] then
				addNumBg(1)
			end
		elseif idx==(numType1+completedNum) then
			if comIdxTable[2] then
				addNumBg(2)
			end
		elseif idx==(numType1+numType2+completedNum) then
			if comIdxTable[3] then
				addNumBg(3)
			end
		end
		-- 加了个标题，所有往下挪挪
		backSprie:setPosition(ccp(G_SW/2,cell:getContentSize().height-backSprie:getContentSize().height-titleBgSp:getContentSize().height-23))

		local fontSize = G_subTitleSize
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage~="tw" then
			fontSize = 25
		end
		local typeLabel
		if idx==completedNum then
			typeLabel=GetTTFLabel(getlocal("mainTask"),G_t4)
		elseif idx==numType1+completedNum then
			typeLabel=GetTTFLabel(getlocal("buildTask"),G_t4)
		elseif idx==numType1+numType2+completedNum then
			typeLabel=GetTTFLabel(getlocal("militaryTask"),G_t4)
		end
		if completedNum ~= 0 and idx == 0 then
           typeLabel=GetTTFLabel(getlocal("taskCompletedTitle"),G_t4)
		end
		typeLabel:setAnchorPoint(ccp(0.5,0.5))
		typeLabel:setPosition(ccp(titleBgSp:getContentSize().width/2,titleBgSp:getContentSize().height/2))
		titleBgSp:addChild(typeLabel,1)
    end

	local taskSp=CCSprite:createWithSpriteFrameName(taskVo.style)
	taskSp:setAnchorPoint(ccp(0.5,0.5))
	taskSp:setPosition(ccp(50,G_getH(backSprie)/2))
	if string.sub(taskVo.style,1,4)=="rank" then
		taskSp:setScale(55/G_getW(taskSp))
	elseif string.sub(taskVo.style,1,8)=="resourse" then
		taskSp:setScale(75/G_getW(taskSp))
	elseif string.sub(taskVo.style,1,9)=="Artillery" or string.sub(taskVo.style,1,8)=="RocketLv" or string.sub(taskVo.style,1,6)=="TankLv" or string.sub(taskVo.style,1,8)=="WeaponLv" then
		taskSp:setScale(108/G_getW(taskSp))
	else
		taskSp:setScale(90/G_getW(taskSp))
	end
	if taskVo.style == "Icon_ke_yan_zhong_xin.png" or taskVo.style == "Icon_tai_kuang.png" then
		taskSp:setPosition(ccp(60,G_getH(backSprie)/2))
	end
	backSprie:addChild(taskSp,1)

    --进度
    local schedule
    local btnPosX = 0
	if taskVoApi:isCompletedTask(task.sid) then
		schedule=GetTTFLabel(getlocal(""),fontSize)
		schedule:setAnchorPoint(ccp(1,1))
		schedule:setPosition(G_getW(backSprie)-20,G_getH(backSprie)-5)
		schedule:setColor(G_ownedColor)
		backSprie:addChild(schedule,1)
		
        local function rewardHandler(tag,object)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
				local taskNumOld=taskVoApi:getCurrentTasksNum()
				local function taskFinishHandler(fn,data)
					if base:checkServerData(data)==true then
		                    taskVoApi:getAwardStr(tag)
                            if self and self.bgLayer and self.tv then
                                local recordPoint = self.tv:getRecordPoint()
                                self:refresh(false)
                                local taskNumNew=taskVoApi:getCurrentTasksNum()
                                local diffNum=taskNumOld-taskNumNew
                                recordPoint.y=recordPoint.y+120*diffNum
                                local step = guidMgrForTask:getCurrentStep()
                                if step ~= nil then
                                    self.tv:reloadData()
                                    guidMgrForTask:showGuid(self.layerNum + 1,step)
                                else
                                    self.tv:recoverToRecordPoint(recordPoint)
                                end
                            end
					end
                end
				local taskid="t"..tostring(task.sid)
                socketHelper:taskFinish(taskid,taskFinishHandler)
            end
        end
	    local menuItemAward=GetButtonItem("newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",rewardHandler,task.sid,getlocal("daily_scene_get"),G_getLS(20,14))
	    menuItemAward:setScale(1)
	    -- self:iconFlicker(menuItemAward)
		local menuAward=CCMenu:createWithItem(menuItemAward)
        menuAward:setAnchorPoint(ccp(0,0))
        menuAward:setPosition(ccp(backSprie:getContentSize().width-menuItemAward:getContentSize().width*3/8-20,45))
	    menuAward:setTouchPriority(-(self.layerNum-1)*20-3)
	    backSprie:addChild(menuAward,1)
	    btnPosX = menuAward:getPositionX()
	else
		local num1 = 0
		local num2 = 1
		if tonumber(taskVo.group) > 5 and taskVo.require and taskVo.require[2] then
			num1 = task.num
			num2 = taskVo.require[2]
		elseif tonumber(taskVo.group) > 5 and taskVo.require and taskVo.require[1] then
			num1 = task.num
			num2 = taskVo.require[1]
		end
		schedule=GetTTFLabel(getlocal("task_schedule_new",{num1,num2}),fontSize)--taskVo.schedule
		schedule:setAnchorPoint(ccp(0.5,1))
		schedule:setPosition(G_getW(backSprie)-80,G_getH(backSprie)-5)
		schedule:setColor(G_notOwnedColor)
		backSprie:addChild(schedule,1)
		local function gotoHandler(tag,object)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                G_taskJumpTo(taskVo,self.parentDialog)
            end
        end
	    local gotoItem=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",gotoHandler,task.sid,getlocal("activity_heartOfIron_goto"),G_getLS(20,14))
	    gotoItem:setScale(1)
		local gotoMenu=CCMenu:createWithItem(gotoItem)
        gotoMenu:setAnchorPoint(ccp(0,0))
        gotoMenu:setPosition(ccp(backSprie:getContentSize().width-gotoItem:getContentSize().width*3/8-20,35))
	    gotoMenu:setTouchPriority(-(self.layerNum-1)*20-3)
	    backSprie:addChild(gotoMenu,1)
	    btnPosX = gotoMenu:getPositionX()
	end
	
    local function touch(tag,object)
    	self:cellClick(tag)
    	do return end
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	        if newGuidMgr:isNewGuiding()==true then
	        	do return end
	        end
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
			local taskVo = taskVoApi:getTaskFromCfg(tag)
			local task = taskVoApi:getTaskBySid(tag)
			local awardTab = taskVoApi:getAwardBySid(tag)
			local scheduleStr=""
			if taskVoApi:isCompletedTask(tag) then
				scheduleStr=getlocal("hadCompleted")
			else
				scheduleStr=getlocal(taskVo.schedule,{task.num})
			end
            local capInSet1 = CCRect(130, 50, 1, 1)

            local taskDescStr=taskVoApi:getTaskInfoById(taskVo.sid,false)
			smallDialog:showTaskDialog("TankInforPanel.png",CCSizeMake(500,600),CCRect(0, 0, 400, 350),capInSet1,true,4,{getlocal("award")," ",scheduleStr," ",taskDescStr},25,awardTab)
        end
    end
    -- local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,(1000+idx),nil,0)
    -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
    -- menuDesc:setAnchorPoint(ccp(0,0))
    -- menuDesc:setPosition(ccp(btnPosX-100,backSprie:getContentSize().height/2))
    -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-3)
    -- backSprie:addChild(menuDesc,1)

	if expanded==true then --显示展开信息
	    local function touchHander()
	    end
	    local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),touchHander)
	    exBg:setAnchorPoint(ccp(0,0))
	    exBg:setContentSize(CCSize(self.bgLayer:getContentSize().width-60,self.taskDetailHeight))
	    local heightDiff = cell:getContentSize().height-backSprie:getContentSize().height-exBg:getContentSize().height
	    if titleBgSp~=nil then
	    	heightDiff = heightDiff - titleBgSp:getContentSize().height
	    end
	   	exBg:setPosition(ccp(5,heightDiff+5))
	    exBg:setTag(2)
	    cell:addChild(exBg)
		self:exbgCellForId(taskVo,exBg,idx)
	end
end

--点击了cell或cell上某个按钮
function taskDialogTab1:cellClick(idx)
	local normalHeight,expandHeight = self:getCellHeight(idx-1000)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
            self.expandIdx["k"..(idx-1000)]=idx-1000
            self.tv:openByCellIndex(idx-1000,normalHeight)
            -- self:computeCellPos(idx-1000)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,expandHeight)
            -- 隐藏任务icon
            if self.taskIconTab and self.taskIconTab[idx-1000+1] then
                local icon=tolua.cast(self.taskIconTab[idx-1000+1],"CCSprite")
                if icon then
                	local iconSp = tolua.cast(icon:getChildByTag(101),"CCSprite")
                	if iconSp then
	                    iconSp:runAction(CCFadeOut:create(0.4))
                    end
                end
            end
        end
    end
end

function taskDialogTab1:getCellHeight(idx)
	local normalHeight = 119
	local expandHeight = 415
	local numType1 = taskVoApi:getCurrentNumByType(1)
	local numType2 = taskVoApi:getCurrentNumByType(2)
	local completedNum = taskVoApi:getCompletedTasksLen()
    if idx==completedNum or idx==(numType1 + completedNum) or idx==(numType1+numType2+completedNum) then
		normalHeight = self.normalHeightHigh
		expandHeight = self.expandHeightHigh
    else
    	if completedNum ~= 0 and idx == 0 then
    		normalHeight = self.normalHeightHigh
    		expandHeight = self.expandHeightHigh
    	else
			normalHeight = self.normalHeightLow
			expandHeight = self.expandHeightLow
		end
    end
    return normalHeight,expandHeight
end

-- 次方法暂时废弃
function taskDialogTab1:computeCellPos(idx)
	-- 先记录位置
	local recordPoint = self.tv:getRecordPoint()
	-- 先复位tableview
	self.tv:reloadData()
	-- 然后算出当前点击的cell下面和上面都有多高
	local upHeight = 0 -- 此cell上面的所有cell高度
	local cellHeight = 0 -- 此cell的高度
	local bottomHeight = 0 -- 此cell下面的所有cell高度
	for k=0,(self.tvNum-1),1 do
		local normalHeight,expandHeight = self:getCellHeight(k)
	    if k<idx then
	    	if self.expandIdx["k"..k]==nil then
				upHeight = upHeight + normalHeight
			else
				upHeight = upHeight + expandHeight
			end
	    elseif k==idx then
			cellHeight = cellHeight + expandHeight
	    else
	    	if self.expandIdx["k"..k]==nil then
				bottomHeight = bottomHeight + normalHeight
			else
				bottomHeight = bottomHeight + expandHeight
			end
	    end
	end

	bottomHeight = -bottomHeight 

	-- 当前Y轴上边界
	local nowUpY = recordPoint.y-self.tv:getViewSize().height
	-- 当前Y轴下边界
	local nowDownY = recordPoint.y
	-- 显示此cell需要的Y轴上边界
	local needUpY = bottomHeight-cellHeight
	-- 显示此cell需要的Y轴下边界
	local needDownY = bottomHeight
	if needUpY<nowUpY then
		local posY = recordPoint.y + (needUpY-nowUpY)
		recordPoint = CCPointMake(recordPoint.x,posY)
	elseif needDownY>nowDownY then
		recordPoint = CCPointMake(recordPoint.x,needDownY)
	end	
	-- 重新复位光标
	self.tv:recoverToRecordPoint(recordPoint)
end

function taskDialogTab1:showTaskReward(parent,sid)
	-- 显示奖励
	local awardTab = taskVoApi:getAwardBySid(sid)
	local lbPosx = 128
	local iconSize = 60
	local iconPosY = 10
	for k,v in pairs(awardTab) do
		if v and v.pic and v.name and v.num then
			local width = lbPosx+(k-1)*(iconSize+10)
			local isNoBg = 1
			-- 更改格式 不然不识别
			v.name = getlocal(v.name)
			--调整个别图标大小
			if v.key == "exp" then
				iconSize = 60 * 0.8
			end
			
			-- 奖励icon
			local icon = G_getItemIcon(v,iconSize,true,self.layerNum+1,nil,nil,nil,nil,nil,true,nil,15,nil,true,isNoBg)
			icon:setAnchorPoint(ccp(0,0))
			icon:setPosition(ccp(width,iconPosY))
			icon:setTouchPriority(-(self.layerNum-1)*20-4)
			parent:addChild(icon,1)
		end
	end
end

function taskDialogTab1:exbgCellForId(taskVo,parent,idx)

	-- 任务icon
	local taskIcon
	local pic=taskVo.style
	local startIndex,endIndex=string.find(pic,"^rank(%d+).png$")
	local posX = 20
	local iconScale = 1
	local iconSize = 65
	if startIndex~=nil and endIndex~=nil then
		taskIcon,iconSp = GetBgIcon(pic)
		iconSp:setTag(101)
	else
		taskIcon = CCSprite:createWithSpriteFrameName(pic)
	end
	iconScale = iconSize/taskIcon:getContentSize().width
	taskIcon:setScale(iconScale)
    taskIcon:setAnchorPoint(ccp(0,0.5))
  	taskIcon:setPosition(ccp(posX,parent:getContentSize().height-20-taskIcon:getContentSize().height/2*iconScale))
    parent:addChild(taskIcon,1)
    self.taskIconTab[idx+1] = taskIcon

    local textSize = G_textSize
    if G_getCurChoseLanguage()=="en" then
        textSize = 18
    end
    local taskDescStr=taskVoApi:getTaskInfoById(taskVo.sid,false)
    -- 任务说明文字
    local descLable = GetTTFLabelWrap(taskDescStr,textSize,CCSize(parent:getContentSize().width-135,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLable:setAnchorPoint(ccp(0,0.5))
    descLable:setPosition(ccp(taskIcon:getPositionX()+taskIcon:getContentSize().width*iconScale+20,taskIcon:getPositionY()+2))
	parent:addChild(descLable,1)
	descLable:setColor(G_textColor2)

	local function nilFunc()
	end
	-- 分割线
	local lineSp= LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_line.png",CCRect(12,5,1,1),nilFunc)
	lineSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-90,11))
	lineSp:setAnchorPoint(ccp(0.5,0.5))
	lineSp:setPosition(ccp(parent:getContentSize().width/2,taskIcon:getPositionY()-taskIcon:getContentSize().height/2*iconScale-20))
	parent:addChild(lineSp,1)

	textSize = G_textSize
	-- 奖励文字
	local rewardLb = GetTTFLabel(getlocal("award"),textSize)
	rewardLb:setAnchorPoint(ccp(0,0.5))
	rewardLb:setPosition(ccp(posX,lineSp:getPositionY()-lineSp:getContentSize().height-10))
	parent:addChild(rewardLb,1)

	textSize = G_textSize
	-- 显示奖励
	local awardTab = taskVoApi:getAwardBySid(tonumber(taskVo.sid))
	for k,v in pairs(awardTab) do
		if v and v.pic and v.name and v.num then
			local width = 45+(k-1)*140
			local height = rewardLb:getPositionY()-rewardLb:getContentSize().height/2-10

			-- 奖励icon
			local icon = CCSprite:createWithSpriteFrameName(v.pic)
	        icon:setAnchorPoint(ccp(0,1))
	      	icon:setPosition(ccp(width,height))
			parent:addChild(icon,1)
			iconScale = iconSize/icon:getContentSize().width
			icon:setScale(iconScale)
            local nameStr
            if isLocalName==true then
                nameStr=v.name
            else
                nameStr=getlocal(v.name)
            end

            -- 奖励名称
			local nameLable = GetTTFLabelWrap(nameStr,textSize,CCSize(6.5*textSize,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	        nameLable:setAnchorPoint(ccp(0.5,1))
	        nameLable:setPosition(ccp(icon:getPositionX()+icon:getContentSize().width/2*iconScale,height-icon:getContentSize().height*iconScale))
			parent:addChild(nameLable,1)

			-- 奖励数量
			local numLable = GetTTFLabel("x"..v.num,textSize)
	        numLable:setAnchorPoint(ccp(0.5,1))
	        numLable:setPosition(ccp(icon:getPositionX()+icon:getContentSize().width/2*iconScale,nameLable:getPositionY()-nameLable:getContentSize().height))
			parent:addChild(numLable,1)
		end
	end
end

--用户处理特殊需求,没有可以不写此方法
function taskDialogTab1:doUserHandler()
	if self and self.tv then
		self.tv:removeFromParentAndCleanup(true)
		self.tv=nil
	end
	self:initTableView()
	
	if self.resetCountLabel then self.resetCountLabel:setVisible(false) end
	if self.cancelBtn then self.cancelBtn:setVisible(false) end
	if self.refreshBtn then self.refreshBtn:setVisible(false) end
	if self.resetBtn then self.resetBtn:setVisible(false) end

end

--刷新板子
function taskDialogTab1:refresh(showGuid)
	if self==nil or self.tv==nil then
		do return end
	end
	local recordPoint = self.tv:getRecordPoint()
	-- self.tv:reloadData()
	self:doUserHandler()
	if self.tv then
		local step = guidMgrForTask:getCurrentStep()
	    if showGuid ~= false and step ~= nil then
	    	if taskVoApi:getCompletedTasksLen() > 0 then
	    		self.tv:reloadData()
			else
				self.tv:recoverToRecordPoint(recordPoint)
			end
			guidMgrForTask:showGuid(self.layerNum + 1,step)
		else
			self.tv:recoverToRecordPoint(recordPoint)
	    end
	end
	-- if self.tv then
	-- 	if newGuidMgr:isNewGuiding() then
	-- 	else
	-- 		self.tv:recoverToRecordPoint(recordPoint)
	-- 	end
	-- end
end

function taskDialogTab1:iconFlicker(icon)
	if newGuidMgr:isNewGuiding() then
		do return end
	end
	
	local pzFrameName="RotatingEffect1.png"
	local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
	local m_iconScaleX,m_iconScaleY=175/metalSp:getContentSize().width,74/metalSp:getContentSize().height
	local pzArr=CCArray:create()
	for kk=1,20 do
	    local nameStr="RotatingEffect"..kk..".png"
	    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
	    pzArr:addObject(frame)
	end
	local animation=CCAnimation:createWithSpriteFrames(pzArr)
	animation:setDelayPerUnit(0.1)
	local animate=CCAnimate:create(animation)
	metalSp:setAnchorPoint(ccp(0.5,0.5))
	if m_iconScaleX~=nil then
		--metalSp:setScaleX(1/m_iconScaleX)
		metalSp:setScaleX(m_iconScaleX)
	end
	if m_iconScaleY~=nil then
		--metalSp:setScaleY(1/m_iconScaleY)
		metalSp:setScaleY(m_iconScaleY)
	end
	--metalSp:setScale(1/50)
	metalSp:setPosition(ccp(icon:getContentSize().width/2,icon:getContentSize().height/2))
	icon:addChild(metalSp,5)
	local repeatForever=CCRepeatForever:create(animate)
	metalSp:runAction(repeatForever)
end

function taskDialogTab1:dispose()
    guidMgrForTask:clear()

	self.layerNum=nil
	
	self.cancelBtn=nil
    self.refreshBtn=nil
	self.resetBtn=nil
	self.resetCountLabel=nil

	self.mainBg=nil

	self.expandIdx=nil -- 用于存储展开cell
	self.expandHeightHigh = 460 -- 展开时，包含标题的cell高度
	self.expandHeightLow = 415 -- 展开式，不包含标题的cell高度
	self.taskDetailHeight = 285 -- 任务详细面板的高度
    self.normalHeightHigh = 165 -- 关闭时，包含标题的cell高度
    self.normalHeightLow = 119 -- 关闭时，不包含标题的cell高度
    self.tvNum = 0 -- tableview的cell数量
    self.taskIconTab = nil -- 存储所有任务icon
    self.tv=nil
    self.bgLayer=nil
end
