--世界地图点击名将试炼弹出的试炼任务点面板
heroTrialSmallDialog=smallDialog:new()

--param data: 数据vo,worldBaseVo
function heroTrialSmallDialog:new(data)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.dialogWidth=570
	nc.dialogHeight=650
	nc.data=data
	nc.isOwner = false
	return nc
end

function heroTrialSmallDialog:init(layerNum)
	if self.data.ownId == playerVoApi:getUid() then
		self.isOwner = true
	end
    --地形图片
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")

    

	self.isTouch=nil
	self.layerNum=layerNum
	local function nilFunc()
	end
	local function close()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_small_dialog_bg.png",CCRect(280, 84, 1, 1),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	self.dialogLayer:setBSwallowsTouches(true)

	self:initContent()

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setAnchorPoint(ccp(0,0))
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)
	sceneGame:addChild(self.dialogLayer,self.layerNum)
	base:addNeedRefresh(self)
	return self.dialogLayer
end

function heroTrialSmallDialog:initContent()
	local titleLb = GetTTFLabel(getlocal("heroTrial_task_title"),26)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.dialogWidth/2, self.dialogHeight - 27)
	self.bgLayer:addChild(titleLb)
	local function nilFunc(...)
	end

    local bgSp =CCSprite:createWithSpriteFrameName("player_photoBg.png")
    bgSp:setAnchorPoint(ccp(0,1))
    bgSp:setPosition(ccp(40,self.dialogHeight - 60))
    self.bgLayer:addChild(bgSp)

	--放置目标点图标
	local pic = heroTrialVoApi:getTrialPointIcon(self.data.level)
	if pic then
		local icon=CCSprite:createWithSpriteFrameName(pic)
		icon:setScale((bgSp:getContentSize().width - 20)/icon:getContentSize().width)
		icon:setPosition(getCenterPoint(bgSp))
		bgSp:addChild(icon)
	end

	local lbHp=G_keepNumber(self.data.hp/self.data.maxHp*100,2).."%"

	AddProgramTimer(bgSp,ccp(bgSp:getContentSize().width/2,25),21,22,lbHp,"heroTrial_bar_bg.png","heroTrial_bar.png",23)
    local lifeSp = tolua.cast(bgSp:getChildByTag(21),"CCProgressTimer")
    lifeSp:setPercentage(self.data.hp/self.data.maxHp*100)
	local jiange = 40
	local fontSize = 22
    if G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ru" then
        fontSize=18
    end
	if self.isOwner == true then
		jiange = 60
	end
	local rightX = 210

	--名字
	local posY=self.dialogHeight - 80
	local nameTypeLb=GetTTFLabel(getlocal("heroTrial_pointName",{heroVoApi:getHeroName(self.data.hid)}),fontSize)
	nameTypeLb:setAnchorPoint(ccp(0,1))
	nameTypeLb:setPosition(rightX,posY)
	self.bgLayer:addChild(nameTypeLb)
	nameTypeLb:setColor(G_ColorYellowPro)


	local function onShare()
		if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        --分享
        local hasAlliance=allianceVoApi:isHasAlliance()
        if hasAlliance==false then
            local sender=playerVoApi:getUid()
            local senderName=playerVoApi:getPlayerName()
            -- local level=playerVoApi:getPlayerLevel()
            -- local rank=playerVoApi:getRank()
            base.lastSendTime=base.serverTime
            local message
            if self.isOwner == true then
            	message=getlocal("heroTrial_shareMessage",{heroVoApi:getHeroName(self.data.hid)})
            else
            	message=getlocal("heroTrial_shareMessageFromOther",{self.data.name})
            end
            -- local params={subType=1,contentType=2,message=message,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),pic2=playerVoApi:getPicOther(),ts=base.serverTime,vip=playerVoApi:getVipLevel(),heroTrialData = {ownId=self.data.ownId,et=self.data.expireTime}}
            local params=playerVoApi:getPlayerDataForChatMsg(1,2,message)
            params["heroTrialData"]= {ownId=self.data.ownId,et=self.data.expireTime}

            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroTrial_share_sucess"),28)
        else
            local function sendReportHandle(tag,object)
                base.lastSendTime=base.serverTime
                local channelType=tag or 1
                local sender=playerVoApi:getUid()
                local senderName=playerVoApi:getPlayerName()
                -- local level=playerVoApi:getPlayerLevel()
                -- local rank=playerVoApi:getRank()
                -- local allianceName
                -- local allianceRole
                -- if allianceVoApi:isHasAlliance() then
                --     local allianceVo=allianceVoApi:getSelfAlliance()
                --     allianceName=allianceVo.name
                --     allianceRole=allianceVo.role
                -- end
                
                local message
                if self.isOwner == true then
	            	message=getlocal("heroTrial_shareMessage",{heroVoApi:getHeroName(self.data.hid)})
	            else
	            	message=getlocal("heroTrial_shareMessageFromOther",{self.data.name})
	            end
                -- local params={subType=channelType,contentType=2,message=message,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),pic2=playerVoApi:getPicOther(),ts=base.serverTime,allianceName=allianceName,allianceRole=allianceRole,vip=playerVoApi:getVipLevel(),heroTrialData = {ownId=self.data.ownId,et=self.data.expireTime}}
                local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
	            params["heroTrialData"]= {ownId=self.data.ownId,et=self.data.expireTime}
                local aid=playerVoApi:getPlayerAid()
                if channelType==1 then
                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                elseif aid then
                    chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroTrial_share_sucess"),28)
            end
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
            allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
        end
	end
	local shareItem=GetButtonItem("rebel_shareBtn.png","rebel_shareBtn_down.png","rebel_shareBtn_down.png",onShare)
	shareItem:setScale(0.7)
	local shareBtn=CCMenu:createWithItem(shareItem)
	shareBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	shareBtn:setPosition(self.dialogWidth - shareItem:getContentSize().width/2 - 15,posY - shareItem:getContentSize().height * 0.35)
	self.bgLayer:addChild(shareBtn)


	posY=posY - jiange
	local difficultyLb=GetTTFLabel(getlocal("heroTrial_difficulty2"),fontSize)
	difficultyLb:setAnchorPoint(ccp(0,1))
	difficultyLb:setPosition(rightX,posY)
	self.bgLayer:addChild(difficultyLb)

	local difficultyLb2=GetTTFLabel(getlocal("heroTrial_difficulty_"..self.data.color),fontSize)
	difficultyLb2:setAnchorPoint(ccp(0,1))
	difficultyLb2:setPosition(rightX + difficultyLb:getContentSize().width + 5,posY)
	difficultyLb2:setColor(G_ColorYellowPro)
	self.bgLayer:addChild(difficultyLb2)

	posY=posY - jiange
	local posNameLb=GetTTFLabel(getlocal("worldRebel_position"),fontSize)
	posNameLb:setAnchorPoint(ccp(0,1))
	posNameLb:setPosition(rightX,posY)
	self.bgLayer:addChild(posNameLb)

	local posLb=GetTTFLabel(getlocal("city_info_coordinate_style",{self.data.x,self.data.y}),fontSize)
	posLb:setAnchorPoint(ccp(0,1))
	posLb:setPosition(rightX+posNameLb:getContentSize().width + 5,posY)
	posLb:setColor(G_ColorYellowPro)
	self.bgLayer:addChild(posLb)

    posY=posY - jiange
    if self.isOwner == false then
		local fromLb=GetTTFLabel(getlocal("heroTrial_task_from",{self.data.name}),fontSize)
		fromLb:setAnchorPoint(ccp(0,1))
		fromLb:setPosition(rightX,posY)
		-- fromLb:setColor(G_ColorYellowPro)
		self.bgLayer:addChild(fromLb)
	end
	posY=self.dialogHeight - 60 - 200
    local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
	lineSp:setScaleX(self.dialogWidth/lineSp:getContentSize().width)
	lineSp:setPosition(self.dialogWidth/2,posY)
	self.bgLayer:addChild(lineSp)
	posY=posY - 30

	local iconClock=CCSprite:createWithSpriteFrameName("IconTime.png")
	iconClock:setPosition(40 + iconClock:getContentSize().width/2,posY)
	self.bgLayer:addChild(iconClock)
	self.countdownLb=GetTTFLabel(GetTimeStr(self.data.expireTime - base.serverTime),fontSize)
	self.countdownLb:setAnchorPoint(ccp(0,0.5))
	self.countdownLb:setPosition(iconClock:getPosition() + iconClock:getContentSize().width/2,iconClock:getPositionY())
	self.bgLayer:addChild(self.countdownLb)

	local landType=worldBaseVoApi:getGroundType(self.data.x,self.data.y)
	local landTypeLb=GetTTFLabel(getlocal("BossBattle_ground")..": "..getlocal("world_ground_name_"..landType),fontSize)
	landTypeLb:setAnchorPoint(ccp(1,0.5))
	landTypeLb:setPosition(self.dialogWidth - 90,self.countdownLb:getPositionY())
	self.bgLayer:addChild(landTypeLb)
	local function onShowLandType()
		self:showLandType()
	end
	local landTypeInfoItem=GetButtonItem("heroTrial_findBtn.png","heroTrial_findBtn_down.png","heroTrial_findBtn_down.png",onShowLandType)
	landTypeInfoItem:setScale(0.6)
	local landTypeInfoBtn=CCMenu:createWithItem(landTypeInfoItem)
	landTypeInfoBtn:setPosition(ccp(self.dialogWidth - landTypeInfoItem:getContentSize().width/2 - 20,self.countdownLb:getPositionY()))
	landTypeInfoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(landTypeInfoBtn)

	posY=posY - 30
	
	local lineSp2=CCSprite:createWithSpriteFrameName("LineCross.png")
	lineSp2:setScaleX(self.dialogWidth/lineSp2:getContentSize().width)
	lineSp2:setPosition(self.dialogWidth/2,posY)
	self.bgLayer:addChild(lineSp2)
	posY=posY - 30
    

    if self.isOwner == true then
    	local rewardTitle=GetTTFLabel(getlocal("heroTrial_reward"),fontSize+2)
		rewardTitle:setColor(G_ColorYellowPro)
		rewardTitle:setPosition(self.dialogWidth/2,posY)
		self.bgLayer:addChild(rewardTitle)

		posY=posY - 20

		local rewardLb=GetTTFLabelWrap(getlocal("heroTrial_canGetReward"),fontSize,CCSizeMake(self.dialogWidth - 70,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		rewardLb:setAnchorPoint(ccp(0,1))
		rewardLb:setPosition(40,posY)
		self.bgLayer:addChild(rewardLb)
	    
	    posY=posY - rewardLb:getContentSize().height - 120

	    local rewardTb,otherRdCfg=heroTrialVoApi:getAllTaskRewardCfg(self.data.color,self.data.hid)--todo 测试数据{p={{p2=1,index=1},{p3=1,index=2},{p4=1,index=3}}}
	    rewardTb=FormatItem(rewardTb)

	    if base.minister==1 and otherRdCfg then
		    otherRdCfg=FormatItem(otherRdCfg)
		    for k,v in pairs(otherRdCfg) do
		    	table.insert(rewardTb, v)
		    end
		end
	    self.rewardTb=rewardTb
		local tvHeight = 110
		local function callBack(...)
			return self:eventHandler(...)
		end
		local hd= LuaEventHandler:createHandler(callBack)
		self.rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.dialogWidth - 60,tvHeight),nil)
		self.rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
		self.rewardTv:setPosition(ccp(30,posY))
		self.rewardTv:setMaxDisToBottomOrTop(80)
		self.bgLayer:addChild(self.rewardTv,2)


    	local function close()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)
			return self:close()
		end

    	local leftMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),close)
	    leftMask:setContentSize(CCSizeMake((G_VisibleSizeWidth - self.dialogWidth)/2 + 30,tvHeight))
	    leftMask:setAnchorPoint(ccp(1,0))
	    leftMask:setPosition(30,posY)
	    self.bgLayer:addChild(leftMask,3)
	    leftMask:setTouchPriority(-(self.layerNum-1)*20-5)
	    leftMask:setIsSallow(true)
	    leftMask:setOpacity(0)

	    local rightMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),close)
	    rightMask:setContentSize(CCSizeMake((G_VisibleSizeWidth - self.dialogWidth)/2 + 30,tvHeight))
	    rightMask:setAnchorPoint(ccp(0,0))
	    rightMask:setPosition(self.dialogWidth-30,posY)
	    self.bgLayer:addChild(rightMask,4)
	    rightMask:setTouchPriority(-(self.layerNum-1)*20-5)
	    rightMask:setIsSallow(true)
	    rightMask:setOpacity(0)
    else
		local rewardTitle=GetTTFLabel(getlocal("heroTrial_task_rewardTitle"),fontSize+2)
		rewardTitle:setColor(G_ColorYellowPro)
		rewardTitle:setPosition(self.dialogWidth/2,posY)
		self.bgLayer:addChild(rewardTitle)
	    
	    posY=posY - 40
		local rewardLb=GetTTFLabel(getlocal("heroTrial_task_reward",{heroTrialVoApi:getTrialPointHelp(self.data.level,self.data.color)}),fontSize)
		rewardLb:setPosition((self.dialogWidth - 100)/2,posY)
		rewardLb:setAnchorPoint(ccp(0.5,0.5))
		self.bgLayer:addChild(rewardLb)
	    
	    if tonumber(self.data.allianceId) > 0 and tonumber(self.data.allianceId) == playerVoApi:getPlayerAid() then
	    	local doubleLb = GetTTFLabel("x" ..(heroTrialVoApi:getSameAllianceAdd() * 100).."%",20)
	    	doubleLb:setAnchorPoint(ccp(0,0.5))
	    	doubleLb:setPosition(rewardLb:getPositionX()+rewardLb:getContentSize().width*0.5+10,posY)
			self.bgLayer:addChild(doubleLb)
			doubleLb:setColor(G_ColorGreenLine)

			posY=posY - 40

			local allianceAddLb=GetTTFLabelWrap(getlocal("heroTrial_task_rewardDouble",{((heroTrialVoApi:getSameAllianceAdd() - 1) * 100).."%%"}),20,CCSizeMake(self.dialogWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			allianceAddLb:setPosition(self.dialogWidth/2,posY)
			self.bgLayer:addChild(allianceAddLb)
			allianceAddLb:setColor(G_ColorGreenLine)
		end
		posY=posY - 40

		local todayGetHelpLb=GetTTFLabelWrap(getlocal("heroTrial_task_todayGetHelp",{heroTrialVoApi:getTodayHelpValue(),heroTrialVoApi:getMaxHelpValue()}),fontSize,CCSizeMake(self.dialogWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		todayGetHelpLb:setPosition(self.dialogWidth/2,posY)
		self.bgLayer:addChild(todayGetHelpLb)

		posY=posY - 40

		local totalGetHelpLb=GetTTFLabelWrap(getlocal("heroTrial_currentHelpValue")..heroTrialVoApi:getHelpValue(),fontSize,CCSizeMake(self.dialogWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		totalGetHelpLb:setPosition(self.dialogWidth/2,posY)
		self.bgLayer:addChild(totalGetHelpLb)
		
	end
	local lineSp3=CCSprite:createWithSpriteFrameName("LineCross.png")
	lineSp3:setScaleX(self.dialogWidth/lineSp3:getContentSize().width)
	lineSp3:setPosition(self.dialogWidth/2,120)
	self.bgLayer:addChild(lineSp3)

	local function onAttack()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		if self.isOwner == false and heroTrialVoApi:getTodayHelpValue() >= heroTrialVoApi:getMaxHelpValue() then
			local function onConfirm()
				self:attack()
			end
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("heroTrial_help_maxTip"),nil,self.layerNum+1)
		else
			self:attack()
		end
	end
	local attackItem=GetButtonItem("newUI_btn.png","newUI_btn_down.png","newUI_btn_down.png",onAttack,2,getlocal("RankScene_attack"),25)
	local attackBtn=CCMenu:createWithItem(attackItem)
	attackBtn:setPosition(self.dialogWidth-150,60)
	attackBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(attackBtn)
	
	local function onShowDetail()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		self:showDetail()
	end
	local detailItem=GetButtonItem("newUI_btn.png","newUI_btn_down.png","newUI_btn_down.png",onShowDetail,2,getlocal("email_showDetail"),25)
	local detailBtn=CCMenu:createWithItem(detailItem)
	detailBtn:setPosition(150,60)
	detailBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(detailBtn)
end


function heroTrialSmallDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return #self.rewardTb
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(100,90)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local rewardIcon=G_getItemIcon(self.rewardTb[idx + 1],80,true,self.layerNum+1,nil,self.rewardTv,nil,nil,nil,true,80)
		rewardIcon:setTouchPriority(-(self.layerNum-1)*20-3)
		rewardIcon:setPosition(50,45)
		cell:addChild(rewardIcon)
		return cell
	elseif fn=="ccTouchBegan" then
		return true
	elseif fn=="ccTouchMoved" then
	elseif fn=="ccTouchEnded"  then
	end
end

function heroTrialSmallDialog:showBuyEnergyDialog()
	if(self.energyLayer)then
		do return end
	end
	local layerNum=self.layerNum + 1
	local function onClose()
		if(self.energyLayer)then
			self.energyLayer:removeFromParentAndCleanup(true)
			self.energyLayer=nil
			self.energyCountDown=nil
		end
	end
	self.energyLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ( ... )end)
	self.energyLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.energyLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.energyLayer:setOpacity(120)
	self.energyLayer:setAnchorPoint(ccp(0,0))
	self.energyLayer:setPosition(ccp(0,0))
	self.dialogLayer:addChild(self.energyLayer,5)
	local recoverLeft=rebelVoApi:getEnergyRecoverTs() - base.serverTime
	local recoverEnergy=rebelVoApi:getEnergyBuyMax()
	local recoverCost1=rebelVoApi:getBuyRebelEneryCost(1)
	local recoverCost2=rebelVoApi:getBuyRebelEneryCost(2)
	self.energyCountDown=GetTTFLabel(getlocal("worldRebel_buyEnergyConfirm1",{GetTimeStr(recoverLeft)}),25)
	local height=self.energyCountDown:getContentSize().height
	local buyLimitLb,descLb1,descLb2,height1,height2
	local buyLimitLb=GetTTFLabelWrap(getlocal("worldRebel_buyEnergyNum",{rebelVoApi:getBuyEnergy(),rebelCfg.vipBuyLimit[playerVoApi:getVipLevel() + 1]}),25,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	height=height + buyLimitLb:getContentSize().height
	descLb1=GetTTFLabelWrap(getlocal("worldRebel_buyEnergyConfirm2"),25,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	height1 = descLb1:getContentSize().height
	height=height + height1
	descLb2 = GetTTFLabelWrap(getlocal("worldRebel_buyEnergyConfirm3"),25,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	height2 = descLb2:getContentSize().height
	height=height + height2 + 230
	local dialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168,86,10,10),function ( ... )end)
	dialogBg:setTouchPriority(-(layerNum-1)*20-2)
	dialogBg:setContentSize(CCSizeMake(530,height))
	dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.energyLayer:addChild(dialogBg)
	self.energyCountDown:setAnchorPoint(ccp(0,1))
	self.energyCountDown:setPosition(30,height - 90)
	dialogBg:addChild(self.energyCountDown)
	buyLimitLb:setAnchorPoint(ccp(0,1))
	buyLimitLb:setPosition(30,height - 90 - self.energyCountDown:getContentSize().height)
	dialogBg:addChild(buyLimitLb)
	local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
	lineSp:setScaleX(500/lineSp:getContentSize().width)
	lineSp:setScaleY(1.2)
	lineSp:setPosition(265,height - 95 - self.energyCountDown:getContentSize().height - buyLimitLb:getContentSize().height)
	dialogBg:addChild(lineSp)
	descLb1:setAnchorPoint(ccp(0,1))
	descLb1:setPosition(30,height - 100 - self.energyCountDown:getContentSize().height - buyLimitLb:getContentSize().height)
	dialogBg:addChild(descLb1)
	descLb2:setAnchorPoint(ccp(0,1))
	descLb2:setPosition(30,height - 100 - self.energyCountDown:getContentSize().height - buyLimitLb:getContentSize().height - height1)
	dialogBg:addChild(descLb2)
	local titleLb=GetTTFLabel(getlocal("dialog_title_prompt"),28)
	titleLb:setPosition(250,height - 45)
	dialogBg:addChild(titleLb)
	local closeItem=GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",onClose)
	local closeBtn=CCMenu:createWithItem(closeItem)
	closeBtn:setTouchPriority(-(layerNum-1)*20-3)
	closeBtn:setPosition(530 - closeItem:getContentSize().width/2,height - closeItem:getContentSize().height/2)
	dialogBg:addChild(closeBtn,1)
	local costIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
	costIcon:setPosition(ccp(80,110))
	dialogBg:addChild(costIcon)
	local costLb=GetTTFLabel(recoverCost1,23)
	if(recoverCost1>playerVoApi:getGems())then
		costLb:setColor(G_ColorRed)
	end
	costLb:setPosition(ccp(120,110))
	dialogBg:addChild(costLb)
	local function onBuy1()
		if recoverCost1>playerVoApi:getGems() then
			GemsNotEnoughDialog(nil,nil,recoverCost1 - playerVoApi:getGems(),layerNum+1,recoverCost1)
			do return end
		else
			local function callback()
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),30)
				onClose()
				self:tick()
			end
			rebelVoApi:buyRebelEnergy(1,callback)
		end
	end
	local buyItem1=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onBuy1,2,getlocal("worldRebel_buyEnergyBtn",{1}),25)
	local buyBtn=CCMenu:createWithItem(buyItem1)
	buyBtn:setTouchPriority(-(layerNum-1)*20-3)
	buyBtn:setPosition(ccp(120,50))
	dialogBg:addChild(buyBtn)
	local costIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
	costIcon:setPosition(ccp(530 - 120 - 40,110))
	dialogBg:addChild(costIcon)
	local costLb=GetTTFLabel(recoverCost2,23)
	if(recoverCost2>playerVoApi:getGems())then
		costLb:setColor(G_ColorRed)
	end
	costLb:setPosition(ccp(530 - 120,110))
	dialogBg:addChild(costLb)
	local function onBuy2()
		if recoverCost2>playerVoApi:getGems() then
			GemsNotEnoughDialog(nil,nil,recoverCost2 - playerVoApi:getGems(),layerNum+1,recoverCost2)
			do return end
		else
			local function callback()
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),30)
				onClose()
				self:tick()
			end
			rebelVoApi:buyRebelEnergy(recoverEnergy,callback)
		end
	end
	local buyItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onBuy2,2,getlocal("worldRebel_buyEnergyBtn",{recoverEnergy}),25)
	local buyBtn2=CCMenu:createWithItem(buyItem2)
	buyBtn2:setTouchPriority(-(layerNum-1)*20-3)
	buyBtn2:setPosition(ccp(530 - 120,50))
	dialogBg:addChild(buyBtn2)
end

--进攻
function heroTrialSmallDialog:attack()
	if self.data.expireTime<=base.serverTime then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("heroTrial_gameOver"),true,self.layerNum+1)
		self:close()
		do return end
	end
	--判断是否有能量
	if playerVoApi:getEnergy()<=0 then
		local function buyEnergy()
			G_buyEnergy(5)
		end
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,4)
		do return end
	end
	self:realClose()
    require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
	local td=tankAttackDialog:new(self.data.type,self.data,4)
	local tbArr={getlocal("AEFFighting"),getlocal("dispatchCard"),getlocal("repair")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("AEFFighting"),true,7)
	sceneGame:addChild(dialog,4)
end

function heroTrialSmallDialog:showLandType()
	if(self.landTypeLayer)then
		do return end
	end
	local layerNum=self.layerNum + 1
	local function onClose()
		if(self.landTypeLayer)then
			self.landTypeLayer:removeFromParentAndCleanup(true)
			self.landTypeLayer=nil
		end
	end
	self.landTypeLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),onClose)
	self.landTypeLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.landTypeLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.landTypeLayer:setOpacity(120)
	self.landTypeLayer:setAnchorPoint(ccp(0,0))
	self.landTypeLayer:setPosition(ccp(0,0))
	self.dialogLayer:addChild(self.landTypeLayer,5)
	local bgHeight,tmpLb
	tmpLb=GetTTFLabelWrap(getlocal("world_ground_buff_title"),25,CCSizeMake(410,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	if(tmpLb:getContentSize().height>40)then
		bgHeight=400
	else
		bgHeight=375
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),onClose)
	dialogBg:setContentSize(CCSizeMake(450,bgHeight))
	dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.landTypeLayer:addChild(dialogBg)
	local function getPositionByIndex(index)
		local groundX,groundY
		if(index==1)then
			groundX=self.data.x-1
			groundY=self.data.y-1
		elseif(index==2)then
			groundX=self.data.x
			groundY=self.data.y-1
		elseif(index==3)then
			groundX=self.data.x+1
			groundY=self.data.y-1
		elseif(index==4)then
			groundX=self.data.x-1
			groundY=self.data.y
		elseif(index==5)then
			groundX=self.data.x
			groundY=self.data.y
		elseif(index==6)then
			groundX=self.data.x+1
			groundY=self.data.y
		elseif(index==7)then
			groundX=self.data.x-1
			groundY=self.data.y+1
		elseif(index==8)then
			groundX=self.data.x
			groundY=self.data.y+1
		elseif(index==9)then
			groundX=self.data.x+1
			groundY=self.data.y+1
		end
		return groundX,groundY
	end
	local groundList={}
	for i=1,9 do
		local groundX,groundY=getPositionByIndex(i)
		local gType=worldBaseVoApi:getGroundType(groundX,groundY)
		local function showGroundDetail()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			if(gType)then
				local tabStr={}
				local tabColor={}
				local td=smallDialog:new()
				local attackCfg=worldGroundCfg[gType]
				for k,v in pairs(attackCfg.attType) do
					local valueStr
					if(attackCfg.attValue[k]>0)then
						valueStr="+"..attackCfg.attValue[k]
						table.insert(tabColor,1,G_ColorGreen)
					else
						valueStr=attackCfg.attValue[k]
						table.insert(tabColor,1,G_ColorRed)
					end
					table.insert(tabColor,1,G_ColorWhite)
					table.insert(tabStr,1,getlocal("world_ground_effect_"..v).." "..valueStr.."%")
					table.insert(tabStr,1,"\n")
				end
				local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,25,tabColor,getlocal("world_ground_name_"..gType).." ("..groundX..","..groundY..")")
				sceneGame:addChild(dialog,layerNum+1)
			else
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_ground_no_ground"),30)
			end
		end
		local groundBg
		if(i==5)then
			groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("rank1ItemBg.png",CCRect(20,20,10,10),showGroundDetail)
		else
			groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(20,20,10,10),showGroundDetail)
		end
		groundBg:setTouchPriority(-(layerNum-1)*20-2)
		groundBg:setContentSize(CCSizeMake(120,65))
		local tmpX=(i - 1)%3*125 + 95
		local tmpY=bgHeight - 70 - math.floor((i - 1)/3)*70
		groundBg:setPosition(ccp(tmpX,tmpY))

		local groundIcon
		if(gType==nil)then
			groundIcon=CCSprite:createWithSpriteFrameName("world_ground_0.png")
		else
			groundIcon=CCSprite:createWithSpriteFrameName("world_ground_"..gType..".png")
		end
		groundIcon:setPosition(ccp(groundBg:getContentSize().width/2,groundBg:getContentSize().height/2-5))
		groundBg:addChild(groundIcon)
		dialogBg:addChild(groundBg)
		groundList[i]=groundBg
	end
	local direction=worldBaseVoApi:getAttackDirection(self.data.x,self.data.y,playerVoApi:getMapX(),playerVoApi:getMapY())
	if(direction==nil)then
		do return end
	end
	local arrowSP=G_getDirectionSp(direction)
	local bgPosX,bgPosY=groundList[direction]:getPosition()
	local bgSize=groundList[direction]:getContentSize()
	local posX,posY
	if(direction==1)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY - bgSize.height/2
	elseif(direction==2)then
		posX=bgPosX
		posY=bgPosY - bgSize.height/2
	elseif(direction==3)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY - bgSize.height/2
	elseif(direction==4)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY
	elseif(direction==5)then
		posX=bgPosX
		posY=bgPosY
	elseif(direction==6)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY
	elseif(direction==7)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY + bgSize.height/2
	elseif(direction==8)then
		posX=bgPosX
		posY=bgPosY + bgSize.height/2
	elseif(direction==9)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY + bgSize.height/2
	end
	arrowSP:setPosition(ccp(posX,posY))
	dialogBg:addChild(arrowSP)
	local buffDescLb=GetTTFLabelWrap(getlocal("world_ground_buff_title"),25,CCSizeMake(410,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	buffDescLb:setAnchorPoint(ccp(0,1))
	buffDescLb:setPosition(ccp(20,bgHeight - 250))
	dialogBg:addChild(buffDescLb)
	local posY=bgHeight - 250 - buffDescLb:getContentSize().height
	local attackCfg=worldBaseVoApi:getAttackGroundCfg(self.data.x,self.data.y)
	for k,v in pairs(attackCfg.attType) do
		local buffLb=GetTTFLabel(getlocal("world_ground_effect_"..v),23)
		buffLb:setAnchorPoint(ccp(0,1))
		buffLb:setPosition(ccp(20,posY))
		dialogBg:addChild(buffLb)

		local buffValue=attackCfg.attValue[k].."%"
		if(attackCfg.attValue[k]>=0)then
			buffValue="+"..buffValue
		end
		local buffValueLb=GetTTFLabel(buffValue,25)
		if(attackCfg.attValue[k]>0)then
			buffValueLb:setColor(G_ColorGreen)
		elseif(attackCfg.attValue[k]<0)then
			buffValueLb:setColor(G_ColorRed)
		end
		buffValueLb:setAnchorPoint(ccp(0,1))
		buffValueLb:setPosition(ccp(35 + buffLb:getContentSize().width,posY))
		dialogBg:addChild(buffValueLb)
		posY=posY-30
	end
end

function heroTrialSmallDialog:tick()
	if(self.data.expireTime<=base.serverTime)then
		self:close()
		do return end
	end
	if(self.countdownLb)then
		self.countdownLb:setString(GetTimeStr(self.data.expireTime - base.serverTime))
	end
end

function heroTrialSmallDialog:showDetail()
	local tankTb = heroTrialVoApi:getTrialPointTroop(self.data.level,self.data.color)
	-- smallDialog:showTroopsDetailDialog("PanelHeaderPopup.png",CCSizeMake(550,680),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("heroTrial_task_troop"),tankTb)
	require "luascript/script/game/scene/gamedialog/heroDialog/heroTrialTroopsDetailSD"
    local td = heroTrialTroopsDetailSD:new(tankTb)
    local titleStr = getlocal("heroTrial_task_troop")
    local params = {layerNum = self.layerNum+1, titleStr = titleStr, width = 540, height = 680, noTouch=true}
    td:init(params)
end

function heroTrialSmallDialog:dispose()
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/worldMap/richMineAndLandForm.png")
end