--零件/碎片批量分解的面板
planeOLDecomposeSDialog=smallDialog:new()

function planeOLDecomposeSDialog:new(doType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tagOffset=518
	nc.dialogHeight=540
	nc.dialogWidth=560
	nc.maxQuality=4

	nc.doType = doType -- 1 零件 2 碎片

	spriteController:addPlist("public/alienStone/alienStoneImage.plist")
	spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")
	return nc
end

function planeOLDecomposeSDialog:init(layerNum)
	self.layerNum=layerNum
	--先算一下有可能换行的文本框高度，然后再确定整个对话框的高度
    local descLb=GetTTFLabelWrap(getlocal("accessory_bulkSale_title"),G_getLS(20,18),CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
	descLb:setColor(G_ColorYellowPro)

    self.dialogHeight=self.dialogHeight+descLb:getContentSize().height-25

	descLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-90))
	local size=CCSizeMake(self.dialogWidth,self.dialogHeight)
	local function nilFunc()
	end
	local function close()
		return self:close()
	end
	local dialogBg=G_getNewDialogBg(size,getlocal("bulksale"),23,nilFunc,layerNum,true,close)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.bgLayer:setContentSize(size)
	self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.bgLayer,2);
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
	self.dialogLayer:setBSwallowsTouches(true);
	
	--遮罩层
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(G_VisibleSize)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(touchDialogBg,1);

	dialogBg:addChild(descLb,2)

	self.checkBoxList={}
	self.uncheckBoxList={}
	self.selectQualityList={}
	local capInSet = CCRect(9,9,2,2)
	local startIndex=1
    local posY=self.dialogHeight-105-descLb:getContentSize().height
	local diffX = 0
	if G_getCurChoseLanguage()=="cn" or G_getCurChoseLanguage()=="tw" then
		diffX = 125
	end
	for i=startIndex,self.maxQuality do
		local function onSelect(object,fn,tag)
			local quality=tag-self.tagOffset
			self:onSelectQuality(quality)
		end
		local offset=i
		local background=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",capInSet,onSelect)
		background:setTouchPriority(-(layerNum-1)*20-2)
		background:setAnchorPoint(ccp(0.5,1))
		background:setContentSize(CCSizeMake(self.dialogWidth-10,70))
		background:setPosition(ccp(self.dialogWidth/2,posY-70*(offset-1)))
		background:setTag(self.tagOffset+i)

		if i~=self.maxQuality then
			local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
			lineSp:setContentSize(CCSizeMake(background:getContentSize().width-40,lineSp:getContentSize().height))
			lineSp:setAnchorPoint(ccp(0.5,0.5))
			lineSp:setPosition(background:getContentSize().width/2,0)
			background:addChild(lineSp)
		end

		local checkBox=CCSprite:createWithSpriteFrameName("alien_stone_check_flag.png")
		checkBox:setPosition(ccp(75,35))
		checkBox:setVisible(false)
		self.checkBoxList[i]=checkBox
		background:addChild(checkBox)

		local uncheckBox=CCSprite:createWithSpriteFrameName("alien_stone_check_bg.png")
		uncheckBox:setPosition(ccp(75,35))
		self.uncheckBoxList[i]=uncheckBox
		background:addChild(uncheckBox)

		local qualityLb=GetTTFLabelWrap(getlocal("plane2_color_"..i),23,CCSizeMake(background:getContentSize().width/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		qualityLb:setAnchorPoint(ccp(0,0.5))
		qualityLb:setPosition(ccp(135,35))
		qualityLb:setColor(planeOverLoadVoApi:getNameColorByIndex(i))
		background:addChild(qualityLb)

		dialogBg:addChild(background)

		-- 默认选择白装
		if i==1 then
			onSelect(nil,nil,self.tagOffset+i)
		end
	end

	local function onSelectAll()
	  	if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		self:selectAll()
	end
	local selectAllItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onSelectAll,nil,getlocal("selectAll"),G_t8)
	local selectAllBtn=CCMenu:createWithItem(selectAllItem);
	selectAllBtn:setTouchPriority(-(layerNum-1)*20-2);
	selectAllBtn:setPosition(ccp(120,65))
	dialogBg:addChild(selectAllBtn)

	local function onConfirmSell()
	  	if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		self:sell()
	end
	local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onConfirmSell,nil,getlocal("confirm"),G_t8)
	local okBtn=CCMenu:createWithItem(okItem)
	okBtn:setTouchPriority(-(layerNum-1)*20-2)
	okBtn:setAnchorPoint(ccp(1,0.5))
	okBtn:setPosition(ccp(self.dialogWidth-120,65))
	dialogBg:addChild(okBtn)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))
end

function planeOLDecomposeSDialog:onSelectQuality(quality)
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

function planeOLDecomposeSDialog:selectAll()
	local startIndex=1
	local hasSelectAll=true
	for i=startIndex,self.maxQuality do
		if(self.selectQualityList[i]~=true)then
			hasSelectAll=false
			self.selectQualityList[i]=true
			self.checkBoxList[i]:setVisible(true)
			self.uncheckBoxList[i]:setVisible(false)
		end
	end
	if(hasSelectAll)then
		for i=startIndex,self.maxQuality do
			if(self.selectQualityList[i]==true)then
				self.selectQualityList[i]=false
				self.checkBoxList[i]:setVisible(false)
				self.uncheckBoxList[i]:setVisible(true)
			end
		end
	end
end

function planeOLDecomposeSDialog:sell()
	local sellQualityTb={}
	for i=1,self.maxQuality do
		if self.selectQualityList[i]==true then
			table.insert(sellQualityTb,i)
		end
	end
	-- 判断选择
	if(#sellQualityTb<=0)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bulkSale_title"),30)
		do return end
	end
	local sVoTb={}
    if self.doType == 1 then
		local slist=planeOverLoadVoApi:getPartListForBag(true)
		local partColor
		for k,v in pairs(slist) do
			partColor = planeOverLoadVoApi:getPartColorById(v)
			if self.selectQualityList[partColor]then
				table.insert(sVoTb,v)
			end
		end
	elseif self.doType == 2 then
		local slist=planeOverLoadVoApi:getPartFragmentListForBag()
		local pFVo
		local pFColor
		for k,v in pairs(slist) do
			pFVo = planeOverLoadVoApi:getPartFragmentVoById(v)
			if pFVo then
				pFColor = pFVo:getColor()
				if self.selectQualityList[pFColor]then
					table.insert(sVoTb,v)
				end
			end
		end
	end
	if(#sVoTb==0)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_no_for_decompose",{self.doType==1 and getlocal("plane2_part") or getlocal("plane2_partF")}),30)
		do return end
	end
	local function onSale()
		local function callback()
			self:close()
		end
		if self.doType == 1 then
			planeOverLoadVoApi:partDecomposeOneKey(sellQualityTb,callback)
		elseif self.doType == 2 then
			planeOverLoadVoApi:pFDecomposeOneKey(sellQualityTb,callback)
		end
	end
	planeOverLoadVoApi:showDecomposeSureSDialog(self.doType,sVoTb,self.layerNum + 1,onSale,true)
end

function planeOLDecomposeSDialog:dispose()
	spriteController:removePlist("public/alienStone/alienStoneImage.plist")
	spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
	self.tagOffset=nil
	self.dialogHeight=nil
	self.dialogWidth=nil
	self.maxQuality=nil
end
