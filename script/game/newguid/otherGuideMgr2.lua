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

	curGuidCfg,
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
		-- print("xxxxxxx......2",v.stepId)
		-- if G_isGermony() and v.stepId==49 then
		-- 	v.clickRect=CCRectMake(-25,150,140,140)
  --           v.arrowPos=ccp(60,380)
		-- end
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
		guidCfg.clickRect=CCRectMake(G_VisibleSizeWidth/2+60,60,180,90)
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
	end
	return guidCfg
end

function otherGuideMgr:checkOnInit()
	local isDispatch = false
	if self:checkGuide(96) == false then
		if medalVoApi:isOpenMedal() == 1 then
			eventDispatcher:dispatchEvent("guid.medal")
			isDispatch = true
        end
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
	elseif (waitingStep==15 or waitingStep==19 or waitingStep==23 or waitingStep==28 or waitingStep==36 or waitingStep==43 or waitingStep==51 or waitingStep==59 or waitingStep==80 or waitingStep==101 or waitingStep==121 or waitingStep==126 or waitingStep==141) then
        self:showGuide(waitingStep)
	elseif waitingStep == 71 and superEquipVoApi:checkIfMasterIsOpen() == true then
		self:showGuide(waitingStep)
	elseif waitingStep == 96 and medalVoApi:isOpenMedal() == 1 and base.allShowedCommonDialog==0 and SizeOfTable(G_SmallDialogDialogTb)==0 then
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

function otherGuideMgr:showGuide(step)	
	self.isGuiding=true
	self.curStep=step

	self.curGuidCfg=self:getGuidCfg()

	if self.curGuidCfg.event ~= nil and self.curGuidCfg.event ~= "" then 	
		local dataKey="otherGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID).."@"..tostring(step)
		CCUserDefault:sharedUserDefault():setStringForKey(dataKey,"1")
		CCUserDefault:sharedUserDefault():flush()
		self.checkGuideTb[dataKey]=true
	end
		
	if self.bgLayer==nil then
		local function tmpFunc()
			if self.curGuidCfg.clickToNext==true then --点击屏幕跳入下一步
				self:toNextStep()
			end
		end
		self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),tmpFunc)
		self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
		self.bgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
		self.bgLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
		self.bgLayer:setTouchPriority(-320)
		self.bgLayer:setOpacity(0)
		sceneGame:addChild(self.bgLayer,8) --背景透明遮挡层，第7层
	end

	self:hidingGuild() --先隐藏之前的教学页面

	if self.arrow ~= nil then
        self.arrow:stopAllActions()
        self.arrow:setVisible(false)
    end

    if self.dArrowSp~=nil then
        self.dArrowSp:stopAllActions()
        self.dArrowSp:setVisible(false)
    end

    if self.headerSprie~=nil then
    	self.headerSprie:stopAllActions()
        self.headerSprie:setVisible(false)
    end

    if self.closeBtn~=nil then
        self.closeBtn:stopAllActions()
        self.closeBtn:setVisible(false)
    end

    if self.gn~=nil then
        self.gn:stopAllActions()
        self.gn:removeFromParentAndCleanup(true)
        self.gn = nil
    end

    if self.guidLabel then
        self.guidLabel:stopAllActions()
        self.guidLabel:removeFromParentAndCleanup(true)
        self.guidLabel = nil
    end

    if self.panel~=nil then
		self.panel:stopAllActions()
		self.panel:setVisible(false)
	end


	if self.curGuidCfg.clickRect~=nil then
		self.bgLayer:setNoSallowArea(self.curGuidCfg.clickRect)
	else
		self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
	end

	if self.curGuidCfg.hasPanel==true then
		self:showPanel()
	else
		local function realShow()
            if self.curGuidCfg.clickRect~=nil then
                self:showSelectSp()
				self:showArrowSp()
            end
        end
        local delay=CCDelayTime:create(self.curGuidCfg.delayTime==nil and 0.4 or self.curGuidCfg.delayTime)
        local ffunc=CCCallFuncN:create(realShow)
        local fseq=CCSequence:createWithTwoActions(delay,ffunc)
        self.bgLayer:runAction(fseq)
	end
end

function otherGuideMgr:showPanel()
	if self.panel==nil then
		self.panel=CCNode:create()
		self.panel:setAnchorPoint(ccp(0.5,0))
		self.bgLayer:addChild(self.panel,5)

		local function cellClick(hd,fn,idx)
		end
		self.headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("guidPanel.png",CCRect(70, 46, 1, 1),cellClick)--对话背景
		self.headerSprie:setTouchPriority(0)
		self.panel:addChild(self.headerSprie,1)

		local function closeBtnHandler()
			if self.curGuidCfg.hasCloseBtn~=true then
				do return end
			end
			local function callBack()
				self:endNewGuid()
			end
			PlayEffect(audioCfg.mouseClick)   
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("guide_skip_prompt"),nil,100)
		end
		local closeBtnItem = GetButtonItem("guidBtn.png","guidBtn_down.png","guidBtn_down.png",closeBtnHandler)
        closeBtnItem:setAnchorPoint(CCPointMake(1,0))
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
		self.closeBtn:setPosition(self.headerSprie:getContentSize().width-30,self.headerSprie:getContentSize().height-6)
		self.closeBtn:setTouchPriority(-321)
		self.headerSprie:addChild(self.closeBtn,1)

		----以下面板上的倒三角----
		self.dArrowSp=CCSprite:createWithSpriteFrameName("DownArow1.png")
		self.dArrowSp:setAnchorPoint(ccp(1,0))
		self.headerSprie:addChild(self.dArrowSp,2)
		 ----以上面板上的倒三角----
	else
		self.panel:setVisible(true)
	end

	local contentStartX = 20
    local contentWidth = G_VisibleSizeWidth - 40
    local contentHeight = 100
    local isUp = true

    
    if self.curGuidCfg.showGirl ~= 0 then--这里是跟新手引导不一样的地方，因为以前默认没有配置时都显示人物头像
        self.gn=CCSprite:create("public/optimize/storyGuidWoman.png") --姑娘
        self.gn:setAnchorPoint(ccp(0,0))
        self.headerSprie:addChild(self.gn,3)
        self.gn:setOpacity(0)
        contentStartX = contentStartX + self.gn:getContentSize().width
    end

    if self.curGuidCfg.hasPanel and self.curGuidCfg.hasPanel == true then
        local lbFontSize,lbFontColor = 22,ccc3(205,253,255)
        local lbMaxWidth = contentWidth - contentStartX - 20 -- 文字的最大可显示区域
        self.guidLabel= GetTTFLabel(getlocal("other_guide_tip_"..self.curStep),lbFontSize)
        if self.guidLabel:getContentSize().width > lbMaxWidth then--如果文字多行显示
            self.guidLabel=GetTTFLabelWrap(getlocal("other_guide_tip_"..self.curStep),lbFontSize,CCSize(lbMaxWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        elseif self.guidLabel:getContentSize().width > 300 then
            contentWidth = self.guidLabel:getContentSize().width + contentStartX + 20
        else
            contentWidth = 300 + contentStartX + 20
            contentStartX = contentStartX + (300 - self.guidLabel:getContentSize().width)/2
        end
        self.guidLabel:setAnchorPoint(ccp(0,0.5))
        self.headerSprie:addChild(self.guidLabel,4) --添加文本框
        self.guidLabel:setColor(lbFontColor)
        self.guidLabel:setOpacity(0)

        contentHeight = 60 + self.guidLabel:getContentSize().height
        if contentHeight < 100 then
            contentHeight = 100
        end

        self.headerSprie:setVisible(true)
        self.headerSprie:setContentSize(CCSizeMake(contentWidth,contentHeight))
        self.headerSprie:setOpacity(0)

        if self.curGuidCfg.panleArrow and self.curGuidCfg.panleArrow == 1 then
            self.headerSprie:setAnchorPoint(ccp(0,1))
            isUp = false
        else
            self.headerSprie:setAnchorPoint(ccp(0,0))
            isUp = true
        end

        if self.guidLabel then
            self.guidLabel:setPosition(ccp(contentStartX,contentHeight/2))
            -- self.guidLabel:setString("")
        end
    end
    self.panel:setPosition(ccp(G_VisibleSizeWidth/2 - contentWidth/2,self.curGuidCfg.panlePos.y))


    if self.dArrowSp then
        if self.curGuidCfg.clickToNext==true then
	        self.dArrowSp:setPosition(ccp(contentWidth,2))
	        self.dArrowSp:setVisible(true)
	        self.dArrowSp:setOpacity(0)
	    else
	    	self.dArrowSp:setVisible(false)
	    end
    end
    
    if self.closeBtn then
        if self.curGuidCfg.hasCloseBtn==true then --面板上的关闭按钮
	        self.closeBtn:setPosition(contentWidth-30,contentHeight-6)
	        self.closeBtn:setVisible(true)
	        self.closeBtn:setOpacity(0)
	    else
	    	self.closeBtn:setVisible(false)
	    end
    end

	local function showP()
		if self.curStep == 1 then
			portScene.sceneSp:setScale(portScene.minScale)
			portScene:focus(0,40)
		elseif self.curGuidCfg.portFocus ~= nil then
			portScene:focus(self.curGuidCfg.portFocus.x,self.curGuidCfg.portFocus.y)
		end
		if self.headerSprie~=nil and self.curGuidCfg.hasPanel and self.curGuidCfg.hasPanel == true then
			local fadeIn=CCFadeIn:create(0.3)
			self.headerSprie:runAction(fadeIn)
		end			
		if self.gn~=nil then
			local fadeIn=CCFadeIn:create(0.3)
			self.gn:runAction(fadeIn)
		end

		if self.dArrowSp~=nil and self.curGuidCfg.clickToNext and self.curGuidCfg.clickToNext==true then
			local function showDArrowSpFun()
                self:showDArrowSp()
            end
            local showFun = CCCallFuncN:create(showDArrowSpFun)
            local fadeIn=CCFadeIn:create(0.1)
            local seq = CCSequence:createWithTwoActions(fadeIn,showFun)
            self.dArrowSp:runAction(seq)
		end
				
		if self.guidLabel~=nil then
			local fadeIn=CCFadeIn:create(0.3)
			self.guidLabel:runAction(fadeIn)
		end	
		if self.closeBtn~=nil and self.curGuidCfg.hasCloseBtn and self.curGuidCfg.hasCloseBtn==true then
			local fadeIn=CCFadeIn:create(0.3)
			self.closeBtn:runAction(fadeIn)
		end
		if self.curGuidCfg.clickRect then
			self:showArrowSp()
		end
	end
	local function realShow()
        if self.curGuidCfg.clickRect==nil then
            showP()
        else
            self:showSelectSp(showP)
        end
    end
	local delay=CCDelayTime:create(self.curGuidCfg.delayTime==nil and 0.4 or self.curGuidCfg.delayTime)
	local ffunc=CCCallFuncN:create(realShow)
	local fseq=CCSequence:createWithTwoActions(delay,ffunc)
	self.panel:runAction(fseq)
end

function otherGuideMgr:getSelectSpScale()
    if self.curStep and self.selectSp then
        if self.curGuidCfg and self.curGuidCfg.clickRect then
            local width=self.curGuidCfg.clickRect.size.width
            local height=self.curGuidCfg.clickRect.size.height
            if width<height then
                width=height
            end
            local spW=self.selectSp:getContentSize().width
            local scale=width/spW
            if scale>1.5 then
                scale=1.5
            end
            return scale
        end
    end
    return 1
end

function otherGuideMgr:showArrowSp()
	if self.curGuidCfg.arrowPos then
		if self.arrow==nil then --箭头
			self.arrow=CCSprite:createWithSpriteFrameName("guidArrow.png")
			self.arrow:setAnchorPoint(ccp(0.5,0.5))
			self.bgLayer:addChild(self.arrow,6)
		else
			self.arrow:setVisible(true)
		end
		self.arrow:setOpacity(0)
		self.arrow:setPosition(self.curGuidCfg.arrowPos)
		local aimPos
		if self.curGuidCfg.arrowDirect==1 then  --下
			aimPos=ccp(self.curGuidCfg.arrowPos.x,self.curGuidCfg.arrowPos.y-100/2)
			self.arrow:setRotation(0)
		elseif self.curGuidCfg.arrowDirect==2 then  --上
			aimPos=ccp(self.curGuidCfg.arrowPos.x,self.curGuidCfg.arrowPos.y+100/2)
			self.arrow:setRotation(180)
		elseif self.curGuidCfg.arrowDirect==3 then  --右上
			aimPos=ccp(self.curGuidCfg.arrowPos.x+80/2,self.curGuidCfg.arrowPos.y+80/2)
			self.arrow:setRotation(-135)
		elseif self.curGuidCfg.arrowDirect ==4 then
			aimPos=ccp(self.curGuidCfg.arrowPos.x - 50,self.curGuidCfg.arrowPos.y)
			self.arrow:setRotation(90)
		elseif self.curGuidCfg.arrowDirect == 5 then -- 水平（从左往右）
			aimPos = ccp(self.curGuidCfg.arrowPos.x + 50, self.curGuidCfg.arrowPos.y)
            self.arrow:setRotation(-90)
        elseif self.curGuidCfg.arrowDirect==6 then  --左上
        	aimPos=ccp(self.curGuidCfg.arrowPos.x-80/2,self.curGuidCfg.arrowPos.y+80/2)
            self.arrow:setRotation(135)
		end
		local function showArrowAction()
			self.arrow:stopAllActions()
			if aimPos then
				local mvTo=CCMoveTo:create(0.35,aimPos)
				local mvBack=CCMoveTo:create(0.35,self.curGuidCfg.arrowPos)
				local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
				self.arrow:runAction(CCRepeatForever:create(seq))
			end
		end
		local fadeIn=CCFadeIn:create(0.3)
		local ffunc=CCCallFuncN:create(showArrowAction)
		local fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
		self.arrow:runAction(fseq)
	end
end

function otherGuideMgr:showSelectSp(callBack)
    if self.bgLayer==nil then
        do return end
    end
    self:displayGuild()
    if self.selectSp==nil then
        local function clickAreaHandler()
        end
        self.selectSp=LuaCCSprite:createWithSpriteFrameName("guidExternal.png",clickAreaHandler)
        local scale=self:getSelectSpScale()
        self.selectSp:setScale(scale)
        self.selectSp:setAnchorPoint(ccp(0.5,0.5))
        local internalSp=CCSprite:createWithSpriteFrameName("guidInternal.png")
        internalSp:setPosition(getCenterPoint(self.selectSp))
        internalSp:setTag(1001)
        self.selectSp:addChild(internalSp)

        self.selectSp:setTouchPriority(-1)
        self.selectSp:setIsSallow(false)
        self.bgLayer:addChild(self.selectSp,4)
        self.selectSp:setVisible(false)

        local shadeLayer=CCClippingNode:create() --遮罩层
        shadeLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        shadeLayer:setAnchorPoint(ccp(0.5,0.5))
        shadeLayer:setInverted(true)
        shadeLayer:setPosition(G_VisibleSize.width/2,G_VisibleSize.height/2)
        shadeLayer:setVisible(false)

        local back=CCLayerColor:create(ccc4(0,0,0,125))
        back:setTag(1)
        shadeLayer:addChild(back)
        local circleSp=CCSprite:createWithSpriteFrameName("guidShade.png")
        circleSp:setScale(scale)
        shadeLayer:setStencil(circleSp)
        self.bgLayer:addChild(shadeLayer,3)

        local clipLayer=CCClippingNode:create() --裁切层
        clipLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        clipLayer:setAnchorPoint(ccp(0.5,0.5))
        clipLayer:setPosition(G_VisibleSize.width/2,G_VisibleSize.height/2)
        clipLayer:setVisible(false)

        local stencil=CCSprite:createWithSpriteFrameName("guidShade.png")
        stencil:setOpacity(0)
        stencil:setScale(scale)
        clipLayer:setStencil(stencil)

        local shadeSp=CCSprite:createWithSpriteFrameName("guidShade_big.png")
        shadeSp:setOpacity(125)
        shadeSp:setScale(scale)
        shadeSp:setPosition(getCenterPoint(clipLayer))
        clipLayer:addChild(shadeSp)

        self.bgLayer:addChild(clipLayer,2)

        self.shadeLayer=shadeLayer
        self.clipLayer=clipLayer
        self.circleSp=circleSp
        self.shadeSp=shadeSp
        self.stencil=stencil
    end     
    if self.selectSp~=nil then
        if self.curGuidCfg.clickRect~=nil then --添加点击区域图标
            self.selectSp:setVisible(true)
            if self.shadeLayer then
                self.shadeLayer:setVisible(true)
                local blackBg = tolua.cast(self.shadeLayer:getChildByTag(1),"CCLayerColor")
                if self.curGuidCfg.hideBlockBg and self.curGuidCfg.hideBlockBg == true then
                    blackBg:setOpacity(0)
                else
                    blackBg:setOpacity(125)
                end
            end
            if self.clipLayer then
                self.clipLayer:setVisible(true)
            end
            local sx=self.curGuidCfg.clickRect:getMinX()+self.curGuidCfg.clickRect.size.width/2
            local sy=self.curGuidCfg.clickRect:getMinY()+self.curGuidCfg.clickRect.size.height/2
            self.selectSp:setPosition(ccp(sx,sy))
            if self.circleSp and self.shadeSp and self.stencil then
                local x=self.selectSp:getPositionX()
                local y=self.selectSp:getPositionY()
                self.circleSp:setPosition(x,y)
                self.shadeSp:setPosition(x,y)
                self.stencil:setPosition(x,y)
                if self.curGuidCfg.hideBlockBg and self.curGuidCfg.hideBlockBg == true then
                    self.circleSp:setVisible(false)
                    self.shadeSp:setVisible(false)
                    self.stencil:setVisible(false)   
                end
            end
        else
            if self.shadeLayer then
                self.shadeLayer:setVisible(false)
            end
            if self.clipLayer then
                self.clipLayer:setVisible(false)
            end
            self.selectSp:setVisible(false)
        end
        local function playSelectEffect(target,angle,isScale)
            if target then
                local rotateAc=CCRotateBy:create(2,angle)
                if isScale and isScale==true then
                    local scale=self:getSelectSpScale()
                    local maxScale=1.3*scale
                    local scaleAc1=CCScaleTo:create(0.5,maxScale)
                    local scaleAc2=CCScaleTo:create(0.5,scale)
                    local scaleSeq=CCSequence:createWithTwoActions(scaleAc1,scaleAc2)
                    local effectArr=CCArray:create()
                    effectArr:addObject(rotateAc)
                    effectArr:addObject(scaleSeq)
                    local spawnAc=CCSpawn:create(effectArr)
                    target:runAction(CCRepeatForever:create(scaleSeq))
                    target:runAction(CCRepeatForever:create(rotateAc))
                else
                    target:runAction(CCRepeatForever:create(rotateAc))
                end
            end
        end

        local function realShowSelect()
            self.selectSp:setOpacity(255)
            local internalSp=tolua.cast(self.selectSp:getChildByTag(1001),"CCSprite")
            if internalSp then
                internalSp:setOpacity(255)
                playSelectEffect(internalSp,720)
            end
            playSelectEffect(self.selectSp,-360,true)
            if callBack then
                callBack()
            end
            self.showFlag=true
        end
  
        self:playCircleEffect(realShowSelect)
    end
end

function otherGuideMgr:playCircleEffect(callBack)
    local function realPlay(target,callBack)
       if target then
            target:stopAllActions()
            local scale=self:getSelectSpScale()
            local maxScale=1.1*scale
            local beginScale=10*scale
            target:setScale(beginScale)
            local arr=CCArray:create()
            local scaleAc=CCScaleTo:create(0.3,scale)
            arr:addObject(scaleAc)
            local function scaleHandler()
                local scaleAc1=CCScaleTo:create(0.3,maxScale)
                local scaleAc2=CCScaleTo:create(0.3,scale)
                local scaleSeq=CCSequence:createWithTwoActions(scaleAc1,scaleAc2)
                -- target:runAction(CCRepeatForever:create(scaleSeq))
                if callBack then
                    callBack()
                end
            end
            local func=CCCallFuncN:create(scaleHandler)
            arr:addObject(func)
            local scaleSeq=CCSequence:create(arr)
            target:runAction(scaleSeq)
       end
    end
    if self.circleSp then
        realPlay(self.circleSp,callBack)
    end
    if self.shadeSp then
        self.shadeSp:setVisible(true)
        realPlay(self.shadeSp)
    end
    if self.stencil then
        realPlay(self.stencil)
    end
end

--隐藏教学页面
function otherGuideMgr:hidingGuild()
    if self.selectSp~=nil then
        self.selectSp:setVisible(false)
    end
    if self.circleSp then
        self.circleSp:setVisible(false)
    end
    if self.shadeLayer~=nil then
        self.shadeLayer:setVisible(false)
    end
    if self.clipLayer~=nil then
        self.clipLayer:setVisible(false)
    end
    self.showFlag=false
end

function otherGuideMgr:displayGuild()
    local scale=self:getSelectSpScale()
    if self.selectSp~=nil then
        self.selectSp:setVisible(true)
        self.selectSp:stopAllActions()
        self.selectSp:setScale(scale)
        self.selectSp:setOpacity(0)
        local internalSp=tolua.cast(self.selectSp:getChildByTag(1001),"CCSprite")
        if internalSp then
            internalSp:stopAllActions()
            internalSp:setScale(1)
            internalSp:setOpacity(0)
        end
    end
    if self.circleSp then
        self.circleSp:setScale(scale)
        self.circleSp:stopAllActions()
        self.circleSp:setVisible(true)
    end
    if self.shadeSp then
        self.shadeSp:setVisible(true)
        self.shadeSp:setScale(scale)
        self.shadeSp:stopAllActions()
    end
    if self.shadeLayer~=nil then
        self.shadeLayer:setVisible(true)
    end
    if self.clipLayer~=nil then
        self.clipLayer:setVisible(true)
    end
    if self.stencil then
        self.stencil:setScale(scale)
        self.stencil:stopAllActions()
        self.stencil:setVisible(true)
    end
end


function otherGuideMgr:showDArrowSp()
    if self.dArrowSp then
        local  spcArr=CCArray:create()    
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
    end
end

function otherGuideMgr:toNextStep(nextId)
	if self.bgLayer~=nil then
		self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
	end
	local nextStep
	if nextId~=nil then
		nextStep=nextId
	elseif(self.curGuidCfg)then
		nextStep=self.curGuidCfg.toStepId
	end
	if(nextStep==nil or nextStep=="")then
		self:endNewGuid()
	else
		if nextStep == 45 then
            mainUI:changeToMyPort()
		end
		self:showGuide(nextStep)
	end
end

function otherGuideMgr:toNextAfterDone()
    if self.isGuiding==true then
        self:toNextStep()
        return true
    end
    return false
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
	self.selectSp=nil
	self.panel=nil
	self.arrow=nil
	self.guidLabel=nil
	self.closeBtn=nil
	self.headerSprie=nil
	self.gn=nil
	self.dArrowSp=nil

	self.curGuidCfg = nil
	self.circleSp = nil
	self.shadeLayer = nil
	self.clipLayer = nil
	self.showFlag = nil
	self.shadeSp = nil
	self.stencil = nil
end

function otherGuideMgr:clear()
	if(self.eventListener~=nil)then
		for k,v in pairs(otherGuideCfg) do
			if(v.event and v.event~="")then
				eventDispatcher:removeEventListener(v.event,self.eventListener)
			end
		end
	end
	self.hasInit=false
	self.curStep=1
	self.bgLayer=nil
	self.bgLayer1=nil
	self.panel=nil
	self.arrow=nil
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
