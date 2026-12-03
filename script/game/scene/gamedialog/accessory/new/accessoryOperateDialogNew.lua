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
	nc.startPosY = G_VisibleSizeHeight - 95
	return nc
end

function accessoryOperateDialog:resetTab()
	self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight - 105))
	self.panelLineBg:setAnchorPoint(ccp(0,0))
	self.panelLineBg:setPosition(ccp(20,15))
	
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

	local diffY = 465
	if G_isIphone5()==true or G_isIphoneX() == true then
		local scale=(G_VisibleSizeWidth - 44)/operateBg:getContentSize().width
		operateBg:setScale(scale)
		operateBg:setPosition(G_VisibleSizeWidth/2,self.startPosY)
	else
		local scaleX=(G_VisibleSizeWidth - 44)/operateBg:getContentSize().width
		operateBg:setScaleX(scaleX)
		operateBg:setScaleY(0.8)
		operateBg:setPosition(G_VisibleSizeWidth/2,self.startPosY)
		diffY = 425
	end
	self.bgLayer:addChild(operateBg)
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	self:refreshUp()

	-- 配件强度
	local gsLb=GetTTFLabelWrap(getlocal("accessory_gsAdd",{self.data:getGS() + self.data:getGsAdd()}),G_getLS(22,18),CCSizeMake(G_VisibleSizeWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
	gsLb:setTag(101)
	gsLb:setPosition(G_VisibleSizeWidth/2,self.startPosY - diffY)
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
	if G_isIphone5()==true or G_isIphoneX() == true then
		self.accessoryIcon:setPosition(G_VisibleSizeWidth/2,self.startPosY - 220)
	else
		self.accessoryIcon:setPosition(G_VisibleSizeWidth/2,self.startPosY - 190)
	end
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
		self.accessoryLb=GetTTFLabelWrap(getlocal(self.data:getConfigData("name"))..bindStr,G_getLS(25,18),CCSizeMake(self.accessoryIcon:getContentSize().width+40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
		self.accessoryLb:setAnchorPoint(ccp(0.5,1))
		self.accessoryLb:setPosition(G_VisibleSizeWidth/2,self.accessoryIcon:getPositionY() - 65)
		self.bgLayer:addChild(self.accessoryLb)
	else
		self.accessoryLb:setString(getlocal(self.data:getConfigData("name"))..bindStr)
	end

	local fontSize = G_getLS(25,18)
	local bgWidth = 20
	local bgHeight = 5
	local nameWidth = 20
	-- if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
	-- 	bgWidth = 10
	-- 	bgHeight = 5
	-- end

	local btnScale = 0.9
	if G_isIphone5()==false and G_isIphoneX() == false then
		btnScale = 0.75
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
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryUpgrade.png")
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(btnScale-0.1)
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
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessorySmelt.png")
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(btnScale-0.1)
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
		if accessoryVoApi:checkCanEvolution(self.data) == true then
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
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryEvolution.png")
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(btnScale-0.1)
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
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryPurify.png")
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(btnScale-0.1)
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
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryBind.png")
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(btnScale-0.1)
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
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryTech.png")
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(btnScale-0.1)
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
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp1:addChild(tmpIcon)
	sp1:setOpacity(0)
	local sp2=CCSprite:createWithSpriteFrameName("blueBg.png")
	local tmpIcon=CCSprite:createWithSpriteFrameName("accessoryTakeOff.png")
	tmpIcon:setScale(btnScale)
	tmpIcon:setPosition(50,50)
	sp2:addChild(tmpIcon)
	sp2:setScale(btnScale-0.1)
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

	-- 卸下按钮上面的红点（有可替换的更高品质的配件是显示）
	local hasBetterFlag = accessoryVoApi:getLocalBuildBubbleFlag(1, self.tankID, self.partID)
	local canChangeTip = G_addSp(takeOffItem, ccp(G_getW(takeOffItem), G_getH(takeOffItem)), "NumBg.png", {anchorCcp=ccp(1, 1), childNum=1, scale=1})
	canChangeTip:setVisible(hasBetterFlag)

	self.btnTb={{upgradeBtn,upgradeBg},{smeltBtn,smeltBg}}
	-- 配件突破开关，只开启突破的话，只能由紫色突破到橙色
	if base.accessoryEvolutionSwitch==1 then
		if self.data:getConfigData("quality")==3 then
			table.insert(self.btnTb,{evolutionBtn,evolutionBg})
		elseif base.accessoryBind == 1 then
            if self.data:getConfigData("quality")<3 then
            	-- 开启了绑定之后，低级配件都可以突破到高级配件
                table.insert(self.btnTb,{evolutionBtn,evolutionBg})
			elseif accessoryVoApi:checkCanEvolution(self.data) == true then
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
	local btnDiffY = 0
	if G_isIphone5()==false and G_isIphoneX() == false then
		btnDiffY = 30
	end
	if(count==2)then
		posTb={ccp(500,self.startPosY - 220),ccp(140,self.startPosY - 220)}
	elseif(count==3)then
		posTb={ccp(320,self.startPosY - 60),ccp(450,self.startPosY - 300),ccp(190,self.startPosY - 300)}
	elseif(count==4)then
		posTb={ccp(190,self.startPosY - 110),ccp(450,self.startPosY - 110),ccp(450,self.startPosY - 330),ccp(190,self.startPosY - 330)}
	elseif(count==5)then
		if G_isIphone5()==true or G_isIphoneX() == true then
			posTb={ccp(320,self.startPosY - 60),ccp(490,self.startPosY - 180),ccp(440,self.startPosY - 330),ccp(200,self.startPosY - 330),ccp(150,self.startPosY - 180)}
		else
			posTb={ccp(320,self.startPosY - 70),ccp(490,self.startPosY - 180),ccp(440,self.startPosY - 330),ccp(200,self.startPosY - 330),ccp(150,self.startPosY - 180)}
		end
	else
		if G_isIphone5()==true or G_isIphoneX() == true then
			posTb={ccp(220,self.startPosY - 80),ccp(420,self.startPosY - 80),ccp(500,self.startPosY - 220),ccp(420,self.startPosY - 360),ccp(220,self.startPosY - 360),ccp(140,self.startPosY - 220)}
		else
			posTb={ccp(220,self.startPosY - 80),ccp(420,self.startPosY - 80),ccp(500,self.startPosY - 220),ccp(420,self.startPosY - 350),ccp(220,self.startPosY - 350),ccp(140,self.startPosY - 220)}
		end
	end
	for k,pos in pairs(posTb) do
		self.btnTb[k][1]:setTouchPriority(-(self.layerNum-1)*20-2)
		self.btnTb[k][1]:setPosition(pos.x,pos.y+btnDiffY)
		self.btnTb[k][2]:setPosition(pos.x,pos.y - 65+btnDiffY)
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

	local startY=self.startPosY - G_is5x(510, 440)

	-- 受别人分享等级和改造
	if reactorVoApi:isOpen() == true then
		
		local shareStatus = reactorVoApi:checkAccShareStatus(self.tankID, self.partID)
		local posX = 40
		startY = startY - 5
		
		for shareType = 1, 2 do

			local upgradeStr, upgradeColor = nil, nil
            local upgradeUnlock, unlockLv = reactorVoApi:checkAccIdxShare(shareType, self.partID)
            if upgradeUnlock == true then
                upgradeStr = getlocal("reactor_shareStatus"..shareStatus)
                upgradeColor = G_ColorWhite
                if shareStatus > 0 then
	                upgradeColor = shareStatus == 1 and G_PropertyColor18 or G_PropertyColor24
	            end
            else
                upgradeStr = getlocal("reactor_sharePrompt1", {G_LV()..unlockLv})
                upgradeColor = G_PropertyColor22
            end
            local upgradeShareLb = GetTTFLabel(getlocal("reactor_shareType"..shareType, {""}), G_getLS(G_t5, 16))
            upgradeShareLb:setAnchorPoint(ccp(0, 1))
            upgradeShareLb:setPosition(posX, startY)
            self.bgLayer:addChild(upgradeShareLb)

            local upgradeShareLb1 = GetTTFLabel(upgradeStr, G_getLS(20, 16))
            upgradeShareLb1:setAnchorPoint(ccp(0, 0.5))
            upgradeShareLb1:setPosition(upgradeShareLb:getPositionX()+upgradeShareLb:getContentSize().width, upgradeShareLb:getPositionY()-upgradeShareLb:getContentSize().height/2)
            upgradeShareLb1:setColor(upgradeColor)
            self.bgLayer:addChild(upgradeShareLb1)
            
            startY = startY - upgradeShareLb:getContentSize().height - 15

		end
	end

	local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	lineSp:setScaleX((G_VisibleSizeWidth - 50)/lineSp:getContentSize().width)
	lineSp:setPosition(ccp(G_VisibleSizeWidth/2,startY))
	self.bgLayer:addChild(lineSp)

	startY = startY - 10

	local strSize2 = G_getLS(G_t5, 16)
	local attAdd=self.data:getAttWithSuccinct()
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
	if G_isIphone5()==false and G_isIphoneX() == false then
		linePanelHeight = linePanelHeight - 10
	end

	local linePanelSp = CCSprite:createWithSpriteFrameName("battle_result_line.png")
    linePanelSp:setScaleX((G_VisibleSizeWidth - 50)/linePanelSp:getContentSize().width)
    linePanelSp:setPosition(self.bgLayer:getContentSize().width/2,startY-linePanelHeight-5)
    self.bgLayer:addChild(linePanelSp)

	-- 操作等级
	for i=1,endIndex-4 do 
		local lb
	    local icon
		if (i==1) then
			icon=CCSprite:createWithSpriteFrameName("accessoryUpgrade_icon.png")
			lb=GetTTFLabel(getlocal("accessory_lv",{self.data.lv}),strSize2)
		elseif (i==2) then
			icon=CCSprite:createWithSpriteFrameName("accessorySmelt_icon.png")
			lb=GetTTFLabel(getlocal("accessory_rank",{self.data.rank}),strSize2)
		elseif (i==3) then
			icon=CCSprite:createWithSpriteFrameName("accessoryPurify_icon.png")
			lb=GetTTFLabel(getlocal("accessory_purifyAdd",{SizeOfTable(self:getPurifyExtraAtt())}),strSize2)
		elseif (i==4) then
			icon=CCSprite:createWithSpriteFrameName("accessoryTech_icon.png")
			lb=GetTTFLabel(getlocal("accessory_techPoint",{self.data:getTechSkillPointByIDAndLv()}),strSize2)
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

		if reactorVoApi:isOpen() == true and reactorVoApi:checkAccShareStatus(self.tankID, self.partID) == 2 then
			if i < 3 then
				local lv = (i == 1) and self.data.lv or self.data.rank
				local shareLv = reactorVoApi:getLvByAccData(self.tankID, self.partID, i, lv)
		    	if shareLv and shareLv ~= lv then
		    		local shareLvLb = GetTTFLabel(getlocal("ac_zjdz_lab5", {shareLv}), strSize2)
		    		shareLvLb:setAnchorPoint(ccp(0, 0.5))
					shareLvLb:setPosition(lb:getPositionX()+lb:getContentSize().width+10,posY)
					shareLvLb:setColor(G_PropertyColor24)
					self.bgLayer:addChild(shareLvLb)
				end
			end
		end
	end

	startY = startY - linePanelHeight - 20

	local iCount = 0
	local reactorNewAtt = nil
	if reactorVoApi:isOpen() == true and reactorVoApi:checkAccShareStatus(self.tankID, self.partID) == 2 then
		local reactorNewVo = G_clone(self.data)
		reactorNewVo.lv = reactorVoApi:getLvByAccData(self.tankID, self.partID, 1, reactorNewVo.lv) or reactorNewVo.lv
		reactorNewVo.rank = reactorVoApi:getLvByAccData(self.tankID, self.partID, 2, reactorNewVo.rank) or reactorNewVo.rank
		reactorNewAtt = reactorNewVo:getAttWithSuccinct()
	end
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
			posY=startY - (unitHeight + 10)*iCount/2 + unitHeight/2
		else
			posX=30
			posY=startY - (unitHeight + 10)*(iCount+1)/2 + unitHeight/2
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

		if reactorNewAtt and reactorNewAtt[attIndex] then

			local lbStr1
			if(accessoryCfg.attEffect[attIndex]==1)then
				lbStr1 = reactorNewAtt[attIndex].."%%"
			else
				lbStr1 = reactorNewAtt[attIndex]
			end

			local lb1 = GetTTFLabel(getlocal("ac_zjdz_lab5", {lbStr1}),strSize2)
			-- lb:setTag(200 + i)
			lb1:setAnchorPoint(ccp(0,0.5))
			lb1:setPosition(lb:getPositionX()+lb:getContentSize().width+10,lb:getPositionY()-lb:getContentSize().height/2)
			lb1:setColor(G_PropertyColor24)
			self.bgLayer:addChild(lb1)
		end
	end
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