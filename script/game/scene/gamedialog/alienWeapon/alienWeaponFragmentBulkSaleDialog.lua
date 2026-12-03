--异星武器碎片批量分解的面板
alienWeaponFragmentBulkSaleDialog=smallDialog:new()

function alienWeaponFragmentBulkSaleDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tagOffset=518
	nc.dialogHeight=580
	nc.dialogWidth=540

	return nc
end

function alienWeaponFragmentBulkSaleDialog:init(layerNum, sellBack, colorTb, titleStr)
	self.layerNum=layerNum
	self.sellBack=sellBack
	self.colorTb=colorTb
	self.colorLen=#colorTb
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,1,1),nilFunc)
	self.dialogLayer=CCLayer:create()

	--先算一下有可能换行的文本框高度，然后再确定整个对话框的高度
    local descLb=GetTTFLabelWrap(getlocal("accessory_bulkSale_title"),G_t5,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
	-- descLb:setColor(G_ColorYellowPro)
    self.dialogHeight=self.dialogHeight+descLb:getContentSize().height-25
	descLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-65))

	local size=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer=dialogBg
	self.bgLayer:setContentSize(size)
	self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.bgLayer,2);
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
	self.dialogLayer:setBSwallowsTouches(true);

	local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
		 
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width-12,size.height-closeBtnItem:getContentSize().height-10))
	dialogBg:addChild(self.closeBtn)
	
	local titleLb=GetTTFLabel(titleStr,22)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-10))
	dialogBg:addChild(titleLb)

	--遮罩层
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(touchDialogBg,1);

	dialogBg:addChild(descLb,2)

	self.checkBoxList={}
	self.uncheckBoxList={}
	self.selectQualityList={}
	local capInSet = CCRect(20, 20, 1, 1);
	local startIndex=2
    local posY=self.dialogHeight-100
    local colorTable = {G_attributeColor,G_PropertyColor18,G_PropertyColor19,G_PropertyColor20,G_PropertyColor21}
	for i=1, self.colorLen do
		local function onSelect(object,fn,tag)
			local quality=tag-self.tagOffset
			self:onSelectQuality(quality)
		end
		local background=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",capInSet,onSelect)
		background:setTouchPriority(-(layerNum-1)*20-2)
		background:setAnchorPoint(ccp(0,1))
		background:setContentSize(CCSizeMake(self.dialogWidth-20,90))
		background:setPosition(ccp(10,posY-100*(i-1)))
		background:setTag(self.tagOffset+i)

		local checkBox=LuaCCSprite:createWithSpriteFrameName("newUI_select1.png",nilFunc)
		checkBox:setPosition(ccp(50,45))
		checkBox:setVisible(false)
		self.checkBoxList[i]=checkBox
		background:addChild(checkBox)

		local uncheckBox=LuaCCSprite:createWithSpriteFrameName("newUI_select2.png",nilFunc)
		uncheckBox:setPosition(ccp(50,45))
		self.uncheckBoxList[i]=uncheckBox
		background:addChild(uncheckBox)

		local qualityLb=GetTTFLabel(getlocal("armorMatrix_color_"..self.colorTb[i]),G_t11)
		qualityLb:setAnchorPoint(ccp(0,0.5))
		qualityLb:setPosition(ccp(100,45))
		qualityLb:setColor(colorTable[self.colorTb[i]])
		background:addChild(qualityLb)

		dialogBg:addChild(background)

		-- 默认选择第一个
		if i==1 then
			onSelect(nil,nil,self.tagOffset+i)
		end
	end

	local function onSelectAll()
		self:selectAll()
	end
	local selectAllItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onSelectAll,nil,getlocal("selectAll"),22)
	local selectAllBtn=CCMenu:createWithItem(selectAllItem);
	selectAllBtn:setTouchPriority(-(layerNum-1)*20-2);
	selectAllBtn:setPosition(ccp(self.dialogWidth-120,60))
	dialogBg:addChild(selectAllBtn)

	local function onConfirmSell()
		self:sell()
	end
	local okItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onConfirmSell,nil,getlocal("confirm"),22)
	local okBtn=CCMenu:createWithItem(okItem)
	okBtn:setTouchPriority(-(layerNum-1)*20-2)
	okBtn:setAnchorPoint(ccp(1,0.5))
	okBtn:setPosition(ccp(120,60))
	dialogBg:addChild(okBtn)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))
end

function alienWeaponFragmentBulkSaleDialog:onSelectQuality(quality)
	if(self.selectQualityList[quality]==true)then
		self.selectQualityList[quality]=false
		self.checkBoxList[quality]:setVisible(false)
		self.uncheckBoxList[quality]:setVisible(true)
	else
		self.selectQualityList[quality]=true
		self.checkBoxList[quality]:setVisible(true)
		self.uncheckBoxList[quality]:setVisible(false)
	end
end

function alienWeaponFragmentBulkSaleDialog:selectAll()
	local startIndex=2
	local hasSelectAll=true
	for i=1,self.colorLen do
		if(self.selectQualityList[i]~=true)then
			hasSelectAll=false
			self.selectQualityList[i]=true
			self.checkBoxList[i]:setVisible(true)
			self.uncheckBoxList[i]:setVisible(false)
		end
	end
	if(hasSelectAll)then
		for i=1,self.colorLen do
			if(self.selectQualityList[i]==true)then
				self.selectQualityList[i]=false
				self.checkBoxList[i]:setVisible(false)
				self.uncheckBoxList[i]:setVisible(true)
			end
		end
	end
end

function alienWeaponFragmentBulkSaleDialog:sell()
	local sellQualityTb={}
	local selectValueTb = {}
	for i=1,self.colorLen do
		selectValueTb[self.colorTb[i]] = self.selectQualityList[i]
		if self.selectQualityList[i]==true then
			table.insert(sellQualityTb,i)
		end
	end
	-- 判断选择
	if(#sellQualityTb<=0)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bulkSale_title"),30)
		do return end
	end
	local function closeFunc()
		self:close()
	end
	if self.sellBack then
		self.sellBack(selectValueTb,closeFunc)
	end
end