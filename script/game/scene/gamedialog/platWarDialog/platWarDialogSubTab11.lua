platWarDialogSubTab11={}
function platWarDialogSubTab11:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.layerList={}
	self.pageList={}

	spriteController:addPlist("public/warDirector/warDirectorImage.plist")
    spriteController:addTexture("public/warDirector/warDirectorImage.pvr.ccz")

    spriteController:addPlist("public/platWar/platWarActionImage1.plist")
    spriteController:addTexture("public/platWar/platWarActionImage1.pvr.ccz")

    spriteController:addPlist("public/platWar/platWarActionImage2.plist")
    spriteController:addTexture("public/platWar/platWarActionImage2.pvr.ccz")
	return nc
end

function platWarDialogSubTab11:init(layerNum,parent)
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self:initPage()
	return self.bgLayer
end

function platWarDialogSubTab11:initPage()

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_index.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 155)
    self.bgLayer:addChild(jpgBgSp,-1)

    self:initAction()

    local bottomBlackBg = LuaCCScale9Sprite:createWithSpriteFrameName("platWar_black.png", CCRect(2, 2, 2, 2), function()end)
    bottomBlackBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    bottomBlackBg:setAnchorPoint(ccp(0.5, 1))
    bottomBlackBg:setPosition(G_VisibleSizeWidth / 2, jpgBgSp:getPositionY() - jpgBgSp:getContentSize().height)
    self.bgLayer:addChild(bottomBlackBg, -1)

	require "luascript/script/game/scene/gamedialog/platWarDialog/platWarDialogPageSign"
	require "luascript/script/game/scene/gamedialog/platWarDialog/platWarDialogPageBattle"

	local posY = G_VisibleSizeHeight - 240

	local function onPage()
		if(self.curPage==1)then
			self:switchLayer(2)
		else
			self:switchLayer(1)
		end
	end
	self.leftItem=GetButtonItem("platWar_arrow.png","platWar_arrow.png","platWar_arrow.png",onPage,11,nil,nil)
	self.leftItem:setScale(1.3)
	self.leftItem:setPosition(G_VisibleSizeWidth/2 - 100,posY)

	local rightItem=GetButtonItem("platWar_arrow.png","platWar_arrow.png","platWar_arrow.png",onPage,11,nil,nil)
	rightItem:setRotation(180)
	rightItem:setScale(1.3)
	rightItem:setPosition(G_VisibleSizeWidth/2 + 100,posY)

	-- local function showChatDialog()
	-- 	platWarVoApi:showPlatChatDialog(self.layerNum + 1)
	-- end
	-- local chatItem = GetButtonItem("blueBg.png", "blueBg.png", "blueBg.png", showChatDialog, 12)
	-- chatItem:setPosition(50, posY)

	local operateBtn=CCMenu:createWithItem(rightItem)
	operateBtn:addChild(self.leftItem)
	-- operateBtn:addChild(chatItem)
	operateBtn:setTouchPriority(-(self.layerNum-1)*20-9)
	operateBtn:setPosition(0,0)
	self.bgLayer:addChild(operateBtn,2)
    
    local arrowBg = CCSprite:createWithSpriteFrameName("platWar_headerBg.png")
    arrowBg:setPosition(G_VisibleSizeWidth/2, posY)
    self.bgLayer:addChild(arrowBg, -1)

	local function requestCallBack()
        local pageSign=platWarDialogPageSign:new()
		local layerSign=pageSign:init(self.layerNum,self.parent)
		self.bgLayer:addChild(layerSign)

		local pageBattle=platWarDialogPageBattle:new()
		local layerBattle=pageBattle:init(self.layerNum)
		self.bgLayer:addChild(layerBattle)

		if platWarVoApi:checkStatus() >= 20 then
			self.pageList={pageBattle,pageSign}
			self.layerList={layerBattle,layerSign}
		else
			self.pageList={pageSign,pageBattle}
			self.layerList={layerSign,layerBattle}
		end
		self:switchLayer(1)
    end
    platWarVoApi:requestMomentum(requestCallBack)
end

function platWarDialogSubTab11:initAction()

	for k = 1, 2 do

		local boatSp = CCSprite:createWithSpriteFrameName("platWar_boat"..k..".png")
		boatSp:setAnchorPoint(ccp(0.5, 0))
		boatSp:setPosition(boatSp:getContentSize().width / 2 * math.pow(-1, k - 1) + G_VisibleSizeWidth * (k - 1), G_VisibleSizeHeight - 370 - boatSp:getContentSize().height)
		self.bgLayer:addChild(boatSp, -1)

		for kk = 1, 3 do

			local planeSp = CCSprite:createWithSpriteFrameName("platWar_plane"..k..kk..".png")
			if kk == 1 then
				planeSp:setPosition(boatSp:getPositionX() + math.pow(-1, k - 1) * 50, boatSp:getPositionY() + boatSp:getContentSize().height - 55)
			elseif kk == 2 then
				planeSp:setPosition(boatSp:getPositionX() + math.pow(-1, k) * 10, boatSp:getPositionY() + boatSp:getContentSize().height + 10)
			else
				planeSp:setPosition(boatSp:getPositionX() + math.pow(-1, k) * 120, boatSp:getPositionY() + boatSp:getContentSize().height - 20)
			end
			self.bgLayer:addChild(planeSp, -1)

			local bezier1=ccBezierConfig()
			local powValue = kk
			if k == 2 and kk == 2 then
				powValue = kk - 1
			end
			bezier1.controlPoint_1 = ccp(planeSp:getPositionX() + math.pow(-1 , powValue) * 10, planeSp:getPositionY() - 2.5)
			bezier1.controlPoint_2 = ccp(planeSp:getPositionX() + math.pow(-1 , powValue) * 10, planeSp:getPositionY() - 7.5)
			bezier1.endPosition=ccp(planeSp:getPositionX(), planeSp:getPositionY() - 10)
			local bezierAction1 = CCBezierTo:create(2 + k / 2 + kk / 2 , bezier1)

			local bezier2=ccBezierConfig()
			powValue = kk - 1
			if k == 2 and kk == 2 then
				powValue = kk
			end
			bezier2.controlPoint_1 = ccp(planeSp:getPositionX() + math.pow(-1 , powValue) * 10, planeSp:getPositionY() + 2.5)
			bezier2.controlPoint_2 = ccp(planeSp:getPositionX() + math.pow(-1 , powValue) * 10, planeSp:getPositionY() + 7.5)
			bezier2.endPosition=ccp(planeSp:getPositionX(), planeSp:getPositionY() + 10)
			local bezierAction2 = CCBezierTo:create(2.5 + k / 2 + kk / 2, bezier2)

			local bezierSeq = G_getActionSequence({bezierAction1, bezierAction2})
			local bezierSeqForever = CCRepeatForever:create(bezierSeq)
			planeSp:runAction(bezierSeqForever)

			-- 添加螺旋桨
			local planeHeadSp = CCSprite:createWithSpriteFrameName("platWar_ac_2_2_1.png")
			if kk == 1 then
				planeHeadSp:setPosition(planeSp:getContentSize().width/2 + math.pow(-1, k + 1)* (planeHeadSp:getContentSize().width/2 + 11), planeSp:getContentSize().height*2/3 + 4)
			else
				planeHeadSp:setPosition(planeSp:getContentSize().width/2 + math.pow(-1, k + 1)* (planeHeadSp:getContentSize().width/2 - 10), planeSp:getContentSize().height*2/3 - 1)
				planeHeadSp:setScale(0.7)
			end
			planeSp:addChild(planeHeadSp)

			local headAction = G_getImageSequenceAnimate("platWar_ac_2_2_", 1, 11, 0.06, true)
			planeHeadSp:runAction(headAction)
		end

		local move1 = CCMoveTo:create(6.5 / 2, ccp(boatSp:getPositionX(), boatSp:getPositionY() + math.pow(-1, k) * 8))
		local move2 = CCMoveTo:create(6.5 / 2, ccp(boatSp:getPositionX(), boatSp:getPositionY() + math.pow(-1, k - 1) * 8))
		local moveSeq = G_getActionSequence({move1, move2})
		local moveForever = CCRepeatForever:create(moveSeq)

		local rotate1 = CCRotateTo:create(6.5 / 3, math.pow(-1, k))
		local rotate2 = CCRotateTo:create(6.5 / 3, math.pow(-1, k - 1))
		local rotate3 = CCRotateTo:create(6.5 / 3, math.pow(-1, k))
		local rotateSeq = G_getActionSequence({rotate1, rotate2, rotate3})
		local rotateForever = CCRepeatForever:create(rotateSeq)

		boatSp:runAction(moveForever)
		boatSp:runAction(rotateForever)

		local waterSp = CCSprite:createWithSpriteFrameName("platWar_ac_2_1_1.png")
		waterSp:setAnchorPoint(ccp(0.5, 0.5))
		waterSp:setPosition(boatSp:getPositionX() + math.pow(-1, k + 1) * 50, boatSp:getPositionY())
		if k == 2 then
			waterSp:setFlipX(true)
		end
		self.bgLayer:addChild(waterSp)

		local waterColorSp = CCSprite:createWithSpriteFrameName("platwar_waterColor.png")
		waterColorSp:setAnchorPoint(ccp(0.5, 0.5))
		waterColorSp:setPosition(getCenterPoint(waterSp))
		waterSp:addChild(waterColorSp)

		local waterAction = G_getImageSequenceAnimate("platWar_ac_2_1_", 1, 10, 0.1, true)
		waterSp:runAction(waterAction)
	end

end

function platWarDialogSubTab11:switchLayer(page)
	self.curPage=page
	for k,v in pairs(self.layerList) do
		if(k==page)then
			v:setVisible(true)
			v:setPositionX(0)
		else
			v:setVisible(false)
			v:setPositionX(999333)
		end
	end
end

function platWarDialogSubTab11:tick()
	for k,v in pairs(self.pageList) do
		if(v.tick)then
			v:tick()
		end
	end
	if self.leftItem then
		local flag = platWarVoApi:checkMomentumTaskCanReward()
		if flag and self.curPage ~= 2 then
			G_addRedPointSp(self.leftItem,ccp(self.leftItem:getContentSize().width-7,self.leftItem:getContentSize().height-10),0.7)
		else
			G_removeRedPointSp(self.leftItem)
		end
	end
end

function platWarDialogSubTab11:dispose()
	for k,v in pairs(self.pageList) do
		if(v and v.dispose)then
			v:dispose()
		end
	end
	self.bgLayer:removeFromParentAndCleanup(true)
	self.layerNum=nil
	self.bgLayer=nil

	spriteController:removeTexture("public/platWar/platWar_index.jpg")
	
	spriteController:removePlist("public/warDirector/warDirectorImage.plist")
    spriteController:removeTexture("public/warDirector/warDirectorImage.pvr.ccz")

    spriteController:removePlist("public/platWar/platWarActionImage1.plist")
    spriteController:removeTexture("public/platWar/platWarActionImage1.pvr.ccz")

    spriteController:removePlist("public/platWar/platWarActionImage2.plist")
    spriteController:removeTexture("public/platWar/platWarActionImage2.pvr.ccz")
end
