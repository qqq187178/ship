--世界争霸战斗面板
platWarBattleDialog=smallDialog:new()

--param data: platWarBattleVo
--param isPMatch: true是积分赛, 非true是淘汰赛
-- memoryBid : 纪念碑 赛期id
function platWarBattleDialog:new(data,isPMatch,reportData,memoryBid)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=530
	self.dialogHeight=670

	nc.data=data
	nc.roundID=data.roundID
	nc.battleIndex=data.battleID
	nc.reportData=reportData
	nc.memoryBid = memoryBid
	if memoryBid ~= nil then
		isPMatch = false
	end
	nc.isPMatch=isPMatch
	if isPMatch==true then
		if data.roundIndex then
			nc.roundID=data.roundIndex
		end
	end
	return nc
end

function platWarBattleDialog:init(layerNum)
	self.isTouch=nil
	self.layerNum=layerNum
	self.dialogLayer=CCLayer:create()
	self:initContent()
	self:show()
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function platWarBattleDialog:initContent()

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),function()end)
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	local function close()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
	self.closeBtn:setPosition(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height)
	dialogBg:addChild(self.closeBtn)
	
	local titleLb=GetTTFLabel(getlocal("allianceWar_battleReport"),G_t4)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
	dialogBg:addChild(titleLb,1)

	local posY=self.dialogHeight-70
	local title1
	if(self.isPMatch)then
		title1=getlocal("world_war_sub_title11")
	else
		title1=getlocal("serverwar_knockoutMath")
	end

	local title2=""
	if(self.isPMatch)then
		local rIndex=""
		if self.reportData and self.reportData.roundIndex then
			rIndex=self.reportData.roundIndex
		end
		title2=getlocal("serverwar_battle_num",{rIndex})
	else
		if(self.roundID<5)then
			local groupID,groupStr=platWarVoApi:getGroupIDByBIDAndRID(self.roundID,self.battleIndex)
			title2=getlocal("world_war_scheduleTitle",{"",groupStr})
		end
		if(self.roundID<4)then
			title2=title2.." "..getlocal("world_war_knockOutDesc",{math.pow(2,5-self.roundID),math.pow(2,4-self.roundID)})
		elseif(self.roundID==4)then
			title2=title2.." "..getlocal("world_war_groupChampion")
		elseif(self.roundID==5)then
			title2=title2.." "..getlocal("world_war_semifinal")
		elseif(self.roundID==6)then
			if(self.data.battleID==1)then
				title2=title2.." "..getlocal("world_war_typeFinal",{""})
			else
				title2=title2.." "..getlocal("world_war_3rdFight")
			end
		end
	end
	local titleLb2=GetTTFLabel(title1..getlocal("buyGoldDiscounts6")..title2,20)
	titleLb2:setColor(G_subTitleColor)
	titleLb2:setPosition(self.dialogWidth/2,posY)
	dialogBg:addChild(titleLb2)

	posY = titleLb2:getPositionY() - titleLb2:getContentSize().height/2 - 10

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_betVsBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(self.dialogWidth / 2, posY)
    self.bgLayer:addChild(jpgBgSp)

    posY = posY - 35

	local roundStatus
	if self.memoryBid ~= nil then
		roundStatus = 30
	else
		if(self.isPMatch)then
			roundStatus=30
		else
			roundStatus=platWarVoApi:getRoundStatus(self.roundID)
		end
	end
	for k = 1, 2 do
		local playerBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function ()end)
        playerBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        playerBg:setContentSize(CCSizeMake(self.dialogWidth / 2, 170))
        playerBg:setOpacity(0)
        local params = {}
        if k == 1 then
            playerBg:setAnchorPoint(ccp(0, 1))
            playerBg:setPosition(10, posY)
            params.posX = 15
        else
            playerBg:setAnchorPoint(ccp(1, 1))
            playerBg:setPosition(self.dialogWidth - 10, posY - 15)
            params.posX = playerBg:getContentSize().width - 95
        end
        dialogBg:addChild(playerBg)
        
        local playerData = self.data["player"..k]
        
        if playerData then
            
            params.posY = playerBg:getContentSize().height - 5
            params.headWidth = 80
            params.parent = playerBg
            params.pic = playerData.pic
            params.border = playerData.bpic == nil and "" or playerData.bpic
            params.add = playerData.apic == nil and "" or playerData.apic
            G_addPhotoCommon(params)
            
            local alignTmp = kCCTextAlignmentLeft
            local anchorTmp = ccp(0, 1)
            local posTmp = {ccp(params.posX + params.headWidth + 5, params.posY), ccp(params.posX, params.posY - params.headWidth - 5)}
            local fontWidth = {100, 220}
            if k == 2 then
                alignTmp = kCCTextAlignmentRight
                anchorTmp = ccp(1, 1)
                posTmp = {ccp(params.posX - 5, params.posY), ccp(params.posX + params.headWidth, params.posY - params.headWidth - 5)}
            end

            if(roundStatus==30)then
				local medalSp
				if(self.data.winnerID==self.data["id"..k])then
					medalSp=CCSprite:createWithSpriteFrameName("platWar_result1.png")
				else
					medalSp=CCSprite:createWithSpriteFrameName("platWar_result2.png")
				end
				medalSp:setScale(0.8)
				if k == 1 then
					medalSp:setAnchorPoint(ccp(0,1))
					medalSp:setPosition(posTmp[2].x,params.posY-params.headWidth-10)

					posTmp[2].x = posTmp[2].x + medalSp:getContentSize().width*0.8
				else
					medalSp:setAnchorPoint(ccp(1,1))
					medalSp:setPosition(posTmp[2].x,params.posY-params.headWidth-10)

					posTmp[2].x = posTmp[2].x - medalSp:getContentSize().width*0.8
				end
				playerBg:addChild(medalSp,2)
			end

			local forceLb = GetTTFLabelWrap(getlocal("platWar_power", {FormatNumber(playerData.power)}), G_getLS(20, 16), CCSizeMake(fontWidth[1], 0), alignTmp, kCCVerticalTextAlignmentTop)
            forceLb:setAnchorPoint(anchorTmp)
            forceLb:setPosition(posTmp[1])
            playerBg:addChild(forceLb)
            
            -- 名字
            local nameLb = GetTTFLabelWrap(playerData.name, G_getLS(20, 16), CCSizeMake(fontWidth[2], 0), alignTmp, kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(anchorTmp)
            nameLb:setPosition(posTmp[2])
            playerBg:addChild(nameLb)
            
            -- 平台 服务器名
            local platServerLb = GetTTFLabelWrap(platWarVoApi:getPlatNameStr(playerData.platId or "").." "..platWarVoApi:getServerName(playerData.serverID), G_getLS(20, 16), CCSizeMake(fontWidth[2], 0), alignTmp, kCCVerticalTextAlignmentTop)
            platServerLb:setAnchorPoint(anchorTmp)
            platServerLb:setPosition(nameLb:getPositionX(), nameLb:getPositionY() - nameLb:getContentSize().height - 10)
            playerBg:addChild(platServerLb)
        end
	end

	posY=posY-210

	if(roundStatus>=20 and roundStatus<30)then
		base:addNeedRefresh(self)
	end

	for i=1,3 do
		local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("platWar_reportHeader1.png",CCRect(44,17,2,1),function()end)
		titleBg:setContentSize(CCSizeMake(290,35))
		titleBg:setPosition(self.dialogWidth/2,posY-5)
		dialogBg:addChild(titleBg)
		local titleStr=getlocal("serverwar_battle_num",{i})
		if(self.data.landType and self.data.landType[i])then
			titleStr=titleStr.."【"..getlocal("world_ground_name_"..self.data.landType[i]).."】"
		end
		local indexTitle=GetTTFLabel(titleStr,24)
		indexTitle:setColor(G_littleBtnColor)
		indexTitle:setPosition(titleBg:getPosition())
		dialogBg:addChild(indexTitle,1)

		local cellPosY = posY - 60

		if(roundStatus==20+i)then
			local cellBg=LuaCCSprite:createWithSpriteFrameName("platWar_reportVsCell2.png",function()end)
			cellBg:setAnchorPoint(ccp(1,0.5))
			cellBg:setPosition(ccp(self.dialogWidth/2,cellPosY))
			dialogBg:addChild(cellBg)
			local cellBg2=LuaCCSprite:createWithSpriteFrameName("platWar_reportVsCell2.png",function()end)
			cellBg2:setAnchorPoint(ccp(0,0.5))
			cellBg2:setPosition(self.dialogWidth/2,cellPosY)
			cellBg2:setFlipX(true)
			dialogBg:addChild(cellBg2)
			self.endTime=platWarVoApi:getBattleTimeList()[self.roundID]+i*platWarCfg.battleTime
			local countDown=self.endTime - base.serverTime
			self.countDownLb=GetTTFLabel(GetTimeStr(countDown),25)
			self.countDownLb:setColor(G_ColorYellowPro)
			self.countDownLb:setPosition(self.dialogWidth/2,cellPosY+15)
			dialogBg:addChild(self.countDownLb,1)
			local descLb=GetTTFLabel(getlocal("serverwar_battle_ing"),25)
			descLb:setPosition(self.dialogWidth/2,cellPosY-15)
			dialogBg:addChild(descLb)
		elseif(roundStatus>20+i)then
			local winnerBg=LuaCCSprite:createWithSpriteFrameName("platWar_reportVsCell1.png",function()end)

			local winnerMedal=CCSprite:createWithSpriteFrameName("platWar_result1.png")
			local winnerLb=GetTTFLabel(getlocal("fight_content_result_win"),25)

			local loserBg=LuaCCSprite:createWithSpriteFrameName("platWar_reportVsCell2.png",function()end)
			local loserMedal=CCSprite:createWithSpriteFrameName("platWar_result2.png")
			local loserLb=GetTTFLabel(getlocal("fight_content_result_defeat"),25)

			local bg1,bg2,medal1,medal2,lb1,lb2
			if(self.data.resultTb[i]==self.data.id1)then
				bg1,medal1,lb1=winnerBg,winnerMedal,winnerLb
				bg2,medal2,lb2=loserBg,loserMedal,loserLb
			else
				bg1,medal1,lb1=loserBg,loserMedal,loserLb
				bg2,medal2,lb2=winnerBg,winnerMedal,winnerLb
			end
			bg1:setAnchorPoint(ccp(1,0.5))
			bg1:setPosition(5+(self.dialogWidth-10)/2,cellPosY)
			self.bgLayer:addChild(bg1)
			medal1:setPosition(bg1:getPositionX()-bg1:getContentSize().width,bg1:getPositionY())
			self.bgLayer:addChild(medal1)
			lb1:setPosition(5+(self.dialogWidth-30)/4,bg1:getPositionY())
			self.bgLayer:addChild(lb1)

			bg2:setAnchorPoint(ccp(0,0.5))
			bg2:setPosition(5+(self.dialogWidth-10)/2,cellPosY)
			self.bgLayer:addChild(bg2)
			medal2:setPosition(bg2:getPositionX()+bg2:getContentSize().width,bg2:getPositionY())
			self.bgLayer:addChild(medal2)
			lb2:setPosition(self.dialogWidth - 5 - (self.dialogWidth-30)/4,bg2:getPositionY())
			self.bgLayer:addChild(lb2)

			local function onWatch()
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				self:watch(i)
			end
			local menuItem=GetButtonItem("platWar_cameraBtn1.png","platWar_cameraBtn2.png","platWar_cameraBtn2.png",onWatch)
			local menu=CCMenu:createWithItem(menuItem)
			menu:setTouchPriority(-(self.layerNum-1)*20-2)
			menu:setPosition(ccp(5+(self.dialogWidth-10)/2,cellPosY))
			self.bgLayer:addChild(menu)

			if(self.data.strategy[1] and self.data.strategy[1][i])then
				local picIdx = self.data.strategy[1][i]
				picIdx = picIdx <= 0 and i or picIdx
				local strategyIcon=CCSprite:createWithSpriteFrameName("platWar_tactics_"..picIdx..".png")
				if(strategyIcon)then
					strategyIcon:setPosition(self.dialogWidth/2-60,cellPosY)
					self.bgLayer:addChild(strategyIcon)
				end
			end
			if(self.data.strategy[2] and self.data.strategy[2][i])then
				local picIdx = self.data.strategy[2][i]
				picIdx = picIdx <= 0 and i or picIdx
				local strategyIcon=CCSprite:createWithSpriteFrameName("platWar_tactics_"..picIdx..".png")
				if(strategyIcon)then
					strategyIcon:setPosition(self.dialogWidth/2+60,cellPosY)
					self.bgLayer:addChild(strategyIcon)
				end
			end
		elseif(roundStatus<20+i)then
			local cellBg=LuaCCSprite:createWithSpriteFrameName("platWar_reportVsCell2.png",function()end)
			cellBg:setAnchorPoint(ccp(1,0.5))
			cellBg:setPosition(ccp(self.dialogWidth/2,cellPosY))
			dialogBg:addChild(cellBg)
			local cellBg2=LuaCCSprite:createWithSpriteFrameName("platWar_reportVsCell2.png",function()end)
			cellBg2:setAnchorPoint(ccp(0,0.5))
			cellBg2:setPosition(ccp(self.dialogWidth/2,cellPosY))
			cellBg2:setFlipX(true)
			dialogBg:addChild(cellBg2)
			local descLb=GetTTFLabel(getlocal("waiting"),25)
			descLb:setPosition(self.dialogWidth/2,cellPosY)
			dialogBg:addChild(descLb)
		end
		posY=posY-110
	end
	self.dialogLayer:addChild(self.bgLayer,1)
end

function platWarBattleDialog:watch(i)
	local rid
	local type
	if self.isPMatch==true then
		type=1
		if self.reportData then
			rid=self.reportData.rid
		end
	else
		type=2
	end
	platWarVoApi:getBattleReport(type,self.data.roundID,self.data.battleID,i,rid,self.memoryBid,self.data)
end

function platWarBattleDialog:tick()
	local countDown=self.endTime - base.serverTime
	if(self.countDownLb)then
		self.countDownLb:setString(GetTimeStr(countDown))
	end
	if(countDown<=0)then
		if(self.isPMatch)then
			base:removeFromNeedRefresh(self)
			if self.bgLayer then
				self.bgLayer:removeFromParentAndCleanup(true)
				self.bgLayer=nil
			end
			self:initContent()
		else
			local function callback()
				self.data=platWarVoApi:getBattleData(self.data.roundID,self.data.battleID)
				base:removeFromNeedRefresh(self)
				if self.bgLayer then
					self.bgLayer:removeFromParentAndCleanup(true)
					self.bgLayer=nil
				end
				self:initContent()
			end
			platWarVoApi:getScheduleInfo(callback)
		end
	end
end

function platWarBattleDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removeTexture("public/platWar/platWar_betVsBg.jpg")
end
