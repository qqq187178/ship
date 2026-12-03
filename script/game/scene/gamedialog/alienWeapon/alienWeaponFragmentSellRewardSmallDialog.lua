--异星武器碎片分解的奖励面板
alienWeaponFragmentSellRewardSmallDialog=smallDialog:new()

-- dataInfo={reward=reward}
-- reward :奖励
function alienWeaponFragmentSellRewardSmallDialog:new(callback,dataInfo)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.sellCallback=callback
	nc.dialogWidth=550
	nc.dialogHeight=220
	nc.dataInfo=dataInfo
	return nc
end

function alienWeaponFragmentSellRewardSmallDialog:init(layerNum,titleStr,desStr)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false
	local function touchHandler()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,1,1),touchHandler)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	local award=self.dataInfo.reward
	local awardNum=#award
	self.dialogHeight=self.dialogHeight + math.ceil(awardNum/4)*150

	self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
	self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local titleLb=GetTTFLabelWrap(titleStr,22,CCSizeMake(self.dialogWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	titleLb:setPosition(ccp(self.dialogWidth/2,self.bgLayer:getContentSize().height-20))
	self.bgLayer:addChild(titleLb,1)
	
	local sp1=G_addScale9Sp(dialogBg, ccp(10, 100), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-20, self.dialogHeight-160), {anchorCcp=ccp(0,0), childNum=1} )
    local sp2=G_addSp(sp1, ccp(G_getW(sp1)*0.5,G_getH(sp1)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), desStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

	local awardHeight = self.dialogHeight - 120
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
			local numLable = GetTTFLabel("x"..FormatNumber(v.num),G_t11)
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

	local cancleItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",cancleHandler,2,getlocal("cancel"),22)
	local cancleMenu=CCMenu:createWithItem(cancleItem)
	cancleMenu:setPosition(ccp(self.dialogWidth-120,60))
	cancleMenu:setTouchPriority(-(layerNum-1)*20-3)
	dialogBg:addChild(cancleMenu)
	--确定
	local function sureHandler()
		PlayEffect(audioCfg.mouseClick)
		local function onConfirm()
			self.sellCallback()
			self:close()
		end
		onConfirm()
	end
	local sureItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",sureHandler,2,getlocal("confirm"),22)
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
	touchDialogBg:setOpacity(120)
	touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.dialogLayer:addChild(touchDialogBg)
	
	sceneGame:addChild(self.dialogLayer,layerNum)
	return self.dialogLayer
end