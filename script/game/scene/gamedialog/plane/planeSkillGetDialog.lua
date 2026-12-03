--抽军徽的面板
planeSkillGetDialog=commonDialog:new()

function planeSkillGetDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.numCfg = nil
	nc.freeFlag = nil--当前是否显示为免费，刷新时需要重置按钮文字
	nc.freeBtnItem = nil--刷新时需要重置按钮文字的按钮
	nc.freeBtnItemxitu = nil
	nc.freeIcon = nil
	nc.freeCost = nil

	nc.freeIconxitu = nil
	nc.freeCostxitu = nil

	nc.lastGetType = nil--上一次抽取的消费方式
	nc.lastGetIndex= nil--上一次抽取的index

	nc.addParticleTb=nil --添加的粒子
	nc.rewardLayer = nil --获取面板
	nc.getTimeTick = nil--给后端发送抽取请求的等待时间
	nc.costLbTb={}
	nc.showFlag=false
	nc.freeIconTb={}
	nc.freeBtnTb={}
	nc.freeTipSpTb={}
	nc.lotteryFlag=false
	nc.lotteryBgH = 400
	nc.showSqhxBuff=false
	return nc
end

function planeSkillGetDialog:initTableView()

	self.numCfg = planeVoApi:getSkillNumCfg()
	self:initBg()
	self:initDesc()
	self:initR5Get()
	self:initGemGet()
	local hd= LuaEventHandler:createHandler(function(...) do return end end)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,400),nil)

   	if otherGuideMgr.isGuiding and otherGuideMgr.curStep==34 then
	    otherGuideMgr:toNextStep()
    end
end

function planeSkillGetDialog:initDesc()
	local function showInfo()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		local tabStr={}
		if base.harmonyversion==1 then
	    	local rewardData = G_getShenHeAward("plane",true)
	    	rewardData = FormatItem(rewardData)
	    	rewardData = rewardData[1]
			local str1 = getlocal("sh_planeSkill_get_info_1",{rewardData.name})
			local str2 = getlocal("sh_planeSkill_get_info_2")
			local str3 = getlocal("sh_planeSkill_get_info_3")
			tabStr = {str1,str2,str3}
	    else
	        for i=1,3 do
				table.insert(tabStr,getlocal("planeSkill_get_info_"..i))
			end
	    end
		
		local titleStr=getlocal("activity_baseLeveling_ruleTitle")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
	end
	local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
	local infoBtn=CCMenu:createWithItem(infoItem)
	infoBtn:setPosition(G_VisibleSizeWidth-32,G_VisibleSizeHeight-120)
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	local rect=CCSizeMake(100,100)
    local addTouchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),showInfo)
    addTouchBg:setTouchPriority(-(self.layerNum-1)*20-4)
    addTouchBg:setContentSize(rect)
    addTouchBg:setOpacity(0)
    addTouchBg:setPosition(infoBtn:getPosition())
    self.bgLayer:addChild(addTouchBg)
	self.bgLayer:addChild(infoBtn)
end

function planeSkillGetDialog:initBg()

	self.panelLineBg:setVisible(false)

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local actionBg=CCSprite:create("public/plane/planeSkillLotteryBg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	actionBg:setAnchorPoint(ccp(0.5,1))
	local yScale = 1.17
	if G_isIphone5()==false and G_isIphoneX()==false then
		yScale = 0.9
	end
	actionBg:setScaleX(G_VisibleSizeWidth/actionBg:getContentSize().width)
	actionBg:setScaleY(yScale)
	actionBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-85)
	self.bgLayer:addChild(actionBg)
	self.actionBg=actionBg

	local bottomBg=LuaCCScale9Sprite:createWithSpriteFrameName("ui2022_bottomBg.png",CCRect(0,55,640,5),function()end)
	bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.lotteryBgH))
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,0))
	self.bgLayer:addChild(bottomBg,2)

    local ssx=G_VisibleSizeWidth-40
    local ssy=self.lotteryBgH+50
    G_addHistoryBtn(5,self.bgLayer,self.layerNum,ssx,ssy)
    G_addRateBtn(self.bgLayer,"plane",self.layerNum,G_VisibleSizeWidth-170,ssy,{btnScale=1})

	if base.harmonyversion==1 then
		local rewardData = G_getShenHeAward("plane",true)
    	rewardData = FormatItem(rewardData)
    	rewardData = rewardData[1]
		local shenHedescLb=GetTTFLabel(getlocal("sh_planeSkill_get_shenHeDesc",{rewardData.name}),22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0.5))
        if G_isIphone5()==false and G_isIphoneX()==false then
        	shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight/2-175))
        else
        	shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight/2-260))
        end
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb)
	end
end

--水晶消耗
function planeSkillGetDialog:initR5Get()
	local bgWidth=G_VisibleSizeWidth
	local function nilFunc()
	end
	local background=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),nilFunc)
	background:setContentSize(CCSizeMake(bgWidth/2,self.lotteryBgH))
	background:setAnchorPoint(ccp(0,0))
	background:setPosition(ccp(0,25))
	background:setOpacity(0)
	self.bgLayer:addChild(background,2)

	local bgSize=background:getContentSize()
	local costOne = planeVoApi:getSkillCost(2,1)-- 获取当前使用稀土抽取1次的消耗
	local function getOneByMoney()
	  	if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		self:btnClickToGet(2,1)	
	end
	local btnStr=getlocal("superEquip_getBtnLb",{self.numCfg[2][1]})
	if base.harmonyversion==1 then
		btnStr=getlocal("sh_planeSkill__getBtn",{self.numCfg[2][1]})
	end
	local freeBtnItemxitu=GetButtonItem6("newUI_btn7.png",getOneByMoney,costOne>0 and btnStr or getlocal("daily_lotto_tip_2"),G_t5,6)
	local oneBtn=CCMenu:createWithItem(freeBtnItemxitu)
	oneBtn:setPosition(ccp(bgSize.width/2,bgSize.height/2+45))
	oneBtn:setTouchPriority(-(self.layerNum-1)*20-6)
	background:addChild(oneBtn,2)

	local freexituTipSp=G_createTipSp(freeBtnItemxitu)
	if costOne==0 then
		freexituTipSp:setVisible(true)
	end

	local freeIconxitu=CCSprite:createWithSpriteFrameName("IconCrystal-.png")
	freeIconxitu:setAnchorPoint(ccp(0,0.5))
	freeBtnItemxitu:addChild(freeIconxitu,2)

	local freeCostxitu=GetTTFLabel(FormatNumber(costOne),G_t5)
	freeCostxitu:setAnchorPoint(ccp(0,0.5))
	if playerVoApi:getGold()<costOne then
		freeCostxitu:setColor(G_ColorRed)
	else
		freeCostxitu:setColor(G_ColorYellowPro)
	end
	freeBtnItemxitu:addChild(freeCostxitu,2)
	freeCostxitu:setTag(21)
	local width1=freeIconxitu:getContentSize().width+freeCostxitu:getContentSize().width
	freeIconxitu:setPosition(ccp(freeBtnItemxitu:getContentSize().width/2-width1/2,freeBtnItemxitu:getContentSize().height+freeIconxitu:getContentSize().height/2))
	freeCostxitu:setPosition(ccp(freeIconxitu:getPositionX() + freeIconxitu:getContentSize().width,freeIconxitu:getPositionY()))
	
	local function getManyByMoney()
	  	if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		self:btnClickToGet(2,2)
	end
	btnStr=getlocal("superEquip_getBtnLb",{self.numCfg[2][2]})
	if base.harmonyversion==1 then
		btnStr=getlocal("sh_planeSkill__getBtn",{self.numCfg[2][2]})
	end
	local manyItem=GetButtonItem6("newUI_btn7.png",getManyByMoney,btnStr,G_t5)
	local manyBtn=CCMenu:createWithItem(manyItem)
	manyBtn:setPosition(ccp(bgSize.width/2,bgSize.height/2-75))
	manyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
	background:addChild(manyBtn,2)
	
	local iconGold2=CCSprite:createWithSpriteFrameName("IconCrystal-.png")
	iconGold2:setAnchorPoint(ccp(0,0.5))
	manyItem:addChild(iconGold2,2)
	
	local costMany=planeVoApi:getSkillCost(2,2)-- 获取当前使用稀土抽取多次的消耗
	local costLbMany=GetTTFLabel(FormatNumber(costMany),G_t5)
	costLbMany:setAnchorPoint(ccp(0,0.5))
	if playerVoApi:getGold() < costMany then
		costLbMany:setColor(G_ColorRed)
	else
		costLbMany:setColor(G_ColorYellowPro)
	end
	manyItem:addChild(costLbMany,2)
	costLbMany:setTag(22)
	local width2=iconGold2:getContentSize().width+costLbMany:getContentSize().width
	iconGold2:setPosition(ccp(manyItem:getContentSize().width/2-width2/2,manyItem:getContentSize().height+iconGold2:getContentSize().height/2))
	costLbMany:setPosition(ccp(iconGold2:getPositionX() + iconGold2:getContentSize().width,iconGold2:getPositionY()))
	self.costLbTb[2]={freeCostxitu,costLbMany}
	self.freeIconTb[2]={freeIconxitu,iconGold2}
	self.freeBtnTb[2]={freeBtnItemxitu,manyItem}
	self.freeTipSpTb[2]=freexituTipSp

	self:checkBuff()
end

function planeSkillGetDialog:checkBuff()
	local buffData = G_findBuffData("b8")

	if self.addSp1 then
		self.addSp1:removeFromParentAndCleanup(true)
		self.addSp1=nil
	end
	if self.addLb1 then
		self.addLb1:removeFromParentAndCleanup(true)
		self.addLb1=nil
	end
	if self.addSp2 then
		self.addSp2:removeFromParentAndCleanup(true)
		self.addSp2=nil
	end
	if self.addLb2 then
		self.addLb2:removeFromParentAndCleanup(true)
		self.addLb2=nil
	end
	if buffData and self.costLbTb and self.costLbTb[1] and self.costLbTb[1][1] then
	    self.showSqhxBuff=true
		local oneLb=self.costLbTb[1][1]
		local tenLb=self.costLbTb[1][2]
		local oneCost = planeVoApi:getSkillCost(1,1)
		local tenCost = planeVoApi:getSkillCost(1,2)
		local oneParent=oneLb:getParent()
		local tenParent=tenLb:getParent()
		if oneCost>0 then
		    local oldX=oneLb:getPositionX()
		    local oldY=oneLb:getPositionY() 
		    local costNum=math.ceil(oneCost*(1-buffData.rate))
		    self.addSp1=G_addSp(oneParent, ccp(oldX, oldY), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=oneLb:getContentSize().width/4})
		    self.addLb1=G_addLb(oneParent, ccp(oldX+60, oldY), costNum, G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
		end

		local oldX=tenLb:getPositionX()
	    local oldY=tenLb:getPositionY() 
	    local costNum=math.ceil(tenCost*(1-buffData.rate))
	    self.addSp2=G_addSp(tenParent, ccp(oldX, oldY), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=tenLb:getContentSize().width/4})
	    self.addLb2=G_addLb(tenParent, ccp(oldX+60, oldY), costNum, G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
	end
end

--金币消耗
function planeSkillGetDialog:initGemGet()
	local bgWidth=G_VisibleSizeWidth
	local function nilFunc()
	end
	local background=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),nilFunc)
	background:setContentSize(CCSizeMake(bgWidth/2,self.lotteryBgH))
	background:setAnchorPoint(ccp(0,0))
	background:setPosition(ccp(bgWidth/2,25))
	background:setOpacity(0)
	self.bgLayer:addChild(background,2)

	local bgSize=background:getContentSize()

	local textSize=G_t5
	local costOne=planeVoApi:getSkillCost(1,1)---- 获取当前使用钻石抽取1次的消耗
	local function getOneByGem()
	  	if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		self:btnClickToGet(1,1)
		-- 引导下一步
	    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
	        if otherGuideMgr.curStep==62 then
	            otherGuideMgr:toNextStep(63)
	        end
	    end
	end
	
	local btnStr=getlocal("superEquip_getBtnLb",{self.numCfg[1][1]})
	if base.harmonyversion==1 then
		btnStr=getlocal("sh_planeSkill__getBtn",{self.numCfg[1][1]})
	end
	local freeBtnItem=GetButtonItem6("newUI_btn8.png",getOneByGem,costOne>0  and btnStr or getlocal("daily_lotto_tip_2"),textSize,6)
	local oneBtn=CCMenu:createWithItem(freeBtnItem)
	oneBtn:setPosition(ccp(bgSize.width/2,bgSize.height/2+45))
	oneBtn:setTouchPriority(-(self.layerNum-1)*20-6)
	background:addChild(oneBtn,2)

	local freegoldTipSp=G_createTipSp(freeBtnItem)
	if costOne==0 then
		freegoldTipSp:setVisible(true)
	end

	local freeIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
	freeIcon:setAnchorPoint(ccp(0,0.5))
	freeBtnItem:addChild(freeIcon,2)
	
	
	local freeCost=GetTTFLabel(tostring(costOne),textSize)
	freeCost:setAnchorPoint(ccp(0,0.5))
	if playerVoApi:getGems() < costOne then
		freeCost:setColor(G_ColorRed)
	else
		freeCost:setColor(G_ColorYellowPro)
	end
	freeBtnItem:addChild(freeCost,2)
	freeCost:setTag(11)
	local width1=freeIcon:getContentSize().width+freeCost:getContentSize().width
	freeIcon:setPosition(ccp(freeBtnItem:getContentSize().width/2-width1/2,freeBtnItem:getContentSize().height+freeIcon:getContentSize().height/2))
	freeCost:setPosition(ccp(freeIcon:getPositionX() + freeIcon:getContentSize().width,freeIcon:getPositionY()))

	local function getManyByGem()
	  	if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		self:btnClickToGet(1,2)
	end
	btnStr=getlocal("superEquip_getBtnLb",{self.numCfg[1][2]})
	if base.harmonyversion==1 then
		btnStr=getlocal("sh_planeSkill__getBtn",{self.numCfg[1][2]})
	end
	local manyItem=GetButtonItem6("newUI_btn8.png",getManyByGem,btnStr,textSize)
	local manyBtn=CCMenu:createWithItem(manyItem)
	manyBtn:setPosition(ccp(bgSize.width/2,bgSize.height/2-75))
	manyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
	background:addChild(manyBtn,2)
	if(costOne==0)then
		local btnLb=tolua.cast(freeBtnItem:getChildByTag(6),"CCLabelTTF")
		btnLb:setColor(G_ColorYellowPro)
		freeIcon:setVisible(false)
		freeCost:setVisible(false)

		manyItem:setEnabled(false)
	else
		manyItem:setEnabled(true)
	end

	local iconGold2=CCSprite:createWithSpriteFrameName("IconGold.png")
	iconGold2:setAnchorPoint(ccp(0,0.5))
	manyItem:addChild(iconGold2,2)
	
	local costMany = planeVoApi:getSkillCost(1,2)---- 获取当前使用钻石抽取多次的消耗
	local costLbMany=GetTTFLabel(tostring(costMany),textSize)
	costLbMany:setAnchorPoint(ccp(0,0.5))
	if playerVoApi:getGems() < costMany then
		costLbMany:setColor(G_ColorRed)
	else
		costLbMany:setColor(G_ColorYellowPro)
	end
	manyItem:addChild(costLbMany,2)
	costLbMany:setTag(12)
	local width2=iconGold2:getContentSize().width+costLbMany:getContentSize().width
	iconGold2:setPosition(ccp(manyItem:getContentSize().width/2-width2/2,manyItem:getContentSize().height+iconGold2:getContentSize().height/2))
	costLbMany:setPosition(ccp(iconGold2:getPositionX() + iconGold2:getContentSize().width,iconGold2:getPositionY()))
	self.costLbTb[1]={freeCost,costLbMany}
	self.freeIconTb[1]={freeIcon,iconGold2}
	self.freeBtnTb[1]={freeBtnItem,manyItem}
	self.freeTipSpTb[1]=freegoldTipSp
end

--玩家点击按钮后，往后台发送请求
function planeSkillGetDialog:btnClickToGet(costType,numIndex)
	self:disposeActionLayer()
	self:disposeRewardLayer()
	local cost =  planeVoApi:getSkillCost(costType,numIndex) -- 获取当前使用金币/水晶抽取1次/多次的消耗
	local buffData = G_findBuffData("b8")
	if buffData and costType==1 then
		cost=math.ceil(cost*(1-buffData.rate))
	end
	if cost > 0 then
		if costType == 1 and playerVoApi:getGems() < cost then
			local function onGotoRecharge()
				if(self.rewardLayer)then
					self:disposeRewardLayer()
				end
				self:close()
			end

			GemsNotEnoughDialog(nil,nil,cost - playerVoApi:getGems(),self.layerNum+2,cost,onGotoRecharge)
			do return end
		elseif costType == 2 and playerVoApi:getGold() < cost then
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage9101"),nil,self.layerNum+1) 
			do return end
		end
	end
	local num = planeVoApi:getSkillNumCfg()[costType][numIndex]
	self.lastGetType = costType
	self.lastGetIndex = numIndex

	
	local function callback(award)
		self.lotteryFlag=true
		self.getTimeTick = 1
		self:showGetReward(award, self.layerNum+1,numIndex,costType,cost)
		self:update()--刷新面板
	end
	planeVoApi:lotterySkill(costType,num,cost,callback)
end

function planeSkillGetDialog:showGetReward(item,layerNum,numIndex,costType,cost)
	self:showActionLayer(item,layerNum,numIndex,costType,cost)
end

function planeSkillGetDialog:showActionLayer(item,layerNum,numIndex,costType,cost)
	if self.actionLayer then
		do return end
	end
	local function touchHandler()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		if self.shadeLayer==nil or self.showFlag==false then
			self:disposeActionLayer()
			self:showRewardLayer(item,layerNum,numIndex,costType,cost)
		end
	end
	local actionLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(3,3,4,4),touchHandler)
	actionLayer:setAnchorPoint(ccp(0.5,0))
	actionLayer:setOpacity(0)
	actionLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	-- actionLayer:setNoSallowArea(CCRect(G_VisibleSizeWidth-120,G_VisibleSizeHeight-70,120,70))
	actionLayer:setPosition(G_VisibleSizeWidth/2,0)
	actionLayer:setTouchPriority(-(self.layerNum-1)*20-8)
	self.bgLayer:addChild(actionLayer,5)
	self.actionLayer=actionLayer

	local clipperW=self.actionBg:getContentSize().width*self.actionBg:getScaleX()
	local clipperH=self.actionBg:getContentSize().height*self.actionBg:getScaleY()
	local clipperSize=CCSizeMake(clipperW,clipperH)
    local clipper=CCClippingNode:create()
    clipper:setAnchorPoint(ccp(0.5,1))
    clipper:setContentSize(clipperSize)
    clipper:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80)
    local stencil=CCDrawNode:getAPolygon(clipperSize,1,1)
    clipper:setStencil(stencil)
    self.actionLayer:addChild(clipper)

	local planeSp=CCSprite:createWithSpriteFrameName("lotteryPlane.png")
	-- planeSp:setPosition(clipperSize.width/2,clipperSize.height/2)
	planeSp:setPosition(-planeSp:getContentSize().width/2-20,clipperSize.height/2-230)
	clipper:addChild(planeSp)

	local planeSmokeSp1 = CCSprite:createWithSpriteFrameName("lotteryPlane_smoke.png")
	planeSmokeSp1:setAnchorPoint(ccp(1,0.5))
	planeSmokeSp1:setPosition(21,88)
	planeSmokeSp1:setScaleX(1.3)
	planeSmokeSp1:setRotation(-24)
	planeSp:addChild(planeSmokeSp1)

	local planeSmokeSp2 = CCSprite:createWithSpriteFrameName("lotteryPlane_smoke.png")
	planeSmokeSp2:setAnchorPoint(ccp(1,0.5))
	planeSmokeSp2:setPosition(244,54)
	planeSmokeSp2:setScaleX(1.3)
	planeSmokeSp2:setRotation(-33)
	planeSp:addChild(planeSmokeSp2)

	local moveTo=CCMoveTo:create(0.9,ccp(clipperSize.width+planeSp:getContentSize().width/2+150,clipperSize.height+50))
	local scaleTo = CCScaleTo:create(0.9,0.25)
	local planeSpawn = CCSpawn:createWithTwoActions(moveTo,scaleTo)
	planeSp:runAction(planeSpawn)

	self.addParticleTb={}
	local function callback1()
		local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGetBg.plist")
		particleS:setPositionType(kCCPositionTypeFree)
		particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 200))
		particleS:setAutoRemoveOnFinish(true) -- 自动移除
		self.actionLayer:addChild(particleS)
		table.insert(self.addParticleTb,particleS)
	end

	local function callback2()
		local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
		particleS:setPositionType(kCCPositionTypeFree)
		particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+160))
		particleS:setAutoRemoveOnFinish(true) -- 自动移除
		self.actionLayer:addChild(particleS,10)
		table.insert(self.addParticleTb,particleS)
		local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
		particleS2:setPositionType(kCCPositionTypeFree)
		particleS2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+160))
		particleS2:setAutoRemoveOnFinish(true) -- 自动移除
		self.actionLayer:addChild(particleS2,11)
		table.insert(self.addParticleTb,particleS2)
	end

	local function callback3()
		local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
		particleS:setPositionType(kCCPositionTypeFree)
		particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+160))
		particleS:setAutoRemoveOnFinish(true) -- 自动移除
		self.actionLayer:addChild(particleS,12)
		table.insert(self.addParticleTb,particleS)
	end
	local function showReward()
		self:showRewardLayer(item,layerNum,numIndex,costType,cost)
	end
	local acArr=CCArray:create()
	local delay=CCDelayTime:create(0.7)
	local time=0.5
	local delay1=CCDelayTime:create(time)
	local callFunc1=CCCallFunc:create(callback1)
	local callFunc2=CCCallFunc:create(callback2)
	local callFunc3=CCCallFunc:create(callback3)
	local callFunc4=CCCallFunc:create(showReward)
	acArr:addObject(delay)
	acArr:addObject(delay1)
	acArr:addObject(callFunc1)
	acArr:addObject(callFunc2)
	local delay2=CCDelayTime:create(0.5)
	acArr:addObject(delay2)
	acArr:addObject(callFunc3)
	acArr:addObject(callFunc4)
	local seq=CCSequence:create(acArr)
	self.actionLayer:runAction(seq)
end

function planeSkillGetDialog:showRewardLayer(item,layerNum,numIndex,costType,cost)
    if self.rewardLayer then
    	do return end
    end
	local strSize2=22
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage()=="ja" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" then
        strSize2=28
    end
	local function touchHandler()
		if self.shadeLayer and self.showFlag==true then
			self:disposeActionLayer()
			self:disposeRewardLayer()
		end
	end
	local rewardLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(3,3,2,2),touchHandler)
	rewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	rewardLayer:setAnchorPoint(ccp(0.5,0))
	rewardLayer:setOpacity(0)
	rewardLayer:setPosition(G_VisibleSizeWidth/2,0)
	rewardLayer:setTouchPriority(-(self.layerNum-1)*20-7)
	self.bgLayer:addChild(rewardLayer,5)
	self.rewardLayer=rewardLayer
	self.rewardParticleTb={}

	if otherGuideMgr.isGuiding==true then
		local function confirmFunc()
			self:disposeActionLayer()
			self:disposeRewardLayer()
			-- 引导下一步
		    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
		        if otherGuideMgr.curStep==63 then
		            otherGuideMgr:toNextStep(64)
		        end
		    end
		end
		local confirmItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",confirmFunc,nil,getlocal("confirm"),23)
		local confirmBtn=CCMenu:createWithItem(confirmItem)
		confirmBtn:setPosition(ccp(G_VisibleSizeWidth/2,150))
		confirmBtn:setTouchPriority(-(self.layerNum-1)*20-8)
		rewardLayer:addChild(confirmBtn,2)
	end

	-- 抽奖的亮晶晶特效
	local function showBgParticle(parent,pos,sid,order)
		if parent then
			local scfg,gcfg=planeVoApi:getSkillCfgById(sid)
			local color=gcfg.color or 1
			local colorMap = {"white","green","blue","purple","yellow"}
			local particleName="public/superEquip/superEquipGet"..colorMap[color]..".plist"
			local starParticleS=CCParticleSystemQuad:create(particleName)
			starParticleS:setPosition(pos)
			parent:addChild(starParticleS,order)
			table.insert(self.rewardParticleTb,starParticleS)
		end
	end

	local function showReward()
		if self.shadeLayer then
			do return end
		end
		local function touchHandler()
		end
		local clipperW=self.actionBg:getContentSize().width*self.actionBg:getScaleX()
		local clipperH=G_VisibleSizeHeight --self.actionBg:getContentSize().height*self.actionBg:getScaleY()
		local shadeLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(3,3,4,4),touchHandler)
		shadeLayer:setOpacity(150)
		shadeLayer:setAnchorPoint(ccp(0.5,1))
		shadeLayer:setTouchPriority(-(self.layerNum-1)*20-3)
		shadeLayer:setContentSize(CCSizeMake(clipperW,clipperH))
		shadeLayer:setPosition(self.actionBg:getPosition())
		self.shadeLayer=shadeLayer
		self.rewardLayer:addChild(shadeLayer,1)

		if base.harmonyversion==1 then
			local rewardData = G_getShenHeAward("plane",true)
	    	rewardData = FormatItem(rewardData)
	    	rewardData = rewardData[1]
			local shenHedescLb=GetTTFLabel(getlocal("sh_planeSkill_get_tips",{numIndex,rewardData.name}),22)
	        shenHedescLb:setAnchorPoint(ccp(0.5,0.5))
	        shenHedescLb:setPosition(ccp(clipperW*0.5,clipperH-125))
	        shenHedescLb:setColor(G_ColorYellowPro)
	        shadeLayer:addChild(shenHedescLb)
		end

		local function showEnd()
			if otherGuideMgr.isGuiding==true then
				do return end
			end
		    self:disposeActionLayer()
			self.showFlag=true
		end
		local posCfg,iconSc
		if SizeOfTable(item)==1 and item[1].num==1 then
			posCfg = {{G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+160}}
			iconSc= 1.2
		else
			posCfg = {
			{G_VisibleSizeWidth/2 - 200,G_VisibleSizeHeight/2},
			{G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+150},
			{G_VisibleSizeWidth/2 + 200,G_VisibleSizeHeight/2},
			{G_VisibleSizeWidth/2-130,G_VisibleSizeHeight/2-220},
			{G_VisibleSizeWidth/2+130,G_VisibleSizeHeight/2-220}
			}
			iconSc= 1.2
		end

		local index = 1
		local skillIdTb = {}

		-- local function showItemInfo(tag)
		-- 	if G_checkClickEnable()==false then
		-- 		do return end
		-- 	else
		-- 		base.setWaitTime=G_getCurDeviceMillTime()
		-- 	end
		-- 	local eVo=planeVoApi:getEquipVoByID(skillIdTb[tag])
		-- 	if(eVo)then
		-- 		planeVoApi:showInfoDialog(eVo,layerNum + 1)
		-- 	end
		-- end
		for k,v in pairs(item) do
			for i=1,v.num do
				local mIcon
				if v.type == "pl" then
					-- mIcon=planeVoApi:getSkillIcon(v.key,nil,showItemInfo,v.num,2)
					mIcon=planeVoApi:getSkillIcon(v.key,100,function()end,v.num)
					mIcon:setTouchPriority(-(layerNum-1)*20-5)
					-- 装备名称
					local nameStr,descStr,typeStr,privilegeStr,colorStr=planeVoApi:getSkillInfoById(v.key,true)
					local skillNameLb=GetTTFLabelWrap(nameStr,25,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
					skillNameLb:setAnchorPoint(ccp(0.5,1))
					skillNameLb:setPosition(ccp(mIcon:getContentSize().width/2,-5))
					mIcon:addChild(skillNameLb,2)
					local scfg,gcfg=planeVoApi:getSkillCfgById(v.key)
					local color=planeVoApi:getColorByQuality(gcfg.color)
					skillNameLb:setColor(color)

					table.insert(skillIdTb,v.key)
				end
				mIcon:setTag(index)
				if mIcon then
					mIcon:setScale(0)
					mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
					self.rewardLayer:addChild(mIcon,20+index)
					local ccMoveTo = CCMoveTo:create(0.2,CCPointMake(posCfg[index][1],posCfg[index][2]))
					local ccScaleTo = CCScaleTo:create(0.2,iconSc)
					local callFunc3=CCCallFuncN:create(showEnd)
					local moveAndScaleArr=CCArray:create()
					moveAndScaleArr:addObject(ccMoveTo)
					moveAndScaleArr:addObject(ccScaleTo)
					local moveAndScaleSpawn=CCSpawn:create(moveAndScaleArr)
					local function addParticle(icon)
						local tag = icon:getTag()
						showBgParticle(self.rewardLayer,ccp(icon:getPosition()),skillIdTb[tag],10+tag)
					end
					local callFunParticle = CCCallFuncN:create(addParticle)
					local iconAcArr=CCArray:create()
					iconAcArr:addObject(moveAndScaleSpawn)
					iconAcArr:addObject(callFunParticle)
					index = index + 1
					if index > SizeOfTable(posCfg) then
						index = 1
						iconAcArr:addObject(callFunc3)
					end  
					local seq=CCSequence:create(iconAcArr)
					mIcon:runAction(seq)
				end
			end
		end
	end
	local acArr=CCArray:create()
	local callFunc=CCCallFunc:create(showReward)
	acArr:addObject(callFunc)
	local seq=CCSequence:create(acArr)
	self.rewardLayer:runAction(seq)
end
function planeSkillGetDialog:tick()
	local buffData = G_findBuffData("b8")
    if (buffData==nil and self.showSqhxBuff==true) or (buffData and self.showSqhxBuff==false) then
      	self:checkBuff()
    end
	if(base.serverTime==G_getWeeTs(base.serverTime))then
		if(self.getTimeTick)then
			self:disposeActionLayer()
			self:disposeRewardLayer()
		end
		self:update()
	end
	if otherGuideMgr.isGuiding~=true then
		if self.getTimeTick then
			self.getTimeTick = self.getTimeTick + 1
			if self.getTimeTick > 7 then
				self:disposeActionLayer()
				self:disposeRewardLayer()
			end
		end
	end
end

--抽取一次后刷新显示
function planeSkillGetDialog:update()
	self:checkBuff()
    for index=1,2 do
    	local freeIcon=self.freeIconTb[index][1]
    	local oneBtn=self.freeBtnTb[index][1]
    	local manyBtn=self.freeBtnTb[index][2]
    	local lbTb=self.costLbTb[index]
    	local freeTipSp=tolua.cast(self.freeTipSpTb[index],"CCSprite")
    	local own=0
    	if index==1 then
    		own=playerVoApi:getGems()
    	else
    		own=playerVoApi:getGold()
    	end
	    for i=1,2 do
	    	local lotteryBtn=self.freeBtnTb[index][i]
	    	local costIcon=self.freeIconTb[index][i]
	    	local lb=lbTb[i]
     		lb=tolua.cast(lb,"CCLabelTTF")
			if(lb)then
				local cost=planeVoApi:getSkillCost(index,i)-- 获取当前使用稀土/钻石第i次抽取的消耗
				if index==2 then
					lb:setString(tostring(FormatNumber(cost)))
				else
					lb:setString(tostring(cost))
				end
	          	if own<cost then
					lb:setColor(G_ColorRed)
				else
					lb:setColor(G_ColorYellowPro)
				end
				if index==1 and i==1 then
					local btnLb=tolua.cast(oneBtn:getChildByTag(6),"CCLabelTTF")	
					if cost==0 then
						if btnLb then
							btnLb:setString(getlocal("daily_lotto_tip_2"))
							btnLb:setColor(G_ColorYellowPro)
						end
						freeIcon:setVisible(false)
						lb:setVisible(false)
						manyBtn:setEnabled(false)
						if freeTipSp then
							freeTipSp:setVisible(true)
						end
					else
						if btnLb then
							local btnStr=getlocal("superEquip_getBtnLb",{self.numCfg[index][i]})
							if base.harmonyversion==1 then
								btnStr=getlocal("sh_planeSkill__getBtn",{self.numCfg[index][i]})
							end
							btnLb:setString(btnStr)
			            	btnLb:setColor(G_ColorWhite)
						end
						lb:setString(tostring(cost))
					    freeIcon:setVisible(true)
				    	lb:setVisible(true)
			    		manyBtn:setEnabled(true)
						if freeTipSp then
							freeTipSp:setVisible(false)
						end
					end
				else
					local btnLb=tolua.cast(lotteryBtn:getChildByTag(6),"CCLabelTTF")
					if btnLb then
						local btnStr=getlocal("superEquip_getBtnLb",{self.numCfg[index][i]})
						if base.harmonyversion==1 then
							btnStr=getlocal("sh_planeSkill__getBtn",{self.numCfg[index][i]})
						end
						btnLb:setString(btnStr)
		            	btnLb:setColor(G_ColorWhite)
					end
					local width=costIcon:getContentSize().width+lb:getContentSize().width
					costIcon:setPositionX(lotteryBtn:getContentSize().width/2-width/2)
					lb:setPositionX(costIcon:getPositionX()+costIcon:getContentSize().width)
				end		
			end
     	end
    end
end

function planeSkillGetDialog:disposeRewardLayer()
	if self.rewardParticleTb then
		for k,v in pairs(self.rewardParticleTb) do
			if v and v.parent then
				v:removeFromParentAndCleanup(true)
				v = nil
			end	
		end
		self.rewardParticleTb=nil
	end
	if self.rewardLayer then
		self.rewardLayer:stopAllActions()
		self.rewardLayer:removeFromParentAndCleanup(true)
		self.rewardLayer=nil
		self.shadeLayer=nil
	end
	self.getTimeTick=nil
	self.showFlag=false
end

function planeSkillGetDialog:disposeActionLayer()
	if self.addParticleTb then
		for k,v in pairs(self.addParticleTb) do
			if v and v.parent then
				v:removeFromParentAndCleanup(true)
				v=nil
			end	
		end
		self.addParticleTb=nil
	end
	if self.actionLayer then
		self.actionLayer:stopAllActions()
		self.actionLayer:removeFromParentAndCleanup(true)
		self.actionLayer=nil
	end
end

function planeSkillGetDialog:dispose()
	if self.lotteryFlag==true then
		eventDispatcher:dispatchEvent("plane.skillbag.refresh")
		self.lotteryFlag=false
	end
	self:disposeActionLayer()
	self:disposeRewardLayer()
	self.numCfg = nil
	self.freeFlag = nil
	self.freeBtnItem = nil
	self.freeBtnItemxitu = nil
	self.lastGetType = nil--上一次抽取的消费方式
	self.lastGetIndex= nil--上一次抽取的index
    self.costLbTb={}
	self.showFlag=false
	self.freeIconTb={}
	self.freeBtnTb={}
	self.freeTipSpTb={}
	self.rewardParticleTb=nil
	self.showSqhxBuff=false

    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
        if otherGuideMgr.curStep==64 then
            otherGuideMgr:toNextStep(65)
        end
    end
end