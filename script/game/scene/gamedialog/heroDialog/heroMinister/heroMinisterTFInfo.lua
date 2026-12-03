heroMinisterTFInfo=smallDialog:new()

function heroMinisterTFInfo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function heroMinisterTFInfo:init(layerNum, vo, six)
	local strHeight2 = G_getLS(40,25)
	self.layerNum=layerNum

	self.isTouch=true
    self.isUseAmi=true
    self.vo=vo

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	if self:isShowNextLv(vo)==true then
		self.bgSize=CCSizeMake(600, 500)
	else
		self.bgSize=CCSizeMake(600, 380)
	end
    self.bgLayer:setContentSize(self.bgSize)
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local function closeFun()
		self:close()
	end

    local titleLb=GetTTFLabelWrap(getlocal("heroMiniSter_lb18"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

	local function nilFunc()
	end
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeFun)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.bgSize.width - 4,self.bgSize.height-50-150))
    contentBg:setPosition(ccp(self.bgSize.width / 2, 150))
    self.bgLayer:addChild(contentBg)

	self:show()

	local tfInfo=heroMinisterVoApi:getBuffInfo(vo.tfIdTb[six], vo)

	self:showBase(tfInfo)
	if self:isShowNextLv(vo)==true then
		self:showNextLv(tfInfo)
	end

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function heroMinisterTFInfo:isShowNextLv(vo)
	return vo.lv<vo.maxLv
end

function heroMinisterTFInfo:showBase(tfInfo)
	local iconW=100
	local cfg=ministerCfg.buffEffectList[tfInfo.buffId]
	local iconbg="minister_skill_bkg"..cfg.attrType..".png"
	local lx=35+iconW*0.5
	local ly=self.bgSize.height-80
    local iconBg=G_addSp(self.bgLayer, ccp(lx, ly), iconbg, {anchorCcp=ccp(0.5,1)})
	local tfIcon=cfg.icon
	local icon=G_addSp(self.bgLayer, ccp(lx, ly), tfIcon, {anchorCcp=ccp(0.5,1)})
	icon:setScale(iconW/G_getW(icon))
	local lvLb=G_addLb(self.bgLayer, ccp(lx+iconW*0.5-2, ly-iconW), G_LV()..self.vo.lv, 22, {anchorCcp=ccp(1,0)})

	local nameLb=G_addWrapLb(self.bgLayer, ccp(50+iconW+10, G_getPy(icon)-10), tfInfo.name, G_getLS(22,16), 430, {anchorCcp=ccp(0,0.5)})

	local descLb=G_addWrapLb(self.bgLayer, ccp(50+iconW+10, G_getPy(nameLb)-30), tfInfo.desc, G_getLS(22,16), 430, {anchorCcp=ccp(0,1)})
	
	local tipLb2=G_addWrapLb(self.bgLayer, ccp(10, 90), getlocal("heroMiniSter_lb2"), G_getLS(22,16), self.bgSize.width-30, {anchorCcp=ccp(0,0.5), lbType="center", fColor=G_ColorYellow})

	local setBName=getlocal(ministerCfg.buildingList[cfg.buildingIndex].name)
	local tipLb3=G_addWrapLb(self.bgLayer, ccp(10, 126), getlocal("heroMiniSter_lb74",{setBName}), G_getLS(22,16), self.bgSize.width-30, {anchorCcp=ccp(0,0.5), lbType="center", fColor=G_ColorYellowPro})
	local function sureFun( ... )
		self:close()
	end
	G_addBtn(self.bgLayer, self.layerNum+1, ccp(self.bgSize.width*0.5, 10), getlocal("confirm"), "minister_btn1.png", "minister_btn2.png", sureFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
end

-- 下一级效果
function heroMinisterTFInfo:showNextLv(tfInfo)
	local bkgW=self.bgSize.width
	local sy=250
	local tipLb1=G_addWrapLb(self.bgLayer, ccp(10, sy), getlocal("heroMiniSter_lb1"), G_getLS(22,16), bkgW-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=G_ColorYellowPro})
	sy=sy-G_getH(tipLb1)-22

	local descLb2=G_addWrapLb(self.bgLayer, ccp(30, sy), tfInfo.nextLvDesc, G_getLS(22,16), bkgW-60, {anchorCcp=ccp(0,0.5), lbType="center"})
	
end

function heroMinisterTFInfo:dispose()
end