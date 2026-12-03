--军徽分解的奖励面板
armorMatrixSellRewardSmallDialog=smallDialog:new()

-- dataInfo={reward=reward,sellNum=n,num4=n,num5=n}
-- reward :奖励  sellNum：分解的总个数 num4：品质为4的个数  num5：品质为5的个数
function armorMatrixSellRewardSmallDialog:new(callback,dataInfo)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.sellCallback=callback
	nc.dialogWidth=540
	nc.dialogHeight=250
	nc.dataInfo=dataInfo
	return nc
end

function armorMatrixSellRewardSmallDialog:init(layerNum,titleStr,desStr)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false
	local function touchHandler()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1),touchHandler)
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
	titleLb:setPosition(ccp(self.dialogWidth/2,self.bgLayer:getContentSize().height-22))
	self.bgLayer:addChild(titleLb,1)

	local mBkgH=150*math.ceil(awardNum/4)+80
	local mBkg=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-60), "newUI_bkg.png", CCRect(25,25,1,1), CCSizeMake(self.dialogWidth-10, mBkgH), {anchorCcp=ccp(0.5,1), chilNum=1} )
    local mBkg2=G_addSp(mBkg, ccp(G_getW(mBkg)*0.5, G_getH(mBkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("armoorMatrix_small_title"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(mBkg, ccp(10,25), desStr, G_getLS(20,16), self.dialogWidth-30, {anchorCcp=ccp(0,0.5), lbType="center"})
	
	-- local sellNum=self.dataInfo.sellNum
	-- local descLb = GetTTFLabelWrap(desStr,20,CCSizeMake(self.dialogWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	-- descLb:setAnchorPoint(ccp(0,1))
	-- descLb:setPosition(ccp(30,100))
	-- self.bgLayer:addChild(descLb,1)

	-- local awardHeight = descLb:getPositionY() - descLb:getContentSize().height-35
	-- local awardBg = LuaCCScale9Sprite:createWithSpriteFrameName("ServerTxtBtn.png",CCRect(42, 26, 10, 10),function ( ... ) end)
	-- awardBg:setContentSize(CCSizeMake(self.dialogWidth - 30,150*math.ceil(awardNum/4)))
	-- awardBg:setAnchorPoint(ccp(0.5,1))
	-- awardBg:setPosition(ccp(self.dialogWidth/2,awardHeight + 20))
	-- self.bgLayer:addChild(awardBg,1)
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
			local aheight = mBkgH - 50 - math.floor((k-1)/4)*(iconSize+50)
			local icon,scale = G_getItemIcon(v,iconSize,true,layerNum)
			if icon then
				icon:setAnchorPoint(ccp(0.5,1))
				icon:setPosition(ccp(awidth,aheight))
				icon:setTouchPriority(-(layerNum-1)*20-3)
				mBkg:addChild(icon,1)
				icon:setScale(scale)
			end
			local numLable = GetTTFLabel("x"..FormatNumber(v.num),G_t11)
			numLable:setAnchorPoint(ccp(0.5,1))
			numLable:setPosition(ccp(icon:getPositionX(),icon:getPositionY()-icon:getContentSize().height*scale-5))
			mBkg:addChild(numLable,1)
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
	local num4,num5=self.dataInfo.num4,self.dataInfo.num5
	--确定
	local function sureHandler()
		PlayEffect(audioCfg.mouseClick)
		local function onConfirm()
			self.sellCallback()
			self:close()
		end
		if num4>0 then
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("armorMatrix_decompose_des2",{num4,getlocal("armorMatrix_color_4")}),nil,layerNum+1)
		elseif num5>0 then
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("armorMatrix_decompose_des2",{num5,getlocal("armorMatrix_color_5")}),nil,layerNum+1)
		else
			onConfirm()
		end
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