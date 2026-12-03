oceanExpeditionDialogTab1={}

function oceanExpeditionDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
		
	nc.topLayer = nil
	nc.matchStatus = -1

    G_ap("public/killRace/killRaceImage")

	return nc
end

function oceanExpeditionDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTopContent()

	local function refreshListener(event,data)
        if self.bgLayer~=nil and self.bgLayer:isVisible()==true then
            self:initTopContent()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("oe.mainTab.refresh",refreshListener)
	return self.bgLayer
end

function oceanExpeditionDialogTab1:initTopContent()

	if self.topLayer~=nil then
		self.topLayer:removeFromParentAndCleanup(true)
		self.topLayer = nil
	end

	self.topLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    self.topLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.topLayer:setAnchorPoint(ccp(0.5,0.5))
    self.topLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.topLayer:setOpacity(0)
    self.bgLayer:addChild(self.topLayer)

    local mapHeight = 325
    if G_VisibleSizeHeight==960 then
    	mapHeight = 281
    end

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local mapSp=CCSprite:create("public/oceanExpedition/oceanExpeditionBg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	mapSp:setAnchorPoint(ccp(0.5,1))
    mapSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-170)
    mapSp:setScaleY(mapHeight/mapSp:getContentSize().height)
	self.topLayer:addChild(mapSp)

   	local function showInfoHandler()
	    if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime()
	    end
	    PlayEffect(audioCfg.mouseClick)
	    oceanExpeditionVoApi:openHelpDialog(self.layerNum+1,1)
	end
	local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
	infoItem:setAnchorPoint(ccp(1,0.5))
	infoItem:setPosition(G_VisibleSizeWidth-40,G_VisibleSizeHeight-210)

	local infoMenu = CCMenu:createWithItem(infoItem)
	infoMenu:setPosition(0,0)
	infoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.topLayer:addChild(infoMenu)

	local statusBg = CCSprite:createWithSpriteFrameName("killRace_header_bg.png")
    statusBg:setAnchorPoint(ccp(0.5,0.5))
    statusBg:setPosition(G_VisibleSizeWidth/2,infoItem:getPositionY())
    self.topLayer:addChild(statusBg)

    local fontSize = 23
    local fontWidth = 150
    local posX = 40
    local posY = mapSp:getPositionY() - mapHeight - 5
    local diffY = 10
    local serverFontDiff = 0
    local btnScale = 0.85
    if G_VisibleSizeHeight>960 then
    	diffY = 35
    	posY = posY - 10
    	serverFontDiff = 10
    	btnScale = 1
    end

    self.statusLb = GetTTFLabelWrap("",fontSize-2,CCSizeMake(statusBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.statusLb:setAnchorPoint(ccp(0.5,1))
    self.statusLb:setPosition(statusBg:getContentSize().width/2,statusBg:getContentSize().height-3)
    statusBg:addChild(self.statusLb)

    self.leftTimeLb = GetTTFLabelWrap("",fontSize-2,CCSizeMake(statusBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.leftTimeLb:setAnchorPoint(ccp(0.5,0))
    self.leftTimeLb:setPosition(statusBg:getContentSize().width/2,3)
    statusBg:addChild(self.leftTimeLb)

    local dateBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    dateBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-45,60))
    dateBgSp:setAnchorPoint(ccp(0.5,0))
    dateBgSp:setPosition(G_VisibleSizeWidth/2,mapSp:getPositionY() - mapHeight)
    self.topLayer:addChild(dateBgSp)

    local dateFontLb = GetTTFLabelWrap(getlocal("activity_timeLabel")..":",fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    dateFontLb:setAnchorPoint(ccp(0,0.5))
    dateFontLb:setPosition(posX,dateBgSp:getContentSize().height/2)
    dateBgSp:addChild(dateFontLb)

    local st,et = oceanExpeditionVoApi:getTime()
    local dateLb = GetTTFLabelWrap(G_getDateStr(st,true,false).." ~ "..G_getDateStr(et,true,false),fontSize,CCSizeMake(G_VisibleSizeWidth-posX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    dateLb:setAnchorPoint(ccp(0,0.5))
    dateLb:setPosition(dateFontLb:getPositionX()+dateFontLb:getContentSize().width+5,dateFontLb:getPositionY())
    dateBgSp:addChild(dateLb)

    local headerBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
    headerBg:setAnchorPoint(ccp(0.5,1))
    headerBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.topLayer:addChild(headerBg)

    local signNeedFontLb = GetTTFLabelWrap(getlocal("oceanExpedition_signup_need_1"),fontSize,CCSizeMake(headerBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    signNeedFontLb:setAnchorPoint(ccp(0.5,0.5))
    signNeedFontLb:setPosition(getCenterPoint(headerBg))
    signNeedFontLb:setColor(G_ColorGreen)
    headerBg:addChild(signNeedFontLb)

    posY = posY - headerBg:getContentSize().height - diffY

    local signNeedLb = GetTTFLabelWrap(getlocal("oceanExpedition_signup_need_2",{oceanExpeditionCfg.levelLimit}),fontSize,CCSizeMake(G_VisibleSizeWidth-posX*2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    signNeedLb:setAnchorPoint(ccp(0.5,1))
    signNeedLb:setPosition(G_VisibleSizeWidth/2,posY)
    self.topLayer:addChild(signNeedLb)

	posY = posY - signNeedLb:getContentSize().height - diffY

	local headerBg1 = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
    headerBg1:setAnchorPoint(ccp(0.5,1))
    headerBg1:setPosition(G_VisibleSizeWidth/2,posY)
    self.topLayer:addChild(headerBg1)

	local serverFontLb = GetTTFLabelWrap(getlocal("oceanExpedition_server"),fontSize,CCSizeMake(headerBg1:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    serverFontLb:setAnchorPoint(ccp(0.5,0.5))
    serverFontLb:setPosition(getCenterPoint(headerBg))
    serverFontLb:setColor(G_ColorGreen)
    headerBg1:addChild(serverFontLb)

    local serverList = oceanExpeditionVoApi:getServerList()
    local serverPosY = headerBg1:getPositionY() - headerBg1:getContentSize().height - 20 - serverFontDiff
    for k,v in pairs(serverList) do
    	local serverNameLb = GetTTFLabelWrap(GetServerNameByID(v),fontSize,CCSizeMake(185,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	    serverNameLb:setAnchorPoint(ccp(0.5,1))
	    serverNameLb:setPosition(G_VisibleSizeWidth/2 + math.pow(-1,k%2)*120,serverPosY-math.floor((k-1)/2)*(30+serverFontDiff))
	    self.topLayer:addChild(serverNameLb)

	    posY = serverNameLb:getPositionY() - serverNameLb:getContentSize().height
    end

    posY = posY - 20 - serverFontDiff

    -- 当前比赛状态及剩余时间
    local matchStatus,leftTime = oceanExpeditionVoApi:getStatus()
    self.matchStatus = matchStatus
    -- 我的职位
    local myJob = oceanExpeditionVoApi:getMyJob()
    if matchStatus>0 then
    	if matchStatus<5 then -- 报名+竞选
			local signStatus = oceanExpeditionVoApi:getSignUpStatus()
			if matchStatus==1 and signStatus==0 and myJob==0 then -- 报名期 并且未报名状态

				local function signUpHandler()
				    if G_checkClickEnable()==false then
				        do
				            return
				        end
				    else
				        base.setWaitTime=G_getCurDeviceMillTime()
				    end
				    PlayEffect(audioCfg.mouseClick)
				    local function signUpCallBack()
				    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_email_title9"),28)
				    	self:initTopContent()
				    end
				    oceanExpeditionVoApi:signUp(signUpCallBack)
				end
				local signItem = GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",signUpHandler,nil,getlocal("allianceWar_sign"),G_getLS(28,25))
				signItem:setAnchorPoint(ccp(0.5,1))
				signItem:setPosition(G_VisibleSizeWidth/2,posY)
				signItem:setScale(btnScale)

				local signMenu = CCMenu:createWithItem(signItem)
				signMenu:setPosition(0,0)
				signMenu:setTouchPriority(-(self.layerNum-1)*20-4)
				self.topLayer:addChild(signMenu)

			else
				local allMenu = CCMenu:create()

				local signInfo = nil
				if matchStatus<=2 then
					local function signInfoHandler()
					    if G_checkClickEnable()==false then
					        do
					            return
					        end
					    else
					        base.setWaitTime=G_getCurDeviceMillTime()
					    end
					    PlayEffect(audioCfg.mouseClick)
					    oceanExpeditionVoApi:showApplyInfoSmallDialog(self.layerNum+1,self.parent,3)
					end
					signInfo = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",signInfoHandler,nil,getlocal("oceanExpedition_sign_info"),G_getLS(25,20))
					signInfo:setAnchorPoint(ccp(0.5,1))
					signInfo:setPosition(G_VisibleSizeWidth/2,posY)
					signInfo:setScale(btnScale)

					allMenu:addChild(signInfo)
				end
				
				
				-- 竞选元帅
				local function signBossHandler()
				    if G_checkClickEnable()==false then
				        do
				            return
				        end
				    else
				        base.setWaitTime=G_getCurDeviceMillTime()
				    end
				    PlayEffect(audioCfg.mouseClick)

				    local canMaster = oceanExpeditionVoApi:getCanMaster()
				    if canMaster~=1 then
				    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_sign_prompt_4"),28)
				    	do return end
				    end
				    -- 竞选之前，需要先设置部队
				    if oceanExpeditionVoApi:checkClickerJob()==false then
				    	do return end
				    end
				    -- 已经是元帅了，则不能在参与竞选
				    if myJob==1 then
				    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_sign_prompt_5"),28)
				    	do return end
				    end
				    -- 竞选回调
				    local function masterCallBack()
				    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_sign_prompt_3"),28)
			    		self:initTopContent()
			    	end
			    	local matchStatus = oceanExpeditionVoApi:getStatus()
				    if matchStatus<3 then -- 竞选元帅
				    	if signStatus==1 then -- 已经竞选元帅
				    		oceanExpeditionVoApi:showApplyInfoSmallDialog(self.layerNum+1,self,1)
				    	else
					    	oceanExpeditionVoApi:requestMaster(masterCallBack)
					    end
					elseif matchStatus<5 then -- 申请队长
				    	if signStatus==2 then -- 已经竞选队长
				    		oceanExpeditionVoApi:showApplyInfoSmallDialog(self.layerNum+1,self,2)
				    	else
					    	oceanExpeditionVoApi:requestTeamLeader(masterCallBack)
					    end
				    end
				end
				local btnStr = ""
				if matchStatus==1 or matchStatus==2 then -- 可以竞选元帅
					btnStr = getlocal("oceanExpedition_sign_btn_1")
					if signStatus==1 then
						btnStr = getlocal("oceanExpedition_sign_applyInfo1")
					end
				elseif matchStatus==3 or matchStatus==4 then -- 可以竞选队长
					btnStr = getlocal("oceanExpedition_sign_btn_2")
					if signStatus==2 then
						btnStr = getlocal("oceanExpedition_sign_applyInfo2")
					end
				end
				local signBoss = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",signBossHandler,nil,btnStr,G_getLS(25,20))
				signBoss:setAnchorPoint(ccp(0.5,1))
				
				signBoss:setScale(btnScale)

				if signInfo then
					signInfo:setPositionX(G_VisibleSizeWidth/2-120)
					signBoss:setPosition(G_VisibleSizeWidth/2+120,posY)
				else
					signBoss:setPosition(G_VisibleSizeWidth/2,posY)
				end

				if matchStatus==2 or matchStatus==4 then
					signBoss:setEnabled(false)
				end

				allMenu:addChild(signBoss)

				allMenu:setPosition(0,0)
				allMenu:setTouchPriority(-(self.layerNum-1)*20-4)
				self.topLayer:addChild(allMenu)

			end
		elseif matchStatus<7 then -- 队伍调整期
			local function operateHandler()
			    if G_checkClickEnable()==false then
			        do
			            return
			        end
			    else
			        base.setWaitTime=G_getCurDeviceMillTime()
			    end
			    PlayEffect(audioCfg.mouseClick)
			    if oceanExpeditionVoApi:checkClickerJob()==false then
			    	do return end
			    end
			    local matchStatus = oceanExpeditionVoApi:getStatus()
			    if matchStatus==5 then
				    if myJob==1 then
				    	oceanExpeditionVoApi:showServerTeamsDialog(self.layerNum+1)
				    elseif myJob==2 then
				    	oceanExpeditionVoApi:showServerTeamInfoDialog(self.layerNum+1,oceanExpeditionVoApi:getMyTeamId(),true)
				    else
				    	if oceanExpeditionVoApi:getMyTeamId()<100 then 
				    		oceanExpeditionVoApi:showServerTeamInfoDialog(self.layerNum+1,oceanExpeditionVoApi:getMyTeamId(),true)
				    	else
				    		oceanExpeditionVoApi:showServerTeamsDialog(self.layerNum+1)
				    	end
				    end
				elseif matchStatus==6 then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_status_prompt"),28)
			    	do return end
				end
			end
			local btnStr = ""
			if matchStatus==5 or matchStatus==6 then
				if myJob<=0 then
					btnStr = getlocal("oceanExpedition_manage_btn_3")
				else
					btnStr = getlocal("oceanExpedition_manage_btn_"..myJob)
				end
				-- 队员已经有队伍了
				if myJob==3 and oceanExpeditionVoApi:getMyTeamId()<100 then
					btnStr = getlocal("oceanExpedition_manage_btn_2")
				end
			else
				btnStr = getlocal("oceanExpedition_battle_btn")
			end
			local operateItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,nil,btnStr,G_getLS(25,20))
			operateItem:setAnchorPoint(ccp(0.5,1))
			operateItem:setPosition(G_VisibleSizeWidth/2,posY)
			operateItem:setScale(btnScale)
			if matchStatus==6 then -- 队伍调整期无法点击
				operateItem:setEnabled(false)
			end
			local allMenu = CCMenu:createWithItem(operateItem)
			allMenu:setPosition(0,0)
			allMenu:setTouchPriority(-(self.layerNum-1)*20-4)
			self.topLayer:addChild(allMenu)
		elseif matchStatus==7 then -- 战斗期
			local function operateHandler()
			    if G_checkClickEnable()==false then
			        do
			            return
			        end
			    else
			        base.setWaitTime=G_getCurDeviceMillTime()
			    end
			    PlayEffect(audioCfg.mouseClick)
                if oceanExpeditionVoApi:checkMyServerOut()==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_setTroop_prompt_6"),28)
                    do return end
                end
			    local flag,leftTime = oceanExpeditionVoApi:checkIsFighting()
			    -- 备战期
				if flag==false and leftTime>(oceanExpeditionCfg.advanceTime) then
					if oceanExpeditionVoApi:checkCanWatchBattleWait()==true then
						oceanExpeditionVoApi:showBattleWaitDialog(self.layerNum+1,self.parent)
					elseif oceanExpeditionVoApi:getMyTeamId()>0 and oceanExpeditionVoApi:getMyTeamId()<100 then
						oceanExpeditionVoApi:showServerTeamInfoDialog(self.layerNum+1,oceanExpeditionVoApi:getMyTeamId(),true) 
					else
						smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_battle_prompt_1"),28)
				    	do return end
					end
				else -- 战斗中
					if oceanExpeditionVoApi:checkCanEnterBattleGround()==true then
						oceanExpeditionVoApi:showBattleGroundDialog(self.layerNum+1)
					else
						smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_battle_prompt_2"),28)
				    	do return end
					end
				end
			end

			local btnStr = getlocal("oceanExpedition_battle_btn")
			local operateItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,nil,btnStr,G_getLS(25,20))
			operateItem:setAnchorPoint(ccp(0.5,1))
			operateItem:setPosition(G_VisibleSizeWidth/2,posY)
			operateItem:setScale(btnScale)

			local allMenu = CCMenu:createWithItem(operateItem)
			allMenu:setPosition(0,0)
			allMenu:setTouchPriority(-(self.layerNum-1)*20-4)
			self.topLayer:addChild(allMenu)
		end
	end

    local function shopHandler()
	    if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime()
	    end
	    PlayEffect(audioCfg.mouseClick)
	    local flag,leftTime = oceanExpeditionVoApi:checkIsFighting()
	    if flag==true or (flag==false and leftTime<=600) then
	    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_shop_prompt_4"),28)
	    	do return end
	    end
	    oceanExpeditionVoApi:showShopDialog(self.layerNum+1)
	end
	local shopItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",shopHandler,nil,getlocal("market"),25)
	shopItem:setAnchorPoint(ccp(0.5,0.5))
	shopItem:setPosition(G_VisibleSizeWidth/4-40,65)
	-- shopItem:setScale(0.85)

	local function cheerHandler()
	    if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime()
	    end
	    PlayEffect(audioCfg.mouseClick)
	    oceanExpeditionVoApi:showMoraleDialog(self.layerNum+1)
	end
	local cheerItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",cheerHandler,nil,getlocal("oceanExpedition_cheer"),25)
	cheerItem:setAnchorPoint(ccp(0.5,0.5))
	cheerItem:setPosition(G_VisibleSizeWidth/2,65)
	-- cheerItem:setScale(0.85)

	local function memberHandler()
	    if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime()
	    end
	    PlayEffect(audioCfg.mouseClick)
	    if oceanExpeditionVoApi:getStatus()<=2 then
	    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_member_prompt"),28)
	    	do return end
	    end
	    oceanExpeditionVoApi:showFeatsDialog(self.layerNum+1)
	end
	local memberItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",memberHandler,nil,getlocal("oceanExpedition_member"),G_getLS(25,20))
	memberItem:setAnchorPoint(ccp(0.5,0.5))
	memberItem:setPosition(G_VisibleSizeWidth*3/4+40,65)
	-- memberItem:setScale(0.85)

	local allMenu = CCMenu:createWithItem(shopItem)
	allMenu:addChild(cheerItem)
	allMenu:addChild(memberItem)
	allMenu:setPosition(0,0)
	allMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.topLayer:addChild(allMenu)
	
	base:addNeedRefresh(self)
end

function oceanExpeditionDialogTab1:tick()
	local matchStatus,leftTime = oceanExpeditionVoApi:getStatus()
	if self.matchStatus~=matchStatus then
		self.matchStatus = matchStatus
		if self.bgLayer~=nil then
            self:initTopContent()
        end
		do return end
	end
	-- 刷新状态及剩余时间
	if self.leftTimeLb and self.statusLb then
		
		local statusStr = ""
		local lbColor = G_ColorWhite
	    if matchStatus==-1 then
	    	statusStr = getlocal("backstage4002")
	    elseif matchStatus==7 then
	    	local isFighting,leftTime1 = oceanExpeditionVoApi:checkIsFighting()
	    	leftTime = leftTime1 
	    	if isFighting==true then
	    		statusStr = getlocal("oceanExpedition_status_7_2")
	    	else
	    		statusStr = getlocal("oceanExpedition_status_7_1")
	    	end
	    else
	    	statusStr = getlocal("oceanExpedition_status_"..matchStatus)
	    end
	    self.statusLb:setString(statusStr)
		self.leftTimeLb:setString(GetTimeStrForFleetSlot(leftTime))
		self.leftTimeLb:setColor(lbColor)
	end
end

function oceanExpeditionDialogTab1:dispose()
	eventDispatcher:removeEventListener("oe.mainTab.refresh",self.refreshListener)
	base:removeFromNeedRefresh(self)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self.topLayer = nil


	self = nil
	
    G_ap("public/killRace/killRaceImage")

	CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverWarLocal/sceneBg.jpg")
end




