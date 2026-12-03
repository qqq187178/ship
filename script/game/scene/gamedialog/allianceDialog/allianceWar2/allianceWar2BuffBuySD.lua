allianceWar2BuffBuySD=newSmallDialog:new()

function allianceWar2BuffBuySD:new(parent,cityID)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function allianceWar2BuffBuySD:disposeOther()
    
end

function allianceWar2BuffBuySD:initOtherParams(params)
    if params then
        self.tidx = params.tidx
        self.upFun = params.upFun
    end
end

function allianceWar2BuffBuySD:initContent()
	local buffId = self.tidx
	local refCallback = self.upFun
	local bid="b"..buffId
	-- local iconSp=CCSprite:createWithSpriteFrameName(allianceWar2Cfg.buffSkill[bid].icon)
	-- iconSp:setPosition(ccp(self.contentBg:getContentSize().width/2-90,260))
	-- self.contentBg:addChild(iconSp)

	G_addWrapLb(self.contentBg, ccp(self.dialogWidth*0.5-130, 260), getlocal("buffName",{getlocal(allianceWar2Cfg.buffSkill[bid].name)}), 22, 260, {anchorCcp=ccp(0, 0), fColor=G_ColorBlue, lbType="center"})
	local buffLv=tonumber(allianceWar2VoApi:getBattlefieldUser()[bid])
	local lvLb = G_addWrapLb(self.contentBg, ccp(self.dialogWidth*0.5-130, 220), getlocal("buffLv",{buffLv}), 22, 260, {anchorCcp=ccp(0, 0), fColor=G_ColorBlue, lbType="center"})
	
	local rateStr=""
	local point1=ccp(0,0)
	local point2 = ccp(0,0)
	if tonumber(allianceWar2VoApi:getBattlefieldUser()[bid])==allianceWar2Cfg.buffSkill[bid]["maxLv"] then

		rateStr=getlocal("technology_max_level",{""})
		point1=ccp(0.5,0.5)
		point2=ccp(self.contentBg:getContentSize().width/2,100)
	else
		local per=tonumber(allianceWar2Cfg.buffSkill[bid]["probability"][buffLv+1])
		rateStr=getlocal("tip_succeedRate",{per})
		point1=ccp(0.5,0.5)
        point2=ccp(self.contentBg:getContentSize().width/2,100)
	end
	
	local rateLb=GetTTFLabel(rateStr,20)
	rateLb:setAnchorPoint(point1)
	rateLb:setPosition(point2)
	rateLb:setColor(ccc3(168,168,168))
	
	
	self.contentBg:addChild(rateLb)
	
    local contentLb=GetTTFLabelWrap(getlocal(allianceWar2Cfg.buffSkill[bid]["des"]),20,CCSize(420,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
   contentLb:setAnchorPoint(ccp(0.5,0.5))
    contentLb:setPosition(ccp(self.dialogWidth/2,166))
	self.contentBg:addChild(contentLb)
	contentLb:setColor(ccc3(173,148,113))
	
	local oldLv=tonumber(allianceWar2VoApi:getBattlefieldUser()[bid])
	local function okback()
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("technology_max_level",{""}),30)
	end
	local okBtn=GetButtonItem("BtnGraySmall.png","BtnGraySmall_Down.png","BtnGraySmall.png",okback,1,getlocal("confirm"),22)
	local menuOkBtn=CCMenu:createWithItem(okBtn)
	menuOkBtn:setPosition(ccp(self.contentBg:getContentSize().width/2,60))
	menuOkBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.contentBg:addChild(menuOkBtn,1)


	local function activation()
		if tonumber(allianceWar2VoApi:getBattlefieldUser()[bid])==allianceWar2Cfg.buffSkill[bid]["maxLv"] then
			local str=getlocal("technology_max_level",{getlocal(allianceWar2Cfg.buffSkill[bid].name)})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,30)
			do
				return
			end
		end
		if playerVoApi:getGems()<allianceWar2Cfg.buffSkill[bid].cost then
			local function jumpGemDlg()
                vipVoApi:showRechargeDialog(self.layerNum+2)
			end
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1)

			do
				return
			end
		end


		local function callback(fn,data)
			if base:checkServerData(data)==true then
				local buffLv=tonumber(allianceWar2VoApi:getBattlefieldUser()[bid])
				lvLb:setString(getlocal("buffLv",{buffLv}))
				
				local rateStr=""
				if tonumber(allianceWar2VoApi:getBattlefieldUser()[bid])==allianceWar2Cfg.buffSkill[bid]["maxLv"] then
					rateStr=getlocal("technology_max_level",{""})
					okBtn:setVisible(true)
					rateLb:setAnchorPoint(ccp(0.5,0.5))
					rateLb:setPosition(ccp(self.dialogWidth/2,100))
					self.activationBtn:setVisible(false)
				else
					local per=tonumber(allianceWar2Cfg.buffSkill[bid]["probability"][buffLv+1])
					rateStr=getlocal("tip_succeedRate",{per})

				end
				rateLb:setString(rateStr)

				local str=getlocal("buffSuccess")
				if buffLv==oldLv then
					str=getlocal("buffField")

				else
					oldLv=buffLv
				end
				
				
				local gems=playerVoApi:getGems()-allianceWar2Cfg.buffSkill[bid].cost
					playerVoApi:setGems(gems)
				if refCallback then
					refCallback()
				end
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,30)

			end
		end
		local resultcityID=allianceWar2VoApi:getTargetCity()
		local type=allianceWar2Cfg.city[resultcityID].type
		socketHelper:alliancewarnewBuybuff(bid,callback,type)
	end
	self.activationBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",activation,1,"",22)
	local menuActivationBtn=CCMenu:createWithItem(self.activationBtn)
	menuActivationBtn:setPosition(ccp(self.contentBg:getContentSize().width/2,60))
	menuActivationBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.contentBg:addChild(menuActivationBtn,1)

	local bw = G_getW(self.activationBtn)
	local bh = G_getH(self.activationBtn)
	local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
    goldIcon:setPosition(bw*0.5-20, bh*0.5);
	self.activationBtn:addChild(goldIcon)

	local costLb = G_addLb(self.activationBtn, ccp(bw*0.5, bh*0.5), allianceWar2Cfg.buffSkill[bid].cost, 22, {anchorCcp=ccp(0, 0.5)})

	
	if tonumber(allianceWar2VoApi:getBattlefieldUser()[bid])==allianceWar2Cfg.buffSkill[bid]["maxLv"] then
		okBtn:setVisible(true)
		self.activationBtn:setVisible(false)
	else
		okBtn:setVisible(false)
		self.activationBtn:setVisible(true)
	end


end


