acPjjnhDrawDialog=smallDialog:new()

function acPjjnhDrawDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acPjjnhDrawDialog:init(isTouch,isuseami,layerNum, drawFun)
	local function touchDialog()
        
    end
    local rect = CCRect(0, 0, 400, 350)
    local capInSet = CCRect(130, 50, 1, 1)
	local capInSet1 = CCRect(10, 10, 1, 1)

	self.layerNum=layerNum
	self.isTouch=istouch
    self.isUseAmi=isuseami
    self.drawFun=drawFun

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",capInSet,touchDialog)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(500,300)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local spPic="pjjnh_friendBtn.png"
	local desStr=getlocal("activity_pjjnh_small_des2")

	local spBg=CCSprite:createWithSpriteFrameName("accessoryMetalBg.png")
	spBg:setPosition(80,dialogBg:getContentSize().height - 100)
	dialogBg:addChild(spBg)

	local sp = CCSprite:createWithSpriteFrameName(spPic)
	spBg:addChild(sp)
	sp:setScale(88/sp:getContentSize().width)
	sp:setPosition(spBg:getContentSize().width/2,spBg:getContentSize().height/2)

	local libaoNum=acPjjnhVoApi:getAcVo().pool2Rate
	if(libaoNum>1) then
		local discountValue = GetBMLabel('*'..libaoNum,G_FontAlliance)
		discountValue:setScale(0.3)
		discountValue:setAnchorPoint(ccp(0.5,0.5))
		discountValue:setPosition(spBg:getContentSize().width/2+25,spBg:getContentSize().height/2-15)
		spBg:addChild(discountValue,4)
	end

	local desName=GetTTFLabelWrap(desStr,25,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    desName:setPosition(140,dialogBg:getContentSize().height - 100)
    desName:setAnchorPoint(ccp(0,0.5));
    dialogBg:addChild(desName,2)
    desName:setColor(G_ColorYellowPro)

    local function drawClk(fn,data)
		PlayEffect(audioCfg.mouseClick)
        self:close()
        self.drawFun(fn,data)
	end

    local btnItem1=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",drawClk,1,getlocal("activation"),25)
	btnItem1:setAnchorPoint(ccp(0.5,0))
	self.btnItem1=btnItem1
	local btn1=CCMenu:createWithItem(btnItem1);
	btn1:setTouchPriority(-(self.layerNum-1)*20-4);
	btn1:setPosition(ccp(350,50))
	dialogBg:addChild(btn1)

	local goldIconAddH=18
	local cost1=acPjjnhVoApi:getCostByType(1)
	local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
	goldIcon1:setAnchorPoint(ccp(0,0.5))
	goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
	btnItem1:addChild(goldIcon1)

	local costLb1 = GetTTFLabel(cost1, 25)
	costLb1:setAnchorPoint(ccp(1,0.5))
	costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
	btnItem1:addChild(costLb1)
	self.costLb1=costLb1

	local freeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",drawClk,3,getlocal("activity_equipSearch_free_btn"),25)
	freeItem:setAnchorPoint(ccp(0.5,0))
	self.freeItem=freeItem
	local freeBtn=CCMenu:createWithItem(freeItem);
	freeBtn:setTouchPriority(-(self.layerNum-1)*20-4);
	freeBtn:setPosition(ccp(350,50))
	dialogBg:addChild(freeBtn)

	local function nilFunc()
		PlayEffect(audioCfg.mouseClick)
        self:close()
	end

	local getItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",nilFunc,1,getlocal("cancel"),25)
	getItem:setAnchorPoint(ccp(0.5,0))
	local getBtn=CCMenu:createWithItem(getItem);
	getBtn:setTouchPriority(-(self.layerNum-1)*20-2);
	getBtn:setPosition(ccp(150, 50))
	dialogBg:addChild(getBtn)
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-3)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self:checkCost()
	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer

end

function acPjjnhDrawDialog:checkCost()
	local goldNum1=acPjjnhVoApi:getCostByType(1)
	local goldNum2=acPjjnhVoApi:getCostByType(2)
	local haveCost = playerVoApi:getGems()
	if acPjjnhVoApi:canReward()==true then
		if self.freeItem then
			self.freeItem:setVisible(true)
			self.freeItem:setEnabled(true)
		end
		if self.btnItem1 then
			self.btnItem1:setEnabled(false)
			self.btnItem1:setVisible(false)
		end
	else
		if self.freeItem then
			self.freeItem:setEnabled(false)
			self.freeItem:setVisible(false)
		end
		
		if self.btnItem1 then
			self.btnItem1:setEnabled(true)
			self.btnItem1:setVisible(true)
		end

		if self.costLb1 then
			if goldNum1>haveCost then
				self.costLb1:setColor(G_ColorRed)
			else
				self.costLb1:setColor(G_ColorWhite)
			end
		end
		
	end

	if self.costLb2 then
		if goldNum2<=haveCost then
			self.costLb2:setColor(G_ColorWhite)
		else
			self.costLb2:setColor(G_ColorRed)
		end
	end
	
end
