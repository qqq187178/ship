--配件强化的tab
accessoryEquipDialogTabUpgrade={}

function accessoryEquipDialogTabUpgrade:new(tankID,partID)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.tankID=tankID
	nc.partID=partID
	nc.data=accessoryVoApi:getAccessoryByPart(tankID,partID)
	return nc
end

function accessoryEquipDialogTabUpgrade:init(layerNum)
	local strSize2 = 22
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =25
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
		posY=posY-35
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

	posY=posY-35
	self.probabilityLb=GetTTFLabel(getlocal("tip_succeedRate",{accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data)}),strSize2)
	self.probabilityLb:setAnchorPoint(ccp(0,0))
	self.probabilityLb:setPosition(posX,posY)
	self.bgLayer:addChild(self.probabilityLb)

	--配件合成概率提高
	self:setRateAddLb(posX+self.probabilityLb:getContentSize().width+30,posY)
	--yuandanxianli
	local vo =activityVoApi:getActivityVo("yuandanxianli")
	if vo and activityVoApi:isStart(vo) then
		  local today = acYuandanxianliVoApi:isStrengToday()
		  if today==false then
			self.isToday = today
			acYuandanxianliVoApi:updateStrengTime()
			acYuandanxianliVoApi:refreshCurStreng()
		  end
		local basisAc = accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data) * acYuandanxianliVoApi:getAccessStreng()
		if G_getCurChoseLanguage() =="ru" then
			posX = posX-180
			posY = posY -30
		end
		self.acYuandanTb=GetTTFLabel("+"..basisAc.."%",28)
		self.acYuandanTb:setAnchorPoint(ccp(0,0))
		self.bgLayer:addChild(self.acYuandanTb)
		if acYuandanxianliVoApi:isCanStreng() then
			local rateWidth = nil
			if self.addRateLb ==nil then
				rateWidth =0 
			else 
				rateWidth = self.addRateLb:getContentSize().width
			end
			self.acYuandanTb:setPosition(posX+self.probabilityLb:getContentSize().width+rateWidth+40,posY)
			self.acYuandanTb:setColor(G_ColorRed)
		end
	end

	local scale=bg:getScale()
	posY=G_VisibleSizeHeight - 288 - bg:getContentSize().height/2*scale - 20
	local costBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(30,0,60,36),nilFun)
	costBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,40))
	costBg:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(costBg)
	local costTitle=GetTTFLabel(getlocal("cost_resource"),28)
	costTitle:setColor(G_ColorYellowPro)
	costTitle:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(costTitle)

	posY=posY - 80
	local goldIcon=CCSprite:createWithSpriteFrameName("resourse_normal_gold.png")
	goldIcon:setScale(80/goldIcon:getContentSize().width)
	goldIcon:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(goldIcon)
	local resourceStr
	local partID=tonumber(self.data:getConfigData("part"))
	local needResource=accessoryCfg["upgradeResource"..self.data:getConfigData("quality")][partID][self.data.lv+1]
	if(needResource~=nil)then
		needResource=needResource.gold
		resourceStr=FormatNumber(playerVoApi:getGold()).." / "..FormatNumber(needResource)
	else
		needResource=0
		resourceStr=getlocal("alliance_lvmax")
	end
	self.resourceLb=GetTTFLabel(resourceStr,22)
	if(tonumber(needResource)>playerVoApi:getGold())then
		self.resourceLb:setColor(G_ColorRed)
	else
		self.resourceLb:setColor(G_ColorGreen)
	end
	self.resourceLb:setPosition(G_VisibleSizeWidth/2,posY - 65)
	self.bgLayer:addChild(self.resourceLb)

	posY=posY - 120
	local downBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20,20,60,60),function ( ... )end)
	downBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,posY - 5))
	downBg:setAnchorPoint(ccp(0,0))
	downBg:setPosition(30,30)
	self.bgLayer:addChild(downBg)
	local probabilityBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(30,0,60,36),nilFun)
	probabilityBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,36))
	probabilityBg:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(probabilityBg)
	local probabilityTitle=GetTTFLabel(getlocal("probabilityUp"),28)
	probabilityTitle:setColor(G_ColorYellowPro)
	probabilityTitle:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(probabilityTitle)

	local function onClickPropIcon()
		self:showPropSourceDialog()
	end
	icon=GetBgIcon(accessoryCfg.propCfg.p6.icon,onClickPropIcon,nil,80,80)
	icon:setTouchPriority(-(self.layerNum-1)*20-4)
	icon:setAnchorPoint(ccp(0,0.5))
	icon:setPosition(100,posY - 112)
	self.bgLayer:addChild(icon)

	posX=400
	posY=posY - 50 - 15
	local xDiff = 0
	local yDiff = 0
	if G_getCurChoseLanguage()=="ru" then
		xDiff = -100
		yDiff = 5
	end
	self.amuletLb=GetTTFLabel(getlocal("accessory_upgrade_amulet_num",{accessoryVoApi:getUpgradeProp()}),25)
	self.amuletLb:setAnchorPoint(ccp(0.5,0))
	self.amuletLb:setPosition(posX+xDiff,posY+yDiff)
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
	if(self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel"))then
		self.maxAmuletNum=0
	else
		local tmp=math.ceil((100-accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data))/accessoryCfg.amuletProbality)
		--vip合成几率加成
		local addRate=accessoryVoApi:getVipUpgradeAddRate()
		if addRate>0 then
			local basePercent=accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data)
			local percent=basePercent*1+math.ceil(basePercent*addRate)
			if percent>100 then
				percent=100
			end
			tmp=math.ceil((100-percent)/accessoryCfg.amuletProbality)
		end

		if(tmp>accessoryVoApi:getUpgradeProp())then
			self.maxAmuletNum=accessoryVoApi:getUpgradeProp()
		else
			self.maxAmuletNum=tmp
		end
	end
	local numEditBoxBg=LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png",CCRect(10,10,1,1),nilFun)
	numEditBoxBg:setContentSize(CCSize(120,60))
	local showLbBg=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),nilFun)
	showLbBg:setContentSize(CCSize(120,60))
	showLbBg:setPosition(ccp(posX,posY-40))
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
	numEditBox:setPosition(ccp(posX,posY-40))
	numEditBox:setText(0)
	numEditBox:setVisible(false)
	self.bgLayer:addChild(numEditBox)
	local function showEditBox()
		numEditBox:setText(self.lastNumValue)
		numEditBox:setVisible(true)
	end
	local numEditBoxBg2=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),showEditBox)
	numEditBoxBg2:setPosition(ccp(posX,posY-60))
	numEditBoxBg2:setContentSize(CCSize(120,60))
	numEditBoxBg2:setTouchPriority(-(self.layerNum-1)*20-4)
	numEditBoxBg2:setOpacity(0)
	self.bgLayer:addChild(numEditBoxBg2)

	local function onDecrease()
		PlayEffect(audioCfg.mouseClick)
		local num=tonumber(self.lastNumValue)
		if(num>0)then
			num=num-1
			self.lastNumValue=tostring(num)
			self.numShowLb:setString(self.lastNumValue)
			numEditBox:setText(self.lastNumValue)
			self.probabilityLb:setString(getlocal("tip_succeedRate",{accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,tonumber(self.lastNumValue),self.data)}))
			self:setRateAddLb()
		end
	end
	local decreaseItem=GetButtonItem("lessBtn.png","lessBtn.png","lessBtn.png",onDecrease,nil,nil,28)
	local decreaseBtn=CCMenu:createWithItem(decreaseItem)
	decreaseBtn:setPosition(posX-120,posY-45)
	decreaseBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(decreaseBtn)

	local function onIcrease()
		PlayEffect(audioCfg.mouseClick)
		local num=tonumber(self.lastNumValue)
		if(num<self.maxAmuletNum)then
			num=num+1
			self.lastNumValue=tostring(num)
			self.numShowLb:setString(self.lastNumValue)
			numEditBox:setText(self.lastNumValue)
			self.probabilityLb:setString(getlocal("tip_succeedRate",{accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,tonumber(self.lastNumValue),self.data)}))
			self:setRateAddLb()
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
	increaseBtn:setPosition(posX+120,posY-45)
	increaseBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(increaseBtn)

	local function onClick(tag,object)
		PlayEffect(audioCfg.mouseClick)
		self:upgrade()
	end
	self.upgradeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClick,nil,getlocal("upgrade"),28)
	self.upgradeItem:setAnchorPoint(ccp(0.5,0))
	local upgradeBtn=CCMenu:createWithItem(self.upgradeItem)
	upgradeBtn:setAnchorPoint(ccp(0.5,0))
	local btnY
	if(G_isIphone5() == true or G_isIphoneX() == true)then
		btnY=75
	else
		btnY=35
	end
	upgradeBtn:setPosition(self.bgLayer:getContentSize().width/2,btnY)
	upgradeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(upgradeBtn)
	if(accessoryVoApi:checkCanUpgrade(self.tankID,self.partID,self.data)==4)then
		self.upgradeItem:setEnabled(false)
	end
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
	accessoryVoApi:upgrade(self.tankID,self.partID,self.data,tonumber(self.lastNumValue),callback)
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

	self.probabilityLb:setString(getlocal("tip_succeedRate",{accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data)}))
	
	
	local vo = activityVoApi:getActivityVo("yuandanxianli")
	if vo and activityVoApi:isStart(vo)== true then
		if acYuandanxianliVoApi:isCanStreng() then
			local basisAc = accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data) * acYuandanxianliVoApi:getAccessStreng()
			self.acYuandanTb:setString("+"..basisAc.."%")
		else
			self.acYuandanTb:setVisible(false)
		end
   end

	self:setRateAddLb()
	local oldGs=self.data:getGS()
	self.gsLb:setString(getlocal("accessory_gsAdd",{oldGs}))
	if(self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel"))then
		self.gsUpLb:setString("")
		self.gsUpLb:setColor(G_ColorYellowPro)
	else
		local newGs=self.data:getGS(self.data.lv + 1,self.data.rank)
		self.gsUpLb:setString("    ↑ +"..(newGs - oldGs))
	end
	self.amuletLb:setString(getlocal("accessory_upgrade_amulet_num",{accessoryVoApi:getUpgradeProp()}))

	self.lastNumValue="0"
	self.numShowLb:setString("0")

	if(self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel"))then
		self.maxAmuletNum=0
	else
		local tmp=math.ceil((100-accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data))/accessoryCfg.amuletProbality)
		--vip合成几率加成
		local addRate=accessoryVoApi:getVipUpgradeAddRate()
		if addRate>0 then
			local basePercent=accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data)
			local percent=basePercent*1+math.ceil(basePercent*addRate)
			if percent>100 then
				percent=100
			end
			tmp=math.ceil((100-percent)/accessoryCfg.amuletProbality)
		end

		if(tmp>accessoryVoApi:getUpgradeProp())then
			self.maxAmuletNum=accessoryVoApi:getUpgradeProp()
		else
			self.maxAmuletNum=tmp
		end
	end

	local resourceStr
	local partID=tonumber(self.data:getConfigData("part"))
	local needResource=accessoryCfg["upgradeResource"..self.data:getConfigData("quality")][partID][self.data.lv+1]
	if(needResource~=nil)then
		needResource=needResource.gold
		resourceStr=FormatNumber(playerVoApi:getGold()).." / "..FormatNumber(needResource)
	else
		resourceStr=getlocal("alliance_lvmax")
		needResource=0
	end
	self.resourceLb:setString(resourceStr)
	if(tonumber(needResource)>playerVoApi:getGold())then
		self.resourceLb:setColor(G_ColorRed)
	else
		self.resourceLb:setColor(G_ColorGreen)
	end

	if(accessoryVoApi:checkCanUpgrade(self.tankID,self.partID,self.data)==4)then
		self.upgradeItem:setEnabled(false)
	else
		self.upgradeItem:setEnabled(true)
	end
end

function accessoryEquipDialogTabUpgrade:setRateAddLb(posX,posY)
	--配件合成概率提高
	local addRate=accessoryVoApi:getVipUpgradeAddRate()
	if self.probabilityLb and addRate>0 then
		local addRateStr="+"..math.ceil(accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data)*addRate).."%"
		if self.addRateLb==nil then
			self.addRateLb=GetTTFLabel(addRateStr,28)
			self.addRateLb:setAnchorPoint(ccp(0,0))
			self.bgLayer:addChild(self.addRateLb)
			self.addRateLb:setColor(G_ColorRed)
		end
		self.addRateLb:setVisible(true)
		self.addRateLb:setString(addRateStr)
		if posX and posY then

			self.addRateLb:setPosition(posX,posY)
		end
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
end