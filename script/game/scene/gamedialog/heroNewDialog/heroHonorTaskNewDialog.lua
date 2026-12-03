--将领授勋详情面板
heroHonorTaskNewDialog=smallDialog:new()

function heroHonorTaskNewDialog:new(hero,parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.refreshData={}	--需要刷新的数据
	-- nc.data=hero
	-- nc.parent = parent
	-- nc.taskCfg=heroFeatCfg.heroQuest[hero.hid]
	return nc
end

function heroHonorTaskNewDialog:init(vo,layerNum,parent)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true
    self.heroVo=vo
    self.data=vo
    self.parent=parent
    self.taskCfg=heroFeatCfg.heroQuest[vo.hid]
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(540,814)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    -- 背景遮罩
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

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
           closeCallBack()
        end
        
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

    -- 标题
    local titleLb=GetTTFLabel(getlocal("hero_honor_doHonor"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb,2)
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(486, 590))
    backSprie:setPosition(ccp(dialogBg:getContentSize().width/2,self.bgLayer:getContentSize().height-95))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    dialogBg:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0.5,1))

    self:initTableView()
end

function heroHonorTaskNewDialog:initTableView()
	local function honorListener(event,data)
		self:dealWithEvent(event,data)
	end
	self.honorListener=honorListener
	eventDispatcher:addEventListener("hero.honor",honorListener)
	self:initIcon()
	self:initTask()
end

function heroHonorTaskNewDialog:initIcon()
	local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

	local sbIcon=heroVoApi:getHeroIcon(self.data.hid,self.data.productOrder)
	sbIcon:setPosition(ccp(155,visibleSizeHeight - 185))
	self.bgLayer:addChild(sbIcon)
	sbIcon:setScale(95/sbIcon:getContentSize().width)

	local sbLv=GetTTFLabel(G_LV()..self.data.level.."/"..G_LV()..heroCfg.heroLevel[self.data.productOrder],18)
	sbLv:setPosition(ccp(155,visibleSizeHeight - 305))
	self.bgLayer:addChild(sbLv)

	local sbName=GetTTFLabel(getlocal(heroListCfg[self.data.hid].heroName),20)
	sbName:setPosition(ccp(155,visibleSizeHeight - 280))
	self.bgLayer:addChild(sbName)

	local arrow=CCSprite:createWithSpriteFrameName("hero_new_break_through_arrow.png")
	arrow:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight - 192))
	self.bgLayer:addChild(arrow)

	local nbIcon=heroVoApi:getHeroIcon(self.data.hid,self.data.productOrder + 1)
	nbIcon:setPosition(ccp(385,visibleSizeHeight - 185))
	self.bgLayer:addChild(nbIcon)
	nbIcon:setScale(95/nbIcon:getContentSize().width)

	local nbLv=GetTTFLabel(G_LV()..heroCfg.throuhHeroLevel[self.data.productOrder].."/"..G_LV()..heroCfg.heroLevel[self.data.productOrder + 1],18)
	nbLv:setPosition(ccp(385,visibleSizeHeight - 305))
	self.bgLayer:addChild(nbLv)

	local nbName=GetTTFLabel(getlocal(heroListCfg[self.data.hid].heroName),20)
	nbName:setPosition(ccp(385,visibleSizeHeight - 280))
	self.bgLayer:addChild(nbName)
end

function heroHonorTaskNewDialog:initTask()
	local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

	self.cellHeight=115
	local flag=false
	for k,v in pairs(self.taskCfg) do
		if(v[1]==self.data.taskID)then
			self.curStep=k
			flag=true
			break
		end
	end
	if(flag==false)then
		self.curStep=1
	end
	if(self.data.taskID == -100)then
		self.curStep=5
	end
	local function callback(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callback)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(480,350),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(30,130))
	self.bgLayer:addChild(self.tv) 
	-- if(self.curStep and self.curStep>0)then
	-- 	self.tv:recoverToRecordPoint(ccp(0,(self.curStep - 1)*self.cellHeight))
	-- end
	local function onClick()
		self:clickBtn(1)
	end
	local function onClick2()
		self:clickBtn(2)
	end
	local btn2V = false
	if(heroVoApi:getCurrentHonorHero()~=nil and heroVoApi:getCurrentHonorHero().hid==self.data.hid)then
		if(self.curStep==#self.taskCfg and self.data.taskProceed>=self.taskCfg[#self.taskCfg][2])then
			self.taskBtnItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClick,nil,getlocal("hero_honor_doHonor"),25,518)
			btn2V = true
		else
			self.taskBtnItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClick,nil,getlocal("dailyTaskCancel"),25,518)
		end
	else
		self.taskBtnItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClick,nil,getlocal("daily_scene_get"),25,518)
	end
	self.taskBtn=CCMenu:createWithItem(self.taskBtnItem)
	self.taskBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(self.taskBtn)

	self.taskBtnItem2=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClick2,nil,getlocal("dailyTaskCancel"),25,519)
	self.taskBtn:setPosition(ccp(visibleSizeWidth/2+100,60))

	self.taskBtn2=CCMenu:createWithItem(self.taskBtnItem2)
	self.taskBtn2:setPosition(ccp(visibleSizeWidth/2-100,60))
	self.taskBtn2:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(self.taskBtn2)
	self.taskBtn2:setVisible(btn2V)

	self:refresh()
end

function heroHonorTaskNewDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if(self.curStep==#self.taskCfg)then
			if(self.data.taskProceed>=self.taskCfg[#self.taskCfg][2])then
				return self.curStep+1
			else
				return self.curStep
			end
		elseif(self.curStep)then
			return self.curStep
		else
			return 1
		end
	elseif fn=="tableCellSizeForIndex" then
		if(idx<#self.taskCfg)then
			return CCSizeMake(480,self.cellHeight)
		else
			return CCSizeMake(480,self.cellHeight*2)
		end
		
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local background
		if(idx<#self.taskCfg)then
			background=self:getTaskCell(idx + 1)
		else
			background=self:getRewardCell()
		end
		cell:addChild(background)
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	end
end

function heroHonorTaskNewDialog:getTaskCell(index)
	local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

	local background=LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_list_bg.png",CCRect(5,5,620-10,144-10),function () end)
	background:setContentSize(CCSizeMake(480,110))
	background:setAnchorPoint(ccp(0,0))
	background:setPosition(0,0)

	local tab=CCSprite:createWithSpriteFrameName("hero_new_honor_subtitle.png")
	tab:setAnchorPoint(ccp(0,1))
	tab:setPosition(ccp(5,self.cellHeight-7))
	background:addChild(tab)

	local fsize=20
	if G_isLongLanguage()==true then
	  	fsize=16
	end
	
	local title=GetTTFLabelWrap(getlocal("hero_honor_taskTitle",{index}),fsize,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	title:setAnchorPoint(ccp(0,1))
	title:setPosition(ccp(40,self.cellHeight - 15))
	background:addChild(title,1)
	title:setColor(ccc3(183,247,255))

	local taskID=self.taskCfg[index][1]
	local descLb=GetTTFLabelWrap(getlocal("hero_honor_taskDesc_"..taskID,{getlocal(heroListCfg[self.data.hid].heroName),self.taskCfg[index][2]}),fsize-2,CCSizeMake(420,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	descLb:setAnchorPoint(ccp(0,1))
	descLb:setPosition(ccp(40,self.cellHeight - 55))
	background:addChild(descLb)

	local xxxW=130
	local statusLb
	if(index<self.curStep)then
		statusLb=GetTTFLabelWrap(getlocal("hadCompleted"),fsize,CCSizeMake(xxxW,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
		statusLb:setColor(ccc3(107,237,113))
	elseif(heroVoApi:getCurrentHonorHero()==nil or heroVoApi:getCurrentHonorHero().hid~=self.data.hid)then
		statusLb=GetTTFLabelWrap(getlocal("hero_honor_taskStatus1"),fsize,CCSizeMake(xxxW,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
	elseif(index==self.curStep)then
		if(self.data.taskProceed>=self.taskCfg[self.curStep][2])then
			statusLb=GetTTFLabelWrap(getlocal("hadCompleted"),fsize,CCSizeMake(xxxW,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
			statusLb:setColor(ccc3(107,237,113))
		else
			statusLb=GetTTFLabelWrap(getlocal("hero_honor_taskStatus2",{self.data.taskProceed,self.taskCfg[self.curStep][2]}),fsize,CCSizeMake(160,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
		end
	end
	if(statusLb)then
		statusLb:setAnchorPoint(ccp(1,1))
		statusLb:setPosition(ccp((visibleSizeWidth - 80),self.cellHeight-20+5))
		background:addChild(statusLb)
	end
	return background
end

function heroHonorTaskNewDialog:getRewardCell()
	local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

	local background=LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_list_bg.png",CCRect(5,5,620-10,144-10),function () end)
	background:setContentSize(CCSizeMake(480,115*2))
	background:setAnchorPoint(ccp(0,0))
	background:setPosition(0,0)

	local descLb=GetTTFLabel(getlocal("hero_honor_propDesc"),20)
	descLb:setAnchorPoint(ccp(0,1))
	descLb:setPosition(ccp(40,self.cellHeight*2 - 15))
	background:addChild(descLb)

	local tb,isSuccessUpdate,propsTb=heroVoApi:getThrouhNeedPropIconBySid(self.data.hid,self.data.productOrder,self.layerNum + 1)
	local length=SizeOfTable(tb)
	for i=1,length do
		local icon = tb[i]
		icon:setAnchorPoint(ccp(0,0.5))
		icon:setPosition(ccp(40+118*(i-1),self.cellHeight*2/2))
		icon:setTouchPriority(-(self.layerNum-1)*20-2)
		background:addChild(icon)
		icon:setScale(70/icon:getContentSize().width)
        
        if(i==1)then
            itemStr = getlocal("newhero_break_through_soul_name")

            local descLb = GetTTFLabel(itemStr,20)
            descLb:setAnchorPoint(ccp(0.5,0.5))
            descLb:setPosition(ccp(86-10+118*(i-1),self.cellHeight*2-180))
            background:addChild(descLb)
        end
    end

    local count = 1
    for k,v in pairs(propsTb) do
        local item = propCfg[k]

        local descLb = GetTTFLabel(getlocal(item.name),20)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(ccp(205-10+118*(count-1),self.cellHeight*2-180))
        background:addChild(descLb)

        count = count + 1
    end

	self.propEnough=isSuccessUpdate
	return background
end

function heroHonorTaskNewDialog:clickBtn(tag)
	if(heroVoApi:getCurrentHonorHero()~=nil and heroVoApi:getCurrentHonorHero().hid~=self.data.hid)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hero_honor_otherTaskDoing"),30)
		do return end
	end
	local function callback()
		self:refresh()
	end
	if(heroVoApi:getCurrentHonorHero()==nil)then
		heroVoApi:acceptHonorTask(self.data.hid,callback)
	elseif(heroVoApi:getCurrentHonorHero().hid==self.data.hid)then
		if(tag==1 and self.curStep==#self.taskCfg and self.data.taskProceed>=self.taskCfg[#self.taskCfg][2])then
			self:checkWakeUp()
		else
			local function onConfirm()
				heroVoApi:dropHonorTask(self.data.hid,callback)
			end
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("hero_honor_dropTaskConfirm"),nil,self.layerNum+1)
		end
	end
end

function heroHonorTaskNewDialog:checkWakeUp()
	if(self.propEnough)then
		local function callback()
			self:showWakeUpMovie()

			--授勋发公告
			local nameStr=getlocal(heroListCfg[self.data.hid].heroName)
			local message={key="hero_honor_chat_message",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),nameStr}}
            chatVoApi:sendSystemMessage(message)
		end
		heroVoApi:wakeUp(self.data.hid,callback)
	else
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage9033"),30)
	end
end

--显示NB的授勋动画
function heroHonorTaskNewDialog:showWakeUpMovie()
	local visibleSizeHeight = self.bgLayer:getContentSize().height+100
    local visibleSizeWidth = self.bgLayer:getContentSize().width
	if(self.mvLayer)then
		do return end
	end
	self.mvLayer=CCLayer:create()
	self.bgLayer:addChild(self.mvLayer,30)
	--黑色的遮罩
	local function nilFunc( ... )
	end
	local maskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	maskSp:setTouchPriority(-(self.layerNum-1)*20-7)
	maskSp:setOpacity(255)
	maskSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	maskSp:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight/2))
	self.mvLayer:addChild(maskSp)

	--将领的头像阴影

	-- local heroImageStr =heroListCfg[self.data.hid].heroIcon
	-- if platCfg.platCfgHeroCartoonPhoto[G_curPlatName()]~=nil then
	-- 	print('!!!!!!!!111')
	-- 	heroImageStr ="ship/Hero_Icon_Cartoon/"..heroListCfg[self.data.hid].heroIcon
	-- end
	-- print('!!!!!!!222')
	-- print(self.data.hid)
	-- print(heroListCfg[self.data.hid].heroIcon)
	-- print(heroImageStr)
	-- local iconShadow=CCSprite:create(heroImageStr)
	local heroImageStr = heroListCfg[self.data.hid].heroIcon
	local iconShadow=CCSprite:createWithSpriteFrameName(heroImageStr)
	iconShadow:setColor(ccc3(0,0,0))
	iconShadow:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight - 300))
	self.mvLayer:addChild(iconShadow,2)

	--依次显示几道闪电
	local acArr=CCArray:create()
	local function showlightning1()
		local lightning01 = CCParticleSystemQuad:create("public/hero/lightning01.plist")
		lightning01.positionType=kCCPositionTypeFree
		lightning01:setScale(1.5)
		lightning01:setPosition(ccp(visibleSizeWidth/2 + 30,visibleSizeHeight - 200))
		self.mvLayer:addChild(lightning01)
		PlayEffect(audioCfg.tank_hit_4)
	end
	local lightningCallFunc1=CCCallFunc:create(showlightning1)
	acArr:addObject(lightningCallFunc1)

	local lightningDelay2=CCDelayTime:create(0.2)
	acArr:addObject(lightningDelay2)
	local function showlightning2()
		local lightning02 = CCParticleSystemQuad:create("public/hero/lightning02.plist")
		lightning02.positionType=kCCPositionTypeFree
		lightning02:setScale(1.5)
		lightning02:setPosition(ccp(visibleSizeWidth/2 - 30,visibleSizeHeight - 200))
		self.mvLayer:addChild(lightning02)
		PlayEffect(audioCfg.tank_hit_2)
	end
	local lightningCallFunc2=CCCallFunc:create(showlightning2)
	acArr:addObject(lightningCallFunc2)

	local lightningDelay3=CCDelayTime:create(0.5)
	acArr:addObject(lightningDelay3)
	local function showlightning3()
		local lightning03 = CCParticleSystemQuad:create("public/hero/lightning03.plist")
		lightning03.positionType=kCCPositionTypeFree
		lightning03:setPosition(ccp(100,visibleSizeHeight - 300))
		self.mvLayer:addChild(lightning03)
		PlayEffect(audioCfg.tank_hit_4)
	end
	local lightningCallFunc3=CCCallFunc:create(showlightning3)
	acArr:addObject(lightningCallFunc3)

	local lightningDelay4=CCDelayTime:create(0.5)
	acArr:addObject(lightningDelay4)
	local function showlightning4()
		local lightning04 = CCParticleSystemQuad:create("public/hero/lightning04.plist")
		lightning04.positionType=kCCPositionTypeFree
		lightning04:setRotation(180)
		lightning04:setPosition(ccp(visibleSizeWidth - 100,visibleSizeHeight - 300))
		self.mvLayer:addChild(lightning04)
		PlayEffect(audioCfg.tank_hit_4)
	end
	local lightningCallFunc4=CCCallFunc:create(showlightning4)
	acArr:addObject(lightningCallFunc4)

	--闪电闪完了之后有光从上面打下来
	local function showLightAndHero()
		for i=1,9 do
			local light = CCParticleSystemQuad:create("public/hero/sun.plist")
			light:setRotation(-60 - 6*i)
			light:setScaleY(0.2)
			light.positionType=kCCPositionTypeFree
			light:setPosition(ccp(visibleSizeWidth/2 - 40 + 7.5*i,visibleSizeHeight))
			self.mvLayer:addChild(light)
			local scale=CCScaleTo:create(0.5,4,0.5)
			light:runAction(scale)
		end
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")
		--头像, 边框, 背景, 绶带, 星星都是分别加上来, 因为有优先级的问题
		local showHid = tonumber(RemoveFirstChar(self.data.hid))
		local iconBg=LuaCCScale9Sprite:createWithSpriteFrameName("heroHeadBG.png",CCRect(10, 10, 20, 20),nilFunc)
		iconBg:setContentSize(CCSizeMake(150, 150))
		iconBg:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight - 300))
		self.mvLayer:addChild(iconBg,1)
		local icon=CCSprite:createWithSpriteFrameName(heroImageStr)
		icon:setOpacity(0)
		icon:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight - 300))
		self.mvLayer:addChild(icon,2)
		local iconBorder
		if showHid > 100 then
			iconBorder = CCSprite:createWithSpriteFrameName("heroHeadReal5.png")
		else
			iconBorder = CCSprite:createWithSpriteFrameName("heroHead5.png")
		end
		iconBorder:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight - 300))
		self.mvLayer:addChild(iconBorder,2)
		local starBg
		if showHid > 100 then
			starBg = CCSprite:createWithSpriteFrameName("heroRealBg.png")--史诗将领要用新的底框
		else
		    starBg = CCSprite:createWithSpriteFrameName("heroBg.png")
		end
		starBg:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight - 370))
		self.mvLayer:addChild(starBg,2)

		--头像上面盖着的黑影逐渐消失, 头像逐渐出现
		local fadeOut=CCFadeOut:create(0.5)
		iconShadow:runAction(fadeOut)
		local fadeIn=CCFadeIn:create(0.5)
		icon:runAction(fadeIn)
	end
	local lightCallFunc=CCCallFunc:create(showLightAndHero)
	acArr:addObject(lightCallFunc)

	local lightningDelay5=CCDelayTime:create(0.5)
	acArr:addObject(lightningDelay5)
	local function showlightning5()
		local lightning05 = CCParticleSystemQuad:create("public/hero/lightning05.plist")
		lightning05.positionType=kCCPositionTypeFree
		lightning05:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight - 280))
		self.mvLayer:addChild(lightning05)
		PlayEffect(audioCfg.tank_hit_1)
	end
	local lightningCallFunc5=CCCallFunc:create(showlightning5)
	acArr:addObject(lightningCallFunc5)


	--五颗星星打上来
	for i=1,5 do
		local starDelay
		if(i==1)then
			starDelay=CCDelayTime:create(0.5)
		else
			starDelay=CCDelayTime:create(0.3)
		end
		acArr:addObject(starDelay)
		local function showStar()
			local star=CCSprite:createWithSpriteFrameName("StarIcon.png")
			star:setScale(0.2)
			star:setPosition(ccp(visibleSizeWidth*i/6,visibleSizeHeight - 400))
			self.mvLayer:addChild(star,2)
			local starAcArr=CCArray:create()
			--先变大
			local bigger=CCScaleTo:create(0.2,4)
			starAcArr:addObject(bigger)
			--一边变小一边飞向绶带
			local moveTo=CCMoveTo:create(0.5,ccp(visibleSizeWidth/2 - 99 + i*33,visibleSizeHeight - 370))
			local smaller=CCScaleTo:create(0.5,1)
			local spawnArr=CCArray:create()
			spawnArr:addObject(moveTo)
			spawnArr:addObject(smaller)
			local spawn=CCSpawn:create(spawnArr)
			starAcArr:addObject(spawn)
			--到达目标, 火花打出来
			local function showSpark()
				PlayEffect(audioCfg.battle_star)
				local spark=CCParticleSystemQuad:create("public/hero/Star.plist")
				spark:setScale(0.7)
				spark.positionType=kCCPositionTypeFree
				spark:setPosition(ccp(visibleSizeWidth/2 - 99 + i*33,visibleSizeHeight - 365))
				self.mvLayer:addChild(spark,2)
			end
			local sparkCallFunc=CCCallFunc:create(showSpark)
			starAcArr:addObject(sparkCallFunc)
			local starSeq=CCSequence:create(starAcArr)
			star:runAction(starSeq)
		end
		local starCallFunc=CCCallFunc:create(showStar)
		acArr:addObject(starCallFunc)
	end

	local function showTipFunc()
		local str = getlocal("hero_honor_honorSuccess")
		local tip=GetTTFLabelWrap(str,35,CCSizeMake(visibleSizeWidth - 80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
		tip:setColor(G_ColorYellowPro)
		tip:setAnchorPoint(ccp(0.5,1))
		tip:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight - 450))
		tip:setScale(0.2)
		self.mvLayer:addChild(tip,1)
		local scale=CCScaleTo:create(0.5,1)
		tip:runAction(scale)
	end
	local showTipFunc=CCCallFunc:create(showTipFunc)
	acArr:addObject(showTipFunc)

	local showSkillDelay=CCDelayTime:create(0.3)
	local function showSkillFunc()
		local rect = CCRect(0, 0, 50, 50)
		local capInSet = CCRect(20, 20, 10, 10)
		local function nilFunc(...)
		end
		local height=250
		local skillBg=LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),nilFunc)
		skillBg:setContentSize(CCSizeMake(visibleSizeWidth - 60, height))
		skillBg:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight - 680))
		self.mvLayer:addChild(skillBg)


		local sid=heroVoApi:getUsedRealiseSkill(self.data.hid)
		local iconStr,addStr= heroVoApi:getSkillIconBySid(sid)
		local icon = CCSprite:createWithSpriteFrameName(iconStr)
		icon:setAnchorPoint(ccp(0,0.5))
		icon:setPosition(ccp(20,height/2))
		skillBg:addChild(icon)
		if addStr ~= nil then
		    local addIcon = CCSprite:createWithSpriteFrameName(addStr)
		    addIcon:setAnchorPoint(ccp(1,0))
		    addIcon:setPosition(ccp(icon:getContentSize().width -2,2))
		    icon:addChild(addIcon)
		end

		-- local icon = CCSprite:create(heroVoApi:getSkillIconBySid(sid))
		-- icon:setPosition(ccp(70,height/2))
		-- skillBg:addChild(icon)
		local lvStr,value,isMax,level = heroVoApi:getHeroHonorSkillLvAndValue(self.data.hid,sid,self.data.productOrder)
		local greSize=22
		local firstSize =27
		local secHeiPos = height - 100
		local thrHeiPos = height - 170
		if G_getCurChoseLanguage()=="cn" or G_getCurChoseLanguage()=="tw" then
			greSize=27
			firstSize=32
			secHeiPos =height -80
			thrHeiPos =height - 180
		end
		local lbTB={
			{str=getlocal("hero_honor_getHonorSkill"),size=firstSize,pos={(visibleSizeWidth - 60)/2,height - 10},aPos={0.5,1},align=kCCTextAlignmentCenter,vAlign=kCCVerticalTextAlignmentTop,widthSize=450},
			{str=getlocal(heroSkillCfg[sid].name)..lvStr,size=greSize,pos={140,secHeiPos},aPos={0,0.5},color=heroVoApi:getSkillColorByLv(level),align=kCCTextAlignmentLeft,vAlign=kCCVerticalTextAlignmentTop,widthSize=350},
			{str=getlocal(heroSkillCfg[sid].des,{value}),size=23,pos={140,thrHeiPos},aPos={0,0.5},align=kCCTextAlignmentLeft,vAlign=kCCVerticalTextAlignmentTop,widthSize=350},
		}
		for k,v in pairs(lbTB) do
			local strLb=GetTTFLabelWrap(v.str,v.size,CCSizeMake(v.widthSize,0),v.align,v.vAlign)
			strLb:setAnchorPoint(ccp(v.aPos[1],v.aPos[2]))
			if v.color then
				strLb:setColor(v.color)
			end
			strLb:setPosition(ccp(v.pos[1],v.pos[2]))
			skillBg:addChild(strLb)
		end
		skillBg:setScale(0.2)
		local scale=CCScaleTo:create(0.5,1)
		skillBg:runAction(scale)
	end
	local showSkillCallFunc=CCCallFunc:create(showSkillFunc)
	acArr:addObject(showSkillCallFunc)

	--显示确认按钮和授勋技能
	local showBtnDelay=CCDelayTime:create(2)
	acArr:addObject(showBtnDelay)
	local function showBtn()
		local function onConfirm()
			self.taskBtnItem:setEnabled(false)
			self.mvLayer:stopAllActions()
			self.mvLayer:removeFromParentAndCleanup(true)
			self.mvLayer=nil
			self:close()

			if self.parent and self.parent.close then
				self.parent:close()
			end
		end
		local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onConfirm,nil,getlocal("confirm"),25,518)
		local okBtn=CCMenu:createWithItem(okItem)
		okBtn:setPosition(ccp(visibleSizeWidth/2,60))
		okBtn:setTouchPriority(-(self.layerNum-1)*20-8)
		self.mvLayer:addChild(okBtn)
	end
	local showBtnCallFunc=CCCallFunc:create(showBtn)
	acArr:addObject(showBtnCallFunc)

	local sequence=CCSequence:create(acArr)
	self.mvLayer:runAction(sequence)
end

function heroHonorTaskNewDialog:refresh()
	local visibleSizeWidth = self.bgLayer:getContentSize().width
	self.data=heroVoApi:getHeroByHid(self.data.hid)
	local flag=false
	for k,v in pairs(self.taskCfg) do
		if(v[1]==self.data.taskID)then
			self.curStep=k
			flag=true
			break
		end
	end
	if(flag==false)then
		self.curStep=1
	end
	if(self.data.taskID == -100)then
		self.curStep=5
	end
	if(self.data.productOrder==5)then
		self.taskBtnItem:setEnabled(false)
		return
	end
	self.tv:reloadData()
	-- if(self.curStep and self.curStep>0)then
	-- 	self.tv:recoverToRecordPoint(ccp(0,(self.curStep - 1)*self.cellHeight))
	-- end
	self.taskBtn:setPosition(ccp(visibleSizeWidth/2,60))
	self.taskBtn2:setVisible(false)
	if(heroVoApi:getCurrentHonorHero()~=nil and heroVoApi:getCurrentHonorHero().hid==self.data.hid)then
		if(self.curStep==#self.taskCfg and self.data.taskProceed>=self.taskCfg[#self.taskCfg][2])then
			tolua.cast(self.taskBtnItem:getChildByTag(518),"CCLabelTTF"):setString(getlocal("hero_honor_doHonor"))
			self.taskBtn:setPosition(ccp(visibleSizeWidth/2+100,60))
			self.taskBtn2:setVisible(true)
			self.taskBtn2:setPosition(ccp(visibleSizeWidth/2-100,60))
			tolua.cast(self.taskBtnItem2:getChildByTag(519),"CCLabelTTF"):setString(getlocal("dailyTaskCancel"))
		else
			tolua.cast(self.taskBtnItem:getChildByTag(518),"CCLabelTTF"):setString(getlocal("dailyTaskCancel"))
		end
	else
		tolua.cast(self.taskBtnItem:getChildByTag(518),"CCLabelTTF"):setString(getlocal("daily_scene_get"))
	end	
	self.parent:refreshUI()
end

function heroHonorTaskNewDialog:dealWithEvent(event,data)
	if(data.type=="update")then
		self:refresh()
	end
end

function heroHonorTaskNewDialog:dispose()	
	if(self.mvLayer)then
		self.mvLayer:stopAllActions()
	end
	eventDispatcher:removeEventListener("hero.honor",self.honorListener)
end
