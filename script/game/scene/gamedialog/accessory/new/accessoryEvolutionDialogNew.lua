--配件突破的面板
accessoryEvolutionDialog=smallDialog:new()

function accessoryEvolutionDialog:new(tankID,partID)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.tankID=tankID
	nc.partID=partID
	nc.data=accessoryVoApi:getAccessoryByPart(tankID,partID)
	nc.dialogWidth=580
	nc.dialogHeight=860
	return nc
end

function accessoryEvolutionDialog:init(layerNum)
	self.isTouch=nil
	self.layerNum=layerNum
	--CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	--CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	--CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acFirstRechargenew.plist")
	--CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	--CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	local function close()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)

    local titleSize=30
    local offX=0
    if G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
        titleSize=25
        offX=20
    end
	local titleLb=GetTTFLabel(getlocal("accessory_evolution"),titleSize)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2-offX,self.dialogHeight-titleLb:getContentSize().height-5))
	dialogBg:addChild(titleLb,1)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self.srcID = self.data.type
	self.destID = self.data:getConfigData("breach").get

	self:initUp()
	self:initDown()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

--初始化面板的上半部分，突破前后的图标和动画
function accessoryEvolutionDialog:initUp()
	local posY=self.dialogHeight - 210
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local upBg=CCSprite:create("public/hero/heroequip/equipBigBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	upBg:setScale((self.dialogWidth - 10)/upBg:getContentSize().width)
	upBg:setPosition(self.dialogWidth/2,posY)
	self.bgLayer:addChild(upBg)
	local srcBg=CCSprite:createWithSpriteFrameName("accessoryRoundBg.png")
	srcBg:setPosition(130,posY)
	self.bgLayer:addChild(srcBg)
	local function onClickSrcIcon()
		self:showAccessoryInfo(self.data)
	end
	local srcIcon=accessoryVoApi:getAccessoryIconNew(self.srcID,70,100,onClickSrcIcon)
	srcIcon:setTouchPriority(-(self.layerNum-1)*20-2)
	srcIcon:setPosition(130,posY)
	self.bgLayer:addChild(srcIcon)
	local rankTip=CCSprite:createWithSpriteFrameName("IconLevel.png")
	local rankLb=GetTTFLabel(self.data.rank,30)
	rankLb:setPosition(ccp(rankTip:getContentSize().width/2,rankTip:getContentSize().height/2))
	rankTip:addChild(rankLb)
	rankTip:setScale(0.5)
	rankTip:setAnchorPoint(ccp(0,1))
	rankTip:setPosition(ccp(0,100))
	srcIcon:addChild(rankTip)
	local lvLb=GetTTFLabel(getlocal("fightLevel",{self.data.lv}),20)
	lvLb:setAnchorPoint(ccp(1,0))
	lvLb:setPosition(ccp(85,5))
	srcIcon:addChild(lvLb)
	local beforeLb=GetTTFLabel(getlocal("accessory_evolutionBefore"),25)
	beforeLb:setPosition(130,posY - 50 - 40)
	local beforeBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryOperateNameBg.png",CCRect(20,0,153,35),function ( ... )end)
	beforeBg:setContentSize(CCSizeMake(beforeLb:getContentSize().width + 60,beforeLb:getContentSize().height + 16))
	beforeBg:setPosition(130,posY - 50 - 40)
	self.bgLayer:addChild(beforeBg)
	self.bgLayer:addChild(beforeLb)


	local destBg=CCSprite:createWithSpriteFrameName("accessoryRoundBg.png")
	destBg:setPosition(self.dialogWidth - 130,posY)
	self.bgLayer:addChild(destBg)
	local function onClickDestIcon()
		local aVo=accessoryVo:new()
		aVo:initWithData({self.destID,0,0})
		self:showAccessoryInfo(aVo)
	end
	local destIcon=accessoryVoApi:getAccessoryIconNew(self.destID,70,100,onClickDestIcon)
	destIcon:setTouchPriority(-(self.layerNum-1)*20-2)
	destIcon:setPosition(self.dialogWidth - 130,posY)
	self.bgLayer:addChild(destIcon)
	local rankTip=CCSprite:createWithSpriteFrameName("IconLevel.png")
	local rankLb=GetTTFLabel(0,30)
	rankLb:setPosition(ccp(rankTip:getContentSize().width/2,rankTip:getContentSize().height/2))
	rankTip:addChild(rankLb)
	rankTip:setScale(0.5)
	rankTip:setAnchorPoint(ccp(0,1))
	rankTip:setPosition(ccp(0,100))
	destIcon:addChild(rankTip)
	local lvLb=GetTTFLabel(getlocal("fightLevel",{0}),20)
	lvLb:setAnchorPoint(ccp(1,0))
	lvLb:setPosition(ccp(85,5))
	destIcon:addChild(lvLb)
	local afterLb=GetTTFLabel(getlocal("accessory_evolutionAfter"),25)
	afterLb:setPosition(self.dialogWidth - 130,posY - 50 - 40)
	local afterBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryOperateNameBg.png",CCRect(20,0,153,35),function ( ... )end)
	afterBg:setContentSize(CCSizeMake(afterLb:getContentSize().width + 60,afterLb:getContentSize().height + 16))
	afterBg:setPosition(self.dialogWidth - 130,posY - 50 - 40)
	self.bgLayer:addChild(afterBg)
	self.bgLayer:addChild(afterLb)

	local upSignSp = CCSprite:createWithSpriteFrameName("accessoryEvolution_sign.png")
	upSignSp:setFlipY(true)
	upSignSp:setAnchorPoint(ccp(0.5,1))
	upSignSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,posY+70))
	self.bgLayer:addChild(upSignSp)

	local bottomSignSp = CCSprite:createWithSpriteFrameName("accessoryEvolution_sign.png")
	bottomSignSp:setAnchorPoint(ccp(0.5,0))
	bottomSignSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,posY-70))
	self.bgLayer:addChild(bottomSignSp)

	self.mvTb={}
	local startX=self.dialogWidth/2 - 42
	for i=1,3 do
		self.mvTb[i]={}
		local sp1=CCSprite:createWithSpriteFrameName("accessoryArrow1.png")
		sp1:setPosition(startX + (i - 1)*42,posY)
		self.bgLayer:addChild(sp1)
		self.mvTb[i][1]=sp1
		local sp2=CCSprite:createWithSpriteFrameName("accessoryArrow2.png")
		sp2:setOpacity(0)
		sp2:setPosition(startX + (i - 1)*42,posY)
		self.bgLayer:addChild(sp2)
		self.mvTb[i][2]=sp2
	end
	self.actionSp=0
	local function onActionEnd()
		self.actionSp=self.actionSp + 1
		if(self.actionSp>3)then
			self.actionSp=1
		end
		local fadeOut=CCFadeOut:create(0.5)
		local delay=CCDelayTime:create(0.5)
		local callFunc=CCCallFunc:create(onActionEnd)
		local fadeIn=CCFadeIn:create(0.5)
		local acArr2=CCArray:create()
		acArr2:addObject(fadeIn)
		acArr2:addObject(delay)
		acArr2:addObject(fadeOut)
		local seq2=CCSequence:create(acArr2)
		self.mvTb[self.actionSp][2]:runAction(seq2)
		local acArr=CCArray:create()
		acArr:addObject(fadeOut)
		acArr:addObject(delay)
		acArr:addObject(callFunc)
		acArr:addObject(fadeIn)
		local seq=CCSequence:create(acArr)
		self.mvTb[self.actionSp][1]:runAction(seq)
	end
	onActionEnd()

	local functionStr = getlocal("upgrade").."、"..getlocal("smelt")
	--if base.succinct==1 then
		--functionStr = functionStr.."、"..getlocal("purifying")
	--end
	--if base.accessoryBind==1 then
		--functionStr = functionStr.."、"..getlocal("bindText")
	--end
	local descLb=GetTTFLabelWrap(getlocal("accessory_evolutionDesc",{functionStr}),25,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	descLb:setColor(G_ColorRed)
	descLb:setPosition(self.dialogWidth/2,posY - 200)
	self.bgLayer:addChild(descLb)
	local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
	lineSp:setScale(self.dialogWidth/lineSp:getContentSize().width)
	lineSp:setPosition(ccp(self.dialogWidth/2,posY - 275))
	self.bgLayer:addChild(lineSp)
end

--初始化面板的下半部分，材料之类
function accessoryEvolutionDialog:initDown()
	local posY=self.dialogHeight - 510
	local costBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(30,0,60,36),function ( ... )end)
	costBg:setContentSize(CCSizeMake(self.dialogWidth - 40,40))
	costBg:setPosition(self.dialogWidth/2,posY)
	self.bgLayer:addChild(costBg)
	local costTitle=GetTTFLabel(getlocal("alien_tech_consume_material"),28)
	costTitle:setColor(G_ColorGreen)
	costTitle:setPosition(self.dialogWidth/2,posY)
	self.bgLayer:addChild(costTitle)

	local function onEvolution()
		self:evolution()
	end
	self.evolutionItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",onEvolution,nil,getlocal("accessory_evolution2"),30)	
	local menuBtn=CCMenu:createWithItem(self.evolutionItem)
	menuBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	menuBtn:setPosition(ccp(self.dialogWidth/2,60))
	self.bgLayer:addChild(menuBtn)

	local needProps={e={}}
	if(self.data:getConfigData("breach").props)then
		for pid,num in pairs(self.data:getConfigData("breach").props) do
			needProps.e[pid]=num
		end
	end
	if(self.data:getConfigData("breach").fragment)then
		for fid,num in pairs(self.data:getConfigData("breach").fragment) do
			needProps.e[fid]=num
		end
	end
	needProps=FormatItem(needProps)
	local function sortFunc(a,b)
		if(a.type==b.type)then
			if(a.eType==b.eType)then
				local aIndex=tonumber(string.sub(a.id,2))
				local bIndex=tonumber(string.sub(b.id,2))
				return aIndex<bIndex
			else
				return a.eType<b.eType
			end
		else
			return a.type<b.type
		end
	end
	table.sort(needProps,sortFunc)
	local length=#needProps
	local unitWidth=(self.dialogWidth - 40)/length
	local startX=20
	local canCompose=true
	for i=1,length do
		local icon=G_getItemIcon(needProps[i],100,true,self.layerNum)
		icon:setTouchPriority(-(self.layerNum-1)*20-2)
		icon:setPosition(startX + unitWidth*(i - 0.5),posY - 80)
		self.bgLayer:addChild(icon)
		local needNum=needProps[i].num
		local hasNum
		if(needProps[i].eType=="f")then
			local fVo=accessoryVoApi:getFragmentByID(needProps[i].key)
			if(fVo)then
				hasNum=fVo.num
			else
				hasNum=0
			end
		elseif(needProps[i].eType=="p")then
			hasNum=accessoryVoApi:getPropNums()[needProps[i].key] or 0
		end
		local numLb=GetTTFLabel(hasNum.."/"..needNum,25)
		if(hasNum<needNum)then
			numLb:setColor(G_ColorRed)
			canCompose=false
		else
			numLb:setColor(G_ColorGreen)
		end
		numLb:setPosition(ccp(startX + unitWidth*(i - 0.5),posY - 145))
		self.bgLayer:addChild(numLb)
	end
	local needRank=self.data:getConfigData("breach").blvl or 0
	local rankDescLb
	if(needRank>0)then
		rankDescLb=GetTTFLabelWrap(getlocal("accessory_evolutionError2",{needRank}),25,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		rankDescLb:setPosition(self.dialogWidth/2,posY - 205)
		self.bgLayer:addChild(rankDescLb)
	end
	if(self.data.rank<needRank)then
		canCompose=false
		if(rankDescLb)then
			rankDescLb:setColor(G_ColorRed)
		end
	else
		if(rankDescLb)then
			rankDescLb:setColor(G_ColorGreen)
		end
	end
	self.evolutionItem:setEnabled(canCompose)
end

function accessoryEvolutionDialog:showAccessoryInfo(data)
	local name=getlocal("accessory_quality_"..data:getConfigData("quality"),{getlocal(data:getConfigData("name"))})
	local lv=getlocal("accessory_lv",{data.lv})
	local rank=getlocal("accessory_rank",{data.rank})
	local tabStr = {rank,lv,"\n",name,"\n"}
	local tabColor = {G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorGreen,G_ColorWhite}

	local attTb=data:getAtt()
	local attTypeTb=data:getConfigData("attType")
	local attEffectTb=accessoryCfg.attEffect
	local attStrTb={}
	for k,v in pairs(attTypeTb) do
		local effectStr
		if(attEffectTb[tonumber(v)]==1)then
			effectStr=string.format("%.2f",attTb[k]).."%%"
		else
			effectStr=attTb[k]
		end
		local attStr=getlocal("accessory_attAdd_"..v,{effectStr})
		table.insert(tabStr,1,attStr)
		table.insert(tabColor,1,G_ColorWhite)
	end
	table.insert(tabStr,1,"\n")
	table.insert(tabColor,1,nil)
	table.insert(tabStr,1,getlocal("accessory_gsAdd",{data:getGS()}))
	table.insert(tabColor,1,G_ColorGreen)
	local tankStr
	local tankID=data:getConfigData("tankID")
	if(tankID==1)then
		tankStr=getlocal("tanke")
	elseif(tankID==2)then
		tankStr=getlocal("jianjiche")
	elseif(tankID==3)then
		tankStr=getlocal("zixinghuopao")
	elseif(tankID==4)then
		tankStr=getlocal("huojianche")
	end
	local fitStr=getlocal("accessory_fit_part",{tankStr})
	table.insert(tabStr,1,fitStr)
	table.insert(tabColor,1,G_ColorWhite)
	table.insert(tabStr,1,"\n")
	table.insert(tabColor,1,nil)
	local td=smallDialog:new()
	local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
	sceneGame:addChild(dialog,self.layerNum+1)
end

function accessoryEvolutionDialog:evolution()
	local function callback()
		if(self.evolutionItem)then
			self.evolutionItem:setEnabled(false)
		end
		local posX,posY=130,self.dialogHeight - 210
		local oldMv=CCParticleSystemQuad:create("public/accessoryContract.plist")
		oldMv.positionType=kCCPositionTypeFree
		oldMv:setScale(2)
		oldMv:setPosition(ccp(posX,posY))
		self.bgLayer:addChild(oldMv)
		local delay1=CCDelayTime:create(0.5)
		local function onDelay1()
			local newMv=CCParticleSystemQuad:create("public/accessoryContract.plist")
			newMv.positionType=kCCPositionTypeFree
			newMv:setScale(2)
			newMv:setPosition(ccp(self.dialogWidth - posX,posY))
			self.bgLayer:addChild(newMv)
		end
		local delayFunc1=CCCallFunc:create(onDelay1)
		local delay2=CCDelayTime:create(0.5)
		local function onDelay2()
			local result={}
			local name=getlocal("accessory_quality_"..accessoryCfg.aCfg[self.destID].quality,{getlocal(accessoryCfg.aCfg[self.destID].name)})
			table.insert(result,getlocal("item_number",{name,1}))
			local prop,resource=accessoryVoApi:getEvolutionReturn(self.data)
			for pid,num in pairs(prop) do
				if(num>0)then
					table.insert(result,getlocal("item_number",{getlocal(accessoryCfg.propCfg[pid].name),FormatNumber(num)}))
				end
			end
			if(resource>0)then
				table.insert(result,getlocal("item_number",{getlocal("money"),FormatNumber(resource)}))
			end
			local str=getlocal("accessory_evolutionSuccess",{"\n"..table.concat(result,"\n")})
			smallDialog:showTableViewSure("PanelHeaderPopup.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),str,true,self.layerNum+1,nil,true)
			self:close()
		end
		local delayFunc2=CCCallFunc:create(onDelay2)
		local acArr=CCArray:create()
		acArr:addObject(delay1)
		acArr:addObject(delayFunc1)
		acArr:addObject(delay2)
		acArr:addObject(delayFunc2)
		local seq=CCSequence:create(acArr)
		self.bgLayer:runAction(seq)
	end
	accessoryVoApi:evolution(self.tankID,self.partID,callback)
end

function accessoryEvolutionDialog:dispose()
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroequip/equipBigBg.jpg")
	self.mvTb=nil
end