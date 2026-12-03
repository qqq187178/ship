--配件强化的tab
accessoryEquipDialogTabUpgrade={}

function accessoryEquipDialogTabUpgrade:new(tankID,partID)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.tankID=tankID
	nc.partID=partID
	nc.data=accessoryVoApi:getAccessoryByPart(tankID,partID)
	nc.isSelected = false--是否勾选成功率补至100%
	return nc
end

function accessoryEquipDialogTabUpgrade:init(layerNum)
	local strSize2 = 25
    if G_isLongLanguage()==true then
        strSize2 =18
    end
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
	local bg=CCSprite:create("public/hero/heroequip/equipBigBg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	bg:setScale((G_VisibleSizeWidth - 42)/bg:getContentSize().width)
	bg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 288)
	self.bgLayer:addChild(bg)

	local iconBg=CCSprite:createWithSpriteFrameName("accessoryRoundBg.png")
	iconBg:setPosition(130,G_VisibleSizeHeight - 288)
	self.bgLayer:addChild(iconBg)

	local function nilFun()
	end
	if self.data==nil then
		do return end
	end
	local icon=accessoryVoApi:getAccessoryIconNew(self.data.type,70,100)
	icon:setPosition(130,G_VisibleSizeHeight - 288)
	icon:setTag(11011)
	self.bgLayer:addChild(icon)
	local rankTip=CCSprite:createWithSpriteFrameName("IconLevel.png")
	self.rankLb=GetTTFLabel(self.data.rank,30)
	self.rankLb:setPosition(ccp(rankTip:getContentSize().width/2,rankTip:getContentSize().height/2))
	rankTip:addChild(self.rankLb)
	rankTip:setScale(0.5)
	rankTip:setAnchorPoint(ccp(0,1))
	rankTip:setPosition(ccp(0,100))
	icon:addChild(rankTip)
	self.lvLb1=GetTTFLabel(getlocal("fightLevel",{self.data.lv}),20)
	self.lvLb1:setAnchorPoint(ccp(1,0))
	self.lvLb1:setPosition(ccp(85,5))
	icon:addChild(self.lvLb1)
	if(self.data.bind==1 and self.data:getConfigData("quality")>3 and base.accessoryTech==1)then
		local techTip=CCSprite:createWithSpriteFrameName("IconLevelBlue.png")
		self.techLb=GetTTFLabel(self.data.techLv or 0,30)
		self.techLb:setPosition(getCenterPoint(techTip))
		techTip:addChild(self.techLb)
		techTip:setScale(0.5)
		techTip:setAnchorPoint(ccp(1,1))
		techTip:setPosition(ccp(98,100))
		icon:addChild(techTip)
	end

	local nameSize = 25
	local nameWidth = 40
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="ja" then
		nameSize = 20
		nameWidth = 80
	end
	local nameLb=GetTTFLabelWrap(getlocal(self.data:getConfigData("name")),nameSize,CCSizeMake(icon:getContentSize().width+nameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	nameLb:setAnchorPoint(ccp(0.5,1))
	local posX,posY=icon:getPosition()
	nameLb:setPosition(posX,posY - icon:getContentSize().height/2 - 20)
	self.bgLayer:addChild(nameLb)

	local titleLb=GetTTFLabel(getlocal("accessory_attChange"),28)
	local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryOperateNameBg.png",CCRect(20,0,153,35),nilFun)
	titleBg:setContentSize(CCSizeMake(titleLb:getContentSize().width + 60,titleLb:getContentSize().height + 16))
	titleBg:setPosition(240 + titleLb:getContentSize().width/2,G_VisibleSizeHeight - 190)
	self.bgLayer:addChild(titleBg)
	titleLb:setColor(G_ColorYellowPro)
	titleLb:setPosition(240 + titleLb:getContentSize().width/2,G_VisibleSizeHeight - 190)
	self.bgLayer:addChild(titleLb)

	local attTb=self.data:getAttWithSuccinct()
	local differenceTb=self.data:getConfigData("lvGrow")
	local attTypeTb=self.data:getConfigData("attType")
	local attEffectTb=accessoryCfg.attEffect
	
	posX,posY=240,G_VisibleSizeHeight - 250
	self.lvLb=GetTTFLabel(getlocal("accessory_lv",{self.data.lv}),strSize2)
	self.lvLb:setAnchorPoint(ccp(0,0))
	self.lvLb:setPosition(posX,posY)
	self.bgLayer:addChild(self.lvLb)

    self.upLb1=GetTTFLabel("    ↑ +1",strSize2)
	self.upLb1:setAnchorPoint(ccp(0,0))
	self.upLb1:setColor(G_ColorGreen)
	self.upLb1:setPosition(posX+self.lvLb:getContentSize().width+5,posY)
	self.bgLayer:addChild(self.upLb1)
	if(self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel"))then
		self.upLb1:setString(" "..getlocal("donatePointMax"))
		self.upLb1:setColor(G_ColorYellowPro)
	end
	self.attLbTb={}
	self.attUpLbTb={}

	for k,v in pairs(attTypeTb) do
		posY=posY-30
		local effectStr
		local diffrenceStr
		if(attEffectTb[v]==1)then
			effectStr=string.format("%.2f",attTb[v]).."%%"
			diffrenceStr=differenceTb[k].."%"
		else
			effectStr=attTb[v]
			diffrenceStr=differenceTb[k]
		end
		local attLb=GetTTFLabel(getlocal("accessory_attAdd_"..v,{effectStr}),strSize2)
		attLb:setAnchorPoint(ccp(0,0))
		attLb:setPosition(posX,posY)
		self.bgLayer:addChild(attLb)
		self.attLbTb[k]=attLb

        local upLbTmp=GetTTFLabel("    ↑ +"..diffrenceStr,strSize2)
		upLbTmp:setColor(G_ColorGreen)
		upLbTmp:setAnchorPoint(ccp(0,0))
		upLbTmp:setPosition(posX+attLb:getContentSize().width,posY)
		self.bgLayer:addChild(upLbTmp)
		self.attUpLbTb[k]=upLbTmp
		if(self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel"))then
			upLbTmp:setVisible(false)
		end
	end

	posY=posY-35
	local oldGs=self.data:getGS()
	self.gsLb=GetTTFLabel(getlocal("accessory_gsAdd",{oldGs}),strSize2)
	self.gsLb:setAnchorPoint(ccp(0,0))
	self.gsLb:setPosition(posX,posY)
	self.bgLayer:addChild(self.gsLb)

	if(self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel"))then
		self.gsUpLb=GetTTFLabel("",strSize2)
		self.gsUpLb:setColor(G_ColorYellowPro)
	else
		local newGs=self.data:getGS(self.data.lv + 1,self.data.rank)
		self.gsUpLb=GetTTFLabel("    ↑ +"..(newGs - oldGs),strSize2)
		self.gsUpLb:setColor(G_ColorGreen)
	end
	self.gsUpLb:setAnchorPoint(ccp(0,0))
	self.gsUpLb:setPosition(posX + self.gsLb:getContentSize().width,posY)
	self.bgLayer:addChild(self.gsUpLb)

	local scale=bg:getScale()
	posY=bg:getPositionY() - bg:getContentSize().height/2*scale

	local failTips = GetTTFLabelWrap(getlocal("accessory_upgrade_failTip",{accessoryCfg.upgradeFailReturnResource * 100 .. "%%"}),strSize2,CCSizeMake(G_VisibleSizeWidth-posX-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
	failTips:setAnchorPoint(ccp(0,0))
	failTips:setPosition(posX,posY + 10)
	self.bgLayer:addChild(failTips)
	failTips:setColor(G_ColorYellow2)


	
	posY= posY - 20
	local costBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(30,0,60,36),nilFun)
	costBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,40))
	costBg:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(costBg)

	local probabilityPosX = G_VisibleSizeWidth/2
	self.probabilityLb=GetTTFLabel(getlocal("tip_succeedRate",{accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data)}),strSize2)
	self.probabilityLb:setAnchorPoint(ccp(0.5,0.5))
	self.probabilityLb:setPosition(probabilityPosX,posY)
	self.bgLayer:addChild(self.probabilityLb)

	--配件合成概率提高
	self:setRateAddLb()
	--yuandanxianli
	-- local vo =activityVoApi:getActivityVo("yuandanxianli")
	-- if vo and activityVoApi:isStart(vo) then
	-- 	  local today = acYuandanxianliVoApi:isStrengToday()
	-- 	  if today==false then
	-- 		self.isToday = today
	-- 		acYuandanxianliVoApi:updateStrengTime()
	-- 		acYuandanxianliVoApi:refreshCurStreng()
	-- 	  end
	-- 	local basisAc = accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data) * acYuandanxianliVoApi:getAccessStreng()
	-- 	if G_getCurChoseLanguage() =="ru" then
	-- 		posX = posX-180
	-- 		posY = posY -30
	-- 	end
	-- 	self.acYuandanTb=GetTTFLabel("+"..basisAc.."%",28)
	-- 	self.acYuandanTb:setAnchorPoint(ccp(0,0))
	-- 	self.bgLayer:addChild(self.acYuandanTb)
	-- 	if acYuandanxianliVoApi:isCanStreng() then
	-- 		local rateWidth = nil
	-- 		if self.addRateLb ==nil then
	-- 			rateWidth =0 
	-- 		else 
	-- 			rateWidth = self.addRateLb:getContentSize().width
	-- 		end
	-- 		self.acYuandanTb:setPosition(probabilityPosX+self.probabilityLb:getContentSize().width+rateWidth+40,posY)
	-- 		self.acYuandanTb:setColor(G_ColorRed)
	-- 	end
	-- end

    if G_isIphone5() == true or G_isIphoneX() == true then
    	posY = posY - 120
    else
    	posY = posY - 90
    end
	self:initUpgradeProp(posY)

    if G_isIphone5() == true or G_isIphoneX() == true then
    	posY = posY - 300
    else
    	posY = posY - 180
    end
    self:initBtns(posY)

	local function refreshListener(event,data)
		for k,v in pairs(data.type) do
			if(v==4 or v==3)then
				self:refresh()
				break
			end
		end
	end
	self.refreshListener=refreshListener
	eventDispatcher:addEventListener("accessory.data.refresh",refreshListener)
	return self.bgLayer
end

function accessoryEquipDialogTabUpgrade:initUpgradeProp(posY)
	local function nilFun()
	end
	local function onClickPropIcon()
		self:showPropSourceDialog()
	end
	local p6Icon=GetBgIcon(accessoryCfg.propCfg.p6.icon,onClickPropIcon,nil,80,80)
	p6Icon:setTouchPriority(-(self.layerNum-1)*20-4)
	p6Icon:setAnchorPoint(ccp(0,0.5))
	p6Icon:setPosition(40,posY)
	self.bgLayer:addChild(p6Icon)

	local posX=430

	local accsize=25
	if G_isLongLanguage()==true then
		accsize=18
	end
	local currentNumLb = GetTTFLabel(getlocal("currentNum"),accsize)
	currentNumLb:setAnchorPoint(ccp(0,0))
	currentNumLb:setPosition(ccp(125,posY + 5))
	self.bgLayer:addChild(currentNumLb)
    
    --当前玩家拥有的工具箱数量
	local p6Num = accessoryVoApi:getUpgradeProp()

	self.amuletLb=GetTTFLabel(p6Num,25)
	self.amuletLb:setAnchorPoint(ccp(0,1))
	self.amuletLb:setPosition(125,posY - 5)
	self.bgLayer:addChild(self.amuletLb)


	local function callbackInput(fn,eB,str,type)
		if type==1 then  --检测文本内容变化
			if str=="" then
				self.lastNumValue="0"
				self.numShowLb:setString(self.lastNumValue)
				do return end
			end
			local strNum=tonumber(str)
			if strNum==nil then
				eB:setText(self.lastNumValue)
			else
				if strNum>=0 and strNum<=self.maxAmuletNum then
					self.lastNumValue=str
				else
					if(strNum<0)then
						eB:setText("0")
						self.lastNumValue="0"
					elseif strNum>self.maxAmuletNum then
						eB:setText(self.maxAmuletNum)
						self.lastNumValue=tostring(self.maxAmuletNum)
					end
				end
			end
			self.numShowLb:setString(self.lastNumValue)
		elseif type==2 then --检测文本输入结束
			eB:setVisible(false)
			self.numShowLb:setString(self.lastNumValue)
			self.probabilityLb:setString(getlocal("tip_succeedRate",{accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,tonumber(self.lastNumValue),self.data)}))
			self:setRateAddLb()
		end
	end
	self.lastNumValue="0"

	local tmp = accessoryVoApi:getUpgradeNeedAmuletNum(self.tankID,self.partID,0,self.data)
	if(tmp>accessoryVoApi:getUpgradeProp())then
		self.maxAmuletNum=accessoryVoApi:getUpgradeProp()
	else
		self.maxAmuletNum=tmp
	end

	local numEditBoxBg=LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png",CCRect(10,10,1,1),nilFun)
	numEditBoxBg:setContentSize(CCSize(120,60))
	local showLbBg=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),nilFun)
	showLbBg:setContentSize(CCSize(120,60))
	showLbBg:setPosition(ccp(posX,posY))
	self.bgLayer:addChild(showLbBg)
	self.numShowLb=GetTTFLabel(self.lastNumValue,28)
	self.numShowLb:setAnchorPoint(ccp(0.5,0.5))
	self.numShowLb:setPosition(ccp(showLbBg:getContentSize().width/2,showLbBg:getContentSize().height/2))
	showLbBg:addChild(self.numShowLb)
	local numEditBox
	numEditBox=CCEditBox:createForLua(CCSize(120,60),numEditBoxBg,nil,nil,callbackInput)
	if G_isIOS()==true then
		numEditBox:setInputMode(CCEditBox.kEditBoxInputModePhoneNumber)
	else
		numEditBox:setInputMode(CCEditBox.kEditBoxInputModeAny)
	end
	numEditBox:setPosition(ccp(posX,posY))
	numEditBox:setText(0)
	numEditBox:setVisible(false)
	self.bgLayer:addChild(numEditBox)
	local function showEditBox()
		if self.isSelected == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_upgrade_tip1"),30)
			do return end
		end
		numEditBox:setText(self.lastNumValue)
		numEditBox:setVisible(true)
	end
	local numEditBoxBg2=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),showEditBox)
	numEditBoxBg2:setPosition(ccp(posX,posY))
	numEditBoxBg2:setContentSize(CCSize(120,60))
	numEditBoxBg2:setTouchPriority(-(self.layerNum-1)*20-4)
	numEditBoxBg2:setOpacity(0)
	self.bgLayer:addChild(numEditBoxBg2)
    
    local function onClickMask()
	end
	local numEditBoxMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(0,0,10,10),onClickMask)
    numEditBoxMask:setContentSize(CCSize(120,60))
	numEditBoxMask:setPosition(ccp(posX,posY))
	self.bgLayer:addChild(numEditBoxMask)
	numEditBoxMask:setTag(6)
	numEditBoxMask:setVisible(false)

	local function onDecrease()
		PlayEffect(audioCfg.mouseClick)
		if self.isSelected == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_upgrade_tip1"),30)
			do return end
		end
		local num=tonumber(self.lastNumValue)
		if(num>0)then
			num=num-1
			self.lastNumValue=tostring(num)
			self.numShowLb:setString(self.lastNumValue)
			numEditBox:setText(self.lastNumValue)
			-- self.probabilityLb:setString(getlocal("tip_succeedRate",{accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,tonumber(self.lastNumValue),self.data)}))
			-- self:setRateAddLb()
		end
        self:updateCostShow(2)
	end
	local decreaseItem=GetButtonItem("lessBtn.png","lessBtn.png","lessBtn.png",onDecrease,nil,nil,28)
	local decreaseBtn=CCMenu:createWithItem(decreaseItem)
	decreaseBtn:setPosition(posX-120,posY)
	decreaseBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(decreaseBtn)

	local function onIcrease()
		PlayEffect(audioCfg.mouseClick)
		if self.isSelected == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_upgrade_tip1"),30)
			do return end
		end

		local num=tonumber(self.lastNumValue)
		if(num<self.maxAmuletNum)then
			num=num+1
			self.lastNumValue=tostring(num)
			self.numShowLb:setString(self.lastNumValue)
			numEditBox:setText(self.lastNumValue)
			-- self.probabilityLb:setString(getlocal("tip_succeedRate",{accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,tonumber(self.lastNumValue),self.data)}))
			-- self:setRateAddLb()
			self:updateCostShow(2)
		else
			local addRate=accessoryVoApi:getVipUpgradeAddRate()
			local addPercent=math.ceil(accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data)*addRate)
			if((accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,tonumber(self.lastNumValue),self.data)+addPercent)<100)then
				self:showPropSourceDialog()
			else
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_upgradePercent100"),30)
			end
		end
	end
	local increaseItem=GetButtonItem("moreBtn.png","moreBtn.png","moreBtn.png",onIcrease,nil,nil,28)
	local increaseBtn=CCMenu:createWithItem(increaseItem)
	increaseBtn:setPosition(posX+120,posY)
	increaseBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(increaseBtn)
    
    if G_isIphone5() == true or G_isIphoneX() == true then
    	posY = posY - 150
    else
    	posY = posY - 90
    end

    
    local selectIcon
    local function touch1(object,name,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)
        if self.isSelected == true then
			selectIcon:initWithSpriteFrameName("LegionCheckBtnUn.png")
			self.isSelected = false
		else
			selectIcon:initWithSpriteFrameName("LegionCheckBtn.png")
			self.isSelected = true
		end
		self:updateCostShow()
	end

    selectIcon=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",touch1)
	selectIcon:setTouchPriority(-(self.layerNum-1)*20-4)
	selectIcon:setPosition(170,posY)
	self.bgLayer:addChild(selectIcon)

	local addProbabilityLb = GetTTFLabelWrap(getlocal("accessory_upgrade_addProbability"),25,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	addProbabilityLb:setAnchorPoint(ccp(0,0.5))
	addProbabilityLb:setPosition(210,posY)
	self.bgLayer:addChild(addProbabilityLb)
end

function accessoryEquipDialogTabUpgrade:initBtns(btnY)
	local btnX1,btnX2 = 160,480
	local iconSize = 40--强化需要的稀土和工具箱的图标大小
	local costFontSize = 20

	local lbSize=28
    if G_isLongLanguage()==true then
        lbSize=20
    end
	local function onMoreClick(tag,object)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:upgradeMore()
	end
	self.upgradeMoreItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onMoreClick,nil,getlocal("accessory_upgrade_more"),lbSize,6)
	self.upgradeMoreItem:setAnchorPoint(ccp(0.5,0))
	local upgradeMoreBtn=CCMenu:createWithItem(self.upgradeMoreItem)
	upgradeMoreBtn:setAnchorPoint(ccp(0.5,0))
	
	upgradeMoreBtn:setPosition(btnX1,btnY - 160)
	upgradeMoreBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(upgradeMoreBtn)

	local upgradeTimesLb = GetTTFLabel("",costFontSize)
	upgradeTimesLb:setPosition(ccp(btnX1,upgradeMoreBtn:getPositionY() - upgradeTimesLb:getContentSize().height/2 - 20))
	self.bgLayer:addChild(upgradeTimesLb)
	upgradeTimesLb:setTag(10)

	--强化n次预计消耗
	local costP6MoreIcon=CCSprite:createWithSpriteFrameName(accessoryCfg.propCfg.p6.icon)
	costP6MoreIcon:setScale(iconSize/costP6MoreIcon:getContentSize().width)
	costP6MoreIcon:setPosition(btnX1-40,btnY)
	self.bgLayer:addChild(costP6MoreIcon)
	costP6MoreIcon:setTag(12)

	local costP6MoreLb = GetTTFLabel("",costFontSize)
	costP6MoreLb:setAnchorPoint(ccp(0,0.5))
	costP6MoreLb:setPosition(costP6MoreIcon:getPositionX() + iconSize/2 + 5,costP6MoreIcon:getPositionY())
	self.bgLayer:addChild(costP6MoreLb)
	costP6MoreLb:setTag(13)

	local mayCostMoreLb = GetTTFLabelWrap(getlocal("accessory_upgrade_mayCost"),costFontSize,CCSizeMake(210,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	mayCostMoreLb:setAnchorPoint(ccp(0,0))
	mayCostMoreLb:setPosition(costP6MoreIcon:getPositionX()-iconSize,costP6MoreIcon:getPositionY() + 10 + iconSize/2)
	self.bgLayer:addChild(mayCostMoreLb)
	mayCostMoreLb:setTag(14)


	local costGoldMoreIcon=CCSprite:createWithSpriteFrameName("resourse_normal_gold.png")
	costGoldMoreIcon:setScale(iconSize/costGoldMoreIcon:getContentSize().width)
	costGoldMoreIcon:setPosition(btnX1-40,btnY - 10 - iconSize)
	self.bgLayer:addChild(costGoldMoreIcon)

	local costGoldMoreLb=GetTTFLabel("",costFontSize)
	costGoldMoreLb:setAnchorPoint(ccp(0,0.5))
	costGoldMoreLb:setPosition(costGoldMoreIcon:getPositionX() +iconSize/2+ 5,costGoldMoreIcon:getPositionY())
	self.bgLayer:addChild(costGoldMoreLb)
	costGoldMoreLb:setTag(11)


	

	

    -- 强化1次相关
	local function onClick(tag,object)
		PlayEffect(audioCfg.mouseClick)
		self:upgrade()
	end
	self.upgradeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClick,nil,getlocal("accessory_upgrade_times",{1}),lbSize)
	self.upgradeItem:setAnchorPoint(ccp(0.5,0))
	local upgradeBtn=CCMenu:createWithItem(self.upgradeItem)
	upgradeBtn:setAnchorPoint(ccp(0.5,0))

	upgradeBtn:setPosition(btnX2,btnY - 160)
	upgradeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(upgradeBtn)
    
	--强化1次预计消耗
	local costP6Icon=CCSprite:createWithSpriteFrameName(accessoryCfg.propCfg.p6.icon)
	costP6Icon:setScale(iconSize/costP6Icon:getContentSize().width)
	costP6Icon:setPosition(btnX2-40,btnY)
	self.bgLayer:addChild(costP6Icon)
	costP6Icon:setTag(22)

	local costP6Lb = GetTTFLabel("",costFontSize)
	costP6Lb:setAnchorPoint(ccp(0,0.5))
	costP6Lb:setPosition(costP6Icon:getPositionX() + 5 + iconSize/2,costP6Icon:getPositionY())
	self.bgLayer:addChild(costP6Lb)
	costP6Lb:setTag(23)

	local mayCostLb = GetTTFLabelWrap(getlocal("accessory_upgrade_mayCost"),costFontSize,CCSizeMake(210,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	mayCostLb:setAnchorPoint(ccp(0,0))
	mayCostLb:setPosition(costP6Icon:getPositionX()-iconSize,costP6Icon:getPositionY() + 10 + iconSize/2)
	self.bgLayer:addChild(mayCostLb)
	mayCostLb:setTag(24)

	local costGoldIcon=CCSprite:createWithSpriteFrameName("resourse_normal_gold.png")
	costGoldIcon:setScale(iconSize/costGoldIcon:getContentSize().width)
	costGoldIcon:setPosition(btnX2-40,btnY - 10 - iconSize)
	self.bgLayer:addChild(costGoldIcon)

	local costGoldLb=GetTTFLabel("",costFontSize)
	costGoldLb:setAnchorPoint(ccp(0,0.5))
	costGoldLb:setPosition(costGoldIcon:getPositionX() + 5 + iconSize/2,costGoldIcon:getPositionY())
	self.bgLayer:addChild(costGoldLb)
	costGoldLb:setTag(21)
    self:updateCostShow()
end

--刷新预计消耗 sType = 1 强化多次   sType = 2 强化1次
function accessoryEquipDialogTabUpgrade:updateCostShow(sType)
	local iconSize = 40--强化需要的稀土和工具箱的图标大小
	--upgradeTimes 当前玩家最大可以强化的次数
	local upgradeTimes,needResource,needAmulet,nextLvNeedRes,nextLvNeedAmulet,needAmuletTb,endFlag = accessoryVoApi:getUpgradeMaxInfo(self.data,10,self.isSelected)
	local useAmulte
	if self.isSelected == true then
		if upgradeTimes > 0 then
			useAmulte = needAmulet
		else
			useAmulte = nextLvNeedAmulet
		end
	else
		useAmulte = tonumber(self.lastNumValue)
	end
	self.probabilityLb:setString(getlocal("tip_succeedRate",{accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,useAmulte,self.data)}))
	self:setRateAddLb()
	if sType == nil or sType == 1 then
	    local upgradeTimesLb = tolua.cast(self.bgLayer:getChildByTag(10),"CCLabelTTF")
	    if upgradeTimesLb then
	    	upgradeTimesLb:setString("("..getlocal("purifying_num",{upgradeTimes})..")")
	    end
        
        local mayCostMoreLb = tolua.cast(self.bgLayer:getChildByTag(14),"CCLabelTTF")
	    local costGoldMoreLb = tolua.cast(self.bgLayer:getChildByTag(11),"CCLabelTTF")
		local costP6MoreLb = tolua.cast(self.bgLayer:getChildByTag(13),"CCLabelTTF")
		local costP6MoreIcon = tolua.cast(self.bgLayer:getChildByTag(12),"CCSprite")
		local numEditBoxMask = tolua.cast(self.bgLayer:getChildByTag(6),"CCSprite")
		if upgradeTimes <= 0 then
			self.upgradeMoreItem:setEnabled(false)
			costGoldMoreLb:setString(FormatNumber(nextLvNeedRes).."/"..FormatNumber(playerVoApi:getGold()))
			if endFlag == 1 then
				costGoldMoreLb:setColor(G_ColorRed)
			else
				costGoldMoreLb:setColor(G_ColorWhite)
			end
		else
			self.upgradeMoreItem:setEnabled(true)
			costGoldMoreLb:setString(FormatNumber(needResource).."/"..FormatNumber(playerVoApi:getGold()))
		end

		

		if self.isSelected == false then
			numEditBoxMask:setVisible(false)
			costP6MoreIcon:setVisible(false)
	        costP6MoreLb:setVisible(false)
	        mayCostMoreLb:setPosition(mayCostMoreLb:getPositionX(),costGoldMoreLb:getPositionY() + 10 + iconSize/2)
	    else
	    	numEditBoxMask:setVisible(true)
	    	costP6MoreIcon:setVisible(true)
	        costP6MoreLb:setVisible(true)
	        local showAmulet = 0
	        if upgradeTimes <= 0 then
	        	showAmulet = nextLvNeedAmulet
	        else
	        	showAmulet = needAmulet
	        end
	        costP6MoreLb:setString(showAmulet)

	        mayCostMoreLb:setPosition(mayCostMoreLb:getPositionX(),costP6MoreIcon:getPositionY() + 10 + iconSize/2)
	        if (upgradeTimes <= 0 and endFlag == 2) or accessoryVoApi:getUpgradeProp() < tonumber(showAmulet) then
				costP6MoreLb:setColor(G_ColorRed)
			else
				costP6MoreLb:setColor(G_ColorWhite)
			end
		end
	end

	if sType == nil or sType == 2 then
	    local costGoldLb = tolua.cast(self.bgLayer:getChildByTag(21),"CCLabelTTF")
		local costP6Lb = tolua.cast(self.bgLayer:getChildByTag(23),"CCLabelTTF")
		local costP6Icon = tolua.cast(self.bgLayer:getChildByTag(22),"CCSprite")
		local mayCostLb = tolua.cast(self.bgLayer:getChildByTag(24),"CCLabelTTF")

		costGoldLb:setString(FormatNumber(nextLvNeedRes).."/"..FormatNumber(playerVoApi:getGold()))

		if upgradeTimes <= 0 and endFlag ~= 3 then
			self.upgradeItem:setEnabled(false)
			if endFlag == 1 then
				costGoldLb:setColor(G_ColorRed)
			else
				costGoldLb:setColor(G_ColorWhite)
			end
		else
			self.upgradeItem:setEnabled(true)
			costGoldLb:setColor(G_ColorWhite)
		end

		if self.isSelected == false and tonumber(self.lastNumValue) <= 0 then
			costP6Icon:setVisible(false)
			costP6Lb:setVisible(false)
			mayCostLb:setPosition(mayCostLb:getPositionX(),costGoldLb:getPositionY() + 10 + iconSize/2)
		elseif self.isSelected == true then
			costP6Icon:setVisible(true)
			costP6Lb:setVisible(true)
			mayCostLb:setPosition(mayCostLb:getPositionX(),costP6Icon:getPositionY() + 10 + iconSize/2)
			costP6Lb:setString(nextLvNeedAmulet)
			if (upgradeTimes <= 0 and endFlag == 2) or accessoryVoApi:getUpgradeProp() < tonumber(nextLvNeedAmulet) then
			    costP6Lb:setColor(G_ColorRed)
			else
				costP6Lb:setColor(G_ColorWhite)
			end
		elseif tonumber(self.lastNumValue) > 0 then
			costP6Icon:setVisible(true)
			costP6Lb:setVisible(true)
			mayCostLb:setPosition(mayCostLb:getPositionX(),costP6Icon:getPositionY() + 10 + iconSize/2)
			costP6Lb:setString(self.lastNumValue)
			costP6Lb:setColor(G_ColorWhite)
		end
	end
end

function accessoryEquipDialogTabUpgrade:upgrade()
	local canUpgrade=accessoryVoApi:checkCanUpgrade(self.tankID,self.partID,self.data)
	if(canUpgrade==1)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("data_error_need_reopen"),30)
		do return end
	elseif(canUpgrade==4)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_lvmax"),30)
		do return end
	elseif(canUpgrade==3)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_upgrade_lv_not_enough"),30)
		do return end
	elseif(canUpgrade==2)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourcelimit"),30)
		do return end
	end

	local useAmulte = tonumber(self.lastNumValue)
	if self.isSelected == true then
		local tmp = accessoryVoApi:getUpgradeNeedAmuletNum(self.tankID,self.partID,0,self.data)
		if(tmp>accessoryVoApi:getUpgradeProp())then
			do return end
		else
			useAmulte=tmp
		end
	end

	local function callback(result)
		if(result==true)then
			-- 播放粒子特效
            self:playIconParticle()
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_upgrade_success"),30)
		else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_upgrade_fail"),30)
		end
		local vo = activityVoApi:getActivityVo("yuandanxianli")
		if vo and activityVoApi:isStart(vo)== true then
			if acYuandanxianliVoApi:isCanStreng() then
				acYuandanxianliVoApi:setCurStreng()	   --yuandanxianli
			end
		end
	end
	
	accessoryVoApi:upgrade(self.tankID,self.partID,self.data,useAmulte,callback)
end


function accessoryEquipDialogTabUpgrade:upgradeMore()
	local upgradeTimes,needResource,needAmulet,nextLvNeedRes,nextLvNeedAmulet,needAmuletTb,endFlag = accessoryVoApi:getUpgradeMaxInfo(self.data,10,self.isSelected)
	if upgradeTimes and upgradeTimes > 0 then
		local function callback(oldLv,upgradeReport)
			if upgradeReport ~= nil and type(upgradeReport) == "table" then
				local content = {}
				local upLv=oldLv or 0
				for k,v in pairs(upgradeReport) do
					if v and SizeOfTable(v)>0 then
						local isVictory=v[1] or 0
						if isVictory==1 then
							upLv=upLv+1
						end
						local costTb=v[2] or {}

						local propNum=v[3] or 0
						if propNum > 0 then
							costTb["p6"] = propNum
						end

						local reData={r=isVictory,lv=upLv,cost=costTb,back=v[4]}
						table.insert(content,reData)
					end
				end

			    local function confirmHandler(index)
			        if index~=nil then
			            do return end
			        end
			    end
			    smallDialog:showAccessoryUpgradeDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("accessory_upgrade_recode"),content,self.layerNum+1,confirmHandler)
		    end
		end
		accessoryVoApi:upgrade(self.tankID,self.partID,self.data,needAmuletTb,callback,upgradeTimes)
    else
    	if endFlag == 1 then
			-- G_showBuyResDialog(self.layerNum, 5, nextLvNeedRes)
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourcelimit"),30)
			do return end
		end
    end
end

function accessoryEquipDialogTabUpgrade:refresh()
	self.data=accessoryVoApi:getAccessoryByPart(self.tankID,self.partID)
	if self.data==nil then
		do return end
	end
	local attTb=self.data:getAttWithSuccinct()
	local differenceTb=self.data:getConfigData("lvGrow")
	local attTypeTb=self.data:getConfigData("attType")
	local attEffectTb=accessoryCfg.attEffect

	self.rankLb:setString(self.data.rank)
	self.lvLb1:setString(getlocal("fightLevel",{self.data.lv}))
	if(self.techLb)then
		self.techLb:setString(self.data.techLv or 0)
	end
	
	if(self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel"))then
		self.upLb1:setString(" "..getlocal("donatePointMax"))
		self.upLb1:setColor(G_ColorYellowPro)
	end
	self.lvLb:setString(getlocal("accessory_lv",{self.data.lv}))

	for k,v in pairs(attTypeTb) do
		local effectStr
		local diffrenceStr
		if(attEffectTb[v]==1)then
			effectStr=string.format("%.2f",attTb[v]).."%%"
			diffrenceStr=differenceTb[k].."%"
		else
			effectStr=attTb[v]
			diffrenceStr=differenceTb[k]
		end
		self.attLbTb[k]:setString(getlocal("accessory_attAdd_"..v,{effectStr}))
        self.attUpLbTb[k]:setString("    ↑ +"..diffrenceStr)
		self.attUpLbTb[k]:setPositionX(self.attLbTb[k]:getPositionX()+self.attLbTb[k]:getContentSize().width)
		if(self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel"))then
			self.attUpLbTb[k]:setVisible(false)
		end
	end

	-- self.probabilityLb:setString(getlocal("tip_succeedRate",{accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data)}))
	
	
	-- local vo = activityVoApi:getActivityVo("yuandanxianli")
	-- if vo and activityVoApi:isStart(vo)== true then
	-- 	if acYuandanxianliVoApi:isCanStreng() then
	-- 		local basisAc = accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data) * acYuandanxianliVoApi:getAccessStreng()
	-- 		self.acYuandanTb:setString("+"..basisAc.."%")
	-- 	else
	-- 		self.acYuandanTb:setVisible(false)
	-- 	end
 --   end

	
	local oldGs=self.data:getGS()
	self.gsLb:setString(getlocal("accessory_gsAdd",{oldGs}))
	if(self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel"))then
		self.gsUpLb:setString("")
		self.gsUpLb:setColor(G_ColorYellowPro)
	else
		local newGs=self.data:getGS(self.data.lv + 1,self.data.rank)
		self.gsUpLb:setString("    ↑ +"..(newGs - oldGs))
	end
	self.amuletLb:setString(tostring(accessoryVoApi:getUpgradeProp()))

	self.lastNumValue="0"
	self.numShowLb:setString("0")

    local tmp = accessoryVoApi:getUpgradeNeedAmuletNum(self.tankID,self.partID,0,self.data)
	if(tmp>accessoryVoApi:getUpgradeProp())then
		self.maxAmuletNum=accessoryVoApi:getUpgradeProp()
	else
		self.maxAmuletNum=tmp
	end

	self:updateCostShow()
end

function accessoryEquipDialogTabUpgrade:setRateAddLb()
	--配件合成概率提高
	local addRate=accessoryVoApi:getVipUpgradeAddRate()
	if self.probabilityLb and addRate>0 then
		local addRateStr="+"..math.ceil(accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data)*addRate).."%"
		if self.addRateLb==nil then
			self.addRateLb=GetTTFLabel(addRateStr,28)
			self.addRateLb:setAnchorPoint(ccp(0,0.5))
			self.bgLayer:addChild(self.addRateLb)
			self.addRateLb:setColor(G_ColorGreenLine)
		end
		self.addRateLb:setVisible(true)
		self.addRateLb:setString(addRateStr)
		local posX = self.probabilityLb:getPositionX()+self.probabilityLb:getContentSize().width/2+10
		local posY = self.probabilityLb:getPositionY()
		self.addRateLb:setPosition(posX,posY)
	elseif self.addRateLb then
		self.addRateLb:setVisible(false)
	end
end

function accessoryEquipDialogTabUpgrade:showPropSourceDialog()
	accessoryVoApi:showSourceDialog(3,6,self.layerNum+1)
end

-- 强化成功添加粒子效果
function accessoryEquipDialogTabUpgrade:playIconParticle()

    if self.bgLayer then
        local iconSp = tolua.cast(self.bgLayer:getChildByTag(11011),"CCSprite")
        if iconSp then
            -- 图标加粒子特效
            local levelUpParticle = CCParticleSystemQuad:create("public/btnParticle/accessoryLevelUp.plist")
            levelUpParticle.positionType=kCCPositionTypeFree
            levelUpParticle:setScale(0.8)
            levelUpParticle:setPosition(ccp(iconSp:getContentSize().width/2,iconSp:getContentSize().height/2-15))
            levelUpParticle:setAutoRemoveOnFinish(true) -- 自动移除
            iconSp:addChild(levelUpParticle,1)
        end
    end
end

function accessoryEquipDialogTabUpgrade:dispose()
	eventDispatcher:removeEventListener("accessory.data.refresh",self.refreshListener)
	self.probabilityLb=nil
	self.numShowLb=nil
	self.lastNumValue=nil
	self.bgLayer=nil
	self.layerNum=nil
	self.parent=nil
	self.maxAmuletNum=nil

	self.isSelected = nil
end