--军徽分解的奖励面板
tenderPropSaleRewardSmallDialog=smallDialog:new()

function tenderPropSaleRewardSmallDialog:new(dataTb,callback,bulkFlag)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dataTb=dataTb
	nc.sellCallback=callback
	nc.bulkFlag=bulkFlag
	nc.dialogWidth=550
	nc.dialogHeight=250
	return nc
end

function tenderPropSaleRewardSmallDialog:init(layerNum)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false
	local fontSize = 23
	if G_getCurChoseLanguage()~="cn" then
		fontSize = 21
	end
	local award=tenderVoApi:saleGetReward(self.dataTb)
	local awardNum=#award
	self.dialogHeight=self.dialogHeight + math.ceil(awardNum/4)*150
	self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	local function touchHandler()
	end
	local dialogBg=G_getNewDialogBg(self.bgSize,getlocal("aw_stone_sale_reward"),fontSize,touchHandler,self.layerNum,false)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	-- self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
	self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	
	fontSize = 23
	if G_getCurChoseLanguage()~="cn" then
		fontSize = 22
		if G_isIOS()==false then
			fontSize = fontSize - 2
		end
	end
	local sellNum=0
	if(self.bulkFlag)then
		for k,v in pairs(self.dataTb) do
			if type(v)=="table" then
				sellNum=sellNum+1	
			else
				sellNum=sellNum+v
			end
		end
	else
		sellNum=1
	end
	local descStr = getlocal("tender_prop_bulk_sale_prompt",{sellNum})
	local descLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(self.dialogWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	descLb:setAnchorPoint(ccp(0.5,0.5))
	descLb:setPosition(ccp(self.bgSize.width/2,self.bgLayer:getContentSize().height-80))
	descLb:setColor(G_subTitleColor)
	self.bgLayer:addChild(descLb,1)

	local awardHeight = descLb:getPositionY() - descLb:getContentSize().height-35
	local awardBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9, 9, 2, 2),function ( ... ) end)
	awardBg:setContentSize(CCSizeMake(self.dialogWidth - 10,150*math.ceil(awardNum/4)))
	awardBg:setAnchorPoint(ccp(0.5,1))
	awardBg:setPosition(ccp(self.dialogWidth/2,awardHeight + 30))
	self.bgLayer:addChild(awardBg,1)
	local startX
	if(awardNum<5)then
		startX=(self.dialogWidth - awardNum*132)/2 + 50
	else
		startX=80
	end
	for k,v in pairs(award) do
		if v and v.name and v.num then
			local awidth = startX+((k-1)%4)*132
			local iconSize = 80
			local aheight = awardHeight - math.floor((k-1)/4)*(iconSize+50)
			local icon,scale = G_getItemIcon(v,iconSize,true,layerNum)
			if icon then
				icon:setAnchorPoint(ccp(0.5,1))
				icon:setPosition(ccp(awidth,aheight))
				icon:setTouchPriority(-(layerNum-1)*20-3)
				self.bgLayer:addChild(icon,1)
				icon:setScale(scale)
			end
			local numLable = GetTTFLabel("x"..FormatNumber(v.num),25)
			numLable:setAnchorPoint(ccp(0.5,1))
			numLable:setPosition(ccp(icon:getPositionX(),icon:getPositionY()-icon:getContentSize().height*scale-5))
			self.bgLayer:addChild(numLable,1)
		end
	end

	--取消
	local function cancleHandler()
		 PlayEffect(audioCfg.mouseClick)
		 self:close()
	end
	local scale=0.85
	local cancleItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",cancleHandler,2,getlocal("cancel"),25/scale)
	cancleItem:setScale(scale)
	local cancleMenu=CCMenu:createWithItem(cancleItem)
	cancleMenu:setTouchPriority(-(layerNum-1)*20-3)
	cancleMenu:setPosition(ccp(120,60))
	dialogBg:addChild(cancleMenu)

	--确定
	local function sureHandler()
		PlayEffect(audioCfg.mouseClick)
		self.sellCallback(award)
		self:close()
	end
	local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("confirm"),25/scale)
	sureItem:setScale(scale)
	local sureMenu=CCMenu:createWithItem(sureItem)
	sureMenu:setPosition(ccp(self.dialogWidth-120,60))
	sureMenu:setTouchPriority(-(layerNum-1)*20-3)
	dialogBg:addChild(sureMenu)

	self:show()	
	local function closeHandler()
	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),closeHandler)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.dialogLayer:addChild(touchDialogBg)
	
	sceneGame:addChild(self.dialogLayer,layerNum)
	return self.dialogLayer
end