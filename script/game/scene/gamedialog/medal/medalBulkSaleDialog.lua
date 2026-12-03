medalBulkSaleDialog=smallDialog:new()

function medalBulkSaleDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	-- self.type=type
	self.tagOffset=100

	self.dialogHeight=640
	self.dialogWidth=550

	self.itemH = 70

	self.maxQuality=6

	return nc
end

function medalBulkSaleDialog:init(layerNum)
	self.layerNum=layerNum

	spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")

	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
	self.dialogLayer=CCLayer:create()
    
    if base.medalSwitch2 == 1 then--关闭红色
		self.maxQuality=5
	else
		self.maxQuality=6
	end

    local blackBgH = self.maxQuality * self.itemH

	--先算一下有可能换行的文本框高度，然后再确定整个对话框的高度
    local descLb=GetTTFLabelWrap(getlocal("medal_bulkSaleDesc"),G_t15,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(0.5,0))
    self.dialogHeight=blackBgH+descLb:getContentSize().height + 10 +100+56
	descLb:setPosition(ccp(self.dialogWidth/2,100))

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

    local posY=self.dialogHeight - 56

    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSizeMake(self.dialogWidth-4,blackBgH))
    blackBg:setAnchorPoint(ccp(0,1))
    dialogBg:addChild(blackBg)
    blackBg:setPosition(ccp(2,posY))

    local colorTb = {G_attributeColor,G_PropertyColor18,G_PropertyColor19,G_PropertyColor20,G_PropertyColor21,G_PropertyColor22}
	for i=1,self.maxQuality do
		local function onSelect(object,fn,tag)
			local quality=tag-self.tagOffset
			self:onSelectQuality(quality)
		end
		local background=LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png",CCRect(20, 20, 10, 10),onSelect)
		background:setTouchPriority(-(layerNum-1)*20-2)
		background:setAnchorPoint(ccp(0,0.5))
		background:setContentSize(CCSizeMake(self.dialogWidth-60,self.itemH-10))
		background:setPosition(ccp(30,posY-self.itemH*(i-1)-self.itemH*0.5))
		background:setTag(self.tagOffset+i)
		background:setOpacity(0)

		if i ~= self.maxQuality then
			local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
		    lineSp:setScaleX(background:getContentSize().width/lineSp:getContentSize().width)
		    lineSp:setPosition(ccp(background:getContentSize().width/2,0))
		    background:addChild(lineSp)
		end

		local checkBox=LuaCCSprite:createWithSpriteFrameName("alien_stone_check_flag.png",nilFunc)
		checkBox:setAnchorPoint(ccp(0.5,0.5))
		checkBox:setPosition(ccp(50,background:getContentSize().height*0.5))
		checkBox:setVisible(false)
		self.checkBoxList[i]=checkBox
		background:addChild(checkBox)

		local uncheckBox=LuaCCSprite:createWithSpriteFrameName("alien_stone_check_bg.png",nilFunc)
		uncheckBox:setAnchorPoint(ccp(0.5,0.5))
		uncheckBox:setPosition(ccp(50,background:getContentSize().height*0.5))
		self.uncheckBoxList[i]=uncheckBox
		background:addChild(uncheckBox)

		local qualityStr
		if i == 1 then
			qualityStr = getlocal("local_war_all")
		else
			qualityStr = getlocal("serverCompetition_ship_color_"..(i-1))
		end
		local qualityLb=GetTTFLabel(qualityStr,G_t11)
		qualityLb:setAnchorPoint(ccp(0,0.5))
		qualityLb:setPosition(ccp(100,background:getContentSize().height*0.5))
		qualityLb:setColor(colorTb[i])
		background:addChild(qualityLb)

		dialogBg:addChild(background)
	end

	local function onConfirmSell()
		self:sell()
	end
	local okItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",onConfirmSell,nil,getlocal("bulksale"),25)
	local okBtn=CCMenu:createWithItem(okItem)
	okBtn:setTouchPriority(-(layerNum-1)*20-2)
	okBtn:setAnchorPoint(ccp(0.5,0.5))
	okBtn:setPosition(ccp(self.dialogWidth*0.5,50))
	dialogBg:addChild(okBtn)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))
end

function medalBulkSaleDialog:onSelectQuality(quality)
	if quality == 1 then
		local hasSelectAll=true
		for i=2,self.maxQuality do
			if(self.selectQualityList[i]~=true)then
				hasSelectAll=false
				self.selectQualityList[i]=true
				self.checkBoxList[i]:setVisible(true)
				self.uncheckBoxList[i]:setVisible(false)
			end
		end
		if(hasSelectAll)then
			for i=1,self.maxQuality do
				if(self.selectQualityList[i]==true)then
					self.selectQualityList[i]=false
					self.checkBoxList[i]:setVisible(false)
					self.uncheckBoxList[i]:setVisible(true)
				end
			end
		else
			self.selectQualityList[1]=true
			self.checkBoxList[1]:setVisible(true)
			self.uncheckBoxList[1]:setVisible(false)
		end
	else
		if(self.selectQualityList[quality]==true)then
			self.selectQualityList[quality]=false
			self.checkBoxList[quality]:setVisible(false)
			self.uncheckBoxList[quality]:setVisible(true)
			if self.selectQualityList[1]==true then--只要有1个未选，就不是选择全部
				self.selectQualityList[1]=false
				self.checkBoxList[1]:setVisible(false)
				self.uncheckBoxList[1]:setVisible(true)
			end
		else
			if self.selectQualityList[quality] ~= true then
				self.selectQualityList[quality]=true
				self.checkBoxList[quality]:setVisible(true)
				self.uncheckBoxList[quality]:setVisible(false)
			end

			for i=2,self.maxQuality do
				if(self.selectQualityList[i]~=true)then
					do return end
				end
			end
			if self.selectQualityList[1] ~= true then--如果所有都选了，就是选择全部
				self.selectQualityList[1]=true
				self.checkBoxList[1]:setVisible(true)
				self.uncheckBoxList[1]:setVisible(false)
			end
		end
	end
end

function medalBulkSaleDialog:sell()
	local sellQualityTb={}
	for i=2,self.maxQuality do--1是全部,品质从2开始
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
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_prop_sale_ok"),30)
	            if sData.data and sData.data.reward then
	            	local rewardTb = FormatItem(sData.data.reward)
	            	for k,v in pairs(rewardTb) do
	            		if v.type ~= "badge" then
		                    G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
		                end
	                end
	                G_showRewardTip(rewardTb,true)
	            end
	            self:close()
            end
		end
		socketHelper:medalBulkSale(sellQualityTb,bulksaleCallBack)
	end
	-- 获取分解奖励与分解装备的数量
	local highFlag,bulkNum=self:checkIfHasHighQuality()
	-- 提示没有徽章碎片可分解
	if bulkNum==0 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_no_bulk_sale"),30)
		do return end
	end
	if highFlag == true then
		smallDialog:showSureAndCancle("aD_smallBg.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(134, 100, 2, 1),onConfirm,getlocal("dialog_title_prompt"),getlocal("medal_bulkSaleTip"),nil,self.layerNum+1)
	    do return end
	end
    onConfirm()
	self:close()
end

-- 获取批量分解获得的道具
function medalBulkSaleDialog:checkIfHasHighQuality()
	-- 获取所有碎片
	local fragmentData = medalVoApi:getMedalFragmentTb()
	-- local expTotalNum = 0
	local bulkNum = 0
	if fragmentData then
		local fragmentCfg
		for k,v in pairs(fragmentData) do
			if v then
				fragmentCfg = medalVoApi:getMedalFragmentCfgByType(v:getId())
				if fragmentCfg and self.selectQualityList[fragmentCfg.quality]==true then
					bulkNum = bulkNum + 1
					if fragmentCfg.quality >= 4 then
						return true,bulkNum
					end
					-- expTotalNum = expTotalNum + v:getNum() * fragmentCfg.decompose
				end
			end
		end
	end
	-- return {badge={exp=expTotalNum}}
	return false,bulkNum
end

function medalBulkSaleDialog:dispose()
	spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    
    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")

    self.tagOffset=nil

	self.dialogHeight=nil
	self.dialogWidth=nil

	self.maxQuality=nil
end








