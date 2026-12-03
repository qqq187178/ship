taskDialogTab2={} -- 日常任务页签

function taskDialogTab2:new(autoToCompleted)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	self.cancelBtn=nil
    self.refreshBtn=nil
	self.resetBtn=nil
	self.resetCountLabel=nil
	--self.newsIconTab={}
	self.expandIdx={}

	-- self.parent = parent

	self.timeTab={}
	self.urgentTab=nil

	self.expandIdx={} -- 用于存储展开cell
	self.expandHeight = 421 -- 展开时，一个cell的高度 415
	self.taskDetailHeight = 285 -- 任务详细面板的高度 285
	self.normalHeight = 126 -- 关闭时，一个cell的高度
    self.tvNum = 0 -- tableview的cell数量

    self.autoToCompleted = autoToCompleted

    self.showTasks = nil
    
    self.goToTaskId = nil

	
    
    return nc
end

--设置或修改每个Tab页签
function taskDialogTab2:resetTab()
    self.allTabs={getlocal("dailyTask_sub_title_1"),getlocal("dailyTask_sub_title_2"),getlocal("dailyTask_sub_title_3"),getlocal("dailyTask_sub_title_4")}
    self:initTab(self.allTabs)
    self.selectedTabIndex=0
    
    if self.autoToCompleted then
	    local dailyTypeTab=taskVoApi:getDailyTypeTab()
	    local theMaxNum = 0
	    local selectedIndex = 0
		for k,v in pairs(dailyTypeTab) do
			if v and SizeOfTable(v)>0 then
				local num=taskVoApi:getDailyFinishNum(k)
				if num and num>0  and num > theMaxNum then
					-- self.selectedTabIndex=selectedIndex
					theMaxNum = num
				end
				selectedIndex = selectedIndex + 1
			end
		end
	end
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
            tabBtnItem:setPosition(100,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-165)
         elseif index==1 then
            tabBtnItem:setPosition(248,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-165)
         elseif index==2 then
            tabBtnItem:setPosition(394,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-165)
         elseif index==3 then
            tabBtnItem:setPosition(540,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-165)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    
end

function taskDialogTab2:initTab(tabTb)
   local tabBtn=CCMenu:create()
   local tabIndex=0
   local tabBtnItem;
   if tabTb~=nil then
       for k,v in pairs(tabTb) do
       		local tabPicName,tabPicNameDown = G_getTabPicName(3)
           tabBtnItem = CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
           
           tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))

           local function tabClick(idx)
               return self:tabClick(idx)
           end
           tabBtnItem:registerScriptTapHandler(tabClick)
           
           local lb=GetTTFLabel(v,G_textSize)
           lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
           tabBtnItem:addChild(lb)
		   lb:setTag(31)
		   
		   
	   		local numHeight=25
			local iconWidth=36
			local iconHeight=36
	   		local newsNumLabel = GetTTFLabel("0",G_textSize)
	   		newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+5,iconHeight/2))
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
	        newsIcon:setPosition(ccp(tabBtnItem:getContentSize().width-2+15,tabBtnItem:getContentSize().height))
	        newsIcon:addChild(newsNumLabel,1)
            -- newsNumLabel:setColor(G_ColorWhite)
			newsIcon:setTag(10)
	   		newsIcon:setVisible(false)
		    tabBtnItem:addChild(newsIcon,2)
		   
		   --local lockSp=CCSprite:createWithSpriteFrameName("LockIconCheckPoint.png")
           local lockSp=CCSprite:createWithSpriteFrameName("LockIcon.png")
		   lockSp:setAnchorPoint(CCPointMake(0,0.5))
		   lockSp:setPosition(ccp(10,tabBtnItem:getContentSize().height/2))
		   lockSp:setScaleX(0.7)
		   lockSp:setScaleY(0.7)
		   tabBtnItem:addChild(lockSp,3)
		   lockSp:setTag(30)
		   lockSp:setVisible(false)
			
           self.allTabs[k]=tabBtnItem
           tabBtn:addChild(tabBtnItem)
           tabBtn:setTouchPriority(-(self.layerNum-1)*20-5)
           tabBtnItem:setTag(tabIndex)

           tabIndex=tabIndex+1
       end
   end
   tabBtn:setPosition(0,0)
   self.bgLayer:addChild(tabBtn,2)

end

function taskDialogTab2:setTipsVisibleByIdx(isVisible,idx,num)
    if self==nil then
        do
            return 
        end
    end
    local tabBtnItem = self.allTabs[idx]
    local temTabBtnItem=tolua.cast(tabBtnItem,"CCNode")
    local tipSp=temTabBtnItem:getChildByTag(10)
    if tipSp~=nil then
		if tipSp:isVisible()~=isVisible then
	        tipSp:setVisible(isVisible)
		end
		if tipSp:isVisible()==true then
			local tipNumLabel=tolua.cast(tipSp:getChildByTag(11),"CCLabelTTF")
		    if tipNumLabel~=nil then
				if num and tipNumLabel:getString()~=tostring(num) then
					tipNumLabel:setString(num)
					local iconWidth=36
					if tipNumLabel:getContentSize().width+10>iconWidth then
						iconWidth=tipNumLabel:getContentSize().width+10
					end
					tipSp:setContentSize(CCSizeMake(iconWidth,36))
					tipNumLabel:setPosition(getCenterPoint(tipSp))
				end
		    end
		end
    end
end


function taskDialogTab2:init(layerNum,parentDialog)
    self.layerNum=layerNum
    self.parentDialog=parentDialog
    self.bgLayer=CCLayer:create()
    -- self:initTableView()

    local isShowNew=taskVoApi:isShowNew()
    if isShowNew==true then
    	-- 日常任务2016版图片
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/daily_task_image_2016.plist")
	   	-- 远征军
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionIcon.plist")
	    -- 异星武器
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienWeapon/alienWeaponImage1.plist")
	    -- 附近人plist里面的叛军icon
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/near_search_image.plist")
    else
	    self:resetTab()
    end
    self:doUserHandler()

    return self.bgLayer
end

--设置对话框里的tableView
function taskDialogTab2:initTableView(height,posY)
	self.timeTab={}

	local tvHeight=height or 230
	local hPos=posY or 30
    local function callBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-tvHeight-37),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(25,hPos))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.urgentTab==nil then
		self.urgentTab=self.timeTab
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function taskDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if self.showTasks and SizeOfTable(self.showTasks)>0 then
			self.tvNum=SizeOfTable(self.showTasks)
		end
		local num = 3
		if G_VisibleSizeHeight<1136 then
			num = 2
		end
		return (self.tvNum+num)
	elseif fn=="tableCellSizeForIndex" then
	    local tmpSize
	    if self.expandIdx["k"..idx]~=nil then
			tmpSize=CCSizeMake(600,self.expandHeight)
		else
			tmpSize=CCSizeMake(600,self.normalHeight)
		end
	    return tmpSize
	elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if idx < self.tvNum then
			self:loadCCTableViewCell(cell,idx,self.refresh)
		end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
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
function taskDialogTab2:loadCCTableViewCell(cell,idx,refresh)

	-- cell是否展开
	local expanded=false
	if self.expandIdx["k"..idx]==nil then
	    expanded=false
	else
	    expanded=true
	end
	if expanded then
	    cell:setContentSize(CCSizeMake(600, self.expandHeight))
	else
	    cell:setContentSize(CCSizeMake(600, self.normalHeight))
	end

	-- local showTasks
	-- showTasks=taskVoApi:getDailyTypeTab(self.selectedTabIndex+1)

	-- if showTasks==nil or SizeOfTable(showTasks)==0 then
	-- 	do return cell end
	-- end
	
	local task = self.showTasks[tonumber(idx)+1]
	local taskVo = taskVoApi:getTaskFromCfg(task.sid,true)

	-- 是否显示2016版日常任务
	local isShowNew=taskVoApi:isShowNew()
	local playerLv=playerVoApi:getPlayerLevel()
	local needLv
	local isUnlock=true -- 玩家等级是否达到任务解锁限制
    if isShowNew==true then
    	if taskVo and taskVo.needLv then
    		needLv=taskVo.needLv
			if playerLv<needLv then
				isUnlock=false
			end
		end
	end

    local function cellClick(hd,fn,idx)
    	if isShowNew==true and isUnlock~=true then
    		do return end
    	end
    	self:cellClick(idx)
    end
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),cellClick)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50, 118))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setTag(1000+idx)
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
	backSprie:setPosition(ccp(0,cell:getContentSize().height-backSprie:getContentSize().height))
    cell:addChild(backSprie,1)

    local textSize=G_textSize
    local fontPosX = 20
    local fontPosY = 10
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
    	textSize=20
    	fontPosY = 13
    	fontPosY=fontPosY-10
    end
    local taskNameStr=taskVoApi:getTaskInfoById(taskVo.sid,true,true)
	local taskName=GetTTFLabelWrap(taskNameStr,textSize,CCSizeMake(backSprie:getContentSize().width-240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	taskName:setAnchorPoint(ccp(0,1))
	taskName:setPosition(fontPosX,backSprie:getContentSize().height-fontPosY-5)
	backSprie:addChild(taskName,1)
	if taskVo.isUrgency==1 then
		taskName:setColor(G_notOwnedColor)
	else
		-- taskName:setColor(G_ColorWhite)
	end

	if task.isReward==1 then
	elseif taskVo.isUrgency==1 then
		-- 紧急任务倒计时
		local endTime=task.ts
		local countDown=endTime-base.serverTime
		if countDown>0 then
			local tStr=G_getTimeStr(countDown)
			local countDownLb=GetTTFLabel(tStr,G_textSize)
	        countDownLb:setColor(G_notOwnedColor)
			countDownLb:setAnchorPoint(ccp(1,1))
			countDownLb:setPosition(backSprie:getContentSize().width-20,115)
			backSprie:addChild(countDownLb,1)

			table.insert(self.timeTab,{sid=task.sid,et=endTime,timeLabel=countDownLb})
		end
	end
	
	local btnPosX = 0
	local schedule
	if isUnlock==true then
		if isShowNew==true then
			local acPoint=0
			local dCfg=taskVoApi:getTaskFromCfg(taskVo.sid,true)
			if dCfg and dCfg.point then
				acPoint=dCfg.point
			end
			local activeLb=GetTTFLabelWrap(getlocal("daily_task_active_point",{"+"..acPoint}),textSize,CCSizeMake(240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			activeLb:setAnchorPoint(ccp(0,0.5))
			activeLb:setPosition(ccp(fontPosX,59))
			backSprie:addChild(activeLb,1)
			activeLb:setColor(G_textColor2)
		end
		if task.isReward==1 then
			schedule=GetTTFLabelWrap(getlocal("hadCompleted"),textSize,CCSizeMake(backSprie:getContentSize().width-240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
			schedule:setAnchorPoint(ccp(0,0))
			schedule:setPosition(fontPosX,fontPosY+5)
			schedule:setColor(G_ownedColor)
			backSprie:addChild(schedule,1)

			local finishPic = "IconCheck.png"
			if isShowNew==true then
				finishPic = "daily_active_reward_ok.png"
			end
			local finishedSp=CCSprite:createWithSpriteFrameName(finishPic)
	        finishedSp:setPosition(ccp(backSprie:getContentSize().width-80,backSprie:getContentSize().height/2))
	        backSprie:addChild(finishedSp,1)
		elseif taskVoApi:isCompletedTask(task.sid,true) then
			schedule=GetTTFLabelWrap(getlocal("hadCompleted"),textSize,CCSizeMake(backSprie:getContentSize().width-240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
			schedule:setAnchorPoint(ccp(0,0))
			schedule:setPosition(fontPosX,fontPosY+5)
			schedule:setColor(G_ownedColor)
			backSprie:addChild(schedule,1)
			
	        local function rewardHandler(tag,object)
	            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	                if G_checkClickEnable()==false then
	                    do
	                        return
	                    end
	                else
	                    base.setWaitTime=G_getCurDeviceMillTime()
	                end
	                PlayEffect(audioCfg.mouseClick)
					local sid=task.sid
					local point=taskVoApi:getAddAlliancePoint(sid)
					local function finishDailytask()
	                    local function dailytaskFinishHandler(fn,data)
	                    	local urgencyTab=taskVoApi:getUrgencyTasks()
							local ret,sData=base:checkServerData(data)
	                		if ret==true then
	                			local isShowAddPoint=false
	                			if point and point>0 and allianceVoApi:isHasAlliance()==true then
			        				if sData.data.rais and sData.data.rais==1 then
			        					taskVoApi:addAlliancePoint(sid)
			        					isShowAddPoint=true
			        				elseif sData.data.rais and sData.data.rais==-1 then
			        					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("reward_alliance_point_max"),nil,self.layerNum+1)
			        				end
			        			end
								
								local awardTab = taskVoApi:getAwardStr(sid,true,isShowAddPoint,nil,true)
								self:refresh()
								self:showUrgentTask(urgencyTab)
								if isShowNew==true and awardTab and SizeOfTable(awardTab)>0 then
									for k,v in pairs(awardTab) do
										if v.type~="u" then
											G_addPlayerAward(v.type,v.key,v.id,v.num,false,true)
										end
									end
								end
							end
						end
						local taskid="s"..tostring(sid)
						if isShowNew==true then
							socketHelper:dailytaskRewardTask(taskid,dailytaskFinishHandler)
						else
							socketHelper:dailytaskFinishNew(taskid,dailytaskFinishHandler)
						end
					end
					
		            if point and point>0 and allianceVoApi:isHasAlliance()==false then
		            	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),finishDailytask,getlocal("dialog_title_prompt"),getlocal("reward_no_alliance_point"),nil,self.layerNum+1)
		            else
		            	finishDailytask()
		            end
	            end
	        end
		    local menuItemAward=GetButtonItem("newUI_reward_btn.png","newUI_reward_btn_down.png","newUI_reward_btn_down.png",rewardHandler,task.sid,nil,0)
		    menuItemAward:setScale(0.75)
		    -- self:iconFlicker(menuItemAward)
			local menuAward=CCMenu:createWithItem(menuItemAward)
	        menuAward:setAnchorPoint(ccp(0,0))
	        menuAward:setPosition(ccp(backSprie:getContentSize().width-menuItemAward:getContentSize().width*3/8-20,backSprie:getContentSize().height/2))
		    menuAward:setTouchPriority(-(self.layerNum-1)*20-3)
		    backSprie:addChild(menuAward,1)
		    btnPosX = menuAward:getPositionX()
		else
			schedule=GetTTFLabelWrap(getlocal(taskVo.schedule,{task.num,task.cNum}),textSize,CCSizeMake(backSprie:getContentSize().width-240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
			schedule:setAnchorPoint(ccp(0,0))
			schedule:setPosition(fontPosX,fontPosY+5)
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
	                self.goToTaskId = task.sid
	                G_taskJumpTo(taskVo,self.parentDialog)
	            end
	        end
		    local gotoItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",gotoHandler,task.sid,getlocal("activity_heartOfIron_goto"),25+5)
		    gotoItem:setScale(0.75)
			local gotoMenu=CCMenu:createWithItem(gotoItem)
	        gotoMenu:setAnchorPoint(ccp(0,0))
	        gotoMenu:setPosition(ccp(backSprie:getContentSize().width-gotoItem:getContentSize().width*3/8-20,backSprie:getContentSize().height/2))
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
				local taskVo = taskVoApi:getTaskFromCfg(tag,true)
				local task = taskVoApi:getTaskBySid(tag,true)
				local awardTab = taskVoApi:getAwardBySid(tag,true)
				local scheduleStr=""
				if task.isReward==1 or taskVoApi:isCompletedTask(tag,true) then
					scheduleStr=getlocal("hadCompleted")
				else
					scheduleStr=getlocal(taskVo.schedule,{task.num,task.cNum})
				end
	            local capInSet1 = CCRect(130, 50, 1, 1)

	            local taskDescStr=taskVoApi:getTaskInfoById(taskVo.sid,false,true)--true:name,false:desc
				smallDialog:showTaskDialog("TankInforPanel.png",CCSizeMake(500,600),CCRect(0, 0, 400, 350),capInSet1,true,4,{getlocal("award")," ",scheduleStr," ",taskDescStr},25,awardTab,nil,nil,true)
	        end
	    end
	    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,(1000+idx),nil,0)
	    local menuDesc=CCMenu:createWithItem(menuItemDesc)
	    menuDesc:setAnchorPoint(ccp(0,0))
	    menuDesc:setPosition(ccp(backSprie:getContentSize().width-menuItemDesc:getContentSize().width-113,backSprie:getContentSize().height/2))
	    menuDesc:setTouchPriority(-(self.layerNum-1)*20-3)
	    backSprie:addChild(menuDesc,1)
	    if expanded==true then --显示展开信息
		    local function touchHander()
		    end
		    local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),touchHander)
		    exBg:setAnchorPoint(ccp(0,0))
		    exBg:setContentSize(CCSize(self.bgLayer:getContentSize().width-60,self.taskDetailHeight))
		    local heightDiff = cell:getContentSize().height-backSprie:getContentSize().height-exBg:getContentSize().height
		   	exBg:setPosition(ccp(5,heightDiff+5))
		    exBg:setTag(2)
		    cell:addChild(exBg)
			self:exbgCellForId(task,taskVo,exBg)
		end
	else
		local levelLimitStr=getlocal("daily_task_level_limit",{needLv})
		local function maskClickHandler()
			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
	            PlayEffect(audioCfg.mouseClick)
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),levelLimitStr,30)
			end
		end
		local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),maskClickHandler)
		maskSp:setTouchPriority(-(self.layerNum-1)*20-2)
		maskSp:setIsSallow(true)
		maskSp:setContentSize(CCSizeMake(backSprie:getContentSize().width,backSprie:getContentSize().height))
		maskSp:setOpacity(100)
		maskSp:setAnchorPoint(ccp(0.5,0.5))
		maskSp:setPosition(getCenterPoint(backSprie))
		backSprie:addChild(maskSp,11)

		local levelLimitLb=GetTTFLabelWrap(levelLimitStr,textSize,CCSizeMake(backSprie:getContentSize().width-240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		levelLimitLb:setAnchorPoint(ccp(0.5,0.5))
		levelLimitLb:setPosition(maskSp:getPositionX(),maskSp:getPositionY()-20)
		maskSp:addChild(levelLimitLb,1)
		levelLimitLb:setColor(G_notOwnedColor)
	end
end

-- 重置tableview展开的cell
function taskDialogTab2:resetExpandIdx()
	if self.expandIdx then
		for k,v in pairs(self.expandIdx) do
			self.expandIdx[k] = nil
		end
	end
end

--点击了cell或cell上某个按钮
function taskDialogTab2:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
        end
    end
end

-- 展开之后显示内容
function taskDialogTab2:exbgCellForId(task,taskVo,parent)

	-- 任务icon
	local taskIcon
	local pic=taskVo.style
	local startIndex,endIndex=string.find(pic,"^rank(%d+).png$")
	local posX = 20
	local posY = 20
	local iconScale = 1
	local iconSize = 65
	if startIndex~=nil and endIndex~=nil then
		taskIcon = GetBgIcon(pic)
	else
		taskIcon = CCSprite:createWithSpriteFrameName(pic)
	end
	iconScale = iconSize/taskIcon:getContentSize().width
	taskIcon:setScale(iconScale)
    taskIcon:setAnchorPoint(ccp(0,0.5))
  	taskIcon:setPosition(ccp(posX,parent:getContentSize().height-posY-iconSize/2))
    parent:addChild(taskIcon,2)

    -- 日常任务有两个icon需要加背景
    if pic=="main_ui_lottery.png" or pic=="mainBtnItems.png" or pic=="superEquip_build.png" or pic=="near_icon_rebel.png" then
    	local iconBg = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    	iconBg:setScale(iconSize/iconBg:getContentSize().width)
    	iconBg:setAnchorPoint(ccp(0.5,0.5))
    	iconBg:setPosition(ccp(posX+taskIcon:getContentSize().width*iconScale/2,parent:getContentSize().height-posY-iconSize/2))
    	parent:addChild(iconBg,1)
    end

    local textSize = G_textSize
    local taskDescStr=taskVoApi:getTaskInfoById(taskVo.sid,false,true)
    -- 任务说明文字
    local descLable = GetTTFLabelWrap(taskDescStr,textSize,CCSize(parent:getContentSize().width-135,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLable:setAnchorPoint(ccp(0,0.5))
    descLable:setPosition(ccp(taskIcon:getPositionX()+iconSize+20,taskIcon:getPositionY()+2))
	parent:addChild(descLable,1)
	descLable:setColor(G_textColor2)

	local function nilFunc()
	end
	-- 分割线
	local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_line.png",CCRect(12,5,1,1),nilFunc)

	lineSp:setContentSize(CCSizeMake(parent:getContentSize().width-20,11))
	lineSp:setAnchorPoint(ccp(0.5,0.5))
	lineSp:setPosition(ccp(parent:getContentSize().width/2,taskIcon:getPositionY()-iconSize/2-20))
	parent:addChild(lineSp,1)

	textSize = G_textSize
	-- 奖励文字
	local rewardLb = GetTTFLabel(getlocal("award"),textSize)
	rewardLb:setAnchorPoint(ccp(0,0.5))
	rewardLb:setPosition(ccp(posX,lineSp:getPositionY()-lineSp:getContentSize().height-10))
	parent:addChild(rewardLb,1)

	textSize = G_textSize
	-- 显示奖励
	local awardTab = taskVoApi:getAwardBySid(tonumber(task.sid),true)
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
            -- 奖励名称
			local nameLable = GetTTFLabelWrap(v.name,textSize,CCSize(6.5*textSize,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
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

function taskDialogTab2:showUrgentTask(urgencyTab)
	local urgencyNewTab=taskVoApi:getUrgencyTasks()
	if urgencyTab and urgencyNewTab then
		local oldNum=SizeOfTable(urgencyTab)
		local newNum=SizeOfTable(urgencyNewTab)
		if oldNum<newNum then
			for k,v in pairs(urgencyNewTab) do
				if v and v.sid then
					local newSid=v.sid
					local isHasSid=false
					for m,n in pairs(urgencyTab) do
						if n and n.sid then
							if newSid==n.sid then
								isHasSid=true
							end
						end
					end
					if isHasSid==false then
						local function jumpTo()
					    	self:tabClick(1)
						end
						local cfg=taskVoApi:getTaskFromCfg(newSid,true)
						local item={pic=cfg.style,name=cfg.name,desc=cfg.detailDesc}
					    smallDialog:showUrgentTaskDialog("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("urgent_task"),getlocal("alliance_list_check_info"),nil,jumpTo,nil,nil,item)
					end
				end
			end
		end
	end
end

--用户处理特殊需求,没有可以不写此方法
function taskDialogTab2:doUserHandler()
	self:updateShowTasks()
	local isShowNew=taskVoApi:isShowNew()
    if isShowNew==true then
    	if self.extraRewardBg==nil then
			local function touch()
			end
			self.extraRewardBg=LuaCCSprite:createWithSpriteFrameName("player_titleBg.jpg",touch)
			self.extraRewardBg:setAnchorPoint(ccp(0.5,1))
			self.extraRewardBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-213+50))
			self.extraRewardBg:setTouchPriority(-(self.layerNum-1)*20-1)
			self.bgLayer:addChild(self.extraRewardBg)

			local forbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
			forbidSp:setAnchorPoint(ccp(0.5,1))
			forbidSp:setContentSize(self.extraRewardBg:getContentSize())
			forbidSp:setPosition(self.extraRewardBg:getPosition())
			forbidSp:setTouchPriority(-(self.layerNum-1)*20-5)
			forbidSp:setVisible(false)
			self.bgLayer:addChild(forbidSp)
		end

    	if self and self.tv2 then
			self.tv2:reloadData()
		else
			self:initTableView2()
		end
    	if self and self.tv then
			self.tv:reloadData()
		else
			-- self:initTableView(325,160)
			self:initTableView(325+45,40)
		end
    else
		local extraTask=taskVoApi:getExtraTab(self.selectedTabIndex+1)
		if extraTask==nil then
			do return end
		end
		local finishNum=extraTask.num or 0
		local totalNum=extraTask.cNum
		if totalNum==nil then
			do return end
		end
		local isFinish=false
		if finishNum>=totalNum then
			isFinish=true
		end
		local isReward=extraTask.isReward
		if self.extraRewardBg==nil then
			
			local function touch()
			end
			self.extraRewardBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),touch)
			self.extraRewardBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50,200))
		    self.extraRewardBg:setIsSallow(true)
			self.extraRewardBg:setTouchPriority(-(self.layerNum-1)*20-1)
			self.extraRewardBg:ignoreAnchorPointForPosition(false)
			self.extraRewardBg:setAnchorPoint(ccp(0.5,1))
			self.extraRewardBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-213))
			self.bgLayer:addChild(self.extraRewardBg,1)
		    
		    local titleBgSp=CCSprite:createWithSpriteFrameName("newUI_task_title_bg.png")
	        titleBgSp:ignoreAnchorPointForPosition(false)
	        titleBgSp:setAnchorPoint(ccp(0.5,1))
			titleBgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.extraRewardBg:getPositionY()-self.extraRewardBg:getContentSize().height))
			self.bgLayer:addChild(titleBgSp,1)

			local fontSize = G_textSize
			if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage~="tw" then
				fontSize = 25
			end
			local typeLabel=GetTTFLabel(getlocal("task")..getlocal("task_list"),fontSize)
			typeLabel:setAnchorPoint(ccp(0.5,0.5))
			typeLabel:setPosition(ccp(titleBgSp:getContentSize().width/2,titleBgSp:getContentSize().height/2))
			titleBgSp:addChild(typeLabel,1)

		    fontSize = G_textSize
		    local fontPosY = 15
	        if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="de"  or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="end" then
	            fontSize = 18
	            fontPosY = 5
			elseif G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage~="ja" then
				fontSize = 22
				fontPosY = 5
			end
			local extraDesc=getlocal("dailyTask_extra_desc")
			local descLb=GetTTFLabelWrap(extraDesc,fontSize,CCSizeMake(self.extraRewardBg:getContentSize().width-170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			descLb:setAnchorPoint(ccp(0,1))
			descLb:setPosition(20,self.extraRewardBg:getContentSize().height-fontPosY)
			-- local lbHeight=descLb:getContentSize().height
			-- if lbHeight>30 and lbHeight<85 then
			-- 	descLb=GetTTFLabelWrap(extraDesc,25,CCSizeMake(self.extraRewardBg:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			-- 	descLb:setAnchorPoint(ccp(0,1))
			-- 	descLb:setPosition(15,self.extraRewardBg:getContentSize().height-7)
			-- end
			self.extraRewardBg:addChild(descLb,1)
			
			local percentStr=finishNum.."/"..totalNum
			local per = tonumber(finishNum)/tonumber(totalNum) * 100
			AddProgramTimer(self.extraRewardBg,ccp(215,self.extraRewardBg:getContentSize().height-72),11,12,percentStr,"newUI_task_time_bg.png","newUI_task_time_bar.png",13,1,1,nil,nil,nil,true)
		    local timerSpriteLv = self.extraRewardBg:getChildByTag(11)
		    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
		    timerSpriteLv:setPercentage(per)
			tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF"):setString(percentStr)

		    local function extraRewardHandler(tag,object)
	            if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
	            PlayEffect(audioCfg.mouseClick)

	            local extraTask1=taskVoApi:getExtraTab(self.selectedTabIndex+1)
	            local tSid=extraTask1.sid
	            local point=taskVoApi:getAddAlliancePoint(tSid)
	            local function finishDailytask()
		            local function dailytaskFinishHandler(fn,data)
		            	local urgencyTab=taskVoApi:getUrgencyTasks()
						local ret,sData=base:checkServerData(data)
		        		if ret==true then
		        			local isShowAddPoint=false
		        			if point and point>0 and allianceVoApi:isHasAlliance()==true then
		        				if sData.data.rais and sData.data.rais==1 then
		        					taskVoApi:addAlliancePoint(tSid)
		        					isShowAddPoint=true
		        				elseif sData.data.rais and sData.data.rais==-1 then
		        					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("reward_alliance_point_max"),nil,self.layerNum+1)
		        				end
		        			end

				            taskVoApi:getAwardStr(tSid,true,isShowAddPoint)
							self:refresh()
							self:showUrgentTask(urgencyTab)
						end

					end
					local taskid="s"..tostring(tSid)
					socketHelper:dailytaskFinishNew(taskid,dailytaskFinishHandler)
				end
	            
	            if point and point>0 and allianceVoApi:isHasAlliance()==false  then
	            	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),finishDailytask,getlocal("dialog_title_prompt"),getlocal("reward_no_alliance_point"),nil,self.layerNum+1)
	            else
	            	finishDailytask()
	            end
	        end
		    self.extraRewardBtn=GetButtonItem("newUI_reward_btn.png","newUI_reward_btn_down.png","newUI_reward_btn_down.png",extraRewardHandler,nil,nil,0)
		    self.extraRewardBtn:setScale(0.75)
		    -- self:iconFlicker(self.extraRewardBtn)
		    local extraRewardMenu=CCMenu:createWithItem(self.extraRewardBtn)
	        extraRewardMenu:setPosition(ccp(self.extraRewardBg:getContentSize().width - 82,self.extraRewardBg:getContentSize().height-50))
		    extraRewardMenu:setTouchPriority(-(self.layerNum-1)*20-5)
		    self.extraRewardBg:addChild(extraRewardMenu,1)

		    self.finishSp=CCSprite:createWithSpriteFrameName("IconCheck.png")
	        self.finishSp:setAnchorPoint(ccp(0,0.5))
	        self.finishSp:setPosition(ccp(self.extraRewardBg:getContentSize().width - 80,self.extraRewardBg:getContentSize().height/2))
	        self.extraRewardBg:addChild(self.finishSp,1)

		end

		-- 显示奖励图标
		if self.extraRewardBg then
			local awardBg = tolua.cast(self.extraRewardBg:getChildByTag(10010),"CCSprite")
	   		if awardBg~=nil then
	   			awardBg:removeFromParentAndCleanup(true)
	   			awardBg = nil
	   		end
	   		local function nilFunc( ... )
	        end
	        awardBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),nilFunc)
			awardBg:setContentSize(CCSizeMake(self.extraRewardBg:getContentSize().width,100))
			awardBg:setAnchorPoint(ccp(0,0))
			awardBg:setPosition(ccp(0,0))
			awardBg:setTag(10010)
			awardBg:setOpacity(0)
			self.extraRewardBg:addChild(awardBg,1)
			local exSid=extraTask.sid
	        -- 显示奖励
			local awardTab = taskVoApi:getAwardBySid(exSid,true)
			local iconSize = 80
		    local iconPosY = 20
			for k,v in pairs(awardTab) do
				if v and v.pic and v.name and v.num then
					local width = 20+(k-1)*100
					local icon = G_getItemIcon(v,iconSize,true,self.layerNum+1,nil,nil,nil,nil,nil,true,nil,18)
					icon:setTouchPriority(-(self.layerNum-1)*20-5)
			        icon:setAnchorPoint(ccp(0,0))
			      	icon:setPosition(ccp(width,iconPosY))
					awardBg:addChild(icon,1)
				end
			end
		end

		if self and self.tv then
			self.tv:removeFromParentAndCleanup(true)
			self.tv=nil
		end
		-- self:initTableView(325,160)
		self:initTableView(325+128,30.5)

		if self.extraRewardBg then
			local percentStr=finishNum.."/"..totalNum
			local per = tonumber(finishNum)/tonumber(totalNum) * 100
			local timerSpriteLv = self.extraRewardBg:getChildByTag(11)
		    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
		    timerSpriteLv:setPercentage(per)
			tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF"):setString(percentStr)
		end

		if self.extraRewardBtn then
			if isReward==0 and isFinish==true then
				self.extraRewardBtn:setEnabled(true)
				-- self.extraRewardBtn:setVisible(true)
			else
				self.extraRewardBtn:setEnabled(false)
				-- self.extraRewardBtn:setVisible(false)
			end
		end
		if self.finishSp then
			if isReward==1 then
				self.finishSp:setVisible(true)
			else
				self.finishSp:setVisible(false)
			end
		end

		for i=1,4 do
			self:setTipsVisibleByIdx(false,i,0)
		end
		local dailyTypeTab=taskVoApi:getDailyTypeTab()
		for k,v in pairs(dailyTypeTab) do
			if v and SizeOfTable(v)>0 then
				local num=taskVoApi:getDailyFinishNum(k)
				if num and num>0 then
					self:setTipsVisibleByIdx(true,k,num)
				end
			end
		end
	end
end

function taskDialogTab2:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            -- 重置tableview展开的cell
            self:resetExpandIdx()
        else
            v:setEnabled(true)
        end
    end

    self:doUserHandler()
end

--刷新板子
function taskDialogTab2:refresh()
	if self==nil or self.tv==nil then
		do return end
	end
	-- self.tv:reloadData()
	self:doUserHandler()
end

function taskDialogTab2:tick()
	if self and self.timeTab and SizeOfTable(self.timeTab)>0 then
		for k,v in pairs(self.timeTab) do
			local sid=v.sid
			local endTime=v.et
			local countDown=endTime-base.serverTime
			if countDown>0 then
				local tStr=G_getTimeStr(countDown)
				local lb=tolua.cast(v.timeLabel,"CCLabelTTF")
				if lb~=nil then
					lb:setString(tStr)
				end
			else
				taskVoApi:removeDailyTask(sid,self.selectedTabIndex+1)
				self:doUserHandler()
			end
		end
	end
end

function taskDialogTab2:iconFlicker(icon)
	if newGuidMgr:isNewGuiding() then
		do return end
	end
	
	local pzFrameName="RotatingEffect1.png"
	local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
	local m_iconScaleX,m_iconScaleY=166/metalSp:getContentSize().width,74/metalSp:getContentSize().height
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

function taskDialogTab2:updateShowTasks()
	self.showTasks={}
	local isShowNew=taskVoApi:isShowNew()
	if isShowNew==true then
		local taskTb={}
		local dailyTasks=taskVoApi:getDailyTasks()
		for k,v in pairs(dailyTasks) do
			local task,isNewDailyCfg=taskVoApi:getTaskFromCfg(v.sid,true)
			if isNewDailyCfg==true then
				local isSwitchOpen,isLvReached=true,true
				if task.switch and type(task.switch)=="string" then
					local arr=Split(task.switch,",")
					if arr and SizeOfTable(arr)>0 then
						for m,n in pairs(arr) do
							if base[n] and base[n]~=1 then
								isSwitchOpen=false
							end
						end
					else
						if base[task.switch] and base[task.switch]==1 then
							isSwitchOpen=true
						end
					end
				end
				-- if task.needLv then
				-- 	isLvReached=false
				-- 	local playerLv=playerVoApi:getPlayerLevel()
				-- 	if playerLv>=task.needLv then
				-- 		isLvReached=true
				-- 	end
				-- end
				if isSwitchOpen==true and isLvReached==true then
					table.insert(taskTb,v)
				end
			else
				table.insert(taskTb,v)
			end
		end
		self.showTasks=taskTb
		taskVoApi:dailyTaskSort(self.showTasks)
	else
		self.showTasks=taskVoApi:getDailyTypeTab(self.selectedTabIndex+1)
	end
end

--设置对话框里的tableView
function taskDialogTab2:initTableView2()
	if self.extraRewardBg then
	    local function callBack(...)
			return self:eventHandler2(...)
	    end
	    local hd= LuaEventHandler:createHandler(callBack)
		self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.extraRewardBg:getContentSize().width,self.extraRewardBg:getContentSize().height-10),nil)
	    self.extraRewardBg:setTouchPriority(-(self.layerNum-1)*20-1)
	    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	    self.tv2:setPosition(ccp(0,5))
	    self.extraRewardBg:addChild(self.tv2)
	    self.tv2:setMaxDisToBottomOrTop(0)
    end
end

function taskDialogTab2:eventHandler2(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return 1
	elseif fn=="tableCellSizeForIndex" then
		if self.extraRewardBg==nil then
			do return end
		end
	    local tmpSize
		tmpSize=CCSizeMake(self.extraRewardBg:getContentSize().width,self.extraRewardBg:getContentSize().height-10)
	    return tmpSize
	elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        if self.extraRewardBg==nil then
			do return cell end
		end

		local bgWidth=self.extraRewardBg:getContentSize().width
		local bgHeight=self.extraRewardBg:getContentSize().height
		local pox1,poy1=20,bgHeight/2
		local barWidth=530

	 	local barBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("daily_active_bar_bg.png",CCRect(),function()end)
	    barBgSp:setContentSize(CCSizeMake(barWidth+6,barBgSp:getContentSize().height))
	    barBgSp:setPosition(ccp(self.extraRewardBg:getContentSize().width/2-20,poy1))
	    cell:addChild(barBgSp)

		local nodeNum=6
		local acPoint=taskVoApi:getAcPoint()
		local maxPoint=dailyTaskCfg2.maxPoint
	    --排坑，加个计算进度的方法
	    local function gerNexNum(i)
	    	if i<1 then
	    		return 0
	    	end
	    	local pointNum=0
	    	local sid=i+2000
			local pointNum=maxPoint/nodeNum*i
			local rCfg=taskVoApi:getTaskFromCfg(sid,false,true)
			if rCfg and rCfg.require and rCfg.require[1] then
				pointNum=rCfg.require[1]
			end
	    	return pointNum
	    end

	    local function getPer()
	    	local pW=100/nodeNum
	    	local per=0
	    	for i=1,nodeNum do
	    		local preNum=gerNexNum(i-1)
				local curNum=gerNexNum(i)
				
				if acPoint>=curNum then
					per=per+pW
				else
					per=per+(acPoint-preNum)/(curNum-preNum)*pW
					return per
				end
			end
	    	return per
	    end

		local percentStr=""
		local per=getPer()
		AddProgramTimer(cell,ccp(self.extraRewardBg:getContentSize().width/2-20,poy1),11,12,percentStr,"daily_active_bar_bg.png","daily_active_bar.png",13,1,1,nil,nil,1)
	    local timerSpriteLv=cell:getChildByTag(11)
	    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
	    timerSpriteLv:setPercentage(per)
	    local timerSpriteBg=cell:getChildByTag(13)
	    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")
	    local scalex=barWidth/timerSpriteLv:getContentSize().width
	    timerSpriteBg:setVisible(false)
	    timerSpriteLv:setScaleX(scalex)

	    local tdtSize=G_textSize
        if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
            tdtSize=16
        end
		local descLb=GetTTFLabelWrap(getlocal("daily_task_point_desc"),tdtSize,CCSizeMake(barWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		descLb:setAnchorPoint(ccp(0.5,0.5))
		descLb:setPosition(ccp(self.extraRewardBg:getContentSize().width/2,poy1-80))
		cell:addChild(descLb,2)
		-- descLb:setColor(G_ColorWhite)
		local todayAcPointLb
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			todayAcPointLb=GetTTFLabel(getlocal("daily_task_today_point"),G_textSize)
		else
			todayAcPointLb=GetTTFLabelWrap(getlocal("daily_task_today_point"),G_textSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
		end
		todayAcPointLb:setAnchorPoint(ccp(0,0.5))
		todayAcPointLb:setPosition(ccp(pox1,bgHeight-35))
		cell:addChild(todayAcPointLb,2)
		todayAcPointLb:setColor(G_ColorYellowPro)

		local acSp=CCSprite:createWithSpriteFrameName("daily_active_num_bg.png")
		acSp:setPosition(ccp(pox1+todayAcPointLb:getContentSize().width+35,bgHeight-35))
		acSp:setScale(1.2)
		cell:addChild(acSp,2)

		local acPointLb=GetBMLabel(acPoint,G_FontAlliance,25)
		acPointLb:setPosition(ccp(acSp:getContentSize().width/2,acSp:getContentSize().height/2))
		acSp:addChild(acPointLb,2)
		acPointLb:setScale(0.2)
		
		for i=1,nodeNum do
			local sid=i+2000
			local pointNum=maxPoint/nodeNum*i
			local rCfg=taskVoApi:getTaskFromCfg(sid,false,true)
			if rCfg and rCfg.require and rCfg.require[1] then
				pointNum=rCfg.require[1]
			end
			local spacex=barWidth/nodeNum
			local px,py=self.extraRewardBg:getContentSize().width/2-20-265+i*spacex,poy1+5
			if i<nodeNum then
				px = px - 15
			end
			local numLb=GetBMLabel(pointNum,G_FontAlliance,25)
			numLb:setPosition(ccp(px,py-55))
			cell:addChild(numLb,4)
			numLb:setScale(0.23)

			local function clickBoxHandler( ... )
				if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
	            PlayEffect(audioCfg.mouseClick)
				local function rewardPointCallback( ... )
					self:refresh()
				end
				taskVoApi:taskRewardSmallDialog(i,self.layerNum+1,rewardPointCallback)
			end
			local boxStr="daily_active_box_"..(i-1)..".png"
			if i==1 then
				boxStr="daily_active_box_1.png"
			end
			local boxSp=LuaCCSprite:createWithSpriteFrameName(boxStr,clickBoxHandler)
			boxSp:setTouchPriority(-(self.layerNum-1)*20-6)
			boxSp:setPosition(ccp(px,py))
			cell:addChild(boxSp,3)

			-- 是否已经领取过
			local isReward=taskVoApi:acPointIsReward(i)
			-- 已经领取过的对号
			if isReward==true then
				local hasGetSp = CCSprite:createWithSpriteFrameName("daily_active_reward_ok.png")
				hasGetSp:setPosition(ccp(boxSp:getContentSize().width-25,25))
				boxSp:addChild(hasGetSp,1)
			end
			
			if acPoint>=pointNum and isReward==false then
				
				local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
			    lightSp:setAnchorPoint(ccp(0.5,0.5))
			    lightSp:setPosition(ccp(px+3,py))
			    cell:addChild(lightSp,2)
			    -- 缩放
			    local lightScale = boxSp:getContentSize().width/lightSp:getContentSize().width
			    if i==nodeNum then
			    	lightScale = (boxSp:getContentSize().width+20)/lightSp:getContentSize().width
			    end
			    lightSp:setScale(lightScale)

			    local acRotate = CCRotateBy:create(1,90)
			    local acForever = CCRepeatForever:create(acRotate)
			    lightSp:runAction(acForever)

			    local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
			    lightSp1:setAnchorPoint(ccp(0.5,0.5))
			    lightSp1:setPosition(ccp(px+3,py))
			    cell:addChild(lightSp1,2)
			    lightSp1:setScale(boxSp:getContentSize().width/lightSp1:getContentSize().width)

			    local acRotate1 = CCRotateBy:create(1,-90)
			    local acForever1 = CCRepeatForever:create(acRotate1)
			    lightSp1:runAction(acForever1)

                local time = 0.1
		        local rotate1=CCRotateTo:create(time, 30)
		        local rotate2=CCRotateTo:create(time, -30)
		        local rotate3=CCRotateTo:create(time, 20)
		        local rotate4=CCRotateTo:create(time, -20)
		        local rotate5=CCRotateTo:create(time, 0)
		        local delay=CCDelayTime:create(1)
		        local acArr=CCArray:create()
		        acArr:addObject(rotate1)
		        acArr:addObject(rotate2)
		        acArr:addObject(rotate3)
		        acArr:addObject(rotate4)
		        acArr:addObject(rotate5)
		        acArr:addObject(delay)
		        local seq=CCSequence:create(acArr)
		        local repeatForever=CCRepeatForever:create(seq)
		        boxSp:runAction(repeatForever)
			end
		end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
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

function taskDialogTab2:dispose()
	self.layerNum=nil

	self.cancelBtn=nil
    self.refreshBtn=nil
	self.resetBtn=nil
	self.resetCountLabel=nil

	self.timeTab=nil
	self.urgentTab=nil

	self.expandIdx=nil -- 用于存储展开cell
	self.expandHeight = 421 -- 展开时，一个cell的高度 415
	self.taskDetailHeight = 285 -- 任务详细面板的高度 285
	self.normalHeight = 126 -- 关闭时，一个cell的高度
    self.tvNum = 0 -- tableview的cell数量

    self.showTasks = nil
	-- self.parent=nil
    --[[
	if taskVoApi:isShowNew()==true then

		
		CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/daily_task_image_2016.plist")
	    CCTextureCache:sharedTextureCache():removeTextureForKey("public/daily_task_image_2016.pvr.ccz")

	    if self.goToTaskId~=1012 and self.goToTaskId~=1013 then
		    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienWeapon/alienWeaponImage1.plist")
		    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/alienWeaponImage1.pvr.ccz")
		end

		if self.goToTaskId~=1014 then
			CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/expeditionIcon.plist")
		    CCTextureCache:sharedTextureCache():removeTextureForKey("public/expeditionIcon.pvr.ccz")
		end

		if self.goToTaskId~=1005 and self.goToTaskId~=1006 then
		end

	    if self.goToTaskId~=1015 then
		    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/near_search_image.plist")
		    CCTextureCache:sharedTextureCache():removeTextureForKey("public/near_search_image.pvr.ccz")
		end
	end
    --]]

    self.goToTaskId = nil
    self.tv=nil
    self.tv2=nil

	
end
