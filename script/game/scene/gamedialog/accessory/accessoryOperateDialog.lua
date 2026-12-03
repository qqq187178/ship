--配件操作的面板，强化突破改造科技绑定等
accessoryOperateDialog=commonDialog:new()
function accessoryOperateDialog:new(tankID,partID)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.tankID=tankID
	nc.partID=partID
	nc.data=accessoryVoApi:getAccessoryByPart(tankID,partID)
	nc.btnTb={}
	nc.isShow=true
	return nc
end

function accessoryOperateDialog:resetTab()
	self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight - 105))
	self.panelLineBg:setAnchorPoint(ccp(0,0))
	self.panelLineBg:setPosition(ccp(20,20))
	local function refreshListener(event,data)
		if(self.isShow==false)then
			self.needRefresh=true
			do return end
		end
		for k,v in pairs(data.type) do
			if(v==4)then
				self:refresh()
				break
			end
		end
	end
	self.refreshListener=refreshListener
	eventDispatcher:addEventListener("accessory.data.refresh",refreshListener)
end

function accessoryOperateDialog:initTableView()
	self:initUp()
	self:initDown()
end

function accessoryOperateDialog:initUp()
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
	local operateBg=CCSprite:create("public/accessoryOperateBg.jpg")
	operateBg:setAnchorPoint(ccp(0.5,1))
	local scale=(G_VisibleSizeWidth - 44)/operateBg:getContentSize().width
	operateBg:setScale(scale)
	operateBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 85)
	self.bgLayer:addChild(operateBg)
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	self:refreshUp()
	local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
	lineSp:setScale((G_VisibleSizeWidth - 40)/lineSp:getContentSize().width)
	lineSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 85 - 500))
	self.bgLayer:addChild(lineSp)

	-- 配件强度
	local gsLb=GetTTFLabel(getlocal("accessory_gsAdd",{self.data:getGS() + self.data:getGsAdd()}),25)
	gsLb:setTag(101)
	gsLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 85 - 470))
	gsLb:setColor(G_ColorGreen)
	self.bgLayer:addChild(gsLb)
end

function accessoryOperateDialog:refreshUp()
	if(self.btnTb and #self.btnTb>0)then
		for k,v in pairs(self.btnTb) do
			for kk,vv in pairs(v) do
				vv:removeFromParentAndCleanup(true)
			end			
		end
	end
	self.btnTb={}
	if(self.accessoryIcon)then
		self.accessoryIcon:removeFromParentAndCleanup(true)
	end
	self.accessoryIcon=accessoryVoApi:getAccessoryIconNew(self.data.type,80,100)
	self.accessoryIcon:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 85 - 220)
	self.bgLayer:addChild(self.accessoryIcon)

	local accessoryIconBg = CCSprite:createWithSpriteFrameName("accessoryRoundBg.png")
	accessoryIconBg:setPosition(ccp(self.accessoryIcon:getContentSize().width/2,self.accessoryIcon:getContentSize().height/2))
	self.accessoryIcon:addChild(accessoryIconBg,-1)

	local rankTip=CCSprite:createWithSpriteFrameName("IconLevel.png")
	local rankLb=GetTTFLabel(self.data.rank,30)
	rankLb:setPosition(ccp(rankTip:getContentSize().width/2,rankTip:getContentSize().height/2))
	rankTip:addChild(rankLb)
	rankTip:setScale(0.5)
	rankTip:setAnchorPoint(ccp(0,1))
	rankTip:setPosition(ccp(0,100))
	self.accessoryIcon:addChild(rankTip)
	local lvLb=GetTTFLabel(getlocal("fightLevel",{self.data.lv}),20)
	lvLb:setAnchorPoint(ccp(1,0))
	lvLb:setPosition(ccp(85,5))
	self.accessoryIcon:addChild(lvLb)
	if(self.data.bind==1 and self.data:getConfigData("quality")>3 and base.accessoryTech==1)then
		local techTip=CCSprite:createWithSpriteFrameName("IconLevelBlue.png")
		local techLb=GetTTFLabel(self.data.techLv or 0,30)
		techLb:setPosition(getCenterPoint(techTip))
		techTip:addChild(techLb)
		techTip:setScale(0.5)
		techTip:setAnchorPoint(ccp(1,1))
		techTip:setPosition(ccp(98,100))
		self.accessoryIcon:addChild(techTip)
	end
	local bindStr
	if(self.data.bind==1)then
		bindStr="\n"..getlocal("accessory_bindOver")
	else
		bindStr=""
	end
	if(self.accessoryLb==nil)then
		self.accessoryLb=GetTTFLabelWrap(getlocal(self.data:getConfigData("name"))..bindStr,25,CCSizeMake(self.accessoryIcon:getContentSize().width+40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
		self.accessoryLb:setAnchorPoint(ccp(0.5,1))
		self.accessoryLb:setPosition(G_VisibleSizeWidth/2,self.accessoryIcon:getPositionY() - 65)
		self.bgLayer:addChild(self.accessoryLb)
	else
		self.accessoryLb:setString(getlocal(self.data:getConfigData("name"))..bindStr)
	end

	local fontSize = 25
	local bgWidth = 30
	local bgHeight = 5
	local nameWidth = 20
	if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
		fontSize = 20
		bgWidth = 10
		bgHeight = 2
		nameWidth = 10
	end

	--强化
	local function onUpgrade(object,fn,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:showEquipDialog()
	end
	local sp1=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryUpgrade.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryUpgrade.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(0.8)
	sp2:setOpacity(0)
	local upgradeItem=CCMenuItemSprite:create(sp1,sp2,sp1)
	sp2:setAnchorPoint(ccp(0.5,0.5))
	sp2:setPosition(ccp(50,50))
	upgradeItem:registerScriptTapHandler(onUpgrade)
	local upgradeBtn=CCMenu:createWithItem(upgradeItem)
	local upgradeLb=GetTTFLabelWrap(getlocal("upgrade"),fontSize,CCSizeMake(tmpIcon:getContentSize().width+nameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	local upgradeBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryHeaderBg.png",CCRect(34,15,10,10),onUpgrade)
	upgradeBg:setContentSize(CCSizeMake(upgradeLb:getContentSize().width + bgWidth,upgradeLb:getContentSize().height + bgHeight))
	upgradeLb:setPosition(getCenterPoint(upgradeBg))
	upgradeBg:addChild(upgradeLb)
	--改造
	local function onSmelt(object,fn,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:showEquipDialog(2)
	end
	local sp1=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessorySmelt.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessorySmelt.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(0.8)
	sp2:setOpacity(0)
	local smeltItem=CCMenuItemSprite:create(sp1,sp2,sp1)
	sp2:setAnchorPoint(ccp(0.5,0.5))
	sp2:setPosition(ccp(50,50))
	smeltItem:registerScriptTapHandler(onSmelt)
	local smeltBtn=CCMenu:createWithItem(smeltItem)
	local smeltLb=GetTTFLabelWrap(getlocal("smelt"),fontSize,CCSizeMake(tmpIcon:getContentSize().width+nameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	local smeltBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryHeaderBg.png",CCRect(34,15,10,10),onSmelt)
	smeltBg:setContentSize(CCSizeMake(smeltLb:getContentSize().width + bgWidth,smeltLb:getContentSize().height + bgHeight))
	smeltLb:setPosition(getCenterPoint(smeltBg))
	smeltBg:addChild(smeltLb)
	--突破
	local function onEvolution(object,fn,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		if self.data:getConfigData("quality")==4 and accessoryVoApi:isUpgradeQualityRed()==true then
			if self.data.bind==1 then
				accessoryVoApi:showEvolutionDialog(self.tankID,self.partID,self.layerNum + 1)
			else
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_evolution_need_bind"),30)
			end
		else
			accessoryVoApi:showEvolutionDialog(self.tankID,self.partID,self.layerNum + 1)
		end
	end
	local sp1=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryEvolution.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryEvolution.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(0.8)
	sp2:setOpacity(0)
	local evolutionItem=CCMenuItemSprite:create(sp1,sp2,sp1)
	sp2:setAnchorPoint(ccp(0.5,0.5))
	sp2:setPosition(ccp(50,50))
	evolutionItem:registerScriptTapHandler(onEvolution)
	local evolutionBtn=CCMenu:createWithItem(evolutionItem)
	local evolutionLb=GetTTFLabelWrap(getlocal("breakthrough"),fontSize,CCSizeMake(tmpIcon:getContentSize().width+nameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	local evolutionBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryHeaderBg.png",CCRect(34,15,10,10),onEvolution)
	evolutionBg:setContentSize(CCSizeMake(evolutionLb:getContentSize().width + bgWidth,evolutionLb:getContentSize().height + bgHeight))
	evolutionLb:setPosition(getCenterPoint(evolutionBg))
	evolutionBg:addChild(evolutionLb)
	--精炼
	local function onPurify(object,fn,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:showEquipDialog(3)
	end
	local sp1=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryPurify.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryPurify.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(0.8)
	sp2:setOpacity(0)
	local purifyItem=CCMenuItemSprite:create(sp1,sp2,sp1)
	sp2:setAnchorPoint(ccp(0.5,0.5))
	sp2:setPosition(ccp(50,50))
	purifyItem:registerScriptTapHandler(onPurify)
	local purifyBtn=CCMenu:createWithItem(purifyItem)
	local purifyLb=GetTTFLabelWrap(getlocal("purifying"),fontSize,CCSizeMake(tmpIcon:getContentSize().width+nameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	local purifyBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryHeaderBg.png",CCRect(34,15,10,10),onPurify)
	purifyBg:setContentSize(CCSizeMake(purifyLb:getContentSize().width + bgWidth,purifyLb:getContentSize().height + bgHeight))
	purifyLb:setPosition(getCenterPoint(purifyBg))
	purifyBg:addChild(purifyLb)
	--绑定
	local function onBind(object,fn,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		accessoryVoApi:showBindSmallDialog(self.tankID,self.partID,self.layerNum + 1)
	end
	local sp1=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryBind.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryBind.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(0.8)
	sp2:setOpacity(0)
	local bindItem=CCMenuItemSprite:create(sp1,sp2,sp1)
	sp2:setAnchorPoint(ccp(0.5,0.5))
	sp2:setPosition(ccp(50,50))
	bindItem:registerScriptTapHandler(onBind)
	local bindBtn=CCMenu:createWithItem(bindItem)
	local bindLb=GetTTFLabelWrap(getlocal("bindText"),fontSize,CCSizeMake(tmpIcon:getContentSize().width+nameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	local bindBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryHeaderBg.png",CCRect(34,15,10,10),onBind)
	bindBg:setContentSize(CCSizeMake(bindLb:getContentSize().width + bgWidth,bindLb:getContentSize().height + bgHeight))
	bindLb:setPosition(getCenterPoint(bindBg))
	bindBg:addChild(bindLb)
	--科技
	local function onTech(object,fn,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:showEquipDialog(4)
	end
	local sp1=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryTech.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryTech.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(0.8)
	sp2:setOpacity(0)
	local techItem=CCMenuItemSprite:create(sp1,sp2,sp1)
	sp2:setAnchorPoint(ccp(0.5,0.5))
	sp2:setPosition(ccp(50,50))
	techItem:registerScriptTapHandler(onTech)
	local techBtn=CCMenu:createWithItem(techItem)
	local techLb=GetTTFLabelWrap(getlocal("alliance_skill"),fontSize,CCSizeMake(tmpIcon:getContentSize().width+nameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	local techBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryHeaderBg.png",CCRect(34,15,10,10),onTech)
	techBg:setContentSize(CCSizeMake(techLb:getContentSize().width + bgWidth,techLb:getContentSize().height + bgHeight))
	techLb:setPosition(getCenterPoint(techBg))
	techBg:addChild(techLb)
	--脱下
	local function onTakeOff(object,fn,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:takeOff()
	end
	local sp1=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryTakeOff.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryTakeOff.png")
	tmpIcon:setScale(0.9)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(0.8)
	sp2:setOpacity(0)
	local takeOffItem=CCMenuItemSprite:create(sp1,sp2,sp1)
	sp2:setAnchorPoint(ccp(0.5,0.5))
	sp2:setPosition(ccp(50,50))
	takeOffItem:registerScriptTapHandler(onTakeOff)
	local takeOffBtn=CCMenu:createWithItem(takeOffItem)
	local takeOffLb=GetTTFLabelWrap(getlocal("accessory_unware"),fontSize,CCSizeMake(tmpIcon:getContentSize().width+nameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	local takeOffBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryHeaderBg.png",CCRect(34,15,10,10),onTakeOff)
	takeOffBg:setContentSize(CCSizeMake(takeOffLb:getContentSize().width + bgWidth,takeOffLb:getContentSize().height + bgHeight))
	takeOffLb:setPosition(getCenterPoint(takeOffBg))
	takeOffBg:addChild(takeOffLb)
	self.btnTb={{upgradeBtn,upgradeBg},{smeltBtn,smeltBg}}
	-- 配件突破开关，只开启突破的话，只能由紫色突破到橙色
	if base.accessoryEvolutionSwitch==1 then
		if self.data:getConfigData("quality")==3 then
			table.insert(self.btnTb,{evolutionBtn,evolutionBg})
		elseif base.accessoryBind == 1 then
            if self.data:getConfigData("quality")<3 then
            	-- 开启了绑定之后，低级配件都可以突破到高级配件
                table.insert(self.btnTb,{evolutionBtn,evolutionBg})
			elseif accessoryVoApi:isUpgradeQualityRed()==true and self.data:getConfigData("quality")==4 then
		        --绑定的橙色配件可以突破，未绑定显示突破按钮，但是提示需绑定
		        table.insert(self.btnTb,{evolutionBtn,evolutionBg})
		    end
		end
	end
	local canBind=accessoryVoApi:checkCanBind(self.tankID,self.partID)
	if(self.data.bind==1 and playerVoApi:getPlayerLevel()>=50 and self.data:getConfigData("quality")>3 and base.accessoryTech==1)then
		table.insert(self.btnTb,{techBtn,techBg})
	elseif(canBind==0 or canBind==3)then
		table.insert(self.btnTb,{bindBtn,bindBg})
	end
	if(accessoryVoApi:succinctIsOpen() and self.data:getConfigData("quality")>2)then
		table.insert(self.btnTb,{purifyBtn,purifyBg})
	end
	if(self.data.bind~=1)then
		table.insert(self.btnTb,{takeOffBtn,takeOffBg})
	end
	local posTb
	local count=#self.btnTb
	if(count==2)then
		posTb={ccp(500,G_VisibleSizeHeight - 85 - 220),ccp(140,G_VisibleSizeHeight - 85 - 220)}
	elseif(count==3)then
		posTb={ccp(320,G_VisibleSizeHeight - 85 - 60),ccp(450,G_VisibleSizeHeight - 85 - 300),ccp(190,G_VisibleSizeHeight - 85 - 300)}
	elseif(count==4)then
		posTb={ccp(190,G_VisibleSizeHeight - 85 - 110),ccp(450,G_VisibleSizeHeight - 85 - 110),ccp(450,G_VisibleSizeHeight - 85 - 330),ccp(190,G_VisibleSizeHeight - 85 - 330)}
	elseif(count==5)then
		posTb={ccp(320,G_VisibleSizeHeight - 85 - 60),ccp(490,G_VisibleSizeHeight - 85 - 180),ccp(440,G_VisibleSizeHeight - 85 - 330),ccp(200,G_VisibleSizeHeight - 85 - 330),ccp(150,G_VisibleSizeHeight - 85 - 180)}
	else
		posTb={ccp(220,G_VisibleSizeHeight - 85 - 80),ccp(420,G_VisibleSizeHeight - 85 - 80),ccp(500,G_VisibleSizeHeight - 85 - 220),ccp(420,G_VisibleSizeHeight - 85 - 360),ccp(220,G_VisibleSizeHeight - 85 - 360),ccp(140,G_VisibleSizeHeight - 85 - 220)}
	end
	for k,pos in pairs(posTb) do
		self.btnTb[k][1]:setTouchPriority(-(self.layerNum-1)*20-2)
		self.btnTb[k][1]:setPosition(pos)
		self.btnTb[k][2]:setPosition(pos.x,pos.y - 65)
		self.bgLayer:addChild(self.btnTb[k][1])
		self.bgLayer:addChild(self.btnTb[k][2])
	end
end

function accessoryOperateDialog:showEquipDialog(tab)
	self.isShow=false
	local function onCloseEquip(event,data)
		self.isShow=true
		if(self.needRefresh)then
			self:refresh()
		end
		eventDispatcher:removeEventListener("accessory.dialog.closeEquip",onCloseEquip)
	end
	eventDispatcher:addEventListener("accessory.dialog.closeEquip",onCloseEquip)
	accessoryVoApi:showEquipDialog(self.tankID,self.partID,self.layerNum + 1,tab)
end

function accessoryOperateDialog:initDown()
	local strSize2 = 20
	if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =23
    end
	local attAdd=self.data:getAttWithSuccinct()
	local startY=G_VisibleSizeHeight - 85 - 510
	local unitHeight=math.min((startY - 50)/4,90)
	local linePanelHeight = 130
	local endIndex
	if(base.accessoryTech==1)then
		endIndex=8
	elseif(base.succinct==1)then
		endIndex=7
	else
		endIndex=6
		linePanelHeight = 70
	end

	local function nilFunc( ... )
	end 	
	-- local linePanelSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(107,87,10,10),nilFunc)
	local linePanelSp = CCSprite:createWithSpriteFrameName("battle_result_line.png")
    -- linePanelSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,linePanelHeight))
    linePanelSp:setScaleX(0.8)
    linePanelSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,startY-linePanelHeight-5))
    linePanelSp:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(linePanelSp)

	-- 操作等级
	for i=1,endIndex-4 do 
		local lb
	    local icon
		if (i==1) then
			icon=CCSprite:createWithSpriteFrameName("accessoryUpgrade_icon.png")
			lb=GetTTFLabelWrap(getlocal("accessory_lv",{self.data.lv}),strSize2,CCSizeMake(G_VisibleSizeWidth/2-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		elseif (i==2) then
			icon=CCSprite:createWithSpriteFrameName("accessorySmelt_icon.png")
			lb=GetTTFLabelWrap(getlocal("accessory_rank",{self.data.rank}),strSize2,CCSizeMake(G_VisibleSizeWidth/2-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		elseif (i==3) then
			icon=CCSprite:createWithSpriteFrameName("accessoryPurify_icon.png")
			lb=GetTTFLabelWrap(getlocal("accessory_purifyAdd",{SizeOfTable(self:getPurifyExtraAtt())}),strSize2,CCSizeMake(G_VisibleSizeWidth/2-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		elseif (i==4) then
			icon=CCSprite:createWithSpriteFrameName("accessoryTech_icon.png")
			lb=GetTTFLabelWrap(getlocal("accessory_techPoint",{self.data:getTechSkillPointByIDAndLv()}),strSize2,CCSizeMake(G_VisibleSizeWidth/2-75,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		end
		local posX,posY
		if(i%2==0)then
			posX=G_VisibleSizeWidth/2 + 10
			posY=startY - 60*i/2 + 60/2
		else
			posX=35
			posY=startY - 60*(i+1)/2 + 60/2
		end
		-- icon:setScale(70/icon:getContentSize().width)
		icon:setAnchorPoint(ccp(0,0.5))
		icon:setPosition(posX,posY)
		self.bgLayer:addChild(icon)

		lb:setTag(200 + i)
		lb:setAnchorPoint(ccp(0,0.5))
		lb:setPosition(posX + 40,posY)
		self.bgLayer:addChild(lb)
	end

	startY = startY - linePanelHeight - 20

	local iCount = 0
	-- 属性加成
	for i=endIndex-3,endIndex do
		iCount = iCount + 1
		local icon
		if(i==endIndex - 3)then
			icon=CCSprite:createWithSpriteFrameName(buffEffectCfg[100].icon)
		elseif(i==endIndex - 2)then
			icon=CCSprite:createWithSpriteFrameName(buffEffectCfg[108].icon)
		elseif(i==endIndex - 1)then
			icon=CCSprite:createWithSpriteFrameName(buffEffectCfg[201].icon)
		elseif(i==endIndex)then
			icon=CCSprite:createWithSpriteFrameName(buffEffectCfg[202].icon)
		end
		local posX,posY
		if(iCount%2==0)then
			posX=G_VisibleSizeWidth/2 + 5
			posY=startY - unitHeight*iCount/2 + unitHeight/2
		else
			posX=30
			posY=startY - unitHeight*(iCount+1)/2 + unitHeight/2
		end
		icon:setScale(70/icon:getContentSize().width)
		icon:setAnchorPoint(ccp(0,0.5))
		icon:setPosition(posX,posY)
		self.bgLayer:addChild(icon)
		
		local attIndex=i - (endIndex - 4)
		local attLb = GetTTFLabel(getlocal("accessory_attAdd_"..attIndex,{""}),strSize2)
		attLb:setAnchorPoint(ccp(0,0))
		attLb:setPosition(posX + 80,posY + 5)
		self.bgLayer:addChild(attLb)


		local lbStr
		if(accessoryCfg.attEffect[attIndex]==1)then
			lbStr = attAdd[attIndex].."%"
		else
			lbStr = attAdd[attIndex]
		end

		local lb = GetTTFLabel("+" .. lbStr,strSize2)
		lb:setTag(200 + i)
		lb:setAnchorPoint(ccp(0,1))
		lb:setPosition(posX + 80,posY - 5)
		self.bgLayer:addChild(lb)
		if attAdd[attIndex] > 0 then
			lb:setColor(G_ColorGreenLine)
		else
			lb:setColor(G_ColorWhite)
		end
	end

	-- local attAdd=self.data:getAttWithSuccinct()
	-- local startY=G_VisibleSizeHeight - 85 - 500
	-- local unitHeight=math.min((startY - 50)/4,90)
	-- local endIndex
	-- if(base.accessoryTech==1)then
	-- 	endIndex=8
	-- elseif(base.succinct==1)then
	-- 	endIndex=7
	-- else
	-- 	endIndex=6
	-- end
	-- for i=1,endIndex do
	-- 	local icon
	-- 	-- if(i==endIndex - 3)then
	-- 	if (i==1) then
	-- 		icon=CCSprite:createWithSpriteFrameName(buffEffectCfg[100].icon)
	-- 	-- elseif(i==endIndex - 2)then
	-- 	elseif (i==2) then
	-- 		icon=CCSprite:createWithSpriteFrameName(buffEffectCfg[108].icon)
	-- 	-- elseif(i==endIndex - 1)then
	-- 	elseif (i==3) then
	-- 		icon=CCSprite:createWithSpriteFrameName(buffEffectCfg[201].icon)
	-- 	-- elseif(i==endIndex)then
	-- 	elseif (i==4) then
	-- 		icon=CCSprite:createWithSpriteFrameName(buffEffectCfg[202].icon)
	-- 	elseif (i==5) then
	-- 		icon=CCSprite:createWithSpriteFrameName("accessoryUpgrade_icon.png")
	-- 	elseif (i==6) then
	-- 		icon=CCSprite:createWithSpriteFrameName("accessorySmelt_icon.png")
	-- 	elseif (i==7) then
	-- 		icon=CCSprite:createWithSpriteFrameName("accessoryPurify_icon.png")
	-- 	elseif (i==8) then
	-- 		icon=CCSprite:createWithSpriteFrameName("accessoryTech_icon.png")
	-- 	end
	-- 	local posX,posY
	-- 	if(i%2==0)then
	-- 		posX=G_VisibleSizeWidth/2 + 5
	-- 		posY=startY - unitHeight*i/2 + unitHeight/2
	-- 	else
	-- 		posX=30
	-- 		posY=startY - unitHeight*(i+1)/2 + unitHeight/2
	-- 	end
	-- 	icon:setScale(70/icon:getContentSize().width)
	-- 	icon:setAnchorPoint(ccp(0,0.5))
	-- 	icon:setPosition(posX,posY)
	-- 	self.bgLayer:addChild(icon)
	-- 	local lb
	-- 	if(i>0 and i<5)then
	-- 		local attIndex=i -- (endIndex - 4)
	-- 		if(accessoryCfg.attEffect[attIndex]==1)then
	-- 			lb=GetTTFLabelWrap(getlocal("accessory_attAdd_"..attIndex,{attAdd[attIndex].."%%"}),strSize2,CCSizeMake(G_VisibleSizeWidth-450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	-- 		else
	-- 			lb=GetTTFLabelWrap(getlocal("accessory_attAdd_"..attIndex,{attAdd[attIndex]}),strSize2,CCSizeMake(G_VisibleSizeWidth-450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	-- 		end
	-- 	elseif(i==5)then
	-- 		lb=GetTTFLabelWrap(getlocal("accessory_lv",{self.data.lv}),strSize2,CCSizeMake(G_VisibleSizeWidth-450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	-- 	elseif(i==6)then
	-- 		lb=GetTTFLabelWrap(getlocal("accessory_rank",{self.data.rank}),strSize2,CCSizeMake(G_VisibleSizeWidth-450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	-- 	elseif(i==7)then
	-- 		lb=GetTTFLabelWrap(getlocal("accessory_purifyAdd",{SizeOfTable(self:getPurifyExtraAtt())}),strSize2,CCSizeMake(G_VisibleSizeWidth-450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	-- 	elseif(i==8)then
	-- 		lb=GetTTFLabelWrap(getlocal("accessory_techPoint",{self.data:getTechSkillPointByIDAndLv()}),strSize2,CCSizeMake(G_VisibleSizeWidth-450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	-- 	end
	-- 	lb:setTag(200 + i)
	-- 	lb:setAnchorPoint(ccp(0,0.5))
	-- 	lb:setPosition(posX + 80,posY)
	-- 	self.bgLayer:addChild(lb)
	-- end
end

function accessoryOperateDialog:getPurifyExtraAtt()
	local totalBonus={}
	local succinct=self.data:getSuccinct()
	local refineId=self.data:getConfigData("refineId")
	if(refineId and refineId>0)then
		local bounsAtt = succinctCfg.bounsAtt[refineId]
		for i=1,4 do
			local flag=false
			for k,v in pairs(bounsAtt[i][1]) do
				if(i==2)then
					if(succinct[1]>=v)then
						flag=true
					end
				elseif(i==1)then
					if(succinct[2]>=v)then
						flag=true
					end
				else
					if(succinct[i]>=v)then
						flag=true
					end
				end
			end
			if(flag)then
				for k,v in pairs(bounsAtt[i][2]) do
					if(totalBonus[k])then
						totalBonus[k]=totalBonus[k] + v
					else
						totalBonus[k]=v
					end
				end
			end
		end
	end
	return totalBonus
end

function accessoryOperateDialog:refresh()
	if(self.isCloseing)then
		do return end
	end
	self.data=accessoryVoApi:getAccessoryByPart(self.tankID,self.partID)
	if(self.data==nil)then
		do return end
	end
	self.needRefresh=false
	self:refreshUp()
	local attAdd=self.data:getAttWithSuccinct()
	local endIndex
	if(base.accessoryTech==1)then
		endIndex=8
	elseif(base.succinct==1)then
		endIndex=7
	else
		endIndex=6
	end
	for i=1,endIndex do
		local lb=tolua.cast(self.bgLayer:getChildByTag(200 + i),"CCLabelTTF")
		local lbColor
		if(lb)then
			if(i>endIndex - 4)then
				local attIndex=i - (endIndex - 4)
				if(accessoryCfg.attEffect[attIndex]==1)then
					lb:setString("+"..attAdd[attIndex].."%")
				else
					lb:setString("+"..attAdd[attIndex])
				end
				if attAdd[attIndex] > 0 then
					lb:setColor(G_ColorGreenLine)
				else
					lb:setColor(G_ColorWhite)
				end
			elseif(i==1)then
				lb:setString(getlocal("accessory_lv",{self.data.lv}))
			elseif(i==2)then
				lb:setString(getlocal("accessory_rank",{self.data.rank}))
			elseif(i==3)then
				lb:setString(getlocal("accessory_purifyAdd",{SizeOfTable(self:getPurifyExtraAtt())}))
			elseif(i==4)then
				lb:setString(getlocal("accessory_techPoint",{self.data:getTechSkillPointByIDAndLv()}))
			end
		end
	end
	local gsLb=tolua.cast(self.bgLayer:getChildByTag(101),"CCLabelTTF")
	if(gsLb)then
		gsLb:setString(getlocal("accessory_gsAdd",{self.data:getGS() + self.data:getGsAdd()}))
	end
end

function accessoryOperateDialog:takeOff()
	if(self.data==nil)then
		do return end
	end
	if(self.data.bind==1)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage9042"),30)
		do return end
	end
	if(accessoryVoApi:getABagLeftGrid()<=0)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bag_full"),30)
		do return end
	end
	local function callback()
		self:close()
	end
	accessoryVoApi:takeOff(self.tankID,self.partID,callback)
end

function accessoryOperateDialog:dispose()
	eventDispatcher:removeEventListener("accessory.data.refresh",self.refreshListener)
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/accessoryOperateBg.jpg")
	self.btnTb=nil
	self.isShow=nil
	self.needRefresh=nil
	eventDispatcher:dispatchEvent("accessory.dialog.closeOperate")
end