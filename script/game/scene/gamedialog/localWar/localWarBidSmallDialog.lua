localWarBidSmallDialog=newSmallDialog:new()

function localWarBidSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	G_ap("public/allianceWarNew/allianceWarNew")
	return nc
end

function localWarBidSmallDialog:disposeOther()
    base:removeFromNeedRefresh(self)
    G_rp("public/allianceWarNew/allianceWarNew")
end

function localWarBidSmallDialog:initOtherParams(params)
    if params then
        
    end
end

function localWarBidSmallDialog:initContent()
	local bannerSp = G_addSp(self.contentBg, ccp(G_getW(self.contentBg)*0.5, G_getH(self.contentBg)), "allianceWarNew_banner.png", {anchorCcp=ccp(0.5,1), childNum=0})

	local sy = self.conH - G_getH(bannerSp) + 50
	G_addWrapLb(self.contentBg, ccp(10, sy), getlocal("local_war_bid_can_battle",{localWarCfg.signupBattleNum}), G_getLS(20, 18), self.conW-20, {anchorCcp=ccp(0,0.5), lbType="center"})
	sy = sy - 35
	local applyAllianceNum=localWarVoApi:getApplyAllianceNum() --报名军团数量
	G_addWrapLb(self.contentBg, ccp(10, sy), getlocal("local_war_bid_alliance_num",{applyAllianceNum}), G_getLS(20, 18), self.conW-20, {anchorCcp=ccp(0,0.5), lbType="center"})
	sy = sy - 35

	local status,tStr,strColor,signupTime=localWarVoApi:checkStatus()
	local time=0
	if status<=10 then
		time=signupTime-base.serverTime
		if time<0 then
			time=0
		end
	else
		time=0
	end
	local timeStr=""
	if time>0 then
		timeStr=G_getTimeStr(time)
	else
		timeStr=getlocal("serverwarteam_all_end")
	end
	self.timeLb = G_addWrapLb(self.contentBg, ccp(10, sy), getlocal("local_war_bid_count_down")..timeStr, G_getLS(20, 18), self.conW-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=G_ColorBlue})
	sy = sy - 50

	self.allianceFunds=allianceVoApi:getSelfAlliance().point
	local inputWidth=120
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
			self.moneyLb:setString(allianceVoApi:getSelfAlliance().point-tonumber(self.lastNumValue))
		end
	end
	self.lastNumValue="0"
	local centerPoint=ccp(self.conW*0.5, sy)
	local numEditBoxBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg14.png",CCRect(10,10,1,1),function()end)
	numEditBoxBg:setContentSize(CCSize(inputWidth,50))
	local showLbBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg14.png",CCRect(10,10,5,5),function()end)
	showLbBg:setContentSize(CCSize(inputWidth,50))
	showLbBg:setPosition(centerPoint)
	self.contentBg:addChild(showLbBg)
	self.numShowLb=GetTTFLabel(self.lastNumValue,G_t11)
	self.numShowLb:setPosition(getCenterPoint(showLbBg))
	showLbBg:addChild(self.numShowLb)
	local numEditBox
	numEditBox=CCEditBox:createForLua(CCSize(inputWidth,50),numEditBoxBg,nil,nil,callbackInput)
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
	numEditBoxBg2:setContentSize(CCSize(inputWidth,50))
	numEditBoxBg2:setTouchPriority(-(self.layerNum-1)*20-4)
	numEditBoxBg2:setOpacity(0)
	self.contentBg:addChild(numEditBoxBg2)
	sy = sy - 50

	G_addWrapLb(self.contentBg, ccp(10, sy), getlocal("local_war_bid_min_point",{localWarCfg.minRegistrationFee}), G_getLS(20, 18), self.conW-20, {anchorCcp=ccp(0,0.5), lbType="center"})

	sy = sy - 35
	self.moneyLb = G_addWrapLb(self.contentBg, ccp(10, sy), getlocal("local_war_bid_left_funds")..allianceVoApi:getSelfAlliance().point, G_getLS(20, 18), self.conW-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=G_ColorOrange})

	local function onClickResult()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)

		local checkStatus=localWarVoApi:checkStatus()
		if checkStatus>10 then
			local applyRank=localWarVoApi:getApplyRank()
			if applyRank and SizeOfTable(applyRank)>0 then
				localWarVoApi:showApplyRankDialog(self.layerNum+1)
			else
				local function applyrankCallback()
					localWarVoApi:showApplyRankDialog(self.layerNum+1)
				end
				localWarVoApi:applyrank(applyrankCallback)
			end
		else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_bid_show_result"),30)
		end
	end
	self.resultItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onClickResult,1,getlocal("local_war_bid_result"),20)
	local resultBtn=CCMenu:createWithItem(self.resultItem);
	resultBtn:setPosition(ccp(155,60))
	resultBtn:setTouchPriority(-(self.layerNum-1)*20-5);
	self.contentBg:addChild(resultBtn)

	local selfApplyData=localWarVoApi:getSelfApplyData()
	local function onClickBid()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:bid()
	end
	if selfApplyData and SizeOfTable(selfApplyData)>0 then
		self.bidItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onClickBid,2,getlocal("local_war_bid_already"),20)
	else
		self.bidItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onClickBid,2,getlocal("local_war_bid"),20)
	end
	local bidBtn=CCMenu:createWithItem(self.bidItem);
	bidBtn:setPosition(ccp(self.dialogWidth-155,60))
	bidBtn:setTouchPriority(-(self.layerNum-1)*20-5);
	self.contentBg:addChild(bidBtn)
	local selfAlliance=allianceVoApi:getSelfAlliance()
	if selfAlliance and tonumber(selfAlliance.role)==2 then
		if selfApplyData and SizeOfTable(selfApplyData)>0 then
			self.bidItem:setEnabled(false)
		else
			self.bidItem:setEnabled(true)
		end
	else
		self.bidItem:setEnabled(false)
	end

	base:addNeedRefresh(self)
end

function localWarBidSmallDialog:bid()
	local bidFunds=tonumber(self.lastNumValue)
	local bidMinLimit=localWarCfg.minRegistrationFee
	if(bidFunds==nil or bidFunds<bidMinLimit)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWar_illegalFunds",{bidMinLimit}),30)
	else
		local function onBidCallback()
			self:close()
		end
		localWarVoApi:bid(bidFunds,onBidCallback)
	end
end

function localWarBidSmallDialog:tick()
	if self and self.timeLb then
		local status,tStr,strColor,signupTime=localWarVoApi:checkStatus()
		if status<=10 then
			local time=signupTime-base.serverTime
			if time<0 then
				time=0
			end
			local timeStr=""
			if time>0 then
				timeStr=G_getTimeStr(time)
				self.timeLb:setString(getlocal("local_war_bid_count_down")..timeStr)
			else
				timeStr=getlocal("serverwarteam_all_end")
				self.timeLb:setString(timeStr)
			end
		end
	end
end



