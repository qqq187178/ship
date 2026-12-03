acNationalday2018Task={}

function acNationalday2018Task:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.id=1
	nc.bgLayer=nil
	nc.parent=parent
	nc.tvH = 160
	return nc
end

function acNationalday2018Task:init(layerNum,id)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.id=id

	self.titleStr2=getlocal("activity_chunjiepansheng_day" .. self.id .. "_ver2")
	local num = acNationalday2018VoApi:getNumOfDay()
	if self.id+1>num then
		self.titleStr3=getlocal("activity_chunjiepansheng_day" .. 1 .. "_ver2")
	else
		self.titleStr3=getlocal("activity_chunjiepansheng_day" .. self.id+1 .. "_ver2")
	end
	if self.id-1==0 then
		self.titleStr1=getlocal("activity_chunjiepansheng_day" .. num .. "_ver2")
	else
		self.titleStr1=getlocal("activity_chunjiepansheng_day" .. self.id-1 .. "_ver2")
	end

	self.taskList=acNationalday2018VoApi:getDayOfTask(self.id)
	self.cellNum=SizeOfTable(self.taskList)
	
	
	self:initInfo()
	self:initTableView()

	return self.bgLayer
end

function acNationalday2018Task:initInfo()
	local strSize2 = G_getLS(25,21)
	local strSize3 = G_getLS(32,25)
	local infoLayer =LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png",CCRect(20, 20, 10, 10),function()end)
	infoLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 100))
	infoLayer:setAnchorPoint(ccp(0,0))
	infoLayer:setPosition(ccp(30,G_VisibleSizeHeight-260))
	self.bgLayer:addChild(infoLayer)
	infoLayer:setOpacity(0)

	local widTh=infoLayer:getContentSize().width/2
	local heiTh=infoLayer:getContentSize().height/2+10
	local titleTb={
		{str=self.titleStr1,lbSize=strSize2,pos=ccp(widTh-200,heiTh)},
		{str=self.titleStr2,lbSize=strSize3,pos=ccp(widTh,heiTh)},
		{str=self.titleStr3,lbSize=strSize2,pos=ccp(widTh+200,heiTh)}
				}

	for k,v in pairs(titleTb) do
		local titleLb=GetTTFLabel(v.str,v.lbSize)
		-- titleLb:setAnchorPoint(ccp(0.5,0.5))
		titleLb:setPosition(v.pos)
		infoLayer:addChild(titleLb,1)
		if k~=2 then
			titleLb:setColor(ccc3(182,156,111))
		end
	end
	

	local bgSp=CCSprite:createWithSpriteFrameName("groupSelf.png")
	bgSp:setPosition(ccp(widTh,heiTh));
	bgSp:setScaleY((32+20)/bgSp:getContentSize().height)
	bgSp:setScaleX(600/bgSp:getContentSize().width)
	infoLayer:addChild(bgSp)

	local taskLayer =LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png", CCRect(46, 39, 1, 1), function () end)
	taskLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 170))
	taskLayer:ignoreAnchorPointForPosition(false)
	taskLayer:setTouchPriority(-(self.layerNum-1)*20-6)
	taskLayer:setAnchorPoint(ccp(0,0))
	taskLayer:setPosition(ccp(30,G_VisibleSizeHeight-400))
	self.bgLayer:addChild(taskLayer)

	local taskLb=GetTTFLabelWrap(getlocal("ac_nationalday2018_lb7"),G_getLS(25,18),CCSizeMake(G_VisibleSizeWidth-300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    taskLb:setAnchorPoint(ccp(0.5,1))
	taskLb:setColor(G_ColorYellow)
	taskLb:setPosition(ccp(taskLayer:getContentSize().width/2,taskLayer:getContentSize().height-10))
	taskLayer:addChild(taskLb,1)

	local desTvH=taskLayer:getContentSize().height-10-taskLb:getContentSize().height-60
	local desStr = getlocal("activity_chunjiepansheng_taskdesTitle".. self.id .. "_ver2")
	local desTv, desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-240, 70),desStr,25,kCCTextAlignmentLeft)
    taskLayer:addChild(desTv)
    desTv:setPosition(ccp(15,desTvH))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-10)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(G_ColorGreen)

    local numTaskOfOver=acNationalday2018VoApi:getTaskProgress(self.id)
	local taskStr=numTaskOfOver .. "/" .. self.cellNum
	local progressStr=getlocal("ac_nationalday2018_lb8",{taskStr})

    local progressLb=GetTTFLabelWrap(progressStr,25,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    progressLb:setAnchorPoint(ccp(0,0.5))
	progressLb:setPosition(ccp(15,desTvH/2))
	taskLayer:addChild(progressLb)
	self.progressLb=progressLb

	local giftW=taskLayer:getContentSize().width-90
	local guangSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	guangSp1:setPosition(giftW,taskLayer:getContentSize().height/2)
	taskLayer:addChild(guangSp1)

	guangSp1:setScale(0.8)
	guangSp1:setVisible(false)
	self.guangSp1=guangSp1

	local function touchReward()
		if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
		
		local flag = acNationalday2018VoApi:isCanGetCurReward(self.id,self.cellNum)

		local reward = acNationalday2018VoApi:getDayOfTaskReward(self.id)
		local rewardItem=FormatItem(reward.r,true,true)

		if flag==2 then
			local function callback(fn,data)
	        	local ret,sData=base:checkServerData(data)
			        if self and self.bgLayer and ret==true and sData.data.nationalday2018 then
			            acNationalday2018VoApi:update(sData.data.nationalday2018)
			            FormatItem2(sData.data.nationalday2018.reward,true,true)

			            self.guangSp1:setVisible(false)
						self.guangSp1:stopAllActions()
			            self:refresh()
			            self:daDian(3)
			        end
			    end
				socketHelper:nationalday2018_jdreward(self.id,callback)
			return
		end
		
		acNationalday2018VoApi:showSmallDialog(true,true,self.layerNum+1,getlocal("activity_chunjiepansheng_canReward1"),"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem)
	end
	local rewardSp = LuaCCSprite:createWithSpriteFrameName("giftBox.png",touchReward)
	rewardSp:setTouchPriority(-(self.layerNum-1)*20-7)
	rewardSp:setPosition(giftW,taskLayer:getContentSize().height/2)
	taskLayer:addChild(rewardSp)
	rewardSp:setScale(0.8)


	local libaoLb=GetTTFLabelWrap("",28,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    libaoLb:setAnchorPoint(ccp(0.5,0.5))
	libaoLb:setColor(G_ColorGreen)
	libaoLb:setPosition(ccp(rewardSp:getContentSize().width/2,-5))
	rewardSp:addChild(libaoLb,2)
	self.libaoLb=libaoLb

	self:refreshLibaoLb()

end
function acNationalday2018Task:initTableView()
	local function callback( ... )
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callback)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-60,G_VisibleSizeHeight-490),nil)
    self.tv:setPosition(ccp(30,90))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local libaoLb=GetTTFLabelWrap(getlocal("ac_nationalday2018_lb2"),G_getLS(25,18),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    libaoLb:setAnchorPoint(ccp(0.5,0.5))
	libaoLb:setColor(G_ColorYellow)
	libaoLb:setPosition(ccp(G_VisibleSizeWidth*0.5,65))
	self.bgLayer:addChild(libaoLb,2)
end

function acNationalday2018Task:eventHandler(handler,fn,idx,cel)
  	if fn=="numberOfCellsInTableView" then
  		 return self.cellNum
  	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(G_VisibleSizeWidth-60,self.tvH)
		return  tmpSize
  	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		self:cellNotIdx0(cell,idx+1)

		return cell
  	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
  	elseif fn=="ccTouchMoved" then
		self.isMoved=true
  	elseif fn=="ccTouchEnded"  then
  	end
end

function acNationalday2018Task:cellNotIdx0(cell,index)
	local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png",CCRect(20, 20, 1, 1),function()end)
	backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, self.tvH-5))
	-- backSprie:ignoreAnchorPointForPosition(false)
	backSprie:setAnchorPoint(ccp(0,0))
	backSprie:setIsSallow(false)
	-- backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
	backSprie:setPosition(0,0)
	cell:addChild(backSprie,1)

	local bsH = backSprie:getContentSize().height
	local vo=acNationalday2018VoApi:getAcVo()
	local strSize2 = G_getLS(25,21)
	local strWidthSize2 = G_getLS(90,20)
	local lbWidthSize2 = CCSizeMake(G_getLS(140,250),0)
	local typeTb=self.taskList[index]
	local titleStr1
	local titleStr2
	local tkNum = acNationalday2018VoApi:getDayOfTk(self.id,index)[1]
	local lbSize=CCSizeMake(G_VisibleSizeWidth-100,0)
	if tkNum>typeTb.num then
		tkNum=typeTb.num
	end
	-- return 1:已结束 2:能领取 3:已领取 4:前往
	local flag,flag2 = acNationalday2018VoApi:getTaskState(self.id,index,typeTb.type,typeTb.limit)

	local curN=FormatNumber(tkNum)
	local maxN=FormatNumber(typeTb.num)
	-- 在api写一个方法，知道完成多少次了
	titleStr1=getlocal("activity_chunjiepansheng_" .. typeTb.type .. "_title",{curN,maxN})
	if flag==3 or flag2~=nil then
		titleStr1=getlocal("activity_chunjiepansheng_" .. typeTb.type .. "_title",{maxN,maxN})
	end
	local lbStarWidth=15
	local desSz = G_getLS(25,18)
	local titleLb

	local addY0=0
	if typeTb.type=="hf" then
		addY0=-10

		titleLb=GetTTFLabelWrap(titleStr1,G_getLS(22,16),CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    titleLb:setPosition(ccp(130,self.tvH*0.5))
	    titleLb:setAnchorPoint(ccp(0,1))
		backSprie:addChild(titleLb)

		local function touchReward()
			local rewardItem=FormatItem(self.taskList[index].r,nil,true)
			acNationalday2018VoApi:showSmallDialog(true,true,self.layerNum+1,getlocal("activity_chunjiepansheng_canReward"),"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem)
		end

	    local giftSp = LuaCCSprite:createWithSpriteFrameName("giftBox.png",touchReward)
		giftSp:setTouchPriority(-(self.layerNum-1)*20-3)
		giftSp:setAnchorPoint(ccp(0,0.5))
		giftSp:setPosition(20,backSprie:getContentSize().height/2-10)
		giftSp:setScale(0.8)
		backSprie:addChild(giftSp)
	else
		titleLb=GetTTFLabelWrap(titleStr1,desSz,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    titleLb:setAnchorPoint(ccp(0,1))
		titleLb:setPosition(ccp(lbStarWidth,bsH-20))
		backSprie:addChild(titleLb)
	end

	local desH=self.tvH  - titleLb:getContentSize().height-20-lbStarWidth
	local rewardItem=FormatItem(self.taskList[index].r,nil,true)
	local taskW=0
	local midW = 85
	if typeTb.type~="hf" then
		local ink = 0
		for k,v in pairs(rewardItem) do
			ink=k
			local function checkTvScroll()
		        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		            propInfoDialog:create(sceneGame,v,self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
		        end
		        return false
		    end
			local icon = G_getItemIcon(v,100,true,self.layerNum+1,checkTvScroll,self.tv)
			icon:setTouchPriority(-(self.layerNum-1)*20-2)
			backSprie:addChild(icon)
			icon:setAnchorPoint(ccp(0,0.5))
			icon:setPosition(k*(midW+5)-70, desH/2)
			local scale=midW/icon:getContentSize().width
			icon:setScale(scale)
			taskW=k*100


			local numLabel=GetTTFLabel("x"..FormatNumber(v.num),22)
			numLabel:setAnchorPoint(ccp(1,0))
			numLabel:setPosition(icon:getContentSize().width-5, 5)
			numLabel:setScale(1/scale)
			icon:addChild(numLabel,1)
		end
	end

	if flag==4 then
		local function goTiantang()
			if G_checkClickEnable()==false then
			    do
			        return
			    end
			else
			    base.setWaitTime=G_getCurDeviceMillTime()
			end

			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				G_goToDialog(typeTb.type,4,true)
			end
		end
		local function buyGems()
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
		local function buyFun()
			local costNum=tonumber(typeTb.num)
			local function buyFun2()
				local function realSwitchSubTab(fn,data)
		        	local ret,sData=base:checkServerData(data)
			        if self and self.bgLayer and ret==true and sData.data.nationalday2018 then
			        	playerVoApi:setGems(playerVoApi:getGems()-typeTb.num)
			            acNationalday2018VoApi:update(sData.data.nationalday2018)
			            FormatItem2(sData.data.nationalday2018.reward,true,true)
			            self:daDian(1)
			            self:refresh()
			        end
			    end

                if playerVo.gems<costNum then
                    local num=costNum-playerVo.gems
                    local smallD=smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{costNum,playerVo.gems,num}),nil,self.layerNum+1)
                else
                    socketHelper:nationalday2018_treward(self.id,index,realSwitchSubTab)
                end
			end
		    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyFun2,getlocal("dialog_title_prompt"),getlocal("ac_lighttower_tab2_buy_tip",{costNum}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
		end
		local goItem
		if typeTb.type=="hf" then
			goItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",buyFun,nil,getlocal("buy"),25)

			local goldSp = LuaCCSprite:createWithSpriteFrameName("IconGold.png",function()end)
			goldSp:setAnchorPoint(ccp(1,0))
			goldSp:setPosition(backSprie:getContentSize().width-95,desH/2+10+addY0+30)
			backSprie:addChild(goldSp)

			local goldLb=GetTTFLabel(typeTb.num,22)
			goldLb:setAnchorPoint(ccp(0,0))
			goldLb:setPosition(goldSp:getPositionX(), goldSp:getPositionY()+2)
			backSprie:addChild(goldLb)
		else
			goItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",goTiantang,nil,getlocal("activity_heartOfIron_goto"),25)
		end
		
		goItem:setScale(0.8)
		local goBtn=CCMenu:createWithItem(goItem);
		goBtn:setTouchPriority(-(self.layerNum-1)*20-2);
		goBtn:setPosition(ccp(backSprie:getContentSize().width-90,desH/2+10+addY0))
		backSprie:addChild(goBtn)
	elseif flag==3 then
		local alreadyLb=GetTTFLabelWrap(getlocal("activity_hadReward"),25,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		alreadyLb:setAnchorPoint(ccp(0.5,0.5))
		alreadyLb:setColor(G_ColorGreen)
		alreadyLb:setPosition(ccp(backSprie:getContentSize().width-90,desH/2+addY0+20))
		backSprie:addChild(alreadyLb)
	elseif flag==2 then
		local function rewardTiantang()
			if G_checkClickEnable()==false then
			    do
			        return
			    end
			else
			    base.setWaitTime=G_getCurDeviceMillTime()
			end

			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				local function realSwitchSubTab(fn,data)
		        	local ret,sData=base:checkServerData(data)
			        if self and self.bgLayer and ret==true and sData.data.nationalday2018 then
			            acNationalday2018VoApi:update(sData.data.nationalday2018)
			            FormatItem2(sData.data.nationalday2018.reward,true,true)
			            self:refresh()
			            self:daDian(2)
			        end
			    end
				socketHelper:nationalday2018_treward(self.id,index,realSwitchSubTab)
			end
		end
		local rewardItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardTiantang,nil,getlocal("ac_allianceshare_lab4",{acNationalday2018VoApi:getDayOfTk(self.id,index)[2]}),25)
		rewardItem:setScale(0.8)
		local rewardBtn=CCMenu:createWithItem(rewardItem);
		rewardBtn:setTouchPriority(-(self.layerNum-1)*20-2);
		rewardBtn:setPosition(ccp(backSprie:getContentSize().width-90,desH/2+10+addY0))
		backSprie:addChild(rewardBtn)
	elseif flag==1 then
		local endLb=GetTTFLabelWrap(getlocal("dailyAnswer_tab1_question_title3"),25,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		endLb:setAnchorPoint(ccp(0.5,0.5))
		endLb:setColor(G_ColorRed)
		endLb:setPosition(ccp(backSprie:getContentSize().width-90,desH/2+addY0+20))
		backSprie:addChild(endLb)
	elseif flag==5 then
		local noStartLb=GetTTFLabelWrap(getlocal("local_war_stage_1"),25,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		noStartLb:setAnchorPoint(ccp(0.5,0.5))
		noStartLb:setColor(G_ColorRed)
		noStartLb:setPosition(ccp(backSprie:getContentSize().width-90,desH/2+addY0+20))
		backSprie:addChild(noStartLb)
	end
	
	if flag==2 or flag==4 then
		local limitLb=GetTTFLabel(getlocal("ac_nationalday2018_lb3",{typeTb.limit-acNationalday2018VoApi:getDayOfTk(self.id,index)[3],typeTb.limit}),22)
	    limitLb:setAnchorPoint(ccp(1,1))
		limitLb:setPosition(backSprie:getContentSize().width-30,self.tvH-15)
		backSprie:addChild(limitLb)
		limitLb:setColor(G_ColorYellowPro)
	end

end

-- 领奖时刷新
function acNationalday2018Task:refreshTvAndProgress()

	local numTaskOfOver=acNationalday2018VoApi:getTaskProgress(self.id)
	local taskStr=numTaskOfOver .. "/".. self.cellNum
	local progressStr=getlocal("ac_nationalday2018_lb8",{taskStr})

	
	self.progressLb:setString(progressStr)

	self:refreshLibaoLb()
end

-- 刷新礼包lb
function acNationalday2018Task:refreshLibaoLb()
	local flag = acNationalday2018VoApi:isCanGetCurReward(self.id,self.cellNum)
	local libaoStr=""
	local color
	if flag==1 then
		libaoStr=getlocal("activity_chunjiepansheng_click_kan")
		color=G_ColorWhite
	elseif flag==2 then
		libaoStr=getlocal("daily_scene_get")
		color=G_ColorGreen
	elseif flag==3 then
		libaoStr=getlocal("activity_hadReward")
		color=G_ColorGreen
	elseif flag==4 then
		libaoStr=getlocal("dailyAnswer_tab1_question_title3")
		color=G_ColorRed
	end
	self.libaoLb:setString(libaoStr)
	self.libaoLb:setColor(color)

	if flag==2 then
		self.guangSp1:setVisible(true)
		local rotateBy = CCRotateBy:create(4,360)
	    local reverseBy = rotateBy:reverse()
	    self.guangSp1:runAction(CCRepeatForever:create(rotateBy))
	end
end

function acNationalday2018Task:refresh()
	if self.tv then
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)

		self:refreshTvAndProgress()
	end
end

function acNationalday2018Task:daDian(type)
 --    u	购买礼包次数（ac_nationalday2018_1）
 --    u	任务完成次数（ac_nationalday2018_2）
 --    u	进度任务完成次数（ac_nationalday2018_3）

    local events={}
    events["ac_nationalday2018_"..type]={type=1,value=1}
    statisticsHelper:behaviorEvents(events)
end

function acNationalday2018Task:dispose()
	if self and self.bgLayer then
		self.bgLayer=nil
	end
	if self and self.parent then
		self.parent=nil
	end
end