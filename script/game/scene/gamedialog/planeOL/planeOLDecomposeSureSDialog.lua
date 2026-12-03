--零件分解的奖励面板
planeOLDecomposeSureSDialog=smallDialog:new()

function planeOLDecomposeSureSDialog:new(doType,dataTb,callback,bulkFlag)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.doType = doType--1 零件 2 碎片
	nc.dataTb=dataTb
	nc.sellCallback=callback
	nc.bulkFlag=bulkFlag
	nc.dialogWidth=550
	nc.dialogHeight=250
	return nc
end

function planeOLDecomposeSureSDialog:init(layerNum)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false
	local award
	if self.doType == 1 then
		award = planeOverLoadVoApi:getDecomposRewardByPartIdTb(self.dataTb)
	elseif self.doType == 2 then
		award = planeOverLoadVoApi:getDecomposRewardByPartFIdTb(self.dataTb)
	end
	local awardNum=#award
	self.dialogHeight=self.dialogHeight + math.ceil(awardNum/4)*150 + 40
	self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	local function touchHandler()
	end
	local dialogBg=G_getNewDialogBg(self.bgSize,getlocal("plane2_decompose"..self.doType),G_getLS(24,22),touchHandler,self.layerNum,false)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	self.dialogLayer:addChild(self.bgLayer,2)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	
	local sellNum=0
	if(self.bulkFlag)then
		for k,v in pairs(self.dataTb) do
			sellNum=sellNum+1
		end
	else
		sellNum=1
	end
	local descStr = getlocal("plane2_decompose_prompt",{sellNum,self.doType==1 and getlocal("plane2_part") or getlocal("plane2_partF")})
	local descLb = GetTTFLabelWrap(descStr,G_getLS(22,20),CCSizeMake(self.dialogWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	descLb:setAnchorPoint(ccp(0.5,1))
	descLb:setPosition(ccp(self.bgSize.width/2,self.bgLayer:getContentSize().height-56))
	descLb:setColor(G_subTitleColor)
	self.bgLayer:addChild(descLb,1)

	local awardHeight = descLb:getPositionY() - descLb:getContentSize().height-10
	local awardBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9, 9, 2, 2),function ( ... ) end)
	awardBg:setContentSize(CCSizeMake(self.dialogWidth - 10,150*math.ceil(awardNum/4)+40))
	awardBg:setAnchorPoint(ccp(0.5,1))
	awardBg:setPosition(ccp(self.dialogWidth/2,awardHeight))
	self.bgLayer:addChild(awardBg,1)
	awardHeight = awardHeight - 20
	local spaceX = (self.dialogWidth - 40)/math.min(awardNum,4)
	for k,v in pairs(award) do
		if v and v.name and v.num then
			local iconSize = 80
			local icon,scale = G_getItemIcon(v,iconSize,true,layerNum)
			if icon then
				icon:setAnchorPoint(ccp(0.5,1))
				icon:setPosition(ccp(20+spaceX*0.5 + ((k-1)%4) * spaceX,awardHeight - math.floor((k-1)/4)*150))
				icon:setTouchPriority(-(layerNum-1)*20-3)
				self.bgLayer:addChild(icon,1)
				icon:setScale(scale)
			end
			local numLable = GetTTFLabel("x"..FormatNumber(v.num),G_t5)
			numLable:setAnchorPoint(ccp(0.5,1))
			numLable:setPosition(ccp(icon:getPositionX(),icon:getPositionY()-iconSize-5))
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
	local num4,num5=0,0
	if self.doType == 1 then
		local partColor
		for k,v in pairs(self.dataTb) do
			partColor = planeOverLoadVoApi:getPartColorById(v)
			if(partColor==4)then
				num4=num4+1
			elseif(partColor==5)then
				num5=num5+1
			end
		end
	elseif self.doType == 2 then
		local pFVo
		local pFColor
		for k,v in pairs(self.dataTb) do
			pFVo = planeOverLoadVoApi:getPartFragmentVoById(v)
			if pFVo then
				pFColor = pFVo:getColor()
				if(pFColor==4)then
					num4=num4+pFVo:getNum()
				elseif(pFColor==5)then
					num5=num5+pFVo:getNum()
				end
			end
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
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("plane2_decompose_high_prompt",{num4,self.doType==1 and getlocal("plane2_part") or getlocal("plane2_partF"),getlocal("plane_skill_level_s4")}),nil,layerNum+1)
		elseif num5>0 then
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("plane2_decompose_high_prompt",{num5,self.doType==1 and getlocal("plane2_part") or getlocal("plane2_partF"),getlocal("plane_skill_level_s5")}),nil,layerNum+1)
		else
			onConfirm()
		end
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
	self.dialogLayer:addChild(touchDialogBg,1)
	
	sceneGame:addChild(self.dialogLayer,layerNum)
	return self.dialogLayer
end
function planeOLDecomposeSureSDialog:dispose()
	self.doType = nil--1 零件 2 碎片
	self.dataTb=nil
	self.sellCallback=nil
	self.bulkFlag=nil
	self.dialogWidth=nil
	self.dialogHeight=nil
end
