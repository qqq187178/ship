--世界地图点击叛军弹出的叛军面板
worldRebelSmallDialog=smallDialog:new()

--param data: 数据vo,worldBaseVo
function worldRebelSmallDialog:new(data)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.dialogWidth=508
	nc.dialogHeight=555
	nc.data=data
	return nc
end

function worldRebelSmallDialog:init(layerNum)
    --地形图片
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")
    -- 奖励背景框
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")
	--能量条
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("serverWar/serverWar4.plist")
	G_ap("public/newNearSearchImage")
	G_ap("boatImage/worldMap/worldMapBtn")
    G_ap("boatImage/worldMap/richMineAndLandForm2")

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
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("nnsImage_bg5.png",CCRect(280, 84, 1, 1),nilFunc)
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

function worldRebelSmallDialog:initContent()
	local dialogBg = self.bgLayer
	local layerNum = self.layerNum
	local fontSize = G_getLS(25,20)
	local titleStr,nameColor
	titleStr = getlocal("alliance_rebel_detail")
	nameColor=G_ColorWhite
	local titleLb=GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(160,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(1,0.5))
	titleLb:setPosition(ccp(self.dialogWidth-40,self.dialogHeight-32))
	dialogBg:addChild(titleLb,1)
	titleLb:setColor(nameColor)

	local function nilFunc()
	end

	--左上角的icon
	local function onClickIcon()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		self:showIntro()
	end

	local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",onClickIcon)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(55,330)
	infoItem:setScale(0.7)

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setTouchPriority(-(layerNum-1)*20-7)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu)

	local function onShowLandType()
		self:showLandType()
	end

	local groundType = worldBaseVoApi:getGroundType(self.data.x,self.data.y)
	local seaBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),onShowLandType)
    seaBgSp:setContentSize(CCSize(90,75))
    seaBgSp:setAnchorPoint(ccp(0.5,0.5))
    seaBgSp:setPosition(self.dialogWidth-60,self.dialogHeight-180)
    seaBgSp:setTouchPriority(-(self.layerNum-1)*20-7)
    seaBgSp:setOpacity(0)
    dialogBg:addChild(seaBgSp)

    local seaInfoSp = CCSprite:createWithSpriteFrameName("nns_world_ground_"..groundType..".png")
    seaInfoSp:setAnchorPoint(ccp(0.5,0.5))
    seaInfoSp:setPosition(seaBgSp:getContentSize().width/2,seaBgSp:getContentSize().height/2)
    seaInfoSp:setScale(1)
    seaBgSp:addChild(seaInfoSp)

    -- 图标
    local iconSp = CCSprite:createWithSpriteFrameName("nnsTabIcon_i7.png")
    iconSp:setAnchorPoint(ccp(0.5,0.5))
    iconSp:setPosition(115,self.dialogHeight-50)
    dialogBg:addChild(iconSp)

	local iconClock=CCSprite:createWithSpriteFrameName("IconTime.png")
	iconClock:setPosition(50,self.dialogHeight - 180)
	self.bgLayer:addChild(iconClock)
	self.countdownLb=GetTTFLabel(GetTimeStr(self.data.ptEndTime - base.serverTime),22)
	self.countdownLb:setAnchorPoint(ccp(0,0.5))
	self.countdownLb:setPosition(50 + iconClock:getContentSize().width,iconClock:getPositionY())
	self.bgLayer:addChild(self.countdownLb)
	--名字
	local posY=self.dialogHeight - 65

	-- 等级
	local level = self.data.level
	fontSize = G_getLS(20,18)
	local levelLb = GetTTFLabel(G_LV()..level,fontSize)
	levelLb:setAnchorPoint(ccp(1,0.5))
	levelLb:setPosition(ccp(self.dialogWidth-30,self.dialogHeight-120))
	dialogBg:addChild(levelLb,1)
	local levelLb2 = GetTTFLabel(getlocal("RankScene_level"),fontSize)
	levelLb2:setAnchorPoint(ccp(1,0.5))
	levelLb2:setPosition(ccp(self.dialogWidth-125,self.dialogHeight-120))
	dialogBg:addChild(levelLb2,1)

	-- 坐标文字
	local posFontLb = GetTTFLabel(getlocal("city_info_coordinate"),fontSize)
	posFontLb:setAnchorPoint(ccp(1,0.5))
	posFontLb:setPosition(ccp(self.dialogWidth-125,self.dialogHeight-90))
	dialogBg:addChild(posFontLb)
	-- 坐标数值
	local posLb=GetTTFLabel(getlocal("city_info_coordinate_style",{self.data.x,self.data.y}),fontSize)
	posLb:setAnchorPoint(ccp(1,0.5))
	posLb:setPosition(ccp(self.dialogWidth-30,self.dialogHeight-90))
	dialogBg:addChild(posLb)


	local function onShare()
		if allianceVoApi:isHasAlliance()==true then
			--坐标发世界聊天
			local selfAlliance=allianceVoApi:getSelfAlliance()
			local channelType=selfAlliance.aid+1      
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
		    local message=getlocal("collect_border_name_loc",{self.data.name,self.data.x,self.data.y})
		    -- local params={subType=3,contentType=2,message=message,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),ts=base.serverTime,allianceName=allianceName,allianceRole=allianceRole,vip=playerVoApi:getVipLevel(),wr=playerVoApi:getServerWarRank(),st=playerVoApi:getServerWarRankStartTime(),title=playerVoApi:getTitle(),brType=13,rebelInfo={x=self.data.x,y=self.data.y}}
		    local params = playerVoApi:getPlayerDataForChatMsg(3,2,message)
		    params["brType"]=13
		    params["rebelInfo"]={x=self.data.x,y=self.data.y}

	        chatVoApi:sendChatMessage(channelType,sender,senderName,0,"",params)
	        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("send_rebel_info_sucess"),28)
	    else
	    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("send_rebel_info_fail"),28)
	    end
	end
	local shareItem=GetButtonItem("nnsImage_shareBtn.png","nnsImage_shareBtn.png","nnsImage_shareBtn.png",onShare)
	shareItem:setScale(1)
	local shareBtn=CCMenu:createWithItem(shareItem)
	shareBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	-- shareBtn:setPosition(self.dialogWidth-120,self.dialogHeight-180)
	shareBtn:setPosition(self.dialogWidth-40,self.dialogHeight+40)
	self.bgLayer:addChild(shareBtn)

	local progressBg=CCSprite:createWithSpriteFrameName("nnsImage_pro1.png")
	progressBg:setAnchorPoint(ccp(0,1))
	progressBg:setPosition(35,self.dialogHeight-120)
	self.bgLayer:addChild(progressBg)
	local progress=CCSprite:createWithSpriteFrameName("nnsImage_pro2.png")
	self.progress=CCProgressTimer:create(progress)
	self.progress:setType(kCCProgressTimerTypeBar)
	self.progress:setMidpoint(ccp(0,0))
	self.progress:setBarChangeRate(ccp(1,0))
	self.progress:setAnchorPoint(ccp(0,1))
	self.progress:setPosition(35+2,self.dialogHeight-120-2)
	self.progress:setPercentage(self.data.hp/self.data.maxHp*100)
	self.bgLayer:addChild(self.progress)
	local lbHp=GetTTFLabel(G_keepNumber(self.data.hp/self.data.maxHp*100,2).."%",20)
	lbHp:setPosition(35 + progressBg:getContentSize().width/2,self.dialogHeight-120 - progressBg:getContentSize().height/2)
	self.bgLayer:addChild(lbHp)


	local function close()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end

	posY = posY - 150
	local rewardBg = G_addSp(dialogBg, ccp(self.dialogWidth/2, posY), "nnsImage_rewardbg4.png", {anchorCcp=ccp(0.5,0.5)})
	G_addLb(rewardBg, getCenterPoint(rewardBg), getlocal("alienMonster_reward"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3})

	local leftMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),close)
    leftMask:setContentSize(CCSizeMake(G_VisibleSizeWidth/2 - rewardBg:getContentSize().width/2 + 10,130))
    leftMask:setAnchorPoint(ccp(1,1))
    leftMask:setPosition(10,posY-10)
    self.bgLayer:addChild(leftMask,3)
    leftMask:setTouchPriority(-(self.layerNum-1)*20-5)
    leftMask:setIsSallow(true)
    leftMask:setOpacity(0)

    local rightMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),close)
    rightMask:setContentSize(CCSizeMake(G_VisibleSizeWidth/2 - rewardBg:getContentSize().width/2+10,130))
    rightMask:setAnchorPoint(ccp(0,1))
    rightMask:setPosition(self.dialogWidth-10,posY-10)
    self.bgLayer:addChild(rightMask,4)
    rightMask:setTouchPriority(-(self.layerNum-1)*20-5)
    rightMask:setIsSallow(true)
    rightMask:setOpacity(0)
    
	posY=posY - 45
	self.rewardTb=rebelVoApi:getRebelReward(self.data)
	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.dialogWidth - 60,110),nil)
	self.rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.rewardTv:setPosition(ccp(30,posY - 95))
	self.rewardTv:setMaxDisToBottomOrTop(80)
	self.bgLayer:addChild(self.rewardTv,2)

	

	posY=posY - 95

	if(allianceVoApi:isHasAlliance())then
		local combo=rebelVoApi:getAttackCombo(self.data.x,self.data.y)
		if(combo>0)then
			local comboLb=GetTTFLabel(getlocal("worldRebel_attackCombo",{combo}),22)
			comboLb:setTag(101)
			comboLb:setColor(G_ColorYellowPro)
			comboLb:setPosition(self.dialogWidth/2,posY)
			self.bgLayer:addChild(comboLb)
			posY=posY - 30
			local buffLb1=GetTTFLabel(getlocal("worldRebel_comboBuff",{""}),22)
			buffLb1:setTag(102)
			buffLb1:setAnchorPoint(ccp(0,0.5))
			buffLb1:setPosition(30,posY)
			self.bgLayer:addChild(buffLb1)
			local buffLb2=GetTTFLabel((rebelCfg.attackBuff*100*combo).."%",22)
			buffLb2:setTag(103)
			buffLb2:setColor(G_ColorGreen)
			buffLb2:setAnchorPoint(ccp(1,0.5))
			buffLb2:setPosition(self.dialogWidth - 30,posY)
			self.bgLayer:addChild(buffLb2)
			posY=posY - 30
			local buffTimeLb=GetTTFLabel(getlocal("costTime1",{""}),22)
			buffTimeLb:setTag(104)
			buffTimeLb:setAnchorPoint(ccp(0,0.5))
			buffTimeLb:setPosition(30,posY)
			self.bgLayer:addChild(buffTimeLb)
			if(base.serverTime<rebelVoApi:getComboLeftTime())then
				self.buffLeftLb=GetTTFLabel(GetTimeStr(rebelVoApi:getComboLeftTime() - base.serverTime),22)
				self.buffLeftLb:setColor(G_ColorGreen)
			else
				self.buffLeftLb=GetTTFLabel("0",22)
			end
			self.buffLeftLb:setAnchorPoint(ccp(1,0.5))
			self.buffLeftLb:setPosition(self.dialogWidth - 30,posY)
			self.bgLayer:addChild(self.buffLeftLb)
		else
			posY=posY - 60
		end
		local noComboLb=GetTTFLabelWrap(getlocal("worldRebel_comboTitle"),23,CCSizeMake(self.dialogWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		noComboLb:setTag(105)
		noComboLb:setPosition(self.dialogWidth/2,posY + 30)
		self.bgLayer:addChild(noComboLb)
		if(combo>0)then
			noComboLb:setVisible(false)
		end
	else
		local allianceLb=GetTTFLabelWrap(getlocal("worldRebel_needAlliance"),23,CCSizeMake(self.dialogWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		allianceLb:setPosition(self.dialogWidth/2,posY - 30)
		self.bgLayer:addChild(allianceLb)
		posY=posY - 60
	end

	self.energyIconList={}
	self.curEnergy=rebelVoApi:getRebelEnergy()
	local maxEnergy=rebelCfg.energyMax

	local function onBuyEnergy()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		if(rebelVoApi:getRebelEnergy()>=rebelCfg.energyMax)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("worldRebel_energyFull"),30)
			do return end
		end
		if(allianceVoApi:isHasAlliance()==false)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("worldRebel_needAlliance"),30)
			do return end
		end
		if(rebelVoApi:checkCanBuyRebelEnergy())then
			self:showBuyEnergyDialog()
		else
			if(playerVoApi:getVipLevel()>=tonumber(playerVoApi:getMaxLvByKey("maxVip")))then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage24001"),30)
			else
				local function onConfirm()
					self:close()
					vipVoApi:showRechargeDialog(3)
				end
				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("worldRebel_energyBuyMax"),nil,4)
			end
		end
	end

	-- 体力 
	-- local powerBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),onBuyEnergy)
    -- powerBgSp:setContentSize(CCSize(120,40))
    -- powerBgSp:setAnchorPoint(ccp(0.5,0.5))
    -- powerBgSp:setPosition(self.dialogWidth/2,85)
    -- powerBgSp:setTouchPriority(-(self.layerNum-1)*20-7)
    -- powerBgSp:setOpacity(0)
    -- dialogBg:addChild(powerBgSp)

    -- self.powerLb = GetTTFLabelWrap(self.curEnergy.."/"..maxEnergy,G_getLS(20,16),CCSizeMake(powerBgSp:getContentSize().width-65,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- self.powerLb:setAnchorPoint(ccp(0.5,0.5))
    -- self.powerLb:setPosition(G_getW(powerBgSp)/2,powerBgSp:getContentSize().height/2)
    -- powerBgSp:addChild(self.powerLb)

    -- local powerAddSp = CCSprite:createWithSpriteFrameName("newUI_plusBtn.png")
    -- powerAddSp:setAnchorPoint(ccp(0,0.5))
    -- powerAddSp:setPosition(G_getW(powerBgSp)-30,self.powerLb:getPositionY())
    -- powerBgSp:addChild(powerAddSp)
	-- powerAddSp:setScale(0.7)

	local function onScout()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		self:scout()
	end
	local scoutItem=GetButtonItem("newBtn_lookAt.png","newBtn_lookAt.png","newBtn_lookAt.png",onScout,2,"",25)
	scoutItem:setScale(1)
	local scoutBtn=CCMenu:createWithItem(scoutItem)
	scoutBtn:setPosition(175,0)
	scoutBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(scoutBtn)
	

	local atkNum = 1
    local cb1 = function(selectIdx)
		atkNum = selectIdx
		self.atkNum = atkNum
    end
	self.atkNum = atkNum
    -- G_createComboBoxBtn("",{"1","3"},cb1,self.layerNum+1,1,{1,1,1},90,false,1,1,{pos={self.dialogWidth-140,30},parent=self.bgLayer,showProNum=2})

	local fcolorTb = {}
	if rebelVoApi:getRebelEnergy() < rebelCfg.attackConsume1 then
		fcolorTb = {G_ColorRed,G_ColorRed}
	elseif rebelVoApi:getRebelEnergy() < rebelCfg.attackConsume2 then
		fcolorTb = {G_ColorWhite,G_ColorRed}
	else
		fcolorTb = {G_ColorWhite,G_ColorWhite}
	end
	local listParams = {pos={self.dialogWidth/2-30,65},parent=dialogBg,showProNum=2,fcolorTb=fcolorTb,lbPos1=ccp(10,0)}
    listParams.picName = {"newUI_numBkg.png", "newUI_comboxBtn.png", "newUI_comboxBtn.png"}
    self.ccListView1 = G_createComboBoxBtn("",{"1/"..maxEnergy,"3/"..maxEnergy},cb1,self.layerNum+1,1,{1,1,1},100,false,1,1, listParams)

	local powerIconSp = CCSprite:createWithSpriteFrameName("serverWarTIcon2.png")
    powerIconSp:setAnchorPoint(ccp(1,0.5))
    powerIconSp:setPosition(self.dialogWidth/2-15,85)
    dialogBg:addChild(powerIconSp,9)
    powerIconSp:setScale(0.8)

	local function onAttack()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		if tonumber(atkNum) == 1 then
			self:attack()
		else
			self:multiAttack()
		end
	end
	local attackItem=GetButtonItem("newBtn_att.png","newBtn_att.png","newBtn_att.png",onAttack,2,"",25)
	attackItem:setScale(1)
	local attackBtn=CCMenu:createWithItem(attackItem)
	attackBtn:setPosition(self.dialogWidth-175,0)
	attackBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(attackBtn)
	
	if(allianceVoApi:isHasAlliance()==false)then
		scoutItem:setEnabled(false)
		attackItem:setEnabled(false)
		-- multiItem:setEnabled(false)
	end
end

function worldRebelSmallDialog:showIntro()
	if(self.infoLayer)then
		do return end
	end
	local layerNum=self.layerNum + 1
	local tv
	local function onClose()
		if(tv and tv:getIsScrolled())then
			do return end
		end
		if(self.infoLayer)then
			self.infoLayer:removeFromParentAndCleanup(true)
			self.infoLayer=nil
		end
	end
	self.infoLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),onClose)
	self.infoLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.infoLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.infoLayer:setOpacity(120)
	self.infoLayer:setAnchorPoint(ccp(0,0))
	self.infoLayer:setPosition(ccp(0,0))
	self.dialogLayer:addChild(self.infoLayer,5)
	local height=500
	local dialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),onClose)
	dialogBg:setContentSize(CCSizeMake(530,height))
	dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.infoLayer:addChild(dialogBg)
	local btnSize=25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        btnSize=20
    end
	local function eventHandler(handler,fn,idx,cel)
		if fn=="numberOfCellsInTableView" then
			return 1
		elseif fn=="tableCellSizeForIndex" then
			return CCSizeMake(470,400)
		elseif fn=="tableCellAtIndex" then
			local cell=CCTableViewCell:new()
			cell:autorelease()
			local posX,posY=0,400
			local lb=GetTTFLabel(getlocal("shuoming"),28)
			lb:setColor(G_ColorYellowPro)
			lb:setAnchorPoint(ccp(0.5,1))
			lb:setPosition(470/2,posY)
			cell:addChild(lb)
			posY=posY - lb:getContentSize().height - 10
			local lb=GetTTFLabelWrap(getlocal("worldRebel_info1"),btnSize,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			lb:setAnchorPoint(ccp(0,1))
			lb:setPosition(0,posY)
			cell:addChild(lb)
			posY=posY - lb:getContentSize().height - 10
			local lb=GetTTFLabelWrap(getlocal("worldRebel_info2"),btnSize,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			lb:setAnchorPoint(ccp(0,1))
			lb:setPosition(0,posY)
			cell:addChild(lb)
			posY=posY - lb:getContentSize().height - 10
			local lb=GetTTFLabelWrap(getlocal("worldRebel_info3"),btnSize,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			lb:setAnchorPoint(ccp(0,1))
			lb:setPosition(0,posY)
			cell:addChild(lb)
			posY=posY - lb:getContentSize().height - 10
			local lb=GetTTFLabelWrap(getlocal("worldRebel_info4"),btnSize,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			lb:setAnchorPoint(ccp(0,1))
			lb:setPosition(0,posY)
			cell:addChild(lb)
			posY=posY - lb:getContentSize().height - 10
			-- local lb,height=G_getRichTextLabel(getlocal("worldRebel_info5",{(rebelCfg.startDamage*100).."%%"}),{G_ColorWhite,G_ColorGreen,G_ColorWhite},25,470,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			local lb = GetTTFLabelWrap(getlocal("worldRebel_info5",{(rebelCfg.startDamage*100).."%%"}),btnSize,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			height = lb:getContentSize().height
			lb:setAnchorPoint(ccp(0,1))
			lb:setPosition(0,posY)
			cell:addChild(lb)
			posY=posY - height - 10
			-- local lb,height=G_getRichTextLabel(getlocal("worldRebel_info6",{(rebelCfg.damageRatio*100).."%%"}),{G_ColorWhite,G_ColorRed,G_ColorWhite},25,470,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			local lb = GetTTFLabelWrap(getlocal("worldRebel_info6",{(rebelCfg.damageRatio*100).."%%"}),btnSize,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			height= lb:getContentSize().height
			lb:setAnchorPoint(ccp(0,1))
			lb:setPosition(0,posY)
			cell:addChild(lb)
			posY=posY - height - 10
			return cell
		elseif fn=="ccTouchBegan" then
			return true
		elseif fn=="ccTouchMoved" then
		elseif fn=="ccTouchEnded"  then
		end
	end
	local hd=LuaEventHandler:createHandler(eventHandler)
	tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(470,height - 80),nil)
	tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
	tv:setPosition(ccp(30,40))
	tv:setMaxDisToBottomOrTop(80)
	dialogBg:addChild(tv)
end

function worldRebelSmallDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return #self.rewardTb
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(90,90)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local function checkTvScroll()
			if self.rewardTv and self.rewardTv:getScrollEnable()==true and self.rewardTv:getIsScrolled()==false then
				return true
			else
				return false
			end
		end
		local rewardIcon=G_getItemIcon(self.rewardTb[idx + 1],80,true,self.layerNum+1,checkTvScroll,self.rewardTv,nil,nil,nil,nil,80)
		rewardIcon:setTouchPriority(-(self.layerNum-1)*20-3)
		rewardIcon:setPosition(45,45)
		cell:addChild(rewardIcon)
		return cell
	elseif fn=="ccTouchBegan" then
		return true
	elseif fn=="ccTouchMoved" then
	elseif fn=="ccTouchEnded"  then
	end
end

function worldRebelSmallDialog:showBuyEnergyDialog()
	if(self.energyLayer)then
		do return end
	end
	self.numLb = nil
	self.slider = nil
	local layerNum=self.layerNum + 2
	local function onClose()
		if(self.energyLayer)then
			self.energyLayer:removeFromParentAndCleanup(true)
			self.energyLayer=nil
			self.energyCountDown=nil
		end
	end

	local height = 510
	local width = 530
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
	self.energyCountDown=GetTTFLabel(getlocal("worldRebel_buyEnergyConfirm1",{GetTimeStr(recoverLeft)}),G_getLS(20,18))
	local buyLimitLb
	local buyLimitLb=GetTTFLabelWrap(getlocal("worldRebel_buyEnergyNum",{rebelVoApi:getBuyEnergy(),rebelCfg.vipBuyLimit[playerVoApi:getVipLevel() + 1]}),G_getLS(20,18),CCSizeMake(470,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)

	local dialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function ( ... )end)
	dialogBg:setTouchPriority(-(layerNum-1)*20-2)
	dialogBg:setContentSize(CCSizeMake(width,height))
	dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.energyLayer:addChild(dialogBg)
	self.energyCountDown:setAnchorPoint(ccp(0.5,1))
	self.energyCountDown:setPosition(width/2,height - 210)
	dialogBg:addChild(self.energyCountDown,2)
	buyLimitLb:setAnchorPoint(ccp(0.5,1))
	buyLimitLb:setPosition(width/2,height - 210 - self.energyCountDown:getContentSize().height)
	dialogBg:addChild(buyLimitLb,2)

	local titleLb=GetTTFLabel(getlocal("dialog_title_prompt"),G_t4)
	titleLb:setPosition(ccp(width / 2,height - 22.5))
	dialogBg:addChild(titleLb)

	local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",onClose,nil,nil,nil)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtnItem:setPosition(width - 30,height - 23)
	local closeBtn=CCMenu:createWithItem(closeBtnItem)
	closeBtn:setTouchPriority(-(layerNum-1)*20-3)
	closeBtn:setPosition(0,0)
	dialogBg:addChild(closeBtn,1)

	local bkgSp=G_addSp_noPlist(dialogBg,"public/acMmmy/acMmmy_bkg3.jpg",ccp(width*0.5, height-48),{anchorCcp=ccp(0.5,1)})
    G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+25), "serverWarTIcon2.png", {anchorCcp=ccp(0.5, 0.5), childNum=1,scale=1.5})

	local sliderBgSp=G_addScale9Sp(dialogBg, ccp(G_getW(dialogBg)/2, 120), "nnsImage_s9bg1.png", CCRect(10,10,1,1), CCSizeMake(self.bgSize.width - 15, 130), {anchorCcp=ccp(0.5, 0), chilNum=2} )
	sliderBgSp:setOpacity(0)
	local costLb = nil
	local buyNum = 1
	local function getCost(num)
		
	end
	local function sliderTouch(handler,object)
        if self.slider then
            local count = math.floor(self.slider:getValue())
			if self.numLb then
				self.numLb:setString(count.."/"..recoverEnergy)
			end

			if costLb then
				local costGem = rebelVoApi:getBuyRebelEneryCostNew(count)
				costLb:setString(costGem)
				if(costGem>playerVoApi:getGems())then
					costLb:setColor(G_ColorRed)
				end
			end
			
			buyNum = count
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
	self.slider=slider
    slider:setTouchPriority(-(layerNum-1)*20-3);
    slider:setIsSallow(true);
    slider:setMinimumValue(1)
    slider:setMaximumValue(recoverEnergy)
    slider:setPosition(ccp(G_getW(sliderBgSp)/2, 30))
    slider:setTag(99)
    sliderBgSp:addChild(slider,2)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= 0 then
            slider:setValue(valueNum)
        end
    end
    local function touchNumBg(object,name,tag)
        if recoverEnergy then
          local numLen = string.len(recoverEnergy)
          smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,layerNum+1,numLen,resetSliderValue,getlocal("youhua_buyNum"),getlocal("youhua_setPropNum"))
        end
    end

    local numBg = G_addSp(sliderBgSp, ccp(G_getW(sliderBgSp)/2, G_getH(sliderBgSp)-55), "nnsImage_lbBkg.png", {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=4, layerNum=layerNum, callFun=touchNumBg})
    self.numLb = G_addLb(numBg, G_getC(numBg), math.floor(slider:getValue()).."/"..recoverEnergy, 22, {anchorCcp=ccp(0.5,0.5)})

    local function touchAdd()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        slider:setValue(slider:getValue()+1);
    end
    
    local function touchMinus()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end

    local addSp = G_addSp(sliderBgSp, ccp(G_getW(sliderBgSp) - 50, 30), "newUI_plusBtn.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3, layerNum=layerNum, callFun=touchAdd})
    local minusSp = G_addSp(sliderBgSp, ccp(50, 30), "newUI_minBtn.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3, layerNum=layerNum, callFun=touchMinus})

	local costIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
	costIcon:setPosition(ccp(width/2-30,110))
	dialogBg:addChild(costIcon)
	costLb=GetTTFLabel(recoverCost1,23)
	if(recoverCost1>playerVoApi:getGems())then
		costLb:setColor(G_ColorRed)
	end
	costLb:setPosition(ccp(width/2+10,110))
	dialogBg:addChild(costLb)
	local function onBuy1()
		local costGem = rebelVoApi:getBuyRebelEneryCostNew(buyNum)
		if costGem>playerVoApi:getGems() then
			GemsNotEnoughDialog(nil,nil,recoverCost1 - playerVoApi:getGems(),layerNum+1,recoverCost1)
			do return end
		else
			local function callback()
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),30)
				onClose()
				self:tick()
				local fcolorTb = {}
				if rebelVoApi:getRebelEnergy() < rebelCfg.attackConsume1 then
					fcolorTb = {G_ColorRed,G_ColorRed}
				elseif rebelVoApi:getRebelEnergy() < rebelCfg.attackConsume2 then
					fcolorTb = {G_ColorWhite,G_ColorRed}
				else
					fcolorTb = {G_ColorWhite,G_ColorWhite}
				end
				self.ccListView1.params.fcolorTb = fcolorTb
				self.ccListView1.tv:reloadData()
				if self.atkNum == 1 then
					self.ccListView1.selectLb:setColor(fcolorTb[1])
				else
					self.ccListView1.selectLb:setColor(fcolorTb[2])
				end
			end
			rebelVoApi:buyRebelEnergyNew(buyNum,callback)
		end
	end
	local buyItem1=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onBuy1,2,getlocal("buy",{1}),25)
	local buyBtn=CCMenu:createWithItem(buyItem1)
	buyBtn:setTouchPriority(-(layerNum-1)*20-3)
	buyBtn:setPosition(ccp(width/2,50))
	dialogBg:addChild(buyBtn)
	-- local costIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
	-- costIcon:setPosition(ccp(530 - 120 - 40,110))
	-- dialogBg:addChild(costIcon)
	-- local costLb=GetTTFLabel(recoverCost2,23)
	-- if(recoverCost2>playerVoApi:getGems())then
	-- 	costLb:setColor(G_ColorRed)
	-- end
	-- costLb:setPosition(ccp(530 - 120,110))
	-- dialogBg:addChild(costLb)
	-- local function onBuy2()
	-- 	if recoverCost2>playerVoApi:getGems() then
	-- 		GemsNotEnoughDialog(nil,nil,recoverCost2 - playerVoApi:getGems(),layerNum+1,recoverCost2)
	-- 		do return end
	-- 	else
	-- 		local function callback()
	-- 			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),30)
	-- 			onClose()
	-- 			self:tick()
	-- 		end
	-- 		rebelVoApi:buyRebelEnergy(recoverEnergy,callback)
	-- 	end
	-- end
	-- local buyItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onBuy2,2,getlocal("worldRebel_buyEnergyBtn",{recoverEnergy}),25)
	-- local buyBtn2=CCMenu:createWithItem(buyItem2)
	-- buyBtn2:setTouchPriority(-(layerNum-1)*20-3)
	-- buyBtn2:setPosition(ccp(530 - 120,50))
	-- dialogBg:addChild(buyBtn2)
end

function worldRebelSmallDialog:scout()
	if self.data.ptEndTime<=base.serverTime then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("worldRebel_expire"),true,self.layerNum)
		self:close()
		do return end
	end
	local scoutRes=rebelCfg.troops.scoutConsume[self.data.level] or rebelCfg.troops.scoutConsume[#rebelCfg.troops.scoutConsume]
	local function callBack()
		if playerVoApi:getGold()>=scoutRes then
			-- 验证码
			local function realMapScout()
				local function callback(eid)
					self:realClose()
					if eid then
                        require "luascript/script/game/scene/gamedialog/emailDetailDialog"
						local td=emailDetailDialog:new(self.layerNum + 2,2,eid)
						local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("scout_content_scout_title"),false,self.layerNum + 2)
						sceneGame:addChild(dialog,self.layerNum + 2)
					end
				end
				rebelVoApi:rebelScout(self.data.x,self.data.y,callback,self.layerNum + 2)
			end
			local function checkcodeHandler()
				if base.isCheckCode==1 and base.isCheckCode2 == 0 then
					local function checkcodeSuccess(fn,data)
			        	local ret,sData = base:checkServerData(data)
						if ret==true then
							if sData and sData.data and sData.data.reward then
								local reward = FormatItem(sData.data.reward)
								local rewardStr=getlocal("daily_lotto_tip_10")
								if reward then
									for k,v in pairs(reward) do
										if k==SizeOfTable(reward) then
									        rewardStr = rewardStr .. v.name .. " x" .. v.num
									    else
									        rewardStr = rewardStr .. v.name .. " x" .. v.num .. ","
									    end
									end
									smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rewardStr ,30)
								end
							end
						-- elseif sData.ret==-6010 then
						end
			        	realMapScout()
			        end
			        socketHelper:checkcodereward(checkcodeSuccess)
			    end
			end
			
			if G_isCheckCode()==true then
				self:realClose()
				smallDialog:initCheckCodeDialog(self.layerNum+2,checkcodeHandler)
			else
				realMapScout()
			end
		else
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("reputation_scene_money_require"),true,self.layerNum + 2)
		end
	end
	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("rebel_info_scout_tip",{scoutRes}),nil,self.layerNum + 2)
end

--进攻
function worldRebelSmallDialog:attack(atkNum)
	if self.data.ptEndTime<=base.serverTime then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("worldRebel_expire"),true,self.layerNum)
		self:close()
		do return end
	end
	--判断是否有能量
	if rebelVoApi:getRebelEnergy()<rebelCfg.attackConsume1 then
		if(rebelVoApi:checkCanBuyRebelEnergy())then
			self:showBuyEnergyDialog()
		else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17041"),30)
		end
		do return end
	end
	self:realClose()
    require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
	local td=tankAttackDialog:new(self.data.type,self.data,4,1)
	local tbArr={getlocal("AEFFighting"),getlocal("dispatchCard"),getlocal("repair")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("AEFFighting"),true,7)
	sceneGame:addChild(dialog,4)
end

--高级进攻
function worldRebelSmallDialog:multiAttack()
	if self.data.ptEndTime<=base.serverTime then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("worldRebel_expire"),true,self.layerNum)
		self:close()
		do return end
	end
	--判断是否有能量
	if rebelVoApi:getRebelEnergy()<rebelCfg.attackConsume2 then
		if(rebelVoApi:checkCanBuyRebelEnergy())then
			self:showBuyEnergyDialog()
		else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17041"),30)
		end
		do return end
	end
	self:realClose()
    require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
	local td=tankAttackDialog:new(self.data.type,self.data,4,2)
	local tbArr={getlocal("AEFFighting"),getlocal("dispatchCard"),getlocal("repair")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("AEFFighting"),true,7)
	sceneGame:addChild(dialog,4)
end

function worldRebelSmallDialog:showLandType()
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

function worldRebelSmallDialog:tick()
	if(self.data.ptEndTime<=base.serverTime)then
		self:close()
		do return end
	end
	local combo=rebelVoApi:getAttackCombo(self.data.x,self.data.y)
	if(combo<=0)then
		local comboLb=tolua.cast(self.bgLayer:getChildByTag(101),"CCLabelTTF")
		if(comboLb)then
			comboLb:removeFromParentAndCleanup(true)
		end
		local buffLb1=tolua.cast(self.bgLayer:getChildByTag(102),"CCLabelTTF")
		if(buffLb1)then
			buffLb1:removeFromParentAndCleanup(true)
		end
		local buffLb2=tolua.cast(self.bgLayer:getChildByTag(103),"CCLabelTTF")
		if(buffLb2)then
			buffLb2:removeFromParentAndCleanup(true)
		end
		local buffTimeLb=tolua.cast(self.bgLayer:getChildByTag(104),"CCLabelTTF")
		if(buffTimeLb)then
			buffTimeLb:removeFromParentAndCleanup(true)
		end
		local noComboLb=tolua.cast(self.bgLayer:getChildByTag(105),"CCLabelTTF")
		if(noComboLb and noComboLb:isVisible()==false)then
			noComboLb:setVisible(true)
		end
		if(self.buffLeftLb)then
			self.buffLeftLb:removeFromParentAndCleanup(true)
			self.buffLeftLb=nil
		end
	end
	if(self.buffLeftLb)then
		self.buffLeftLb:setString(GetTimeStr(rebelVoApi:getComboLeftTime() - base.serverTime))
	end

	if(self.countdownLb)then
		self.countdownLb:setString(GetTimeStr(self.data.ptEndTime - base.serverTime))
	end
	-- local lbCost1=tolua.cast(self.bgLayer:getChildByTag(201),"CCLabelTTF")
	-- if(lbCost1)then
	-- 	local scoutRes=rebelCfg.troops.scoutConsume[self.data.level] or rebelCfg.troops.scoutConsume[#rebelCfg.troops.scoutConsume]
	-- 	if(playerVoApi:getGold()>=scoutRes)then
	-- 		lbCost1:setColor(G_ColorWhite)
	-- 	else
	-- 		lbCost1:setColor(G_ColorRed)
	-- 	end
	-- end
	if self.powerLb and self.powerLb.setString then
		self.powerLb:setString(rebelVoApi:getRebelEnergy().."/"..rebelCfg.energyMax)
	end
	local lbCost2=tolua.cast(self.bgLayer:getChildByTag(202),"CCLabelTTF")
	if(lbCost2)then
		local costEnergy1=rebelCfg.attackConsume1
		if(rebelVoApi:getRebelEnergy()>=costEnergy1)then
			lbCost2:setColor(G_ColorWhite)
		else
			lbCost2:setColor(G_ColorRed)
		end
	end
	local lbCost3=tolua.cast(self.bgLayer:getChildByTag(203),"CCLabelTTF")
	if(lbCost3)then
		local costEnergy2=rebelCfg.attackConsume2
		if(rebelVoApi:getRebelEnergy()>=costEnergy2)then
			lbCost3:setColor(G_ColorWhite)
		else
			lbCost3:setColor(G_ColorRed)
		end
	end
	if(self.energyCountDown and self.energyCountDown.setString)then
		local recoverLeft=rebelVoApi:getEnergyRecoverTs() - base.serverTime
		if(recoverLeft==0)then
			if(rebelVoApi:getRebelEnergy()>=rebelCfg.energyMax)then
				if(self.energyLayer)then
					self.energyLayer:removeFromParentAndCleanup(true)
					self.energyLayer=nil
					self.energyCountDown=nil
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("worldRebel_energyFull"),30)
				end
			else
				if(self.energyLayer)then
					self.energyLayer:removeFromParentAndCleanup(true)
					self.energyLayer=nil
					self.energyCountDown=nil
					self:showBuyEnergyDialog()
				end
			end
		else
			self.energyCountDown:setString(getlocal("worldRebel_buyEnergyConfirm1",{GetTimeStr(recoverLeft)}))
		end
	end
end

function worldRebelSmallDialog:dispose()
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/worldMap/richMineAndLandForm.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.pvr.ccz")

	G_rp("public/newNearSearchImage")
	G_rp("boatImage/worldMap/worldMapBtn")
    G_rp("boatImage/worldMap/richMineAndLandForm2")
end