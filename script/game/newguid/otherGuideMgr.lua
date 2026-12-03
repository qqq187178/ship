otherGuideMgr=
{
	hasInit=false,
	curStep=1,
	bgLayer,
	bgLayer1,
	panel,
	arrow,
	guidLabel,
	isGuiding=false,
	selectSp,
	closeBtn,
	dArrowSp,
	isTextGoing=false,
	fastTickNum=0,
	eventListener=nil,
	waitingForGuideTb={}, 	--一个等待队列, 里面存的是所有等待引导的步数
	eventStepTb={},			--另一个队列, key是event, value是一个table, 存储在该event的哪个引导还没有做过, 加这个队列是为了当同一个event有多个引导的时候，让引导挨个出现
	checkGuideTb={},		--一个检查某个本地数据是否已经存在的tb
	path,--配置文件的路径
}

function otherGuideMgr:init()
	if(self.hasInit)then
		do return end
	end
	self.hasInit=true
	require "luascript/script/config/gameconfig/otherGuideCfgNew"
	self.path = "luascript/script/config/gameconfig/otherGuideCfgNew"

	local function listener(event,data)
		self:guideEventListener(event,data)
	end
	self.waitingForGuideTb={}
	self.eventStepTb={}
	self.eventListener=listener
	for k,v in pairs(otherGuideCfg) do
		if(v.event and v.event~="")then
			if(self:checkGuide(v.stepId)==false)then
				if(self.eventStepTb[v.event]==nil)then
					self.eventStepTb[v.event]={}
				end
				table.insert(self.eventStepTb[v.event],v.stepId)
				eventDispatcher:addEventListener(v.event,listener)
			end
		end
	end
	base:addNeedRefresh(self)
	self:checkOnInit()
end

function otherGuideMgr:checkOnInit()
	local isDispatch = false
	if self:checkGuide(96) == false then
		if medalVoApi:isOpenMedal() == 1 then
			eventDispatcher:dispatchEvent("guid.medal")
			isDispatch = true
        end
	end
	if self:checkGuide(176) == false then
		eventDispatcher:dispatchEvent("guid.mecha.start")
	end

	if self:checkGuide(205) == false and shipFormationVoApi and shipFormationVoApi:isOpen2() == true then
		eventDispatcher:dispatchEvent("guid.shipformation.start")
	end

    if self:checkGuide(224) == false and poseidonVoApi and poseidonVoApi:isOpen2() == true and poseidonVoApi:isFirst() then
		eventDispatcher:dispatchEvent("guid.poseidon.start")
	end

	if self:checkGuide(231) == false and relicVoApi and relicVoApi:checkOpen() == true then
		eventDispatcher:dispatchEvent("guid.relic.start")
	end

	-- if(isDispatch == false and self:checkGuide(1)==false)then
	-- 	local allTanks=tankVoApi:getAllTanks()
	-- 	for k,v in pairs(allTanks) do
	-- 	    if(tankCfg[k].inWarehouse)then
 --        		eventDispatcher:dispatchEvent("tank.addToWarehouse")
 --        		break
 --    		end
	-- 	end
	-- end
end

function otherGuideMgr:guideEventListener(event,data)
	for k,v in pairs(self.eventStepTb[event]) do
		if(self:checkGuide(v)==false)then
			local flag=false
			for k1,v1 in pairs(self.waitingForGuideTb) do
				if(v1==v)then
					flag=true
					break
				end
			end
			if(flag==false)then
				table.insert(self.waitingForGuideTb,v)
			end
		end
	end
end

function otherGuideMgr:tick()
	if(newGuidMgr.isGuiding or self.isGuiding)then
		do return end
	end
	local waitingStep=self.waitingForGuideTb[1]
	if(waitingStep==1)then
		if sceneController:getNextIndex()==1 and base.allShowedCommonDialog==0 and newGuidMgr:isNewGuiding()==false and SizeOfTable(G_SmallDialogDialogTb)==0 then
			portScene.sceneSp:setScale(portScene.minScale)
			portScene:focus(0,40)
			self:showGuide(waitingStep)
        end
    elseif (waitingStep==2 or waitingStep==10) and base.commonDialogOpened_WeakTb["heroTotalDialog"] ~= nil then
		self:showGuide(waitingStep)
	elseif (waitingStep==15 or waitingStep==19 or waitingStep==23 or waitingStep==28 or waitingStep==36 or waitingStep==51 or waitingStep==59 or waitingStep==80 or waitingStep==101 or waitingStep==121 or waitingStep==126 or waitingStep==141) then
        self:showGuide(waitingStep)
	elseif waitingStep == 71 and superEquipVoApi:checkIfMasterIsOpen() == true then
		self:showGuide(waitingStep)
	elseif waitingStep == 96 and medalVoApi:isOpenMedal() == 1 and base.allShowedCommonDialog==0 and SizeOfTable(G_SmallDialogDialogTb)==0 then
		self:showGuide(waitingStep)
	elseif waitingStep == 176 and newGuidMgr:isNewGuiding() ~= true and TDGuideMgr.isGuiding ~= true and portScene.startDeaccleary~=true 
		and mechaVoApi:checkOpen() == true and base.allShowedCommonDialog<=0 and SizeOfTable(G_SmallDialogDialogTb)<=0 and sceneController:getNextIndex()==1 then
		self:showGuide(waitingStep)
	elseif waitingStep == 205 and newGuidMgr:isNewGuiding() ~= true and TDGuideMgr.isGuiding ~= true and portScene.startDeaccleary~=true 
		and shipFormationVoApi and shipFormationVoApi:isOpen2() == true and base.allShowedCommonDialog<=0 and SizeOfTable(G_SmallDialogDialogTb)<=0 and sceneController:getNextIndex()==1 then
		self:showGuide(waitingStep)
    elseif waitingStep == 224 and newGuidMgr:isNewGuiding() ~= true and TDGuideMgr.isGuiding ~= true and portScene.startDeaccleary~=true 
        and poseidonVoApi and poseidonVoApi:isOpen2() == true and base.allShowedCommonDialog<=0 and SizeOfTable(G_SmallDialogDialogTb)<=0 and sceneController:getNextIndex()==1 then
        self:showGuide(waitingStep)
	elseif waitingStep == 231 and newGuidMgr:isNewGuiding() ~= true and TDGuideMgr.isGuiding ~= true and portScene.startDeaccleary~=true 
		and relicVoApi and relicVoApi:checkOpen() == true and base.allShowedCommonDialog<=0 and SizeOfTable(G_SmallDialogDialogTb)<=0 and sceneController:getNextIndex()==1 then
		self:showGuide(waitingStep)	
	end
end

--检查该步引导是否已经出现过，出现过的引导会在本地存数据
--param step 要检查的步骤
--return true or false,是否已经引导过
function otherGuideMgr:checkGuide(step)
	local dataKey="otherGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID).."@"..tostring(step)
	if(self.checkGuideTb[dataKey]==nil)then
		local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
		if(localData~=nil and localData~="")then
			self.checkGuideTb[dataKey]=true
		else
			self.checkGuideTb[dataKey]=false
		end
	end
	return self.checkGuideTb[dataKey]
end
function otherGuideMgr:getGuidCfg()	
	local oldGuidCfg = otherGuideCfg[self.curStep]
    local guidCfg = G_clone(oldGuidCfg)
    if self.curStep == 10 then
        if heroVoApi:heroHonorIsOpen()==true and playerVoApi:getPlayerLevel()>=heroFeatCfg.levelLimit then
            guidCfg.clickRect=CCRectMake(G_VisibleSizeWidth - 199,G_VisibleSizeHeight-724,174,90)
            guidCfg.panlePos=ccp(10,70)
            guidCfg.arrowDirect=1
            guidCfg.arrowPos=ccp(G_VisibleSizeWidth - 120,G_VisibleSizeHeight-530)
        else
            guidCfg.clickRect=CCRectMake(G_VisibleSizeWidth - 199,G_VisibleSizeHeight-564,174,90)
            guidCfg.panlePos=ccp(10,70)
            guidCfg.arrowPos=ccp(G_VisibleSizeWidth - 120,G_VisibleSizeHeight-660)
            guidCfg.arrowDirect=2
        end
  --   elseif self.curStep==29 and G_VisibleSizeHeight<1136 then
  --   	guidCfg.clickRect=CCRectMake(23,G_VisibleSizeHeight-615,145,70)
		-- guidCfg.arrowPos=ccp(105,240)
	elseif self.curStep==30 and base.harmonyversion == 1 then
		guidCfg.clickRect=CCRectMake(G_SW*0.5-146,60,292,90)
	-- elseif self.curStep==33 and G_VisibleSizeHeight<1136 then
 --    	guidCfg.clickRect=CCRectMake(G_VisibleSizeWidth/2+155,G_VisibleSizeHeight-615,145,70)
	-- 	guidCfg.arrowPos=ccp(G_VisibleSizeWidth/2+220,240)
	elseif self.curStep==49 and mainUI.m_mainTaskBg == nil then
		guidCfg.clickRect=CCRectMake(290,-15,150,150)
		guidCfg.arrowPos=ccp(360,250)
	elseif tacticalVoApi:isShow() == 1 and (self.curStep == 15 or self.curStep == 51) then
		local oldClickRect = guidCfg.clickRect
        guidCfg.clickRect = CCRectMake(oldClickRect:getMinX(),oldClickRect:getMinY()-320,oldClickRect.size.width,oldClickRect.size.height)
        guidCfg.arrowPos = ccp(guidCfg.arrowPos.x,guidCfg.arrowPos.y-320)
        if self.curStep == 15 then
	        guidCfg.panlePos = ccp(guidCfg.panlePos.x,guidCfg.panlePos.y-320)
	    elseif self.curStep == 51 then
	        guidCfg.panlePos = ccp(guidCfg.panlePos.x,guidCfg.panlePos.y+300)
	    end
	elseif self.curStep == 96 and base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
		guidCfg.clickRect = CCRectMake(-15,G_VisibleSizeHeight-105,116,122)
	end
	return guidCfg
end

function otherGuideMgr:showGuide(step)
	self.isGuiding=true
	self.curStep=step

	self:showSpecialGuide()
	
	local guidCfg=self:getGuidCfg()

	if guidCfg.event ~= nil and guidCfg.event ~= "" then 	
		local dataKey="otherGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID).."@"..tostring(step)
		CCUserDefault:sharedUserDefault():setStringForKey(dataKey,"1")
		CCUserDefault:sharedUserDefault():flush()
		self.checkGuideTb[dataKey]=true
	end
	
    --海神雕像新增 动态取建筑位置
    local guideItem=nil
    local buildObj
    local params = {}
    if self.curStep==224 then
        buildObj=buildings.allBuildings[126]
	elseif self.curStep==231 then
        buildObj=buildings.allBuildings[127]
    end
    if buildObj and buildObj.buildSp then
        guideItem=buildObj.buildSp
    end
    if guideItem then
        self:setGuideStepField(self.curStep,guideItem,nil,nil,params)
    end

	local startSpTb={}
	
	local function tmpFunc()
		if otherGuideCfg[self.curStep].clickToNext==true then --点击屏幕跳入下一步
			self:toNextStep()
		end
	end
	if self.bgLayer==nil then
		self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),tmpFunc)
		self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
		self.bgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
		self.bgLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
		self.bgLayer:setTouchPriority(-320)
		self.bgLayer:setOpacity(0)
		sceneGame:addChild(self.bgLayer,8) --背景透明遮挡层，第7层
		
		-- local function clickAreaHandler()				
		-- end
		-- self.selectSp=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),clickAreaHandler)
		-- self.selectSp:setAnchorPoint(ccp(0,0))
		-- self.selectSp:setTouchPriority(-1)
		-- self.selectSp:setIsSallow(false)
		-- self.bgLayer:addChild(self.selectSp)
		-- self.selectSp:setVisible(false)
	end
	if guidCfg.clickRect~=nil then
		-- self.selectSp:setVisible(true)
		-- self.selectSp:setPosition(ccp(guidCfg.clickRect:getMinX(),guidCfg.clickRect:getMinY()))
		-- self.selectSp:setContentSize(CCSizeMake(guidCfg.clickRect.size.width,guidCfg.clickRect.size.height))
	else
		self:showQuan(false)
		-- self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
		-- self.selectSp:setVisible(false)
	end	
	if guidCfg.hasPanel==true then --新手引导面板
		self:showPanel()
		self.panel=tolua.cast(self.panel,"CCNode")
		self.panel:setVisible(true)
	else
		if self.panel~=nil then
			self.panel=tolua.cast(self.panel,"CCNode")
			self.panel:setVisible(false)
		end
		if guidCfg.clickRect ~= nil then
			self:showQuan(true)
		end
		-- if self.arrow~=nil then
		-- 	self.arrow=tolua.cast(self.arrow,"CCNode")
		-- 	self.arrow:setVisible(false)
		-- end
		
		if guidCfg.clickRect~=nil then
			self.bgLayer:setNoSallowArea(guidCfg.clickRect)
		end
	end
end

function otherGuideMgr:showQuan(show)
    local function addQuanEff()
        local item1 = CCSprite:createWithSpriteFrameName("wGuideFlicker_r2.png")
        item1:setAnchorPoint(ccp(0.5,0.5))
        item1:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item1)
        local acRotate = CCRotateBy:create(3,180)
        local acForever = CCRepeatForever:create(acRotate)
        item1:runAction(acForever)

        local item2 = CCSprite:createWithSpriteFrameName("wGuideFlicker_tri.png")
        item2:setAnchorPoint(ccp(0.5,0.5))
        item2:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item2)
        local scaleTo21=CCScaleTo:create(0.5, 0.7);
        local scaleTo22=CCScaleTo:create(0.5, 1);
        local acArr2=CCArray:create()
        acArr2:addObject(scaleTo21)
        acArr2:addObject(scaleTo22)
        local seq2=CCSequence:create(acArr2)
        local acForever2 = CCRepeatForever:create(seq2)
        item2:runAction(acForever2)

        local item3 = CCSprite:createWithSpriteFrameName("wGuideFlicker_inR.png")
        item3:setAnchorPoint(ccp(0.5,0.5))
        item3:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item3)
        local scaleTo31=CCScaleTo:create(0.5, 0.6);
        local scaleTo32=CCScaleTo:create(0.5, 1.1);
        local acArr3=CCArray:create()
        acArr3:addObject(scaleTo31)
        acArr3:addObject(scaleTo32)
        local seq3=CCSequence:create(acArr3)
        local acForever3 = CCRepeatForever:create(seq3)
        item3:runAction(acForever3)

        local item4 = CCSprite:createWithSpriteFrameName("wGuideFlicker_r1.png")
        item4:setAnchorPoint(ccp(0.5,0.5))
        item4:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item4)
        local scaleTo41=CCScaleTo:create(1, 0.6);
        local scaleTo42=CCScaleTo:create(0, 3);
        local fade40 = CCFadeTo:create(0,0)
        local fade41 = CCFadeTo:create(0.5,255)
        local fade42 = CCFadeTo:create(0.5,0)
        local acArr41=CCArray:create()
        acArr41:addObject(scaleTo41)
        acArr41:addObject(scaleTo42)
        local seq41=CCSequence:create(acArr41)
        local acArr42=CCArray:create()
        acArr42:addObject(fade40)
        acArr42:addObject(fade41)
        acArr42:addObject(fade42)
        local seq42=CCSequence:create(acArr42)
        local acForever41 = CCRepeatForever:create(seq41)
        local acForever42 = CCRepeatForever:create(seq42)
        item4:runAction(acForever41)
        item4:runAction(acForever42)

        local item5 = CCSprite:createWithSpriteFrameName("wGuideFlicker_in.png")
        item5:setAnchorPoint(ccp(0.5,0.5))
        item5:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item5)
        local scaleTo51=CCScaleTo:create(0.5, 1.5);
        local scaleTo52=CCScaleTo:create(0.5, 1);
        local fade50 = CCFadeTo:create(0,0)
        local fade51 = CCFadeTo:create(0.5,255)
        local fade52 = CCFadeTo:create(0.5,0)
        local acArr51=CCArray:create()
        acArr51:addObject(scaleTo51)
        acArr51:addObject(scaleTo52)
        local seq51=CCSequence:create(acArr51)
        local acArr52=CCArray:create()
        acArr52:addObject(fade50)
        acArr52:addObject(fade51)
        acArr52:addObject(fade52)
        local seq52=CCSequence:create(acArr52)
        local acForever51 = CCRepeatForever:create(seq51)
        local acForever52 = CCRepeatForever:create(seq52)
        item5:runAction(acForever51)
        item5:runAction(acForever52)

        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        item1:setBlendFunc(blendFunc)
        item2:setBlendFunc(blendFunc)
        item3:setBlendFunc(blendFunc)
        item4:setBlendFunc(blendFunc)
        item5:setBlendFunc(blendFunc)

        local item6 = CCSprite:createWithSpriteFrameName("wGuideFlicker_in.png")
        item6:setAnchorPoint(ccp(0.5,0.5))
        item6:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item6)
        item6:setOpacity(0)


        local function playEff()
            G_addOneEff(item6, getCenterPoint(item6), 28, "wGuideGlow_",{isRemove=true,isOne=true,startIdx=9,scale=1,delay=1/30,isblend=true,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})--&&
        end
        local callFuncPlay=CCCallFunc:create(playEff)
        local delayPlay1=CCDelayTime:create(0.3)
        local delayPlay2=CCDelayTime:create(0.7)
        local acArrPlay=CCArray:create()
        acArrPlay:addObject(delayPlay1)
        acArrPlay:addObject(callFuncPlay)
        acArrPlay:addObject(delayPlay2)
        local seqPlay=CCSequence:create(acArrPlay)
        local acForeverPlay = CCRepeatForever:create(seqPlay)
        item6:runAction(acForeverPlay)
    end
    if show then
        local guidCfg = self:getGuidCfg()
        
        if self.quan_out == nil then
            self.quan_out = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_out.png")
            self.quan_out:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(self.quan_out, 6)
            self.quan_out:setPosition(0, 0)
            self.quan_out:setOpacity(0)
        end
        
        if self.quan == nil then
            self.quan = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_in.png")
            self.quan:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(self.quan, 6)
            self.quan:setPosition(0, 0)
            self.quan:setOpacity(0)
            addQuanEff()
        end

        local hengLineMoveY = guidCfg.clickRect:getMinY() + guidCfg.clickRect.size.height / 2
        local shuLineMoveX = guidCfg.clickRect:getMinX() + guidCfg.clickRect.size.width / 2
        local xs = (guidCfg.clickRect.size.width - 30) / self.quan:getContentSize().width
        local ys = (guidCfg.clickRect.size.height - 30) / self.quan:getContentSize().height
        local scale = 1
        if xs > ys then
            scale = ys
        else
            scale = xs
        end
        
        self.quan:stopAllActions()
        local fadeIn = CCFadeIn:create(0.2)
        local moveTo = CCMoveTo:create(0.2, CCPointMake(shuLineMoveX, hengLineMoveY))
        local scaleTo = CCScaleTo:create(0.2, scale)
        local arr = CCArray:create()
        -- if self.quan:getOpacity() == 0 then
        --     arr:addObject(fadeIn)
        -- end
        arr:addObject(moveTo)
        arr:addObject(scaleTo)
        local seq = CCSpawn:create(arr)
        self.quan:runAction(seq)
    else
        if self.quan ~= nil then
            self.quan:stopAllActions()
            self.quan:removeFromParentAndCleanup(true)
            self.quan = nil
        end
        if self.quan_out ~= nil then
            self.quan_out:stopAllActions()
            self.quan_out:removeFromParentAndCleanup(true)
            self.quan_out = nil
        end
    end
    
end

function otherGuideMgr:showPanel()
	local guidCfg=self:getGuidCfg() --otherGuideCfg[self.curStep]
	if self.panel==nil then
		self.panel=CCNode:create()
		self.gn=CCSprite:createWithSpriteFrameName("newOtherGuide_woman.png") --姑娘
		self.panel:addChild(self.gn)
		 
		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(20, 20, 10, 10);
		local function cellClick(hd,fn,idx)
		end
		self.headerSprie =LuaCCSprite:createWithSpriteFrameName("newOtherGuide_Bg.png",cellClick)--对话背景
		self.headerSprie:ignoreAnchorPointForPosition(false)
		self.headerSprie:setAnchorPoint(ccp(0,0))
		self.headerSprie:setTouchPriority(0)
		self.panel:addChild(self.headerSprie)

		self.titleBg = CCSprite:createWithSpriteFrameName("newOtherGuide_nameBg.png")
		self.titleBg:setAnchorPoint(ccp(0,1))
		self.titleBg:setPosition(0,self.headerSprie:getContentSize().height-1)
		self.headerSprie:addChild(self.titleBg)

		self.gnNameLb = GetTTFLabelWrap(getlocal("newGuide3_person_name1"),G_t4,CCSize(G_VisibleSize.width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		self.gnNameLb:setAnchorPoint(ccp(0,0.5))
		self.gnNameLb:setPosition(50,self.titleBg:getContentSize().height/2)
		self.gnNameLb:setColor(G_ColorWhite)
		self.titleBg:addChild(self.gnNameLb)

		self.guidLabel=GetTTFLabelWrap("",G_t5,CCSize(G_VisibleSize.width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		self.guidLabel:setAnchorPoint(ccp(0,1))
		self.guidLabel:setPosition(50,self.headerSprie:getContentSize().height-50)
		self.headerSprie:addChild(self.guidLabel) --添加文本框
		local function closeBtnHandler()
			guidCfg=self:getGuidCfg()--otherGuideCfg[self.curStep]
			if guidCfg.hasCloseBtn~=true then
				do return end
			end
			local function callBack()
				self:endNewGuid()
			end
			PlayEffect(audioCfg.mouseClick)   
			G_showSureAndCancle(100,getlocal("guide_skip_prompt"),callBack)
		end
		self.closeBtn= LuaCCSprite:createWithSpriteFrameName("newOtherGuide_close.png",closeBtnHandler)
		self.closeBtn:setPosition(self.headerSprie:getContentSize().width-self.closeBtn:getContentSize().width/2-5,self.headerSprie:getContentSize().height-self.closeBtn:getContentSize().height/2-5)
		self.closeBtn:setTouchPriority(-321)
		self.headerSprie:addChild(self.closeBtn)
		 
		----以下面板上的倒三角----
		self.dArrowSp=CCSprite:createWithSpriteFrameName("DownArow1.png")
		local spcArr=CCArray:create()
		for kk=1,12 do
			local nameStr="DownArow"..kk..".png"
			local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
			spcArr:addObject(frame)
		end
		local animation=CCAnimation:createWithSpriteFrames(spcArr)
		animation:setRestoreOriginalFrame(true);
		animation:setDelayPerUnit(0.08)
		local animate=CCAnimate:create(animation)
		local repeatForever=CCRepeatForever:create(animate)
		self.dArrowSp:runAction(repeatForever)
		self.dArrowSp:setAnchorPoint(ccp(1,0))
		self.dArrowSp:setPosition(ccp(self.headerSprie:getContentSize().width,2))
		self.panel:addChild(self.dArrowSp)
		 ----以上面板上的倒三角----
		self.bgLayer:addChild(self.panel)
	end
	if self.dArrowSp~=nil then
		self.dArrowSp=tolua.cast(self.dArrowSp,"CCNode")
		self.dArrowSp:setVisible(false)
	end

	if guidCfg.girlPos == 2 then -- 姑娘在右侧
		self.gn:setAnchorPoint(ccp(1,0))
		self.gn:setPosition(ccp(G_SW,180))
		self.gn:setFlipX(true)
	else
		self.gn:setAnchorPoint(ccp(0,0))
		self.gn:setPosition(ccp(0,180))
	end

	if guidCfg.hasCloseBtn==true then --面板上的关闭按钮
		 self.closeBtn:setVisible(true)
	else
		 self.closeBtn:setVisible(false)
	end
	self.guidLabel:setString(getlocal("other_guide_tip_"..self.curStep))
	self.panel:setPosition(0,guidCfg.panlePos.y)
	self.panel:stopAllActions()
	
	if self.headerSprie~=nil then
		self.headerSprie:stopAllActions()
		self.headerSprie:setOpacity(0)
	end
	
	if self.gn~=nil then
		 self.gn:stopAllActions()
		self.gn:setOpacity(0)
	end

	if self.titleBg~=nil then
		self.titleBg:stopAllActions()
		self.titleBg:setOpacity(0)
	end

	if self.gnNameLb~=nil then
		self.gnNameLb:stopAllActions()
		self.gnNameLb:setOpacity(0)
	end

	if self.guidLabel~=nil then
		self.guidLabel:stopAllActions()
		self.guidLabel:setOpacity(0)
		if guidCfg.showGirl~=nil and guidCfg.showGirl==false then
			self.gn=tolua.cast(self.gn,"CCNode")
			self.gn:setVisible(false)
		else
			self.gn=tolua.cast(self.gn,"CCNode")
			self.gn:setVisible(true)
		end
	end

	self:showQuan(false)

	if self.closeBtn~=nil and self.closeBtn:isVisible()==true then
		self.closeBtn:stopAllActions()
		self.closeBtn:setOpacity(0)
	end
	

	local function showP()
		if self.curStep == 1 then
			portScene.sceneSp:setScale(portScene.minScale)
			portScene:focus(0,40)
		end

		local function showSpHandler(targetSp)
			if targetSp then
				targetSp:stopAllActions()
				local fadeIn=CCFadeIn:create(0.3)
				targetSp:setOpacity(0)
				targetSp:runAction(fadeIn)
			end	
		end
		showSpHandler(self.headerSprie)
		showSpHandler(self.gn)
		showSpHandler(self.titleBg)
		showSpHandler(self.gnNameLb)	

		if self.dArrowSp~=nil then
			if guidCfg.clickToNext==true then
				self.dArrowSp:setVisible(true)
			else
				self.dArrowSp:setVisible(false)
			end
		end
		
		if self.guidLabel~=nil then
			self.guidLabel:stopAllActions()
			local fadeIn=CCFadeIn:create(0.3)
			self.guidLabel:setOpacity(0)
			self.guidLabel:runAction(fadeIn)
		end	
		
		if self.closeBtn~=nil and self.closeBtn:isVisible()==true then
			self.closeBtn:stopAllActions()
			local fadeIn=CCFadeIn:create(0.3)
			self.closeBtn:setOpacity(0)
			self.closeBtn:runAction(fadeIn)
		end
		if guidCfg.clickRect~=nil then
			self:showQuan(true)
			if self.curStep == 213 or self.curStep == 215 or self.curStep == 216 then
				--舰队编制特殊处理 有光圈还需要全屏幕可点
			else
				self.bgLayer:setNoSallowArea(guidCfg.clickRect)
			end
		end
	end
	local delay=CCDelayTime:create(guidCfg.delayTime==nil and 1 or guidCfg.delayTime)
	local ffunc=CCCallFuncN:create(showP)
	local fseq=CCSequence:createWithTwoActions(delay,ffunc)
	self.panel:runAction(fseq)
end

function otherGuideMgr:toNextStep(nextId)
	if self.curStep == 177 then
		G_showLoginLoading(1)
	end
	if self.bgLayer~=nil then
		self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
	end
	local nextStep
	if nextId~=nil then
		nextStep=nextId
	elseif(self.curStep)then
		nextStep=otherGuideCfg[self.curStep].toStepId
	end
	if(nextStep==nil or nextStep=="")then
		self:endNewGuid()
	else
		self:showGuide(nextStep)
	end
	if self.curStep == 178 then
		G_cancleLoginLoading()
	end
end

local mechaJpgLayer = nil
function otherGuideMgr:showSpecialGuide()
	-- 机甲战士分镜图 一共5张
	if self.curStep == 177 then

		mechaJpgLayer = CCLayer:create()
		mechaJpgLayer:setPosition(0,0)
		sceneGame:addChild(mechaJpgLayer,100)

		local subStepIdx = 0
		local isPlaying = false
		local isEnd = false

		local function addJpgPic(pic,posX)
			local sp = CCSprite:create("public/mecha/guide/mecha_guide_pic"..pic..".jpg")
			if pic == 4 then
				sp:setAnchorPoint(ccp(0.5, 0.5))
				sp:setPosition(G_SW/2, G_SH/2)
				sp:setScale(2.5)
			else
				sp:setAnchorPoint(ccp(0,0))
				sp:setPosition(posX,0)
			end
			mechaJpgLayer:addChild(sp)
			return sp
		end
		local sp1 = addJpgPic(1, 0)
		local sp2, sp3, sp4

		local function clickHandler()
			if G_checkClickEnable()==false then
	            do return end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
	        PlayEffect(audioCfg.mouseClick)

	        if isEnd == true then
	        	do return end
	        end

	        if self.curStep ~= 177 then
	        	do return end
	        end

	        if isPlaying == true then
	        	do return end
	        end

	        isPlaying = true
	        subStepIdx = subStepIdx + 1

	        print("subStepIdx == ",subStepIdx)

	        if subStepIdx == 1 then
				sp2 = addJpgPic(2, G_SW)
	        	local function func1()
	        		if G_isNull(sp1) == false then
	        			sp1:removeFromParentAndCleanup(true)
	        			sp1 = nil
	        		end
	        	end
	        	local move1 = CCMoveTo:create(0.3, ccp(-G_SW, 0))
	        	local cb1 = CCCallFunc:create(func1)
	        	local move2 = CCMoveTo:create(0.3, ccp(0, 0))
	        	if G_isNull(sp1) == false then
		        	sp1:runAction(G_getActionSequence({move1, cb1}))
		        end
	        	sp2:runAction(move2)
	        elseif subStepIdx == 2 then
	        	sp3 = addJpgPic(3, -G_SW)
	        	local function func1()
	        		if G_isNull(sp2) == false then
	        			sp2:removeFromParentAndCleanup(true)
	        			sp2 = nil
	        		end
	        	end
	        	local move1 = CCMoveTo:create(0.3, ccp(G_SW, 0))
	        	local cb1 = CCCallFunc:create(func1)
	        	local move2 = CCMoveTo:create(0.3, ccp(0, 0))
	        	if G_isNull(sp2) == false then
		        	sp2:runAction(G_getActionSequence({move1, cb1}))
		        end
	        	sp3:runAction(move2)
	        elseif subStepIdx == 3 then
	        	sp4 = addJpgPic(4, 0)
	        	local function func1()
	        		if G_isNull(sp3) == false then
	        			sp3:removeFromParentAndCleanup(true)
	        			sp3 = nil
	        		end
	        	end
	        	local scale1 = CCScaleTo:create(0.3, 0.9, 0.9)
	        	local scale2 = CCScaleTo:create(0.05, 1, 1)
	        	local cb1 = CCCallFunc:create(func1)
	        	sp4:runAction(G_getActionSequence({scale1, scale2, cb1}))
	        elseif subStepIdx == 4 then
	        	isEnd = true
	        	if G_isNull(mechaJpgLayer) == false then
        			mechaJpgLayer:removeFromParentAndCleanup(true)
        			mechaJpgLayer = nil
        		end
        		self:toNextStep()
	        end

	        isPlaying = false
		end
		local touchSp = G_addScale9Sp(mechaJpgLayer, ccp(0,0), "new_content_black.png", CCRect(9, 9, 1, 1), CCSizeMake(G_SW, G_SH), {callFun=clickHandler, anchorCcp=ccp(0,0), childNum=1} )  
		touchSp:setTouchPriority(-321)
		touchSp:setVisible(false)
    elseif self.curStep == 178 then
    	portScene.sceneSp:setScale(portScene.minScale)
		portScene:focus(0,-2048+G_SH)
	elseif self.curStep == 206 then
		portScene:focus(0,-334)
    elseif self.curStep == 224 then
		portScene:focus(-1240,-405)
	elseif self.curStep == 231 then
		portScene:focus(-1598,110)
    end
end

--设置教学步骤的某些字段的数值
--pullFlag：--引导元素所在板子是否有向上拉取的动作，有的话引导元素最终在屏幕中显示的位置与初始化时的位置相差一个屏幕高度
function otherGuideMgr:setGuideStepField(step,guideSp,pullFlag,otherSpTb,params)

    if otherGuideCfg[step] then
        local clickRect=nil
        if params then
            if params.panlePos then
                otherGuideCfg[step].panlePos=params.panlePos
            end
        end
	    local offestY=0
        if pullFlag and pullFlag==true then
            offestY=G_VisibleSizeHeight
        end
        if params and params.clickRect then
            clickRect=params.clickRect
        else
            if guideSp then
            	local mx,my = 0,0
            	if params and params.mx then
            		mx = params.mx --x坐标偏移量
            	end
            	if params and params.my then
            		my = params.my --y坐标偏移量
            	end
                local x,y,width,height=G_getSpriteWorldPosAndSize(guideSp,1)
                y=y+offestY
                local scale=otherGuideCfg[step].scale or 1
                clickRect=CCRectMake(x-(scale-1)*width*0.5+mx,y-(scale-1)*height*0.5+my,width*scale,height*scale)
            end
        end
        otherGuideCfg[step].clickRect=clickRect
        if clickRect then
            if otherGuideCfg[step].panelOffsetY then
                otherGuideCfg[step].panlePos=ccp(10,clickRect:getMinY()+otherGuideCfg[step].panelOffsetY)
            end
            -- print("otherstep"..step..".clickRect=".."{"..clickRect:getMinX()..","..clickRect:getMinY()..","..clickRect.size.width..","..clickRect.size.height.."}")
        end
        if otherSpTb then
            -- print("otherstep"..step..".otherRectTb===>")
            local otherRectTb=otherGuideCfg[step].otherRectTb or {}
           	local otherSp,idx=otherSpTb[1],otherSpTb[2]
        	if otherRectTb[idx]==nil and otherSp and idx then
        		local x,y,width,height=G_getSpriteWorldPosAndSize(otherSp)
                y=y+offestY
                if step==63 then
                	width,height=110,60
            	elseif step==53 then
            		width,height=310,85
                end
                otherRectTb[idx]={x,y,width,height}
                -- print("{"..x..","..y..","..width..","..height.."}")
        	end
            otherGuideCfg[step].otherRectTb=otherRectTb
        end
    end
end

function otherGuideMgr:endNewGuid()
	if self.bgLayer~=nil then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	if(self.waitingForGuideTb[1])then
		table.remove(self.waitingForGuideTb,1)
	end
	self.isGuiding=false
	-- self.selectSp=nil
	self.panel=nil
	-- self.arrow=nil
	self.guidLabel=nil
	self.closeBtn=nil
	self.headerSprie=nil
	self.gn=nil
	self.dArrowSp=nil
	self.quan = nil
	self.quan_out = nil
end

function otherGuideMgr:clear()
	if(self.eventListener~=nil)then
		for k,v in pairs(otherGuideCfg) do
			if(v.event and v.event~="")then
				eventDispatcher:removeEventListener(v.event,self.eventListener)
			end
		end
	end

	self.quan = nil
	self.quan_out = nil
	self.hasInit=false
	self.curStep=1
	self.bgLayer=nil
	self.bgLayer1=nil
	self.panel=nil
	-- self.arrow=nil
	self.guidLabel=nil
	self.isGuiding=false
	self.selectSp=nil
	self.closeBtn=nil
	self.dArrowSp=nil
	self.isTextGoing=false
	self.fastTickNum=0
	self.eventListener=nil
	self.waitingForGuideTb={}
	self.eventStepTb={}
	self.checkGuideTb={}

	if self.path then
        package.loaded[self.path] = nil
        self.path = nil
    end
end
