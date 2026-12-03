superEquipBulkSaleDialog=smallDialog:new()

function superEquipBulkSaleDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	-- self.type=type
	self.tagOffset=518

	self.dialogHeight=640
	self.dialogWidth=550

	self.maxQuality=4

	return nc
end

function superEquipBulkSaleDialog:init(layerNum)
	self.layerNum=layerNum
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
	self.dialogLayer=CCLayer:create()

	local descFontSize = 25
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		descFontSize = 22
	end
	--先算一下有可能换行的文本框高度，然后再确定整个对话框的高度
    local descLb=GetTTFLabelWrap(getlocal("accessory_bulkSale_title"),G_t5,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,1))
	descLb:setColor(G_subTabTitleColorSelected)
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
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
		 
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
	
    local titleSize=36
    local titleOffX=0
    if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="en" then
        titleSize=30
        titleOffX=50
    end
	local titleLb=GetTTFLabel(getlocal("bulksale"),26)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(size.width/2-titleOffX,size.height-23))
	dialogBg:addChild(titleLb)
	titleLb:setColor(G_tabTitleColorSelected)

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
	local capInSet = CCRect(20, 20, 10, 10);
	local startIndex=1
    local posY=descLb:getPositionY()-descLb:getContentSize().height-14

    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSizeMake(self.dialogWidth-4,(self.maxQuality - startIndex + 1) * 100))
    blackBg:setAnchorPoint(ccp(0,1))
    dialogBg:addChild(blackBg)
    blackBg:setPosition(ccp(2,posY))

    local colorTb = {G_attributeColor,G_PropertyColor18,G_PropertyColor19,G_PropertyColor20}
	for i=startIndex,self.maxQuality do
		local function onSelect(object,fn,tag)
			local quality=tag-self.tagOffset
			self:onSelectQuality(quality)
		end
		local offset=i
		local background=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",capInSet,onSelect)
		background:setTouchPriority(-(layerNum-1)*20-2)
		background:setAnchorPoint(ccp(0,1))
		background:setContentSize(CCSizeMake(self.dialogWidth-60,90))
		background:setPosition(ccp(30,posY-100*(offset-1)))
		background:setTag(self.tagOffset+i)
		background:setOpacity(0)

		if i ~= self.maxQuality then
			local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
		    lineSp:setScaleX(background:getContentSize().width/lineSp:getContentSize().width)
		    lineSp:setPosition(ccp(background:getContentSize().width/2,0))
		    background:addChild(lineSp)
		end

		local checkBox=LuaCCSprite:createWithSpriteFrameName("alien_stone_check_flag.png",nilFunc)
		checkBox:setPosition(ccp(50,45))
		checkBox:setVisible(false)
		self.checkBoxList[i]=checkBox
		background:addChild(checkBox)

		local uncheckBox=LuaCCSprite:createWithSpriteFrameName("alien_stone_check_bg.png",nilFunc)
		uncheckBox:setPosition(ccp(50,45))
		self.uncheckBoxList[i]=uncheckBox
		background:addChild(uncheckBox)

		local param = getlocal("accessory")
		local qualityLb=GetTTFLabel(getlocal("superEquip_tab_title_"..i,{param}),G_t11)
		qualityLb:setAnchorPoint(ccp(0,0.5))
		qualityLb:setPosition(ccp(100,45))
		qualityLb:setColor(colorTb[i])
		background:addChild(qualityLb)

		dialogBg:addChild(background)

		-- 默认选择白装
		if i==1 then
			onSelect(nil,nil,self.tagOffset+i)
		end
	end


	

	local function onSelectAll()
		self:selectAll()
	end
	local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,getlocal("selectAll"),G_t8)
	local selectAllBtn=CCMenu:createWithItem(selectAllItem);
	selectAllBtn:setTouchPriority(-(layerNum-1)*20-2);
	selectAllBtn:setPosition(ccp(120,60))
	dialogBg:addChild(selectAllBtn)

	local function onConfirmSell()
		self:sell()
	end
	local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onConfirmSell,nil,getlocal("confirm"),G_t8)
	local okBtn=CCMenu:createWithItem(okItem)
	okBtn:setTouchPriority(-(layerNum-1)*20-2)
	okBtn:setAnchorPoint(ccp(1,0.5))
	okBtn:setPosition(ccp(self.dialogWidth-120,60))
	dialogBg:addChild(okBtn)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))
end

function superEquipBulkSaleDialog:onSelectQuality(quality)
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

function superEquipBulkSaleDialog:selectAll()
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

function superEquipBulkSaleDialog:sell()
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
	-- 确定分解
	local function onConfirm()
		local function bulksaleCallBack(fn,data)
			local ret,sData=base:checkServerData(data)
            if ret==true then
                local award = FormatItem(sData.data.reward) or {}
                for k,v in pairs(award) do
					if v.type~="se" then
						G_addPlayerAward(v.type,v.key,v.id,v.num)
					end
				end
                G_showRewardTip(award,true)
                superEquipVoApi:refreshEquipListByColor(sellQualityTb)
            end
		end
		socketHelper:superEquipBulkSale(sellQualityTb,bulksaleCallBack)
	end
	-- 获取分解奖励与分解装备的数量
	local award,bulkNum,highNum=self:getBulkSaleProps()
	-- 格式化分解奖励
	award = FormatItem(award)
	-- 提示没有装备可分解
	if(bulkNum==0)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_no_equip_bulk_sale"),30)
		do return end
	end
	smallDialog:showSuperEquipDecomposeReward("aD_smallBg.png",CCSizeMake(550,430),CCRect(0, 0, 400, 350),CCRect(134,100,2,1),true,self.layerNum,award,getlocal("bulksale"),getlocal("superEquip_bulk_sale_prompt",{bulkNum}),onConfirm,highNum)
	self:close()
end


-- 获取批量分解获得的道具
function superEquipBulkSaleDialog:getBulkSaleProps()
	-- 可分解的装备列表
	local elist = {}
	-- 可分解的数量
	local equipNum = 0 
	-- 包含紫色装备的数量
	local highNum = 0
	-- 获取所有装备
	local bagData = superEquipVoApi:getEquipList()
	-- 循环选中的颜色,找出可分解的装备
	for color,flag in pairs(self.selectQualityList) do
		if flag==true then
			for k,v in pairs(bagData[color]) do
				if v:getFreeNum() > 0 then
					elist[v.id] = v:getFreeNum()
					equipNum = equipNum + elist[v.id]
					if color==4 then
						highNum = highNum + 1
					end
				end
			end
		end
	end
	-- 此次分解获得的所有道具
	local totalProp = superEquipVoApi:getEquipDecomposeByElist(elist)
	return totalProp,equipNum,highNum
end








