--在区域战中点击城市弹出的小面板
localWarCitySmallDialog=newSmallDialog:new()

--param cityID: 城市ID, a1到a11
function localWarCitySmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.allTabs={}
	nc.tab1=nil
	nc.tab2=nil
	nc.tab3=nil
	nc.explodeArr={}
	nc.refreshFlag=false
	G_ap("public/acXrdz/acXrdz")
	return nc
end

function localWarCitySmallDialog:initOtherParams(params)
    if params then
        if params.cityID then
            self.cityID = params.cityID
			self.data=localWarFightVoApi:getCity(self.cityID)
        end
    end
end

function localWarCitySmallDialog:disposeOther()
	G_rp("public/acXrdz/acXrdz")
    base:removeFromNeedRefresh(self)
end

function localWarCitySmallDialog:initContent()
	self.isTouch=nil
	self.defenderList=localWarFightVoApi:getDefendersInCity(self.cityID)
	self.attackerList=localWarFightVoApi:getAttackersInCity(self.cityID)

	self.timeBkgs=G_addSp(self.contentBg, ccp(self.conW*0.5, self.conH-55), "localWarNew_landLbBkg.png", {anchorCcp=ccp(0.5,1), childNum=5})
	local timeStr = math.max(localWarFightVoApi:getNextBattleTime() - base.serverTime,0)
	self.countdownDesc=G_addWrapLb(self.timeBkgs, ccp(0, G_getH(self.timeBkgs)*0.5), getlocal("local_war_battleCountDown")..timeStr, G_getLS(20,16), G_getW(self.timeBkgs), {anchorCcp=ccp(0,0.5), lbType="center"})

	self:initTabs()
	base:addNeedRefresh(self)
	local function eventListener(event,data)
		self:dealEvent(event,data)
	end
	self.eventListener=eventListener
	eventDispatcher:addEventListener("localWar.battle",eventListener)
	return self.dialogLayer
end

function localWarCitySmallDialog:initTabs()
	local tabIndex=0
	local tabStr={getlocal("local_war_cityInfo"),getlocal("local_war_battleQueue"),getlocal("local_war_waitQueue")}
	for i=1,3 do
		local tabPicName,tabPicNameDown = "localWarNew_tab3Btn.png","localWarNew_tab3BtnDown.png"
		local tabBtnItem=CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
		local function tabClick(idx)
			return self:tabClick(idx)
		end
		tabBtnItem:registerScriptTapHandler(tabClick)
		local lb=GetTTFLabelWrap(tabStr[i],G_getLS(20,18),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
		tabBtnItem:addChild(lb)
		self.allTabs[i]=tabBtnItem
		local tabBtn=CCMenu:create()
		tabBtn:addChild(tabBtnItem)
		tabBtnItem:setTag(tabIndex)
		if i==1 then
			tabBtn:setPosition(98, self.conH-10)
		elseif i==2 then
			tabBtn:setPosition(98+170, self.conH-10)
		elseif i==3 then
			tabBtn:setPosition(98+170*2, self.conH-10)
		end
		tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
		self.bgLayer:addChild(tabBtn)
		tabIndex=tabIndex+1
	end
	self:tabClick(0)
end

function localWarCitySmallDialog:tabClick(idx)
	if self.selectedTabIndex == idx then
		return
	end
	self.selectedTabIndex=idx
	local type=idx + 1
	for k,v in pairs(self.allTabs) do
		if k==type then
			v:setEnabled(false)
		else
			v:setEnabled(true)
		end
	end
	for i=1,3 do
		if(type==i)then
			if(self["tab"..i]==nil)then
				self:initTab(i)
				self.bgLayer:addChild(self["tab"..i], 0)
			end
			self["tab"..i]:setPosition(0,20)
			self["tab"..i]:setVisible(true)
		else
			if(self["tab"..i])then
				self["tab"..i]:setPosition(ccp(999333,0))
				self["tab"..i]:setVisible(false)
			end
		end
	end
	if(type==1 or type==2)then
		if(self.countdownDesc)then
			self.timeBkgs:setVisible(true)
			self.countdownDesc:setVisible(true)
		end
	else
		if(self.countdownDesc)then
			self.timeBkgs:setVisible(false)
			self.countdownDesc:setVisible(false)
		end
	end
end

function localWarCitySmallDialog:initTab(type)
	local function nilFunc()
	end
	self["tab"..type]=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),nilFunc)
	self["tab"..type]:setContentSize(CCSizeMake(self.conW, self.conH))
	self["tab"..type]:setAnchorPoint(ccp(0,0))
	self["tab"..type]:setOpacity(0)
	if(type==1)then
		self:initTab1()
	elseif(type==2)then
		self:initTab2()
	else
		self:initTab3()
	end
end

function localWarCitySmallDialog:initTab1()
	local bannerSp=G_addSp(self.tab1, ccp(self.conW*0.5+2, self.conH-100), "localWarNew_landInfoBanner.png", {anchorCcp=ccp(0.5,1), childNum=0})
	local bannerW=G_getW(bannerSp)
	local bannerH=G_getH(bannerSp)
	local cityIcon=G_addSp(self.tab1, ccp(30,self.conH-250), self.data.cfg.icon, {anchorCcp=ccp(0,0), childNum=1})
	cityIcon:setScale(120/G_getH(cityIcon))
	if(self.data.cfg.pos[1]>localWarMapScene.mapSize.width/2)then
		cityIcon:setFlipX(true)
	end

	local status
	if(self.data.allianceID==0)then
		status=2
	elseif(#self.attackerList>0)then
		status=1
	else
		status=3
	end
	local statusBkg=G_addSp(self.tab1, ccp(G_getPx(cityIcon)+G_getW(cityIcon)*0.5, G_getPy(cityIcon)), "localWarNew_landTitleBkg.png", {anchorCcp=ccp(0.5,0), childNum=1})
	G_addWrapLb(self.tab1, ccp(G_getPx(cityIcon), G_getPy(statusBkg)+G_getH(statusBkg)*0.5), getlocal("local_war_cityStatus"..status), G_getLS(20,16), G_getW(cityIcon), {anchorCcp=ccp(0,0.5), lbType="center", tag=101})

	local plistStr1
	local plistStr2
	local plistStr3
	local plistStr4
	if G_isPressedPkg()==true then
		plistStr1 = "boatImage/pressedPkg/newBoat/boat4Image.plist"
		plistStr2 = "boatImage/pressedPkg/newBoat/boat14Image.plist"
		plistStr3 = "boatImage/pressedPkg/newBoat/boat9Image.plist"
		plistStr4 = "boatImage/pressedPkg/newBoat/boat19Image.plist"
	else
		plistStr1 = "boatImage/boat/boat4Image.plist"
		plistStr2 = "boatImage/newBoat/boat14Image.plist"
		plistStr3 = "boatImage/boat/boat9Image.plist"
		plistStr4 = "boatImage/boat/boat19Image.plist"
	end
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(plistStr1)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(plistStr2)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(plistStr3)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(plistStr4)
	
	self.statusIconList={}
	local smoke11=CCSprite:createWithSpriteFrameName("localWar_smoke.png")
	smoke11:setScale(0.8)
	smoke11:setPosition(ccp(bannerW - 55,bannerH - 50))
	bannerSp:addChild(smoke11,1)
	local tank11=CCSprite:createWithSpriteFrameName("t"..GetTankOrderByTankId(10004).."_1.png")--10005
	tank11:setScale(0.5)
	tank11:setPosition(ccp(bannerW - 55,bannerH - 50))
	bannerSp:addChild(tank11,1)
	local fire11=CCSprite:createWithSpriteFrameName("localWar_fire.png")
	fire11:setScale(0.7)
	fire11:setRotation(-10)
	fire11:setPosition(ccp(bannerW - 97,bannerH - 68))
	bannerSp:addChild(fire11,1)
	local tank12=CCSprite:createWithSpriteFrameName("t"..GetTankOrderByTankId(10034).."_2.png")--10035
	tank12:setScale(0.5)
	tank12:setPosition(ccp(bannerW - 160,bannerH - 120))
	bannerSp:addChild(tank12,1)
	local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
	lineSp:setScaleX(250/lineSp:getContentSize().width)
	lineSp:setPosition(ccp(bannerW - 107,bannerH - 90))
	lineSp:setRotation(30)
	bannerSp:addChild(lineSp)
	self.statusIconList[1]={smoke11,tank11,fire11,tank12,lineSp}

	local tank21=CCSprite:createWithSpriteFrameName("t"..GetTankOrderByTankId(10034).."_1.png")--10035
	tank21:setScale(0.5)
	tank21:setPosition(ccp(bannerW - 60,bannerH - 50))
	bannerSp:addChild(tank21)
	local tank22=CCSprite:createWithSpriteFrameName("t"..GetTankOrderByTankId(10004).."_1.png")--10005
	tank22:setScale(0.5)
	tank22:setPosition(ccp(bannerW - 165,bannerH - 50))
	bannerSp:addChild(tank22)
	local tank23=CCSprite:createWithSpriteFrameName("t"..GetTankOrderByTankId(10024).."_1.png")--10025
	tank23:setScale(0.5)
	tank23:setPosition(ccp(bannerW - 60,bannerH - 120))
	bannerSp:addChild(tank23)
	local tank24=CCSprite:createWithSpriteFrameName("t"..GetTankOrderByTankId(10014).."_1.png")--10015
	tank24:setScale(0.5)
	tank24:setPosition(ccp(bannerW - 165,bannerH - 120))
	bannerSp:addChild(tank24)

	self.statusIconList[2]={tank21,tank22,tank23,tank24}
	if(status==1)then
		for k,v in pairs(self.statusIconList[2]) do
			v:setVisible(false)
		end
	else
		for k,v in pairs(self.statusIconList[1]) do
			v:setVisible(false)
		end
	end

	if(self.data.cfg.type~=2)then
		local progressBg = G_addScale9Sp(bannerSp, ccp(G_getW(bannerSp)*0.5, 15), "localWarNew_proBkg.png", CCRect(100, 7, 1, 1), CCSizeMake(500,10), {anchorCcp=ccp(0.5,0.5), childNum=1})
		self.hpProgress = G_addSp(progressBg, ccp(2, 1), "localWarNew_landPro.png", {anchorCcp=ccp(0,0), childNum=2})
		self.hpProgress:setScaleX(math.max(0, math.min(1, self.data:getHp()/self.data:getMaxHp())))
		self.hpLb = G_addLb(bannerSp, ccp(G_getPx(progressBg), G_getPy(progressBg)), self.data:getHp().."/"..self.data:getMaxHp(), 18, {anchorCcp=ccp(0.5, 0.5)})
	end

	local descBkg = G_addScale9Sp(self.tab1, ccp(self.conW*0.5, self.conH-bannerH-100), "localWarNew_officeSelectBkg.png", CCRect(20, 20, 1, 1), CCSizeMake(bannerW, 120), {anchorCcp=ccp(0.5,1), childNum=0, opacity=0})
	local titleBkg = G_addSp(descBkg, ccp(G_getW(descBkg)*0.5, G_getH(descBkg)-10), "localWarNew_officeTitleBkg.png", {anchorCcp=ccp(0.5,1), childNum=2})
	G_addLb(titleBkg, G_getC(titleBkg), getlocal("local_war_occupyConditionTitle"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), lbColor=G_ColorBlue})

	local descStr
	if(isHome)then
		descStr = getlocal("local_war_homeDesc")
	elseif(self.data.cfg.type==2)then
		descStr = getlocal("local_war_occupyCondition2")
	else
		descStr = getlocal("local_war_occupyCondition1")
	end
	G_addWrapLb(descBkg, ccp(10,35), descStr, G_getLS(20,18), bannerW-20, {anchorCcp=ccp(0,0.5), lbType="center"})

	local posY = G_getPy(descBkg)-G_getH(descBkg)-20
	local descBkg = G_addScale9Sp(self.tab1, ccp(self.conW*0.5, posY+20), "localWarNew_officeSelectBkg.png", CCRect(20, 20, 1, 1), CCSizeMake(bannerW-10, 180), {anchorCcp=ccp(0.5,1), childNum=0})
	local landTypeLb=GetTTFLabel(getlocal("BossBattle_ground")..": "..getlocal("world_ground_name_"..self.data.cfg.landType),G_getLS(20,18))
	landTypeLb:setAnchorPoint(ccp(0,1))
	landTypeLb:setPosition(ccp(30,posY))
	self.tab1:addChild(landTypeLb)

	posY=posY - 30
	local allianceName=""
	if(self.data.allianceID==0 or self.data.allianceID==nil)then
		allianceName=getlocal("alliance_info_content")
	else
		if(localWarFightVoApi:getDefenderAlliance() and localWarFightVoApi:getDefenderAlliance().id==self.data.allianceID)then
			allianceName=localWarFightVoApi:getDefenderAlliance().name
		else
			for k,v in pairs(localWarFightVoApi:getAllianceList()) do
				if(v.id==self.data.allianceID)then
					allianceName=v.name
					break
				end
			end
		end
	end
	local ownerLb=GetTTFLabel(getlocal("local_war_belongTo")..": "..allianceName,G_getLS(20,18))
	ownerLb:setTag(103)
	ownerLb:setAnchorPoint(ccp(0,1))
	ownerLb:setPosition(ccp(30,posY))
	self.tab1:addChild(ownerLb)

	posY=posY - 30
	local effectTitleLb=GetTTFLabel(getlocal("effect"),G_getLS(20,18))
	effectTitleLb:setAnchorPoint(ccp(0,1))
	effectTitleLb:setPosition(ccp(30,posY))
	self.tab1:addChild(effectTitleLb)

	local effectStr=""
	for k,v in pairs(self.data.cfg.buff) do
		local nameStr=getlocal(buffEffectCfg[k].name);
		local valueStr=tostring(v*100).."%%"
		effectStr=effectStr..getlocal("local_war_cityEffect",{nameStr,valueStr}).."\n"
	end
	if(effectStr=="")then
		effectStr=getlocal("alliance_info_content")
	end
	local effectValueLb=GetTTFLabelWrap(effectStr,G_getLS(20,18),CCSizeMake(bannerW - 20 - effectTitleLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	effectValueLb:setColor(G_ColorGreen)
	effectValueLb:setAnchorPoint(ccp(0,1))
	effectValueLb:setPosition(ccp(30 + effectTitleLb:getContentSize().width,posY))
	self.tab1:addChild(effectValueLb)

	posY=posY - effectValueLb:getContentSize().height
	local effectWarning=GetTTFLabel(getlocal("local_war_cityEffectDesc"),G_getLS(20,18))
	effectWarning:setColor(G_ColorRed)
	effectWarning:setAnchorPoint(ccp(0,1))
	effectWarning:setPosition(30,posY-5)
	self.tab1:addChild(effectWarning)

	local function onGoto()
		if(localWarFightVoApi:checkBaseBlock())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4202"),30)
			do return end
		end
		if(localWarMapScene and localWarMapScene.player==nil)then
			local function onConfirm()
				localWarVoApi:showTroopsDialog(self.layerNum+1,1)
			end
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("local_war_cantMove0"),nil,self.layerNum+2,nil,onConfirm)
			do return end
		end
		self:gotoCity()
	end
	local function onView()
		if(localWarFightVoApi:checkBaseBlock())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4202"),30)
			do return end
		end
		self:viewDamage()
	end
	local function onCommand()
		if(localWarFightVoApi:checkBaseBlock())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4202"),30)
			do return end
		end
		if(localWarMapScene and localWarMapScene.player==nil)then
			local function onConfirm()
				localWarVoApi:showTroopsDialog(self.layerNum+1,1)
			end
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("local_war_cantMove0"),nil,self.layerNum+2,nil,onConfirm)
			do return end
		end
		localWarFightVoApi:showCityOrderDialog(self.data.id,self.layerNum + 1)
	end
	local gotoItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onGoto,1,getlocal("activity_heartOfIron_goto"),G_getLS(22,20))
	gotoItem:setScale(0.8)
	local gotoBtn=CCMenu:createWithItem(gotoItem)
	gotoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	local commandItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onCommand,1,getlocal("local_war_command"),G_getLS(22,20))
	local commandBtn=CCMenu:createWithItem(commandItem)
	commandItem:setScale(0.8)
	commandBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	local viewItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onView,1,getlocal("local_war_battleStatus"),G_getLS(22,20))
	viewItem:setScale(0.8)
	local viewBtn=CCMenu:createWithItem(viewItem)
	viewBtn:setTouchPriority(-(self.layerNum-1)*20-4)

	local btnTb={}
	local role=tonumber(allianceVoApi:getSelfAlliance().role)
	if(self.data.cfg.type==2)then
		if(allianceVoApi:getSelfAlliance() and (role==1 or role==2))then
			btnTb={commandBtn,gotoBtn}
		else
			btnTb={gotoBtn}
		end
	else
		if(allianceVoApi:getSelfAlliance() and (role==1 or role==2))then
			btnTb={viewBtn,commandBtn,gotoBtn}
		else
			btnTb={viewBtn,gotoBtn}
		end
	end
	local count=#btnTb
	for i=1,count do
		if(count==3)then
			if(i==1)then
				btnTb[i]:setPosition(ccp(90,40))
			elseif(i==3)then
				btnTb[i]:setPosition(ccp(self.conW - 90,40))
			else
				btnTb[i]:setPosition(ccp(self.conW*i/(count + 1),40))
			end
		else
			btnTb[i]:setPosition(ccp(self.conW*i/(count + 1),40))
		end
		self.tab1:addChild(btnTb[i])
	end
end

function localWarCitySmallDialog:initTab2()
	local bkgSp=G_addSp(self.tab2, ccp(self.conW*0.5, self.conH-100), "localWarNew_landTroopsListBkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
	local bkgSpW=G_getW(bkgSp)
	local bkgSpH=G_getH(bkgSp)
	G_addWrapLb(bkgSp, ccp(5, bkgSpH-17), getlocal("tankAtk"), G_getLS(20,18), 250, {anchorCcp=ccp(0,0.5), lbType="center"})
	G_addWrapLb(bkgSp, ccp(bkgSpW-5, bkgSpH-17), getlocal("fight_content_defende_type"), G_getLS(20,18), 250, {anchorCcp=ccp(1,0.5), lbType="center"})

	local attackerNum=0
	local defenderNum=0
	local sy = bkgSpH-30
	local cellH = 110
	for i=1,5 do
		local lineY=sy - cellH*i
		local numBkg=G_addSp(bkgSp, ccp(self.conW*0.5-5, lineY + cellH*0.5), "localWarNew_landWaitNumBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
		G_addLb(numBkg, G_getC(numBkg), i, 20, {anchorCcp=ccp(0.5,0.5)})
		G_addSp(bkgSp, ccp(bkgSpW*0.25, lineY), "localWarNew_landWaitLineOrange.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
		G_addSp(bkgSp, ccp(bkgSpW*0.75, lineY), "localWarNew_landWaitLineBlue.png", {anchorCcp=ccp(0.5,0.5), childNum=1})

		local attackerStr
		if(self.attackerList[i])then
			attackerStr=self.attackerList[i].allianceName.."\n"..self.attackerList[i].name
			attackerNum=attackerNum + 1
		else
			attackerStr=""
		end
		G_addWrapLb(self.tab2, ccp((self.conW*0.5-200)*0.5, G_getPy(numBkg)+30), attackerStr, G_getLS(20,18), 200, {anchorCcp=ccp(0,0.5), lbType="center", tag=201 + i*10})

		local defenderStr
		if(self.defenderList[i])then
			defenderStr=self.defenderList[i].allianceName.."\n"..self.defenderList[i].name
			defenderNum=defenderNum + 1
		else
			defenderStr=""
		end
		G_addWrapLb(self.tab2, ccp(self.conW-(self.conW*0.5-200)*0.5, G_getPy(numBkg)+30), defenderStr, G_getLS(20,18), 200, {anchorCcp=ccp(1,0.5), lbType="center", tag=202 + i*10})
	end
	
	G_addLb(self.tab2, ccp(self.conW*0.25, 10), attackerNum.."/5", 20, {anchorCcp=ccp(0.5,0.5), tag=203, fColor=attackerNum>4 and G_ColorYellowPro})
	G_addLb(self.tab2, ccp(self.conW*0.75, 10), attackerNum.."/5", 20, {anchorCcp=ccp(0.5,0.5), tag=204, fColor=defenderNum>4 and G_ColorYellowPro})
end

function localWarCitySmallDialog:initTab3()
	local bkgSp=G_addSp(self.tab3, ccp(self.conW*0.5, self.conH-60), "localWarNew_landTroopsListBkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
	local bkgSpW=G_getW(bkgSp)
	local bkgSpH=G_getH(bkgSp)
	G_addWrapLb(bkgSp, ccp(5, bkgSpH-17), getlocal("tankAtk"), G_getLS(20,18), 250, {anchorCcp=ccp(0,0.5), lbType="center"})
	G_addWrapLb(bkgSp, ccp(bkgSpW-5, bkgSpH-17), getlocal("fight_content_defende_type"), G_getLS(20,18), 250, {anchorCcp=ccp(1,0.5), lbType="center"})

	local function callBack(...)
		return self:eventHandlerFighter(...)
	end
	local hd=LuaEventHandler:createHandler(callBack)
	local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bkgSpW,self.conH - 100 - 60),nil)
	tv:setTag(301)
	tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	tv:setMaxDisToBottomOrTop(80)
	tv:setPosition(0,60)
	self.tab3:addChild(tv,1)

	local attackerNum=math.max(0,(#self.attackerList) - 5)
	local defenderNum=math.max(0,(#self.defenderList) - 5)
	G_addLb(self.tab3, ccp(self.conW*0.25, 25), attackerNum, 20, {anchorCcp=ccp(0.5,0.5), tag=303})
	G_addLb(self.tab3, ccp(self.conW*0.75, 25), attackerNum, 20, {anchorCcp=ccp(0.5,0.5), tag=304})
end

function localWarCitySmallDialog:eventHandlerFighter(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return math.max((#self.defenderList) - 5,(#self.attackerList) - 5,0)
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.conW,60)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local bgWidth=self.conW

		G_addSp(cell, ccp(bgWidth*0.25, 0), "localWarNew_landWaitLineOrange.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
		G_addSp(cell, ccp(bgWidth*0.75, 0), "localWarNew_landWaitLineBlue.png", {anchorCcp=ccp(0.5,0.5), childNum=1})

		local fighterIndex=idx + 6
		local fighterBgWidth=(bgWidth - 80)/2
		if(self.attackerList[fighterIndex])then
			G_addWrapLb(cell, ccp((self.conW*0.5-200)*0.5, 25), self.attackerList[fighterIndex].allianceName.."\n"..self.attackerList[fighterIndex].name, G_getLS(20,18), 200, {anchorCcp=ccp(0,0.5), lbType="center"})
		end

		if(self.defenderList[fighterIndex])then
			G_addWrapLb(cell, ccp(self.conW-(self.conW*0.5-200)*0.5, 25), self.defenderList[fighterIndex].allianceName.."\n"..self.defenderList[fighterIndex].name, G_getLS(20,18), 200, {anchorCcp=ccp(1,0.5), lbType="center"})
		end

		G_addLb(cell, ccp(self.conW*0.5, 25), idx+1, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorYellowPro})
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	end
end

function localWarCitySmallDialog:tick()
	if(self.countdownDesc)then
		local timeStr = math.max(localWarFightVoApi:getNextBattleTime() - base.serverTime,0)
		self.countdownDesc:setString(getlocal("local_war_battleCountDown")..timeStr)
	end
	if(self.refreshFlag==true)then
		self:refresh()
		self.refreshFlag=false
	end
end

function localWarCitySmallDialog:gotoCity()
	local canReach=localWarFightVoApi:checkCityCanReach(self.cityID)
	--如果是其他情况不能移动的话就飘字提示
	if(canReach~=0 and canReach~=1)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_moveError"..canReach),30)
		do return end
	--如果是没复活的话就弹提示是否花钱复活
	elseif(canReach==1)then
		local reviveTime=localWarFightVoApi:getPlayer().canMoveTime
		local function reviveCallback()
			local function callback1()
				localWarMapScene:userMove()
			end
			localWarFightVoApi:move(self.cityID,callback1)
			self:close()
		end
		localWarVoApi:showRepairDialog(reviveTime,self.layerNum+1,reviveCallback)
	else
		if(base.serverTime<localWarFightVoApi:getPlayer().arriveTime + 5)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarteam_moveWait"),30)
			do return end
		end
		local function callback()
			localWarMapScene:userMove()
		end
		localWarFightVoApi:move(self.cityID,callback)
		self:close()
	end
end

function localWarCitySmallDialog:viewDamage()
	local function hideDamage()
		if(self.damageLayer)then
			self.damageLayer:removeFromParentAndCleanup(true)
			self.damageLayer=nil
		end
	end
	if(self.damageLayer)then
		hideDamage()
		do return end
	end
	local layerNum=self.layerNum + 1
	self.damageLayer=CCLayer:create()
	self.dialogLayer:addChild(self.damageLayer,5)
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),hideDamage)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
	self.damageLayer:addChild(touchDialogBg)

	local sdw, sdh = 540,600
	local damageDialog = G_addScale9Sp(self.damageLayer, ccp(G_SW * 0.5, G_SH * 0.5), "newUI_bkg2.png", CCRect(268, 50, 1, 1), CCSizeMake(sdw, sdh), {anchorCcp = ccp(0.5,0.5), zorder = 2})

    local closeBtnItem=GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",hideDamage)
    closeBtnItem:setPosition(sdw-30,sdh-23)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5)) 
    local closeBtn=CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    closeBtn:setPosition(0,0)
    damageDialog:addChild(closeBtn)

    local titleLb = G_addWrapLb(damageDialog, ccp(sdw * 0.5,sdh-25), getlocal("local_war_battleStatus"), G_getLS(20, 18), 200, {anchorCcp = ccp(0.5,0.5), lbType="center"}) 

    local titleBkg = G_addScale9Sp(damageDialog, ccp(sdw*0.5, sdh-50), "localWarNew_officeTitleBkg3.png", CCRect(20, 20, 1, 1), CCSizeMake(sdw-20,40), {anchorCcp=ccp(0.5,1), childNum=1})
	G_addWrapLb(titleBkg, ccp(88,20), getlocal("rank"), G_getLS(20,18), 100, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
	G_addWrapLb(titleBkg, ccp(sdw*0.5,20), getlocal("alliance_list_scene_name"), G_getLS(20,18), 100, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
	G_addWrapLb(titleBkg, ccp(420,20), getlocal("BossBattle_damagePoint"), G_getLS(20,18), 100, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

	local tmpList=localWarFightVoApi:getCityDamageList(self.cityID)
	local damageList={}
	for k,v in pairs(tmpList) do
		local id=tonumber(k)
		local name
		if(localWarFightVoApi:getDefenderAlliance() and localWarFightVoApi:getDefenderAlliance().id==id)then
			name=localWarFightVoApi:getDefenderAlliance().name
		else
			for key,allianceVo in pairs(localWarFightVoApi:getAllianceList()) do
				if(allianceVo.id==id)then
					name=allianceVo.name
					break
				end
			end
		end
		table.insert(damageList,{id=id,damage=v,name=name})
	end
	local function sortFunc(a,b)
		if(a.damage==b.damage)then
			if(localWarFightVoApi:getDefenderAlliance() and localWarFightVoApi:getDefenderAlliance().id==a.id)then
				return false
			else
				for k,v in pairs(localWarFightVoApi:getAllianceList()) do
					if(v.id==a.id)then
						return true
					end
					if(v.id==b.id)then
						return false
					end
				end
				return a.id<b.id
			end
		else
			return a.damage>b.damage
		end
	end
	table.sort(damageList,sortFunc)
	local sy = sdh - 100
	for k,v in pairs(damageList) do
		sy = sy-(k-1)*105
		local idx = k-1
		local widthSpace = 90
    	local height = 50
    	local capInSet = CCRect(40, 40, 10, 10);
        local capInSetNew=CCRect(20, 20, 10, 10)
    	local function cellClick1(hd,fn,idx)
        end
        if idx==0 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg1.png",capInSetNew,cellClick1)
        elseif idx==1 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg2.png",capInSetNew,cellClick1)
        elseif idx==2 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg3.png",capInSetNew,cellClick1)
        else
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg.png",capInSet,cellClick1)
        end
        backSprie:setContentSize(CCSizeMake(521, 100))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setPosition(8, sy)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        damageDialog:addChild(backSprie,1)

        local rankLabel=GetTTFLabel(idx+1,G_t6)
        rankLabel:setPosition(68,height)
        damageDialog:addChild(rankLabel,2)
        
        local rankSp
        if idx+1==1 then
            rankSp=CCSprite:createWithSpriteFrameName("top1.png")
        elseif idx+1==2 then
            rankSp=CCSprite:createWithSpriteFrameName("top2.png")
        elseif idx+1==3 then
            rankSp=CCSprite:createWithSpriteFrameName("top3.png")
        end
        if rankSp then
            rankSp:setAnchorPoint(ccp(0.5, 0.5))
            rankSp:setPosition(ccp(100,height))
            backSprie:addChild(rankSp,3)
            rankLabel:setVisible(false)
        end

        local powerLabel=GetTTFLabel(v.name,G_t6)
        powerLabel:setPosition(sdw*0.5,height)
        backSprie:addChild(powerLabel,2)

        local valueLabel=GetTTFLabel(v.damage,G_t6)
        valueLabel:setPosition(420,height)
        backSprie:addChild(valueLabel,2)
        valueLabel:setColor(G_ColorBlue)
	end
	local descLb=GetTTFLabelWrap(getlocal("local_war_damageListDesc"),20,CCSizeMake(sdw - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	descLb:setColor(G_ColorRed)
	descLb:setPosition(ccp(sdw/2,50))
	damageDialog:addChild(descLb)
end

function localWarCitySmallDialog:dealEvent(event,data)
	if(data.type=="over")then
		self.refreshFlag=false
		self:close()
	elseif(data.type=="player")then
		local cityID=self.data.id
		for k,v in pairs(data.data) do
			if(v.cityID==cityID or v.battleCity==cityID or v.lastCityID==cityID)then
				self.refreshFlag=true
				break
			end
		end
	elseif(data.type=="city")then
		for k,cityVo in pairs(data.data) do
			if(cityVo.id==self.cityID)then
				self.refreshFlag=true
				break
			end
		end
	end
end

function localWarCitySmallDialog:refresh()
	self.defenderList=localWarFightVoApi:getDefendersInCity(self.cityID)
	self.attackerList=localWarFightVoApi:getAttackersInCity(self.cityID)
	if(self.hpProgress)then
		self.hpProgress:setScaleX(math.max(0, math.min(1, self.data:getHp()/self.data:getMaxHp())))
	end
	if(self.hpLb)then
		self.hpLb:setString(self.data:getHp().."/"..self.data:getMaxHp())
	end
	local status
	if(self.data.allianceID==0)then
		status=2
	elseif(#self.attackerList>0)then
		status=1
	else
		status=3
	end
	local statusLb=tolua.cast(self.tab1:getChildByTag(101),"CCLabelTTF")
	if(statusLb)then
		statusLb:setString(getlocal("local_war_cityStatus"..status))
	end
	if(status==1)then
		for k,v in pairs(self.statusIconList[1]) do
			v:setVisible(true)
		end
		for k,v in pairs(self.statusIconList[2]) do
			v:setVisible(false)
		end
	else
		for k,v in pairs(self.statusIconList[1]) do
			v:setVisible(false)
		end
		for k,v in pairs(self.statusIconList[2]) do
			v:setVisible(true)
		end
	end
	local ownerLb=tolua.cast(self.tab1:getChildByTag(103),"CCLabelTTF")
	if(ownerLb)then
		local allianceName=""
		if(self.data.allianceID==0 or self.data.allianceID==nil)then
			allianceName=getlocal("alliance_info_content")
		else
			if(localWarFightVoApi:getDefenderAlliance() and localWarFightVoApi:getDefenderAlliance().id==self.data.allianceID)then
				allianceName=localWarFightVoApi:getDefenderAlliance().name
			else
				for k,v in pairs(localWarFightVoApi:getAllianceList()) do
					if(v.id==self.data.allianceID)then
						allianceName=v.name
						break
					end
				end
			end
		end
		ownerLb:setString(getlocal("local_war_belongTo")..": "..allianceName)
	end
	if(self.tab2)then
		local attackerNum=0
		local defenderNum=0
		for i=1,5 do
			local attackerName=tolua.cast(self.tab2:getChildByTag(201 + i*10),"CCLabelTTF")
			if(attackerName)then
				local attackerStr
				if(self.attackerList[i])then
					attackerStr=self.attackerList[i].allianceName.."\n"..self.attackerList[i].name
					attackerNum=attackerNum + 1
				else
					attackerStr=""
				end
				attackerName:setString(attackerStr)
			end
			local defenderName=tolua.cast(self.tab2:getChildByTag(202 + i*10),"CCLabelTTF")
			if(defenderName)then
				local defenderStr
				if(self.defenderList[i])then
					defenderStr=self.defenderList[i].allianceName.."\n"..self.defenderList[i].name
					defenderNum=defenderNum + 1
				else
					defenderStr=""
				end
				defenderName:setString(defenderStr)
			end
		end
		local attackerNumLb=tolua.cast(self.tab2:getChildByTag(203),"CCLabelTTF")
		if(attackerNumLb)then
			attackerNumLb:setString(attackerNum.."/5")
			if(attackerNum>4)then
				attackerNumLb:setColor(G_ColorYellowPro)
			else
				attackerNumLb:setColor(G_ColorWhite)
			end
		end
		local defenderNumLb=tolua.cast(self.tab2:getChildByTag(204),"CCLabelTTF")
		if(defenderNumLb)then
			defenderNumLb:setString(defenderNum.."/5")
			if(defenderNum>4)then
				defenderNumLb:setColor(G_ColorYellowPro)
			else
				defenderNumLb:setColor(G_ColorWhite)
			end
		end
	end
	if(self.tab3)then
		local tv=tolua.cast(self.tab3:getChildByTag(301),"LuaCCTableView")
		if(tv)then
			tv:reloadData()
		end
		local attackerNum=math.max(0,(#self.attackerList) - 5)
		local defenderNum=math.max(0,(#self.defenderList) - 5)
		local attackerNumLb=tolua.cast(self.tab3:getChildByTag(303),"CCLabelTTF")
		if(attackerNumLb)then
			attackerNumLb:setString(attackerNum)
		end
		local defenderNumLb=tolua.cast(self.tab3:getChildByTag(304),"CCLabelTTF")
		if(defenderNumLb)then
			defenderNumLb:setString(defenderNum)
		end
	end
end

function localWarCitySmallDialog:dispose()
	self.refreshFlag=false
	self.data=nil
	localWarFightVoApi.cityDialog=nil
	base:removeFromNeedRefresh(self)
	eventDispatcher:removeEventListener("localWar.battle",self.eventListener)
	-- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ship/newTankImage/t20newImage.plist")
end