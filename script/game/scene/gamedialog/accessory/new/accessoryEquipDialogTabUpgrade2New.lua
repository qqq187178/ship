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
	nc.isTenTimes = false--是否勾选十次连续强化
	nc.oldLevel = 0
	nc.showBuff=false
	return nc
end

function accessoryEquipDialogTabUpgrade:init(layerNum)
	local strSize2 = 23
    if G_isLongLanguage()==true then
        strSize2 =18
    end
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
	local bg=CCSprite:create("boatImage/pressedPkg/accessoryNew/accessoryFuncBg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	bg:setAnchorPoint(ccp(0.5,1))
	bg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
	self.bgLayer:addChild(bg)

	local iconBg=CCSprite:createWithSpriteFrameName("accessoryRoundBg.png")
	iconBg:setPosition(bg:getPosition(),bg:getPositionY()-bg:getContentSize().height/2+85)
	self.bgLayer:addChild(iconBg)

	local function nilFun()
	end
	if self.data==nil then
		do return end
	end
	local icon=accessoryVoApi:getAccessoryIconNew(self.data.type,70,100)
	icon:setPosition(iconBg:getPositionX(),iconBg:getPositionY())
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

	local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_name_blue_bg.png",CCRect(79,21,2,2),function()end)

	local nameSize = 23
	local nameWidth = 40
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="ja" then
		nameSize = 20
		nameWidth = 80
	end
	local nameLb=GetTTFLabelWrap(getlocal(self.data:getConfigData("name")),nameSize,CCSizeMake(icon:getContentSize().width+nameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	nameLb:setAnchorPoint(ccp(0.5,0.5))
	nameLb:setPosition(getCenterPoint(nameBg))
	nameBg:addChild(nameLb)

	if G_isLongLanguage()==true then
		nameLb:setPositionX(nameBg:getPositionX()+nameBg:getContentSize().width/2+20)
	end

	local color = accessoryCfg.aCfg[self.data.type].quality
	color = G_AccessoryColorTb[color]
	if color then
		nameLb:setColor(color)
	end

	local nameBgPosY = 35
	if G_isIphone5()==false and G_isIphoneX() == false then
		nameBgPosY = 0
	end

	nameBg:setContentSize(CCSizeMake(nameLb:getContentSize().width+30,nameBg:getContentSize().height))
	nameBg:setPosition(ccp(icon:getPositionX(),icon:getPositionY()-icon:getContentSize().height-nameBgPosY))
	self.bgLayer:addChild(nameBg)

	local posX,posY=icon:getPosition()

	self.oldLevel = self.data.lv
	-- 显示加成属性
	self:refreshAttAdd()	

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

	local costDiffY = 360
	local btnDiffY = 130
	local propDiffY = 50
	if G_isIphone5()==false and G_isIphoneX() == false then
		btnDiffY = 80
		propDiffY = 35
		costDiffY = 290
	end

	local costBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
	costBg:setAnchorPoint(ccp(0.5,1))
	costBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-costDiffY-self.attAddBg:getContentSize().height-10)
	self.bgLayer:addChild(costBg)

	local probabilityPosX = G_VisibleSizeWidth/2
	self.probabilityLb=GetTTFLabel(getlocal("accessory_upgrade_success_per").." "..accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data).."%",strSize2)
	self.probabilityLb:setAnchorPoint(ccp(0.5,0.5))
	self.probabilityLb:setPosition(probabilityPosX,costBg:getPositionY()-costBg:getContentSize().height/2+3)
	self.bgLayer:addChild(self.probabilityLb)

    posY = costBg:getPositionY()-costBg:getContentSize().height-propDiffY
	self:initUpgradeProp(posY)

	posY = posY - btnDiffY

    self:initBtns(posY)

    -- 强化失败的提示
	local failTips = GetTTFLabelWrap(getlocal("accessory_upgrade_failTip",{accessoryCfg.upgradeFailReturnResource * 100 .. "%%"}),strSize2,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	failTips:setAnchorPoint(ccp(0.5,0))
	failTips:setPosition(G_VisibleSizeWidth/2,100)
	self.bgLayer:addChild(failTips)
	failTips:setColor(G_ColorYellow2)
	-- self.failTips=failTips

	self:refreshBuff()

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

function accessoryEquipDialogTabUpgrade:refreshAttAdd()

	self.data=accessoryVoApi:getAccessoryByPart(self.tankID,self.partID)
	if self.data==nil then
		do return end
	end

	self.rankLb:setString(self.data.rank)
	self.lvLb1:setString(getlocal("fightLevel",{self.data.lv}))
	if(self.techLb)then
		self.techLb:setString(self.data.techLv or 0)
	end

	local lvMax = self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel") and true or false

	if (lvMax==true and self.oldLevel~=self.data.lv and self.attAddBg~=nil) or (lvMax==false and self.oldLevel==playerVoApi:getMaxLvByKey("roleMaxLevel")) then
		self.attAddBg:removeFromParentAndCleanup(true)
		self.attAddBg = nil
	end

	self.oldLevel = self.data.lv

	if self.attAddBg==nil then

		self.attAddBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20,20,10,10),function()end)
		if G_isIphone5()==true or G_isIphoneX() == true then
			self.attAddBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,216))
		else
			self.attAddBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,196))
		end
		self.attAddBg:setAnchorPoint(ccp(0.5,1))

		local bgPosDiffY = 360
		if G_isIphone5()==false and G_isIphoneX() == false then
			bgPosDiffY = 307
		end
		self.attAddBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-bgPosDiffY))
		self.attAddBg:setOpacity(0)
		self.bgLayer:addChild(self.attAddBg)

		local fontSize = 20
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			fontSize = 18
		end

		local leftBg
		local rightBg

		if lvMax==true then

			leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_content_bg.png",CCRect(132,45,1,1),function()end)
			if G_isIphone5()==true or G_isIphoneX()==true then
				leftBg:setContentSize(CCSizeMake(leftBg:getContentSize().width,leftBg:getContentSize().height+30))
			end
			leftBg:setAnchorPoint(ccp(0.5,0.5))
			leftBg:setPosition(ccp(self.attAddBg:getContentSize().width/2,self.attAddBg:getContentSize().height/2))
			self.attAddBg:addChild(leftBg)

		else

			leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_content_bg.png",CCRect(132,45,1,1),function()end)
			if G_isIphone5()==true or G_isIphoneX()==true then
				leftBg:setContentSize(CCSizeMake(leftBg:getContentSize().width,leftBg:getContentSize().height+30))
			end
			leftBg:setAnchorPoint(ccp(0.5,0.5))
			leftBg:setPosition(ccp(self.attAddBg:getContentSize().width/4-10,self.attAddBg:getContentSize().height/2))
			self.attAddBg:addChild(leftBg)

			local directSp = CCSprite:createWithSpriteFrameName("acc_right_director.png")
			directSp:setPosition(ccp(self.attAddBg:getContentSize().width/2,self.attAddBg:getContentSize().height/2))
			self.attAddBg:addChild(directSp)

			rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_content_bg.png",CCRect(132,45,1,1),function()end)
			if G_isIphone5()==true or G_isIphoneX()==true then
				rightBg:setContentSize(CCSizeMake(rightBg:getContentSize().width,rightBg:getContentSize().height+30))
			end
			rightBg:setAnchorPoint(ccp(0.5,0.5))
			rightBg:setPosition(ccp(self.attAddBg:getContentSize().width*3/4+10,self.attAddBg:getContentSize().height/2))
			self.attAddBg:addChild(rightBg)

		end

		local upLvStr = getlocal("accessory_lv",{self.data.lv})
		if self.data.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel") then
			upLvStr = upLvStr.." "..getlocal("donatePointMax")
		end
		self.upLvLb1=GetTTFLabel(upLvStr,fontSize)
		self.upLvLb1:setAnchorPoint(ccp(0.5,0.5))
		self.upLvLb1:setPosition(leftBg:getContentSize().width/2,leftBg:getContentSize().height-22)
		leftBg:addChild(self.upLvLb1)

		if lvMax==false then
			self.upLvLb2=GetTTFLabel(getlocal("accessory_lv",{self.data.lv+1}),fontSize)
			self.upLvLb2:setAnchorPoint(ccp(0.5,0.5))
			self.upLvLb2:setPosition(rightBg:getContentSize().width/2,rightBg:getContentSize().height-22)
			rightBg:addChild(self.upLvLb2)
		end

		-- 属性加成
		local attTb=self.data:getAttWithSuccinct()
		local differenceTb=self.data:getConfigData("lvGrow")
		local attTypeTb=self.data:getConfigData("attType")
		local attEffectTb=accessoryCfg.attEffect

		self.attLbTb={}
		self.attUpLbTb={}

		local posX = 30
		local posY = self.upLvLb1:getPositionY()-22
		local diffY = 45
		if G_isIphone5()==false and G_isIphoneX()==false then
			diffY = 35
			posY = posY - 10
		else
			posY = posY- 15
		end

		for k,v in pairs(attTypeTb) do
			
			local effectStr
			local diffrenceStr
			if(attEffectTb[v]==1)then
				effectStr=string.format("%.2f",attTb[v]).."%%"
				diffrenceStr=string.format("%.2f",(attTb[v]+differenceTb[k])).."%%"
			else
				effectStr=attTb[v]
				diffrenceStr=attTb[v]+differenceTb[k]
			end
			local attLb=GetTTFLabel(getlocal("accessory_attAdd_"..v,{effectStr}),fontSize)
			attLb:setAnchorPoint(ccp(0,1))
			attLb:setPosition(posX,posY)
			leftBg:addChild(attLb)
			self.attLbTb[k]=attLb

			if lvMax==false then
		        local upLbTmp=GetTTFLabel(getlocal("accessory_attAdd_"..v,{diffrenceStr}),fontSize)
				upLbTmp:setAnchorPoint(ccp(0,1))
				upLbTmp:setPosition(posX,posY)
				upLbTmp:setColor(ccc3(75,226,125))
				rightBg:addChild(upLbTmp)
				self.attUpLbTb[k]=upLbTmp
			end

			posY=posY-diffY
		end

		local oldGs=self.data:getGS()
		local oldGsStr = getlocal("accessory_gsAdd",{oldGs})
		self.gsLb=GetTTFLabel(oldGsStr,fontSize)
		self.gsLb:setAnchorPoint(ccp(0,1))
		self.gsLb:setPosition(posX,posY)
		leftBg:addChild(self.gsLb)

		if lvMax==false then
			local newGs=self.data:getGS(self.data.lv+1,self.data.rank)
			local newGsStr = getlocal("accessory_gsAdd",{newGs})
			self.gsUpLb=GetTTFLabel(newGsStr,fontSize)
			self.gsUpLb:setAnchorPoint(ccp(0,1))
			self.gsUpLb:setPosition(posX,posY)
			self.gsUpLb:setColor(ccc3(75,226,125))
			rightBg:addChild(self.gsUpLb)
		end
	else

		local attTb=self.data:getAttWithSuccinct()
		local differenceTb=self.data:getConfigData("lvGrow")
		local attTypeTb=self.data:getConfigData("attType")
		local attEffectTb=accessoryCfg.attEffect
		
		self.upLvLb1:setString(getlocal("accessory_lv",{self.data.lv}))
		if lvMax==false and self.upLvLb2 then
			self.upLvLb2:setString(getlocal("accessory_lv",{self.data.lv+1}))
		end

		for k,v in pairs(attTypeTb) do
			local effectStr
			local diffrenceStr
			if(attEffectTb[v]==1)then
				effectStr=string.format("%.2f",attTb[v]).."%%"
				diffrenceStr=string.format("%.2f",(attTb[v]+differenceTb[k])).."%%"
			else
				effectStr=attTb[v]
				diffrenceStr=attTb[v]+differenceTb[k]
			end
			self.attLbTb[k]:setString(getlocal("accessory_attAdd_"..v,{effectStr}))
	        if lvMax==false then
		        self.attUpLbTb[k]:setString(getlocal("accessory_attAdd_"..v,{diffrenceStr}))
			end
		end
		
		local oldGs=self.data:getGS()
		local oldGsStr = getlocal("accessory_gsAdd",{oldGs})
		self.gsLb:setString(oldGsStr)
		if lvMax==false and self.gsUpLb then
			local newGs=self.data:getGS(self.data.lv+1,self.data.rank)
			local newGsStr = getlocal("accessory_gsAdd",{newGs})
			self.gsUpLb:setString(newGsStr)
		end

		if self.amuletLb then
			self.amuletLb:setString("x"..accessoryVoApi:getUpgradeProp())
		end

		self.lastNumValue="0"
		self.numShowLb:setString("0")

	    local tmp = accessoryVoApi:getUpgradeNeedAmuletNum(self.tankID,self.partID,0,self.data)
		if(tmp>accessoryVoApi:getUpgradeProp())then
			self.maxAmuletNum=accessoryVoApi:getUpgradeProp()
		else
			self.maxAmuletNum=tmp
		end
	end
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
	p6Icon:setPosition(60,posY)
	self.bgLayer:addChild(p6Icon)

	local accsize=20
	if G_isLongLanguage()==true then
		accsize=18
	end
	--当前玩家拥有的工具箱数量
	local p6Num = accessoryVoApi:getUpgradeProp()
	self.amuletLb = GetTTFLabel("x"..p6Num,accsize)
	self.amuletLb:setAnchorPoint(ccp(0.5,1))
	self.amuletLb:setPosition(ccp(p6Icon:getPositionX()+40,p6Icon:getPositionY()-50))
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
			self.probabilityLb:setString(getlocal("accessory_upgrade_success_per").." "..accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,tonumber(self.lastNumValue),self.data).."%")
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

	local posX=G_VisibleSizeWidth/2

	local addProbabilityLb = GetTTFLabelWrap(getlocal("accessory_upgrade_auto_prompt"),accsize,CCSizeMake(360,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	addProbabilityLb:setAnchorPoint(ccp(0.5,1))
	addProbabilityLb:setPosition(posX+10,posY+40)
	self.bgLayer:addChild(addProbabilityLb)
    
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
	selectIcon:setPosition(addProbabilityLb:getPositionX()+addProbabilityLb:getContentSize().width/2+35+selectIcon:getContentSize().width/2,addProbabilityLb:getPositionY()-addProbabilityLb:getContentSize().height/2)
	self.bgLayer:addChild(selectIcon)

	posY = posY - 60

	local allScale = 0.8

	local numEditBoxBg=LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png",CCRect(10,10,1,1),nilFun)
	numEditBoxBg:setContentSize(CCSize(120*allScale,60*allScale))
	local showLbBg=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),nilFun)
	showLbBg:setContentSize(CCSize(120*allScale,60*allScale))
	showLbBg:setPosition(ccp(posX,posY))
	self.bgLayer:addChild(showLbBg)
	self.numShowLb=GetTTFLabel(self.lastNumValue,25)
	self.numShowLb:setAnchorPoint(ccp(0.5,0.5))
	self.numShowLb:setPosition(ccp(showLbBg:getContentSize().width/2,showLbBg:getContentSize().height/2))
	showLbBg:addChild(self.numShowLb)
	local numEditBox
	numEditBox=CCEditBox:createForLua(CCSize(120*allScale,60*allScale),numEditBoxBg,nil,nil,callbackInput)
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
		if self.isSelected == true or self.isTenTimes==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_upgrade_tip1"),30)
			do return end
		end
		numEditBox:setText(self.lastNumValue)
		numEditBox:setVisible(true)
	end
	local numEditBoxBg2=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),showEditBox)
	numEditBoxBg2:setPosition(ccp(posX,posY))
	numEditBoxBg2:setContentSize(CCSize(120*allScale,60*allScale))
	numEditBoxBg2:setTouchPriority(-(self.layerNum-1)*20-4)
	numEditBoxBg2:setOpacity(0)
	self.bgLayer:addChild(numEditBoxBg2)
    
    local function onClickMask()
	end
	local numEditBoxMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(0,0,10,10),onClickMask)
    numEditBoxMask:setContentSize(CCSize(124*allScale,60*allScale))
	numEditBoxMask:setPosition(ccp(posX,posY))
	self.bgLayer:addChild(numEditBoxMask)
	numEditBoxMask:setTag(6)
	numEditBoxMask:setVisible(false)

	local function onDecrease()
		PlayEffect(audioCfg.mouseClick)
		if self.isSelected == true or self.isTenTimes==true then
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
	decreaseItem:setScale(allScale)
	local decreaseBtn=CCMenu:createWithItem(decreaseItem)
	decreaseBtn:setPosition(posX-110,posY)
	decreaseBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(decreaseBtn)

	local function onIcrease()
		PlayEffect(audioCfg.mouseClick)
		if self.isSelected == true or self.isTenTimes==true then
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
	increaseItem:setScale(allScale)
	local increaseBtn=CCMenu:createWithItem(increaseItem)
	increaseBtn:setPosition(posX+110,posY)
	increaseBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(increaseBtn)	

	local lineSp = CCSprite:createWithSpriteFrameName("swl_line_cross.png")
	lineSp:setPosition(ccp(G_VisibleSizeWidth/2,posY-45))
	self.bgLayer:addChild(lineSp)
end

function accessoryEquipDialogTabUpgrade:initBtns(btnY)
	local btnX1,btnX2 = 320,320
	local btnPosY = btnY - 180
	local iconSize = 40--强化需要的稀土和工具箱的图标大小
	local costFontSize = G_getLS(20,18)

	if G_isIphone5()==false and G_isIphoneX() == false then
		btnX1,btnX2 = 240,240
		btnPosY = btnPosY + 50
	end

	local lbSize=G_getLS(20,16)

    local selectTenLb = GetTTFLabelWrap(getlocal("accessory_upgrade_more"),lbSize,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	if G_isIphone5()==true or G_isIphoneX()==true then
		selectTenLb:setAnchorPoint(ccp(0,1))
		selectTenLb:setPosition(btnX1,btnY)
	else
		selectTenLb:setAnchorPoint(ccp(0,0.5))
		selectTenLb:setPosition(440,btnPosY)
	end
	self.bgLayer:addChild(selectTenLb)

    local selectTenIcon
    local function touch1(object,name,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)
        if self.isTenTimes == true then
			selectTenIcon:initWithSpriteFrameName("LegionCheckBtnUn.png")
			self.isTenTimes = false
			self.numShowLb:setString(0)
		else
			selectTenIcon:initWithSpriteFrameName("LegionCheckBtn.png")
			self.isTenTimes = true
			self.numShowLb:setString(self.lastNumValue)
		end
		self:updateCostShow()
	end
    selectTenIcon=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",touch1)
	selectTenIcon:setTouchPriority(-(self.layerNum-1)*20-4)
	if G_isIphone5()==true or G_isIphoneX()==true then
		selectTenIcon:setAnchorPoint(ccp(0.5,0.5))
		selectTenIcon:setPosition(selectTenLb:getPositionX()-selectTenIcon:getContentSize().width/2-10,selectTenLb:getPositionY()-selectTenLb:getContentSize().height/2)
		btnY = selectTenIcon:getPositionY() - selectTenIcon:getContentSize().height - 10
	else
		selectTenIcon:setAnchorPoint(ccp(0.5,0.5))
		selectTenIcon:setPosition(selectTenLb:getPositionX()-selectTenIcon:getContentSize().width/2-5,selectTenLb:getPositionY())
		btnY = btnY - 60
	end
	self.bgLayer:addChild(selectTenIcon)

	

	local function onMoreClick(tag,object)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:upgradeMore()
	end
	self.upgradeMoreItem=GetButtonItem6("newUI_btn5.png",onMoreClick,"",lbSize,6)
	self.upgradeMoreItem:setEnabled(false)
	self.upgradeMoreItem:setPosition(999333,btnPosY)
	local timeLbPosX,timeLbPosY = 0,0
	if G_isIphone5()==false and G_isIphoneX() == false then
		self.upgradeMoreItem:setAnchorPoint(ccp(0.5,0.5))
		self.upgradeMoreItem:setScale(0.85)
		timeLbPosX = btnX1-self.upgradeMoreItem:getContentSize().width*0.85/2-10
		timeLbPosY = self.upgradeMoreItem:getPositionY()
	else
		self.upgradeMoreItem:setAnchorPoint(ccp(0.5,0))
		timeLbPosX = btnX1-self.upgradeMoreItem:getContentSize().width/2-10
		timeLbPosY = self.upgradeMoreItem:getPositionY() + self.upgradeMoreItem:getContentSize().height/2
	end
	local upgradeMoreBtn=CCMenu:createWithItem(self.upgradeMoreItem)
	upgradeMoreBtn:setAnchorPoint(ccp(0,0))
	upgradeMoreBtn:setPosition(0,0)
	upgradeMoreBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(upgradeMoreBtn)

	local upgradeTimesLb = GetTTFLabel(getlocal("accessory_upgrade_more"),costFontSize)
	upgradeTimesLb:setAnchorPoint(ccp(0.5,0.5))
	upgradeTimesLb:setPosition(ccp(self.upgradeMoreItem:getContentSize().width/2,self.upgradeMoreItem:getContentSize().height/2))
	self.upgradeMoreItem:addChild(upgradeTimesLb)
	upgradeTimesLb:setTag(10010)

	--强化n次预计消耗
	local costP6MoreIcon=CCSprite:createWithSpriteFrameName(accessoryCfg.propCfg.p6.icon)
	costP6MoreIcon:setScale(iconSize/costP6MoreIcon:getContentSize().width)
	costP6MoreIcon:setPosition(btnX1+85,btnPosY+70)
	self.bgLayer:addChild(costP6MoreIcon)
	costP6MoreIcon:setTag(12)
	costP6MoreIcon:setVisible(false)

	local costP6MoreLb = GetTTFLabel("",costFontSize)
	costP6MoreLb:setAnchorPoint(ccp(0,0.5))
	costP6MoreLb:setPosition(costP6MoreIcon:getPositionX() + iconSize/2 + 5,costP6MoreIcon:getPositionY())
	self.bgLayer:addChild(costP6MoreLb)
	costP6MoreLb:setTag(13)
	costP6MoreLb:setVisible(false)

	local costGoldMoreIcon=CCSprite:createWithSpriteFrameName("resourse_normal_gold.png")
	costGoldMoreIcon:setScale(iconSize/costGoldMoreIcon:getContentSize().width)
	costGoldMoreIcon:setPosition(btnX1-95,costP6MoreIcon:getPositionY())
	costGoldMoreIcon:setTag(14)
	self.bgLayer:addChild(costGoldMoreIcon)
	costGoldMoreIcon:setVisible(false)

	local costGoldMoreLb=GetTTFLabel("",costFontSize)
	costGoldMoreLb:setAnchorPoint(ccp(0,0.5))
	costGoldMoreLb:setPosition(costGoldMoreIcon:getPositionX() +iconSize/2+ 5,costGoldMoreIcon:getPositionY())
	self.bgLayer:addChild(costGoldMoreLb)
	costGoldMoreLb:setTag(11)
	costGoldMoreLb:setVisible(false)

	local function callFun()
		self:updateCostShow()
	end
	local function goFun()
        G_showBuyResDialog(self.layerNum, 5, self.nextLvNeedRes or 0, callFun)
	end
	local plusSp=G_addSp(self.bgLayer, ccp(G_getPx(costGoldMoreLb)+80, G_getPy(costGoldMoreLb)), "newUI_plusBtn.png" , {anchorCcp=ccp(0,0.5), tag=3311, layerNum=self.layerNum, touchNum=5, callFun=goFun})
	local buffData = G_findBuffData("b7")
	if buffData then
		plusSp:setPosition(G_getPx(costGoldMoreLb)+120, G_getPy(costGoldMoreLb))
	end
	plusSp:setVisible(false)

    -- 强化1次相关
	local function onClick(tag,object)
		PlayEffect(audioCfg.mouseClick)
		self:upgrade()
	end
	self.upgradeItem=GetButtonItem6("newUI_btn5.png",onClick,getlocal("accessory_upgrade_times",{1}),lbSize)
	self.upgradeItem:setPosition(999333,btnPosY)
	self.upgradeItem:setEnabled(false)
	if G_isIphone5()==false and G_isIphoneX() == false then
		self.upgradeItem:setAnchorPoint(ccp(0.5,0.5))
		self.upgradeItem:setScale(0.85)
	else
		self.upgradeItem:setAnchorPoint(ccp(0.5,0))
	end
	local upgradeBtn=CCMenu:createWithItem(self.upgradeItem)
	upgradeBtn:setAnchorPoint(ccp(0,0))
	upgradeBtn:setPosition(0,0)
	upgradeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(upgradeBtn)
    
	--强化1次预计消耗
	local costP6Icon=CCSprite:createWithSpriteFrameName(accessoryCfg.propCfg.p6.icon)
	costP6Icon:setScale(iconSize/costP6Icon:getContentSize().width)
	costP6Icon:setPosition(btnX2+85,btnPosY+70)
	self.bgLayer:addChild(costP6Icon)
	costP6Icon:setTag(22)
	costP6Icon:setVisible(false)

	local costP6Lb = GetTTFLabel("",costFontSize)
	costP6Lb:setAnchorPoint(ccp(0,0.5))
	costP6Lb:setPosition(costP6Icon:getPositionX() + 5 + iconSize/2,costP6Icon:getPositionY())
	self.bgLayer:addChild(costP6Lb)
	costP6Lb:setTag(23)
	costP6Lb:setVisible(false)

	local costGoldIcon=CCSprite:createWithSpriteFrameName("resourse_normal_gold.png")
	costGoldIcon:setScale(iconSize/costGoldIcon:getContentSize().width)
	costGoldIcon:setPosition(btnX2-95,costP6Icon:getPositionY())
	costGoldIcon:setTag(24)
	self.bgLayer:addChild(costGoldIcon)
	costGoldIcon:setVisible(false)

	local costGoldLb=GetTTFLabel("",costFontSize)
	costGoldLb:setAnchorPoint(ccp(0,0.5))
	costGoldLb:setPosition(costGoldIcon:getPositionX() + 5 + iconSize/2,costGoldIcon:getPositionY())
	self.bgLayer:addChild(costGoldLb)
	costGoldLb:setTag(21)
	costGoldLb:setVisible(false)

    self:updateCostShow()
end

--刷新预计消耗 sType = 1 强化多次   sType = 2 强化1次
function accessoryEquipDialogTabUpgrade:updateCostShow(sType)
	local iconSize = 40--强化需要的稀土和工具箱的图标大小
	--upgradeTimes 当前玩家最大可以强化的次数
	local upgradeTimes,needResource,needAmulet,nextLvNeedRes,nextLvNeedAmulet,needAmuletTb,endFlag = accessoryVoApi:getUpgradeMaxInfo(self.data,10,self.isSelected)
	if nextLvNeedRes<0 then
		nextLvNeedRes = 0
	end
	self.nextLvNeedRes=nextLvNeedRes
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
	self.probabilityLb:setString(getlocal("accessory_upgrade_success_per").." "..accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,useAmulte,self.data).."%")
	self:setRateAddLb()
	local plusSp = tolua.cast(self.bgLayer:getChildByTag(3311),"CCSprite")
	if sType == nil or sType == 1 then
	    local upgradeTimesLb = tolua.cast(self.upgradeMoreItem:getChildByTag(10010),"CCLabelTTF")
	    if upgradeTimesLb then
	    	upgradeTimesLb:setString(getlocal("accessory_upgrade_times",{math.max(upgradeTimes, 1)}))
	    end
        
        local costGoldMoreIcon = tolua.cast(self.bgLayer:getChildByTag(14),"CCLabelTTF")
	    local costGoldMoreLb = tolua.cast(self.bgLayer:getChildByTag(11),"CCLabelTTF")
		local costP6MoreLb = tolua.cast(self.bgLayer:getChildByTag(13),"CCLabelTTF")
		local costP6MoreIcon = tolua.cast(self.bgLayer:getChildByTag(12),"CCSprite")
		local numEditBoxMask = tolua.cast(self.bgLayer:getChildByTag(6),"CCSprite")
		if upgradeTimes <= 0 then
			self.upgradeMoreItem:setEnabled(false)
			costGoldMoreLb:setString(FormatNumber(nextLvNeedRes))
			if endFlag == 1 then
				local state,taskCfg,step = chapterTaskVoApi:getGuideState()
				if state and state ~= "false" and taskCfg.type == "jq17" then
					chapterTaskVoApi:stopCurStep()
				end
				costGoldMoreLb:setColor(G_ColorRed)
				plusSp:setVisible(true)
			else
				costGoldMoreLb:setColor(G_ColorWhite)
				plusSp:setVisible(false)
			end
		else
			self.upgradeMoreItem:setEnabled(true)
			costGoldMoreLb:setString(FormatNumber(needResource))
		end

		if self.isSelected == false then
			numEditBoxMask:setVisible(false)
			costP6MoreIcon:setVisible(false)
	        costP6MoreLb:setVisible(false)
	        -- mayCostMoreLb:setPosition(mayCostMoreLb:getPositionX(),costGoldMoreLb:getPositionY() + 10 + iconSize/2)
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

	        -- mayCostMoreLb:setPosition(mayCostMoreLb:getPositionX(),costP6MoreIcon:getPositionY() + 10 + iconSize/2)
	        if (upgradeTimes <= 0 and endFlag == 2) or accessoryVoApi:getUpgradeProp() < tonumber(showAmulet) then
				costP6MoreLb:setColor(G_ColorRed)
			else
				costP6MoreLb:setColor(G_ColorWhite)
			end
		end

		if self.isTenTimes==true then
			upgradeTimesLb:setVisible(true)
			if G_isIphone5()==true or G_isIphoneX()==true then
				self.upgradeMoreItem:setPositionX(G_VisibleSizeWidth/2)
			else
				self.upgradeMoreItem:setPositionX(240)
			end
			self.upgradeMoreItem:setEnabled(true)
			if self.isSelected==true then
				costP6MoreIcon:setVisible(true)
		        costP6MoreLb:setVisible(true)
			end
	        costGoldMoreIcon:setVisible(true)
	        costGoldMoreLb:setVisible(true)
	    else
	    	upgradeTimesLb:setVisible(false)
	    	self.upgradeMoreItem:setPositionX(999333)
			self.upgradeMoreItem:setEnabled(false)
			costP6MoreIcon:setVisible(false)
	        costP6MoreLb:setVisible(false)
	        costGoldMoreIcon:setVisible(false)
	        costGoldMoreLb:setVisible(false)
		end

	end

	if sType == nil or sType == 2 then
	    local costGoldLb = tolua.cast(self.bgLayer:getChildByTag(21),"CCLabelTTF")
		local costP6Lb = tolua.cast(self.bgLayer:getChildByTag(23),"CCLabelTTF")
		local costP6Icon = tolua.cast(self.bgLayer:getChildByTag(22),"CCSprite")
		local costGoldIcon = tolua.cast(self.bgLayer:getChildByTag(24),"CCLabelTTF")

		costGoldLb:setString(FormatNumber(nextLvNeedRes))

		if upgradeTimes <= 0 and endFlag ~= 3 then
			self.upgradeItem:setEnabled(false)
			if endFlag == 1 then
				plusSp:setVisible(true)
				costGoldLb:setColor(G_ColorRed)
			else
				plusSp:setVisible(false)
				costGoldLb:setColor(G_ColorWhite)
			end
		else
			self.upgradeItem:setEnabled(true)
			costGoldLb:setColor(G_ColorWhite)
		end

		if self.isSelected == false and tonumber(self.lastNumValue) <= 0 then
			costP6Icon:setVisible(false)
			costP6Lb:setVisible(false)
			-- mayCostLb:setPosition(mayCostLb:getPositionX(),costGoldLb:getPositionY() + 10 + iconSize/2)
		elseif self.isSelected == true then
			costP6Icon:setVisible(true)
			costP6Lb:setVisible(true)
			-- mayCostLb:setPosition(mayCostLb:getPositionX(),costP6Icon:getPositionY() + 10 + iconSize/2)
			costP6Lb:setString(nextLvNeedAmulet)
			if (upgradeTimes <= 0 and endFlag == 2) or accessoryVoApi:getUpgradeProp() < tonumber(nextLvNeedAmulet) then
			    costP6Lb:setColor(G_ColorRed)
			else
				costP6Lb:setColor(G_ColorWhite)
			end
		elseif tonumber(self.lastNumValue) > 0 then
			costP6Icon:setVisible(true)
			costP6Lb:setVisible(true)
			-- mayCostLb:setPosition(mayCostLb:getPositionX(),costP6Icon:getPositionY() + 10 + iconSize/2)
			costP6Lb:setString(self.lastNumValue)
			costP6Lb:setColor(G_ColorWhite)
		end

		if self.isTenTimes==false then
			if G_isIphone5()==true or G_isIphoneX()==true then
				self.upgradeItem:setPositionX(G_VisibleSizeWidth/2)
			else
				self.upgradeItem:setPositionX(240)
			end
			self.upgradeItem:setEnabled(true)
			if self.isSelected==true or useAmulte>0 then
				costP6Icon:setVisible(true)
		        costP6Lb:setVisible(true)
		    else
		    	costP6Icon:setVisible(false)
		        costP6Lb:setVisible(false)
			end
	        costGoldLb:setVisible(true)
	        costGoldIcon:setVisible(true)
	    else
	    	self.upgradeItem:setPositionX(999333)
			self.upgradeItem:setEnabled(false)
			costP6Icon:setVisible(false)
	        costP6Lb:setVisible(false)
	        costGoldLb:setVisible(false)
	        costGoldIcon:setVisible(false)
		end
	end
	self:refreshBuff()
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
	local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and taskCfg.type == "jq17" and self.data.lv >= taskCfg.num[2] then
        chapterTaskVoApi:stopCurStep()
    end
	
	self:refreshAttAdd()	

	self:updateCostShow()
end

function accessoryEquipDialogTabUpgrade:setRateAddLb()
	--配件合成概率提高
	local addRate=accessoryVoApi:getVipUpgradeAddRate()
	if self.probabilityLb and addRate>0 then
		local addRateStr="+"..math.ceil(accessoryVoApi:getUpgradeProbability(self.tankID,self.partID,0,self.data)*addRate).."%"
		if self.addRateLb==nil then
			local strSize2 = 23
		    if G_isLongLanguage()==true then
		        strSize2 =18
		    end
			self.addRateLb=GetTTFLabel(addRateStr,strSize2)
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

function accessoryEquipDialogTabUpgrade:tick()
	local buffData = G_findBuffData("b7")
    if (buffData and self.showBuff==false) or (buffData==nil and self.showBuff==true) then
    	self:refreshBuff()
    end
end

function accessoryEquipDialogTabUpgrade:refreshBuff()
	local buffData = G_findBuffData("b7")
    if buffData then
    	self.showBuff=true
        local oldX=G_VisibleSizeWidth*0.5
		local oldY=100
		-- self.buffLine2=G_addSp(self.bgLayer, ccp(oldX, oldY+5), "redline.jpg", {anchorCcp=ccp(0.5,0.5), scaleX=failTips:getContentSize().width/4})
		-- if self.failTips then
		-- 	self.failTips:setString("")
		-- end
		-- local buffStr=getlocal("ac_sqhx_buff1",{(1-buffData.rate)*accessoryCfg.upgradeFailReturnResource*100})
		-- if self.buffLb2==nil then
		-- 	self.buffLb2=G_addLb(self.bgLayer, ccp(oldX, oldY+20), buffStr, G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
		-- else
		-- 	self.buffLb2:setString(buffStr)
		-- end

	    local costGoldLb = tolua.cast(self.bgLayer:getChildByTag(21),"CCLabelTTF")
		local costGoldMoreLb = tolua.cast(self.bgLayer:getChildByTag(11),"CCLabelTTF")

		local upgradeTimes,needResource,needAmulet,nextLvNeedRes,nextLvNeedAmulet,needAmuletTb,endFlag = accessoryVoApi:getUpgradeMaxInfo(self.data,10,self.isSelected)
		if nextLvNeedRes<0 then
			nextLvNeedRes = 0
		end
		local addValue=FormatNumber(nextLvNeedRes*(1-buffData.rate))
		if self.isTenTimes==false then
			local oldX=costGoldLb:getPositionX()
			local oldY=costGoldLb:getPositionY()
			local oldW=costGoldLb:getContentSize().width
			if self.buffLb==nil then
				self.buffLine=G_addSp(self.bgLayer, ccp(oldX, oldY), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=oldW/4})
				self.buffLb=G_addLb(self.bgLayer, ccp(oldX+oldW+5, oldY), addValue, G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
			else
				self.buffLb:setString(addValue)
			end
		else
			local oldX=costGoldMoreLb:getPositionX()
			local oldY=costGoldMoreLb:getPositionY()
			local oldW=costGoldMoreLb:getContentSize().width
			if upgradeTimes>0 then
				addValue=FormatNumber(needResource*(1-buffData.rate))
			end
	    	if self.buffLb==nil then
				self.buffLine=G_addSp(self.bgLayer, ccp(oldX, oldY), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=oldW/4})
				self.buffLb=G_addLb(self.bgLayer, ccp(oldX+oldW+5, oldY), addValue, G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
			else
				self.buffLb:setString(addValue)
			end
		end
	elseif buffData==nil then
		self.showBuff=false
		-- if self.failTips then
		-- 	self.failTips:setString(getlocal("accessory_upgrade_failTip",{accessoryCfg.upgradeFailReturnResource * 100 .. "%%"}))
		-- end
		-- if self.buffLine2 then
		-- 	self.buffLine2:removeFromParentAndCleanup(true)
		-- 	self.buffLine2=nil
		-- end
		-- if self.buffLb2 then
		-- 	self.buffLb2:removeFromParentAndCleanup(true)
		-- 	self.buffLb2=nil
		-- end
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
	self.showBuff=false

	self.isSelected = nil
	self.isTenTimes = nil
end