--配件科技的tab
accessoryEquipDialogTabTech={}

function accessoryEquipDialogTabTech:new(tankID,partID)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tankID=tankID
	nc.partID=partID
	nc.data=accessoryVoApi:getAccessoryByPart(tankID,partID)
	nc.selectedTech=1
	nc.allTabs={}
	nc.attLbs={}
	nc.propSps={}

	require "luascript/script/config/gameconfig/abilityCfg"
	return nc
end

function accessoryEquipDialogTabTech:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self:initUp()
	self:initDown()

	if(self.data.techID)then
		self:switchTech(self.data.techID)
	else
		self:switchTech(1)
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

function accessoryEquipDialogTabTech:initUp()
	local strSize2 = 20
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =23
    end
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
	local upBg=CCSprite:create("boatImage/pressedPkg/accessoryNew/accessoryFuncBg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	local upBgPosY = G_VisibleSizeHeight - 284
	if G_isIphone5()==false and G_isIphoneX() == false then
		upBgPosY = G_VisibleSizeHeight - 280
	end
	upBg:setPosition(G_VisibleSizeWidth/2,upBgPosY)
	self.bgLayer:addChild(upBg)
	local iconBg=CCSprite:createWithSpriteFrameName("accessoryRoundBg.png")
	iconBg:setPosition(upBg:getPosition(),upBg:getPositionY()+85)
	self.bgLayer:addChild(iconBg)
	local icon=accessoryVoApi:getAccessoryIconNew(self.data.type,70,100)
	icon:setPosition(upBg:getPositionX(),iconBg:getPositionY())
	self.bgLayer:addChild(icon)
	local rankTip=CCSprite:createWithSpriteFrameName("IconLevel.png")
	self.rankLb=GetTTFLabel(self.data.rank,30)
	self.rankLb:setPosition(ccp(rankTip:getContentSize().width/2,rankTip:getContentSize().height/2))
	rankTip:addChild(self.rankLb)
	rankTip:setScale(0.5)
	rankTip:setAnchorPoint(ccp(0,1))
	rankTip:setPosition(ccp(0,100))
	icon:addChild(rankTip)
	self.lvLb=GetTTFLabel(getlocal("fightLevel",{self.data.lv}),20)
	self.lvLb:setAnchorPoint(ccp(1,0))
	self.lvLb:setPosition(ccp(85,5))
	icon:addChild(self.lvLb)
	local techTip=CCSprite:createWithSpriteFrameName("IconLevelBlue.png")
	self.techLb=GetTTFLabel(self.data.techLv or 0,30)
	self.techLb:setPosition(getCenterPoint(techTip))
	techTip:addChild(self.techLb)
	techTip:setScale(0.5)
	techTip:setAnchorPoint(ccp(1,1))
	techTip:setPosition(ccp(100,100))
	icon:addChild(techTip)

	local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_name_blue_bg.png",CCRect(79,21,2,2),function()end)
	
	local nameLb=GetTTFLabelWrap(getlocal(self.data:getConfigData("name")),strSize2,CCSizeMake(icon:getContentSize().width+40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	nameLb:setAnchorPoint(ccp(0.5,0.5))
	nameLb:setPosition(getCenterPoint(nameBg))
	nameBg:addChild(nameLb)

	local color = accessoryCfg.aCfg[self.data.type].quality
	color = G_AccessoryColorTb[color]
	if color then
		nameLb:setColor(color)
	end

	local nameBgPosY = 35
	if G_isIphone5()==false and G_isIphoneX() == false then
		nameBgPosY = 15
	end

	nameBg:setContentSize(CCSizeMake(nameLb:getContentSize().width+30,nameBg:getContentSize().height))
	nameBg:setPosition(ccp(icon:getPositionX(),icon:getPositionY()-icon:getContentSize().height-nameBgPosY))
	self.bgLayer:addChild(nameBg)
end

function accessoryEquipDialogTabTech:initDown()

	local tabBtn=CCMenu:create()
	tabBtn:setAnchorPoint(ccp(0,0))
	tabBtn:setPosition(0,0)
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(tabBtn)
	local techNum=accessoryVoApi:getUnlockTechNum()
	local posX
	local function tabClick(tag)
		PlayEffect(audioCfg.mouseClick)
		self:switchTech(tag - 100)
	end
	local tabScaleX = 1.085
	local tabPosY = G_VisibleSizeHeight - 406
	if G_isIphone5()==false and G_isIphoneX() == false then
		tabPosY = G_VisibleSizeHeight - 406+62
	end
	for i=1,techNum do
		local tabPicName,tabPicNameDown = G_getTabPicName(3)
		local tabBtnItem = CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
		tabBtnItem:registerScriptTapHandler(tabClick)
		tabBtnItem:setAnchorPoint(ccp(0,1))
		tabBtnItem:setScaleX(tabScaleX)
		tabBtn:addChild(tabBtnItem)
		tabBtnItem:setTag(100 + i)
		self.allTabs[i]=tabBtnItem
		local lb=GetTTFLabelWrap(getlocal("accessory_techName_"..i),20,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setTag(31)
		lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
		lb:setScaleX(1/tabScaleX)
		tabBtnItem:addChild(lb)
		if(i==1)then
			posX = 20+(i-1)*tabBtnItem:getContentSize().width*tabScaleX
		end
		tabBtnItem:setPosition(posX,tabPosY)
		posX=posX + tabBtnItem:getContentSize().width*tabScaleX
	end

	local panelLineBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),function()end)
	panelLineBg:setContentSize(CCSizeMake(600,tabPosY-100-45))
	panelLineBg:setAnchorPoint(ccp(0.5,0))
	panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,100))
	self.bgLayer:addChild(panelLineBg)

	self.costBgPosY = G_VisibleSizeHeight - 780
	if G_isIphone5()==false and G_isIphoneX() == false then
		self.costBgPosY = G_VisibleSizeHeight - 605
	end
	local costBg=CCSprite:createWithSpriteFrameName("swl_header_bg.png")
	costBg:setPosition(G_VisibleSizeWidth/2,self.costBgPosY)
	self.bgLayer:addChild(costBg)
	local costTitle=GetTTFLabel(getlocal("alien_tech_consume_material"),28)
	costTitle:setColor(G_ColorYellowPro)
	costTitle:setPosition(G_VisibleSizeWidth/2,costBg:getPositionY())
	self.bgLayer:addChild(costTitle)
end

function accessoryEquipDialogTabTech:switchTech(type)
	self.selectedTech=type
	for k,v in pairs(self.allTabs) do
		local lb=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
		if(k==type)then
			v:setEnabled(false)
			lb:setColor(G_ColorWhite)
		else
			v:setEnabled(true)
			lb:setColor(G_TabLBColorGreen)
		end
	end
	self:refresh()
end

function accessoryEquipDialogTabTech:refresh()
	self.data=accessoryVoApi:getAccessoryByPart(self.tankID,self.partID)
	self:refreshUp()
	self:refreshDown()
end

function accessoryEquipDialogTabTech:refreshUp()
	local strSize2 = 16
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =20
    end
	self.rankLb:setString(self.data.rank)
	self.lvLb:setString(getlocal("fightLevel",{self.data.lv}))
	self.techLb:setString(self.data.techLv or 0)
	if(#self.attLbs>0)then
		for k,v in pairs(self.attLbs) do
			v:removeFromParentAndCleanup(true)
		end
	end

	self.attLbs={}

	local isChange = false
	-- 科技是否达到最大等级
	local lvMax=(self.selectedTech==self.data.techID and self.data:techLvMax())
	if(self.selectedTech==self.data.techID or self.data.techLv==nil or self.data.techLv==0 or lvMax)then
	else
		isChange = true
	end


	local leftBg
	local rightBg 
	local bgPosY = self.costBgPosY+35
	-- 最大等级
	if lvMax==true then

		leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_content_bg.png",CCRect(132,45,1,1),function()end)
		if G_isIphone5()==true or G_isIphoneX() == true then
			leftBg:setContentSize(CCSizeMake(leftBg:getContentSize().width,leftBg:getContentSize().height+110))
		end
		leftBg:setAnchorPoint(ccp(0.5,0))
		leftBg:setPosition(ccp(G_VisibleSizeWidth/2,bgPosY))
		self.bgLayer:addChild(leftBg)

		table.insert(self.attLbs,leftBg)
	else

		leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_content_bg.png",CCRect(132,45,1,1),function()end)
		rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_content_bg.png",CCRect(132,45,1,1),function()end)

		if G_isIphone5()==true or G_isIphoneX() == true then
			leftBg:setContentSize(CCSizeMake(leftBg:getContentSize().width,leftBg:getContentSize().height+110))
			rightBg:setContentSize(CCSizeMake(rightBg:getContentSize().width,rightBg:getContentSize().height+110))
		end

		leftBg:setAnchorPoint(ccp(0.5,0))
		leftBg:setPosition(ccp(30+leftBg:getContentSize().width/2,bgPosY))
		self.bgLayer:addChild(leftBg)
		table.insert(self.attLbs,leftBg)

		local directSp = CCSprite:createWithSpriteFrameName("acc_right_director.png")
		directSp:setPosition(ccp(G_VisibleSizeWidth/2,leftBg:getPositionY()+leftBg:getContentSize().height/2))
		self.bgLayer:addChild(directSp)
		table.insert(self.attLbs,directSp)
		
		rightBg:setAnchorPoint(ccp(0.5,0))
		rightBg:setPosition(ccp(G_VisibleSizeWidth-30-rightBg:getContentSize().width/2,bgPosY))
		self.bgLayer:addChild(rightBg)
		table.insert(self.attLbs,rightBg)
	end
	
	local posY = bgPosY + leftBg:getContentSize().height - 22

	local techStr1 = getlocal("powerGuide_techPercent",{self.data.techLv or 0})
	if lvMax==true then
		techStr1 = techStr1.." "..getlocal("donatePointMax")
	end
	-- 左侧
	local techLvLb1=GetTTFLabel(techStr1,strSize2)
	techLvLb1:setAnchorPoint(ccp(0.5,0.5))
	techLvLb1:setPosition(leftBg:getPositionX()-5,posY)
	self.bgLayer:addChild(techLvLb1)
	table.insert(self.attLbs,techLvLb1)

	if lvMax~=true and rightBg then
		local newLv = self.data.techLv or 0
		if isChange~=true then
			newLv = newLv + 1
		end
		-- 右侧
		local techLvLb2=GetTTFLabel(getlocal("powerGuide_techPercent",{newLv}),strSize2)
		techLvLb2:setAnchorPoint(ccp(0.5,0.5))
		techLvLb2:setPosition(rightBg:getPositionX()-5,posY)
		self.bgLayer:addChild(techLvLb2)
		table.insert(self.attLbs,techLvLb2)
	end

	local diffY = 28
	if G_isIphone5()==true or G_isIphoneX() == true then
		diffY = 55
		posY = posY - diffY
	else
		posY = posY - 35
	end

	local diffX = 20
	if G_getCurChoseLanguage()=="cn" or G_getCurChoseLanguage()=="tw" then
		diffX = 35
	end
	local posX1 = leftBg:getPositionX()-leftBg:getContentSize().width/2+diffX
	local posX2 = 9999
	if rightBg then
		posX2 = rightBg:getPositionX()-rightBg:getContentSize().width/2+diffX
	end

	if(self.selectedTech==self.data.techID)then

		local oldPoint = self.data:getTechSkillPointByIDAndLv()
		local oldPointStr = getlocal("accessory_techName_"..self.data.techID)..": "..oldPoint
		if lvMax==true then
			oldPointStr = oldPointStr.." "..getlocal("donatePointMax")
		end
		local oldPointLb1=GetTTFLabel(oldPointStr,strSize2)
		oldPointLb1:setAnchorPoint(ccp(0,0.5))
		oldPointLb1:setPosition(posX1,posY)
		self.bgLayer:addChild(oldPointLb1)
		table.insert(self.attLbs,oldPointLb1)

		if lvMax~=true then
			local newPoint = self.data:getTechSkillPointByIDAndLv(self.data.techID,self.data.techLv+1)
			local addValue=getlocal("accessory_techName_"..self.data.techID)..": "..newPoint
			local oldPointLb2=GetTTFLabel(addValue,strSize2)
			oldPointLb2:setAnchorPoint(ccp(0,0.5))
			oldPointLb2:setPosition(posX2,posY)
			if oldPoint<newPoint then
				oldPointLb2:setColor(ccc3(75,226,125))
			end
			self.bgLayer:addChild(oldPointLb2)
			table.insert(self.attLbs,oldPointLb2)
		end
		
		posY=posY - diffY
	else
		local newLv = self.data.techLv==nil and 1 or self.data.techLv

		local oldTechId = self.data.techID or self.selectedTech
		local oldPoint = self.data:getTechSkillPointByIDAndLv()
		local oldPointLb1=GetTTFLabel(getlocal("accessory_techName_"..oldTechId)..": "..oldPoint,strSize2)
		oldPointLb1:setAnchorPoint(ccp(0,0.5))
		oldPointLb1:setPosition(posX1,posY)
		self.bgLayer:addChild(oldPointLb1)
		table.insert(self.attLbs,oldPointLb1)

		local newPoint = self.data:getTechSkillPointByIDAndLv(self.selectedTech,newLv)
		local newPointLb1=GetTTFLabel(getlocal("accessory_techName_"..self.selectedTech)..": "..newPoint,strSize2)
		newPointLb1:setAnchorPoint(ccp(0,0.5))
		newPointLb1:setPosition(posX2,posY)
		if oldPoint<newPoint then
			newPointLb1:setColor(ccc3(75,226,125))
		end
		self.bgLayer:addChild(newPointLb1)
		table.insert(self.attLbs,newPointLb1)
		posY=posY - diffY
	end

	local attTb
	local newAttTb
	if(self.data.techLv and self.data.techLv>0)then
		attTb=self.data:getTechAttByIDAndLv(self.data.techID,self.data.techLv)
		if(self.selectedTech==self.data.techID)then
			newAttTb=self.data:getTechAttByIDAndLv(self.selectedTech,self.data.techLv + 1)
		else
			newAttTb=self.data:getTechAttByIDAndLv(self.selectedTech,self.data.techLv)
		end
	else
		attTb={}
		newAttTb=self.data:getTechAttByIDAndLv(self.selectedTech,1)
	end
	local differenceTb={}
	if(lvMax)then
		differenceTb=attTb
	else
		for k,v in pairs(attTb) do
			differenceTb[k]=0
		end
		for k,v in pairs(newAttTb) do
			differenceTb[k]=0
		end
	end
	for attType,attValue in pairs(differenceTb) do
		local effectStr,changeEffectStr
		local nowValue=attTb[attType] or 0
		local newValue=(newAttTb and newAttTb[attType]) or 0
		local difference=newValue
		if(accessoryCfg.attEffect[attType]==1)then
			effectStr=nowValue.."%"
			changeEffectStr=difference.."%"
		else
			effectStr=nowValue
			changeEffectStr=difference
		end
		local addStr1 = getlocal("accessory_attAdd_"..attType,{effectStr})
		if lvMax==true then
			addStr1 = addStr1.." "..getlocal("donatePointMax")
		end
		local lb1=GetTTFLabel(addStr1,strSize2)
		lb1:setAnchorPoint(ccp(0,0.5))
		lb1:setPosition(posX1,posY)
		self.bgLayer:addChild(lb1)
		table.insert(self.attLbs,lb1)
		local color
		if(lvMax)then
			changeEffectStr=changeEffectStr.." "..getlocal("donatePointMax")
			color=G_ColorYellowPro
		elseif((newValue-nowValue)>0)then
			-- changeEffectStr=" ↑ +"..changeEffectStr
			color=ccc3(75,226,125)
		elseif((newValue-nowValue)<0)then
			-- changeEffectStr=" ↓ "..changeEffectStr--自带负号，不需要再加一个减号了
			color=ccc3(249,78,65)
		else
			-- changeEffectStr=""
			color=G_ColorWhite
		end
		local lb2=GetTTFLabel(getlocal("accessory_attAdd_"..attType,{changeEffectStr}),strSize2)
		lb2:setColor(color)
		lb2:setAnchorPoint(ccp(0,0.5))
		lb2:setPosition(posX2,posY)
		self.bgLayer:addChild(lb2)
		table.insert(self.attLbs,lb2)
		posY=posY - diffY
	end
	
	local tankAccessory=accessoryVoApi:getTankAccessories(self.tankID)
	if(tankAccessory)then
		local oldTechPointTb={}
		local newTechPointTb={}
		local techNum=accessoryVoApi:getUnlockTechNum()
		for i=1,techNum do
			oldTechPointTb[i]=0
			newTechPointTb[i]=0
		end
		for partID,aVo in pairs(tankAccessory) do
			if(partID~="p"..self.partID)then
				if(aVo.techLv and aVo.techLv>0)then
					-- 获取科技点数
					oldTechPointTb[aVo.techID]=oldTechPointTb[aVo.techID] + aVo:getTechSkillPointByIDAndLv()
					newTechPointTb[aVo.techID]=newTechPointTb[aVo.techID] + aVo:getTechSkillPointByIDAndLv()
				end
			end
		end
		if(self.data.techLv and self.data.techLv>0)then
			oldTechPointTb[self.data.techID]=oldTechPointTb[self.data.techID] + self.data:getTechSkillPointByIDAndLv()
		end
		local newLv
		if(self.selectedTech==self.data.techID)then
			newLv=self.data.techLv + 1
		else
			newLv=self.data.techLv or 1
		end
		newTechPointTb[self.selectedTech]=newTechPointTb[self.selectedTech] + self.data:getTechSkillPointByIDAndLv(self.selectedTech,newLv)
		local oldSkillTb={}
		local newSkillTb={}
		local length=accessoryVoApi:getTechSkillMaxLv()
		for techID,techPoint in pairs(oldTechPointTb) do
			local lv
			for i=1,length do
				local exp=accessorytechCfg.lvNeed[i]
				if(techPoint<exp)then
					lv=i - 1
					break
				end
			end
			if(lv==nil)then
				lv=length
			end
			oldSkillTb[techID]=lv
		end
		for techID,techPoint in pairs(newTechPointTb) do
			local lv
			for i=1,length do
				local exp=accessorytechCfg.lvNeed[i]
				if(techPoint<exp)then
					lv=i - 1
					break
				end
			end
			if(lv==nil)then
				lv=length
			end
			newSkillTb[techID]=lv
		end
		local differenceTb={}
		--print("techid =",self.data.techID,self.selectedTech)
		local nowTechId = self.data.techID or self.selectedTech
		if nowTechId and oldSkillTb[nowTechId]~=nil then
			differenceTb[1] = {id=nowTechId,lv=oldSkillTb[nowTechId]}
		end
		if self.selectedTech and newSkillTb[self.selectedTech]~=nil then
			differenceTb[2] = {id=self.selectedTech,lv=newSkillTb[self.selectedTech]}
		end
		local techSkillNum = 2
		if lvMax==true then
			techSkillNum = 1
		end
		local oldSkillLv = 0
		for k=1,techSkillNum do
			if differenceTb[k] then
				local techID,lv = differenceTb[k].id,differenceTb[k].lv
				if k==1 then
					oldSkillLv = lv
				end
				local fontColor = G_ColorWhite
				if k==2 then
					if lv>oldSkillLv then
						fontColor = ccc3(75,226,125)
					elseif lv<oldSkillLv then
						fontColor = ccc3(249,78,65)
					end
				end
				if lv>=0 then
					local skillID=accessorytechCfg.techSkill["t"..self.tankID][techID]
					local lvIndex = lv>0 and lv or 1
					local skillName=getlocal(abilityCfg[skillID][lvIndex].name)
					local techLb1=GetTTFLabel(skillName..": "..G_LV()..lv,strSize2)
					techLb1:setAnchorPoint(ccp(0,0.5))
					if k==1 then
						techLb1:setPosition(posX1,posY)
					else
						techLb1:setPosition(posX2,posY)
					end
					techLb1:setColor(fontColor)
					self.bgLayer:addChild(techLb1)
					table.insert(self.attLbs,techLb1)

					local function showInfo()
						if G_checkClickEnable()==false then
							do return end
						else
							base.setWaitTime=G_getCurDeviceMillTime()
						end
						PlayEffect(audioCfg.mouseClick)
						self:showInfo(techID,lv)
					end
					local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11)
					infoItem:setScale(0.8)
					infoItem:setAnchorPoint(ccp(0,0.5))
					infoItem:setPosition(ccp(techLb1:getPositionX()+techLb1:getContentSize().width+5,techLb1:getPositionY()))
					local infoBtn=CCMenu:createWithItem(infoItem)
					infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
					infoBtn:setPosition(ccp(0,0))
					self.bgLayer:addChild(infoBtn)
					table.insert(self.attLbs,infoBtn)
				end
			end
		end
	end
end

function accessoryEquipDialogTabTech:refreshDown()
	if(#self.propSps>0)then
		for k,v in pairs(self.propSps) do
			v:removeFromParentAndCleanup(true)
		end
	end
	self.propSps={}
	local lvMax=(self.selectedTech==self.data.techID and self.data:techLvMax())
	if(lvMax)then
		local lvMaxLb=GetTTFLabelWrap(getlocal("backstage9044"),25,CCSizeMake(G_VisibleSizeWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lvMaxLb:setColor(G_ColorYellowPro)
		lvMaxLb:setPosition(G_VisibleSizeWidth/2,self.costBgPosY-90)
		self.bgLayer:addChild(lvMaxLb)
		table.insert(self.propSps,lvMaxLb)
	end
	local toLv
	if(self.data.techLv==nil)then
		toLv=1
	elseif(self.selectedTech~=self.data.techID or lvMax)then
		toLv=self.data.techLv
	else
		toLv=self.data.techLv + 1
	end
	local props=accessoryVoApi:getTechChangeProp(self.data,self.selectedTech)
	local function sortFunc(a,b)
		if(a.type==b.type)then
			if(a.eType==b.eType)then
				local aIndex=tonumber(string.sub(a.id,2))
				local bIndex=tonumber(string.sub(b.id,2))
				return aIndex<bIndex
			else
				return a.eType<b.eType
			end
		else
			return a.type<b.type
		end
	end
	table.sort(props,sortFunc)
	local num=#props
	local unitWidth=(G_VisibleSizeWidth - 60)/num
	local canCompose=true
	for i=1,num do
		local prop=props[i]
		if(lvMax==false)then
			local icon=G_getItemIcon(prop,80,true,self.layerNum)
			icon:setTouchPriority(-(self.layerNum-1)*20-4)
			local posX=30 + unitWidth*(i - 0.5)
			icon:setPosition(posX,self.costBgPosY-75)
			self.bgLayer:addChild(icon)
			table.insert(self.propSps,icon)
			local needNum=prop.num
			local hasNum
			if(prop.type=="e")then
				if(prop.eType=="p")then
					hasNum=accessoryVoApi:getPropNums()[prop.key] or 0
				elseif(prop.eType=="f")then
					local fVo=accessoryVoApi:getFragmentByID(prop.key)
					if(fVo)then
						hasNum=fVo.num
					else
						hasNum=0
					end
				else
					hasNum=0
				end
			else
				local propId=(tonumber(prop.key) or tonumber(RemoveFirstChar(prop.key)))
				hasNum=bagVoApi:getItemNumId(propId)
			end
			local numLb=GetTTFLabel(hasNum.." / "..needNum,25)
			if(hasNum>=needNum)then
				numLb:setColor(G_ColorGreen)
			else
				numLb:setColor(G_ColorRed)
				canCompose=false
			end
			numLb:setPosition(posX,icon:getPositionY()-65)
			self.bgLayer:addChild(numLb)
			table.insert(self.propSps,numLb)
		else
			canCompose=false
		end
	end
	local btnText
	if(self.selectedTech==self.data.techID or self.data.techLv==nil or self.data.techLv==0 or lvMax)then
		btnText=getlocal("upgrade")
	else
		btnText=getlocal("accessory_techChange")
	end
	local function onChange()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:change()
	end
	local changeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onChange,nil,btnText,25)
	changeItem:setAnchorPoint(ccp(0.5,0))
	local changeBtn=CCMenu:createWithItem(changeItem)
	changeBtn:setAnchorPoint(ccp(0.5,0))
	changeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	local btnY = 115
	changeBtn:setPosition(G_VisibleSizeWidth/2,btnY)
	self.bgLayer:addChild(changeBtn)
	changeItem:setEnabled(canCompose)
	table.insert(self.propSps,changeBtn)
end

function accessoryEquipDialogTabTech:showInfo(showTechId,showTechLv)
	local maxLv=accessoryVoApi:getTechSkillMaxLv()
	local techPoint=0
	local tankAccessory=accessoryVoApi:getTankAccessories(self.tankID)
	for partID,aVo in pairs(tankAccessory) do
		if(aVo.techID==self.selectedTech and aVo.techLv>0)then
			techPoint=techPoint + aVo:getTechSkillPointByIDAndLv()
		end
	end
	local contentTb={getlocal("accessory_techAdd",{""}),getlocal("accessory_techName_"..showTechId).." "..getlocal("scheduleChapter",{showTechLv,maxLv})}
	local colorTb={G_ColorWhite,G_ColorYellowPro}
	local nowTechLv = 0
	if showTechLv>0 then
		nowTechLv = showTechLv
	else
		nowTechLv = 1
	end
	for i=nowTechLv,maxLv do
		local skillID=accessorytechCfg.techSkill["t"..self.tankID][showTechId]
		local skillName=getlocal(abilityCfg[skillID][i].name)
		local nameStr
		if(i<=showTechLv)then
			nameStr=getlocal("allianceSkillName",{skillName,i})
		else
			nameStr=getlocal("allianceSkillName",{skillName,i}).." ("..getlocal("scheduleChapter",{techPoint,accessorytechCfg.lvNeed[i]})..")"
		end
		table.insert(contentTb,nameStr)
		local param={}
		if(abilityCfg[skillID][i].value1)then
			param[1]=abilityCfg[skillID][i].value1*100
		end
		if(abilityCfg[skillID][i].value2)then
			param[2]=abilityCfg[skillID][i].value2*100
		end
		local skillDesc=getlocal(abilityCfg[skillID][i].desc,param)
		table.insert(contentTb,skillDesc)
		if(i<=showTechLv)then
			table.insert(colorTb,G_ColorGreen)
			table.insert(colorTb,G_ColorGreen)
		else
			table.insert(colorTb,G_ColorGray)
			table.insert(colorTb,G_ColorGray)
		end
	end
	local tankStr
	local tankID=self.tankID
	if(tankID==1)then
		tankStr=getlocal("tanke")
	elseif(tankID==2)then
		tankStr=getlocal("jianjiche")
	elseif(tankID==3)then
		tankStr=getlocal("zixinghuopao")
	elseif(tankID==4)then
		tankStr=getlocal("huojianche")
	end
	table.insert(contentTb,getlocal("accessory_techSkill_unlock2",{tankStr}))
	table.insert(colorTb,G_ColorYellowPro)
	table.insert(contentTb,getlocal("accessory_techSkill_cover"))
	table.insert(colorTb,G_ColorYellowPro)
	local layerNum=self.layerNum + 1
	local sd=smallDialog:new()
	local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum,{},25,{})
	sd.bgLayer:setContentSize(CCSizeMake(550,500))
	local function eventHandler(handler,fn,idx,cel)
		if fn=="numberOfCellsInTableView" then
			return #contentTb
		elseif fn=="tableCellSizeForIndex" then
			local lb=GetTTFLabelWrap(contentTb[idx + 1],25,CCSizeMake(490,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			return CCSizeMake(510,lb:getContentSize().height + 20)
		elseif fn=="tableCellAtIndex" then
			local cell=CCTableViewCell:new()
			cell:autorelease()
			local lb=GetTTFLabelWrap(contentTb[idx + 1],25,CCSizeMake(490,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			lb:setColor(colorTb[idx + 1])
			lb:setAnchorPoint(ccp(0,0))
			lb:setPosition(ccp(10,10))
			cell:addChild(lb)
			return cell
		elseif fn=="ccTouchBegan" then
			return true
		elseif fn=="ccTouchMoved" then
		elseif fn=="ccTouchEnded"  then
		elseif fn=="ccScrollEnable" then
		end
	end
	local hd=LuaEventHandler:createHandler(eventHandler)
	local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(510,450),nil)
	tv:setTableViewTouchPriority(-(layerNum-1)*20-5)
	tv:setPosition(ccp(20,20))
	tv:setMaxDisToBottomOrTop(20)
	sd.bgLayer:addChild(tv)
	local function onClickMask()
		if(tv:getScrollEnable()==true and tv:getIsScrolled()==false)then
			sd:close()
		end
	end
	local maskBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(0,0,10,10),onClickMask)
	maskBg:setContentSize(CCSizeMake(510,450))
	maskBg:setTouchPriority(-(layerNum-1)*20-4)
	maskBg:setAnchorPoint(ccp(0,0))
	maskBg:setPosition(ccp(20,20))
	maskBg:setOpacity(0)
	sd.bgLayer:addChild(maskBg)
	sceneGame:addChild(dialogLayer,layerNum)
end

function accessoryEquipDialogTabTech:change()
	local lvMax=(self.selectedTech==self.data.techID and self.data:techLvMax())
	if(lvMax)then
		do return end
	end
	local function callback()
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
	end
	if(self.data.techLv==nil or self.data.techLv==0 or self.selectedTech==self.data.techID)then
		accessoryVoApi:techUpgrade(self.tankID,self.partID,self.selectedTech,callback)
	else
		--如果更换会导致解锁技能变化就弹出2次确认
		local tankAccessory=accessoryVoApi:getTankAccessories(self.tankID)
		local oldTechPointTb={}
		local newTechPointTb={}
		local techNum=accessoryVoApi:getUnlockTechNum()
		for i=1,techNum do
			oldTechPointTb[i]=0
			newTechPointTb[i]=0
		end
		for partID,aVo in pairs(tankAccessory) do
			if(partID~="p"..self.partID)then
				if(aVo.techLv and aVo.techLv>0)then
					oldTechPointTb[aVo.techID]=oldTechPointTb[aVo.techID] + aVo:getTechSkillPointByIDAndLv()
					newTechPointTb[aVo.techID]=newTechPointTb[aVo.techID] + aVo:getTechSkillPointByIDAndLv()
				end
			end
		end
		oldTechPointTb[self.data.techID]=oldTechPointTb[self.data.techID] + self.data:getTechSkillPointByIDAndLv()
		newTechPointTb[self.selectedTech]=newTechPointTb[self.selectedTech] + self.data:getTechSkillPointByIDAndLv(self.selectedTech,self.data.techLv)
		local oldSkillTb={}
		local newSkillTb={}
		local length=accessoryVoApi:getTechSkillMaxLv()
		for techID,techPoint in pairs(oldTechPointTb) do
			local lv
			for i=1,length do
				local exp=accessorytechCfg.lvNeed[i]
				if(techPoint<exp)then
					lv=i - 1
					break
				end
			end
			if(lv==nil)then
				lv=length
			end
			oldSkillTb[techID]=lv
		end
		for techID,techPoint in pairs(newTechPointTb) do
			local lv
			for i=1,length do
				local exp=accessorytechCfg.lvNeed[i]
				if(techPoint<exp)then
					lv=i - 1
					break
				end
			end
			if(lv==nil)then
				lv=length
			end
			newSkillTb[techID]=lv
		end
		local differenceTb={}
		for techID,skillLv in pairs(oldSkillTb) do
			if(newSkillTb[techID]~=skillLv)then
				differenceTb[techID]=newSkillTb[techID] - skillLv
			end
		end
		local flag=false
		for techID,changeLv in pairs(differenceTb) do
			if(changeLv<0)then
				flag=true
				break
			end
		end
		if(flag)then
			local function onConfirm()
				accessoryVoApi:techChange(self.tankID,self.partID,self.selectedTech,callback)
			end
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("accessory_techChangeWarning"),nil,self.layerNum+1)
		else
			accessoryVoApi:techChange(self.tankID,self.partID,self.selectedTech,callback)
		end
	end
end

function accessoryEquipDialogTabTech:dispose()
	eventDispatcher:removeEventListener("accessory.data.refresh",self.refreshListener)
	self.selectedTech=nil
	self.bgLayer=nil
	self.layerNum=nil
	self.allTabs=nil
	self.selectedTech=nil
	self.attLbs=nil
	self.propSps=nil
end