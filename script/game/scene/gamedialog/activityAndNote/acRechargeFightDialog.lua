acRechargeFightDialog=commonDialog:new()

function acRechargeFightDialog:new(parent,layerNum)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.parent=parent
	self.layerNum=layerNum
	self.drawBtn = nil
	return nc
end

function acRechargeFightDialog:doUserHandler()
    self:resetPanelLineBgForActivity(2,G_VisibleSizeHeight-80)
end

function acRechargeFightDialog:initTableView()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/iconGoldImage.plist")
	self:initBackground()
end

function acRechargeFightDialog:initBackground()
	local vo = acRechargeFightVoApi.getAcVo();
	local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),20)
	timeTime:setAnchorPoint(ccp(0.5,1))
	timeTime:setColor(G_ColorYellowPro)
	timeTime:setPosition(ccp(100,G_VisibleSizeHeight-125))
	self.bgLayer:addChild(timeTime)

	local timeLb=GetTTFLabel(acRechargeFightVoApi:getTimeStr(),25)
	timeLb:setAnchorPoint(ccp(0.5,1))
	timeLb:setPosition(ccp(350,G_VisibleSizeHeight-125))
	self.bgLayer:addChild(timeLb)
	
	local girlDescBg=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),function () do return end end)
	girlDescBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,150))
	girlDescBg:setAnchorPoint(ccp(0,0))
	girlDescBg:setPosition(30,G_VisibleSizeHeight-320)
	self.bgLayer:addChild(girlDescBg,1)
	--local girlDesc=GetTTFLabelWrap(getlocal("rechargeFight_desc"),25,CCSizeMake(girlDescBg:getContentSize().width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)

    local girlDesc, desLabel = G_LabelTableView(CCSizeMake(girlDescBg:getContentSize().width-60, girlDescBg:getContentSize().height -10),getlocal("rechargeFight_desc"),25,kCCTextAlignmentLeft)
    girlDesc:setAnchorPoint(ccp(0,0))
    girlDesc:setPosition(ccp(30, 5))
    girlDesc:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    girlDesc:setMaxDisToBottomOrTop(50)
	girlDescBg:addChild(girlDesc)

	local function showInfo()
		local tabStr={"\n",getlocal("rechargeFight_info"),"\n",getlocal("activityDescription"),"\n"}
		local tabColor={nil,G_ColorWhite,nil,G_ColorGreen,nil}
		PlayEffect(audioCfg.mouseClick)
		local td=smallDialog:new()
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
		sceneGame:addChild(dialog,self.layerNum+1)
	end

	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
	local infoBtn = CCMenu:createWithItem(infoItem)
	infoBtn:setAnchorPoint(ccp(0.5,1))
	infoBtn:setPosition(ccp(G_VisibleSizeWidth-100,G_VisibleSizeHeight-135))
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(infoBtn)

	local startY = G_VisibleSizeHeight-380
	AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth*0.5, startY),24,25,"","rechargeFight_proBkg.png","rechargeFight_pro.png",26,1,1)

	local function onGotoRecharge()
		self:close()
		local function onShowAccessory()
            vipVoApi:showRechargeDialog(self.layerNum+1)
		end
		local callFunc=CCCallFunc:create(onShowAccessory)
		local delay=CCDelayTime:create(0.4)
		local acArr=CCArray:create()
		acArr:addObject(delay)
		acArr:addObject(callFunc)
		local seq=CCSequence:create(acArr)
		sceneGame:runAction(seq)
	end
	local rechargeItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onGotoRecharge,2,getlocal("recharge"),25)
	local rechargeBtn=CCMenu:createWithItem(rechargeItem)
	rechargeBtn:setAnchorPoint(ccp(0.5,0.5))
	rechargeBtn:setPosition(ccp(G_VisibleSizeWidth*0.75,startY-500))
	rechargeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(rechargeBtn)

	self.harvestLab = GetTTFLabel(getlocal("rechargeFight_harvest")..vo.curNum.."/"..vo.maxNum,25)
	self.harvestLab :setAnchorPoint(ccp(0.5,1))
	self.harvestLab :setColor(G_ColorYellowPro)
	self.harvestLab :setPosition(ccp(G_VisibleSizeWidth/2,startY-20))
	self.bgLayer:addChild(self.harvestLab )

	local goldIcon=CCSprite:createWithSpriteFrameName("rechargeFight_gem.png")
	goldIcon:setAnchorPoint(ccp(0.5,0.5))
	goldIcon:setPosition(ccp(G_VisibleSizeWidth*0.5,startY-250))
	self.bgLayer:addChild(goldIcon)

	self.canDrawLab = GetTTFLabel(getlocal("rechargeFight_canDraw")..vo.canDrawNum,25)
	self.canDrawLab:setAnchorPoint(ccp(0.5,1))
	self.canDrawLab:setColor(G_ColorGreenNew)
	self.canDrawLab:setPosition(ccp(G_VisibleSizeWidth/2,startY-400))
	self.bgLayer:addChild(self.canDrawLab)

	local function onGetReward(tag,object)
		self:getReward()
	end
	self.drawBtnItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onGetReward,2,getlocal("daily_scene_get"),25)
	self.drawBtn=CCMenu:createWithItem(self.drawBtnItem)
	self.drawBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.drawBtn:setAnchorPoint(ccp(0.5, 0.5))
	self.drawBtn:setPosition(ccp(G_VisibleSizeWidth*0.25,startY-500))
	self.bgLayer:addChild(self.drawBtn)

	self.tenParticle1 = CCParticleSystemQuad:create("public/acRechargeFight/starglow2.plist")
    self.tenParticle1:setPositionType(kCCPositionTypeGrouped)
    self.tenParticle1:setPosition(ccp(G_VisibleSizeWidth*0.5,startY-250))
    self.bgLayer:addChild(self.tenParticle1,11)

	self:update();
end

function acRechargeFightDialog:update()
	local vo = acRechargeFightVoApi.getAcVo();
	local curNum = math.min(vo.curNum, vo.maxNum)

	local resourcesSprite = self.bgLayer:getChildByTag(24)
	resourcesSprite=tolua.cast(resourcesSprite,"CCProgressTimer")
	resourcesSprite:setPercentage(curNum/vo.maxNum*100)

	self.harvestLab:setString(getlocal("rechargeFight_harvest")..vo.curNum.."/"..vo.maxNum)
	self.canDrawLab:setString(getlocal("rechargeFight_canDraw")..vo.canDrawNum)
	if(vo.canDrawNum > 0) then
		self.drawBtnItem:setEnabled(true)
	else
		self.drawBtnItem:setEnabled(false)
	end
end

function acRechargeFightDialog:getReward()
	local function callback(gem)
		local tenParticle = CCParticleSystemQuad:create("public/acRechargeFight/dimondjump.plist")
	    tenParticle:setPositionType(kCCPositionTypeGrouped)
	    tenParticle:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-560))
	    self.bgLayer:addChild(tenParticle,12)

	    local function onShowAccessory()
	    	local rewardTb = {{pic="resourse_normal_gem.png",name=getlocal("gem"),num=gem}}
	    	G_showRewardTip(rewardTb)
		end

	    local callFunc=CCCallFunc:create(onShowAccessory)
		local delay=CCDelayTime:create(1.2)
		local acArr=CCArray:create()
		acArr:addObject(delay)
		acArr:addObject(callFunc)
		local seq=CCSequence:create(acArr)
		self.bgLayer:runAction(seq)

	    local vo = acRechargeFightVoApi.getAcVo();
	    vo.canDrawNum = vo.canDrawNum - gem;
	    vo.drawedNum = vo.drawedNum + gem;
		
	    self:update();
	end
	acRechargeFightVoApi:getReward(callback)
end

function acRechargeFightDialog:dispose()
	if self.tenParticle1 then
		self.tenParticle1:removeFromParentAndCleanup(true)
		self.tenParticle1 = nil
	end
end