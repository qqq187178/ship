--军徽分解的奖励面板
planeSkillSellSmallDialog=smallDialog:new()

function planeSkillSellSmallDialog:new(dataTb,callback,bulkFlag)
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

function planeSkillSellSmallDialog:init(layerNum)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false
	local fontSize = 23
	if G_getCurChoseLanguage()~="cn" then
		fontSize = 21
	end
	local award
	if(self.bulkFlag)then
		award=planeVoApi:getSkillDecomposeByElist(self.dataTb)
	else
		award=planeVoApi:getSkillDecomposeByIdAndNum(self.dataTb[1].sid,1)
	end
	local awardNum=#award
	self.dialogHeight=self.dialogHeight + math.ceil(awardNum/4)*150
	self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	local function touchHandler()
	end
	local dialogBg=G_getNewDialogBg(self.bgSize,getlocal("skill_decompose"),fontSize,touchHandler,self.layerNum,false)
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
			sellNum=sellNum+v.num	
		end
	else
		sellNum=1
	end
	local descStr = getlocal("skill_bulk_sale_prompt",{sellNum})
	local descLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(self.dialogWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	descLb:setAnchorPoint(ccp(0.5,0.5))
	descLb:setPosition(ccp(self.bgSize.width/2,self.bgLayer:getContentSize().height-80))
	descLb:setColor(G_subTitleColor)
	self.bgLayer:addChild(descLb,1)

	local awardHeight = descLb:getPositionY() - descLb:getContentSize().height-35
	local awardBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9, 9, 2, 2),function ( ... ) end)
	awardBg:setContentSize(CCSizeMake(self.dialogWidth - 10,180*math.ceil(awardNum/4)))
	awardBg:setAnchorPoint(ccp(0.5,1))
	awardBg:setPosition(ccp(self.dialogWidth/2,awardHeight + 30))
	self.bgLayer:addChild(awardBg,1)
	local startX
	if(awardNum<5)then
		startX=(self.dialogWidth - awardNum*132)/2 + 66
	else
		startX=96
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
	local cancleItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",cancleHandler,2,getlocal("cancel"),22)
	-- cancleItem:setScale(scale)
	local cancleMenu=CCMenu:createWithItem(cancleItem)
	cancleMenu:setTouchPriority(-(layerNum-1)*20-3)
	cancleMenu:setPosition(ccp(self.dialogWidth-120,60))
	dialogBg:addChild(cancleMenu)
	local num4,num5=0,0
	for k,v in pairs(self.dataTb) do
		if(v.gcfg.color==4)then
			num4=num4+v.num
		elseif(v.gcfg.color==5)then
			num5=num5+v.num
		end
	end
	--确定
	local function sureHandler()
		PlayEffect(audioCfg.mouseClick)
		local function onConfirm()
			self.sellCallback()
			self:close()
		end
		if(self.bulkFlag~=true)then
			if(num4>0)then
				num4=1
			end
			if(num5>0)then
				num5=1
			end
		end
		if num4>0 then
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("skill_decompose_high_prompt",{num4,getlocal("plane_skill_level_s4")}),nil,layerNum+1)
		elseif num5>0 then
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("skill_decompose_high_prompt",{num5,getlocal("plane_skill_level_s5")}),nil,layerNum+1)
		else
			onConfirm()
		end
	end
	local sureItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",sureHandler,2,getlocal("confirm"),22)
	-- sureItem:setScale(scale)
	local sureMenu=CCMenu:createWithItem(sureItem)
	sureMenu:setPosition(ccp(120,60))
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