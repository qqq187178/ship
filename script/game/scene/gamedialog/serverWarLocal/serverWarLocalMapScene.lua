--群雄争霸战场场景
serverWarLocalMapScene=
{
	bgLayer=nil,
	clayer=nil,
	background=nil,
	minScale=1,
	maxScale=2,
	isShow=false,
	chatBg=nil,
	mapIndex=nil,
	mapCfg=nil,
	cityList=nil,
	cityIconList=nil,
	roadList=nil,				--roadType==2的道路列表，到时间才能显示
	troops=nil,					--自己的三支部队数据
	troopIcons=nil,				--三支部队的icon
	troopTip=nil,				--右边的三支部队的图标
	selectedTroopID=nil,		--当前选中了哪支部队
	troopAlerts=nil,			--部队上浮动的tip, 死亡消息
	taskTip=nil,				--突袭任务
	taskExpireTime=0,			--突袭任务过期时间
	taskCompleteTime=nil,		--突袭任务完成时间

	processCount = 0, -- 数据处理次数，第一次为初始化不处理
	dataProcessingBg = nil, -- 数据处理中背景
	ShakeStTime = 0, -- 震动开始时间
	isShakeing = false, -- 震动状态
	isShowProcess = false, -- 当前正在显示数据处理中
}

function serverWarLocalMapScene:show(layerNum)

	base.pauseSync=true -- 暂停同步资源

	self.layerNum=layerNum
	self.mapCfg=serverWarLocalFightVoApi:getMapCfg()

	spriteController:addPlist("public/serverWarLocal/serverWarLocalCity.plist")
	spriteController:addTexture("public/serverWarLocal/serverWarLocalCity.png")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addTexture("public/serverWarLocal/serverWarLocalMapBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    spriteController:addPlist("public/localWar/localWar2.plist")
	spriteController:addTexture("public/localWar/localWar2.png")

	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverWarLocal/serverWarLocalRoad.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")

	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverWarLocal/serverWarLocalImage2.plist")

	self.bgLayer=CCLayer:create()
	self.touchArr={}
	self:initBackground()
	self:initFunctionBar()
	self:initMap()
	self:initChat()
	self:refreshTroops()
	self:refreshTask()
	self:checkShowMask()
	self.isShow=true
	self.showTime=base.serverTime
	sceneGame:addChild(self.bgLayer,self.layerNum)
	base:addNeedRefresh(self)
	local function eventListener(event,data)
		self:dealEvent(event,data)
	end
	self.eventListener=eventListener
	eventDispatcher:addEventListener("serverWarLocal.battle",eventListener)

	base:addNeedRefresh(self)

	for k,v in pairs(base.commonDialogOpened_WeakTb) do
          if v and v.setDisplay then
              v:setDisplay(false) --隐藏所有commonDialog面板
          end
    end
    self.tacticsBar = G_addWarTacticIcon(4,self.layerNum+1,self.bgLayer,6,0,G_VisibleSizeHeight - 200,-(self.layerNum-1)*20-6)--战术公告栏
end

function serverWarLocalMapScene:initBackground()
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setAnchorPoint(ccp(0,0))
	touchDialogBg:setPosition(ccp(0,0))
	self.bgLayer:addChild(touchDialogBg)

	self:initTitle()
	self.mapSize=CCSizeMake(2048,2048)
	self.clayer=CCLayer:create()
	self.clayer:setTouchEnabled(true)
	local function tmpHandler(...)
		return self:touchEvent(...)
	end
	self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-4,false)
	self.clayer:setPosition(ccp(0,G_VisibleSizeHeight - self.mapSize.height))
	self.bgLayer:addChild(self.clayer)

	self.background=LuaCCScale9Sprite:createWithSpriteFrameName("RankItemBg.png",CCRect(20,20,10,10),function ( ... )end)
	self.background:setAnchorPoint(ccp(0,0))
	self.background:setTouchPriority(-(self.layerNum-1)*20)
	self.background:setContentSize(self.mapSize)
	self.background:setPosition(ccp(0,0))
	self.clayer:addChild(self.background)

	local mapTexture=spriteController:getTexture("public/serverWarLocal/serverWarLocalMapBg.jpg")
	local mapBatchNode=CCSpriteBatchNode:createWithTexture(mapTexture,4)
	for i=1,4 do
		local mapBg=CCSprite:createWithTexture(mapTexture)
		mapBg:setAnchorPoint(ccp(0,0))
		mapBg:setPosition(((i + 1)%2)*1024,math.floor((i - 1)/2)*1024)
		mapBatchNode:addChild(mapBg)
	end
	self.background:addChild(mapBatchNode)
end

function serverWarLocalMapScene:initTitle()
	local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelBg.png",CCRect(168, 86, 10, 10),function ()end)
	titleBg:setTouchPriority(-(self.layerNum-1)*20-8)
	titleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,85))
	titleBg:setAnchorPoint(ccp(0,1))
	titleBg:setPosition(ccp(0,G_VisibleSizeHeight))
	self.bgLayer:addChild(titleBg,6)

	self.titleHeight=titleBg:getContentSize().height

	local function close()
		PlayEffect(audioCfg.mouseClick)
		self:close()
	end
	local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil)
	closeBtnItem:setPosition(0, 0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))

	local closeBtn = CCMenu:createWithItem(closeBtnItem)
	closeBtn:setTouchPriority(-(self.layerNum-1)*20-9)
	closeBtn:setPosition(ccp(G_VisibleSizeWidth-closeBtnItem:getContentSize().width,G_VisibleSizeHeight-closeBtnItem:getContentSize().height))
	self.bgLayer:addChild(closeBtn,8)

	local endTimeDesc=GetTTFLabel(getlocal("local_war_endTime"),G_getLS(22,16))
	endTimeDesc:setPosition(ccp(70,G_VisibleSizeHeight - 25))
	self.bgLayer:addChild(endTimeDesc,7)
	local nextBattleTimeDesc=GetTTFLabel(getlocal("local_war_battleTime"),G_getLS(22,16))
	nextBattleTimeDesc:setPosition(ccp(70,G_VisibleSizeHeight - 55))
	self.bgLayer:addChild(nextBattleTimeDesc,7)
	self.countDownProgress=CCProgressTimer:create(CCSprite:createWithSpriteFrameName("AllXpBar.png"))
	self.countDownProgress:setScaleX(360/self.countDownProgress:getContentSize().width)
	self.countDownProgress:setScaleY(1.1)
	self.countDownProgress:setType(kCCProgressTimerTypeBar)
	self.countDownProgress:setMidpoint(ccp(0,0))
	self.countDownProgress:setBarChangeRate(ccp(1,0))
	self.countDownProgress:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 25))
	self.bgLayer:addChild(self.countDownProgress,7)
	self.countDownLb=GetTTFLabel("",22)
	self.countDownLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 25))
	self.bgLayer:addChild(self.countDownLb,7)

	self.battleCDProgress=CCProgressTimer:create(CCSprite:create("public/tankLoadingBar.png"))
	self.battleCDProgress:setScaleX(360/self.battleCDProgress:getContentSize().width)
	self.battleCDProgress:setType(kCCProgressTimerTypeBar)
	self.battleCDProgress:setMidpoint(ccp(0,0))
	self.battleCDProgress:setBarChangeRate(ccp(1,0))
	self.battleCDProgress:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 55))
	self.bgLayer:addChild(self.battleCDProgress,7)
	self.battleCDLb=GetTTFLabel("",22)
	self.battleCDLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 55))
	self.bgLayer:addChild(self.battleCDLb,7)

	local function showInfo()
		if(base.serverTime<serverWarLocalFightVoApi:getStartTime())then
			do return end
		end
		PlayEffect(audioCfg.mouseClick)
		local tabStr={"\n",getlocal("local_war_hpTip"),"\n"}
		local tabColor ={nil,G_ColorYellowPro,nil}
		local td=smallDialog:new()
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
		sceneGame:addChild(dialog,self.layerNum+1)
		local hpTip=tolua.cast(self.bgLayer:getChildByTag(317),"CCSprite")
		if(hpTip)then
			hpTip:removeFromParentAndCleanup(true)
		end
	end
	local hpTip = LuaCCSprite:createWithSpriteFrameName("ProductTankDialog.png",showInfo)
	hpTip:setScale(0.7)
	hpTip:setTag(317)
	hpTip:setRotation(135)
	hpTip:setPosition(ccp(G_VisibleSizeWidth - 180,G_VisibleSizeHeight - 100))
	hpTip:setTouchPriority(-(self.layerNum-1)*20-9)
	local tipLb=GetTTFLabel("?",35)
	tipLb:setColor(G_ColorYellowPro)
	tipLb:setRotation(180)
	tipLb:setPosition(getCenterPoint(hpTip))
	hpTip:addChild(tipLb)
	self.bgLayer:addChild(hpTip,7)
end

function serverWarLocalMapScene:initFunctionBar()
	self.functionBarHeight=112
	local function nilFunc()
	end
	local functionBarBg=LuaCCScale9Sprite:createWithSpriteFrameName("localWar_functionBarBorder.png",CCRect(20,20,10,10),nilFunc)
	functionBarBg:setTouchPriority(-(self.layerNum-1)*20-7)
	functionBarBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.functionBarHeight))
	functionBarBg:setAnchorPoint(ccp(0.5,0))
	functionBarBg:setPosition(ccp(G_VisibleSizeWidth/2,0))
	self.bgLayer:addChild(functionBarBg,7)
	self.functionBar=functionBarBg

	--当前是不是最后一场战斗
	local function isLastBattle()
		local signuptime = serverWarLocalCfg.signuptime
		local battleTime = serverWarLocalCfg.battleTime
		local startWarTime = serverWarLocalCfg.startWarTime[serverWarLocalVoApi:getGroupID()..""]
		local st=serverWarLocalVoApi:getStartTime()
		local lastWarSt = st + signuptime*3600*24 + startWarTime[1]*3600 + startWarTime[2]*60 + (battleTime - 1)*86400
		if(base.serverTime>=lastWarSt)then
			return true
		else
			return false
		end
	end

	local function onSetTroops()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		if(isLastBattle() and serverWarLocalFightVoApi:checkIsEnd())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_matchStatus2"),30)
			do return end
		end
		local function callback()
			serverWarLocalVoApi:showTroopsDialog(self.layerNum+1)
		end
		serverWarLocalFightVoApi:refreshTroops(callback)		
	end
	local setTroopsItem=GetButtonItem("mainBtnShip.png","mainBtnShip_Down.png","mainBtnShip_Down.png",onSetTroops,nil,nil,nil)
	local setTroopsBtn=CCMenu:createWithItem(setTroopsItem)
	setTroopsBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	setTroopsBtn:setPosition(ccp(G_VisibleSizeWidth/10,self.functionBarHeight/2 + 10))
	functionBarBg:addChild(setTroopsBtn)
	if(serverWarLocalVoApi:getIsAllSetFleet()==false)then
		local troopAlert=CCSprite:createWithSpriteFrameName("IconTip.png")
		troopAlert:setAnchorPoint(CCPointMake(1,0.5))
		troopAlert:setPosition(ccp(G_VisibleSizeWidth/10 + 50,self.functionBarHeight/2 + 30))
		troopAlert:setTag(101)
		functionBarBg:addChild(troopAlert)
	end
	local setTroopsLb=GetTTFLabel(getlocal("fleetInfoTitle2"),G_getLS(25,18))
	setTroopsLb:setColor(G_ColorGreen)
	setTroopsLb:setPosition(ccp(G_VisibleSizeWidth/10,20))
	functionBarBg:addChild(setTroopsLb)

	local function onReport()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		serverWarLocalVoApi:showReportDialog(self.layerNum+1)
	end
	local reportItem=GetButtonItem("mainBtnMail.png","mainBtnMail_Down.png","mainBtnMail_Down.png",onReport,nil,nil,nil)
	local reportBtn=CCMenu:createWithItem(reportItem)
	reportBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	reportBtn:setPosition(ccp(G_VisibleSizeWidth*3/10,self.functionBarHeight/2 + 10))
	functionBarBg:addChild(reportBtn)
	local reportLb=GetTTFLabel(getlocal("allianceWar_battleReport"),G_getLS(25,18))
	reportLb:setColor(G_ColorGreen)
	reportLb:setPosition(ccp(G_VisibleSizeWidth*3/10,20))
	functionBarBg:addChild(reportLb)
	self.tipSp=CCSprite:createWithSpriteFrameName("IconTip.png")
	self.tipSp:setAnchorPoint(CCPointMake(1,0.5))
	self.tipSp:setPosition(ccp(reportItem:getContentSize().width,reportItem:getContentSize().height-15))
	self.tipSp:setVisible(false)
	reportItem:addChild(self.tipSp)

	local function onInformation()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		if(base.serverTime<serverWarLocalFightVoApi:getStartTime())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarLocal_battleNotStart"),30)
			do return end
		end
		if(isLastBattle() and serverWarLocalFightVoApi:checkIsEnd())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_matchStatus2"),30)
			do return end
		end
		serverWarLocalVoApi:showInforDialog(self.layerNum+1)
	end
	local informationItem=GetButtonItem("swl_btn_info.png","swl_btn_info_down.png","swl_btn_info_down.png",onInformation,nil,nil,nil)
	local informationBtn=CCMenu:createWithItem(informationItem)
	informationBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	informationBtn:setPosition(ccp(G_VisibleSizeWidth*7/10,self.functionBarHeight/2 + 10))
	functionBarBg:addChild(informationBtn)
	local informationLb=GetTTFLabel(getlocal("serverWarLocal_information"),G_getLS(25,18))
	informationLb:setColor(G_ColorGreen)
	informationLb:setPosition(ccp(G_VisibleSizeWidth*7/10,20))
	functionBarBg:addChild(informationLb)

	local function onBuff()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		if(base.serverTime<serverWarLocalFightVoApi:getStartTime())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarLocal_battleNotStart"),30)
			do return end
		end
		if(isLastBattle() and serverWarLocalFightVoApi:checkIsEnd())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_matchStatus2"),30)
			do return end
		end
		serverWarLocalVoApi:showBuffDialog(self.layerNum+1)
	end
	local buffItem=GetButtonItem("allianceWar2_tech_btn.png","allianceWar2_tech_btn_Down.png","allianceWar2_tech_btn_Down.png",onBuff,nil,nil,nil)
	local buffBtn=CCMenu:createWithItem(buffItem)
	buffBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	buffBtn:setPosition(ccp(G_VisibleSizeWidth/2,self.functionBarHeight/2 + 10))
	functionBarBg:addChild(buffBtn)
	local buffLb=GetTTFLabel(getlocal("alliance_skill"),G_getLS(25,18))
	buffLb:setColor(G_ColorGreen)
	buffLb:setPosition(ccp(G_VisibleSizeWidth/2,20))
	functionBarBg:addChild(buffLb)

	local function onHelp()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		serverWarLocalVoApi:showHelpDialog(self.layerNum+1)
	end
	local helpItem=GetButtonItem("mainBtnHelp.png","mainBtnHelp_Down.png","mainBtnHelp_Down.png",onHelp,nil,nil,nil)
	local helpBtn=CCMenu:createWithItem(helpItem)
	helpBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	helpBtn:setPosition(ccp(G_VisibleSizeWidth*9/10,self.functionBarHeight/2 + 10))
	functionBarBg:addChild(helpBtn)
	local helpLb=GetTTFLabel(getlocal("help"),G_getLS(25,18))
	helpLb:setColor(G_ColorGreen)
	helpLb:setPosition(ccp(G_VisibleSizeWidth*9/10,20))
	functionBarBg:addChild(helpLb)

	self.listLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),function( ... )end)
	self.listLayer:setOpacity(180)
	self.listLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,50))
	self.listLayer:setAnchorPoint(ccp(0,1))
	self.listLayer:setPosition(ccp(0,G_VisibleSizeHeight - self.titleHeight))
	self.bgLayer:addChild(self.listLayer,1)
	local allianceList={}
	for k,v in pairs(serverWarLocalFightVoApi:getAllianceList()) do
		table.insert(allianceList,v)
	end
	local function sortFunc(a,b)
		return a.side<b.side
	end
	table.sort(allianceList,sortFunc)
	for k,v in pairs(allianceList) do
		local icon=CCSprite:createWithSpriteFrameName("swl_team_point_"..v.side..".png")
		icon:setPosition(G_VisibleSizeWidth/4*(k - 1) + 30,25)
		self.listLayer:addChild(icon)
		local lb=GetTTFLabel(serverWarLocalFightVoApi:getPointTb()[v.id] or 0,25)
		lb:setTag(100 + k)
		lb:setAnchorPoint(ccp(0,0.5))
		lb:setPosition(G_VisibleSizeWidth/4*(k - 1) + 60,25)
		self.listLayer:addChild(lb)
	end

	if(base.serverTime<=serverWarLocalFightVoApi:getStartTime() - 300)then
		local function onCarryGems()
			if G_checkClickEnable()==false then
				do
					return
				end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)
			serverWarLocalVoApi:showBattleFundsDialog(self.layerNum+1)
		end
		self.gemBtn=LuaCCSprite:createWithSpriteFrameName("serverWarLocalFeat.png",onCarryGems)
		self.gemBtn:setTouchPriority(-(self.layerNum-1)*20-8)
		self.gemBtn:setPosition(ccp(100,300))
		self.bgLayer:addChild(self.gemBtn,5)
		local lb=GetTTFLabel(getlocal("serverwarteam_funds"),25)
		lb:setPosition(self.gemBtn:getContentSize().width/2,-15)
		self.gemBtn:addChild(lb)
	end
end

function serverWarLocalMapScene:checkTroopAlert()
	if(serverWarLocalVoApi:getIsAllSetFleet() and self.isShow and self.functionBar)then
		local troopAlert=tolua.cast(self.functionBar:getChildByTag(101),"CCSprite")
		if(troopAlert)then
			troopAlert:removeFromParentAndCleanup(true)
		end
	end
end

function serverWarLocalMapScene:refreshScore()
	if(self.listLayer==nil)then
		do return end
	end
	local allianceList={}
	for k,v in pairs(serverWarLocalFightVoApi:getAllianceList()) do
		table.insert(allianceList,v)
	end
	local function sortFunc(a,b)
		return a.side<b.side
	end
	table.sort(allianceList,sortFunc)
	for k,v in pairs(allianceList) do
		local lb=tolua.cast(self.listLayer:getChildByTag(100 + k),"CCLabelTTF")
		if(lb)then
			lb:setString(serverWarLocalFightVoApi:getPointTb()[v.id] or 0)
		end
	end
end

function serverWarLocalMapScene:touchEvent(fn,x,y,touch)
	if fn=="began" then
		if self.touchEnable==false or SizeOfTable(self.touchArr)>=1 then
			return 0
		end
		self.isMoved=false
		self.touchArr[touch]=touch
		local touchIndex=0
		for k,v in pairs(self.touchArr) do
			local temTouch= tolua.cast(v,"CCTouch")
			if self and temTouch then
				if touchIndex==0 then
					self.firstOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
				else
					self.secondOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
				end
			end
			touchIndex=touchIndex+1
		end
		if touchIndex==1 then
			self.secondOldPos=nil
			self.lastTouchDownPoint=self.firstOldPos
		end
		if SizeOfTable(self.touchArr)>1 then
			self.multTouch=false
		else
			self.multTouch=false
		end
		return 1
	elseif fn=="moved" then
		if self.touchEnable==false then
			do return end
		end
		self.isMoved=true
		if self.multTouch==true then --双点触摸
			self.zoomMidPosForBackground=self.background:convertToNodeSpace(ccpMidpoint(self.firstOldPos,self.secondOldPos))
			self.zoomMidPosForLayer=ccpMidpoint(self.firstOldPos,self.secondOldPos)
			local beforeZoomDis=ccpDistance(self.firstOldPos,self.secondOldPos)
			local pIndex=0
			local curFirstPos
			local curSecondPos
			for k,v in pairs(self.touchArr) do
				if v==touch then
					if pIndex==0 then
						curFirstPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
					else 
						curSecondPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
					end
					do break end
				end
				pIndex=pIndex+1
			end
			local afterZoomDis
			if curFirstPos~=nil then
				afterZoomDis=ccpDistance(curFirstPos,self.secondOldPos)
				self.firstOldPos=curFirstPos
			elseif curSecondPos~=nil then
				afterZoomDis=ccpDistance(self.firstOldPos,curSecondPos)
				self.secondOldPos=curSecondPos
			end
			local subDis=0
			local sl=1
			if afterZoomDis==nil or beforeZoomDis==nil then
				afterZoomDis=0
				beforeZoomDis=0
			end
			if afterZoomDis>beforeZoomDis then --放大
				subDis=afterZoomDis-beforeZoomDis  
				sl=(subDis/200)*0.2
				self.background:setScale(math.min(self.maxScale,sl+self.background:getScale()))
			else --缩小
				subDis=afterZoomDis-beforeZoomDis  
				sl=(subDis/200)*0.2
				self.background:setScale(math.max(self.minScale,sl+self.background:getScale()))   
			end
			local newPosForBackgroundToLayer=self.background:convertToWorldSpace(self.zoomMidPosForBackground)
			local newAddPos=ccpSub(newPosForBackgroundToLayer,self.zoomMidPosForLayer)
			local newClayerPos=ccpSub(ccp(self.clayer:getPosition()),newAddPos)
			self.clayer:setPosition(newClayerPos)
			self:checkBound()
		else --单点触摸
			local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
			local moveDisPos=ccpSub(curPos,self.firstOldPos)
			local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
			if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<3 then
				self.isMoved=false
				do return end
			end
			self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
			local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),moveDisPos)
			self.clayer:setPosition(tmpPos)
			self:checkBound()
			self.firstOldPos=curPos
			self.isMoving=true
		end
	elseif fn=="ended" then
		if self.touchEnable==false then
			do
				return
			end
		end
		if self.touchArr[touch]~=nil then
			self.touchArr[touch]=nil
			local touchIndex=0
			for k,v in pairs(self.touchArr) do
				if touchIndex==0 then
					self.firstOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
				else
					self.secondOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
				end
				touchIndex=touchIndex+1
			end
			if touchIndex==1 then
				self.secondOldPos=nil
			end
			if SizeOfTable(self.touchArr)>1 then
				self.multTouch=false
			else
				self.multTouch=false
			end
		end
		-- if self.isMoving==true then
		-- 	self.isMoving=false
		-- 	local tmpToPos=ccpAdd(ccp(self.clayer:getPosition()),self.autoMoveAddPos)
		-- 	tmpToPos=self:checkBound(tmpToPos)

		-- 	local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
		-- 	local cceaseOut=CCEaseOut:create(ccmoveTo,3)
		-- 	self.clayer:runAction(cceaseOut)
		-- end
	else
		self.touchArr=nil
		self.touchArr={}
	end
end

function serverWarLocalMapScene:checkBound(pos)
	local tmpPos
	if pos==nil then
		tmpPos= ccp(self.clayer:getPosition())
	else
		tmpPos=pos
	end
	if tmpPos.x>0 then
		tmpPos.x=0
	elseif tmpPos.x<G_VisibleSizeWidth - self.background:boundingBox().size.width then
		tmpPos.x=G_VisibleSizeWidth - self.background:boundingBox().size.width
	end
	if tmpPos.y>=self.functionBarHeight then
		tmpPos.y=self.functionBarHeight
	elseif tmpPos.y<G_VisibleSizeHeight - self.titleHeight - self.background:boundingBox().size.height then
		tmpPos.y=G_VisibleSizeHeight - self.titleHeight - self.background:boundingBox().size.height
	end
	if pos==nil then
		self.clayer:setPosition(tmpPos)
	else
		return tmpPos
	end
end

function serverWarLocalMapScene:initMap()
	--摆城市
	local cityTexture=spriteController:getTexture("public/serverWarLocal/serverWarLocalCity.png")
	local cityBatchNode=CCSpriteBatchNode:createWithTexture(cityTexture,45)
	self.background:addChild(cityBatchNode,3)
	local function onClickCity(object,name,tag)
		if(self.isMoved)then
			do return end
		end
		if(base.serverTime<serverWarLocalFightVoApi:getStartTime())then
			do return end
		end
		local cityID = "a"..tag
		serverWarLocalFightVoApi:showCityDialog(cityID,self.selectedTroopID,self.layerNum + 1)
	end
	self.cityList=serverWarLocalFightVoApi:getCityList()
	self.cityIconList={}
	local keyIndex={}
	local colorTb = { 4,3,1,2 }
	for k,v in pairs(serverWarLocalFightVoApi:getAllianceList()) do
		keyIndex[v.id]=colorTb[v.side] or v.side
	end
	local cityTroopList={}
	local selfAllianceID=base.curZoneID.."-"..playerVoApi:getPlayerAid()
	for k,troopVo in pairs(serverWarLocalFightVoApi:getTroops()) do
		if(troopVo.arriveTime<=base.serverTime and troopVo.canMoveTime<=base.serverTime)then
			if(cityTroopList[troopVo.cityID]==nil)then
				cityTroopList[troopVo.cityID]={}
			end
			if(cityTroopList[troopVo.cityID][troopVo.allianceID])then
				cityTroopList[troopVo.cityID][troopVo.allianceID]=cityTroopList[troopVo.cityID][troopVo.allianceID] + 1
			else
				cityTroopList[troopVo.cityID][troopVo.allianceID]=1
			end
		end
	end
	for k,v in pairs(self.cityList) do
		local cityIcon=LuaCCSprite:createWithSpriteFrameName(v.cfg.icon,onClickCity)
		local cityIconScale = 0.8
		cityIcon:setScale(cityIconScale)
		cityIcon:setTouchPriority(-(self.layerNum-1)*20-2)
		cityIcon:setTag(tonumber(string.sub(v.id,2)))
		cityIcon:setPosition(ccp(v.cfg.pos[1],v.cfg.pos[2]))
		cityBatchNode:addChild(cityIcon,2)
		if(v.cfg.type==2 and v.allianceID==selfAllianceID)then
			self.clayer:setPosition(G_VisibleSizeWidth/2 - v.cfg.pos[1],G_VisibleSizeHeight/2 - v.cfg.pos[2])
			self:checkBound()
		end
		self.cityIconList[k]=cityIcon

		local cityNameBg
		if(v.allianceID~=0)then
			cityNameBg=LuaCCSprite:createWithSpriteFrameName("swl_nameBg"..keyIndex[v.allianceID]..".png",function()end)
		else
			cityNameBg=LuaCCSprite:createWithSpriteFrameName("swl_nameBg0.png",function()end)
		end
		cityNameBg:setTag(101)
		cityNameBg:setPosition(cityIcon:getContentSize().width/2,cityIcon:getContentSize().height*cityIconScale/2-70)
		cityNameBg:setScale(1/cityIconScale)
		cityIcon:addChild(cityNameBg,4)

		local cityNameLb=GetTTFLabelWrap(getlocal(v.cfg.name),20,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		cityNameLb:setPosition(v.cfg.pos[1],v.cfg.pos[2] - 67)
		self.background:addChild(cityNameLb,4)

		local statusIconName
		if(cityTroopList[k])then
			for allianceID,num in pairs(cityTroopList[k]) do
				if(allianceID~=v.allianceID and num>0)then
					statusIconName="serverWarStatusNew2.png"
					break
				end
			end
			if(statusIconName==nil)then
				statusIconName="serverWarStatusNew1.png"
			end
		else
			statusIconName="serverWarStatusNew1.png"
		end
		local cityStatusIcon=LuaCCSprite:createWithSpriteFrameName(statusIconName,function()end)
		cityStatusIcon:setTag(102)
		cityStatusIcon:setPosition(cityNameBg:getPositionX()-cityNameBg:getContentSize().width*(1/cityIconScale)/2-cityStatusIcon:getContentSize().width*(1/cityIconScale)/2+1,cityNameBg:getPositionY()-5)
		cityStatusIcon:setScale(1/cityIconScale)
		cityIcon:addChild(cityStatusIcon)
		local personNum
		if(cityTroopList[k] and cityTroopList[k][selfAllianceID])then
			personNum = cityTroopList[k][selfAllianceID]
		else
			personNum = 0
		end
		-- 个位数
		local geWeiNum = personNum%10
		-- 十位数
		local shiWeiNum = math.floor(personNum/10)
		-- 个位精灵
		local geWeiSp = LuaCCSprite:createWithSpriteFrameName("swl_number_"..geWeiNum..".png",function()end)
		geWeiSp:setAnchorPoint(ccp(0.5,0.5))
		geWeiSp:setPosition(cityStatusIcon:getContentSize().width/2,cityStatusIcon:getContentSize().height/2+2)
		cityStatusIcon:addChild(geWeiSp)
		geWeiSp:setTag(1001)
		-- 十位精灵
		if shiWeiNum>0 then
			local shiWeiSp = LuaCCSprite:createWithSpriteFrameName("swl_number_"..shiWeiNum..".png",function()end)
			shiWeiSp:setAnchorPoint(ccp(1,0.5))
			shiWeiSp:setPosition(cityStatusIcon:getContentSize().width/2-1,cityStatusIcon:getContentSize().height/2+2)
			cityStatusIcon:addChild(shiWeiSp)
			shiWeiSp:setTag(1002)

			geWeiSp:setAnchorPoint(ccp(0,0.5))
			geWeiSp:setPosition(cityStatusIcon:getContentSize().width/2+1,cityStatusIcon:getContentSize().height/2+2)
		end

		--鹰巢未被攻占的时候会显示防守部队的剩余血量
		if(v.id==self.mapCfg.bossCity and v.hp>0 and v.allianceID==0)then
			self.bossHp=CCSprite:createWithSpriteFrameName("TimeBg.png")
			self.bossHp:setScaleX(155/self.bossHp:getContentSize().width)
			self.bossHp:setScaleY(21/self.bossHp:getContentSize().height)
			self.bossHp:setPosition(ccp(v.cfg.pos[1],v.cfg.pos[2] + 60))
			self.background:addChild(self.bossHp,3)
			local hpProgress=CCProgressTimer:create(CCSprite:createWithSpriteFrameName("AllXpBar.png"))
			hpProgress:setTag(101)
			hpProgress:setType(kCCProgressTimerTypeBar)
			hpProgress:setMidpoint(ccp(0,0))
			hpProgress:setBarChangeRate(ccp(1,0))
			hpProgress:setScaleX((self.bossHp:getContentSize().width - 10)/hpProgress:getContentSize().width)
			hpProgress:setScaleY((self.bossHp:getContentSize().height - 4)/hpProgress:getContentSize().height)
			hpProgress:setAnchorPoint(ccp(0,0))
			hpProgress:setPosition(ccp(5,2))
			hpProgress:setPercentage(v.hp)
			self.bossHp:addChild(hpProgress)
		end
	end
	--画道路
	self.roadList={}
	local roadBatchNode=CCSpriteBatchNode:create("public/serverWarLocal/serverWarLocalRoad.pvr.ccz",360)
	self.background:addChild(roadBatchNode,1)
	local connectTb={}
	local testSprite=CCSprite:createWithSpriteFrameName("swl_sea_line.png")
	local roadLength=testSprite:getContentSize().width
	for cityID,cityVo in pairs(self.cityList) do
		local posCity=cityVo.cfg.pos
		for k,nearID in pairs(cityVo.cfg.adjoin) do
			local flag1,flag2=false,false
			for index,stationID in pairs(self.mapCfg.railWayStation) do
				if(stationID==cityID)then
					flag1=true
				end
				if(stationID==nearID)then
					flag2=true
				end
			end
			--火车站之间的路是不显示出来的
			if(flag1==false or flag2==false)then
				local connectKey1=cityID.."-"..nearID
				local connectKey2=nearID.."-"..cityID
				if(connectTb[connectKey1]==nil and connectTb[connectKey2]==nil)then
					connectTb[connectKey1]=1
					local posTarget=self.mapCfg.cityCfg[nearID].pos
					local distance=self:distance(posCity,posTarget)
					local roadNum=math.ceil(distance/roadLength,0)
					local angle=math.deg(math.asin((posTarget[2] - posCity[2])/distance))
					if(posTarget[1]<posCity[1])then
						angle=180 - angle
					end
					for i=1,roadNum do
						local roadSprite=CCSprite:createWithSpriteFrameName("swl_sea_line.png")
						roadSprite:setRotation(90 - angle)
						local posX=posCity[1] + (i - 1)*roadLength*math.cos(math.rad(angle))
						local posY=posCity[2] + (i - 1)*roadLength*math.sin(math.rad(angle)) - 10
						roadSprite:setPosition(ccp(posX,posY))
						roadBatchNode:addChild(roadSprite)
						if(cityVo.cfg.roadType[k]==2)then
							table.insert(self.roadList,roadSprite)
							if(base.serverTime<serverWarLocalFightVoApi:getStartTime() + serverWarLocalCfg.countryRoadTime)then
								roadSprite:setVisible(false)
							end
						end
					end
				end
			end
		end
	end
	self:showOrder(serverWarLocalFightVoApi.order)
end

function serverWarLocalMapScene:refreshTroops()
	self.troops=serverWarLocalFightVoApi:getSelfTroops()
	if(SizeOfTable(self.troops)<=0)then
		do return end
	end
	if(self.troopIcons==nil)then
		self.troopIcons={}
	end
	local index=0
	local function onSelectTroop(object,fn,tag)
		local index=tag
		if(index and self.troops[index])then
			if(self.troops[index].canMoveTime>base.serverTime)then
				self:revive(index)
			else
				local tipIcon=tolua.cast(self.troopTip:getChildByTag(self.selectedTroopID),"CCSprite")
				if(tipIcon)then
					local border=tolua.cast(tipIcon:getChildByTag(100),"CCScale9Sprite")
					if(border)then
						border:removeFromParentAndCleanup(true)
					end
				end
				self.selectedTroopID=index
				local tipIcon=tolua.cast(self.troopTip:getChildByTag(self.selectedTroopID),"CCSprite")
				if(tipIcon)then
					local border=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(20,20,10,10),onSelectTroop)
					border:setTag(100)
					border:setContentSize(CCSizeMake(110,110))
					border:setPosition(ccp(50,50))
					tipIcon:addChild(border)
				end
				for troopID,troopIcon in pairs(self.troopIcons) do
					local arrow=tolua.cast(troopIcon:getChildByTag(100),"CCSprite")
					if(troopID==self.selectedTroopID and arrow)then
						arrow:setVisible(true)
					elseif(arrow)then
						arrow:setVisible(false)
					end
				end
			end
		end
		if(index and self.troopIcons[index])then
			self.clayer:setPosition(G_VisibleSizeWidth/2 - self.troopIcons[index]:getPositionX(),G_VisibleSizeHeight/2 - self.troopIcons[index]:getPositionY())
			self:checkBound()
		end
	end
	for troopID,troopVo in pairs(self.troops) do
		if(self.selectedTroopID==nil or self.troops[self.selectedTroopID]==nil)then
			self.selectedTroopID=troopID
		end
		local trainIcon,arrowIcon
		if(self.troopIcons[troopID])then
			self.troopIcons[troopID]=tolua.cast(self.troopIcons[troopID],"CCSprite")
			trainIcon=tolua.cast(self.troopIcons[troopID]:getChildByTag(101),"CCSprite")
			arrowIcon=tolua.cast(self.troopIcons[troopID]:getChildByTag(100),"CCSprite")
		else
			self.troopIcons[troopID]=LuaCCSprite:createWithSpriteFrameName("ProductTankDialog.png",onSelectTroop)
			self.troopIcons[troopID]:setAnchorPoint(ccp(0.5,0))
			self.background:addChild(self.troopIcons[troopID],7)
			trainIcon=CCSprite:createWithSpriteFrameName("serverWarLocalTrain.png")
			trainIcon:setTag(101)
			trainIcon:setScale(56/trainIcon:getContentSize().width)
			trainIcon:setPosition(ccp(self.troopIcons[troopID]:getContentSize().width/2-0.5,self.troopIcons[troopID]:getContentSize().height/2+6))
			self.troopIcons[troopID]:addChild(trainIcon,1)
			arrowIcon=CCSprite:createWithSpriteFrameName("GuideArow.png")
			arrowIcon:setTag(100)
			arrowIcon:setScale(0.5)
			arrowIcon:setAnchorPoint(ccp(0.5,0))
			arrowIcon:setPosition(ccp(self.troopIcons[troopID]:getContentSize().width/2-0.5,self.troopIcons[troopID]:getContentSize().height))
			self.troopIcons[troopID]:addChild(arrowIcon,1)
			self.troopIcons[troopID]:setTag(troopID)
			self.troopIcons[troopID]:setTouchPriority(-(self.layerNum-1)*20-3)
		end
		trainIcon:setVisible(false)
		if(self.selectedTroopID==troopID)then
			arrowIcon:setVisible(true)
		else
			arrowIcon:setVisible(false)
		end
		local pos
		if(self.troops[troopID].arriveTime<=base.serverTime)then
			pos=self.cityList[self.troops[troopID].cityID].cfg.pos
		else
			pos=self.cityList[self.troops[troopID].lastCityID].cfg.pos
		end
		self.troopIcons[troopID]:setPosition(pos[1],pos[2])
		local oldIcon=self.troopIcons[troopID]:getChildByTag(102)
		if(oldIcon)then
			oldIcon=tolua.cast(oldIcon,"CCSprite")
			print("∑∑removeOldIcon")
			oldIcon:removeFromParentAndCleanup(true)
		end
		local troopIcon
		local atBase=false
		for k,baseID in pairs(self.mapCfg.baseCityID) do
			if(baseID==troopVo.cityID)then
				atBase=true
				break
			end
		end
		if(atBase)then
			local heroData=heroVoApi:getServerWarLocalHeroList(troopID)
			local hid=0
			if(heroData)then
				for k,v in pairs(heroData) do
					if(v and v~=0)then
						hid=v
						break
					end
				end
			end
			if(hid and hid~=0)then
				troopIcon=heroVoApi:getHeroIcon(hid,nil,false)
			else
				local picSp = playerVoApi:getPlayerPhotoSpById(playerVoApi:getPic())
				troopIcon=playerVoApi:GetPlayerBgIcon(picSp,nil,nil,80,100)
			end
		else
			if(troopVo.heroID)then
				troopIcon=heroVoApi:getHeroIcon(troopVo.heroID,nil,false)
			else
				local picSp = playerVoApi:getPlayerPhotoSpById(playerVoApi:getPic())
				troopIcon=playerVoApi:GetPlayerBgIcon(picSp,nil,nil,80,100)
			end
		end
		troopIcon:setTag(102)
		troopIcon:setScale(56/troopIcon:getContentSize().width)
		troopIcon:setPosition(ccp(self.troopIcons[troopID]:getContentSize().width/2-0.5,self.troopIcons[troopID]:getContentSize().height/2+6))
		self.troopIcons[troopID]:addChild(troopIcon)
		self:troopMove(troopID)
	end
	if(self.troopTip)then
		self.troopTip=tolua.cast(self.troopTip,"CCSprite")
		if(self.troopTip)then
			-- print("∑∑removeTroopTip")
			self.troopTip:removeFromParentAndCleanup(true)
		end
	end
	self.troopTip=CCSprite:createWithSpriteFrameName("BlackBg.png")
	self.troopTip:setOpacity(0)
	self.troopTip:setAnchorPoint(ccp(0,0))
	self.troopTip:setPosition(G_VisibleSizeWidth - 100,self.functionBarHeight)
	self.bgLayer:addChild(self.troopTip,5)
	local totalHeight=SizeOfTable(self.troops)*120 - 10
	-- local index=0
	-- local function onSelectTroop(object,fn,tag)
	-- 	local index=tag
	-- 	if(index and self.troops[index])then
	-- 		if(self.troops[index].canMoveTime>base.serverTime)then
	-- 			self:revive(index)
	-- 		else
	-- 			local tipIcon=tolua.cast(self.troopTip:getChildByTag(self.selectedTroopID),"CCSprite")
	-- 			if(tipIcon)then
	-- 				local border=tolua.cast(tipIcon:getChildByTag(100),"CCScale9Sprite")
	-- 				if(border)then
	-- 					border:removeFromParentAndCleanup(true)
	-- 				end
	-- 			end
	-- 			self.selectedTroopID=index
	-- 			local tipIcon=tolua.cast(self.troopTip:getChildByTag(self.selectedTroopID),"CCSprite")
	-- 			if(tipIcon)then
	-- 				local border=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(20,20,10,10),onSelectTroop)
	-- 				border:setTag(100)
	-- 				border:setContentSize(CCSizeMake(110,110))
	-- 				border:setPosition(ccp(50,50))
	-- 				tipIcon:addChild(border)
	-- 			end
	-- 			for troopID,troopIcon in pairs(self.troopIcons) do
	-- 				local arrow=tolua.cast(troopIcon:getChildByTag(100),"CCSprite")
	-- 				if(troopID==self.selectedTroopID and arrow)then
	-- 					arrow:setVisible(true)
	-- 				elseif(arrow)then
	-- 					arrow:setVisible(false)
	-- 				end
	-- 			end
	-- 		end
	-- 	end
	-- 	if(index and self.troopIcons[index])then
	-- 		self.clayer:setPosition(G_VisibleSizeWidth/2 - self.troopIcons[index]:getPositionX(),G_VisibleSizeHeight/2 - self.troopIcons[index]:getPositionY())
	-- 		self:checkBound()
	-- 	end
	-- end
	for troopID,troopVo in pairs(self.troops) do
		local tipIcon=LuaCCScale9Sprite:createWithSpriteFrameName("serverWarLocalTroopBg.png",CCRect(0,0,10,10),onSelectTroop)
		tipIcon:setTag(troopID)
		tipIcon:setContentSize(CCSizeMake(100,100))
		tipIcon:setTouchPriority(-(self.layerNum-1)*20-6)
		tipIcon:setAnchorPoint(ccp(0,0))
		tipIcon:setPosition(ccp(0,totalHeight - index*120 + 10))
		self.troopTip:addChild(tipIcon,1)
		local tmpIcon
		local atBase=false
		for k,baseID in pairs(self.mapCfg.baseCityID) do
			if(baseID==troopVo.cityID)then
				atBase=true
				break
			end
		end
		if(atBase)then
			local heroData=heroVoApi:getServerWarLocalHeroList(troopID)
			local hid=0
			if(heroData)then
				for k,v in pairs(heroData) do
					if(v and v~=0)then
						hid=v
						break
					end
				end
			end
			if(hid and hid~=0)then
				tmpIcon=heroVoApi:getHeroIcon(hid,nil,false)
			else
				local picSp = playerVoApi:getPlayerPhotoSpById(playerVoApi:getPic())
				tmpIcon=playerVoApi:GetPlayerBgIcon(picSp,nil,nil,80,100)
				local border=CCSprite:createWithSpriteFrameName("heroHead1.png")
				border:setScale(tmpIcon:getContentSize().width/border:getContentSize().width)
				border:setPosition(getCenterPoint(tmpIcon))
				tmpIcon:addChild(border)
			end
		else
			if(troopVo.heroID)then
				tmpIcon=heroVoApi:getHeroIcon(troopVo.heroID,nil,false)
			else
				local picSp = playerVoApi:getPlayerPhotoSpById(playerVoApi:getPic())
				tmpIcon=playerVoApi:GetPlayerBgIcon(picSp,nil,nil,80,100)
				local border=CCSprite:createWithSpriteFrameName("heroHead1.png")
				border:setScale(tmpIcon:getContentSize().width/border:getContentSize().width)
				border:setPosition(getCenterPoint(tmpIcon))
				tmpIcon:addChild(border)
			end
		end
		tmpIcon:setScale(100/tmpIcon:getContentSize().width)
		tmpIcon:setPosition(50,50)
		tipIcon:addChild(tmpIcon)
		if(troopID==self.selectedTroopID)then
			local border=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(20,20,10,10),onSelectTroop)
			border:setTag(100)
			border:setContentSize(CCSizeMake(110,110))
			border:setPosition(ccp(50,50))
			tipIcon:addChild(border)
		end
		-- local lb=GetTTFLabel(getlocal("super_weapon_troopIndex",{troopID}),22)
		-- lb:setPosition(ccp(50,100))
		-- tipIcon:addChild(lb,2)
		-- local lbBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(40,0,40,36),onSelectTroop)
		-- lbBg:setContentSize(CCSizeMake(lb:getContentSize().width + 20,lb:getContentSize().height + 10))
		-- lbBg:setPosition(ccp(50,100))
		-- tipIcon:addChild(lbBg,1)
		local hpBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),onSelectTroop)
		hpBg:setContentSize(CCSizeMake(90,24))
		hpBg:setPosition(ccp(50,15))
		tipIcon:addChild(hpBg)
		if(troopVo.canMoveTime>base.serverTime)then
			local mask=CCSprite:createWithSpriteFrameName("BlackBg.png")
			mask:setScale(tmpIcon:getContentSize().width/mask:getContentSize().width)
			mask:setOpacity(150)
			mask:setAnchorPoint(ccp(0,0))
			tmpIcon:addChild(mask)
			local deadLb=GetTTFLabel(GetTimeStr(troopVo.canMoveTime - base.serverTime),22)
			deadLb:setTag(100 + troopID)
			deadLb:setColor(G_ColorRed)
			deadLb:setPosition(ccp(50,totalHeight - index*120 + 10 + 50))
			self.troopTip:addChild(deadLb,1)
			hpBg:setVisible(false)
		else
			--画血条，一格一格的
			local hpProgress=CCSprite:createWithSpriteFrameName("BlackBg.png")
			hpProgress:setOpacity(0)
			hpProgress:setAnchorPoint(ccp(0,0.5))
			hpProgress:setPosition(ccp(5,15))
			local length=troopVo.hpPercent*88/100
			local gridNum=math.floor(length/10)
			local gridName
			if(troopVo.hpPercent>80)then
				gridName="swl_troop_blood_green.png"--"swl_troop_blood_green.png"
			elseif(troopVo.hpPercent>30)then
				gridName="swl_troop_blood_yellow.png"--"platWar_bloodYellow.png"
			else
				gridName="swl_troop_blood_red.png"--"platWar_bloodRed.png"
			end
			for i=1,gridNum do
				local gridSprite=CCSprite:createWithSpriteFrameName(gridName)
				gridSprite:setScaleX(15/gridSprite:getContentSize().width)
				gridSprite:setScaleY(8/gridSprite:getContentSize().height)
				gridSprite:setAnchorPoint(ccp(0.5,0))
				gridSprite:setRotation(90)
				gridSprite:setPosition(ccp(10*(i - 1),hpProgress:getContentSize().height/2))
				hpProgress:addChild(gridSprite)
			end
			if(10*gridNum<length)then
				local gridSprite=CCSprite:createWithSpriteFrameName(gridName)
				gridSprite:setScaleX(15/gridSprite:getContentSize().width)
				gridSprite:setScaleY((length - 10*gridNum)/gridSprite:getContentSize().height)
				gridSprite:setAnchorPoint(ccp(0.5,0))
				gridSprite:setRotation(90)
				gridSprite:setPosition(ccp(10*gridNum,hpProgress:getContentSize().height/2))
				hpProgress:addChild(gridSprite)
			end
			tipIcon:addChild(hpProgress)
		end
		index = index + 1
	end
end

function serverWarLocalMapScene:troopMove(troopID)
	if(self.troops[troopID]==nil)then
		do return end
	end
	local targetCity=self.cityList[self.troops[troopID].cityID]
	local startCity=self.cityList[self.troops[troopID].lastCityID]
	if(self.troops[troopID].arriveTime<=base.serverTime or targetCity==nil or startCity==nil)then
		self.troopIcons[troopID]:setPosition(targetCity.cfg.pos[1],targetCity.cfg.pos[2])
		do return end
	end
	local distance=self:distance(startCity.cfg.pos,targetCity.cfg.pos)
	local key
	for k,v in pairs(startCity.cfg.adjoin) do
		if(v==targetCity.id)then
			key=k
			break
		end
	end
	if(key==nil)then
		self.troopIcons[troopID]:setPosition(targetCity.cfg.pos[1],targetCity.cfg.pos[2])
		do return end
	end
	local flag1,flag2=false,false
	for k,cityID in pairs(self.mapCfg.railWayStation) do
		if(cityID==targetCity.id)then
			flag1=true
		end
		if(cityID==startCity.id)then
			flag2=true
		end
	end
	if(flag1 and flag2)then
		local trainIcon=tolua.cast(self.troopIcons[troopID]:getChildByTag(101),"CCSprite")
		trainIcon:setVisible(true)
	end
	self.troopIcons[troopID]:stopAllActions()
	local totalNeedTime=startCity.cfg.distance[key]
	local leftTime=self.troops[troopID].arriveTime - base.serverTime
	if(leftTime>totalNeedTime)then
		leftTime=totalNeedTime
	end
	local startPosX=(targetCity.cfg.pos[1] - startCity.cfg.pos[1])*(totalNeedTime - leftTime)/totalNeedTime + startCity.cfg.pos[1]
	local startPosY=(targetCity.cfg.pos[2] - startCity.cfg.pos[2])*(totalNeedTime - leftTime)/totalNeedTime + startCity.cfg.pos[2]
	self.troopIcons[troopID]:setPosition(ccp(startPosX,startPosY))
	local actionArr=CCArray:create()
	local ccmoveTo=CCMoveTo:create(leftTime,ccp(targetCity.cfg.pos[1],targetCity.cfg.pos[2]))
	actionArr:addObject(ccmoveTo)
	local function moveEnd()
		local trainIcon=tolua.cast(self.troopIcons[troopID]:getChildByTag(101),"CCSprite")
		trainIcon:setVisible(false)
		self.troopIcons[troopID]:setPosition(targetCity.cfg.pos[1],targetCity.cfg.pos[2])
	end
	local fc= CCCallFunc:create(moveEnd)
	actionArr:addObject(fc)
	local seq=CCSequence:create(actionArr)
	self.troopIcons[troopID]:runAction(seq)
end

function serverWarLocalMapScene:distance(pos1,pos2)
	return math.sqrt((pos1[1]-pos2[1])*(pos1[1]-pos2[1])+(pos1[2]-pos2[2])*(pos1[2]-pos2[2]))
end

function serverWarLocalMapScene:dealEvent(event,data)
	local type=data.type
	if(type=="troop")then
		local selfTroops={}
		local flag=false
		for k,troopVo in pairs(data.data) do
			if(troopVo.uid==playerVoApi:getUid() and troopVo.serverID==tonumber(base.curZoneID))then
				selfTroops[troopVo.troopID]=troopVo
				flag=true
			end
		end
		if(flag)then
			self:refreshTroops()
			for troopID,troopVo in pairs(selfTroops) do
				if(self.troopAlerts==nil)then
					self.troopAlerts={}
				end
				if(self.troopAlerts[troopID]==nil)then
					self.troopAlerts[troopID]={time=0}
				end
				if(troopVo.canMoveTime>base.serverTime)then
					if(self.troopIcons[troopID])then
						self.troopIcons[troopID]:stopAllActions()
						local targetCity=self.cityList[troopVo.cityID]
						self.troopIcons[troopID]:setPosition(targetCity.cfg.pos[1],targetCity.cfg.pos[2])
					end
					if(troopVo.lastEnemyID and troopVo.battleTime~=self.troopAlerts[troopID].time and troopVo.battleTime>self.showTime)then
						if(self.troopAlerts[troopID].tip)then
							self.troopAlerts[troopID].tip=nil
						end
						--因为有可能同一次死亡消息在refresh和push中重复发了请求, 所以记一个时间, 如果死亡时间相同的话就不再提示
						local enemy
						if(troopVo.lastEnemyID=="0-0-1")then
							enemy={name=getlocal("local_war_npc_name")}
						else
							enemy=serverWarLocalFightVoApi:getTroop(troopVo.lastEnemyID)
						end
						if(enemy)then
							--部队icon旁边弹出tip，显示被XX击败
							self.troopAlerts[troopID].time=troopVo.battleTime
							local alertTip=LuaCCScale9Sprite:createWithSpriteFrameName("swl_tip_bg.png",CCRect(20, 20, 40, 45),function ( ... )end)
							local lb1=GetTTFLabel(getlocal("serverWarLocal_dieTip").." "..getlocal("serverWarLocal_dieTip1"),25)
							local lb2=GetTTFLabelWrap(getlocal("serverwarteam_youAreKilled",{enemy.name}),25,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
							local tipHeight=math.max(lb1:getContentSize().height + lb2:getContentSize().height + 20,90)
							alertTip:setContentSize(CCSizeMake(440,tipHeight))
							lb1:setColor(G_ColorRed)
							lb1:setAnchorPoint(ccp(0,1))
							lb1:setPosition(20,tipHeight - 10)
							alertTip:addChild(lb1)
							lb2:setAnchorPoint(ccp(0,1))
							lb2:setPosition(20,tipHeight - 40)
							alertTip:addChild(lb2)
							alertTip:setAnchorPoint(ccp(0,0.5))
							local tipIcon=tolua.cast(self.troopTip:getChildByTag(troopID),"CCSprite")
							alertTip:setPosition(0,tipIcon:getPositionY() + 50)
							-- alertTip:setScaleX(0.2)
							self.troopTip:addChild(alertTip)
							self.troopAlerts[troopID].tip=alertTip
							local moveShow=CCMoveTo:create(0.7,ccp(-alertTip:getContentSize().width,alertTip:getPositionY()))
							-- local scaleShow=CCScaleTo:create(1,1,1)
							-- local showArr=CCArray:create()
							-- showArr:addObject(moveShow)
							-- showArr:addObject(scaleShow)
							-- local showAction=CCSpawn:create(showArr)
							local delay=CCDelayTime:create(2)
							local moveHide=CCMoveTo:create(0.7,ccp(0,alertTip:getPositionY()))
							-- local scaleHide=CCScaleTo:create(1,0.2,1)
							-- local hideArr=CCArray:create()
							-- hideArr:addObject(moveHide)
							-- hideArr:addObject(scaleHide)
							-- local hideAction=CCSpawn:create(hideArr)
							local function onActionEnd()
								if(self and self.troopAlerts and troopVo and troopVo.troopID and self.troopAlerts[troopVo.troopID] and self.troopAlerts[troopVo.troopID].tip)then
									self.troopAlerts[troopVo.troopID].tip=tolua.cast(self.troopAlerts[troopVo.troopID].tip,"CCScale9Sprite")
									if(self.troopAlerts[troopVo.troopID].tip)then
										self.troopAlerts[troopVo.troopID].tip:removeFromParentAndCleanup(true)
										self.troopAlerts[troopVo.troopID].tip=nil
									end
								end
							end
							local endFunc=CCCallFunc:create(onActionEnd)
							local acArr=CCArray:create()
							acArr:addObject(moveShow)
							acArr:addObject(delay)
							acArr:addObject(moveHide)
							acArr:addObject(endFunc)
							local seq=CCSequence:create(acArr)
							alertTip:runAction(seq)
						end
					end
				elseif(troopVo.lastEnemyID and troopVo.battleTime~=self.troopAlerts[troopID].time and troopVo.battleTime>self.showTime)then
					if(self.troopAlerts[troopID].tip)then
						self.troopAlerts[troopID].tip=nil
					end
					local enemy
					if(troopVo.lastEnemyID=="0-0-1")then
						enemy={name=getlocal("local_war_npc_name"),allianceName=getlocal(self.cityList[troopVo.cityID].cfg.name)}
					else
						enemy=serverWarLocalFightVoApi:getTroop(troopVo.lastEnemyID)
					end
					if(enemy)then
						--部队icon旁边弹出tip，显示击败了XX
						self.troopAlerts[troopID].time=troopVo.battleTime
						local alertTip=LuaCCScale9Sprite:createWithSpriteFrameName("swl_tip_bg.png",CCRect(20, 20, 40, 45),function ( ... )end)
						local str1=getlocal("serverWarLocal_winTip1").."! "
						if(troopVo.killNum>1)then
							str1=str1..getlocal("serverWarLocal_winTip2",{troopVo.killNum}).."! "
							if(troopVo.killNum>=9)then
								str1=str1..getlocal("serverWarLocal_winTip7").."!"
							elseif(troopVo.killNum>=6)then
								str1=str1..getlocal("serverWarLocal_winTip6").."!"
							elseif(troopVo.killNum>=5)then
								str1=str1..getlocal("serverWarLocal_winTip5").."!"
							elseif(troopVo.killNum>=4)then
								str1=str1..getlocal("serverWarLocal_winTip4").."!"
							elseif(troopVo.killNum>=3)then
								str1=str1..getlocal("serverWarLocal_winTip3").."!"
							end
						end
						local lb1=GetTTFLabelWrap(str1,25,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						local lb2=GetTTFLabelWrap(getlocal("local_war_tipWin",{enemy.allianceName,enemy.name}),25,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
						local tipHeight=math.max(lb1:getContentSize().height + lb2:getContentSize().height + 20,90)
						alertTip:setContentSize(CCSizeMake(440,tipHeight))
						lb1:setColor(G_ColorYellowPro)
						lb1:setAnchorPoint(ccp(0,1))
						lb1:setPosition(20,tipHeight - 10)
						alertTip:addChild(lb1)
						lb2:setAnchorPoint(ccp(0,1))
						lb2:setPosition(20,tipHeight - 10 - lb1:getContentSize().height)
						alertTip:addChild(lb2)
						alertTip:setAnchorPoint(ccp(0,0.5))
						local tipIcon=tolua.cast(self.troopTip:getChildByTag(troopID),"CCSprite")
						alertTip:setPosition(0,tipIcon:getPositionY() + 50)
						-- alertTip:setScaleX(0.2)
						self.troopTip:addChild(alertTip)
						self.troopAlerts[troopID].tip=alertTip
						local moveShow=CCMoveTo:create(0.7,ccp(-alertTip:getContentSize().width,alertTip:getPositionY()))
						-- local scaleShow=CCScaleTo:create(1,1,1)
						-- local showArr=CCArray:create()
						-- showArr:addObject(moveShow)
						-- showArr:addObject(scaleShow)
						-- local showAction=CCSpawn:create(showArr)
						local delay=CCDelayTime:create(2)
						local moveHide=CCMoveTo:create(0.7,ccp(0,alertTip:getPositionY()))
						-- local scaleHide=CCScaleTo:create(1,0.2,1)
						-- local hideArr=CCArray:create()
						-- hideArr:addObject(moveHide)
						-- hideArr:addObject(scaleHide)
						-- local hideAction=CCSpawn:create(hideArr)
						local function onActionEnd()
							if(self and self.troopAlerts and troopVo and troopVo.troopID and self.troopAlerts[troopVo.troopID] and self.troopAlerts[troopVo.troopID].tip)then
								self.troopAlerts[troopVo.troopID].tip=tolua.cast(self.troopAlerts[troopVo.troopID].tip,"CCScale9Sprite")
								if(self.troopAlerts[troopVo.troopID].tip)then
									self.troopAlerts[troopVo.troopID].tip:removeFromParentAndCleanup(true)
									self.troopAlerts[troopVo.troopID].tip=nil
								end
							end
						end
						local endFunc=CCCallFunc:create(onActionEnd)
						local acArr=CCArray:create()
						acArr:addObject(moveShow)
						acArr:addObject(delay)
						acArr:addObject(moveHide)
						acArr:addObject(endFunc)
						local seq=CCSequence:create(acArr)
						alertTip:runAction(seq)
					end
				end
				break
			end
		end
		self:refreshCity()
	elseif(type=="city")then
		self:refreshCity()
	elseif(type=="order")then
		self:showOrder(data.data)
	elseif(type=="point")then
		self:refreshScore()
	elseif(type=="task")then
		self:refreshTask(data.data)
	elseif(type=="road")then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverWarLocal_roadShow"),30)
		for k,v in pairs(self.roadList) do
			v:setVisible(true)
		end
	elseif(type=="boss")then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverWarLocal_killBoss",{data[2],data[1]}),30)
	elseif(type=="over")then
		if self.dataProcessingBg~=nil then
			self.dataProcessingBg:removeFromParentAndCleanup(true)
			self.dataProcessingBg = nil
		end
		if(self.troopIcons)then
			for k,v in pairs(self.troopIcons) do
				v:stopAllActions()
			end
		end
		base:removeFromNeedRefresh(self)
	end
end

function serverWarLocalMapScene:refreshCity(list)
	local keyIndex={}
	local colorTb = { 4,3,1,2 }
	for k,v in pairs(serverWarLocalFightVoApi:getAllianceList()) do
		keyIndex[v.id]=colorTb[v.side] or v.side
	end
	local cityTroopList={}
	local selfAllianceID=base.curZoneID.."-"..playerVoApi:getPlayerAid()
	for k,troopVo in pairs(serverWarLocalFightVoApi:getTroops()) do
		if(troopVo.arriveTime<=base.serverTime and troopVo.canMoveTime<=base.serverTime)then
			if(cityTroopList[troopVo.cityID]==nil)then
				cityTroopList[troopVo.cityID]={}
			end
			if(cityTroopList[troopVo.cityID][troopVo.allianceID])then
				cityTroopList[troopVo.cityID][troopVo.allianceID]=cityTroopList[troopVo.cityID][troopVo.allianceID] + 1
			else
				cityTroopList[troopVo.cityID][troopVo.allianceID]=1
			end
		end
	end
	local function nilFunc( ... )
	end
	if(list==nil)then
		list=self.cityList
	end
	for k,v in pairs(list) do
		local cityIcon=self.cityIconList[k]
		local cityNameBg = tolua.cast(cityIcon:getChildByTag(101),"CCSprite")
		local frame
		if cityNameBg and (v.allianceID~=0)then
			frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("swl_nameBg"..keyIndex[v.allianceID]..".png")
		else
			frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("swl_nameBg0.png")
		end
        if frame then
		    cityNameBg:setDisplayFrame(frame)
        end
		local statusIconName
		if(cityTroopList[k])then
			for allianceID,num in pairs(cityTroopList[k]) do
				if(allianceID~=v.allianceID and num>0)then
					statusIconName="serverWarStatusNew2.png"
					break
				end
			end
			if(statusIconName==nil)then
				statusIconName="serverWarStatusNew1.png"
			end
		else
			statusIconName="serverWarStatusNew1.png"
		end
		local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(statusIconName)
		local cityStatusIcon = tolua.cast(cityIcon:getChildByTag(102),"CCSprite")
		if cityStatusIcon then
            if frame then
			    cityStatusIcon:setDisplayFrame(frame)
            end
			local personNum
			if(cityTroopList[k] and cityTroopList[k][selfAllianceID])then
				personNum = cityTroopList[k][selfAllianceID]
			else
				personNum = 0
			end
			-- 个位数
			local geWeiNum = personNum%10
			-- 十位数
			local shiWeiNum = math.floor(personNum/10)
			-- 个位精灵
			local geWeiSp = tolua.cast(cityStatusIcon:getChildByTag(1001),"CCSprite")
			if geWeiSp then
				local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("swl_number_"..geWeiNum..".png")
                if frame then
                    geWeiSp:setDisplayFrame(frame)
                end
			end
			-- 十位精灵
			if shiWeiNum>0 then
				local shiWeiSp = tolua.cast(cityStatusIcon:getChildByTag(1002),"CCSprite")
				if shiWeiSp==nil then
					local shiWeiSp = CCSprite:createWithSpriteFrameName("swl_number_"..shiWeiNum..".png")
					shiWeiSp:setAnchorPoint(ccp(1,0.5))
					shiWeiSp:setPosition(cityStatusIcon:getContentSize().width/2-1,cityStatusIcon:getContentSize().height/2)
					cityStatusIcon:addChild(shiWeiSp)
					shiWeiSp:setTag(1002)
				else
					local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("swl_number_"..shiWeiNum..".png")
                    if frame then
                        shiWeiSp:setDisplayFrame(frame)
                    end
				end

				geWeiSp:setAnchorPoint(ccp(0,0.5))
				geWeiSp:setPosition(cityStatusIcon:getContentSize().width/2+1,cityStatusIcon:getContentSize().height/2)
			end
		end

		--鹰巢未被攻占的时候会显示防守部队的剩余血量
		if(v.id==self.mapCfg.bossCity)then
		 	if(v.hp>0 and v.allianceID==0 and self.bossHp)then
				self.bossHp=tolua.cast(self.bossHp,"CCSprite")
				local hpProgress=tolua.cast(self.bossHp:getChildByTag(101),"CCProgressTimer")
				hpProgress:setPercentage(v.hp)
			elseif(self.bossHp)then
				self.bossHp=tolua.cast(self.bossHp,"CCSprite")
				self.bossHp:removeFromParentAndCleanup(true)
				self.bossHp=nil
			end
		end
	end
end

function serverWarLocalMapScene:refreshTask()
	local taskData,taskExpireTime=serverWarLocalFightVoApi:getSelfTask()
	if(taskData==nil or type(taskData)~="table")then
		do return end
	end
	local targetCity=self.cityList[taskData[1]]
	if(targetCity==nil)then
		do return end
	end
	local completeTime=taskData[2]
	--如果时间相等, 说明是重复调用, 不做操作
	if(taskExpireTime==self.taskExpireTime and self.taskCompleteTime==completeTime)then
		do return end
	end
	self.taskExpireTime=taskExpireTime
	self.taskCompleteTime=completeTime
	if(self.taskTip==nil)then
		local function onClickTask()
			local taskData,taskExpireTime=serverWarLocalFightVoApi:getSelfTask()
			if(taskData==nil or type(taskData)~="table" or taskExpireTime<base.serverTime)then
				do return end
			end
			local targetCity=self.cityList[taskData[1]]
			self.clayer:setPosition(G_VisibleSizeWidth/2 - targetCity.cfg.pos[1],G_VisibleSizeHeight/2 - targetCity.cfg.pos[2])
			self:checkBound()
		end
		self.taskTip=LuaCCSprite:createWithSpriteFrameName("swl_task_icon.png",onClickTask)
		self.taskTip:setTouchPriority(-(self.layerNum-1)*20-6)
		self.taskTip:setAnchorPoint(ccp(1,1))
		self.taskTip:setPosition(ccp(G_VisibleSizeWidth - 10,G_VisibleSizeHeight - self.titleHeight - 50))
		self.bgLayer:addChild(self.taskTip,5)
		local leftTime=GetTimeStr(taskExpireTime - base.serverTime)
		local lb=GetTTFLabel(leftTime,25)
		lb:setTag(100)
		lb:setColor(G_ColorRed)
		lb:setPosition(ccp(self.taskTip:getContentSize().width/2,-15))
		self.taskTip:addChild(lb)
		local descLb=GetTTFLabelWrap(getlocal("serverWarLocal_taskDesc",{getlocal(targetCity.cfg.name)}),25,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		local tipMv=LuaCCScale9Sprite:createWithSpriteFrameName("localwar_labelBg.png",CCRect(15,8,153,28),function( ... )end)
		tipMv:setTag(101)
		tipMv:setContentSize(CCSizeMake(420,descLb:getContentSize().height + 25))
		tipMv:setAnchorPoint(ccp(0,1))
		tipMv:setPosition(2*self.taskTip:getContentSize().width + 10,-35)
		self.taskTip:addChild(tipMv)
		descLb:setTag(200)
		descLb:setPosition(getCenterPoint(tipMv))
		tipMv:addChild(descLb)
		local icon=CCSprite:createWithSpriteFrameName("swl_task_icon.png")
		icon:setAnchorPoint(ccp(1,0.5))
		icon:setPosition(5,tipMv:getContentSize().height/2)
		tipMv:addChild(icon)
		local circleBg=CCSprite:createWithSpriteFrameName("BlackBg.png")
		circleBg:setTag(316)
		circleBg:setOpacity(0)
		circleBg:setPosition(targetCity.cfg.pos[1],targetCity.cfg.pos[2] - 20)
		self.background:addChild(circleBg,2)
		local circle1=CCSprite:createWithSpriteFrameName("localWar_cmdTarget.png")
		circle1:setPosition(5,5)
		circleBg:addChild(circle1)
		local fadeOut=CCFadeOut:create(0.5)
		local fadeIn=CCFadeIn:create(0.5)
		local acArr=CCArray:create()
		acArr:addObject(fadeOut)
		acArr:addObject(fadeIn)
		local seq=CCSequence:create(acArr)
		circle1:runAction(CCRepeatForever:create(seq))
		local circle2=CCSprite:createWithSpriteFrameName("localWar_cmdTarget.png")
		circle2:setPosition(5,5)
		circleBg:addChild(circle2,1)
		local scaleSmall=CCScaleTo:create(0.5,0.6)
		local scaleBig=CCScaleTo:create(0.5,1)
		local acArr=CCArray:create()
		acArr:addObject(scaleSmall)
		acArr:addObject(scaleBig)
		local seq=CCSequence:create(acArr)
		circle2:runAction(CCRepeatForever:create(seq))		
	else
		local lb=tolua.cast(self.taskTip:getChildByTag(100),"CCLabelTTF")
		lb:setString(GetTimeStr(taskExpireTime - base.serverTime))
		local tipMv=tolua.cast(self.taskTip:getChildByTag(101),"CCScale9Sprite")
		tipMv:stopAllActions()
		local descLb=tolua.cast(tipMv:getChildByTag(200),"CCLabelTTF")
		descLb:setString(getlocal("serverWarLocal_taskDesc",{getlocal(targetCity.cfg.name)}))
		tipMv:setContentSize(CCSizeMake(descLb:getContentSize().width + 20,descLb:getContentSize().height + 10))
		tipMv:setPosition(2*self.taskTip:getContentSize().width + 10,-35)
		descLb:setPosition(getCenterPoint(tipMv))
		local circleBg=tolua.cast(self.background:getChildByTag(316),"CCSprite")
		circleBg:setPosition(targetCity.cfg.pos[1],targetCity.cfg.pos[2] - 20)
	end
	if(taskExpireTime<=base.serverTime or (completeTime and completeTime<=base.serverTime - 5))then
		self.taskTip:setVisible(false)
		self.taskTip:setPositionX(999333)
		local circleBg=tolua.cast(self.background:getChildByTag(316),"CCSprite")
		circleBg:setVisible(false)
	elseif(completeTime and completeTime>=base.serverTime - 5)then
		self.taskTip:setOpacity(0)
		self.taskTip:setPositionX(G_VisibleSizeWidth - 10)
		local lb=tolua.cast(self.taskTip:getChildByTag(100),"CCLabelTTF")
		lb:setOpacity(0)
		local circleBg=tolua.cast(self.background:getChildByTag(316),"CCSprite")
		circleBg:setVisible(false)
		local tipMv=tolua.cast(self.taskTip:getChildByTag(101),"CCScale9Sprite")
		local descLb=tolua.cast(tipMv:getChildByTag(200),"CCLabelTTF")
		descLb:setString(getlocal("serverWarLocal_taskComplete"))
		local moveShow=CCMoveTo:create(0.5,CCPointMake(self.taskTip:getContentSize().width - 420,-35))
		local delay=CCDelayTime:create(5)
		local moveHide=CCMoveTo:create(0.5,ccp(2*self.taskTip:getContentSize().width + 10,-35))
		local function callback()
			self.taskTip:setVisible(false)
		end
		local callfunc=CCCallFunc:create(callback)
		local acArr=CCArray:create()
		acArr:addObject(moveShow)
		acArr:addObject(delay)
		acArr:addObject(moveHide)
		acArr:addObject(callfunc)
		local seq=CCSequence:create(acArr)
		tipMv:runAction(seq)
	else
		self.taskTip:setOpacity(255)
		self.taskTip:setPositionX(G_VisibleSizeWidth - 10)
		local lb=tolua.cast(self.taskTip:getChildByTag(100),"CCLabelTTF")
		lb:setOpacity(255)
		self.taskTip:setVisible(true)
		local tipMv=tolua.cast(self.taskTip:getChildByTag(101),"CCScale9Sprite")
		local moveShow=CCMoveTo:create(0.5,CCPointMake(self.taskTip:getContentSize().width - 420,-35))
		local delay=CCDelayTime:create(5)
		local moveHide=CCMoveTo:create(0.5,ccp(2*self.taskTip:getContentSize().width + 10,-35))
		local acArr=CCArray:create()
		acArr:addObject(moveShow)
		acArr:addObject(delay)
		acArr:addObject(moveHide)
		local seq=CCSequence:create(acArr)
		tipMv:runAction(seq)
		local circleBg=tolua.cast(self.background:getChildByTag(316),"CCSprite")
		circleBg:setVisible(true)
	end
end

function serverWarLocalMapScene:checkTickRevive()
	if(self.troopTip==nil)then
		do return end
	end
	for troopID,troopVo in pairs(self.troops) do
		local leftTime=troopVo.canMoveTime - base.serverTime
		local deadLb=self.troopTip:getChildByTag(100 + troopID)
		if(deadLb)then
			deadLb=tolua.cast(deadLb,"CCLabelTTF")
		end
		if(leftTime>0 and deadLb)then
			deadLb:setString(GetTimeStr(troopVo.canMoveTime - base.serverTime))
		elseif(leftTime<=0 and deadLb)then
			deadLb:removeFromParentAndCleanup(true)
		end
	end
end

function serverWarLocalMapScene:checkShowMask()
	if(base.serverTime<serverWarLocalFightVoApi:getStartTime() or serverWarLocalFightVoApi:checkIsEnd())then
		if(self.beginMask==nil)then
			self.beginMask=CCLayer:create()
			self.bgLayer:addChild(self.beginMask,4)
			local function nilFunc( ... )
			end
			local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
			blackBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
			blackBg:setAnchorPoint(ccp(0,0))
			blackBg:setOpacity(225)
			-- blackBg:setTouchPriority(-(self.layerNum-1)*20-8)
			self.beginMask:addChild(blackBg)
			local startLb1
			if(serverWarLocalFightVoApi:checkIsEnd())then
				startLb1=GetTTFLabelWrap(getlocal("serverWarLocal_status_6"),28,CCSizeMake(G_VisibleSizeWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			else
				startLb1=GetTTFLabelWrap(getlocal("serverwar_battleCountDown"),28,CCSizeMake(G_VisibleSizeWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			end
			startLb1:setColor(G_ColorYellowPro)
			startLb1:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 + 20))
			self.beginMask:addChild(startLb1,1)
			local startLb2=GetTTFLabel(GetTimeStr(serverWarLocalFightVoApi:getStartTime() - base.serverTime),32)
			if(serverWarLocalFightVoApi:checkIsEnd())then
				startLb2:setVisible(false)
			end
			startLb2:setTag(316)
			startLb2:setColor(G_ColorYellowPro)
			startLb2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 25))
			self.beginMask:addChild(startLb2,1)
		else
			local startLb2=tolua.cast(self.beginMask:getChildByTag(316),"CCLabelTTF")
			if(startLb2)then
				local countDown=serverWarLocalFightVoApi:getStartTime() - base.serverTime
				startLb2:setString(GetTimeStr(countDown))
				if(countDown<=10)then
					local scaleTo1=CCScaleTo:create(0.4, 1.2)
					local scaleTo2=CCScaleTo:create(0.4, 1)
					local acArr=CCArray:create()
					acArr:addObject(scaleTo1)
					acArr:addObject(scaleTo2)
					local seq=CCSequence:create(acArr)
					startLb2:runAction(seq)
				end
			end
		end
	else
		if(self.beginMask)then
			self.beginMask:removeFromParentAndCleanup(true)
			self.beginMask=nil
		end
		if(self.gemBtn)then
			self.gemBtn:removeFromParentAndCleanup(true)
			self.gemBtn=nil
		end
	end
end

function serverWarLocalMapScene:revive(troopID)
	if self.troops and self.troops[troopID] and self.troops[troopID].canMoveTime then
		local reviveTime=self.troops[troopID].canMoveTime
		local function reviveCallback()
		end
		serverWarLocalFightVoApi:showRepairDialog(troopID,reviveTime,self.layerNum+1,reviveCallback)
	end
end

function serverWarLocalMapScene:showOrder(order)
	local diff=false
	if(self.orderTipList)then
		for k,v in pairs(order) do
			local cityID=v[1]
			local cityOrder=v[2]
			if(self.orderTipList[cityID]~=cityOrder)then
				diff=true
				break
			end
		end
		if(diff==false)then
			do return end
		end
		for cityID,tip in pairs(self.orderTipList) do
			tip=tolua.cast(tip,"CCScale9Sprite")
			if(tip)then
				tip:removeFromParentAndCleanup(true)
			end
		end
	end
	self.orderTipList={}
	for k,v in pairs(order) do
		local cityID=v[1]
		local cityOrder=v[2]
		local lb=GetTTFLabelWrap(getlocal("local_war_order"..cityOrder),25,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		local function nilFunc( ... )
		end
		local tip=LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png",CCRect(20, 20, 10, 10),nilFunc)
		tip:setContentSize(CCSizeMake(170,lb:getContentSize().height + 10))
		lb:setPosition(getCenterPoint(tip))
		tip:addChild(lb)
		tip:setPosition(ccp(self.cityList[cityID].cfg.pos[1],self.cityList[cityID].cfg.pos[2] + 100))
		self.orderTipList[cityID]=tip
		self.background:addChild(tip,4)
	end
end

function serverWarLocalMapScene:initChat()
	local chatBg,chatMenu=G_initChat(self.bgLayer,self.layerNum,true,3,16,self.functionBarHeight-5)
	chatBg:setTouchPriority(-(self.layerNum-1)*20-8)
	chatBg:setIsSallow(true)
	chatMenu:setTouchPriority(-(self.layerNum-1)*20-8)
	self.chatBg=chatBg
end

function serverWarLocalMapScene:tick()
	if self.tacticsBar then
	    G_updateWarTacticIcon(self.tacticsBar,4)
	end
	if self.chatBg then
		G_setLastChat(self.chatBg,false,3,16)
	end
	self:checkShowMask()
	if(base.serverTime>=serverWarLocalFightVoApi:getStartTime() - 300 and self.gemBtn)then
		self.gemBtn=tolua.cast(self.gemBtn,"CCSprite")
		if(self.gemBtn)then
			self.gemBtn:removeFromParentAndCleanup(true)
			self.gemBtn=nil
		end
	end
	if(base.serverTime<serverWarLocalFightVoApi:getStartTime() or serverWarLocalFightVoApi:checkIsEnd())then
		do return end
	end
	local leftTime=serverWarLocalFightVoApi:getStartTime() + serverWarLocalCfg.maxBattleTime - base.serverTime
	local totalTime=serverWarLocalCfg.maxBattleTime
	self.countDownLb:setString(GetTimeStr(serverWarLocalFightVoApi:getStartTime() + serverWarLocalCfg.maxBattleTime - base.serverTime))
	self.countDownProgress:setPercentage(leftTime/totalTime*100)
	self.battleCDLb:setString(math.max(serverWarLocalFightVoApi:getNextBattleTime() - base.serverTime,0))
	self.battleCDProgress:setPercentage(math.max(serverWarLocalFightVoApi:getNextBattleTime() - base.serverTime,0)/20*100)
	if(self.player and self.player.canMoveTime>base.serverTime)then
		self:checkTickRevive(true)
	else
		self:checkTickRevive(false)
	end
	if(self.taskTip)then
		local lb=tolua.cast(self.taskTip:getChildByTag(100),"CCLabelTTF")
		lb:setString(GetTimeStr(self.taskExpireTime - base.serverTime))
		if(self.taskExpireTime<=base.serverTime and self.taskCompleteTime==nil)then
			self.taskTip:setVisible(false)
			local circleBg=tolua.cast(self.background:getChildByTag(316),"CCSprite")
			circleBg:setVisible(false)
		end
	end

	-- 判断是否战斗结算
	local leftTime = math.max(serverWarLocalFightVoApi:getNextBattleTime() - base.serverTime,0)
	if leftTime<=4 then
		-- 第二次开始显示数据处理
		if self.processCount>0 then
			self:showDataProcessing()
		else
			self.isShowProcess = true
			-- 第一次初始化不显示数据处理
			self.processCount = self.processCount + 1

			self.dataProcessingBgTmp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
			self.dataProcessingBgTmp:setTouchPriority(-(self.layerNum-1)*20-7)
			self.dataProcessingBgTmp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
			self.dataProcessingBgTmp:setAnchorPoint(ccp(0,0))
			self.dataProcessingBgTmp:setPosition(ccp(0,0))
			self.bgLayer:addChild(self.dataProcessingBgTmp,6)

			local label = GetTTFLabel(getlocal("serverWarLocal_init_map"),30)
			label:setAnchorPoint(ccp(0.5,0.5))
			label:setPosition(getCenterPoint(self.dataProcessingBgTmp))
			label:setColor(G_ColorServerLocalBlue)
			self.dataProcessingBgTmp:addChild(label)
		end
	else
		self.isShowProcess = false
		self:hideDataProcessing()
		self.processCount = 1
	end
end

-- 显示数据处理中
function serverWarLocalMapScene:showDataProcessing()
	-- 正在显示战斗结算中
	if self.isShowProcess==true then
		do return end
	else
		self.isShowProcess = true
	end

	-- 显示开炮动画
	local function showAction()
		
		local bgSp = tolua.cast(self.dataProcessingBg:getChildByTag(99),"CCSprite")
		if bgSp then

			local fadeTime = 0.2

			local fadeIn1 = CCFadeIn:create(fadeTime)
			bgSp:runAction(fadeIn1)

			local lineSp = tolua.cast(self.dataProcessingBg:getChildByTag(100),"CCSprite")
			if lineSp then 
				fadeIn1 = CCFadeIn:create(fadeTime)
				lineSp:runAction(fadeIn1)
			end

			local lightSp = tolua.cast(self.dataProcessingBg:getChildByTag(101),"CCSprite")
			if lightSp then 
				local delayTime = CCDelayTime:create(fadeTime)
				local move = CCMoveTo:create(0.5,ccp(self.dataProcessingBg:getContentSize().width+lightSp:getContentSize().width/2,lightSp:getPositionY()))
				local seq = CCSequence:createWithTwoActions(delayTime,move)
				lightSp:runAction(seq)
			end

			local function getAnimate(picStr,len,time)
				local pzArr=CCArray:create()
			    for kk=1,len do
			        local nameStr = picStr..kk..".png"
			        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
			        pzArr:addObject(frame)
			    end
			    local animation=CCAnimation:createWithSpriteFrames(pzArr)
			    animation:setDelayPerUnit(time)
			    local animate=CCAnimate:create(animation)
			    return animate
			end

			local fleetSp = tolua.cast(self.dataProcessingBg:getChildByTag(102),"CCSprite")
			if fleetSp then
				local delayTime = CCDelayTime:create(fadeTime)
				local move = CCMoveTo:create(0.3,ccp(self.dataProcessingBg:getContentSize().width-fleetSp:getContentSize().width+40,fleetSp:getPositionY()))
				local delayTime11 = CCDelayTime:create(10*0.08+0.15+(0.08+0.04+13*0.05)*2+0.15-0.3)
				local fleetFadeOut = CCFadeOut:create(0.5)
				local acArr = CCArray:create()
				acArr:addObject(delayTime)
				acArr:addObject(move)
				local seq = CCSequence:create(acArr)
				fleetSp:runAction(seq)

				local waveSp1 = tolua.cast(fleetSp:getChildByTag(103),"CCSprite")
				if waveSp1 then
					delayTime = CCDelayTime:create(fadeTime)
					local action = getAnimate("swl_load_wave_",10,0.08)
					local fadeOut = CCFadeOut:create(0.15)
					acArr = CCArray:create()
					acArr:addObject(delayTime)
					acArr:addObject(action)
					acArr:addObject(fadeOut)
					seq = CCSequence:create(acArr)
					waveSp1:setOpacity(255)
					waveSp1:runAction(seq)
				end

				local function showFireHandler(sprite)

					local function fireAction(sprite,diffX,diffY,time)
						local fireDelay = CCDelayTime:create(time or 0)
						local move1 = CCMoveBy:create(0.08,ccp(diffX,-diffY))
						local move2 = CCMoveBy:create(0.04,ccp(-diffX,diffY))
						local function fire()
							local fireSp1 = tolua.cast(sprite:getChildByTag(200),"CCSprite")
							if fireSp1 then
								local fireAc = getAnimate("swl_load_fire_",13,0.05)
								local fadeOut = CCFadeOut:create(0.15)
								local fireSeq = CCSequence:createWithTwoActions(fireAc,fadeOut)
								fireSp1:setOpacity(255)
								fireSp1:runAction(fireSeq)
								self:mapShake()
							end
						end
						local fireFunc = CCCallFunc:create(fire)
						acArr = CCArray:create()
						acArr:addObject(fireDelay)
						acArr:addObject(move1)
						acArr:addObject(move2)
						acArr:addObject(fireFunc)
						local fireSeq = CCSequence:create(acArr)
						sprite:runAction(fireSeq)
					end

					local gunSp1 = tolua.cast(fleetSp:getChildByTag(105),"CCSprite")
					if gunSp1 then
						fireAction(gunSp1,gunSp1:getContentSize().width*2/3,gunSp1:getContentSize().height*2/3)
					end

					local gunSp2 = tolua.cast(fleetSp:getChildByTag(106),"CCSprite")
					if gunSp2 then
						fireAction(gunSp2,gunSp2:getContentSize().width*3/4,gunSp2:getContentSize().height*3/4,0.08+0.04+13*0.05)
					end
				end

				local waveSp2 = tolua.cast(fleetSp:getChildByTag(104),"CCSprite")
				if waveSp2 then
					delayTime = CCDelayTime:create(fadeTime)
					local action = getAnimate("swl_load_wave_",10,0.08)
					local fadeOut = CCFadeOut:create(0.15)
					local fireFunc = CCCallFunc:create(showFireHandler)
					acArr = CCArray:create()
					acArr:addObject(delayTime)
					acArr:addObject(action)
					acArr:addObject(fadeOut)
					acArr:addObject(fireFunc)
					seq = CCSequence:create(acArr)
					waveSp2:setOpacity(255)
					waveSp2:runAction(seq)
				end
			end
		end
	end

	if self.dataProcessingBg==nil then
		self.dataProcessingBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
		self.dataProcessingBg:setTouchPriority(-(self.layerNum-1)*20-7)
		self.dataProcessingBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
		self.dataProcessingBg:setAnchorPoint(ccp(0,0))
		self.dataProcessingBg:setPosition(ccp(0,0))
		self.bgLayer:addChild(self.dataProcessingBg,6)

		-- 背景
		local bgSp = CCSprite:createWithSpriteFrameName("swl_load_bg.png")
		bgSp:setAnchorPoint(ccp(0.5,0.5))
		bgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+80))
		bgSp:setOpacity(0)
		bgSp:setTag(99)
		self.dataProcessingBg:addChild(bgSp,1)

		-- 底线
		local lineSp = CCSprite:createWithSpriteFrameName("swl_load_line.png")
		lineSp:setAnchorPoint(ccp(0.5,0.5))
		lineSp:setPosition(ccp(self.dataProcessingBg:getContentSize().width/2,bgSp:getPositionY()-bgSp:getContentSize().height/2))
		lineSp:setOpacity(0)
		lineSp:setTag(100)
		self.dataProcessingBg:addChild(lineSp,10)

		-- 滑动炫光
		local lightSp = CCSprite:createWithSpriteFrameName("swl_load_light.png")
		lightSp:setAnchorPoint(ccp(0.5,0.5))
		lightSp:setPosition(ccp(-lightSp:getContentSize().width/2,bgSp:getPositionY()-bgSp:getContentSize().height/2))
		lightSp:setTag(101)
		self.dataProcessingBg:addChild(lightSp,11)

		-- 大船
		local fleetSp = CCSprite:createWithSpriteFrameName("swl_load_fleet.png")
		fleetSp:setAnchorPoint(ccp(0,0))
		fleetSp:setPosition(ccp(self.dataProcessingBg:getContentSize().width,bgSp:getPositionY()-bgSp:getContentSize().height/2+10))
		fleetSp:setTag(102)
		self.dataProcessingBg:addChild(fleetSp,3)

		-- 船后静态波浪
		local staticWaveSp1 = CCSprite:createWithSpriteFrameName("swl_load_static_wave_2.png")
		staticWaveSp1:setAnchorPoint(ccp(0,0))
		staticWaveSp1:setPosition(ccp(-50,0))
		fleetSp:addChild(staticWaveSp1,-1)

		-- 船前静态波浪
		local staticWaveSp2 = CCSprite:createWithSpriteFrameName("swl_load_static_wave_1.png")
		staticWaveSp2:setAnchorPoint(ccp(0,0))
		staticWaveSp2:setPosition(ccp(-6,-10))
		fleetSp:addChild(staticWaveSp2,1)

		-- 船身后的波浪
		local waveDownSp = CCSprite:createWithSpriteFrameName("swl_load_wave_1.png")
		waveDownSp:setAnchorPoint(ccp(0,0.5))
		waveDownSp:setPosition(ccp(-40,-13))
		waveDownSp:setRotation(-29)
		waveDownSp:setTag(103)
		fleetSp:addChild(waveDownSp,-1)

		-- 船身前的波浪
		local waveUpSp = CCSprite:createWithSpriteFrameName("swl_load_wave_1.png")
		waveUpSp:setAnchorPoint(ccp(0,0.5))
		waveUpSp:setPosition(ccp(-40,22))
		waveUpSp:setTag(104)
		fleetSp:addChild(waveUpSp,2)

		-- 第1炮管
		local gunSp1 = CCSprite:createWithSpriteFrameName("swl_load_gun_2.png")
		gunSp1:setAnchorPoint(ccp(1,0))
		gunSp1:setPosition(ccp(237,135))
		gunSp1:setTag(105)
		fleetSp:addChild(gunSp1,-1)

		-- 第1炮火
		local fireSp1 = CCSprite:createWithSpriteFrameName("swl_load_fire_1.png")
		fireSp1:setAnchorPoint(ccp(1,0.5))
		fireSp1:setPosition(ccp(3,gunSp1:getContentSize().height))
		fireSp1:setTag(200)
		fireSp1:setRotation(45)
		fireSp1:setOpacity(0)
		gunSp1:addChild(fireSp1,2)

		-- 第2炮管
		local gunSp2 = CCSprite:createWithSpriteFrameName("swl_load_gun_1.png")
		gunSp2:setAnchorPoint(ccp(1,0))
		gunSp2:setPosition(ccp(188,118))
		gunSp2:setTag(106)
		fleetSp:addChild(gunSp2,-1)

		-- 第2炮火
		local fireSp2 = CCSprite:createWithSpriteFrameName("swl_load_fire_1.png")
		fireSp2:setAnchorPoint(ccp(1,0.5))
		fireSp2:setPosition(ccp(3,gunSp2:getContentSize().height))
		fireSp2:setTag(200)
		fireSp2:setRotation(30)
		fireSp2:setOpacity(0)
		gunSp2:addChild(fireSp2,2)

		local label = GetTTFLabel(getlocal("serverWarLocal_status_6"),30)
		label:setAnchorPoint(ccp(0.5,1))
		label:setPosition(ccp(self.dataProcessingBg:getContentSize().width/2,bgSp:getPositionY()-bgSp:getContentSize().height/2-5))
		label:setColor(G_ColorServerLocalBlue)
		self.dataProcessingBg:addChild(label)
	else
		local bgSp = tolua.cast(self.dataProcessingBg:getChildByTag(99),"CCSprite")
		if bgSp then
			bgSp:setOpacity(0)
		end

		local lineSp = tolua.cast(self.dataProcessingBg:getChildByTag(100),"CCSprite")
		if lineSp then 
			lineSp:setOpacity(0)
		end

		local lightSp = tolua.cast(self.dataProcessingBg:getChildByTag(101),"CCSprite")
		if lightSp then 
			lightSp:setOpacity(0)
		end

		local fleetSp = tolua.cast(self.dataProcessingBg:getChildByTag(102),"CCSprite")
		if fleetSp then
			fleetSp:setPosition(ccp(self.dataProcessingBg:getContentSize().width,bgSp:getPositionY()-bgSp:getContentSize().height/2+10))
		end

		self.dataProcessingBg:setPosition(ccp(0,0))
		self.dataProcessingBg:setVisible(true)
	end
	-- 显示动画
	showAction()
end

-- 不显示数据处理中
function serverWarLocalMapScene:hideDataProcessing()
	if self.dataProcessingBg then
		self.dataProcessingBg:setPosition(ccp(-9999,-9999))
		self.dataProcessingBg:setVisible(false)
	end

	if self.dataProcessingBgTmp then
		self.dataProcessingBgTmp:removeFromParentAndCleanup(true)
		self.dataProcessingBgTmp = nil
	end
end

-- 屏幕震动
function serverWarLocalMapScene:mapShake()
    self.ShakeStTime=G_getCurDeviceMillTime()
end

-- 每帧执行
function serverWarLocalMapScene:fastTick()
	if self.ShakeStTime~=0 and (G_getCurDeviceMillTime()-self.ShakeStTime)<=13*50 then
         self.isShakeing=true
         local rndx =3-(deviceHelper:getRandom()/100)*10
         local rndy =3-(deviceHelper:getRandom()/100)*10
         self.bgLayer:setPosition(ccp(rndx,rndy))
    else
         if self.isShakeing==true then
             self.bgLayer:setPosition(ccp(0,0))
             self.isShakeing=false
         end
    end
end

function serverWarLocalMapScene:close()
	base:removeFromNeedRefresh(self)

	eventDispatcher:removeEventListener("serverWarLocal.battle",self.eventListener)
	self.eventListener=nil
	base:removeFromNeedRefresh(self)

	for k,v in pairs(base.commonDialogOpened_WeakTb) do
       if v and v.setDisplay then
          v:setDisplay(true) --显示原有的所有commonDialog面板
       end
    end
	
	self.layerNum=nil
	self.fireList=nil
	self.bgLayer:removeFromParentAndCleanup(true)
	self.bgLayer=nil
	self.firstOldPos=nil
	self.secondOldPos=nil
	self.touchArr=nil
	self.isShow=false
	self.chatBg=nil
	self.roadList=nil
	self.cityList=nil
	self.cityIconList=nil
	self.beginMask=nil
	self.functionBar=nil
	self.arrow=nil
	self.showTime=nil
	self.mapIndex=nil
	self.mapCfg=nil
	self.troops=nil
	self.troopIcons=nil
	self.troopTip=nil
	self.selectedTroopID=nil
	self.troopAlerts=nil
	self.taskTip=nil
	self.orderTipList=nil
	self.taskExpireTime=0
	self.taskCompleteTime=0

	self.processCount = 0
	if self.dataProcessingBg~=nil then
		self.dataProcessingBg:removeFromParentAndCleanup(true)
		self.dataProcessingBg = nil
	end
	self.ShakeStTime = 0
	self.isShakeing = false
	self.isShowProcess = false
	self.tacticsBar = nil

	base.pauseSync = false -- 恢复同步资源

	spriteController:removePlist("public/serverWarLocal/serverWarLocalCity.plist")
	spriteController:removeTexture("public/serverWarLocal/serverWarLocalCity.png")

	spriteController:removeTexture("public/serverWarLocal/serverWarLocalMapBg.jpg")

	spriteController:removePlist("public/localWar/localWar2.plist")
	spriteController:removeTexture("public/localWar/localWar2.png")

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroImage.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/serverWarLocal/serverWarLocalRoad.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverWarLocal/serverWarLocalRoad.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/serverWarLocal/serverWarLocalImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverWarLocal/serverWarLocalImage2.pvr.ccz")
end
