serverWarTeamFlowerDialog=smallDialog:new()

function serverWarTeamFlowerDialog:new(battleData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=535
	self.dialogHeight=580

	self.battleData=battleData
	self.betData=serverWarTeamVoApi:getBetList()[self.battleData.roundID]
	if(self.betData)then
		if(self.betData.allianceID==self.battleData.id1)then
			self.betIndex=1
		elseif(self.betData.allianceID==self.battleData.id2)then
			self.betIndex=2
		else
			self.betIndex=nil
		end
	end
	local cfgIndex=serverWarTeamCfg.betStyle4Round[self.battleData.roundID]
	self.costCfg=serverWarTeamCfg["betGem_"..cfgIndex]
	self.flowerCfg=serverWarTeamCfg["winner_"..cfgIndex]
	--CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newUI_image/newAllianceImage.plist")
	G_ap("boatImage/pressedPkg/newUI_image/newAllianceImage")
	return nc
end

function serverWarTeamFlowerDialog:init(layerNum)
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

function serverWarTeamFlowerDialog:initContent()
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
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
	local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.dialogWidth-40,self.dialogHeight-40))
	dialogBg:addChild(self.closeBtn)
	
	local titleLb=GetTTFLabel(getlocal("serverwar_bet"),G_t4)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-22.5))
	titleLb:setColor(G_ColorWhite)
	dialogBg:addChild(titleLb,1)

	local posY=self.dialogHeight-30
	self.countDown=serverWarTeamVoApi:getOutBattleTime(self.battleData.roundID,self.battleData.battleID) - serverWarTeamCfg.setTroopsLimit - base.serverTime
	base:addNeedRefresh(self)

	local fss = 20
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
    	fss = 18
    end

	local bg1 = CCSprite:createWithSpriteFrameName("serverWar_logTitleBg2.png")
	bg1:setScaleX((self.dialogWidth - 16)/bg1:getContentSize().width)
	bg1:setScaleY(30/bg1:getContentSize().height)
	bg1:setPosition(ccp(self.dialogWidth/2,posY - 35))
	self.bgLayer:addChild(bg1,0)

	local bg2 = CCSprite:createWithSpriteFrameName("serverWar_logTitleBg2.png")
	bg2:setScaleX((self.dialogWidth - 16)/bg2:getContentSize().width)
	bg2:setScaleY(270/bg2:getContentSize().height)
	bg2:setAnchorPoint(ccp(0.5,1))
	bg2:setPosition(ccp(self.dialogWidth/2,posY - 35 - 15))
	self.bgLayer:addChild(bg2,0)
	bg2:setOpacity(100)

	local countDownDesc=GetTTFLabel(getlocal("serverwar_betLeftTime",{""}),fss)
	countDownDesc:setColor(G_ColorGreen)
	countDownDesc:setAnchorPoint(ccp(0,0.5))
	countDownDesc:setPosition(ccp(20,posY - 35))
	self.bgLayer:addChild(countDownDesc)

	self.countDownLb=GetTTFLabel(GetTimeStr(self.countDown),fss)
	self.countDownLb:setColor(G_ColorGreen)
	self.countDownLb:setAnchorPoint(ccp(0,0.5))
	self.countDownLb:setPosition(ccp(20 + G_getW(countDownDesc) + 5,posY - 35))
	self.bgLayer:addChild(self.countDownLb)

	local alreadyBetFlower=0
	if(self.betData and self.betData.times>0)then
		alreadyBetFlower=self.flowerCfg[self.betData.times]
	end
	self.flowerNumLb=GetTTFLabel(getlocal("serverwar_alreadyBet",{alreadyBetFlower}),fss)
	self.flowerNumLb:setColor(G_ColorGray2)
	self.flowerNumLb:setAnchorPoint(ccp(1,0.5))
	self.flowerNumLb:setPosition(ccp(self.dialogWidth-20,posY-35))
	self.bgLayer:addChild(self.flowerNumLb)

	posY=posY-45

	local function showInfo()
		PlayEffect(audioCfg.mouseClick)
		local strTb={"\n",getlocal("serverwar_betInfo1"),"\n",getlocal("serverwar_betRewardTitle"),"\n"}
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
	infoBtn:setPosition(ccp(self.dialogWidth-15,self.dialogHeight-80))
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(infoBtn)

	posY=posY-30
	-- local function onClickCheckBox(object,name,tag)
	-- 	if((self.betData and self.betData.allianceID) or self.countDown<=0)then
	-- 		do return end
	-- 	end
	-- 	local index=math.floor(tag/10)
	-- 	local posY=self.dialogHeight-85-45-30-200
	-- 	if(tag%2==1)then
	-- 		self.betIndex=index
	-- 		for i=1,2 do
	-- 			if(i==index)then
	-- 				self.checkBoxArr[i][1]:setPositionY(999333)
	-- 				self.checkBoxArr[i][2]:setPositionY(posY)
	-- 			else
	-- 				self.checkBoxArr[i][2]:setPositionY(999333)
	-- 				self.checkBoxArr[i][1]:setPositionY(posY)
	-- 			end
	-- 		end
	-- 	else
	-- 		self.betIndex=nil
	-- 		self.checkBoxArr[index][2]:setPositionY(999333)
	-- 		self.checkBoxArr[index][1]:setPositionY(posY)
	-- 	end
    -- end
    -- local vsPic1=CCSprite:createWithSpriteFrameName("v.png")
    -- vsPic1:setScale(0.7)
    -- vsPic1:setPosition(ccp(self.dialogWidth/2-30,posY-70))
    -- dialogBg:addChild(vsPic1)
    -- local vsPic2=CCSprite:createWithSpriteFrameName("s.png")
    -- vsPic2:setScale(0.7)
    -- vsPic2:setPosition(ccp(self.dialogWidth/2+30,posY-70))
    -- dialogBg:addChild(vsPic2)
    local vsPic = CCSprite:createWithSpriteFrameName("serverWar_vsBg.png")
    vsPic:setScale(1)
    vsPic:setPosition(ccp(self.dialogWidth/2,posY-70))
    dialogBg:addChild(vsPic)

	G_addSp(vsPic, getCenterPoint(vsPic), "serverWar_vs.png", {anchorCcp=ccp(0.5,0.5), childNum=0, scale=1})	
    self.fBtnTb = {}
	self.betFlowerNumLbTb = {}
	-- local function onClickHead(object,fn,tag)
	-- 	if(tag and tag~=0)then
	-- 		local index=tag - 518
	-- 		serverWarTeamVoApi:showPlayerDetailDialog(self.battleData["alliance"..index],self.layerNum+1)
	-- 	end
	-- end
	for i=1,2 do
		-- local headBorder = CCSprite:createWithSpriteFrameName("headerBgSilver.png")
		local posX
		if(i==1)then
			posX=5+(self.dialogWidth-10)/4 - 10 - 20
		else
			posX=5+(self.dialogWidth-10)*3/4 + 10 + 20
		end
		-- headBorder:setPosition(ccp(posX,posY-70))
		-- dialogBg:addChild(headBorder)

		local allianceData=self.battleData["alliance"..i]
		-- local headPic="photo"..allianceData.pic..".png"
		-- local playerPic = LuaCCSprite:createWithSpriteFrameName(headPic,onClickHead)
		-- playerPic:setTag(518+i)
		-- playerPic:setTouchPriority(-(self.layerNum-1)*20-2)
		-- playerPic:setScale(100/playerPic:getContentSize().width)
		-- playerPic:setPosition(ccp(posX,posY-70))
		-- dialogBg:addChild(playerPic,1)

		local allianceDefaultSp = CCSprite:createWithSpriteFrameName("newAlliance_icon.png")
		allianceDefaultSp:setScale(0.6)
	    allianceDefaultSp:setAnchorPoint(ccp(0.5,0.5))
	    allianceDefaultSp:setPosition(posX,posY-57)
	    dialogBg:addChild(allianceDefaultSp)

	    -- 军团旗帜
		if base.allianceFlagSwitch==1 then
			local allianceSp,allianceIcon = nil,nil
			if allianceData.allianceFlag~=nil and SizeOfTable(allianceData.allianceFlag)==SizeOfTable(allianceFlagCfg.list) then
				allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceData.allianceFlag[1],allianceData.allianceFlag[2],allianceData.allianceFlag[3],allianceData.allianceFlag[4])
			else
				local flagType = allianceFlagVoApi:getDefaultFlag(allianceData.name or "")
				allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(flagType[1],flagType[2],flagType[3],flagType[4])
			end
			 
            allianceSp:setScale((allianceDefaultSp:getContentSize().height*0.6)/allianceSp:getContentSize().height)
            allianceSp:setAnchorPoint(ccp(0.5,0.5))
            allianceSp:setPosition(ccp(posX,posY-57))
            allianceSp:setTag(103)
            dialogBg:addChild(allianceSp,2)

            allianceIcon:setAnchorPoint(ccp(0.5,0.5))
            allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
            allianceSp:addChild(allianceIcon,1)

            local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
            pole:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height+12)
            pole:setAnchorPoint(ccp(0.5,1))
            allianceSp:addChild(pole,-1)
            
            allianceDefaultSp:setVisible(false)
		end 

	    local fontSize = 25
	    local btnPosX = 0
	    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
	    	fontSize = 20
	    	if i==2 then
	    		btnPosX = 50
	    	end
	    end
		-- local str="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
		-- local serverLb=GetTTFLabel(allianceData.serverName,25)
		local serverLb=GetTTFLabelWrap(allianceData.serverName,fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		-- local serverLb=GetTTFLabelWrap(str,25,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		-- serverLb:setColor(G_ColorYellowPro)
		serverLb:setPosition(ccp(posX,posY-117))
		dialogBg:addChild(serverLb)

		-- local nameLb=GetTTFLabel(allianceData.name,25)
		local nameLb=GetTTFLabelWrap(allianceData.name,fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		-- local nameLb=GetTTFLabelWrap(str,25,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		-- nameLb:setColor(G_ColorYellowPro)
		nameLb:setPosition(ccp(posX,serverLb:getPositionY()-serverLb:getContentSize().height))
		dialogBg:addChild(nameLb)

		-- self.checkBoxArr[i][1]=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",onClickCheckBox)
		-- self.checkBoxArr[i][1]:setTouchPriority(-(self.layerNum-1)*20-2)
		-- self.checkBoxArr[i][1]:setPosition(ccp(posX-60- btnPosX,posY-200))
		-- self.checkBoxArr[i][1]:setTag(i*10+1)
		-- self.bgLayer:addChild(self.checkBoxArr[i][1])
		-- self.checkBoxArr[i][2]=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtn.png",onClickCheckBox)
		-- self.checkBoxArr[i][2]:setTouchPriority(-(self.layerNum-1)*20-2)
		-- self.checkBoxArr[i][2]:setPosition(ccp(posX-60-btnPosX,999333))
		-- self.checkBoxArr[i][2]:setTag(i*10+2)
		-- self.bgLayer:addChild(self.checkBoxArr[i][2])

		-- if(self.betData and self.betData.allianceID==allianceData.id)then
		-- 	self.checkBoxArr[i][2]:setPositionY(posY-200)
		-- 	self.checkBoxArr[i][1]:setPositionY(999333)
		-- end

		-- local betDescLb=GetTTFLabel(getlocal("serverwar_bet"),fontSize)
		-- betDescLb:setAnchorPoint(ccp(0,0.5))
		-- betDescLb:setPosition(ccp(posX-30-btnPosX,posY-200))
		-- self.bgLayer:addChild(betDescLb)

		local function fFunc()
			self.betIndex = i
			self:bet()
		end
		self.fBtnTb[i] = G_addBtn(self.bgLayer, self.layerNum, ccp(posX-0-btnPosX,posY-200), "", "newUI_btn3.png", "newUI_btn3.png", fFunc, {anchorCcp=ccp(0.5,0.5), touchNum=2})

		local costStr
		--超时
		if(self.betData and self.betData.times>=#self.costCfg)then
			for k, v in pairs(self.fBtnTb) do
				if v.setEnabled then
					v:setEnabled(false)
				end
			end
			-- self.betItem:setEnabled(false)
			costStr=getlocal("backstage121")
		else
			costStr=getlocal("serverwar_betNum",{self:getNextFlowerCost()})
		end
		self.betFlowerNumLbTb[i]=GetTTFLabel(costStr,G_getLS(22,18))
		self.betFlowerNumLbTb[i]:setPosition(ccp(posX-0-btnPosX,posY-200))
		self.bgLayer:addChild(self.betFlowerNumLbTb[i],4)
	end

	posY=posY-235
	

	posY=posY-35
	-- local function onBet()
	-- 	self:bet()
	-- end
	-- self.betItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",onBet)
	-- local betBtn=CCMenu:createWithItem(self.betItem)
	-- betBtn:setPosition(ccp(self.dialogWidth/2,posY-45))
	-- betBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	-- self.bgLayer:addChild(betBtn)

	local costStr
	--超时
	if(self.betData and self.betData.times>=#self.costCfg)then
		for k, v in pairs(self.fBtnTb) do
			if v.setEnabled then
				v:setEnabled(false)
			end
		end
	else
	end

	posY=posY+30
	local infoTitleLb=GetTTFLabel(getlocal("serverwar_betInfoTitle",{""}),25)
	infoTitleLb:setColor(G_ColorYellowPro)
	infoTitleLb:setAnchorPoint(ccp(0,0.5))
	infoTitleLb:setPosition(ccp(20,posY-20))
	self.bgLayer:addChild(infoTitleLb)

	local infoLb=G_LabelTableView(CCSize(self.dialogWidth-40,posY-40-20),getlocal("serverwarteam_betInfo2"),25,kCCTextAlignmentLeft)
	infoLb:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	infoLb:setPosition(ccp(20,20))
	infoLb:setMaxDisToBottomOrTop(50)
	self.bgLayer:addChild(infoLb)

	self.dialogLayer:addChild(self.bgLayer,1)
end

function serverWarTeamFlowerDialog:getNextFlowerCost()
	if(self.betData and self.betData.times>0)then
		return self.flowerCfg[self.betData.times+1]-self.flowerCfg[self.betData.times]
	else
		return self.flowerCfg[1]
	end
end

function serverWarTeamFlowerDialog:getNextCoinCost()
	if(self.betData)then
		return self.costCfg[self.betData.times+1]
	else
		return self.costCfg[1]
	end
end

function serverWarTeamFlowerDialog:bet()
	--已经投注而且投的不是这一场
	if(self.betData and (self.betData.battleID~=self.battleData.battleID or self.betData.roundID~=self.battleData.roundID))then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_errorAlreadyBet"),30)
		do return end
	end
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
				self.betData=serverWarTeamVoApi:getBetList()[self.battleData.roundID]
				local cfgIndex=serverWarTeamCfg.betStyle4Round[self.battleData.roundID]
				self.costCfg=serverWarTeamCfg["betGem_"..cfgIndex]
				self.flowerCfg=serverWarTeamCfg["winner_"..cfgIndex]

				local alreadyBetFlower=self.flowerCfg[self.betData.times]
				self.flowerNumLb:setString(getlocal("serverwar_alreadyBet",{alreadyBetFlower}))

				local costStr
				if(self.betData.times>=#self.costCfg)then
					for k, v in pairs(self.fBtnTb) do
						if v.setEnabled then
							v:setEnabled(false)
						end
					end
					-- self.betItem:setEnabled(false)
					costStr=getlocal("backstage121")
				else
					costStr=getlocal("serverwar_betNum",{self:getNextFlowerCost()})
				end
				-- self.betFlowerNumLb:setString(costStr)
				for k, v in pairs(self.betFlowerNumLbTb) do
					if v.setString then
						v:setString(costStr)
					end
				end
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_betSuccessTip"),30)
			end
			serverWarTeamVoApi:bet(2,self.battleData.roundID,self.battleData.battleID,self.battleData["id"..self.betIndex],callback)
		end
		local flowerCost=self:getNextFlowerCost()
		local serverName=self.battleData["alliance"..self.betIndex].serverName
		local allianceName=self.battleData["alliance"..self.betIndex].name
		local str=getlocal("serverwar_betToPlayerDesc",{coinCost,flowerCost,serverName,allianceName})
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
	end
end

function serverWarTeamFlowerDialog:tick()
	if self.countDown then
		self.countDown=self.countDown-1
		self.countDownLb:setString(GetTimeStr(self.countDown))
		if(self.countDown<=0)then
			base:removeFromNeedRefresh(self)
			for k, v in pairs(self.fBtnTb) do
				if v.setEnabled then
					v:setEnabled(false)
				end
			end
			-- self.betItem:setEnabled(false)
		end
	end
end

function smallDialog:dispose()
	--CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newUI_image/newAllianceImage.plist")
    --CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newUI_image/newAllianceImage.pvr.ccz")
	G_rp("boatImage/pressedPkg/newUI_image/newAllianceImage")
end


