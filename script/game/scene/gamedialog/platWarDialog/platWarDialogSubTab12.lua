platWarDialogSubTab12={}
function platWarDialogSubTab12:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.warStatus=nil
	self.sceneList={}
	self.layerList={}
	return nc
end

function platWarDialogSubTab12:init(layerNum)
	self.layerNum=layerNum
	self.bgLayer=CCLayer:create()
	local function onGetSchedule()
		if(self.bgLayer)then
			self:initLayers()
			self:initBtn()
		end
	end
	platWarVoApi:getScheduleInfo(onGetSchedule)
	return self.bgLayer
end

function platWarDialogSubTab12:initLayers()
	local posY=G_VisibleSizeHeight - 250
	local leftBtnPos=ccp(100,posY)
	local rightBtnPos=ccp(G_VisibleSizeWidth - 100,posY)
	local function onLeft()
		if(self.curPage==1)then
			self:switchLayer(#self.sceneList)
		else
			self:switchLayer(self.curPage - 1)
		end
	end
	local leftItem=GetButtonItem("platWar_leftBtn.png","platWar_leftBtn.png","platWar_leftBtn.png",onLeft,11,nil,nil)
	local leftBtn=CCMenu:createWithItem(leftItem)
	leftBtn:setTouchPriority(-(self.layerNum-1)*20-9)
	leftBtn:setPosition(150,G_VisibleSizeHeight - 250)
	self.bgLayer:addChild(leftBtn,1)
	local function onRight()
		if(self.curPage==#self.sceneList)then
			self:switchLayer(1)
		else
			self:switchLayer(self.curPage + 1)
		end
	end
	local rightItem=GetButtonItem("platWar_leftBtn.png","platWar_leftBtn.png","platWar_leftBtn.png",onRight,11,nil,nil)
	rightItem:setRotation(180)
	local rightBtn=CCMenu:createWithItem(rightItem)
	rightBtn:setTouchPriority(-(self.layerNum-1)*20-9)
	rightBtn:setPosition(G_VisibleSizeWidth - 150,G_VisibleSizeHeight - 250)
	self.bgLayer:addChild(rightBtn,1)

	for i=1,platWarCfg.tmatchgroup do
		local scene=platWarScheduleScene:new(i)
		local layer=scene:init(self.layerNum)
		self.sceneList[i]=scene
		self.layerList[i]=layer
		self.bgLayer:addChild(layer)
	end
	local scene=platWarFinalScene:new(1)
	local layer=scene:init(self.layerNum)
	self.bgLayer:addChild(layer)
	table.insert(self.sceneList,scene)
	table.insert(self.layerList,layer)
	self.warStatus=platWarVoApi:checkStatus()
	if(self.warStatus==30 + platWarVoApi.tmatchDays)then
		self:switchLayer(#self.sceneList)
	else
		local signStatus=platWarVoApi:getSignStatus()
		if(signStatus==nil or signStatus==2)then
			self:switchLayer(1)
		else
			local selfID=playerVoApi:getUid().."-"..base.curZoneID
			local battleList=platWarVoApi:getBattleList(1)
			if(battleList[1] and #(battleList[1])>0)then
				for battleID,battleVo in pairs(battleList[1]) do
					if(battleVo.id1==selfID or battleVo.id2==selfID)then
						local groupID=platWarVoApi:getGroupIDByBIDAndRID(1,battleID)
						self:switchLayer(groupID)
						return
					end
				end
			end
			self:switchLayer(1)
		end
	end
end

function platWarDialogSubTab12:initBtn()

	local menuBtn = CCMenu:create()
	menuBtn:setPosition(0,0)
	menuBtn:setTouchPriority(-(self.layerNum-1)*20-9)
	self.bgLayer:addChild(menuBtn,1)

	local function onClickInfo()
		PlayEffect(audioCfg.mouseClick)
		local tabStr = {}
        for k = 1, 8 do
            table.insert(tabStr, getlocal("platWar_outMatchInfo" .. k))
        end
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("world_war_scheduleInfoBtn"), tabStr, nil, G_t5)
	end
	
	local descItem=GetButtonItem("dailyTask3_btn.png","dailyTask3_btnDown.png","dailyTask3_btnDown.png",onClickInfo,2,getlocal("world_war_scheduleInfoBtn"),G_getLS(20,16))
	descItem:setPosition(G_VisibleSizeWidth/4,45)
	menuBtn:addChild(descItem)

	local function onClickInfo3()
		PlayEffect(audioCfg.mouseClick)
		local function closeCallBack()

		end
		platWarVoApi:showBetRecordSmallDialog(self.layerNum+1, self, closeCallBack)
	end
	local betRecordItem=GetButtonItem("eliteShip_goldBtn.png","eliteShip_goldBtnDown.png","eliteShip_goldBtnDown.png",onClickInfo3,23,getlocal("platWar_betLog"),G_getLS(20,16))
	betRecordItem:setPosition(G_VisibleSizeWidth/2,45)
	menuBtn:addChild(betRecordItem)

	local function onClickInfo2()
		platWarVoApi:showReportListDialog(2,self.layerNum)
	end
	local recordItem=GetButtonItem("dailyTask3_btn.png","dailyTask3_btnDown.png","dailyTask3_btnDown.png",onClickInfo2,2,getlocal("world_war_myBattle"),G_getLS(20,16))
	recordItem:setPosition(G_VisibleSizeWidth*3/4,45)
	menuBtn:addChild(recordItem)
end

function platWarDialogSubTab12:switchLayer(page)
	self.curPage=page
	for k,v in pairs(self.layerList) do
		if(k==page)then
			v:setVisible(true)
			v:setPositionX(0)
		else
			v:setVisible(false)
			v:setPositionX(999333)
		end
	end
end

function platWarDialogSubTab12:tick()
	for k,v in pairs(self.sceneList) do
		if(v and v.tick)then
			v:tick()
		end
	end
end

function platWarDialogSubTab12:dispose()
	if(self)then
		if(self.bgLayer)then
			self.bgLayer:removeFromParentAndCleanup(true)
		end
		self.layerNum=nil
		self.bgLayer=nil
	end
end
