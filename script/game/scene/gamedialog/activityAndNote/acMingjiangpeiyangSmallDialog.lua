acMingjiangpeiyangSmallDialog=smallDialog:new()

function acMingjiangpeiyangSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acMingjiangpeiyangSmallDialog:showRewardItemDialog(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler)
  	local sd=acMingjiangpeiyangSmallDialog:new()
	sd:initRewardItemDialog(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler)
end

function acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog(bgSrc,size,inRect,title,rewardPromptStr,heroExistStr,content,isuseami,layerNum,addDesc,btnName1,btnCallBack1,btnName2,btnCallBack2,cost,isShowBtn1,isShowBtn2,newTitleSpStr)
  	local sd=acMingjiangpeiyangSmallDialog:new()
	sd:initGetRewardItemsDialog(bgSrc,size,inRect,title,rewardPromptStr,heroExistStr,content,isuseami,layerNum,addDesc,btnName1,btnCallBack1,btnName2,btnCallBack2,cost,isShowBtn1,isShowBtn2,newTitleSpStr)
end

function acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog_new(bgSrc,size,inRect,title,rewardPromptStr,heroExistStr,content,isuseami,layerNum,addDesc,btnName1,btnCallBack1,btnName2,btnCallBack2,cost,isShowBtn1,isShowBtn2,newTitleSpStr)
  	local sd=acMingjiangpeiyangSmallDialog:new()
	sd:initGetRewardItemsDialog_new(bgSrc,size,inRect,title,rewardPromptStr,heroExistStr,content,isuseami,layerNum,addDesc,btnName1,btnCallBack1,btnName2,btnCallBack2,cost,isShowBtn1,isShowBtn2,newTitleSpStr)
end

function acMingjiangpeiyangSmallDialog:showRewardsRecordDialog(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr,jjsjs,iconFun)
  	local sd=acMingjiangpeiyangSmallDialog:new()
  	bgSrc = "aD_smallBg.png"
  	if bgSrc == "aD_smallBg.png" then
    	sd:initRewardsRecordDialog2(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr,jjsjs,iconFun)
    else
		sd:initRewardsRecordDialog(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr)
    end
end

function acMingjiangpeiyangSmallDialog:showRewardsRecordDialog_jlby(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr,jjsjs)
  	local sd=acMingjiangpeiyangSmallDialog:new()
  	bgSrc = "aD_smallBg.png"
  	sd:initRewardsRecordDialog_jlby(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr,jjsjs)
end

function acMingjiangpeiyangSmallDialog:showSearchRewardsDialog(bgSrc,size,fullRect,inRect,title,content,istouch,isuseami,layerNum,callBackHandler,isSizeAmi,isOneByOne,isTip,isRoulette,isRefitTank,msgContent,isAddDesc,addDesc,isRebates,isJunshijiangtan,isVip,isXxjl,addDestr,addDestr2,opacity)
	local sd=acMingjiangpeiyangSmallDialog:new()
	sd:initSearchRewardsDialog(bgSrc,size,fullRect,inRect,title,content,istouch,isuseami,layerNum,callBackHandler,isSizeAmi,isOneByOne,isTip,isRoulette,isRefitTank,msgContent,isAddDesc,addDesc,isRebates,isJunshijiangtan,isVip,isXxjl,addDestr,addDestr2,opacity)
end

function acMingjiangpeiyangSmallDialog:initRewardItemDialog(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler)
	local strSize2 = 22
	if G_getCurChoseLanguage()=="cn" or G_getCurChoseLanguage()=="tw" or G_getCurChoseLanguage()=="ja" or G_getCurChoseLanguage()=="ko" then
		strSize2 =25
	end
	local function nilFunc() end
	if bgSrc==nil or bgSrc=="" then
		bgSrc="TankInforPanel.png"
	end
	self.isUseAmi=isuseami
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.bgSize=size
	self.bgLayer:setContentSize(size)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	local posY=self.bgSize.height-70
	if title then
	  	local titleLb=GetTTFLabelWrap(title,35,CCSize(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    titleLb:setAnchorPoint(ccp(0.5,0.5))
	    titleLb:setPosition(ccp(self.bgSize.width/2,posY))
	    self.bgLayer:addChild(titleLb)
	    posY=posY-titleLb:getContentSize().height
	end
    local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
    lineSp:setAnchorPoint(ccp(0.5,1))
    lineSp:setScaleX(self.bgSize.width/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.bgSize.width/2,posY))
    self.bgLayer:addChild(lineSp)

    local iconSize=100
	local rewardCount=SizeOfTable(content)
	local firstPosX=self.bgSize.width/2-iconSize/2
	local spaceX=0
	if rewardCount==2 then
		firstPosX=self.bgSize.width/2-150
		spaceX=self.bgSize.width-2*firstPosX-2*100
	elseif rewardCount>=3 then
		firstPosX=100
		spaceX=(self.bgSize.width-2*firstPosX-3*100)/2
	end
	posY=posY-30-iconSize
	for k,v in pairs(content) do
        local icon,scale=G_getItemIcon(v,iconSize,true,layerNum) 
        if icon then
            icon:setAnchorPoint(ccp(0,0))
            icon:setPosition(ccp(firstPosX+(k-1)*spaceX,posY))
            icon:setTouchPriority(-(layerNum-1)*20-3)
            self.bgLayer:addChild(icon,1)
            icon:setScale(scale)
           	local nameLable=GetTTFLabelWrap(v.name,22,CCSize(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	        nameLable:setAnchorPoint(ccp(0.5,1))
	        nameLable:setPosition(ccp(icon:getContentSize().width/2,-10))
	        nameLable:setScale(1/scale)
	        icon:addChild(nameLable,1)
	        if tonumber(v.num)>0 and v.type~="h" then
		        local numLable=GetTTFLabel(v.num,22)
		        numLable:setAnchorPoint(ccp(1,0))
		        numLable:setScale(1/scale)
		        numLable:setPosition(ccp(icon:getContentSize().width*scale-5,0))
		        icon:addChild(numLable,1)
	        end
        end
        if k%3==0 then
        	posY=posY-150
        end
	end
	local function close()
		-- print("close()---------")
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	--确定
    local function sureHandler()
    	-- print("sureHandler--------")
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)
		if callBackHandler ~=nil then
			-- print("callbackSure------~~~~~")
			callBackHandler()
		end
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("confirm"),25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,70))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2);
    self.bgLayer:addChild(sureMenu)

    local function nilFunc() end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function acMingjiangpeiyangSmallDialog:initGetRewardItemsDialog(bgSrc,size,inRect,title,rewardPromptStr,heroExistStr,content,isuseami,layerNum,addDesc,btnName1,btnCallBack1,btnName2,btnCallBack2,cost,isShowBtn1,isShowBtn2,newTitleSpStr)
	local strSize2 = 22
	if G_getCurChoseLanguage()=="cn" or G_getCurChoseLanguage()=="tw" or G_getCurChoseLanguage()=="ja" or G_getCurChoseLanguage()=="ko" then
		strSize2 =25
	end
	local function nilFunc() end
	if bgSrc==nil or bgSrc=="" then
		bgSrc="TankInforPanel.png"
	end

	local hangNum=math.ceil(SizeOfTable(content)/3)-1
	local addH = hangNum*150
	size.height = size.height+addH

	self.isUseAmi=isuseami
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.bgSize=size
	self.bgLayer:setContentSize(size)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	if isShowBtn1==nil then
		isShowBtn1=true
	end
	if isShowBtn2==nil then
		isShowBtn2=true
	end

	if newTitleSpStr then
		local spriteTitle = CCSprite:createWithSpriteFrameName(newTitleSpStr)
		spriteTitle:setAnchorPoint(ccp(0.5,0.5))
		spriteTitle:setPosition(ccp(self.bgSize.width/2,self.bgSize.height))
		self.bgLayer:addChild(spriteTitle,1)
	else
		local spriteTitle = CCSprite:createWithSpriteFrameName("ShapeTank.png")
		spriteTitle:setAnchorPoint(ccp(0.5,0.5))
		spriteTitle:setPosition(ccp(self.bgSize.width/2,self.bgSize.height))
		self.bgLayer:addChild(spriteTitle,1)

		local spriteTitle1 = CCSprite:createWithSpriteFrameName("ShapeGift.png");
		spriteTitle1:setAnchorPoint(ccp(0.5,0.5));
		spriteTitle1:setPosition(ccp(self.bgSize.width/2,self.bgSize.height))
		self.bgLayer:addChild(spriteTitle1,1)

		local spriteShapeInfor = CCSprite:createWithSpriteFrameName("ShapeAperture.png");
		spriteShapeInfor:setScale(1.2)
		spriteShapeInfor:setOpacity(200)
	    spriteShapeInfor:setAnchorPoint(ccp(0.5,0.5))
	    spriteShapeInfor:setPosition(ccp(self.bgSize.width/2,self.bgSize.height))
	    self.bgLayer:addChild(spriteShapeInfor)
	end

 	bgSp=CCSprite:createWithSpriteFrameName("groupSelf.png")
	bgSp:setAnchorPoint(ccp(0.5,0))
	self.bgLayer:addChild(bgSp)
	local bgH=0
	local posY=self.bgSize.height-80
	if title then
	  	local titleLb=GetTTFLabelWrap(title,30,CCSize(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    titleLb:setAnchorPoint(ccp(0.5,1))
	    titleLb:setPosition(ccp(self.bgSize.width/2,posY))
	    self.bgLayer:addChild(titleLb)
	    posY=posY-titleLb:getContentSize().height
	    bgH=bgH+titleLb:getContentSize().height
	end
	if addDesc and addDesc~="" then
		local descLb=GetTTFLabelWrap(addDesc,22,CCSize(self.bgSize.width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    descLb:setAnchorPoint(ccp(0.5,1))
	    descLb:setPosition(ccp(self.bgSize.width/2,posY-10))
	    descLb:setColor(G_ColorYellowPro)
	    self.bgLayer:addChild(descLb)
	    posY=posY-descLb:getContentSize().height-10
	    bgH=bgH+descLb:getContentSize().height+10   
	end
	if rewardPromptStr and rewardPromptStr~="" then
		local promptLb=GetTTFLabelWrap(rewardPromptStr,22,CCSize(self.bgSize.width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    promptLb:setAnchorPoint(ccp(0.5,1))
	    promptLb:setPosition(ccp(self.bgSize.width/2,posY-10))
	    promptLb:setColor(G_ColorYellowPro)
	    self.bgLayer:addChild(promptLb)
	    posY=posY-promptLb:getContentSize().height-10
	    bgH=bgH+promptLb:getContentSize().height+10
	end
	bgH=bgH+20
	bgSp:setScaleY(bgH/bgSp:getContentSize().height)
	bgSp:setScaleX((self.bgSize.width+50)/bgSp:getContentSize().width)
	bgSp:setPosition(ccp(self.bgSize.width/2,posY-10))
    local iconSize=100
	local spaceX=0
	local firstPosX=self.bgSize.width/2-iconSize/2
	local rewardCount=SizeOfTable(content)
	if rewardCount==2 then
		firstPosX=self.bgSize.width/2-150
		spaceX=self.bgSize.width-2*firstPosX-2*100
	elseif rewardCount>=3 then
		firstPosX=80
		spaceX=(self.bgSize.width-2*firstPosX-3*100)/2
	end
	posY=posY-150
	local countIdx=0
	for k,v in pairs(content) do
		local item=v.award
		if item then
	        local icon,scale
	        if item.isPoint then
	        	if item.pic then
	        		icon=LuaCCSprite:createWithSpriteFrameName(item.pic,nilFunc)
	      			scale=1
	        	end
	        else
	        	icon,scale=G_getItemIcon(item,iconSize,true,layerNum)
	        end
	        if icon then
	        	local posX = firstPosX+((k-1)%3)*(spaceX+100)
	            icon:setAnchorPoint(ccp(0,0))
	            icon:setPosition(ccp(posX,posY))
	            icon:setTouchPriority(-(layerNum-1)*20-3)
	            self.bgLayer:addChild(icon,1)
	            icon:setScale(scale)
	            local namePosY=-5
	            if item.type=="h" and item.eType=="h" then
	            	namePosY=-55
	            end
	            local namesize=20
	            if G_isLongLanguage() then
	            	namesize=18
	            end
	           	local nameLable=GetTTFLabelWrap(item.name,namesize,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
		        nameLable:setAnchorPoint(ccp(0.5,1))
		        nameLable:setPosition(ccp(icon:getContentSize().width/2,namePosY))
		        nameLable:setScale(1/icon:getScale())
		        icon:addChild(nameLable,1)
		        if item.type=="h" and item.eType=="h" then
		        else
		        	if tonumber(item.num)>0 then
				        local numLable=GetTTFLabel("x"..FormatNumber(item.num),25)
				        numLable:setAnchorPoint(ccp(1,0))
				        numLable:setPosition(ccp(icon:getContentSize().width-5,0))
			        	numLable:setScale(1/icon:getScale())
				        icon:addChild(numLable,1)
			        end
		        end
	        end
		end
        countIdx=countIdx+1
        if k%3==0 and countIdx<rewardCount then
        	posY=posY-170
        end
	end
	posY=posY-80
	if heroExistStr and heroExistStr~="" then
		local existLbSize = 22
		if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="en" then
			existLbSize =18
		end
		local existLb=GetTTFLabelWrap(heroExistStr,existLbSize,CCSize(self.bgSize.width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    existLb:setAnchorPoint(ccp(0.5,1))
	    existLb:setPosition(ccp(self.bgSize.width/2,posY))
	    existLb:setColor(G_ColorYellowPro)
	    self.bgLayer:addChild(existLb)
	end

    local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
    lineSp:setAnchorPoint(ccp(0.5,1))
    lineSp:setScaleX(self.bgSize.width/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.bgSize.width/2,150))
    self.bgLayer:addChild(lineSp)

	local function close()
		-- print("close()---------")
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	--确定
	local sureMenu
	local sureMenu2
	if isShowBtn1==true then
	    local function sureHandler()
	    	-- print("sureHandler--------")
	        if G_checkClickEnable()==false then
				do
					return
				end
			else
				base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
			end
			PlayEffect(audioCfg.mouseClick)
			if btnCallBack1~=nil then
				-- print("callbackSure------~~~~~")
				btnCallBack1()
			end
	        self:close()
	    end
	    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,btnName1,25)
	    sureMenu=CCMenu:createWithItem(sureItem)
	    sureMenu:setPosition(ccp(self.bgLayer:getContentSize().width*0.5-100,70))
	    sureMenu:setTouchPriority(-(layerNum-1)*20-2)
	    self.bgLayer:addChild(sureMenu)
	end
    --确定
    if isShowBtn2==true then
	    local function sureHandler2()
	    	-- print("sureHandler--------")
	        if G_checkClickEnable()==false then
				do
					return
				end
			else
				base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
			end
			PlayEffect(audioCfg.mouseClick)
			if btnCallBack2~=nil then
				-- print("callbackSure------~~~~~")
				btnCallBack2()
			end
	        self:close()
	    end
	    local sureItem2=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler2,2,btnName2,25)
	    sureMenu2=CCMenu:createWithItem(sureItem2)
	    sureMenu2:setPosition(ccp(self.bgLayer:getContentSize().width*0.5+100,70))
	    sureMenu2:setTouchPriority(-(layerNum-1)*20-2)
	    self.bgLayer:addChild(sureMenu2)
	    if cost and tonumber(cost)>0 then
		    local oneCostNode=CCNode:create()
		    oneCostNode:setAnchorPoint(ccp(0.5,0))
		    sureItem2:addChild(oneCostNode)
		    self.oneCostNode=oneCostNode
		    local oneCostLb=GetTTFLabel(tostring(cost),25)
		    oneCostLb:setAnchorPoint(ccp(0,0))
		    oneCostLb:setColor(G_ColorYellowPro)
		    oneCostNode:addChild(oneCostLb)
		    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
		    oneGemsSp:setAnchorPoint(ccp(0,0))
		    oneCostNode:addChild(oneGemsSp)
		    local lbWidth=oneCostLb:getContentSize().width+oneGemsSp:getContentSize().width
		    oneCostNode:setContentSize(CCSizeMake(lbWidth,1))
		    oneCostLb:setPosition(ccp(0,0))
		    oneGemsSp:setPosition(ccp(oneCostLb:getContentSize().width,0))
		    oneCostNode:setPosition(ccp(sureItem2:getContentSize().width/2,sureItem2:getContentSize().height))
	    end
    end

    if isShowBtn1==true and isShowBtn2==false then
    	if sureMenu then
    		sureMenu:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,70))
    	end
    end

    local function nilFunc() end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function acMingjiangpeiyangSmallDialog:initGetRewardItemsDialog_new(bgSrc,size,inRect,title,rewardPromptStr,heroExistStr,content,isuseami,layerNum,addDesc,btnName1,btnCallBack1,btnName2,btnCallBack2,cost,isShowBtn1,isShowBtn2,newTitleSpStr)
	local strSize2 = G_getLS(25,20)
	local function nilFunc() end
	if bgSrc==nil or bgSrc=="" then
		bgSrc="TankInforPanel.png"
	end

	local hangNum=math.ceil(SizeOfTable(content)/3)-1
	local addH = hangNum*150
	size.height = size.height+addH

	self.isUseAmi=isuseami
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.bgSize=size
	self.bgLayer:setContentSize(size)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local posY = size.height-350
	local titleLb = G_addWrapLb(dialogBg, ccp((size.width-160)*0.5, posY), title, G_getLS(25,20), 160, {anchorCcp=ccp(0,0.5), lbType="center"})
    -- posY=posY-10

    local iconSize=100
	local spaceX=0
	local firstPosX=self.bgSize.width/2-iconSize/2
	local rewardCount=SizeOfTable(content)
	if rewardCount==2 then
		firstPosX=self.bgSize.width/2-150
		spaceX=self.bgSize.width-2*firstPosX-2*100
	elseif rewardCount>=3 then
		firstPosX=80
		spaceX=(self.bgSize.width-2*firstPosX-3*100)/2
	end
	posY=posY-150
	local countIdx=0
	for k,v in pairs(content) do
		local item=v.award
		if item then
	        local icon,scale
	        if item.isPoint then
	        	if item.pic then
	        		icon=LuaCCSprite:createWithSpriteFrameName(item.pic,nilFunc)
	      			scale=1
	        	end
	        else
	        	icon,scale=G_getItemIcon(item,iconSize,true,layerNum)
	        end
	        if icon then
	        	local posX = firstPosX+((k-1)%3)*(spaceX+100)
	            icon:setAnchorPoint(ccp(0,0))
	            icon:setPosition(ccp(posX,posY))
	            icon:setTouchPriority(-(layerNum-1)*20-3)
	            self.bgLayer:addChild(icon,1)
	            icon:setScale(scale)
	            local namePosY=-5
	            if item.type=="h" and item.eType=="h" then
	            	namePosY=-55
	            end
	            local namesize=20
	            if G_isLongLanguage() then
	            	namesize=18
	            end
	           	local nameLable=GetTTFLabelWrap(item.name,namesize,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
		        nameLable:setAnchorPoint(ccp(0.5,1))
		        nameLable:setPosition(ccp(icon:getContentSize().width/2,namePosY))
		        nameLable:setScale(1/icon:getScale())
		        icon:addChild(nameLable,1)
		        if item.type=="h" and item.eType=="h" then
		        else
		        	if tonumber(item.num)>0 then
				        local numLable=GetTTFLabel("x"..FormatNumber(item.num),25)
				        numLable:setAnchorPoint(ccp(1,0))
				        numLable:setPosition(ccp(icon:getContentSize().width-5,0))
			        	numLable:setScale(1/icon:getScale())
				        icon:addChild(numLable,1)
			        end
		        end
	        end
		end
        countIdx=countIdx+1
        if k%3==0 and countIdx<rewardCount then
        	posY=posY-170
        end
	end
	posY=posY-80
	if heroExistStr and heroExistStr~="" then
		local existLbSize = G_getLS(22, 18)
		local existLb=GetTTFLabelWrap(heroExistStr,existLbSize,CCSize(self.bgSize.width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    existLb:setAnchorPoint(ccp(0.5,1))
	    existLb:setPosition(ccp(self.bgSize.width/2,posY))
	    existLb:setColor(G_ColorYellowPro)
	    self.bgLayer:addChild(existLb)
	end

	local function close()
		-- print("close()---------")
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	--确定
	local sureMenu
	local sureMenu2
	if isShowBtn1==true then
	    local function sureHandler()
	    	-- print("sureHandler--------")
	        if G_checkClickEnable()==false then
				do
					return
				end
			else
				base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
			end
			PlayEffect(audioCfg.mouseClick)
			if btnCallBack1~=nil then
				-- print("callbackSure------~~~~~")
				btnCallBack1()
			end
	        self:close()
	    end
	    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,btnName1,25)
	    sureMenu=CCMenu:createWithItem(sureItem)
	    sureMenu:setPosition(ccp(self.bgLayer:getContentSize().width*0.5-100,70))
	    sureMenu:setTouchPriority(-(layerNum-1)*20-2)
	    self.bgLayer:addChild(sureMenu)
	end
    --确定
    if isShowBtn2==true then
	    local function sureHandler2()
	    	-- print("sureHandler--------")
	        if G_checkClickEnable()==false then
				do
					return
				end
			else
				base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
			end
			PlayEffect(audioCfg.mouseClick)
			if btnCallBack2~=nil then
				-- print("callbackSure------~~~~~")
				btnCallBack2()
			end
	        self:close()
	    end
	    local sureItem2=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler2,2,btnName2,25)
	    sureMenu2=CCMenu:createWithItem(sureItem2)
	    sureMenu2:setPosition(ccp(self.bgLayer:getContentSize().width*0.5+100,70))
	    sureMenu2:setTouchPriority(-(layerNum-1)*20-2)
	    self.bgLayer:addChild(sureMenu2)
	    if cost and tonumber(cost)>0 then
		    local oneCostNode=CCNode:create()
		    oneCostNode:setAnchorPoint(ccp(0.5,0))
		    sureItem2:addChild(oneCostNode)
		    self.oneCostNode=oneCostNode
		    local oneCostLb=GetTTFLabel(tostring(cost),25)
		    oneCostLb:setAnchorPoint(ccp(0,0))
		    oneCostLb:setColor(G_ColorYellowPro)
		    oneCostNode:addChild(oneCostLb)
		    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
		    oneGemsSp:setAnchorPoint(ccp(0,0))
		    oneCostNode:addChild(oneGemsSp)
		    local lbWidth=oneCostLb:getContentSize().width+oneGemsSp:getContentSize().width
		    oneCostNode:setContentSize(CCSizeMake(lbWidth,1))
		    oneCostLb:setPosition(ccp(0,0))
		    oneGemsSp:setPosition(ccp(oneCostLb:getContentSize().width,0))
		    oneCostNode:setPosition(ccp(sureItem2:getContentSize().width/2,sureItem2:getContentSize().height))
	    end
    end

    if isShowBtn1==true and isShowBtn2==false then
    	if sureMenu then
    		sureMenu:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,70))
    	end
    end

    local function nilFunc() end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function acMingjiangpeiyangSmallDialog:initRewardsRecordDialog(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local function touchHander()   
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()
    local recordCount=recordNum or 15
    local scrollFlag=scrollEnable or false
    local function touchDialog()
    end
  	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    local titleLb=GetTTFLabelWrap(title,28,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(size.width/2,size.height-50))
    self.bgLayer:addChild(titleLb)

    local noticeLb=GetTTFLabelWrap(getlocal("activity_xinchunhongbao_repordMax",{recordCount}),25,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noticeLb:setAnchorPoint(ccp(0.5,0))
    noticeLb:setPosition(ccp(size.width/2,100))
    noticeLb:setColor(G_ColorRed)
    if recordCount>0 then
	    self.bgLayer:addChild(noticeLb)
	end
    local bgSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touchHander)
    bgSp:setContentSize(CCSizeMake(size.width-30,size.height-titleLb:getContentSize().height-noticeLb:getContentSize().height-180))
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setPosition(ccp(size.width/2,120+noticeLb:getContentSize().height))
    self.bgLayer:addChild(bgSp)

    local tvWidth=bgSp:getContentSize().width
    local tvHeight=bgSp:getContentSize().height-20
    local cellHeight=160
    local addHeight = 0
    if addStr then
    	addHeight=40
    	cellHeight=cellHeight+addHeight
    end
    local cellWidth=tvWidth
    local cellNum=SizeOfTable(content)
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            if content[idx+1] then
	   			local rewards=content[idx+1].award
	   			local time=content[idx+1].time
	   			local desc=content[idx+1].desc
	   			local addstr=""
	   			if addStr and content[idx+1].addStr then
	   				addstr=content[idx+1].addStr
	   			end
	   			local colorTb=content[idx+1].colorTb
	   			local timeStr=""
	   			if time then
	   				timeStr=G_getDataTimeStr(time)
	   			end
	   			local function bgClick( ... )
	   				-- body
	   			end
			    local bgSprite=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),bgClick)
		        bgSprite:setContentSize(CCSizeMake(cellWidth-10,cellHeight))
			    bgSprite:setAnchorPoint(ccp(0.5,0))
			    bgSprite:setPosition(ccp(cellWidth/2,0))
			    cell:addChild(bgSprite)
			    local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
			    lineSp:setAnchorPoint(ccp(0.5,1))
			    lineSp:setScaleX(cellWidth/lineSp:getContentSize().width)
			    lineSp:setPosition(ccp(bgSprite:getContentSize().width/2,cellHeight-45-addHeight))
			    bgSprite:addChild(lineSp)

			     local fsize = 22
			     local midH = 15
			    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw" and G_getCurChoseLanguage() ~="ko" and G_getCurChoseLanguage() ~="ja" then
			    	fsize=18
			    	midH=5
			    end
		        local lb=GetTTFLabel(timeStr,22)
	            lb:setAnchorPoint(ccp(1,0))
	            lb:setPosition(ccp(bgSprite:getContentSize().width-30,cellHeight-40))
	            bgSprite:addChild(lb,1)
	            local promptLb,lbHeight=G_getRichTextLabel(desc,colorTb,22,cellWidth-200,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
	            promptLb:setAnchorPoint(ccp(0,1))
	            bgSprite:addChild(promptLb)
	            promptLb:setPosition(ccp(10,cellHeight-midH))
	            if addStr then
		            local addlb=GetTTFLabel(addstr,22)
		            addlb:setAnchorPoint(ccp(0,0))
		            addlb:setPosition(ccp(10,cellHeight-40-addHeight))
		            addlb:setColor(G_ColorGreenNew)
		            bgSprite:addChild(addlb,1)
		        end

	            local rewardCount=SizeOfTable(rewards)

	            local function initRewards(parent,rewardPanelH)
		            if rewards then
	            		local iconSize=80
	            		local spaceW=20
	            		for k,item in pairs(rewards) do
		                    if item then
		                    	-- 检查tableview是否滑动
                                local function checkTvScroll()
                                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                                        return true
                                    else
                                        return false
                                    end
                                end
		                        local icon,scale=G_getItemIcon(item,iconSize,true,layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,true)--,checkTvScroll,self.tv)
		                        if icon then
		                            local px,py=30+(k-1)*(iconSize+spaceW)+iconSize/iconSize,rewardPanelH*0.5
		                            if item.type=="h" then
		                            	py=py+8
		                            end
		                            icon:setPosition(px,py)
		                            icon:setAnchorPoint(ccp(0.5,0.5))
		                            icon:setTouchPriority(-(layerNum-1)*20-3)
		                            icon:setIsSallow(false)
		                            parent:addChild(icon,1)
		                            --print("xxx..x..x..")
		                            G_dayin(item)
		                            if item.type=="h" and item.eType=="h" then
		                            elseif item.type=="am" and item.key~="exp" then
		                            else
	                            	  	local lb=GetTTFLabel("x"..FormatNumber(item.num),20)
			                            lb:setAnchorPoint(ccp(1,0))
			                            lb:setPosition(ccp(px+iconSize/2-5,py-iconSize/2+5))
			                            parent:addChild(lb,2)
		                            end    
		                        end
		                    end
		            	end
		            end
	            end
	            if scrollFlag==true then
	            	local isTvMoved=false
	            	local function eventHandler(handler,fn,index,cel)
					    if fn=="numberOfCellsInTableView" then     
					        return 1
					    elseif fn=="tableCellSizeForIndex" then
					        local tmpSize
					        tmpSize=CCSizeMake(rewardCount*130,cellHeight-50-addHeight)
					        return  tmpSize
					    elseif fn=="tableCellAtIndex" then
					        local cell=CCTableViewCell:new()
					        cell:autorelease()
							initRewards(cell,cellHeight-50-addHeight,true,idx+1)
					        return cell
					    elseif fn=="ccTouchBegan" then
					        isTvMoved=false
					        return true
					    elseif fn=="ccTouchMoved" then
					        isTvMoved=true
					    elseif fn=="ccTouchEnded"  then
					       
					    end
					end
            	    local function callback( ... )
				        return eventHandler(...)
				    end
				    local hd=LuaEventHandler:createHandler(callback)
				    local rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(bgSprite:getContentSize().width-20,cellHeight-50-addHeight),nil)
				    rewardTv:setPosition(ccp(10,0))
				    rewardTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
				    bgSprite:addChild(rewardTv,2)
				    rewardTv:setMaxDisToBottomOrTop(120)
				else
					initRewards(bgSprite,(cellHeight-50-addHeight))
	            end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    self.tv:setPosition(ccp(0,10))
    bgSp:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

	local minSy=150
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	topBg:setTouchPriority(-(layerNum-1)*20-5)
	local rect=CCSizeMake(640,120+minSy)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(-20,size.height-100))
	self.bgLayer:addChild(topBg,2)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	bottomBg:setTouchPriority(-(layerNum-1)*20-5)
	local rect=CCSizeMake(640,150+minSy)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-minSy))
	dialogBg:addChild(bottomBg)


	local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	rightBg:setTouchPriority(-(layerNum-1)*20-5)
	rightBg:setContentSize(CCSizeMake((G_VisibleSizeWidth-size.width)/2,size.height))
	rightBg:setOpacity(0)
	rightBg:setAnchorPoint(ccp(0,0))
	rightBg:setPosition(ccp(size.width,0))
	-- rightBg:setIsSallow(false) -- 点击事件透下去
	self.bgLayer:addChild(rightBg,4)

    local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	leftBg:setTouchPriority(-(layerNum-1)*20-5)
	leftBg:setContentSize(CCSizeMake((G_VisibleSizeWidth-size.width)/2,size.height))
	leftBg:setOpacity(0)
	leftBg:setAnchorPoint(ccp(1,0))
	leftBg:setPosition(ccp(0,0))
	dialogBg:addChild(leftBg,5)
    
    --确定
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if callBackHandler~=nil then
            callBackHandler()
         end
         self:close()
    end

    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",cancleHandler,2,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(size.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)
    
    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function acMingjiangpeiyangSmallDialog:initRewardsRecordDialog2(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr,jjsjs,iconFun)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    bgSrc = "newUI_bkg2.png"
    size = CCSizeMake(540, 720)
    inRect = CCRect(266, 60, 1, 1)
    local function touchHander()   
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()
    local recordCount=recordNum or 15
    local scrollFlag=scrollEnable or false

  	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    local titleLb=GetTTFLabelWrap(title,22,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(size.width/2,size.height-23))
    titleLb:setColor(G_ColorWhite)
    self.bgLayer:addChild(titleLb)

    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end

    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close);
    closeBtnItem:setPosition(self.bgSize.width-30,self.bgSize.height-23)
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(0,0)
    self.bgLayer:addChild(closeBtn)

    local noticeLb=GetTTFLabelWrap(getlocal("activity_xinchunhongbao_repordMax",{recordCount}),G_getLS(18, 16),CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noticeLb:setAnchorPoint(ccp(0.5,0))
    noticeLb:setPosition(ccp(size.width/2,100))
	noticeLb:setColor(ccc3(227, 139, 105))
    if recordCount>0 then
	    self.bgLayer:addChild(noticeLb)
	end
	local bgSpY = noticeLb:getPositionY()+noticeLb:getContentSize().height+10
    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),touchHander)
	bgSp:setContentSize(CCSizeMake(size.width-15,size.height-60-bgSpY))
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setPosition(ccp(size.width/2,bgSpY))
    bgSp:setOpacity(0)
    self.bgLayer:addChild(bgSp)

    local tvWidth=bgSp:getContentSize().width
    local tvHeight=bgSp:getContentSize().height
    local cellHeight=148
    local addHeight = 0
    if addStr then
    	addHeight=40
    	cellHeight=cellHeight+addHeight
    end
    local cellWidth=tvWidth
    local cellNum=SizeOfTable(content)
	if cellNum == 0 then
		G_addWrapLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height/2),getlocal("serverWarLocal_noData"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
	end
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
			if jjsjs then
				tmpSize=CCSizeMake(cellWidth,cellHeight+25)
			end
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            if content[idx+1] then
	   			local rewards=content[idx+1].award
	   			local time=content[idx+1].time
	   			local desc=content[idx+1].desc
	   			local addstr=""
	   			if addStr and content[idx+1].addStr then
	   				addstr=content[idx+1].addStr
	   			end
	   			local colorTb=content[idx+1].colorTb or {}
	   			local timeStr=""
	   			if time then
	   				timeStr=G_getDataTimeStr(time)
	   			end
				-- 背景
	   			local function bgClick( ... )
	   				-- body
	   			end
			    local bgSprite=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),bgClick)
		        bgSprite:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
				if jjsjs then
					bgSprite:setContentSize(CCSizeMake(cellWidth,cellHeight+20))
				end
			    bgSprite:setAnchorPoint(ccp(0.5,0.5))
			    bgSprite:setPosition(ccp(cellWidth/2,cellHeight/2))
			    cell:addChild(bgSprite)

				-- 标题条
				local titleBg = G_addSp(bgSprite, ccp(0, G_getH(bgSprite)), "newUI_taskTitleBg.png", {anchorCcp=ccp(0, 1), childNum=0})
		        local lbY = titleBg:getPositionY()-G_getH(titleBg)/2
				local timeLb = G_addWrapLb(bgSprite, ccp(G_getW(bgSprite)-5, lbY), timeStr, G_getLS(18,16), 180, {anchorCcp=ccp(1, 0.5),lbType="right", childNum=1})

	            -- local promptLb,lbHeight=G_getRichTextLabel(desc,colorTb,20,cellWidth-200,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
	            -- promptLb:setAnchorPoint(ccp(0,1))
	            -- bgSprite:addChild(promptLb)
	            -- promptLb:setPosition(ccp(10,cellHeight-5))
				local promptLb = G_addWrapLb(bgSprite,ccp(10, lbY),desc,18,cellWidth-180,{anchorCcp=ccp(0,0.5),fColor=colorTb[1],childNum=1})
	            -- if jjsjs then
				-- 	promptLb:setPosition(10,cellHeight+5)
				-- end
				if addStr then
		            local addlb=GetTTFLabel(addstr,20)
		            addlb:setAnchorPoint(ccp(0,0.5))
		            addlb:setPosition(ccp(10,lbY-addHeight))
		            addlb:setColor(G_ColorGreenNew)
		            bgSprite:addChild(addlb,1)
		        end

	            local rewardCount=SizeOfTable(rewards)

	            local function initRewards(parent,rewardPanelH)
		            if rewards then
	            		local iconSize=80
	            		local spaceW=12
	            		for k,item in pairs(rewards) do
		                    if item then
		                    	-- 检查tableview是否滑动
                                local function checkTvScroll()
                                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                                        return true
                                    else
                                        return false
                                    end
                                end
		                        local icon,scale,iconBg=G_getItemIcon(item,iconSize,true,layerNum)--,checkTvScroll,self.tv)
		                        if icon then
		                            local px,py=(k-1)*(iconSize+spaceW)+iconSize/2,rewardPanelH*0.5-10
		                            icon:setPosition(px,py)
		                            icon:setAnchorPoint(ccp(0.5,0.5))
		                            icon:setTouchPriority(-(layerNum-1)*20-3)
		                            icon:setIsSallow(false)
		                            parent:addChild(icon,1)
		                            if item.type=="h" and item.eType=="h" then
		                            elseif item.type=="am" and item.key~="exp" then
		                            else
	                            	  	local lb=GetTTFLabel("x"..FormatNumber(item.num),20)
			                            lb:setAnchorPoint(ccp(1,0))
			                            lb:setPosition(ccp(px+iconSize/2-5,py-iconSize/2+5))
			                            parent:addChild(lb,2)
		                            end
		                            if iconFun then
		                            	iconFun(item, icon, iconBg)
		                            end
		                        end
		                    end
		            	end
		            end
		           	if rewards==nil or SizeOfTable(rewards)<1 then
		           		G_addWrapLb(parent,ccp(0, rewardPanelH*0.5-10),getlocal("ac_lbdb_log_tips"),G_getLS(20,18),cellWidth-40,{anchorCcp=ccp(0,0.5),lbType="center"})
		           	end
	            end
	            if scrollFlag==true then
	            	local isTvMoved=false
	            	local function eventHandler(handler,fn,index,cel)
					    if fn=="numberOfCellsInTableView" then     
					        return 1
					    elseif fn=="tableCellSizeForIndex" then
					        local tmpSize
					        tmpSize=CCSizeMake(rewardCount*95,cellHeight-50-addHeight)
					        return  tmpSize
					    elseif fn=="tableCellAtIndex" then
					        local cell=CCTableViewCell:new()
					        cell:autorelease()
							initRewards(cell,cellHeight-50-addHeight,true,idx+1)
					        return cell
					    elseif fn=="ccTouchBegan" then
					        isTvMoved=false
					        return true
					    elseif fn=="ccTouchMoved" then
					        isTvMoved=true
					    elseif fn=="ccTouchEnded"  then
					       
					    end
					end
            	    local function callback( ... )
				        return eventHandler(...)
				    end
				    local hd=LuaEventHandler:createHandler(callback)
				    local rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(bgSprite:getContentSize().width-60,cellHeight-50-addHeight),nil)
				    rewardTv:setPosition(ccp(30,10))
				    rewardTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
				    bgSprite:addChild(rewardTv,2)
				    rewardTv:setMaxDisToBottomOrTop(120)
				else
					initRewards(bgSprite,(cellHeight-40-addHeight))
	            end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    self.tv:setPosition(ccp(0,10))
    bgSp:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

	local minSy=150
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	topBg:setTouchPriority(-(layerNum-1)*20-5)
	local rect=CCSizeMake(G_VisibleSizeWidth,120+minSy)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(-20,size.height-60))
	self.bgLayer:addChild(topBg,2)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	bottomBg:setTouchPriority(-(layerNum-1)*20-5)
	local rect=CCSizeMake(G_VisibleSizeWidth,150+minSy)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-minSy))
	dialogBg:addChild(bottomBg)


	local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	rightBg:setTouchPriority(-(layerNum-1)*20-5)
	rightBg:setContentSize(CCSizeMake((G_VisibleSizeWidth-size.width)/2,size.height))
	rightBg:setOpacity(0)
	rightBg:setAnchorPoint(ccp(0,0))
	rightBg:setPosition(ccp(size.width,0))
	-- rightBg:setIsSallow(false) -- 点击事件透下去
	self.bgLayer:addChild(rightBg,4)

    local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	leftBg:setTouchPriority(-(layerNum-1)*20-5)
	leftBg:setContentSize(CCSizeMake((G_VisibleSizeWidth-size.width)/2,size.height))
	leftBg:setOpacity(0)
	leftBg:setAnchorPoint(ccp(1,0))
	leftBg:setPosition(ccp(0,0))
	dialogBg:addChild(leftBg,5)
    
    --确定
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if callBackHandler~=nil then
            callBackHandler()
         end
         self:close()
    end

    local sureItem=GetButtonItem6("newUI_btn5.png",cancleHandler,getlocal("ok"),22)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(size.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)
    
    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function acMingjiangpeiyangSmallDialog:initRewardsRecordDialog_jlby(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr,jjsjs)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    bgSrc = "newUI_bkg2.png"
    size = CCSizeMake(540, 720)
    inRect = CCRect(266, 60, 1, 1)
    local function touchHander()   
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()
    local recordCount=recordNum or 15
    local scrollFlag=scrollEnable or false

  	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    local titleLb=GetTTFLabelWrap(title,22,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(size.width/2,size.height-23))
    titleLb:setColor(G_ColorWhite)
    self.bgLayer:addChild(titleLb)

    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end

    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close);
    closeBtnItem:setPosition(self.bgSize.width-30,self.bgSize.height-23)
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(0,0)
    self.bgLayer:addChild(closeBtn)

    local noticeLb=GetTTFLabelWrap(getlocal("activity_xinchunhongbao_repordMax",{recordCount}),G_getLS(18, 16),CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noticeLb:setAnchorPoint(ccp(0.5,0))
    noticeLb:setPosition(ccp(size.width/2,100))
	noticeLb:setColor(ccc3(227, 139, 105))
    if recordCount>0 then
	    self.bgLayer:addChild(noticeLb)
	end
	local bgSpY = noticeLb:getPositionY()+noticeLb:getContentSize().height+10
    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),touchHander)
	bgSp:setContentSize(CCSizeMake(size.width-15,size.height-60-bgSpY))
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setPosition(ccp(size.width/2,bgSpY))
    bgSp:setOpacity(0)
    self.bgLayer:addChild(bgSp)

    local tvWidth=bgSp:getContentSize().width
    local tvHeight=bgSp:getContentSize().height
    local cellHeight=205
    local addHeight = 0
    if addStr then
    	addHeight=40
    	cellHeight=cellHeight+addHeight
    end
    local cellWidth=tvWidth
    local cellNum=SizeOfTable(content)
	if cellNum == 0 then
		G_addWrapLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height/2),getlocal("serverWarLocal_noData"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
	end
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
			if jjsjs then
				tmpSize=CCSizeMake(cellWidth,cellHeight+25)
			end
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            if content[idx+1] then
	   			local rewards=content[idx+1].award
	   			local time=content[idx+1].time
	   			local desc=content[idx+1].desc
	   			local addstr=""
	   			if addStr and content[idx+1].addStr then
	   				addstr=content[idx+1].addStr
	   			end
	   			local colorTb=content[idx+1].colorTb or {}
	   			local timeStr=""
	   			if time then
	   				timeStr=G_getDataTimeStr(time)
	   			end
				-- 背景
	   			local function bgClick( ... )
	   				-- body
	   			end
			    local bgSprite=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),bgClick)
		        bgSprite:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
				if jjsjs then
					bgSprite:setContentSize(CCSizeMake(cellWidth,cellHeight+20))
				end
			    bgSprite:setAnchorPoint(ccp(0.5,0.5))
			    bgSprite:setPosition(ccp(cellWidth/2,cellHeight/2))
			    cell:addChild(bgSprite)
			    bgSprite:setOpacity(0)

			    G_addScale9Sp(bgSprite, ccp(0, G_getH(bgSprite)), "newUI_bkg6.png", CCRect(10,10,1,1), CCSizeMake(G_getW(bgSprite), G_getH(bgSprite)-60), {anchorCcp=ccp(0,1), childNum = 1} )

				-- 标题条
				local titleBg = G_addSp(bgSprite, ccp(0, G_getH(bgSprite)), "newUI_taskTitleBg.png", {anchorCcp=ccp(0, 1), childNum=0})
		        local lbY = titleBg:getPositionY()-G_getH(titleBg)/2
				local timeLb = G_addWrapLb(bgSprite, ccp(G_getW(bgSprite)-5, lbY), timeStr, G_getLS(18,16), 180, {anchorCcp=ccp(1, 0.5),lbType="right", childNum=1})

	            -- local promptLb,lbHeight=G_getRichTextLabel(desc,colorTb,20,cellWidth-200,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
	            -- promptLb:setAnchorPoint(ccp(0,1))
	            -- bgSprite:addChild(promptLb)
	            -- promptLb:setPosition(ccp(10,cellHeight-5))
				local promptLb = G_addWrapLb(bgSprite,ccp(10, lbY),desc,18,cellWidth-180,{anchorCcp=ccp(0,0.5),fColor=colorTb[1],childNum=1})
	            -- if jjsjs then
				-- 	promptLb:setPosition(10,cellHeight+5)
				-- end
				if addStr then
		            local addlb=GetTTFLabel(addstr,20)
		            addlb:setAnchorPoint(ccp(0,0.5))
		            addlb:setPosition(ccp(10,lbY-addHeight))
		            addlb:setColor(G_ColorGreenNew)
		            bgSprite:addChild(addlb,1)
		        end

	            local rewardCount=SizeOfTable(rewards)

	            local function initRewards(parent,rewardPanelH)
		            if rewards then
	            		local iconSize=80
	            		local spaceW=12
	            		for k,item in pairs(rewards) do
	            			local p1 = FormatItem(item)[1]
	            			local p2 = FormatItem(item)[2]
	            			if p1.type=="jlby" then
	            				local p3 = p1
	            				p1=p2
	            				p2=p3
	            			end
		                    if p1 then
		                    	-- 检查tableview是否滑动
                                local function checkTvScroll()
                                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                                        return true
                                    else
                                        return false
                                    end
                                end
		                        local icon,scale=G_getItemIcon(p1,iconSize,true,layerNum)--,checkTvScroll,self.tv)
		                        if icon then
		                            local px,py=(k-1)*(iconSize+spaceW)+iconSize/2,rewardPanelH-10
		                            icon:setPosition(px,py)
		                            icon:setAnchorPoint(ccp(0.5,1))
		                            icon:setTouchPriority(-(layerNum-1)*20-3)
		                            icon:setIsSallow(false)
		                            parent:addChild(icon,1)
		                            if p1.type=="h" and p1.eType=="h" then
		                            elseif p1.type=="am" and p1.key~="exp" then
		                            else
	                            	  	local lb=GetTTFLabel("x"..FormatNumber(p1.num),20)
			                            lb:setAnchorPoint(ccp(1,0))
			                            lb:setPosition(ccp(px+iconSize/2-2,py-iconSize+2))
			                            parent:addChild(lb,2)
		                            end      
		                        end
		                    end
		                    if p2 then
		                    	-- 检查tableview是否滑动
                                local function checkTvScroll()
                                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                                        return true
                                    else
                                        return false
                                    end
                                end
                                local iconSize2 = 50
		                        local icon,scale=G_getItemIcon(p2,iconSize2,false,layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
		                        if icon then
		                            local px,py=(k-1)*(iconSize+spaceW)+iconSize/2,-6
		                            icon:setPosition(px,py)
		                            icon:setAnchorPoint(ccp(0.5,0))
		                            icon:setTouchPriority(-(layerNum-1)*20-3)
		                            icon:setIsSallow(false)
		                            parent:addChild(icon,1)
		                            local lb=GetTTFLabel("x"..FormatNumber(p2.num),18)
		                            lb:setAnchorPoint(ccp(1,0))
		                            lb:setPosition(ccp(px+iconSize/2-2,2))
		                            parent:addChild(lb,2)
		                        end
		                    end
		            	end
		            end
	            end
	            if scrollFlag==true then
	            	local isTvMoved=false
	            	local function eventHandler(handler,fn,index,cel)
					    if fn=="numberOfCellsInTableView" then     
					        return 1
					    elseif fn=="tableCellSizeForIndex" then
					        local tmpSize
					        tmpSize=CCSizeMake(rewardCount*95,cellHeight-50-addHeight)
					        return  tmpSize
					    elseif fn=="tableCellAtIndex" then
					        local cell=CCTableViewCell:new()
					        cell:autorelease()
							initRewards(cell,cellHeight-50-addHeight,true,idx+1)
					        return cell
					    elseif fn=="ccTouchBegan" then
					        isTvMoved=false
					        return true
					    elseif fn=="ccTouchMoved" then
					        isTvMoved=true
					    elseif fn=="ccTouchEnded"  then
					       
					    end
					end
            	    local function callback( ... )
				        return eventHandler(...)
				    end
				    local hd=LuaEventHandler:createHandler(callback)
				    local rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(bgSprite:getContentSize().width-60,cellHeight-50-addHeight),nil)
				    rewardTv:setPosition(ccp(30,10))
				    rewardTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
				    bgSprite:addChild(rewardTv,2)
				    rewardTv:setMaxDisToBottomOrTop(120)
				else
					initRewards(bgSprite,(cellHeight-40-addHeight))
	            end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    self.tv:setPosition(ccp(0,10))
    bgSp:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

	local minSy=150
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	topBg:setTouchPriority(-(layerNum-1)*20-5)
	local rect=CCSizeMake(G_VisibleSizeWidth,120+minSy)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(-20,size.height-60))
	self.bgLayer:addChild(topBg,2)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	bottomBg:setTouchPriority(-(layerNum-1)*20-5)
	local rect=CCSizeMake(G_VisibleSizeWidth,150+minSy)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-minSy))
	dialogBg:addChild(bottomBg)


	local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	rightBg:setTouchPriority(-(layerNum-1)*20-5)
	rightBg:setContentSize(CCSizeMake((G_VisibleSizeWidth-size.width)/2,size.height))
	rightBg:setOpacity(0)
	rightBg:setAnchorPoint(ccp(0,0))
	rightBg:setPosition(ccp(size.width,0))
	-- rightBg:setIsSallow(false) -- 点击事件透下去
	self.bgLayer:addChild(rightBg,4)

    local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	leftBg:setTouchPriority(-(layerNum-1)*20-5)
	leftBg:setContentSize(CCSizeMake((G_VisibleSizeWidth-size.width)/2,size.height))
	leftBg:setOpacity(0)
	leftBg:setAnchorPoint(ccp(1,0))
	leftBg:setPosition(ccp(0,0))
	dialogBg:addChild(leftBg,5)
    
    --确定
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if callBackHandler~=nil then
            callBackHandler()
         end
         self:close()
    end

    local sureItem=GetButtonItem6("newUI_btn5.png",cancleHandler,getlocal("ok"),22)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(size.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)
    
    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function acMingjiangpeiyangSmallDialog:initSearchRewardsDialog(bgSrc,size,fullRect,inRect,title,content,istouch,isuseami,layerNum,callBackHandler,isSizeAmi,isOneByOne,isTip,isRoulette,isRefitTank,msgContent,isAddDesc,addDesc,isRebates,isJunshijiangtan,isVip,isXxjl,addDestr,addDestr2,opacity)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    self.isSizeAmi=isSizeAmi
    local function touchHander()
    
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHander)
    if self.isSizeAmi==true then
        dialogBg:setOpacity(150)
    end
    if opacity then
      dialogBg:setOpacity(opacity)
    end
    
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    
    local lbSize=16
    local pos1 = 0
    local pos2 = 20
    local pos3 = 10
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" then
        lbSize =22
        pos1 =0
        pos2 =0
        pos3 =0
    end

    local titleLb=GetTTFLabelWrap(title,25,CCSizeMake(size.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-55-pos1))
    dialogBg:addChild(titleLb)
    
    if addDestr2 then
      titleLb:setPosition(ccp(size.width/2,size.height-40-pos1))
      local headTip=GetTTFLabelWrap(addDestr2,25,CCSizeMake(size.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      headTip:setAnchorPoint(ccp(0.5,0.5))
      headTip:setPosition(ccp(size.width/2,size.height-70-pos1))
      dialogBg:addChild(headTip)
      headTip:setColor(G_ColorYellowPro)
    end
    local cellWidth=490
    local cellHeight=120
    local isMoved=false

    if isOneByOne==true and type(content)=="table" and SizeOfTable(content)>1 then
        self.message={}
    else
        self.message=content
    end
   
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(self.message)
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local item=self.message[idx+1] or {}
            if item and item.isOnlyText then
            	local color=G_ColorWhite
            	local fontSize=25
            	local alignment=kCCTextAlignmentCenter
            	if item.alignment then
            		alignment=item.alignment
            	end
            	if item.color then
            		color=item.color
            	end
            	if item.fontSize then
            		fontSize=item.fontSize
            	end
            	if item.icon then
            		local icon=CCSprite:createWithSpriteFrameName(item.icon)
            		icon:setPosition(ccp(80,cellHeight/2))
            		cell:addChild(icon)

            		if item.text then
	    		        local textLb=GetTTFLabelWrap(item.text,fontSize,CCSizeMake(cellWidth-160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		                textLb:setAnchorPoint(ccp(0,0.5))
		                textLb:setPosition(ccp(150,cellHeight/2))
		                cell:addChild(textLb,1)
		                textLb:setColor(color)
	            	end
	            	return cell
            	end
            	if item.text then
    		        local textLb=GetTTFLabelWrap(item.text,fontSize,CCSizeMake(cellWidth,0),alignment,kCCVerticalTextAlignmentCenter)
	                textLb:setAnchorPoint(ccp(0.5,0.5))
	                textLb:setPosition(ccp(cellWidth*0.5,cellHeight/2))
	                cell:addChild(textLb,1)
	                textLb:setColor(color)
            	end

                return cell
            end
            if item then
	          	local award=item.award
	            local point=item.point
	            if award and award.name then
	                local width=0
	                local iconSize=100
	                local icon
	                if award.type and award.type=="h" then
	                    icon = G_getItemIcon(award,iconSize,false,layerNum)
	                elseif award.type and award.type=="e" then
	                    if award.eType then
	                        if award.eType=="a" then
	                            icon = accessoryVoApi:getAccessoryIcon(award.key,80,iconSize)
	                        elseif award.eType=="f" then
	                            icon = accessoryVoApi:getFragmentIcon(award.key,80,iconSize)
	                        elseif award.pic and award.pic~="" then
	                            icon = CCSprite:createWithSpriteFrameName(award.pic)
	                        end
	                    end
	                elseif award.type and award.type=="word" then
	                   icon=CCSprite:createWithSpriteFrameName(award.pic)
	                elseif award.equipId then
	                    local eType=string.sub(award.equipId,1,1)
	                    if eType=="a" then
	                        icon = accessoryVoApi:getAccessoryIcon(award.equipId,80,iconSize)
	                    elseif eType=="f" then
	                        icon = accessoryVoApi:getFragmentIcon(award.equipId,80,iconSize)
	                    elseif eType=="p" then
	                        icon = CCSprite:createWithSpriteFrameName(accessoryCfg.propCfg[award.equipId].icon)
	                    end
	                elseif award.type and award.type == "badge" then
			            local afType=string.sub(award.key,1,2)
			            if afType == "mf" then
			                icon = medalVoApi:getMedalFragmentIcon(award.key,false,showInfoHandler)
			            elseif afType == "mw" then
			                icon = medalVoApi:getMedalCfgIcon(award.key,showInfoHandler)
			            elseif award.pic and award.pic~="" then
			                icon = CCSprite:createWithSpriteFrameName(award.pic)
			            end
			        elseif award.pic and award.pic~="" then
	                    if award.key and award.key == "p677" then
	                        icon = GetBgIcon(award.pic,nil,nil,80,100)
	                    elseif award.type and award.type=="p" then
	                      icon = G_getItemIcon(award,iconSize,false,layerNum)
	                    elseif award.type and award.type=="se2" then
	                      icon = G_getItemIcon(award,iconSize,false,layerNum)
	                    elseif award.type=="f" or award.type=="m" or award.type=="n" or award.type=="am" or award.type=="aw" or award.type=="dsv" or award.type=="goodsproce" then
							icon = G_getItemIcon(award,iconSize,false,layerNum)
						elseif award.type and award.type=="minister" then
							icon = G_getItemIcon(award,iconSize,false,layerNum)
						elseif award.type and award.type=="tac" then
							icon = G_getItemIcon(award,iconSize,false,layerNum)
						elseif award.type and award.type=="overload" then
							icon = G_getItemIcon(award,iconSize,false,layerNum)
	                    else
	                        icon = CCSprite:createWithSpriteFrameName(award.pic)
	                    end
	                end
	                
	                local descStr=""
	                if icon then
	                    icon:setAnchorPoint(ccp(0.5,0.5))
	                    local scale=iconSize/icon:getContentSize().width
	                    icon:setScale(scale)
	                    icon:setPosition(ccp(width+iconSize/2,cellHeight/2))
	                    
	                    if isRefitTank==true and point==1 then
	                        G_addRectFlicker(icon,1.4*(icon:getContentSize().width/iconSize),1.4*(icon:getContentSize().width/iconSize))
	                    end
	                    cell:addChild(icon,1)
	                    local rewardLb
	                    if msgContent and SizeOfTable(msgContent)>0 then
	                        icon:setPosition(ccp(width+iconSize/2+30,cellHeight/2))

	                        local showData=msgContent[idx+1]
	                        local showStr
	                        local color=G_ColorWhite
	                        if type(showData)=="table" then
	                            showStr=showData[1]
	                            color=showData[2]
	                        else
	                            showStr=showData
	                        end
	                        rewardLb=GetTTFLabelWrap(showStr,lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	                        if color then
	                            rewardLb:setColor(color)
	                        end
	                    elseif isTip==true then
	                        rewardLb=GetTTFLabelWrap(getlocal("activity_equipSearch_desc_tip",{award.name,award.num,point}),lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	                    elseif isVip==true then
	                          rewardLb=GetTTFLabelWrap(getlocal("vip_tequanlibao_geshihua",{award.name,award.num}),lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	                    elseif award.type=="p" and award.equipId then
	                        local eType=string.sub(award.equipId,1,1)
	                        if (eType=="a" or eType=="f") and award.equipId~="f0" then
	                            if isRoulette==true then
	                                descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
	                            elseif isRefitTank==true then
	                                descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
	                            elseif isAddDesc==true then
	                                descStr=getlocal("active_kuangnuzhishi_getreward",{award.name,"*"..award.num,addDesc,"*"..point})
	                            else
	                                descStr=getlocal("activity_equipSearch_reward_inbag",{award.name,award.num,point})
	                            end
	                            rewardLb=GetTTFLabelWrap(descStr,lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	                        else
	                            if isRoulette==true then
	                                descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
	                            elseif isRefitTank==true then
	                                descStr=getlocal("activity_equipSearch_reward",{award.name,award.num,point})
	                            elseif isAddDesc==true then
	                                descStr=getlocal("active_kuangnuzhishi_getreward",{award.name,award.num,addDesc,"*"..point})
	                            else
	                                descStr=getlocal("activity_equipSearch_reward",{award.name,award.num,point})
	                            end
	                            rewardLb=GetTTFLabelWrap(descStr,lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	                        end
	                    else
	                        if isRoulette==true then
	                            descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
	                        elseif isRefitTank==true then
	                            descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
	                        elseif isAddDesc==true then
	                            descStr=getlocal("active_kuangnuzhishi_getreward",{award.name,"*"..award.num,addDesc,"*"..point})
	                        elseif isRebates == true then
	                            local vo = activityVoApi:getActivityVo("shengdankuanghuan")
	                            local strLb ="activity_shengdankuanghuan_RebatesAllRewardTip"
	                            if vo and acShengdankuanghuanVoApi:getVersion()~=nil and acShengdankuanghuanVoApi:getVersion() ==3 then
	                              strLb="activity_munitionsSacles_RebatesAllRewardTip"
	                            end
	                            descStr=getlocal(strLb,{award.name,point,award.num})
	                        elseif isJunshijiangtan == true then
	                            descStr=getlocal("active_junshijiangtan_getreward",{award.name,award.num,award.point})
	                        elseif isXxjl==true then
	                            descStr=getlocal("activity_meteoriteLanding_reward",{award.name,award.num,point})
	                        else
	                            descStr=getlocal("activity_equipSearch_reward",{award.name,award.num,point})
	                        end
	                        rewardLb=GetTTFLabelWrap(descStr,lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	                    end
	                    rewardLb:setAnchorPoint(ccp(0,0.5))
	                    rewardLb:setPosition(ccp(width+iconSize+10+30,cellHeight/2-pos2))
	                    cell:addChild(rewardLb,1)

	                    if addDestr then
	                      local addStr = addDestr[idx+1]
	                      if addStr then
	                        rewardLb:setPosition(ccp(width+iconSize+10+30,cellHeight/2-pos2+20))

	                        local addStrLb=GetTTFLabelWrap(addStr,lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	                        addStrLb:setAnchorPoint(ccp(0,0.5))
	                        addStrLb:setPosition(ccp(width+iconSize+10+30,cellHeight/2-pos2-20))
	                        cell:addChild(addStrLb,1)
	                        addStrLb:setColor(G_ColorYellowPro)
	                      end
	                    end          
	                end
	            end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(tvCallBack)
    local isEnd=true
    if isTip==true or isVip==true then
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,520),nil)
        self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
        self.tv:setPosition(ccp(60/2,45))
        self.bgLayer:addChild(self.tv,2)
        self.tv:setMaxDisToBottomOrTop(120)
    else
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,460),nil)
        self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
        self.tv:setPosition(ccp(60/2,105))
        self.bgLayer:addChild(self.tv,2)
        self.tv:setMaxDisToBottomOrTop(120)
        --确定
        local function confirmHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if isEnd==true then
                if callBackHandler~=nil then
                    callBackHandler()
                end
                self:close()
            elseif isEnd==false then
                if self and self.bgLayer and self.tv then
                    self.bgLayer:stopAllActions()
                    self.message=content
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    -- recordPoint.y=0
                    -- self.tv:recoverToRecordPoint(recordPoint)
                    tolua.cast(self.sureBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ok"))
                end
                isEnd=true
            end
        end
        self.sureBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",confirmHandler,1,getlocal("ok"),25,11)
        local sureMenu=CCMenu:createWithItem(self.sureBtn);
        sureMenu:setPosition(ccp(size.width/2,60-pos3))
        sureMenu:setTouchPriority(-(layerNum-1)*20-3);
        dialogBg:addChild(sureMenu)
        if SizeOfTable(content)>1 then
            isEnd=false
            tolua.cast(self.sureBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("gemCompleted"))
        end
    end
    
    local function touchLuaSpr()
        if self.isTouch==true and isMoved==false then
            if self.bgLayer~=nil then
                PlayEffect(audioCfg.mouseClick)
                self:close()
            end
        end
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    if isOneByOne==true and type(content)=="table" and SizeOfTable(content)>1 then
        local acArr=CCArray:create()
        for k,v in pairs(content) do
            local function showNextMsg()
                if self and self.tv and v then
                	local item=G_clone(v)
                	if item.isOnlyText then
                        table.insert(self.message,item)
                    else
            	       	local award=item.award
	                    local point=item.point
                        local index=item.index
	                    local pBen  
	                    if award and award.name then
	                        table.insert(self.message,item)
		                    if award.pBen then
		                        pBen = award.pBen
		                    end
	                    end
                	end
                    self.tv:insertCellAtIndex(k-1)
                    if k==SizeOfTable(content) then
                        tolua.cast(self.sureBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ok"))
                        isEnd=true
                    end
                    if callBackHandler~=nil and isRefitTank==nil and isAddDesc==nil then
                        callBackHandler(index,pBen)
                    end
                end
            end
            local callFunc1=CCCallFuncN:create(showNextMsg)
            local delay=CCDelayTime:create(0.5)
            acArr:addObject(delay)
            acArr:addObject(callFunc1)
        end
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)

    end
end
