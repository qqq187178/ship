oceanExpeditionDialogTab2={}

function oceanExpeditionDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
	nc.scheduleList = nil

	nc.contentBg = nil -- 用于刷新，防止策划后期变卦
	
	return nc
end

function oceanExpeditionDialogTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parentf
	
	-- 对阵列表
	self.scheduleList = oceanExpeditionVoApi:getScheduleList() or {}
	-- 初始化对阵列表
	self:initContent()

	local function rewardHandler()
	    if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime()
	    end
	    PlayEffect(audioCfg.mouseClick)
	    oceanExpeditionVoApi:showRewardDialog(self.layerNum+1)
	end
	local rewardItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",rewardHandler,nil,getlocal("award"),25)
	rewardItem:setAnchorPoint(ccp(0.5,0.5))
	rewardItem:setPosition(G_VisibleSizeWidth/4-40,65)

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

	local function rankHandler()
	    if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime()
	    end
	    PlayEffect(audioCfg.mouseClick)
	    oceanExpeditionVoApi:showRankDialog(self.layerNum+1)
	end
	local rankItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",rankHandler,nil,getlocal("alienMines_rank"),25)
	rankItem:setAnchorPoint(ccp(0.5,0.5))
	rankItem:setPosition(G_VisibleSizeWidth*3/4+40,65)

	local allMenu = CCMenu:createWithItem(rewardItem)
	allMenu:addChild(cheerItem)
	allMenu:addChild(rankItem)
	allMenu:setPosition(0,0)
	allMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(allMenu)

	local posY = G_VisibleSizeHeight-200
	for k=1,oceanExpeditionVoApi:getBattleDayNum() do

		local roundLb = GetTTFLabelWrap(getlocal("oceanExpedition_round_name",{k}),G_t4,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	    roundLb:setAnchorPoint(ccp(0.5,1))
	    roundLb:setPosition(G_VisibleSizeWidth-150,posY)
	    self.bgLayer:addChild(roundLb)

	    local time = oceanExpeditionVoApi:getTime() + (oceanExpeditionCfg["matchTime"..k]-1)*86400 + oceanExpeditionCfg.matchTime[1][1]*3600 + oceanExpeditionCfg.matchTime[1][2]*60
	    local timeLb = GetTTFLabelWrap(G_getDateStr(time,true,false),G_t5,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	    timeLb:setAnchorPoint(ccp(0.5,1))
	    timeLb:setPosition(G_VisibleSizeWidth-150,roundLb:getPositionY()-roundLb:getContentSize().height-5)
	    self.bgLayer:addChild(timeLb)

	    posY = timeLb:getPositionY() - timeLb:getContentSize().height - 10
	end

	return self.bgLayer
end

function oceanExpeditionDialogTab2:initContent()

	if self.scheduleList==nil or SizeOfTable(self.scheduleList)<=0 then

		do return end
	end

	if self.contentBg~=nil then
		self.contentBg:removeFromParentAndCleanup(true)
		self.contentBg = nil
	end

	self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0.5,0.5))
    self.contentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)

    local maxHeight = G_VisibleSizeHeight-165-125
    local serverNameCount = oceanExpeditionVoApi:getServerNum()
    local rowHeight = maxHeight/serverNameCount
    local sPosX = 35
    local sPosY = G_VisibleSizeHeight-200
    local centerPosY = G_VisibleSizeHeight - 165 - rowHeight*(serverNameCount/2)
    local rPosX = 0
    local serverNameSpTb = {}

    -- 冠军服务器名称背景
    local winnerNameBgSp = LuaCCSprite:createWithSpriteFrameName("oe_winner_bg.png",function()end)
	winnerNameBgSp:setAnchorPoint(ccp(1,0.5))
	if serverNameCount==8 and G_VisibleSizeHeight~=960 then
		winnerNameBgSp:setPosition(G_VisibleSizeWidth-sPosX,centerPosY-8)
	else
		winnerNameBgSp:setPosition(G_VisibleSizeWidth-sPosX,centerPosY+2)
	end
	winnerNameBgSp:setTag(295)
	self.contentBg:addChild(winnerNameBgSp,2)

	local nowRoundIdx = oceanExpeditionVoApi:getMatchRound()

	local function addDisplayItem(parent,itemTb,matchIdx,displayIdx,isWinner,posX,posY)
		if nowRoundIdx<=matchIdx then
			isWinner = false
		end
		local function displayHandler(tag)
		    if G_checkClickEnable()==false then
		        do
		            return
		        end
		    else
		        base.setWaitTime=G_getCurDeviceMillTime()
		    end
		    PlayEffect(audioCfg.mouseClick)
		    self:showDetail(tag,displayIdx)
		end
		local infoItem = GetButtonItem("oe_display_btn.png","oe_display_btn_down.png","oe_display_btn_down.png",displayHandler)
		infoItem:setAnchorPoint(ccp(0.5,0.5))
		infoItem:setPosition(posX,posY)
		parent:addChild(infoItem)
		table.insert(itemTb,infoItem)

		if isWinner==true then
			infoItem:setTag(matchIdx*10+displayIdx)
		else
			infoItem:setVisible(false)
			infoItem:setEnabled(false)
		end
		if displayIdx then
			displayIdx = displayIdx + 1
		end
		return displayIdx
	end

	local bigWinnerName = getlocal("alliance_info_content")
	if serverNameCount==2 then

	    -- 左侧参赛服务器名称背景
	    for k=1,serverNameCount do

	    	local nameBgSp = LuaCCSprite:createWithSpriteFrameName("oe_server_bg.png",function()end)
			nameBgSp:setAnchorPoint(ccp(0,0.5))
			if k==1 then
				nameBgSp:setPosition(sPosX,centerPosY+120)
			else
				nameBgSp:setPosition(sPosX,centerPosY-120)
			end
			self.contentBg:addChild(nameBgSp,2)

			table.insert(serverNameSpTb,nameBgSp)

			rPosX = sPosX + nameBgSp:getContentSize().width
	    end

	    local lineWidth = 116
		local lineHeight = 122

		local displayTb = {}
		local idx = 1
		local displayIdx = 1
		local infoMenu = CCMenu:create()
		for k,v in pairs(serverNameSpTb) do

			local isWinner = self:checkWin(self.scheduleList[idx][k],idx+1)
			local picName = "oe_schedule_line_1.png" 
			if isWinner==true and nowRoundIdx>idx then
				picName = "oe_schedule_line_2.png"
			end

			local lineSp1 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp1:setAnchorPoint(ccp(0,0.5))
		    lineSp1:setPosition(v:getPositionX()+v:getContentSize().width-2,v:getPositionY()+5)
		    lineSp1:setScaleX(lineWidth/lineSp1:getContentSize().width)
		    self.contentBg:addChild(lineSp1,1)
		    
		    local lineSp2 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp2:setAnchorPoint(ccp(0,0.5))
		    lineSp2:setScaleX(lineHeight/lineSp1:getContentSize().width)
		    lineSp2:setPosition(lineSp1:getPositionX()+lineWidth,lineSp1:getPositionY())
		    self.contentBg:addChild(lineSp2,1)
		    if k%2==0 then
			    lineSp2:setRotation(-90)
			    lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()-2)
			else
				lineSp2:setRotation(90)
				lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()+2)
			end
			if self.scheduleList[idx+1]==nil and k%2==0 then
				displayIdx = addDisplayItem(infoMenu,displayTb,idx,displayIdx,nil,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY()+lineHeight)
			else
				if isWinner==true then
					displayIdx = addDisplayItem(infoMenu,displayTb,idx,displayIdx,isWinner,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY() - math.pow(-1,(k-1)%2)*lineHeight)
				end
			end
		end
		infoMenu:setPosition(0,0)
		infoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
		self.contentBg:addChild(infoMenu,2)

		for k,v in pairs(displayTb) do

			local picName = "oe_schedule_line_1.png" 
			if self.scheduleList[2] and #self.scheduleList[2]>0 and nowRoundIdx>idx then
				picName = "oe_schedule_line_2.png" 
			end

			local lineSp1 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp1:setAnchorPoint(ccp(0,0.5))
		    lineSp1:setPosition(v:getPositionX()-3,v:getPositionY())
		    lineSp1:setScaleX(lineWidth/lineSp1:getContentSize().width)
		    self.contentBg:addChild(lineSp1)

		end

		if self.scheduleList[2] and self.scheduleList[2][1] and nowRoundIdx>idx then
			bigWinnerName = GetServerNameByID(self.scheduleList[2][1])
		end

	elseif serverNameCount==4 then

		sPosY = sPosY - 47
		local lineWidth = 80
		local lineHeight = 109
		if G_VisibleSizeHeight==960 then
			sPosY = sPosY + 20
			lineHeight = 87
		end
		-- 左侧参赛服务器名称背景
	    for k=1,serverNameCount do

	    	local nameBgSp = LuaCCSprite:createWithSpriteFrameName("oe_server_bg.png",function()end)
			nameBgSp:setAnchorPoint(ccp(0,0.5))
			nameBgSp:setPosition(sPosX,sPosY-rowHeight*(k-1)-nameBgSp:getContentSize().height/2)
			self.contentBg:addChild(nameBgSp,2)

			table.insert(serverNameSpTb,nameBgSp)

			rPosX = sPosX + nameBgSp:getContentSize().width
	    end


		local displayTb = {}
		local infoMenu = CCMenu:create()
		local idx=1
		local displayIdx = 1
		for k,v in pairs(serverNameSpTb) do

			local isWinner = self:checkWin(self.scheduleList[idx][k],idx+1)
			local picName = "oe_schedule_line_1.png" 
			if isWinner==true and nowRoundIdx>idx then
				picName = "oe_schedule_line_2.png"
			end

			local lineSp1 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp1:setAnchorPoint(ccp(0,0.5))
		    lineSp1:setPosition(v:getPositionX()+v:getContentSize().width-2,v:getPositionY()+5)
		    lineSp1:setScaleX(lineWidth/lineSp1:getContentSize().width)
		    self.contentBg:addChild(lineSp1)
		    
		    local lineSp2 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp2:setAnchorPoint(ccp(0,0.5))
		    lineSp2:setScaleX(lineHeight/lineSp1:getContentSize().width)
		    lineSp2:setPosition(lineSp1:getPositionX()+lineWidth,lineSp1:getPositionY())
		    self.contentBg:addChild(lineSp2)

		    if k%2==0 then
			    lineSp2:setRotation(-90)
			    lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()-2)
			else
				lineSp2:setRotation(90)
				lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()+2)
			end
			if self.scheduleList[idx+1]==nil and k%2==0 then
				displayIdx = addDisplayItem(infoMenu,displayTb,idx,displayIdx,nil,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY()+lineHeight)
			else
				if isWinner==true then
					displayIdx = addDisplayItem(infoMenu,displayTb,idx,displayIdx,isWinner,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY() - math.pow(-1,(k-1)%2)*lineHeight)
				end
			end
		end

		idx = idx + 1
		displayIdx = 1
		local displayTb1 = {}
		for k,v in pairs(displayTb) do

			local winnerId = self:getWinnerId(v:getTag())
			local isWinner = self:checkWin(winnerId,idx+1)
			local picName = "oe_schedule_line_1.png" 
			if isWinner==true and nowRoundIdx>idx then
				picName = "oe_schedule_line_2.png" 
			end

			local lineSp1 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp1:setAnchorPoint(ccp(0,0.5))
		    lineSp1:setPosition(v:getPositionX()-3,v:getPositionY())
		    lineSp1:setScaleX(lineWidth/lineSp1:getContentSize().width)
		    self.contentBg:addChild(lineSp1)

		    local lineSp2 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp2:setAnchorPoint(ccp(0,0.5))
		    lineSp2:setScaleX(lineHeight*2/lineSp1:getContentSize().width)
		    lineSp2:setPosition(lineSp1:getPositionX()+lineWidth,lineSp1:getPositionY())
		    self.contentBg:addChild(lineSp2)

		    if k%2==0 then
			    lineSp2:setRotation(-90)
			    lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()-2)
			
			else
				lineSp2:setRotation(90)
				lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()+2)
			end
			if self.scheduleList[idx+1]==nil and k%2==0 then
				displayIdx = addDisplayItem(infoMenu,displayTb1,idx,displayIdx,nil,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY()+lineHeight*2)
			else
				if isWinner==true then
					displayIdx = addDisplayItem(infoMenu,displayTb1,idx,displayIdx,isWinner,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY() - math.pow(-1,(k-1)%2)*lineHeight*2)
				end
			end
		end
		for k,v in pairs(displayTb1) do

			local picName = "oe_schedule_line_1.png" 

			if self.scheduleList[3] and #self.scheduleList[3]>0 and nowRoundIdx>idx then
				picName = "oe_schedule_line_2.png" 
			end

			local lineSp1 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp1:setAnchorPoint(ccp(0,0.5))
		    lineSp1:setPosition(v:getPositionX()-3,v:getPositionY())
		    lineSp1:setScaleX(lineWidth/lineSp1:getContentSize().width)
		    self.contentBg:addChild(lineSp1)

		end

		if self.scheduleList[3] and self.scheduleList[3][1] and nowRoundIdx>idx then
			bigWinnerName = GetServerNameByID(self.scheduleList[3][1])
		end

		infoMenu:setPosition(0,0)
		infoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
		self.contentBg:addChild(infoMenu,2)
	elseif serverNameCount==8 then	

		local lineWidth = 60
		local lineHeight = 55
		if G_VisibleSizeHeight==960 then
			sPosY = sPosY + 15
			lineHeight = 43
		end

		-- 左侧参赛服务器名称背景
	    for k=1,serverNameCount do

	    	local nameBgSp = LuaCCSprite:createWithSpriteFrameName("oe_server_bg.png",function()end)
			nameBgSp:setAnchorPoint(ccp(0,0.5))
			nameBgSp:setPosition(sPosX,sPosY-rowHeight*(k-1)-nameBgSp:getContentSize().height/2)
			self.contentBg:addChild(nameBgSp,2)

			table.insert(serverNameSpTb,nameBgSp)

			rPosX = sPosX + nameBgSp:getContentSize().width
	    end

		local displayTb = {}
		local infoMenu = CCMenu:create()
		local idx=1
		local displayIdx = 1
		-- 8个服务器
		for k,v in pairs(serverNameSpTb) do

			local isWinner = self:checkWin(self.scheduleList[idx][k],idx+1)
			local picName = "oe_schedule_line_1.png" 
			if isWinner==true and nowRoundIdx>idx then
				picName = "oe_schedule_line_2.png"
			end

			local lineSp1 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp1:setAnchorPoint(ccp(0,0.5))
		    lineSp1:setPosition(v:getPositionX()+v:getContentSize().width-2,v:getPositionY()+5)
		    lineSp1:setScaleX(lineWidth/lineSp1:getContentSize().width)
		    self.contentBg:addChild(lineSp1)
		    
		    local lineSp2 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp2:setAnchorPoint(ccp(0,0.5))
		    lineSp2:setScaleX(lineHeight/lineSp1:getContentSize().width)
		    lineSp2:setPosition(lineSp1:getPositionX()+lineWidth,lineSp1:getPositionY())
		    self.contentBg:addChild(lineSp2)
		    if k%2==0 then
			    lineSp2:setRotation(-90)
			    lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()-2)
			else
				lineSp2:setRotation(90)
				lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()+2)
			end

			if self.scheduleList[idx+1]==nil and k%2==0 then
				displayIdx = addDisplayItem(infoMenu,displayTb,idx,displayIdx,nil,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY()+lineHeight)
			else
				if isWinner==true then
					displayIdx = addDisplayItem(infoMenu,displayTb,idx,displayIdx,isWinner,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY() - math.pow(-1,(k-1)%2)*lineHeight)
				end
			end
		end

		idx = idx + 1

		local displayTb1 = {}
		displayIdx = 1
		-- 8进4
		for k,v in pairs(displayTb) do

			local winnerId = self:getWinnerId(v:getTag())

			local isWinner = self:checkWin(winnerId,idx+1)
			local picName = "oe_schedule_line_1.png" 
			if isWinner==true and nowRoundIdx>idx then
				picName = "oe_schedule_line_2.png" 
			end

			local lineSp1 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp1:setAnchorPoint(ccp(0,0.5))
		    lineSp1:setPosition(v:getPositionX()-3,v:getPositionY())
		    lineSp1:setScaleX(lineWidth/lineSp1:getContentSize().width)
		    self.contentBg:addChild(lineSp1)

		    local lineSp2 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp2:setAnchorPoint(ccp(0,0.5))
		    lineSp2:setScaleX(lineHeight*2/lineSp1:getContentSize().width)
		    lineSp2:setPosition(lineSp1:getPositionX()+lineWidth,lineSp1:getPositionY())
		    self.contentBg:addChild(lineSp2)

		    if k%2==0 then
			    lineSp2:setRotation(-90)
			    lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()-2)
			else
				lineSp2:setRotation(90)
				lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()+2)
			end

			if self.scheduleList[idx+1]==nil and k%2==0 then
				displayIdx = addDisplayItem(infoMenu,displayTb1,idx,displayIdx,nil,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY()+lineHeight*2)
			else
				if isWinner==true then
					displayIdx = addDisplayItem(infoMenu,displayTb1,idx,displayIdx,isWinner,lineSp1:getPositionX()+lineWidth,lineSp1:getPositionY() - math.pow(-1,(k-1)%2)*lineHeight*2)
				end
			end
		end

		idx = idx + 1

		local displayTb2 = {}
		displayIdx = 1
		for k,v in pairs(displayTb1) do
			local winnerId = self:getWinnerId(v:getTag())
			local isWinner = self:checkWin(winnerId,idx+1)
			local picName = "oe_schedule_line_1.png" 
			if isWinner==true and nowRoundIdx>idx then
				picName = "oe_schedule_line_2.png" 
			end

			local lineSp1 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp1:setAnchorPoint(ccp(0,0.5))
		    lineSp1:setPosition(v:getPositionX()-3,v:getPositionY())
		    lineSp1:setScaleX(lineWidth/lineSp1:getContentSize().width)
		    self.contentBg:addChild(lineSp1)

		    local lineSp2 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp2:setAnchorPoint(ccp(0,0.5))
		    lineSp2:setScaleX(lineHeight*4/lineSp1:getContentSize().width)
		    lineSp2:setPosition(lineSp1:getPositionX()+lineWidth,lineSp1:getPositionY())
		    self.contentBg:addChild(lineSp2)

		    if k%2==0 then
			    lineSp2:setRotation(-90)
			    lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()-2)
			else
				lineSp2:setRotation(90)
				lineSp2:setPosition(lineSp2:getPositionX()-1,lineSp2:getPositionY()+2)
			end

			if self.scheduleList[idx+1]==nil and k%2==0 then
				displayIdx = addDisplayItem(infoMenu,displayTb2,idx,displayIdx,nil,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY()+lineHeight*4)
			else
				if isWinner==true then
					displayIdx = addDisplayItem(infoMenu,displayTb2,idx,displayIdx,isWinner,lineSp1:getPositionX()+lineWidth,lineSp2:getPositionY() - math.pow(-1,(k-1)%2)*lineHeight*4)
				end
			end
		end

		for k,v in pairs(displayTb2) do

			local picName = "oe_schedule_line_1.png" 

			if self.scheduleList[4] and #self.scheduleList[4]>0 and nowRoundIdx>idx then
				picName = "oe_schedule_line_2.png" 
			end

			local lineSp1 = CCSprite:createWithSpriteFrameName(picName)
		    lineSp1:setAnchorPoint(ccp(0,0.5))
		    lineSp1:setPosition(v:getPositionX()-3,v:getPositionY())
		    lineSp1:setScaleX(lineWidth/lineSp1:getContentSize().width)
		    self.contentBg:addChild(lineSp1)

		end

		if self.scheduleList[4] and self.scheduleList[4][1] and nowRoundIdx>idx then
		    bigWinnerName = GetServerNameByID(self.scheduleList[4][1])
		end

		infoMenu:setPosition(0,0)
		infoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
		self.contentBg:addChild(infoMenu,2)
	end

	-- 添加服务器名称
	for k,v in pairs(serverNameSpTb) do
		local serverNameStr = getlocal("alliance_info_content")
		if self.scheduleList[1][k] and self.scheduleList[1][k]>0 then
			serverNameStr = GetServerNameByID(self.scheduleList[1][k])
		end
		local serverNameLb = GetTTFLabelWrap(serverNameStr,G_t4,CCSizeMake(v:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    serverNameLb:setAnchorPoint(ccp(0.5,0.5))
	    serverNameLb:setPosition(v:getContentSize().width/2,v:getContentSize().height/2+4)
	    v:addChild(serverNameLb)
	end

	local serverNameLb = GetTTFLabelWrap(bigWinnerName,G_t4,CCSizeMake(winnerNameBgSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    serverNameLb:setAnchorPoint(ccp(0.5,0.5))
    serverNameLb:setPosition(winnerNameBgSp:getContentSize().width/2,winnerNameBgSp:getContentSize().height/2+4)
    winnerNameBgSp:addChild(serverNameLb)

end

function oceanExpeditionDialogTab2:checkWin(serverId,idx)
	local bRet = false
	if self.scheduleList and self.scheduleList[idx] then
		for k,v in pairs(self.scheduleList[idx]) do
			if serverId==v then
				bRet = true
			end
		end
	end
	return bRet
end

function oceanExpeditionDialogTab2:getWinnerId(id)
	local matchId = math.floor(id/10)
	local displayIdx = id%10
	local id1,id2=0,0
	if self.scheduleList and self.scheduleList[matchId] and self.scheduleList[matchId][displayIdx*2-1] and self.scheduleList[matchId][displayIdx*2] then
		id1,id2=self.scheduleList[matchId][displayIdx*2-1],self.scheduleList[matchId][displayIdx*2]
		if self:checkWin(id1,matchId+1)==true then
			return id1,id2
		end 
		if self:checkWin(id2,matchId+1)==true then
			return id2,id1
		end
	end
end

function oceanExpeditionDialogTab2:showDetail(tag)
	local roundIdx = math.floor(tag/10)
	local groudIdx = tag%10
	oceanExpeditionVoApi:showServerResultSmallDialog(self.layerNum+1,self,roundIdx,groudIdx)
end

function oceanExpeditionDialogTab2:tick()
   
end

function oceanExpeditionDialogTab2:checkRefresh()
	self:initContent()
end

function oceanExpeditionDialogTab2:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self.contentBg = nil
	
	self = nil
end