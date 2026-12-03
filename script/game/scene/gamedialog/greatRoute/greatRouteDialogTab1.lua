greatRouteDialogTab1={}

function greatRouteDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
		
	nc.topLayer = nil
	nc.matchStatus = -1

    G_ap("public/killRace/killRaceImage")
	return nc
end

function greatRouteDialogTab1:init(layerNum,parent)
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

function greatRouteDialogTab1:initTopContent()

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
	local mapSp=CCSprite:create("public/greatRoute/greatRouteIndexBg.jpg")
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
	    greatRouteVoApi:showHelpDialog(self.layerNum+1,1)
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

    local st,et = greatRouteVoApi:getTime()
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

    local signNeedLb = GetTTFLabelWrap(getlocal("greatRoute_signup_need",{greatRouteCfg.main.allianceLevel}),fontSize,CCSizeMake(G_VisibleSizeWidth-posX*2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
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

    local serverList = greatRouteVoApi:getServerList()
    local listLen = #serverList
    local oneRowNum = math.min(listLen,4)
    local cellWidth = G_VisibleSizeWidth-50
    local cellHeight = 35
    local cellNum = math.ceil(SizeOfTable(serverList)/oneRowNum)
    local serverIdPosXTb = G_getIconSequencePosx(2,cellWidth/oneRowNum,cellWidth/2,oneRowNum)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    local maxRowNum = 4
    if G_VisibleSizeHeight==960 then
    	maxRowNum = 3
    end
    maxRowNum = math.min(cellNum,maxRowNum)
    blackBg:setContentSize(CCSize(G_VisibleSizeWidth-50,cellHeight*maxRowNum+10))
    blackBg:setPosition(G_VisibleSizeWidth/2,headerBg1:getPositionY() - headerBg1:getContentSize().height - 15 - serverFontDiff)
    blackBg:setOpacity(0)
    self.topLayer:addChild(blackBg)

    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for i=1,oneRowNum do
            	local serverIdx = idx*oneRowNum+i
            	local serverInfo = serverList[serverIdx]
            	if serverInfo then
            		local serverIdLb = GetTTFLabel("S"..serverInfo,G_t5)
	                serverIdLb:setAnchorPoint(ccp(0.5,0.5))
	                serverIdLb:setPosition(serverIdPosXTb[i],cellHeight/2)
	                cell:addChild(serverIdLb)
            	end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    local listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,blackBg:getContentSize().height-10),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    blackBg:addChild(listTv)

    posY = blackBg:getPositionY()-blackBg:getContentSize().height - 20 - serverFontDiff

    -- 当前比赛状态及剩余时间
    local matchStatus,leftTime = greatRouteVoApi:getStatus()
    self.matchStatus = matchStatus
    if matchStatus>=0 and matchStatus<=2 then -- 报名期和比赛期有按钮
    	local function operateHandler()
		    if G_checkClickEnable()==false then
		        do
		            return
		        end
		    else
		        base.setWaitTime=G_getCurDeviceMillTime()
		    end
		    PlayEffect(audioCfg.mouseClick)
		    if matchStatus==0 then
		    	if allianceMemberVoApi:checkMemberRoleByUid(playerVoApi:getUid())==false then
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_allot_prompt"),28)
					do return end
		    	end
			    local function confirm()
			    	local function signUpCallBack()
				    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarteam_signup_success"),28)
				    	self:initTopContent()
				    end
				    greatRouteVoApi:signUp(signUpCallBack)
			    end
			    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("greatRoute_signup_prompt",{greatRouteCfg.main.wealthCost}),nil,self.layerNum+1)
			else
				if greatRouteVoApi:checkSetTroops()==false then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("greatRoute_prompt2"),28)
					do return end
				end
				greatRouteVoApi:showMapDialog(self.layerNum+1)
			end
		end
		local btnStr = getlocal("allianceWar_sign")
		if matchStatus>0 then -- 已经报名
			btnStr = getlocal("greatRoute_enter_map")
		else
			if greatRouteVoApi:checkSignUp()==true then
				btnStr = getlocal("dimensionalWar_has_signup")
			end
		end
		local signItem = GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",operateHandler,nil,btnStr,27)
		signItem:setAnchorPoint(ccp(0.5,1))
		signItem:setPosition(G_VisibleSizeWidth/2,posY)
		signItem:setScale(btnScale)

		local signMenu = CCMenu:createWithItem(signItem)
		signMenu:setPosition(0,0)
		signMenu:setTouchPriority(-(self.layerNum-1)*20-4)
		self.topLayer:addChild(signMenu)
		if (matchStatus==0 and greatRouteVoApi:checkSignUp()==true) or matchStatus==2 then -- 已经报名
			signItem:setEnabled(false)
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
	    greatRouteVoApi:showShopDialog(self.layerNum+1)
	end
	local shopItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",shopHandler,nil,getlocal("market"),25)
	shopItem:setAnchorPoint(ccp(0.5,0.5))
	shopItem:setPosition(G_VisibleSizeWidth/4-40,65)

	local function rewardHandler()
	    if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime()
	    end
	    PlayEffect(audioCfg.mouseClick)
	    greatRouteVoApi:showRewardDialog(self.layerNum+1)
	end
	local rewardItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",rewardHandler,nil,getlocal("super_weapon_challenge_reward_preview"),25)
	rewardItem:setAnchorPoint(ccp(0.5,0.5))
	rewardItem:setPosition(G_VisibleSizeWidth/2,65)

	local function rankHandler()
	    if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime()
	    end
	    PlayEffect(audioCfg.mouseClick)
	    greatRouteVoApi:showRankDialog(self.layerNum+1)
	end
	local rankItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",rankHandler,nil,getlocal("mainRank"),25)
	rankItem:setAnchorPoint(ccp(0.5,0.5))
	rankItem:setPosition(G_VisibleSizeWidth*3/4+40,65)

	local allMenu = CCMenu:createWithItem(shopItem)
	allMenu:addChild(rewardItem)
	allMenu:addChild(rankItem)
	allMenu:setPosition(0,0)
	allMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.topLayer:addChild(allMenu)
	
	base:addNeedRefresh(self)
end

function greatRouteDialogTab1:tick()
	local matchStatus,leftTime = greatRouteVoApi:getStatus()
	if self.matchStatus~=matchStatus then
		self.matchStatus = matchStatus
		if self.bgLayer~=nil then
            self:initTopContent()
        end
		do return end
	end
	-- -- 刷新状态及剩余时间
	if self.leftTimeLb and self.statusLb then
		
		local statusStr = ""
		local lbColor = G_ColorWhite
	    if matchStatus==-1 then
	    	statusStr = getlocal("backstage4002")
	    else
	    	statusStr = getlocal("greatRoute_status_"..matchStatus)
	    	if matchStatus==1 then
	    		lbColor = G_ColorRedFlower
	    	end
	    end
	    self.statusLb:setString(statusStr)
		self.leftTimeLb:setString(GetTimeStrForFleetSlot(leftTime))
		self.leftTimeLb:setColor(lbColor)
	end
end

function greatRouteDialogTab1:dispose()

	base:removeFromNeedRefresh(self)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self.topLayer = nil


	self = nil

    G_rp("public/killRace/killRaceImage")


	CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverWarLocal/sceneBg.jpg")
end




