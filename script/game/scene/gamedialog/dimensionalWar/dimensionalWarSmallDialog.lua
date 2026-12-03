--战场的小面板
dimensionalWarSmallDialog=smallDialog:new()
function dimensionalWarSmallDialog:new(type)
	local nc = {}
	setmetatable(nc,self)
	self.__index =self
	nc.type=type
	return nc
end

function dimensionalWarSmallDialog:init(layerNum,parent)
	self.isTouch=nil
	self.layerNum=layerNum
	self.dialogLayer=CCLayer:create()
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	if(self.type==1 or self.type==2 or self.type==6)then
		self.dialogLayer:setTouchPriority(-(layerNum-1)*20-5)
	end
	self.dialogLayer:setBSwallowsTouches(true)
	if(self.type==1)then
		self:initOperate()
	elseif(self.type==2)then
		self.eventTickIndex=0
		self:initEvent()
	elseif(self.type==3)then
		self:initZombie()
	elseif(self.type==4)then
		self.pointTickIndex=0
		self.overTickIndex=0
		self:initGameOver()
	elseif(self.type==5)then
		self.pointTickIndex=0
		self.surviverTickIndex=0
		self:initSurviverOver()
	elseif(self.type==6)then
		self.loadingTickIndex=0
		self.loadingTextIndex=1
		self.loadingFastTickIndex=0
		self:initLoading()
	end
	self.dialogLayer:addChild(self.bgLayer,1)
	self:show()
	base:addNeedRefresh(self)
	if(parent)then
		parent:addChild(self.dialogLayer,5)
	else
		sceneGame:addChild(self.dialogLayer,self.layerNum)
	end
	return self.dialogLayer
end

--操作面板
function dimensionalWarSmallDialog:initOperate()
	self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-5)
	self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.bgLayer:setAnchorPoint(ccp(0,0))
	self.bgLayer:setPosition(ccp(G_VisibleSizeWidth,0))
	self.bgLayer:runAction(CCMoveTo:create(0.8,ccp(0,0)))

    local titleLb=GetTTFLabel(getlocal("dimensionalWar_operateTime"),G_t9)
    
    local titleBg = CCSprite:createWithSpriteFrameName("dwTitleBgBlue.png")
	-- local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("accessoryOperateNameBg.png",CCRect(20,0,153,35),function ( ... )end)
	-- titleBg:setContentSize(CCSizeMake(titleLb:getContentSize().width + 60,titleLb:getContentSize().height + 16))
	titleBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 + 285)
	self.bgLayer:addChild(titleBg)
	
	titleLb:setPosition(getCenterPoint(titleBg))
	titleBg:addChild(titleLb)

	local timeLb=GetTTFLabel(dimensionalWarFightVoApi:getCountDown(),32)
	timeLb:setTag(101)
	-- timeLb:setColor(G_ColorYellowPro)
	timeLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 + 230)
	self.bgLayer:addChild(timeLb)

	local blueBg=LuaCCScale9Sprite:createWithSpriteFrameName("dwLoadingBg.png",CCRect(183,20,1,1),function ( ... )end)
	blueBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40,350))
	blueBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:addChild(blueBg)

	local actions=dimensionalWarFightVoApi:getAction()
	local function onClickOperate(object,name,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		local index=tag or 1
		self.operateType=actions[index]
		if(self.selectBorder)then
			self.selectBorder:removeFromParentAndCleanup(true)
		end
		self.selectBorder=CCSprite:createWithSpriteFrameName("dwActionBgSelected.png")
		-- self.selectBorder:setContentSize(CCSizeMake(165,306))
		local operateBg=tolua.cast(self.bgLayer:getChildByTag(tag),"CCSprite")
		if(operateBg)then
			self.selectBorder:setPosition(getCenterPoint(operateBg))
			operateBg:addChild(self.selectBorder)
		end
	end
	local function onInfo(object,name,tag)
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		local index=tag or 1
		local operateType=actions[index]
		local td=smallDialog:new()
		local cfgKey
		if(operateType==101)then
			cfgKey="battle"
		else
			for k,v in pairs(userWarCfg.cardsName) do
				if(v==operateType)then
					cfgKey=k
					break
				end
			end
		end
		local energyStr,gemStr
		if(userWarCfg[cfgKey].cost["energy"])then
			energyStr=userWarCfg[cfgKey].cost["energy"]
		else
			energyStr=""
		end
		if(userWarCfg[cfgKey].cost["gems"])then
			gemStr=userWarCfg[cfgKey].cost["gems"]
		else
			gemStr=""
		end
		local param
		if(operateType==4)then
			param={gemStr}
		else
			param={energyStr,gemStr}
		end
		local tabStr = {" ",getlocal("dimensionalWar_operateDesc"..operateType,param)," "}
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28)
		sceneGame:addChild(dialog,self.layerNum+1)
	end
	local length=#actions
	for i=1,length do
		local operateBg=LuaCCSprite:createWithSpriteFrameName("dwActionBg.png",onClickOperate)
		operateBg:setTag(i)
		operateBg:setTouchPriority(-(self.layerNum-1)*20-6)
		operateBg:setPosition(40 + 560/length*(i - 1) + 560/length/2,G_VisibleSizeHeight/2)
		self.bgLayer:addChild(operateBg)
		local operateType=actions[i]
        local lbSize=25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            lbSize=20
        end
		local operateLb=GetTTFLabelWrap(getlocal("dimensionalWar_operateAct"..operateType),lbSize,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
		operateLb:setPosition(operateBg:getContentSize().width/2,210)
		operateBg:addChild(operateLb,10)
		local icon=CCSprite:createWithSpriteFrameName("dwAction"..operateType..".png")
		icon:setPosition(ccp(operateBg:getContentSize().width/2,operateBg:getContentSize().height/2 + 30))
		operateBg:addChild(icon,1)

		--？号图标，舰队不显示
		local infoIcon=LuaCCSprite:createWithSpriteFrameName("questionMark.png",onInfo)
		infoIcon:setTag(i)
		infoIcon:setTouchPriority(-(self.layerNum-1)*20-7)
		infoIcon:setPosition(operateBg:getContentSize().width - 30,operateBg:getContentSize().height - 30)
		operateBg:addChild(infoIcon,1)
		local rotate1=CCRotateTo:create(0.2,30)
		local rotate2=CCRotateTo:create(0.4,-30)
		local rotate3=CCRotateTo:create(0.2,0)
		local delay=CCDelayTime:create(0.5)
		local acArr=CCArray:create()
		acArr:addObject(rotate1)
		acArr:addObject(rotate2)
		acArr:addObject(rotate3)
		acArr:addObject(delay)
		local seq=CCSequence:create(acArr)
		infoIcon:runAction(CCRepeatForever:create(seq))
		local cfgKey
		if(operateType==101)then
			cfgKey="battle"
		else
			for k,v in pairs(userWarCfg.cardsName) do
				if(v==operateType)then
					cfgKey=k
					break
				end
			end
		end
		local energyStr
		if(userWarCfg[cfgKey].cost["energy"])then
			energyStr=getlocal("dimensionalWar_energy",{"-"..userWarCfg[cfgKey].cost["energy"]})
		end
		local ssz = 25
		if G_getCurChoseLanguage()=="ru" then
			ssz = 18
		end
		if(userWarCfg[cfgKey].cost["gems"])then
			local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
			gemIcon:setPosition(operateBg:getContentSize().width/2 - 30,50)
			operateBg:addChild(gemIcon)
			local gemLb=GetTTFLabel(userWarCfg[cfgKey].cost["gems"],25)
			-- gemLb:setColor(G_ColorYellowPro)
			gemLb:setAnchorPoint(ccp(0,0.5))
			gemLb:setPosition(operateBg:getContentSize().width/2,50)
			operateBg:addChild(gemLb)
			if(energyStr)then
				local energyLb=GetTTFLabel(energyStr,ssz)
				energyLb:setColor(G_ColorRed)
				energyLb:setPosition(operateBg:getContentSize().width/2,30)
				operateBg:addChild(energyLb)
				gemIcon:setPosition(operateBg:getContentSize().width/2 - 30,60)
				gemLb:setPosition(operateBg:getContentSize().width/2,60)
			end
		elseif(energyStr)then
			local energyLb=GetTTFLabel(energyStr,ssz)
			energyLb:setColor(G_ColorRed)
			energyLb:setPosition(operateBg:getContentSize().width/2,50)
			operateBg:addChild(energyLb)
		end
	end
	local function onOperate()
		self:close()
	end
	local function onConfirm()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		if(self.operateType==nil)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dimensionalWar_operateSelect"),30)
			do return end
		end
		local cfgKey
		if(self.operateType==101)then
			cfgKey="battle"
		else
			for k,v in pairs(userWarCfg.cardsName) do
				if(v==self.operateType)then
					cfgKey=k
					break
				end
			end
		end
		if(userWarCfg[cfgKey].cost["gems"])then
			if userWarCfg[cfgKey].cost["gems"]>playerVoApi:getGems() then
				GemsNotEnoughDialog(nil,nil,userWarCfg[cfgKey].cost["gems"] - playerVoApi:getGems(),self.layerNum+1,userWarCfg[cfgKey].cost["gems"])
				do return end
			end
		end
		if(userWarCfg[cfgKey].cost["energy"] and userWarCfg[cfgKey].cost["energy"]>dimensionalWarFightVoApi:getEnergy())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dimensionalWar_event_title7"),30)
			do return end
		end
		dimensionalWarFightVoApi:action(self.operateType,onOperate)
	end
	local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onConfirm,nil,getlocal("confirm"),25)
	local okBtn=CCMenu:createWithItem(okItem)
	okBtn:setTouchPriority(-(self.layerNum-1)*20-7)
	okBtn:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/4 - 50)
	self.bgLayer:addChild(okBtn)
	local descLb
	if(dimensionalWarFightVoApi:getPlayerStatus()==0)then
		descLb=GetTTFLabelWrap(getlocal("dimensionalWar_operateTimeOut",{getlocal("dimensionalWar_operateAct0")}),25,CCSizeMake(G_VisibleSizeWidth - 200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	else
		descLb=GetTTFLabelWrap(getlocal("dimensionalWar_operateTimeOut",{getlocal("dimensionalWar_operateAct101")}),25,CCSizeMake(G_VisibleSizeWidth - 200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	end
	descLb:setColor(G_ColorRed)
	descLb:setAnchorPoint(ccp(0.5,0))
	descLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/4 - 10)
	self.bgLayer:addChild(descLb)
end

--事件面板
function dimensionalWarSmallDialog:initEvent()
	self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-5)
	self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.bgLayer:setOpacity(180)
	self.bgLayer:setAnchorPoint(ccp(0,0))
	self.bgLayer:setPosition(ccp(G_VisibleSizeWidth,0))
	self.bgLayer:runAction(CCMoveTo:create(0.8,ccp(0,0)))
    
    local titleLb=GetTTFLabel(getlocal("dimensionalWar_eventTime"),G_t9)
    
    local titleBg = CCSprite:createWithSpriteFrameName("dwTitleBgBlue.png")
	titleBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 + 285)
	self.bgLayer:addChild(titleBg)
	
	titleLb:setPosition(getCenterPoint(titleBg))
	titleBg:addChild(titleLb)
	
	local timeLb=GetTTFLabel(dimensionalWarFightVoApi:getCountDown(),G_t4)
	timeLb:setTag(101)
	-- timeLb:setColor(G_ColorYellowPro)
	timeLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 + 230)
	self.bgLayer:addChild(timeLb)

	local blueBg=LuaCCScale9Sprite:createWithSpriteFrameName("dwLoadingBg.png",CCRect(183,20,1,1),function ( ... )end)
	blueBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40,350))
	blueBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:addChild(blueBg)

	local function eventHandler(handler,fn,idx,cel)
		if fn=="numberOfCellsInTableView" then
			return math.min(self.eventTickIndex + 1,#(dimensionalWarFightVoApi:getEvent()) + 1)
		elseif fn=="tableCellSizeForIndex" then
			if(idx + 1==self.eventTickIndex + 1)then
				return CCSizeMake(G_VisibleSizeWidth - 80,40)
			else
				local eventData=dimensionalWarFightVoApi:getEvent()[idx + 1]
				if(eventData)then
					local eventStr=eventData[1]
					local lb=GetTTFLabelWrap(eventStr,25,CCSizeMake(G_VisibleSizeWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
					return CCSizeMake(G_VisibleSizeWidth - 80,lb:getContentSize().height + 10)
				else
					return CCSizeMake(G_VisibleSizeWidth - 80,40)
				end
			end
		elseif fn=="tableCellAtIndex" then
			local cell=CCTableViewCell:new()
			cell:autorelease()
			if(idx + 1==math.min(self.eventTickIndex + 1,#(dimensionalWarFightVoApi:getEvent()) + 1))then
				self.eventTickSp=CCSprite:createWithSpriteFrameName("pointPic.png")
				self.eventTickSp:setPosition((G_VisibleSizeWidth - 80)/2 - 10,20)
				cell:addChild(self.eventTickSp)
				for i=2,3 do
					local pointPic=CCSprite:createWithSpriteFrameName("pointPic.png")
					pointPic:setTag(i)
					pointPic:setOpacity(0)
					pointPic:setAnchorPoint(ccp(0,0))
					pointPic:setPosition((i - 1)*10,0)
					self.eventTickSp:addChild(pointPic)
				end
			else
				local eventData=dimensionalWarFightVoApi:getEvent()[idx + 1]
				if(eventData)then
					local eventStr=eventData[1]
					local eventColor
					if(eventData[2]==1)then
						eventColor=G_textColor
					else
						eventColor=G_textColor2
					end
					local lb=GetTTFLabelWrap(eventStr,G_t5,CCSizeMake(G_VisibleSizeWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
					lb:setColor(eventColor)
					lb:setPosition((G_VisibleSizeWidth - 80)/2,(lb:getContentSize().height + 10)/2)
					cell:addChild(lb)
				end
			end
			return cell
		elseif fn=="ccTouchBegan" then
			return true
		elseif fn=="ccTouchMoved" then
		elseif fn=="ccTouchEnded"  then
		end
	end
	local hd=LuaEventHandler:createHandler(eventHandler)
	self.eventTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 80,300),nil)
	self.eventTv:setTag(102)
	self.eventTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
	self.eventTv:setPosition(40,G_VisibleSizeHeight/2 - 150)
	self.eventTv:setMaxDisToBottomOrTop(40)
	self.bgLayer:addChild(self.eventTv)
end

--变僵尸的面板
function dimensionalWarSmallDialog:initZombie()
	local strSize2 = 18
	if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="cn" then
		strSize2 =20
	end
	self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5, 5, 1, 1),function ()end)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20)
	self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.bgLayer:setAnchorPoint(ccp(0,0))
	self.bgLayer:setPosition(ccp(G_VisibleSizeWidth,0))
	self.bgLayer:runAction(CCMoveTo:create(0.8,ccp(0,0)))

	local redBg=LuaCCScale9Sprite:createWithSpriteFrameName("dwResultBg.png",CCRect(36,257,2,2),function ()end)
	redBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight))
	redBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:addChild(redBg)
    
    local posY = G_VisibleSizeHeight - 95
	local titleBg=CCSprite:createWithSpriteFrameName("dwResultTitleBgZomBie.png")
	titleBg:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(titleBg)
	local titleLb=GetTTFLabel(getlocal("dimensionalWar_zombieTitle"),G_t9)
	titleLb:setPosition(getCenterPoint(titleBg))
	titleBg:addChild(titleLb)
    
    posY = posY - 55
	local descLb=GetTTFLabelWrap(getlocal("dimensionalWar_zombieDesc"),25,CCSizeMake(G_VisibleSizeWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	descLb:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(descLb)
    
    posY = posY - 190
	local poster=CCSprite:create("public/dimensionalWar/dwPoster1.jpg")
	poster:setPosition(G_VisibleSizeWidth/2,posY)
	poster:setScale(1.4)
	self.bgLayer:addChild(poster)
	local kuangBg=LuaCCScale9Sprite:createWithSpriteFrameName("dwPicBox.png",CCRect(63, 24, 2, 2),function ()end)
    kuangBg:setAnchorPoint(ccp(0.5,0.5))
    kuangBg:setContentSize(CCSizeMake(poster:getContentSize().width +5,poster:getContentSize().height+5))
    poster:addChild(kuangBg)
    kuangBg:setPosition(getCenterPoint(poster))
    
    posY = posY -210

	local buffTitle=GetTTFLabel(getlocal("dimensionalWar_zombieGetBuff"),strSize2+5)
	-- buffTitle:setColor(G_ColorYellowPro)
	buffTitle:setAnchorPoint(ccp(0.5,0.5))
	buffTitle:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(buffTitle)

	posY = posY - 50
	local buffDesc=GetTTFLabelWrap(dimensionalWarFightVoApi:getBuffDesc("b3",1),strSize2,CCSizeMake(G_VisibleSizeWidth - 185,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	buffDesc:setAnchorPoint(ccp(0,1))
	buffDesc:setPosition(175,posY)
	self.bgLayer:addChild(buffDesc)

	local buffIcon=CCSprite:createWithSpriteFrameName("dwBuffb3.png")
	buffIcon:setScale(80/buffIcon:getContentSize().width)
	buffIcon:setPosition(125,posY - buffDesc:getContentSize().height/2)
	self.bgLayer:addChild(buffIcon)
    
    posY = posY - buffDesc:getContentSize().height
	local function onConfirm()
		self:close()
	end
	local returnItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onConfirm,nil,getlocal("dimensionalWar_returnBattle"),25)
	local returnBtn=CCMenu:createWithItem(returnItem)
	returnBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	returnBtn:setPosition(G_VisibleSizeWidth/2,posY/2)
	self.bgLayer:addChild(returnBtn)
end

--死人的结算面板
function dimensionalWarSmallDialog:initGameOver()
	self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5, 5, 1, 1),function ()end)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20)
	self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.bgLayer:setAnchorPoint(ccp(0,0))
	self.bgLayer:setPosition(ccp(G_VisibleSizeWidth,0))
	self.bgLayer:runAction(CCMoveTo:create(0.8,ccp(0,0)))

	local redBg=LuaCCScale9Sprite:createWithSpriteFrameName("dwResultBg.png",CCRect(36,257,2,2),function ()end)
	redBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight))
	redBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:addChild(redBg)
    
    local posY = G_VisibleSizeHeight - 95
	local titleBg=CCSprite:createWithSpriteFrameName("dwResultTitleBgDied.png")
	titleBg:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(titleBg)

	local titleLb1=GetTTFLabel("GAME OVER",30)
	titleLb1:setColor(G_ColorGray)
	titleLb1:setPosition(getCenterPoint(titleBg))
	titleBg:addChild(titleLb1)
    
    posY = posY - 55
	local titleLb2=GetTTFLabel(getlocal("dimensionalWar_overTitle"),25)
	titleLb2:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(titleLb2)
    
    posY = posY -160
	local poster=CCSprite:create("public/dimensionalWar/dwPoster2.jpg")
	poster:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(poster)

	local kuangBg=LuaCCScale9Sprite:createWithSpriteFrameName("dwPicBox.png",CCRect(63, 24, 2, 2),function ()end)
    kuangBg:setAnchorPoint(ccp(0.5,0.5))
    kuangBg:setContentSize(CCSizeMake(poster:getContentSize().width+5,poster:getContentSize().height+5))
    poster:addChild(kuangBg)
    kuangBg:setPosition(getCenterPoint(poster))

    poster:setScale(1.4)
    
    posY = posY -160
	local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_small_dialog_bg.png",CCRect(280, 100, 2, 2),function ( ... )end)
	tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40,300))
	tvBg:setAnchorPoint(ccp(0,1))
	tvBg:setPosition(20,posY)
	self.bgLayer:addChild(tvBg)
	local titleLb2=GetTTFLabel(getlocal("alliance_war_stats"),28)
	titleLb2:setPosition(tvBg:getContentSize().width/2,tvBg:getContentSize().height - 25)
	tvBg:addChild(titleLb2)
	local function eventHandler(handler,fn,idx,cel)
		if fn=="numberOfCellsInTableView" then
			return self.overTickIndex
		elseif fn=="tableCellSizeForIndex" then
			return CCSizeMake(G_VisibleSizeWidth - 80,40)
		elseif fn=="tableCellAtIndex" then
			local cell=CCTableViewCell:new()
			cell:autorelease()
			local result=dimensionalWarFightVoApi:getResult()
			local lb1,lb2
			if(idx==0)then
				lb1=GetTTFLabel(getlocal("dimensionalWar_survive_round")..": "..(result.round1 or 0),25)
				lb2=GetTTFLabel(getlocal("dimensionalWar_zombieRound",{result.round2 or 0}),25)
			elseif(idx==1)then
				lb1=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct0"),result.count.s or 0}),25)
				lb2=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct1"),result.count.d or 0}),25)
			elseif(idx==2)then
				lb1=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct6"),result.count.h or 0}),25)
				lb2=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct2"),result.count.b or 0}),25)
			elseif(idx==3)then
				lb1=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct3"),result.count.t1 or 0}),25)
				lb2=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct102"),result.count.t2 or 0}),25)
			elseif(idx==4)then
				lb1=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("buffText"),result.count.up or 0}),25)
				lb2=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_debuff"),result.count.de or 0}),25)
			end
			if(lb1)then
				lb1:setAnchorPoint(ccp(0,0.5))
				lb1:setPosition(0,20)
				cell:addChild(lb1)
				lb2:setAnchorPoint(ccp(0,0.5))
				lb2:setPosition((G_VisibleSizeWidth - 80)/2,20)
				cell:addChild(lb2)
			end
			return cell
		elseif fn=="ccTouchBegan" then
			return true
		elseif fn=="ccTouchMoved" then
		elseif fn=="ccTouchEnded"  then
		end
	end
	local hd=LuaEventHandler:createHandler(eventHandler)
	self.overTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 80,200),nil)
	self.overTv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
	self.overTv:setPosition(40,30)
	self.overTv:setMaxDisToBottomOrTop(40)
	tvBg:addChild(self.overTv)
	local point1=tonumber(dimensionalWarFightVoApi:getResult().point1) or 0
	local point2=tonumber(dimensionalWarFightVoApi:getResult().point2) or 0
	local pointStr=point1 + point2
	local tmpStr=""
	for i=1,string.len(pointStr) do
		tmpStr=tmpStr.."0"
	end
	posY = posY - 350
	self.pointLb=GetTTFLabel(getlocal("serverwar_reward_point",{tmpStr}),G_t5)
	-- self.pointLb:setColor(G_ColorYellowPro)
	self.pointLb:setAnchorPoint(ccp(0.5,0))
	self.pointLb:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(self.pointLb)
	local function onConfirm()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:close()
	end
	local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onConfirm,nil,getlocal("confirm"),25)
	local okBtn=CCMenu:createWithItem(okItem)
	okBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	okBtn:setPosition(G_VisibleSizeWidth/2,posY/2)
	self.bgLayer:addChild(okBtn)
end

--幸存者的结算面板
function dimensionalWarSmallDialog:initSurviverOver()
	self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5, 5, 1, 1),function ()end)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20)
	self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.bgLayer:setAnchorPoint(ccp(0,0))
	self.bgLayer:setPosition(ccp(G_VisibleSizeWidth,0))
	self.bgLayer:runAction(CCMoveTo:create(0.8,ccp(0,0)))

	local blueBg=LuaCCScale9Sprite:createWithSpriteFrameName("dwResultBg.png",CCRect(36,257,2,2),function ()end)
	blueBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight))
	blueBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:addChild(blueBg)
    
    local posY
    if(G_isIphone5()==false and G_isIphoneX()==false) then
       posY = G_VisibleSizeHeight - 100
    else
       posY = G_VisibleSizeHeight - 130
    end
	local lightSp1=CCSprite:createWithSpriteFrameName("battle_result_bg_light.png")
	lightSp1:setAnchorPoint(ccp(0.5,0.5))
	lightSp1:setScale(1.4)
	lightSp1:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(lightSp1)
	local acRotate = CCRotateBy:create(10,360)
    local repeatForever = CCRepeatForever:create(acRotate)
    lightSp1:runAction(repeatForever)
	local lightSp2=CCSprite:createWithSpriteFrameName("battle_result_sign_victory.png")
	lightSp2:setAnchorPoint(ccp(0.5,0.5))
	lightSp2:setScale(0.7)
	lightSp2:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(lightSp2)
    
    posY = posY - 70
    local titleBg=CCSprite:createWithSpriteFrameName("dwResultTitleBgSurvive.png")
	titleBg:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(titleBg)

	local congratulateLb=GetTTFLabel(getlocal("congratulation"),40)
	congratulateLb:setPosition(getCenterPoint(titleBg))
	titleBg:addChild(congratulateLb)
    
    posY = posY - 55

	local titleLb=GetTTFLabel(getlocal("dimensionalWar_surviverTitle"),28)
	titleLb:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(titleLb)
    
    posY = posY -160
	local poster=CCSprite:create("public/dimensionalWar/dwPoster0.jpg")
	poster:setScale(1.4)
	poster:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(poster)

	local kuangBg=LuaCCScale9Sprite:createWithSpriteFrameName("dwPicBox.png",CCRect(63, 24, 2, 2),function ()end)
    kuangBg:setAnchorPoint(ccp(0.5,0.5))
    kuangBg:setContentSize(CCSizeMake(poster:getContentSize().width+5,poster:getContentSize().height+5))
    poster:addChild(kuangBg)
    kuangBg:setPosition(getCenterPoint(poster))

	if(G_isIphone5()==false and G_isIphoneX()==false) then
       posY = posY -120
    else
       posY = posY -160
    end
	local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_small_dialog_bg.png",CCRect(280, 100, 2, 2), function ( ... )end)
	tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40,300))
	tvBg:setAnchorPoint(ccp(0,1))
	tvBg:setPosition(20,posY)
	self.bgLayer:addChild(tvBg)
	local titleLb2=GetTTFLabel(getlocal("alliance_war_stats"),28)
	titleLb2:setPosition(tvBg:getContentSize().width/2,tvBg:getContentSize().height - 25)
	tvBg:addChild(titleLb2)
	local function eventHandler(handler,fn,idx,cel)
		if fn=="numberOfCellsInTableView" then
			return self.surviverTickIndex
		elseif fn=="tableCellSizeForIndex" then
			return CCSizeMake(G_VisibleSizeWidth - 80,40)
		elseif fn=="tableCellAtIndex" then
			local cell=CCTableViewCell:new()
			cell:autorelease()
			local result=dimensionalWarFightVoApi:getResult()
			local lb1,lb2
			if(idx==0)then
				lb1=GetTTFLabel(getlocal("dimensionalWar_survive_round")..": "..(result.round1 or 0),28)
			elseif(idx==1)then
				lb1=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct0"),result.count.s or 0}),25)
				lb2=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct1"),result.count.d or 0}),25)
			elseif(idx==2)then
				lb1=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct6"),result.count.h or 0}),25)
				lb2=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct2"),result.count.b or 0}),25)
			elseif(idx==3)then
				lb1=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct3"),result.count.t1 or 0}),25)
				lb2=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_operateAct101"),result.count.t2 or 0}),25)
			elseif(idx==4)then
				lb1=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("buffText"),result.count.up or 0}),25)
				lb2=GetTTFLabel(getlocal("dimensionalWar_actTime",{getlocal("dimensionalWar_debuff"),result.count.de or 0}),25)
			end
			if(lb1)then
				if(idx==0)then
					lb1:setPosition((G_VisibleSizeWidth - 80)/2,20)
				else
					lb1:setAnchorPoint(ccp(0,0.5))
					lb1:setPosition(5,20)
				end
				cell:addChild(lb1)
			end
			if(lb2)then
				lb2:setAnchorPoint(ccp(0,0.5))
				lb2:setPosition((G_VisibleSizeWidth - 80)/2,20)
				cell:addChild(lb2)
			end
			return cell
		elseif fn=="ccTouchBegan" then
			return true
		elseif fn=="ccTouchMoved" then
		elseif fn=="ccTouchEnded"  then
		end
	end
	local hd=LuaEventHandler:createHandler(eventHandler)
	self.surviverTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 80,200),nil)
	self.surviverTv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
	self.surviverTv:setPosition(40,30)
	self.surviverTv:setMaxDisToBottomOrTop(40)
	tvBg:addChild(self.surviverTv)
	posY = posY - 350
	local point1=tonumber(dimensionalWarFightVoApi:getResult().point1) or 0
	local point2=tonumber(dimensionalWarFightVoApi:getResult().point2) or 0
	local pointStr=point1 + point2
	local tmpStr=""
	for i=1,string.len(pointStr) do
		tmpStr=tmpStr.."0"
	end
	self.pointLb=GetTTFLabel(getlocal("serverwar_reward_point",{tmpStr}),G_t5)
	self.pointLb:setAnchorPoint(ccp(0.5,0))
	-- self.pointLb:setColor(G_ColorYellowPro)
	self.pointLb:setPosition(G_VisibleSizeWidth/2,posY)
	self.bgLayer:addChild(self.pointLb)
	local function onConfirm()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:close()
	end
	local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onConfirm,nil,getlocal("confirm"),25)
	local okBtn=CCMenu:createWithItem(okItem)
	okBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	okBtn:setPosition(G_VisibleSizeWidth/2,posY/2)
	self.bgLayer:addChild(okBtn)
end

function dimensionalWarSmallDialog:initLoading()
	self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-5)
	self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.bgLayer:setOpacity(200)
	self.bgLayer:setAnchorPoint(ccp(0,0))
	self.bgLayer:setPosition(ccp(G_VisibleSizeWidth,0))
	self.bgLayer:runAction(CCMoveTo:create(0.8,ccp(0,0)))
	local loadingBg=CCSprite:create("public/dimensionalWar/sceneBg.jpg")
	loadingBg:setColor(ccc3(220,220,220))
	loadingBg:setScale(G_VisibleSizeWidth/loadingBg:getContentSize().width)
	loadingBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:addChild(loadingBg)
	-- local tankBg=CCSprite:createWithSpriteFrameName("dwLoading4.png")
	-- tankBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	-- self.bgLayer:addChild(tankBg)
	-- self.tankSp1=CCSprite:createWithSpriteFrameName("dwLoading2.png")
	-- self.tankSp1:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	-- self.bgLayer:addChild(self.tankSp1)
	-- self.tankSp2=CCSprite:createWithSpriteFrameName("dwLoading3.png")
	-- self.tankSp2:setVisible(false)
	-- self.tankSp2:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	-- self.bgLayer:addChild(self.tankSp2)
	-- for i=1,4 do
	-- 	local wheelSp=CCSprite:createWithSpriteFrameName("dwLoading1.png")
	-- 	wheelSp:setPosition(G_VisibleSizeWidth/2 - 32 + 16*(i - 1) + 8,G_VisibleSizeHeight/2 - 22)
	-- 	self.bgLayer:addChild(wheelSp)
	-- 	local rotateBy=CCRotateBy:create(0.4,-360)
	-- 	wheelSp:runAction(CCRepeatForever:create(rotateBy))
	-- end
	-- local roundPoint=CCSprite:createWithSpriteFrameName("dwLoading5.png")
	-- roundPoint:setAnchorPoint(ccp(-3.8,0.5))
	-- roundPoint:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	-- self.bgLayer:addChild(roundPoint)
	-- local rotateBy=CCRotateBy:create(1,360)
	-- roundPoint:runAction(CCRepeatForever:create(rotateBy))
	local progressBg=CCSprite:createWithSpriteFrameName("dimensionalWar_proBkg.png")
	progressBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 70))
	self.bgLayer:addChild(progressBg)
	self.progress=CCSprite:createWithSpriteFrameName("dimensionalWar_pro.png")
	self.progress=CCProgressTimer:create(self.progress)
	self.progress:setType(kCCProgressTimerTypeBar)
	self.progress:setMidpoint(ccp(0,0))
	self.progress:setBarChangeRate(ccp(1,0))
	self.progress:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 70))
	self.bgLayer:addChild(self.progress)
	local countDown=dimensionalWarFightVoApi:getCountDown()
	local percent=(userWarCfg.roundTime - countDown)/userWarCfg.roundTime*100
	self.progress:setPercentage(percent)
	self.txtTb={getlocal("dimensionalWar_loadingTxt1"),getlocal("dimensionalWar_loadingTxt2")}
	local tmpTb={}
	for i=3,10 do
		table.insert(tmpTb,getlocal("dimensionalWar_loadingTxt"..i))
	end
	while #tmpTb>0 do
		math.randomseed(os.time())
		local random = math.random(1,#tmpTb)
		local str=table.remove(tmpTb,random)
		table.insert(self.txtTb,str)
	end

	local txtBg=LuaCCScale9Sprite:createWithSpriteFrameName("HelpHeaderBg.png",CCRect(213,0,2,47),function ()end)
	txtBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,50))
	txtBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 130)
	self.bgLayer:addChild(txtBg)
	self.loadingTxt=GetTTFLabel(self.txtTb[1],G_t5)
	self.loadingTxt:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 130)
	self.bgLayer:addChild(self.loadingTxt)
end

function dimensionalWarSmallDialog:tick()
	if(self.type==1)then
		local countDown=dimensionalWarFightVoApi:getCountDown()
		local timeLb=tolua.cast(self.bgLayer:getChildByTag(101),"CCLabelTTF")
		timeLb:setString(countDown)
	elseif(self.type==2)then
		local countDown=dimensionalWarFightVoApi:getCountDown()
		local timeLb=tolua.cast(self.bgLayer:getChildByTag(101),"CCLabelTTF")
		timeLb:setString(countDown)
		if(self.eventTickIndex<#(dimensionalWarFightVoApi:getEvent()) + 1)then
			self.eventTickIndex=self.eventTickIndex + 1
			self.eventTv:reloadData()
			if(self.eventTv:getContentSize().height>300)then
				self.eventTv:recoverToRecordPoint(ccp(0,0))
			else
				self.eventTv:recoverToRecordPoint(ccp(0,300 - self.eventTv:getContentSize().height))
			end
		end
		if(self.eventTickSp and self.eventTickSp.getParent and self.eventTickSp:getParent())then
			local tmp=base.serverTime%3
			if(tmp==0)then
				for i=2,3 do
					local pointPic=tolua.cast(self.eventTickSp:getChildByTag(i),"CCSprite")
					pointPic:setOpacity(0)
				end
			elseif(tmp==1)then
				local pointPic=tolua.cast(self.eventTickSp:getChildByTag(2),"CCSprite")
				pointPic:setOpacity(255)
				local pointPic=tolua.cast(self.eventTickSp:getChildByTag(3),"CCSprite")
				pointPic:setOpacity(0)
			else
				local pointPic=tolua.cast(self.eventTickSp:getChildByTag(2),"CCSprite")
				pointPic:setOpacity(255)
				local pointPic=tolua.cast(self.eventTickSp:getChildByTag(3),"CCSprite")
				pointPic:setOpacity(255)
			end
		end
	elseif(self.type==4)then
		if(self.overTickIndex<5)then
			self.overTickIndex=self.overTickIndex + 1
			self.overTv:reloadData()
			if(self.overTv:getContentSize().height>200)then
				self.overTv:recoverToRecordPoint(ccp(0,0))
			else
				self.overTv:recoverToRecordPoint(ccp(0,200 - self.overTv:getContentSize().height))
			end
		end
	elseif(self.type==5)then
		if(self.surviverTickIndex<5)then
			self.surviverTickIndex=self.surviverTickIndex + 1
			self.surviverTv:reloadData()
			if(self.surviverTv:getContentSize().height>200)then
				self.surviverTv:recoverToRecordPoint(ccp(0,0))
			else
				self.surviverTv:recoverToRecordPoint(ccp(0,200 - self.surviverTv:getContentSize().height))
			end
		end
	elseif(self.type==6)then
		self.loadingTickIndex=self.loadingTickIndex + 1
		if(self.loadingTickIndex%4==0)then
			self.loadingTextIndex=self.loadingTextIndex + 1
			if(self.loadingTextIndex>10)then
				self.loadingTextIndex=1
			end
			local fadeOut=CCFadeOut:create(0.5)
			local function onFadeOut()
				self.loadingTxt:setString(self.txtTb[self.loadingTextIndex])
			end
			local callFunc=CCCallFunc:create(onFadeOut)
			local fadeIn=CCFadeIn:create(0.5)
			local acArr=CCArray:create()
			acArr:addObject(fadeOut)
			acArr:addObject(callFunc)
			acArr:addObject(fadeIn)
			local seq=CCSequence:create(acArr)
			self.loadingTxt:runAction(seq)
		end
		local countDown=dimensionalWarFightVoApi:getCountDown()
		local percent=(userWarCfg.roundTime - countDown)/userWarCfg.roundTime*100
		self.progress:setPercentage(percent)
		local status=dimensionalWarFightVoApi:checkActionStatus()
		if(status==1)then
			if(self and self.close)then
				self:close()
			end
		end
	end
end

function dimensionalWarSmallDialog:fastTick()
	if((self.type==4 or self.type==5) and self.pointLb)then
		local point1=tonumber(dimensionalWarFightVoApi:getResult().point1) or 0
		local point2=tonumber(dimensionalWarFightVoApi:getResult().point2) or 0
		local pointStr=point1 + point2
		if(self.pointTickIndex<100)then
			local tmpStr=""
			local strlen=string.len(pointStr)
			for i=1,strlen do
				tmpStr=tmpStr..math.random(0,9)
			end
			self.pointLb:setString(getlocal("serverwar_reward_point",{tmpStr}))
		else
			self.pointLb:setString(getlocal("serverwar_reward_point",{pointStr}))
		end
		if(self.pointTickIndex)then
			self.pointTickIndex=self.pointTickIndex + 1
		end
	elseif(self.type==6)then
		self.loadingFastTickIndex=self.loadingFastTickIndex + 1
		if(self.loadingFastTickIndex%20==0)then
			-- if(self.tankSp1:isVisible())then
			-- 	self.tankSp1:setVisible(false)
			-- 	self.tankSp2:setVisible(true)
			-- else
			-- 	self.tankSp1:setVisible(true)
			-- 	self.tankSp2:setVisible(false)
			-- end
		end
	end
end

function dimensionalWarSmallDialog:dispose()
	base:removeFromNeedRefresh(self)
	eventDispatcher:dispatchEvent("dimensionalWar.battle",{"closeDialog"})
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/dimensionalWar/dwPoster0.jpg")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/dimensionalWar/dwPoster1.jpg")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/dimensionalWar/dwPoster2.jpg")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverWarLocal/sceneBg.jpg")
end