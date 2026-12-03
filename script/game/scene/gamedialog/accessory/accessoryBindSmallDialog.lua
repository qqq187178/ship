--配件绑定的小面板
accessoryBindSmallDialog=smallDialog:new()

function accessoryBindSmallDialog:new(tankID,partID)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogWidth=540
	nc.dialogHeight=550
	nc.tankID=tankID
	nc.partID=partID
	nc.data=accessoryVoApi:getAccessoryByPart(tankID,partID)
	return nc
end

function accessoryBindSmallDialog:init(layerNum)
	self.isTouch=nil
	self.layerNum=layerNum
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,1,1),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	local function close()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
	local closeBtn = CCMenu:createWithItem(closeBtnItem)
	closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-12,self.dialogHeight-closeBtnItem:getContentSize().height-10))
	dialogBg:addChild(closeBtn)
	
	local titleLb=GetTTFLabel(getlocal("bindText"),22)
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 20))
	dialogBg:addChild(titleLb,1)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self:initContent()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function accessoryBindSmallDialog:initContent()
	local topBkg=G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=1})

	local iconBg=CCSprite:createWithSpriteFrameName("accessoryRoundBg.png")
	iconBg:setPosition(G_getW(topBkg)*0.5,G_getH(topBkg)-90)
	topBkg:addChild(iconBg)
	local icon=accessoryVoApi:getAccessoryIconNew(self.data.type,70,100)
	icon:setPosition(G_getW(topBkg)*0.5,G_getH(topBkg)-90)
	topBkg:addChild(icon)
	local nameLb=GetTTFLabelWrap(getlocal(self.data:getConfigData("name")),22,CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	nameLb:setAnchorPoint(ccp(0.5,1))
	nameLb:setPosition(G_getW(icon)*0.5, -20)
	icon:addChild(nameLb)

	local quality=accessoryCfg.aCfg[self.data.type]["quality"]
	nameLb:setColor(G_ColorAiTb[quality])

	local sp1=G_addScale9Sp(self.bgLayer, ccp(10,self.dialogHeight-260), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-20, 120), {anchorCcp=ccp(0,1), childNum=1} )
    local sp2=G_addSp(sp1, ccp(G_getW(sp1)*0.5,G_getH(sp1)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), getlocal("accessory_attChange"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

	
	local bindAtt=self.data:getBindAtt()
	local attTb=self.data:getAttWithSuccinct()
	local attEffectTb=accessoryCfg.attEffect
	local attStrTb={}
	local sy=G_getH(sp1)-50
	for k,v in pairs(bindAtt) do
		local effectStr
		if(attEffectTb[k]==1)then
			effectStr=string.format("%.2f",attTb[k]).."%%"
		else
			effectStr=attTb[k]
		end
		local attStr=getlocal("accessory_attAdd_"..k,{effectStr})
		local attLb=GetTTFLabel(attStr,22)
		attLb:setAnchorPoint(ccp(0,0.5))
		attLb:setPosition(100, sy)
		sp1:addChild(attLb)

		if(attEffectTb[k]==1)then
			effectStr=string.format("%.2f",v).."%"
		else
			effectStr=v
		end
		local attUp=GetTTFLabel("  ↑ +"..effectStr,22)
		attUp:setColor(G_ColorEquipGreen)
		attUp:setAnchorPoint(ccp(0,0.5))
		attUp:setPosition(G_getPx(attLb)+G_getW(attLb),sy)
		sp1:addChild(attUp)

		sy=sy-35
	end

	local warningLb=GetTTFLabelWrap(getlocal("backstage9042"),G_getLS(22,18),CCSizeMake(self.dialogWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	warningLb:setColor(G_ColorRed)
	warningLb:setAnchorPoint(ccp(0.5,1))
	warningLb:setPosition(self.dialogWidth/2,150)
	self.bgLayer:addChild(warningLb)

	local goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
	goldSp:setPosition(self.dialogWidth/2-2,100)
	goldSp:setAnchorPoint(ccp(1,0.5))
	self.bgLayer:addChild(goldSp)
	local goldLb=GetTTFLabel(accessoryCfg.bandGems,22)
	if(playerVoApi:getGems()<accessoryCfg.bandGems)then
		goldLb:setColor(G_ColorRed)
	end
	goldLb:setPosition(self.dialogWidth/2+2,100)
	goldLb:setAnchorPoint(ccp(0,0.5))
	self.bgLayer:addChild(goldLb)
	local function onBind()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:bind()
	end
	local bindItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onBind,nil,getlocal("bindText"),22)
	local bindBtn=CCMenu:createWithItem(bindItem)
	bindBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	bindBtn:setPosition(self.dialogWidth/2,60)
	self.bgLayer:addChild(bindBtn)
end

function accessoryBindSmallDialog:bind()
	local canBind=accessoryVoApi:checkCanBind(self.tankID,self.partID)
	if(canBind==3)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage9041"),30)
		do return end
	end
	if(playerVoApi:getGems()>=accessoryCfg.bandGems)then
		local function callback()
			playerVoApi:setGems(playerVoApi:getGems() - accessoryCfg.bandGems)
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
			self:close()
		end
		local function onConfirm()
			accessoryVoApi:bind(self.tankID,self.partID,callback)
		end
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("backstage9042")..getlocal("continue_confirm"),nil,self.layerNum+1)
	else
		GemsNotEnoughDialog(nil,nil,accessoryCfg.bandGems - playerVoApi:getGems(),self.layerNum + 1,accessoryCfg.bandGems)
	end
end