--配件突破tips面板
accessoryEvolutionTipsDialog=smallDialog:new()

function accessoryEvolutionTipsDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogWidth=540
	nc.dialogHeight=420
	return nc
end

function accessoryEvolutionTipsDialog:init(layerNum,subTitle,content)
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
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-12,self.dialogHeight-closeBtnItem:getContentSize().height-10))
	dialogBg:addChild(self.closeBtn)
	
	local titleLb=GetTTFLabel(getlocal("dialog_title_prompt"),22)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-titleLb:getContentSize().height))
	dialogBg:addChild(titleLb,1)

	local conBkg=G_addScale9Sp(dialogBg, ccp(10, 110), "newUI_bkg6.png", CCRect(15, 15, 1, 1), CCSizeMake(self.dialogWidth - 20, self.dialogHeight-180), {anchorCcp=ccp(0, 0), childNum=1})

	local contentLb=GetTTFLabelWrap(content,22,CCSizeMake(G_getW(conBkg)-10,G_getH(conBkg)-10),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	contentLb:setAnchorPoint(ccp(0, 0))
	contentLb:setPosition(5,5)
	conBkg:addChild(contentLb)
	contentLb:setColor(G_ColorYellowPro)

	local dataKey="accessoryEvolutionTips@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	local function onClick( ... )
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		
		if self.isNoticeSp then
			if self.isNoticeSp:isVisible()==true then
				self.isNoticeSp:setVisible(false)
				CCUserDefault:sharedUserDefault():setIntegerForKey(dataKey,0)
		        CCUserDefault:sharedUserDefault():flush()
			else
				self.isNoticeSp:setVisible(true)
				CCUserDefault:sharedUserDefault():setIntegerForKey(dataKey,1)
		        CCUserDefault:sharedUserDefault():flush()
			end
		end
	end
	local isNoticeBg=LuaCCSprite:createWithSpriteFrameName("newUI_select2.png",onClick)
    isNoticeBg:setTouchPriority(-(self.layerNum-1)*20-4)
    isNoticeBg:setPosition(ccp(170,60))
    dialogBg:addChild(isNoticeBg,2)
    self.isNoticeSp=CCSprite:createWithSpriteFrameName("newUI_select1.png")
    self.isNoticeSp:setPosition(ccp(170,60))
    dialogBg:addChild(self.isNoticeSp,3)
    local localData=CCUserDefault:sharedUserDefault():getIntegerForKey(dataKey)
    if localData==1 then
    	self.isNoticeSp:setVisible(true)
	else
		self.isNoticeSp:setVisible(false)
	end
	local isNoticeLb=GetTTFLabelWrap(getlocal("accessory_evolution_not_notice"),22,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	isNoticeLb:setAnchorPoint(ccp(0,0.5))
	isNoticeLb:setPosition(ccp(170+isNoticeBg:getContentSize().width/2+15,60))
	dialogBg:addChild(isNoticeLb,3)


	-- local function sureHandler()
 --        if G_checkClickEnable()==false then
 --            do
 --                return
 --            end
 --        else
 --            base.setWaitTime=G_getCurDeviceMillTime()
 --        end
 --        PlayEffect(audioCfg.mouseClick)
 --        self:close()
 --    end
 --    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("ok"),25)
 --    local sureMenu=CCMenu:createWithItem(sureItem)
 --    sureMenu:setPosition(ccp(self.dialogWidth/2,60))
 --    sureMenu:setTouchPriority(-(layerNum-1)*20-5)
 --    self.bgLayer:addChild(sureMenu)


	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)


	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function accessoryEvolutionTipsDialog:dispose()
	self.isNoticeSp=nil
end