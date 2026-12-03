acQshyRewardDialog=smallDialog:new()

function acQshyRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acQshyRewardDialog:init(layerNum,dialogSize,confirmCallback)
	local strHeight2 = G_getLS(40,25)
	self.layerNum=layerNum

	self.isTouch=true
    self.isUseAmi=true

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local vo=acQshyVoApi:getAcVo()
	self.bgTb={}
	self.six=1
	local function showRewardFun(a,b,tag)
		self.six=tag
		
		for k,v in pairs(self.bgTb) do
			v:setVisible(false)
		end
		self.bgTb[tag]:setVisible(true)
	end

	for i=1,4 do
		self.bgTb[i]=G_addSp(self.bgLayer, ccp(35+(i-1)*133, 220), "ac_qshy_select.png", {scale=1.38, anchorCcp=ccp(0,0.5)})
		self.bgTb[i]:setVisible(i==1)
		G_addSp(self.bgLayer, ccp(50+(i-1)*133, 220), "blueBg.png", {anchorCcp=ccp(0,0.5)})
		
		local awardDescStr = getlocal("ac_qshy_lb"..(4+i))
		local awardPicStr = "qshy_icon"..i..".png"
		if vo.version and vo.version >= 2 then
			awardDescStr = getlocal("ac_qshy_lb"..(4+i).."_v"..vo.version)
			awardPicStr = "qshy_icon"..vo.acCfg.giftType[i]..".png"
		end
		G_addSp(self.bgLayer, ccp(50+(i-1)*133, 220), awardPicStr, {layerNum=self.layerNum+1, touchNum=5, callFun=showRewardFun, anchorCcp=ccp(0,0.5), tag=i})
		G_addWrapLb(self.bgLayer, ccp(50+(i-1)*133-15, 220-80), awardDescStr, G_getLS(20,16), 130, {anchorCcp=ccp(0,0.5), lbType="center"})
	end

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    local titleLb=GetTTFLabelWrap(getlocal("ac_qshy_lb4"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-200))
	dialogBg:addChild(bottomBg)


	--确定
    local function sureHandler()
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)
		if(confirmCallback)then
			confirmCallback(self.six)
		end
        self:close()
    end
    local str = getlocal("confirm")
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,str,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.25,65))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)

    
    local function sureHandler()
        self:close()
    end
    local str = getlocal("cancel")
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,str,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.75,65))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self:show()


	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function acQshyRewardDialog:dispose()
end