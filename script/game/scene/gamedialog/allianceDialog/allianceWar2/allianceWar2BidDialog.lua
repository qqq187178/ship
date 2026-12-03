allianceWar2BidDialog=newSmallDialog:new()

function allianceWar2BidDialog:new(parent,cityID)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.parent=parent
	self.cityID=cityID
	return nc
end

function allianceWar2BidDialog:disposeOther()
    
end

function allianceWar2BidDialog:initOtherParams(params)
    if params then
        
    end
end

function allianceWar2BidDialog:initContent()
	local titleBkg=G_addSp(self.contentBg, ccp(G_getW(self.contentBg)*0.5, G_getH(self.contentBg)), "allianceWarNew_banner.png", {anchorCcp=ccp(0.5,1), childNum=0})

	-- local pName = G_addWrapLb(self.contentBg, ccp(pIcon:getPositionX()+iconSize+20, pIcon:getPositionY()), self.propItem.name, G_getLS(20, 18), 300, {anchorCcp=ccp(0,1), lbType="left", lbTypeV="top", childNum=2}) -- 名字

	self.allianceFunds=allianceVoApi:getSelfAlliance().point

	local cityCfg=allianceWar2Cfg.city[self.cityID]
	

	local function nilFunc()
	end
	local atLeastLb=GetTTFLabelWrap(getlocal("allianceWar2_signup_atLeast",{allianceWar2Cfg.minRegistrationFee}),G_t15,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	atLeastLb:setPosition(ccp(self.dialogWidth/2, 160))
	self.contentBg:addChild(atLeastLb)
	-- atLeastLb:setColor(G_ColorYellowPro)

	self.moneyLb=GetTTFLabelWrap(getlocal("allianceWar_leftFundsNum",{allianceVoApi:getSelfAlliance().point}),G_t5,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	self.moneyLb:setPosition(ccp(self.dialogWidth/2,100))
	self.contentBg:addChild(self.moneyLb)

	local function callbackInput(fn,eB,str,type)
		if type==1 then  --检测文本内容变化
			if str=="" then
				self.lastNumValue="0"
				self.numShowLb:setString(self.lastNumValue)
				do return end
			end
			local strNum=tonumber(str)
			if strNum==nil then
				eB:setText(self.lastNumValue)
			else
				if strNum>=0 and strNum<=self.allianceFunds then
					self.lastNumValue=str
				else
					if(strNum<0)then
						eB:setText("0")
						self.lastNumValue="0"
					elseif strNum>self.allianceFunds then
						eB:setText(self.allianceFunds)
						self.lastNumValue=tostring(self.allianceFunds)
					end
				end
			end
			self.numShowLb:setString(self.lastNumValue)
		elseif type==2 then --检测文本输入结束
			eB:setVisible(false)
			self.numShowLb:setString(self.lastNumValue)
			self.moneyLb:setString(getlocal("allianceWar_leftFundsNum",{allianceVoApi:getSelfAlliance().point-tonumber(self.lastNumValue)}))
		end
	end
	self.lastNumValue="0"
	local centerPoint=ccp(self.contentBg:getContentSize().width/2,self.contentBg:getContentSize().height/2-30)--getCenterPoint(dialogBg)
	local numEditBoxBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg14.png",CCRect(10,10,1,1),nilFunc)
	numEditBoxBg:setContentSize(CCSize(100,34))
	local showLbBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg14.png",CCRect(10,10,5,5),nilFunc)
	showLbBg:setContentSize(CCSize(100,34))
	showLbBg:setPosition(centerPoint)
	self.contentBg:addChild(showLbBg)
	self.numShowLb=GetTTFLabel(self.lastNumValue,G_t11)
	self.numShowLb:setPosition(getCenterPoint(showLbBg))
	showLbBg:addChild(self.numShowLb)
	local numEditBox
	numEditBox=CCEditBox:createForLua(CCSize(100,34),numEditBoxBg,nil,nil,callbackInput)
	if G_isIOS()==true then
		numEditBox:setInputMode(CCEditBox.kEditBoxInputModePhoneNumber)
	else
		numEditBox:setInputMode(CCEditBox.kEditBoxInputModeAny)
	end
	numEditBox:setPosition(centerPoint)
	numEditBox:setText(0)
	numEditBox:setVisible(false)
	self.contentBg:addChild(numEditBox)
	local function showEditBox()
		numEditBox:setText(self.lastNumValue)
		numEditBox:setVisible(true)
	end
	local numEditBoxBg2=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),showEditBox)
	numEditBoxBg2:setPosition(centerPoint)
	numEditBoxBg2:setContentSize(CCSize(100,34))
	numEditBoxBg2:setTouchPriority(-(self.layerNum-1)*20-4)
	numEditBoxBg2:setOpacity(0)
	self.contentBg:addChild(numEditBoxBg2)

	local nameStr=getlocal(cityCfg.name)
	local warTimeStr=allianceWar2VoApi:formatTimeStrByTb(allianceWar2VoApi.startWarTime[cityCfg.id])
	local timeLb=GetTTFLabelWrap(getlocal("allianceWar_signTimeDesc2",{nameStr,warTimeStr}),G_t5,CCSize(self.dialogWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	timeLb:setPosition(self.dialogWidth/2,280)
	timeLb:setColor(G_ColorBlue)
	self.contentBg:addChild(timeLb)

	local function onClickOK()
		PlayEffect(audioCfg.mouseClick)
		self:bid()
	end
	self.confirmItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickOK,2,getlocal("allianceWar_bidTitle",{""}),22)
	local confirmBtn=CCMenu:createWithItem(self.confirmItem);
	confirmBtn:setPosition(ccp(self.dialogWidth/2,60))
	confirmBtn:setTouchPriority(-(self.layerNum-1)*20-5);
	self.contentBg:addChild(confirmBtn)
end

function allianceWar2BidDialog:bid()
    -- if CCUserDefault:sharedUserDefault():getIntegerForKey("test_turntest")==1 then
    --     allianceWar2Cfg.minRegistrationFee=1
    -- end
	local bidFunds=tonumber(self.lastNumValue)
	if(bidFunds==nil or bidFunds<allianceWar2Cfg.minRegistrationFee)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWar_illegalFunds",{allianceWar2Cfg.minRegistrationFee}),30)
	else
		local function onBidCallback(result)
			if(result and self.parent)then
				self.parent:showCityInfo(self.cityID)
			end
			self:close()
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_email_title9"),30)
		end
		allianceWar2VoApi:bid(bidFunds,self.cityID,onBidCallback)
	end
end
