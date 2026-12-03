require "luascript/script/game/scene/gamedialog/localWar/localWarDialogTab1"
require "luascript/script/game/scene/gamedialog/localWar/localWarDialogTab2"
require "luascript/script/config/gameconfig/localWar/localWarMapCfg"
-- 区域战主界面
localWarDialog=commonDialog:new()

function localWarDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.bgLayer=nil
	self.layerNum=nil
	self.detailBtn=nil
	self.signupBtn=nil
	self.joinBattleBtn=nil
	self.reportBtn=nil
	self.detailMenu=nil
	self.signupMenu=nil
	self.joinBattleMenu=nil
	self.reportMenu=nil
	self.statusTimeLb=nil
	self.timeLb=nil
	self.status=nil
	self.statusLb=nil
	self.cdLb=nil
	self.statusSprie=nil
	self.protectedSp=nil
	self.ownNameLb=nil
	self.ownLeaderNameLb=nil
	self.addBuffLb=nil

	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWarCityIcon.plist")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWarImage.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWar3.plist")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")

	G_ap("public/localWarNew/localWarNew")
	G_ap("public/allianceWarNew/allianceWarNew")
	return nc
end

function localWarDialog:initTableView()
	if self.panelLineBg then
		self.panelLineBg:setOpacity(0)
	end
	local bkgSp = G_addSp_noPlist(self.bgLayer, "public/localWarNew/localWarNew_mainBkg.jpg", ccp(0, G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
	G_addSp(self.bgLayer, ccp(0,0), "localWarNew_mainBkg3.png", {anchorCcp=ccp(0,0), childNum=1})

	local function showOffice()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)
        
    	localWarVoApi:showOfficeDialog(self.layerNum+1)
	end
	local ryBkg = G_addSp(bkgSp, ccp(30, G_getH(bkgSp)+15), "localWarNew_ryBkg.png", {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=4, callFun=showOffice})
	G_addSp(ryBkg, ccp(G_getW(ryBkg)*0.5, G_getH(ryBkg)-110), "localWarNew_firstIcon.png", {anchorCcp=ccp(0.5,0.5)})
	G_addLb(ryBkg, ccp(G_getW(ryBkg)*0.5, 90), getlocal("local_war_glory"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(255,252,171)})

	G_addLb(bkgSp, ccp(268, 248), getlocal("award"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3})

	local awardTb2=FormatItem(localWarCfg.winreward.reward,nil,true)
	local num2=SizeOfTable(awardTb2)
	G_addRewardListTableView(bkgSp,CCSizeMake(320, 100),ccp(250, 100),self.layerNum,awardTb2,{isShowFDJ=true,isShowNum=true,cellWidth=80,itemSpace=10})

	local sy = G_getPy(bkgSp)-G_getH(bkgSp)-10
    local titleBg = G_addSp(self.bgLayer, ccp(G_SW*0.5,sy), "allianceWarNew_info_cellBkg1.png", {anchorCcp=ccp(0.5,1), chilNum=1} )
    G_addLb(titleBg,ccp(G_SW*0.5,G_getH(titleBg)-25), getlocal("local_war_king_city_belongs"), G_getLS(22,20), {anchorCcp=ccp(0.5, 0.5)})

    sy = sy - 50
	G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, sy), "localWarNew_infoBkg2.png", CCRect(40, 140, 1, 1), CCSizeMake(G_SW-40, 282), {anchorCcp=ccp(0.5, 1), childNum=2})
	local infoBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, sy), "localWarNew_infoBkg.png", CCRect(30, 30, 1, 1), CCSizeMake(G_SW-40, 160), {anchorCcp=ccp(0.5, 1), childNum=3})
	G_addSp(infoBkg, ccp(20, 20), "localWarNew_mainBkg2.png", {anchorCcp=ccp(0, 0), childNum=3})
	local playerInfo=localWarVoApi:getOfficeByType(1)
	if playerInfo then
		local photoSp=playerVoApi:getPhotoContainer(playerInfo[5], playerInfo[6], playerInfo[7])
		photoSp:setScale(100/G_getW(photoSp))
		photoSp:setAnchorPoint(ccp(0,0))
		photoSp:setPosition(30,30)
		infoBkg:addChild(photoSp)
		G_addLb(infoBkg,ccp(150, 120), playerInfo[2], G_getLS(20,18), {anchorCcp=ccp(0, 0.5), fColor=G_ColorBlue})
	end

	local allianceName=getlocal("fight_content_null")
    local ownCityInfo=localWarVoApi:getOwnCityInfo()
    if ownCityInfo and ownCityInfo.own_at and base.serverTime<tonumber(ownCityInfo.own_at) and ownCityInfo.name then
        allianceName=ownCityInfo.name
    end
    G_addLb(infoBkg,ccp(150, 66), allianceName, G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})

	local function onClickShowHistory()
    	if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)
        
        local function getKingCitylogCallback()
        	localWarVoApi:showHistoryDialog(self.layerNum+1)
        end
        localWarVoApi:getKingCitylog(getKingCitylogCallback)
    end
    local historyItem=GetButtonItem("localWarNew_historyBtn.png","localWarNew_historyBtn.png","localWarNew_historyBtn.png",onClickShowHistory,2,nil,nil)
    historyItem:setAnchorPoint(ccp(0.5,0))
    local historyMenu=CCMenu:createWithItem(historyItem);
    historyMenu:setPosition(530, 50)
    historyMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    infoBkg:addChild(historyMenu)
    G_addWrapLb(infoBkg,ccp(530, 50), getlocal("localWar_historyBtnLb"), G_getLS(20,18), 120, {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(217,195,143), lbType="center"})

    local status,timeStr,color=localWarVoApi:checkStatus()
    local titleBg = G_addSp(infoBkg, ccp(G_getW(infoBkg)*0.5, -20), "localWarNew_zlBkg.png", {anchorCcp=ccp(0.5,1), chilNum=1} )
    G_addLb(titleBg,G_getC(titleBg), getlocal("local_war_bid_time"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5),fColor=G_ColorBlue})
    G_addLb(titleBg,ccp(G_getW(titleBg)*0.5, -30), timeStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(227,139,105)})
    G_addWrapLb(titleBg,ccp((G_getW(titleBg)-600)*0.5, -60), getlocal("local_war_add_buff_desc"), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5), lbType="center", fColor=ccc3(118,125,135)})

    local checkStatus,tStr,lbColor,endTime=localWarVoApi:checkStatus()
	local cdTime=0
	if endTime>0 and endTime>=base.serverTime then
		cdTime=endTime-base.serverTime
	end
	local statusStr=""
	if checkStatus==0 then
		statusStr=getlocal("local_war_stage_1")
	elseif checkStatus==10 then
		statusStr=getlocal("local_war_stage_2")
	elseif checkStatus==20 then
		statusStr=getlocal("local_war_stage_3")
	elseif checkStatus==21 then
		statusStr=getlocal("local_war_stage_4")
	else
		statusStr=getlocal("local_war_stage_5")
	end
	local titleBg = G_addSp(infoBkg, ccp(G_getW(infoBkg)*0.5,G_isIpaid() and -136 or -160), "localWarNew_zlBkg.png", {anchorCcp=ccp(0.5,1), chilNum=1} )
    G_addLb(titleBg,G_getC(titleBg), statusStr, G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5),fColor=G_ColorBlue})
    G_addLb(titleBg,ccp(G_getW(titleBg)*0.5, -30), G_getTimeStr(cdTime), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(227,139,105)})

	local function onClickDetail()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)
        
        localWarVoApi:showDetailDialog(self.layerNum+1)
    end
    self.detailBtn=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onClickDetail,2,getlocal("playerInfo"),20)
    self.detailMenu=CCMenu:createWithItem(self.detailBtn);
    self.detailMenu:setPosition(ccp(180,60))
    self.detailMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    self.bgLayer:addChild(self.detailMenu)

    local function onClickSignup()
    	if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)

        localWarVoApi:showBidDialog(self.layerNum+1)
    end
    self.signupBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onClickSignup,2,getlocal("local_war_bid"),20)
    self.signupMenu=CCMenu:createWithItem(self.signupBtn);
    self.signupMenu:setPosition(ccp(self.bgLayer:getContentSize().width-180,60))
    self.signupMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    self.bgLayer:addChild(self.signupMenu)
    
	local function onClickJoinBattle()
    	if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)

        if localWarVoApi:canJoinBattle()==true then
	        require "luascript/script/game/gamemodel/localWar/localWarFightVoApi"
	        localWarFightVoApi:showMap(self.layerNum+1)
	    end
    end
    self.joinBattleBtn=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onClickJoinBattle,3,getlocal("allianceWar_enterBattle"),20)
    self.joinBattleMenu=CCMenu:createWithItem(self.joinBattleBtn);
    self.joinBattleMenu:setPosition(ccp(self.bgLayer:getContentSize().width-180,60))
    self.joinBattleMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    self.bgLayer:addChild(self.joinBattleMenu)

    local function onClickReport()
    	if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)

        localWarVoApi:showReportDialog(self.layerNum+1)
    end
    self.reportBtn=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onClickReport,4,getlocal("local_war_history_report"),20)
    self.reportMenu=CCMenu:createWithItem(self.reportBtn);
    self.reportMenu:setPosition(ccp(self.bgLayer:getContentSize().width-180,60))
    self.reportMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    self.bgLayer:addChild(self.reportMenu)

    self:tick()
end

function localWarDialog:refresh()

end

function localWarDialog:tick()
	local status,timeStr,color,endTime=localWarVoApi:checkStatus()
	if self.statusLb and self.cdLb then
		local cdTime=0
		if endTime>0 and endTime>=base.serverTime then
			cdTime=endTime-base.serverTime
		end
		local statusStr=""
		if status<30 then
			if status==0 then
				statusStr=getlocal("local_war_stage_1")
			elseif status==10 then
				statusStr=getlocal("local_war_stage_2")
			elseif status==20 then
				statusStr=getlocal("local_war_stage_3")
			else
				statusStr=getlocal("local_war_stage_4")
			end
			if self.protectedSp then
				self.protectedSp:setVisible(false)
			end
		else
			statusStr=getlocal("local_war_stage_5")
			if self.protectedSp then
				self.protectedSp:setVisible(true)
			end
		end
		self.statusLb:setString(statusStr)
		self.cdLb:setString(G_getTimeStr(cdTime))
		local spWidth=self.statusLb:getContentSize().width+20
		if self.statusLb:getContentSize().width<self.cdLb:getContentSize().width then
			spWidth=self.cdLb:getContentSize().width+20
		end
		if self.statusSprie then
		    self.statusSprie:setContentSize(CCSizeMake(spWidth,self.statusLb:getContentSize().height+self.cdLb:getContentSize().height+20))
		end
	end
	
	if self and self.detailBtn and self.signupBtn and self.joinBattleBtn and self.reportBtn then
		if self.status~=status then
			if self.status~=nil then
				local function getApplyCallback()
				end
				localWarVoApi:getApplyData(getApplyCallback,false)
			end
			self.status=status
			local statusTimeStr=""
			local btnHeight=70
			if status==0 then
				self.detailBtn:setVisible(false)
				self.detailBtn:setEnabled(false)
				self.signupBtn:setVisible(false)
				self.signupBtn:setEnabled(false)
				self.joinBattleBtn:setVisible(false)
				self.joinBattleBtn:setEnabled(false)
				self.reportBtn:setVisible(false)
				self.reportBtn:setEnabled(false)

				statusTimeStr=getlocal("local_war_bid_time")
			elseif status<20 then
				self.detailBtn:setVisible(true)
				self.detailBtn:setEnabled(true)
				self.signupBtn:setVisible(true)
				self.signupBtn:setEnabled(true)
				self.joinBattleBtn:setVisible(false)
				self.joinBattleBtn:setEnabled(false)
				self.reportBtn:setVisible(false)
				self.reportBtn:setEnabled(false)

				self.detailMenu:setPosition(ccp(180,btnHeight))
				self.signupMenu:setPosition(ccp(self.bgLayer:getContentSize().width-180,btnHeight))
				statusTimeStr=getlocal("local_war_bid_time")
			elseif status<30 then
				self.detailBtn:setVisible(true)
				self.detailBtn:setEnabled(true)
				self.signupBtn:setVisible(true)
				self.signupBtn:setEnabled(true)
				self.joinBattleBtn:setVisible(true)
				self.joinBattleBtn:setEnabled(true)
				self.reportBtn:setVisible(false)
				self.reportBtn:setEnabled(false)

				self.detailMenu:setPosition(ccp(120,btnHeight))
				self.signupMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,btnHeight))
				self.joinBattleMenu:setPosition(ccp(self.bgLayer:getContentSize().width-120,btnHeight))
				statusTimeStr=getlocal("local_war_fight_time")
			elseif status>=30 then
				self.detailBtn:setVisible(true)
				self.detailBtn:setEnabled(true)
				self.signupBtn:setVisible(true)
				self.signupBtn:setEnabled(false)
				self.joinBattleBtn:setVisible(false)
				self.joinBattleBtn:setEnabled(false)
				self.reportBtn:setVisible(true)
				self.reportBtn:setEnabled(true)

				self.detailMenu:setPosition(ccp(120,btnHeight))
				self.reportMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,btnHeight))
				self.signupMenu:setPosition(ccp(self.bgLayer:getContentSize().width-120,btnHeight))
				statusTimeStr=getlocal("local_war_occupied_time")
			end
			if self.statusTimeLb then
				self.statusTimeLb:setString(statusTimeStr)
			end
			if self.timeLb then
				self.timeLb:setString(timeStr)
				-- self.timeLb:setColor(color)
			end
		end
	end

	if self then
		local ownCityInfo=localWarVoApi:getOwnCityInfo()
		local ownName=getlocal("fight_content_null")
		local ownLeaderName=getlocal("fight_content_null")
		if ownCityInfo then
			if ownCityInfo.name then
				ownName=ownCityInfo.name
			end
			if ownCityInfo.kingname then
				ownLeaderName=ownCityInfo.kingname
			end
		end
		if self.ownNameLb then
			self.ownNameLb:setString(ownName)
		end
		if self.ownLeaderNameLb then
			self.ownLeaderNameLb:setString(ownLeaderName)
		end
	end
end

function localWarDialog:dispose()
	self.bgLayer=nil
	self.layerNum=nil
	self.detailBtn=nil
	self.signupBtn=nil
	self.joinBattleBtn=nil
	self.reportBtn=nil
	self.detailMenu=nil
	self.signupMenu=nil
	self.joinBattleMenu=nil
	self.reportMenu=nil
	self.statusTimeLb=nil
	self.timeLb=nil
	self.status=nil
	self.statusLb=nil
	self.cdLb=nil
	self.statusSprie=nil
	self.protectedSp=nil
	self.ownNameLb=nil
	self.ownLeaderNameLb=nil
	self.addBuffLb=nil

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/localWar/localWarCityIcon.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/localWar/localWarCityIcon.png")
	
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/localWar/localWarImage.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/localWar/localWarImage.png")

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/localWar/localWar3.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/localWar/localWar3.pvr.ccz")

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.png")

    G_rp("public/localWarNew/localWarNew")
	G_rp("public/allianceWarNew/allianceWarNew")
end


