accessoryFiltSelectTypeDialog=smallDialog:new()

--param type: 1是分解配件, 2是分解碎片
function accessoryFiltSelectTypeDialog:new(callBack,aType,data,defaultType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.tagOffset=518
	self.dialogWidth=550

	self.callBack = callBack

	self.type = aType
	self.bagData = data
	self.selectQualityList = defaultType or {}

	return nc
end

function accessoryFiltSelectTypeDialog:init(layerNum)
	self.maxQuality = accessoryVoApi:getMaxQuality()
	self.dialogHeight=230 + self.maxQuality * 85

	self.layerNum=layerNum
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,1,1),nilFunc)
	self.dialogLayer=CCLayer:create()

	--先算一下有可能换行的文本框高度，然后再确定整个对话框的高度
    local descLb=GetTTFLabelWrap(getlocal("accessory_filt_select"),22,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,1))
    self.dialogHeight=self.dialogHeight+descLb:getContentSize().height-25
	descLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-60))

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
	
	local titleLb=GetTTFLabel(getlocal("accessory_filt_btn"),22)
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
	local capInSet = CCRect(20, 20, 1, 1);
	local startIndex=1
    local posY=self.dialogHeight-70-descLb:getContentSize().height-3
	for i=startIndex,self.maxQuality do
		local function onSelect(object,fn,tag)
			local quality=tag-self.tagOffset
			self:onSelectQuality(quality)
		end
		local offset=i
		local background=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",capInSet,onSelect)
		background:setTouchPriority(-(layerNum-1)*20-2)
		background:setAnchorPoint(ccp(0,1))
		background:setContentSize(CCSizeMake(self.dialogWidth-20,80))
		background:setPosition(ccp(10,posY-85*(offset-1)))
		background:setTag(self.tagOffset+i)

		local checkBox=LuaCCSprite:createWithSpriteFrameName("newUI_select1.png",nilFunc)
		checkBox:setPosition(ccp(50,G_getH(background)*0.5))
		checkBox:setVisible(false)
		self.checkBoxList[i]=checkBox
		background:addChild(checkBox)

		local uncheckBox=LuaCCSprite:createWithSpriteFrameName("newUI_select2.png",nilFunc)
		uncheckBox:setPosition(ccp(50,G_getH(background)*0.5))
		self.uncheckBoxList[i]=uncheckBox
		background:addChild(uncheckBox)
		uncheckBox:setVisible(false)

		if self.selectQualityList[i]==true then
			checkBox:setVisible(true)
		else
			uncheckBox:setVisible(true)
		end

		local param
		if(self.type==1)then
			param=getlocal("accessory")
		else
			param=getlocal("fragment")
		end
		local qualityLb=GetTTFLabel(getlocal("accessory_quality_"..i,{param}),22)
		qualityLb:setAnchorPoint(ccp(0,0.5))
		qualityLb:setPosition(ccp(100,G_getH(background)*0.5))
		background:addChild(qualityLb)
		qualityLb:setColor(G_AccessoryColorTb[i])

		dialogBg:addChild(background)
	end

	local function onSelectAll()
		self:selectAll()
	end
	local selectAllItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onSelectAll,nil,getlocal("selectAll"),25)
	local selectAllBtn=CCMenu:createWithItem(selectAllItem);
	selectAllBtn:setTouchPriority(-(layerNum-1)*20-2);
	selectAllBtn:setPosition(ccp(self.dialogWidth-120,60))
	dialogBg:addChild(selectAllBtn)

	local function onConfirmSell()
		local bFlag = false
		if self.selectQualityList and SizeOfTable(self.selectQualityList)>0 then
			for k,v in pairs(self.selectQualityList) do
				if v==true then
					bFlag = true
				end
			end
		end
		if bFlag==false then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_filt_select"),30)
			do return end
		end
		if self:checkHasData()==true then
			self.callBack(self.selectQualityList)
			self:close()
		else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bag_filt_no_data"),30)
		end
	end
	local okItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onConfirmSell,nil,getlocal("confirm"),25)
	local okBtn=CCMenu:createWithItem(okItem)
	okBtn:setTouchPriority(-(layerNum-1)*20-2)
	okBtn:setAnchorPoint(ccp(1,0.5))
	okBtn:setPosition(ccp(120,60))
	dialogBg:addChild(okBtn)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))
end

function accessoryFiltSelectTypeDialog:checkHasData()
	local typeTb = self.selectQualityList
    local allData = self.bagData
    local allCfg = nil
    local filtData = {}
    if self.type==1 then
        allCfg = accessoryCfg.aCfg
    elseif self.type==2 then
        allCfg = accessoryCfg.fragmentCfg
    end
    local cfg = nil
    local key = nil
    if SizeOfTable(typeTb)>0 then
        for k,v in pairs(allData) do
        	key = self.type==1 and v.type or v.id
            cfg = allCfg[key]
            if cfg and cfg.quality and typeTb[cfg.quality]==true then
                table.insert(filtData,v)
            end
        end
        if SizeOfTable(filtData)<=0 then
        	return false
        else
        	return true
        end
    else
    	return true
    end
end

function accessoryFiltSelectTypeDialog:onSelectQuality(quality)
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

function accessoryFiltSelectTypeDialog:selectAll()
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
