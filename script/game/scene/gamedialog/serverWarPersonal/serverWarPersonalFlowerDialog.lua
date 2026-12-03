serverWarPersonalFlowerDialog=smallDialog:new()

function serverWarPersonalFlowerDialog:new(battleData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=550
	self.dialogHeight=830
	self.betIndex=nil -- 默认献花选手为空
	self.battleData=battleData -- 当前对战数据
	if serverWarPersonalVoApi:getBetList()[self.battleData.roundID+1]==nil then
		self.betData = nil
	else
		self.betData=serverWarPersonalVoApi:getBetList()[self.battleData.roundID+1][serverWarPersonalVoApi:convertBattleID(self.battleData.groupID,self.battleData.battleID)]
	end
	if(self.betData)then
		if(self.betData.playerID==self.battleData.id1)then
			self.betIndex=1
		elseif(self.betData.playerID==self.battleData.id2)then
			self.betIndex=2
		else
			self.betIndex=nil
		end
	end
	local cfgIndex=serverWarPersonalCfg.betStyle4Round[self.battleData.roundID+1]
	self.costCfg=serverWarPersonalCfg["betGem_"..cfgIndex]
	self.flowerCfg=serverWarPersonalCfg["winner_"..cfgIndex]

	return nc
end

function serverWarPersonalFlowerDialog:init(layerNum)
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

function serverWarPersonalFlowerDialog:initContent()
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),nilFunc)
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
	local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width+10,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
	
	local titleLb=GetTTFLabel(getlocal("serverwar_bet"),30)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-titleLb:getContentSize().height-5))
	dialogBg:addChild(titleLb,1)

	local posY = self.dialogHeight-130

	self.countDown=serverWarPersonalVoApi:getBattleTimeList()[self.battleData.roundID+1] - serverWarPersonalCfg.betTime - base.serverTime
	self.countDownLb = GetTTFLabelWrap(getlocal("serverwar_betLeftTime",{GetTimeStr(self.countDown)}),25,CCSizeMake(self.dialogWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	self.countDownLb:setAnchorPoint(ccp(0,0.5))
	self.countDownLb:setPosition(ccp(30,posY))
	self.bgLayer:addChild(self.countDownLb)

	-- 添加tick
	base:addNeedRefresh(self)

	posY=posY-5

	local function showInfo()
		PlayEffect(audioCfg.mouseClick)
		local strTb={"\n",getlocal("serverwar_betInfo1"),"\n"}
		local colorTb={G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorGreen,G_ColorWhite}
		local td=smallDialog:new()
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,strTb,25,colorTb)
		sceneGame:addChild(dialog,self.layerNum+1)
	end

	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
	infoItem:setScale(0.9)
	infoItem:setAnchorPoint(ccp(1,1))
	local infoBtn = CCMenu:createWithItem(infoItem);
	infoBtn:setAnchorPoint(ccp(1,1))
	infoBtn:setPosition(ccp(self.dialogWidth-35,self.dialogHeight-90))
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(infoBtn)

	posY=posY-30
	local function onClickCheckBox(object,name,tag)
		if (self.betData and self.betData.playerID) or self.countDown<=0 then
			do return end
		end
		local index=math.floor(tag/10)
		local posY=self.dialogHeight-630
		if(tag%2==1)then
			self.betIndex=index
			for i=1,2 do
				if(i==index)then
					self.checkBoxArr[i][1]:setPositionY(999333)
					self.checkBoxArr[i][2]:setPositionY(posY)
				else
					self.checkBoxArr[i][2]:setPositionY(999333)
					self.checkBoxArr[i][1]:setPositionY(posY)
				end
			end
		else
			self.betIndex=nil
			self.checkBoxArr[index][2]:setPositionY(999333)
			self.checkBoxArr[index][1]:setPositionY(posY)
		end
    end

	local function nilFunc( ... )
		-- body
	end    
    local playerBg = LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_flower_item_bg.png",CCRect(20,20,10,10),nilFunc)
    playerBg:setContentSize(CCSizeMake(self.dialogWidth-65,350))
    playerBg:setAnchorPoint(ccp(0.5,1))
    playerBg:setPosition(ccp(self.dialogWidth/2,posY))
    dialogBg:addChild(playerBg)

    local fontSize = 25
    if G_getCurChoseLanguage()=="ru" then
        fontSize = 16
    elseif G_getCurChoseLanguage()~="cn" then
    	fontSize = 20
    end

    posY = posY - 35

    local roundStr = ""
    if self.battleData.roundID==0 then
        roundStr=getlocal("serverwar_groupMatch")
    else
        roundStr=getlocal("serverwar_knockoutMath")..getlocal("serverwar_roundIndex",{self.battleData.roundID})
    end
    -- 映射
	local map={a=1,b=2,c=3,d=4,e=5,f=6,g=7,h=8,i=9,j=10,k=11,l=12,m=13,n=14,o=15,p=16}
    local newBattleID = serverWarPersonalVoApi:convertBattleID(self.battleData.groupID,self.battleData.battleID)
    if newBattleID then
        roundStr = roundStr..getlocal("serverwar_groupName"..map[newBattleID])
    end
    local titleLb = GetTTFLabel(roundStr,fontSize)
    titleLb:setPosition(ccp(self.dialogWidth/2,posY))
    titleLb:setColor(G_ColorBlueFlower)
    dialogBg:addChild(titleLb,2)

    local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_flower_title_bg.png",CCRect(20,20,10,10),nilFunc)
    titleBg:setContentSize(CCSizeMake(titleLb:getContentSize().width+70,35))
    titleBg:setPosition(ccp(self.dialogWidth/2,posY))
    dialogBg:addChild(titleBg,1)

     posY = posY - 25

    local vsPic = CCSprite:create("public/vs.png")
    vsPic:setScale(0.8)
    vsPic:setPosition(ccp(self.dialogWidth/2,posY-70))
    dialogBg:addChild(vsPic)

    self.checkBoxArr={{},{}}
	local function onClickHead(object,fn,tag)
		if(tag and tag~=0)then
			local index=tag - 518
			serverWarPersonalVoApi:showPlayerDetailDialog(self.battleData["player"..index],self.layerNum+1)
		end
	end
	for i=1,2 do
		--这里需要考虑有了边框之后这个底框还要不要~~~~~~~
		local headBorder = CCSprite:createWithSpriteFrameName("headerBgSilver.png")
		local posX
		if(i==1)then
			posX=5+(self.dialogWidth-10)/4 - 10
		else
			posX=5+(self.dialogWidth-10)*3/4 + 10
		end
		headBorder:setPosition(ccp(posX,posY-70))
		dialogBg:addChild(headBorder)

		local playerData=self.battleData["player"..i]
		-- local playerPic=playerVoApi:getPlayerPhotoSpById(playerData.pic,onClickHead)--新版人物头像
		local playerPic=playerVoApi:getPlayerPhotoSpGroup2(playerData.pic,{playerData.bpic,playerData.apic},"Icon_BG.png",onClickHead,nil,nil)
		playerPic:setTag(518+i)
		playerPic:setTouchPriority(-(self.layerNum-1)*20-2)
		playerPic:setScale(90/playerPic:getContentSize().width)
		playerPic:setPosition(ccp(posX,posY-75))
		dialogBg:addChild(playerPic,1)

		local serverLb=GetTTFLabel(playerData.serverName,fontSize)
		serverLb:setPosition(ccp(posX,posY-145))
		dialogBg:addChild(serverLb)

		local nameLb=GetTTFLabel(playerData.name,fontSize)
		nameLb:setPosition(ccp(posX,posY-175))
		dialogBg:addChild(nameLb)

		local betNumFontLb = GetTTFLabel(getlocal("serverWar_flower_num",{""}),fontSize)
		betNumFontLb:setPosition(ccp(posX+10,posY-225))
		dialogBg:addChild(betNumFontLb)
		-- 存储两个选手的鲜花总数
		if self.betNum==nil then
			self.betNum = {}
		end
		-- 存储两个选手的鲜花总数
		self.betNum[i] = serverWarPersonalVoApi:getBetNum(self.battleData.roundID,self.battleData.groupID,self.battleData.battleID,i)
		
		if self.betNumLb==nil then
			self.betNumLb = {}
		end
		-- 献花总数label  刷新时会用到
		self.betNumLb[i] = GetTTFLabel(self.betNum[i],fontSize)
		self.betNumLb[i]:setPosition(ccp(posX,posY-255))
		if i==1 then
			betNumFontLb:setColor(G_ColorBlueFlower)
			self.betNumLb[i]:setColor(G_ColorBlueFlower)
		else
			betNumFontLb:setColor(G_ColorRedFlower)
			self.betNumLb[i]:setColor(G_ColorRedFlower)
		end
		dialogBg:addChild(self.betNumLb[i])

		local btnPosX = 0
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			btnPosX = 50
		end
		self.checkBoxArr[i][1]=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",onClickCheckBox)
		self.checkBoxArr[i][1]:setTouchPriority(-(self.layerNum-1)*20-2)
		self.checkBoxArr[i][1]:setPosition(ccp(posX - 30 - btnPosX,self.dialogHeight-630))
		self.checkBoxArr[i][1]:setTag(i*10+1)
		self.bgLayer:addChild(self.checkBoxArr[i][1])
		self.checkBoxArr[i][2]=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtn.png",onClickCheckBox)
		self.checkBoxArr[i][2]:setTouchPriority(-(self.layerNum-1)*20-2)
		self.checkBoxArr[i][2]:setPosition(ccp(posX - 30 - btnPosX,999333))
		self.checkBoxArr[i][2]:setTag(i*10+2)
		self.bgLayer:addChild(self.checkBoxArr[i][2])

		if(self.betData and self.betData.playerID==playerData.id)then
			self.checkBoxArr[i][2]:setPositionY(self.dialogHeight-630)
			self.checkBoxArr[i][1]:setPositionY(999333)
		end

		local betDescLb=GetTTFLabelWrap(getlocal("serverwar_bet"),fontSize,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		betDescLb:setAnchorPoint(ccp(0,0.5))
		betDescLb:setPosition(ccp(posX - btnPosX,self.dialogHeight-630))
		self.bgLayer:addChild(betDescLb)
	end

	posY=posY-340

	-- 进度条背景
	local progressBg = LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_flower_progress.png",CCRect(53,20,1,1),nilFunc)
	progressBg:setContentSize(CCSizeMake(self.dialogWidth-10,47))
	progressBg:setPosition(ccp(self.dialogWidth/2,posY))
	dialogBg:addChild(progressBg,2)

	-- 左侧蓝色进度条  粒子效果
	self.blueBar = CCParticleSystemQuad:create("public/particle_image_progress/progress_bar_blue.plist")
	self.blueBar:setPositionType(kCCPositionTypeGrouped)
	self.blueBar:setAnchorPoint(ccp(0,0.5))
	self.blueBar:setPosition(ccp(45,posY))
	self.blueBar:setScaleX(0.00001)--
	self.blueBar:setAutoRemoveOnFinish(true) -- 自动移除
	self.bgLayer:addChild(self.blueBar,1)

	-- 右侧红色进度条  粒子效果
	self.redBar = CCParticleSystemQuad:create("public/particle_image_progress/progress_bar_red.plist")
	self.redBar:setPositionType(kCCPositionTypeGrouped)
	self.redBar:setAnchorPoint(ccp(1,0.5))
	self.redBar:setPosition(ccp(self.bgLayer:getContentSize().width-45,posY))
	self.redBar:setScaleX(0.00001)
	self.redBar:setAutoRemoveOnFinish(true) -- 自动移除
	self.bgLayer:addChild(self.redBar,1)

	-- 中心爆炸  粒子效果
	self.centerParticle = CCParticleSystemQuad:create("public/particle_image_progress/progress_bar_center.plist")
	self.centerParticle:setPositionType(kCCPositionTypeGrouped)
	self.centerParticle:setAnchorPoint(ccp(0.5,0.5))
	self.centerParticle:setPosition(ccp(-9999,posY))
	self.centerParticle:setScale(0.65)
	self.centerParticle:setAutoRemoveOnFinish(true) -- 自动移除
	self.bgLayer:addChild(self.centerParticle,2)
	-- 初始不显示

	local diff = 3
	local move1 = CCMoveBy:create(0.013,ccp(-diff,0))
	local move2 = CCMoveBy:create(0.013,ccp(diff*2,0))
	local move3 = CCMoveBy:create(0.013,ccp(diff,0))
	local move4 = CCMoveBy:create(0.013,ccp(-diff*2,0))
	local acArr = CCArray:create()
	acArr:addObject(move1)
	acArr:addObject(move2)
	acArr:addObject(move3)
	acArr:addObject(move4)
	local seq2 = CCSequence:create(acArr)
	local repeatForever = CCRepeatForever:create(seq2)
	self.centerParticle:runAction(repeatForever)

	local delayTime = CCDelayTime:create(0.8)
	local function particleShow()
		-- 刷新献花信息   因为粒子系统需要时间缓冲  所以碰撞点延迟出现
		self:refreshBetInfo()
	end
	local callFunc = CCCallFunc:create(particleShow)
	local seq1 = CCSequence:createWithTwoActions(delayTime,callFunc)
	self.redBar:runAction(seq1)

	posY=posY-120

	local alreadyBetFlower=0
	if(self.betData and self.betData.times>0)then
		alreadyBetFlower=self.flowerCfg[self.betData.times]
	end
	self.flowerNumLb=GetTTFLabel(getlocal("serverwar_alreadyBet",{alreadyBetFlower}),fontSize)
	self.flowerNumLb:setPosition(ccp(self.dialogWidth/2,posY-15))
	self.bgLayer:addChild(self.flowerNumLb)

	posY=posY-42
	
	local function onBet()
		self:bet()
	end
	self.betItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",onBet)
	local betBtn=CCMenu:createWithItem(self.betItem)
	betBtn:setPosition(ccp(self.dialogWidth/2,posY-45))
	betBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(betBtn)

	local costStr
	--超时
	if(self.betData and self.betData.times>=#self.costCfg)then
		self.betItem:setEnabled(false)
		costStr=getlocal("backstage121")
	else
		costStr=getlocal("serverwar_betNum",{self:getNextFlowerCost()})
	end
	self.betFlowerNumLb=GetTTFLabel(costStr,fontSize)
	self.betFlowerNumLb:setPosition(ccp(self.dialogWidth/2,posY-45))
	self.bgLayer:addChild(self.betFlowerNumLb)

	self.dialogLayer:addChild(self.bgLayer,1)
end

function serverWarPersonalFlowerDialog:getNextFlowerCost()
	if(self.betData and self.betData.times>0)then
		return self.flowerCfg[self.betData.times+1]-self.flowerCfg[self.betData.times]
	else
		return self.flowerCfg[1]
	end
end

function serverWarPersonalFlowerDialog:getNextCoinCost()
	if(self.betData)then
		return self.costCfg[self.betData.times+1]
	else
		return self.costCfg[1]
	end
end

function serverWarPersonalFlowerDialog:bet()
	--已经投注而且投的不是这一场
	-- if(self.betData and (self.betData.battleID~=self.battleData.battleID or self.betData.groupID~=self.battleData.groupID))then
	-- 	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_errorAlreadyBet"),30)
	-- 	do return end
	-- end
	if(self.betIndex==nil)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_errorNoTarget"),30)
		do return end
	end
	local times
	if(self.betData)then
		times=self.betData.times
	else
		times=0
	end
	if(times<#self.costCfg)then
		local coinCost=self:getNextCoinCost()
		if(playerVoApi:getGems()<coinCost)then
			GemsNotEnoughDialog(nil,nil,coinCost-playerVoApi:getGems(),self.layerNum+1,coinCost)
			do return end
		end
		local function onConfirm()
			local function callback()
				local newBattleID = serverWarPersonalVoApi:convertBattleID(self.battleData.groupID,self.battleData.battleID)
				self.betData=serverWarPersonalVoApi:getBetList()[self.battleData.roundID+1][newBattleID]
				local cfgIndex=serverWarPersonalCfg.betStyle4Round[self.battleData.roundID+1]
				self.costCfg=serverWarPersonalCfg["betGem_"..cfgIndex]
				self.flowerCfg=serverWarPersonalCfg["winner_"..cfgIndex]
				-- 已经献花数量
				local alreadyBetFlower=self.flowerCfg[self.betData.times]
				self.flowerNumLb:setString(getlocal("serverwar_alreadyBet",{alreadyBetFlower}))
				-- 本次增加的鲜花数
				local thisTimeBetNum = alreadyBetFlower
				if self.betData.times>1 then
					thisTimeBetNum = alreadyBetFlower - self.flowerCfg[self.betData.times-1]
				end
				-- 更新对战列表里面的玩家鲜花总数
				serverWarPersonalVoApi:addPlayerFlowerNum(self.battleData.roundID,self.battleData.groupID,self.battleData.battleID,self.betIndex,thisTimeBetNum)
				-- 刷新label和进度条
				self:refreshBetInfo()
				local costStr
				if(self.betData.times>=#self.costCfg)then
					self.betItem:setEnabled(false)
					costStr=getlocal("backstage121")
				else
					costStr=getlocal("serverwar_betNum",{self:getNextFlowerCost()})
				end
				self.betFlowerNumLb:setString(costStr)
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_betSuccessTip"),30)
			end
			serverWarPersonalVoApi:bet(self.battleData.roundID,self.battleData.groupID,self.battleData.battleID,self.battleData["id"..self.betIndex],callback)
		end
		local flowerCost=self:getNextFlowerCost()
		local serverName=self.battleData["player"..self.betIndex].serverName
		local playerName=self.battleData["player"..self.betIndex].name
		local str=getlocal("serverwar_betToPlayerDesc",{coinCost,flowerCost,serverName,playerName})
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
	end
end

function serverWarPersonalFlowerDialog:tick()
	self.countDown=self.countDown-1
	if self.countDownLb then
		self.countDownLb:setString(getlocal("serverwar_betLeftTime",{GetTimeStr(self.countDown)}))
	end
	if(self.countDown<=0)then
		base:removeFromNeedRefresh(self)
		self.betItem:setEnabled(false)
	end
end

function serverWarPersonalFlowerDialog:refreshBetInfo()

	-- 更新两个选手的鲜花总数label
	if self.betNum and self.betNumLb then
		for i=1,2 do
			-- 存储两个选手的鲜花总数
			self.betNum[i] = serverWarPersonalVoApi:getBetNum(self.battleData.roundID,self.battleData.groupID,self.battleData.battleID,i)
			-- 献花总数label  刷新时会用到
			if self.betNumLb[i] then
				self.betNumLb[i]:setString(self.betNum[i])
			end
		end
	end
	
	-- 选手1鲜花总数
	local betNum1 = self.betNum[1]<=0 and 1 or self.betNum[1]
	-- 选手2鲜花总数
	local betNum2 = self.betNum[2]<=0 and 1 or self.betNum[2]

	-- 蓝方进度条比例
	local blueScaleX = tonumber(betNum1/(betNum1+betNum2))
	if blueScaleX<0.1 then
		blueScaleX = 0.1
	end
	if blueScaleX>0.9 then
		blueScaleX = 0.9
	end
	-- 红方进度条比例
	local redScaleX = tonumber(betNum2/(betNum1+betNum2))
	if redScaleX<0.1 then
		redScaleX = 0.1
	end
	if redScaleX>0.9 then
		redScaleX = 0.9
	end
	-- 刷新进度条
	if self.blueBar then
		self.blueBar:setScaleX(blueScaleX)
	end
	if self.redBar then
		self.redBar:setScaleX(redScaleX)
	end
	-- 进度条总长度
	local barLenght = 480
	-- 计算中心碰撞点坐标
	local posX = barLenght*blueScaleX + (self.dialogWidth-barLenght)/2
	-- 更新碰撞点位置
	if self.centerParticle then
		self.centerParticle:setPosition(ccp(posX,self.centerParticle:getPositionY()))
	end
end





