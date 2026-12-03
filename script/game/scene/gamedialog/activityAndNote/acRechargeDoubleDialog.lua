acRechargeDoubleDialog=commonDialog:new()

function acRechargeDoubleDialog:new(parent,layerNum)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.parent=parent
	self.layerNum=layerNum
	return nc
end

function acRechargeDoubleDialog:initTableView()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/iconGoldImage.plist")
	self:initBackground()

	self.storeCfg=G_getPayCfg("platCfgStoreCfg")
	if self.storeCfg==nil then
		self.storeCfg=localCfg
	end
	local hd= LuaEventHandler:createHandler(function ()end)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-60,G_VisibleSizeHeight/2+60-110),nil)
	local function callback()
		self:realInitTableView()
	end
	acRechargeDoubleVoApi:init(callback)
end

function acRechargeDoubleDialog:realInitTableView()
	local function callback(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callback)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-60,G_VisibleSizeHeight/2+60-110),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(30,110))
	self.tv:setMaxDisToBottomOrTop(110)
	self.bgLayer:addChild(self.tv)
end

function acRechargeDoubleDialog:initBackground()
	local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),28)
	timeTime:setAnchorPoint(ccp(0.5,1))
	timeTime:setColor(G_ColorYellowPro)
	timeTime:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95))
	self.bgLayer:addChild(timeTime)

	local timeLb=GetTTFLabel(acRechargeDoubleVoApi:getTimeStr(),25)
	timeLb:setAnchorPoint(ccp(0.5,1))
	timeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-128))
	self.bgLayer:addChild(timeLb)
	
	local girlImg=CCSprite:createWithSpriteFrameName("GuideCharacter.png")
	girlImg:setScale((G_VisibleSizeHeight/2-85)/girlImg:getContentSize().height*0.6)
	girlImg:setAnchorPoint(ccp(0,0))
	girlImg:setPosition(ccp(20,G_VisibleSizeHeight/2+60))
	self.bgLayer:addChild(girlImg,2)
	local girlDescBg=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),function () do return end end)
	girlDescBg:setContentSize(CCSizeMake(410,(G_VisibleSizeHeight/2-85)*0.6-60))
	girlDescBg:setAnchorPoint(ccp(0,0))
	girlDescBg:setPosition(200,G_VisibleSizeHeight/2+90)
	self.bgLayer:addChild(girlDescBg,1)
	local girlDesc=GetTTFLabelWrap(getlocal("activity_rechargeDouble_desc"),25,CCSizeMake(girlDescBg:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	girlDesc:setPosition(girlDescBg:getContentSize().width/2+50,girlDescBg:getContentSize().height/2)
	girlDescBg:addChild(girlDesc)

	local function showInfo()
		local tabStr={"\n",getlocal("activity_rechargeDouble_info"),"\n",getlocal("activityDescription"),"\n"}
		local tabColor={nil,G_ColorWhite,nil,G_ColorGreen,nil}
		PlayEffect(audioCfg.mouseClick)
		local td=smallDialog:new()
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
		sceneGame:addChild(dialog,self.layerNum+1)
	end
	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
	local infoBtn = CCMenu:createWithItem(infoItem)
	infoBtn:setAnchorPoint(ccp(0.5,1))
	infoBtn:setPosition(ccp(G_VisibleSizeWidth-80,G_VisibleSizeHeight-120))
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(infoBtn)

	local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20,20,10,10),function ( ... )	end)
	tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,G_VisibleSizeHeight/2+60-110))
	tvBg:setAnchorPoint(ccp(0.5,0))
	tvBg:setPosition(ccp(G_VisibleSizeWidth/2,110))
	self.bgLayer:addChild(tvBg)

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
	rechargeItem:setAnchorPoint(ccp(0.5,0))
	local rechargeBtn=CCMenu:createWithItem(rechargeItem)
	rechargeBtn:setAnchorPoint(ccp(0.5,0))
	rechargeBtn:setPosition(ccp(G_VisibleSizeWidth/2,30))
	rechargeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.panelLineBg:setVisible(false)
	self.bgLayer:addChild(rechargeBtn)
end

function acRechargeDoubleDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return SizeOfTable(self.storeCfg["gold"])
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(G_VisibleSizeWidth-60,130)
		return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local mType=self.storeCfg["moneyType"][GetMoneyName()]
		local mPrice=self.storeCfg["money"][GetMoneyName()][idx+1]
        local moneyStr=getlocal("activity_rechargeDouble_recharge",{mType..mPrice})
        if G_isKakao()==true then
            moneyStr =getlocal("activity_rechargeDouble_recharge",{mPrice..mType})
        end
		local priceLb=GetTTFLabel(moneyStr,25)
		priceLb:setAnchorPoint(ccp(0,0))
		priceLb:setPosition(ccp(10,90))
		priceLb:setColor(G_ColorGreen)
		cell:addChild(priceLb)
		local getLb=GetTTFLabel(getlocal("activity_rechargeDouble_get"),25)
		getLb:setAnchorPoint(ccp(0,0))
		getLb:setPosition(ccp(10,50))
		cell:addChild(getLb)
		local rewardLb=GetTTFLabel(getlocal("activity_rechargeDouble_reward"),25)
		rewardLb:setAnchorPoint(ccp(0,0))
		rewardLb:setPosition(ccp(10,10))
		cell:addChild(rewardLb)
		local lbWidth1=getLb:getContentSize().width
		local lbWidth2=rewardLb:getContentSize().width
		local maxWidth
		if(lbWidth2>lbWidth1)then
			maxWidth=lbWidth2
		else
			maxWidth=lbWidth1
		end
		local moneyLb=GetTTFLabel(self.storeCfg["gold"][idx+1],25)
		moneyLb:setAnchorPoint(ccp(0,0))
		moneyLb:setPosition(ccp(15+maxWidth,50))
		moneyLb:setColor(G_ColorYellowPro)
		cell:addChild(moneyLb)
		local rewardMoneyLb=GetTTFLabel(self.storeCfg["gold"][idx+1],25)
		rewardMoneyLb:setAnchorPoint(ccp(0,0))
		rewardMoneyLb:setPosition(ccp(15+maxWidth,10))
		rewardMoneyLb:setColor(G_ColorYellowPro)
		cell:addChild(rewardMoneyLb)

        local goldIconPosWidth=(G_VisibleSizeWidth-60)/2
        if G_getCurChoseLanguage() == "ru" or G_getCurChoseLanguage() == "fr" or G_getCurChoseLanguage() == "de" or G_getCurChoseLanguage() == "en" then
            goldIconPosWidth=goldIconPosWidth+20
        end
		local goldIcon=CCSprite:createWithSpriteFrameName("iconGold"..tostring(6-idx)..".png")
		if(goldIcon==nil)then
			goldIcon=CCSprite:createWithSpriteFrameName("iconGold1.png")
		end
		goldIcon:setAnchorPoint(ccp(0.5,0))
		goldIcon:setPosition(ccp(goldIconPosWidth,10))
		cell:addChild(goldIcon)
		local function onGetReward(tag,object)
			local gem=tag-518
			self:getReward(gem)
		end
		local rechargeSize=SizeOfTable(self.storeCfg["gold"])
		local status=acRechargeDoubleVoApi:getChargeStatus("p"..self.storeCfg["gold"][idx+1])
		local statusSP
		if(status<0)then
			statusSP=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
		elseif(status>0)then
			local statusItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onGetReward,2,getlocal("daily_scene_get"),25)
			statusItem:setTag(518+tonumber(self.storeCfg["gold"][idx+1]))
			statusSP=CCMenu:createWithItem(statusItem)
			statusSP:setTouchPriority(-(self.layerNum-1)*20-4)
		else
			statusSP=GetTTFLabelWrap(getlocal("activity_dayRecharge_no"),25,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		end
		statusSP:setPosition(ccp(G_VisibleSizeWidth-60-100,65))
		cell:addChild(statusSP)
		if(idx<rechargeSize-1)then
			local lineSP =CCSprite:createWithSpriteFrameName("LineCross.png")
			lineSP:setAnchorPoint(ccp(0.5,0.5))
			lineSP:setScaleX(G_VisibleSizeWidth/lineSP:getContentSize().width)
			lineSP:setScaleY(1.2)
			lineSP:setPosition(ccp((G_VisibleSizeWidth-60)/2,0))
			cell:addChild(lineSP)
		end
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	end
end

function acRechargeDoubleDialog:getReward(gem)
	local type="p"..gem
	local function callback()
		-- local str=getlocal("daily_lotto_tip_10")
		-- str=str..getlocal("gem").." x"..gem
		-- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,30)
		local rewardTb = {{pic="resourse_normal_gem.png",name=getlocal("gem"),num=gem}}
	    G_showRewardTip(rewardTb)
		self.tv:reloadData()
	end
	acRechargeDoubleVoApi:getReward(type,callback)
end

function acRechargeDoubleDialog:dispose()
end