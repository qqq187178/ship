require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar2/allianceWar2MapDialog"
require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar2/allianceWar2CityRankDialog"
require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar2/allianceWar2BidDialog"
-- require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar2/war2RecordDialog"
require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar2/allianceWar2Dialog"
require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"

allianceWar2OverviewDialog=commonDialog:new()

function allianceWar2OverviewDialog:new(layerNum)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.layerNum=layerNum
	self.mapList=nil
	self.dialogList=nil
	self.mapLayer=nil
	self.curMapDialog=nil
	self.selectedCityID=nil
	self.selectedCityData=nil
	self.countdown=nil
	self.status={-1,-1,-1,-1}
	self.cdSpTab={}
	self.lastNumSpTab={}
	self.battleEnd=false
	self.expiredTime=0
	self.callNum=0
	self.cityStatus={-1,-1,-1,-1}
	
	--local time1 = G_getCurDeviceMillTime()

	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("allianceWar/warMap.plist")
	-- spriteController:addPlist("public/allianceWar2/allianceWar2.plist")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("serverWar/serverWar2.plist")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWar2.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWarImage.plist")
    -- 建筑图标
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("serverWar/serverWarBuilding.plist")


	G_ap("public/allianceWarNew/allianceWarNew")

	return nc
end

function allianceWar2OverviewDialog:doUserHandler()
	local function callback(result)
		print("doUserHandler result",result)
		if(result)then
			local cityID=1
			if allianceWar2VoApi.targetCity then
				cityID=allianceWar2VoApi.targetCity
			end
			local function callback1(resultcityID,result1)
				if(result1)then
					self.selectedCityID=resultcityID
					self.selectedCityData=allianceWar2VoApi:getCityDataByID(resultcityID)
                    if self and self.bgLayer then
					    self:initWithData()
                    end
				end
			end
			allianceWar2VoApi:requestCityInfo(cityID,callback1)
		end
	end
	print("doUserHandler requestAllianceWarInfo")
	allianceWar2VoApi:requestAllianceWarInfo(callback)

	G_AllianceWarDialogTb["allianceWar2OverviewDialog"]=self
end

function allianceWar2OverviewDialog:initWithData()
	self.battleEnd=allianceWar2VoApi:getIsEnd()
	self:initPage()
	self:initBtn()
	self:resize()
	if(allianceWar2VoApi.targetState>0)then
		self:showCityInfo(allianceWar2VoApi.targetCity)
	else
		self:showCityInfo(1)
	end
	self:initTableView1()
end

function allianceWar2OverviewDialog:initTableView()
	if self.panelLineBg then
		self.panelLineBg:setOpacity(0)
	end
end

function allianceWar2OverviewDialog:initTableView1()
    local function callBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH-580),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,135))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    self:resetForbidLayer()
end

function allianceWar2OverviewDialog:resetForbidLayer()
    if self and self.topforbidSp and self.bottomforbidSp then
        self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-100))
        self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,100))
        self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,135))
    	self.bottomforbidSp:setTouchPriority(-(self.layerNum-1)*20-6)
    end
end

function allianceWar2OverviewDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return 1
	elseif fn=="tableCellSizeForIndex" then
	   	self.cellHight = 500
		return  CCSizeMake(G_SW,self.cellHight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local statusStr=""
		local descStr=""
		local cityName=""
		local selectedCityID=self.selectedCityID
		local selectedCityData=self.selectedCityData
		local status=allianceWar2VoApi:getStatus(selectedCityID)
		local isShowVS=false
		local allianceName1=getlocal("fight_content_null")
		local allianceName2=getlocal("fight_content_null")
		local cityCfg=allianceWar2VoApi:getCityCfgByID(selectedCityID)
		if cityCfg and cityCfg.name then
			cityName=getlocal(cityCfg.name)
		end

		local isNoBody = false
        if status==0 or status==50 then
            statusStr=getlocal("allianceWar2_wait_signup")
            descStr=getlocal("allianceWar2_signup_start")
		elseif status==40 then
			statusStr=getlocal("local_war_occupied_time")
			if selectedCityData and selectedCityData.ownerName then
				descStr=selectedCityData.ownerName
			else
				isNoBody = true
				descStr=getlocal("allianceWar2_no_occupied")
			end
		elseif status>=10 and status<20 then
			statusStr=getlocal("allianceWar2_signup_time")
			if allianceWar2VoApi.targetCity and allianceWar2VoApi.targetCity==selectedCityID then
				descStr=getlocal("allianceWar2_signup_end_wait",{cityName})
			else
				descStr=getlocal("allianceWar2_signup_cdTime")
			end
		elseif status>=20 and status<40 then
			if status>=20 and status<30 then
				statusStr=getlocal("allianceWar2_battle_prepare")
			else
				statusStr=getlocal("serverwarteam_battleing")
			end
			-- print("selectedCityData.allianceName1",selectedCityData.allianceName1)
			-- print("selectedCityData.allianceName2",selectedCityData.allianceName2)
			if selectedCityData and (selectedCityData.allianceName1 or selectedCityData.allianceName2) then
				if selectedCityData.allianceName1 then
					allianceName1=selectedCityData.allianceName1
				end
				if selectedCityData.allianceName2 then
					allianceName2=selectedCityData.allianceName2
				end
				descStr=getlocal("allianceWar2_vs",{allianceName1,allianceName2})
				isShowVS=true
			else
				descStr=getlocal("allianceWar2_battle_no_body")
			end
		end

		local cellWidth=640
		local posy=self.cellHight-36
		local statusLb=GetTTFLabelWrap(statusStr,20,CCSizeMake(175,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		statusLb:setAnchorPoint(ccp(0,0.5))
		statusLb:setPosition(5,posy)
		statusLb:setColor(G_ColorBlue)
		cell:addChild(statusLb,2)

		local cdTime=0
		if self.countdown and self.countdown>0 then
			cdTime=self.countdown
		end
		-- print("cdTime",cdTime)
		local hours=math.floor(cdTime/3600)
		local minutes=math.floor((cdTime%3600)/60)
		local seconds=cdTime%60
		local numTab={math.floor(hours/10),hours%10,math.floor(minutes/10),minutes%10,math.floor(seconds/10),seconds%10}
		self.cdSpTab={}

		
		self.cdTimeLabel = GetTTFLabel(GetTimeStrForFleetSlot(cdTime),G_t11)
		if isNoBody==true then
			local bkgSp = G_addSp(cell, ccp(0, self.cellHight), "allianceWarNew_infoBg2.png", {anchorCcp=ccp(0,1), childNum=0})
			local lineSp = G_addSp(bkgSp, ccp(200, G_getH(bkgSp)-160), "allianceWarNew_infoBg2_line.png", {anchorCcp=ccp(0,0), childNum=0})
			local lbSp = G_addSp(lineSp, ccp(G_getW(lineSp)+20, G_getH(lineSp)+10), "allianceWarNew_infoBg2_lbBkg.png", {anchorCcp=ccp(1,1), childNum=0})
			G_addSp(bkgSp, ccp(2, G_getH(bkgSp)-20), "allianceWarNew_stateBg.png", {anchorCcp=ccp(0,1), childNum=0})

			statusLb:setColor(G_ColorWhite)
			statusLb:setPosition(35, posy+5)
			statusLb:setString(descStr)
			self.cdTimeLabel:setPosition(G_getC(lbSp))
			self.cdTimeLabel:setAnchorPoint(ccp(0.5,0.5))
			lbSp:addChild(self.cdTimeLabel,2)

			local pic = allianceWar2VoApi:getCityCfgListByArea(1)[selectedCityID].icon
			G_addSp(bkgSp, ccp(130, G_getH(bkgSp)-136), pic, {anchorCcp=ccp(0.5,0.5), childNum=0})
		else
			G_addSp(cell, ccp(0, self.cellHight), "allianceWarNew_infoBg.png", {anchorCcp=ccp(0,1), childNum=0})
			self.cdTimeLabel:setPosition(ccp(cellWidth/2,posy+2))
			cell:addChild(self.cdTimeLabel,2)
		end

		posy=posy-90
		if isShowVS==true then

			local nameFontSize = 30
			if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="ja" then
				nameFontSize = 27
			end

			local allianceNameLb1=GetTTFLabelWrap(allianceName1,G_t8,CCSizeMake(220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			allianceNameLb1:setPosition(ccp(120,posy))
			cell:addChild(allianceNameLb1,1)

			local allianceNameLb2=GetTTFLabelWrap(allianceName2,G_t10,CCSizeMake(220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			allianceNameLb2:setPosition(ccp(cellWidth-130,posy))
			cell:addChild(allianceNameLb2,1)

			G_addSp(cell, ccp(cellWidth/2,posy), "allianceWarNew_vs.png", {anchorCcp=ccp(0.5,0.5), childNum=0})
		elseif isNoBody==false then
			local descLb=GetTTFLabelWrap(descStr,G_getLS(22,20),CCSizeMake(cellWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			descLb:setColor(G_ColorOrange)
			descLb:setPosition(cellWidth/2,posy)
			cell:addChild(descLb,1)
		end

	    posy=posy-70
	    local cellBkg = G_addScale9Sp(cell, ccp(10,posy), "allianceWarNew_cellBkg1.png", CCRect(14,14,1,1), CCSizeMake(G_SW-20,160), {anchorCcp=ccp(0,1), chilNum=1} )
	    local titleBkg=G_addSp(cellBkg, ccp(0, G_getH(cellBkg)), "allianceWarNew_cellTitleBkg1.png", {anchorCcp=ccp(0,1)})
	    G_addWrapLb(titleBkg,ccp(10,G_getH(titleBkg)*0.5), getlocal("allianceWar2_reward1_title",{cityName}), 20, G_SW-20, {anchorCcp=ccp(0, 0.5)})
		
		local spacew=110
		local reward1Cfg
		if cityCfg and cityCfg.type and allianceWar2Cfg["reward"..cityCfg.type] and allianceWar2Cfg["reward"..cityCfg.type].reward then
			reward1Cfg=allianceWar2Cfg["reward"..cityCfg.type].reward
		end
		if reward1Cfg then
			posy=posy-100
			local awardTb1=FormatItem(reward1Cfg,nil,true)
			local num1=SizeOfTable(awardTb1)
			for k,v in pairs(awardTb1) do
				local px,py=cellWidth/2-spacew*(num1-1)/2+(k-1)*spacew,posy
				local icon=G_getItemIcon(v,90,true,self.layerNum+1,nil,self.tv,nil,nil,nil,false,90)
				icon:setPosition(ccp(px,py))
				icon:setTouchPriority(-(self.layerNum-1)*20-4)
				cell:addChild(icon,1)
				if v and v.num and v.num>0 then
					local posX = 0
					local posY = 0
					local scale = 0.18
					if v.type=="p" and v.id~=nil and v.id>=446 and v.id<=450 then
						posX = - 3
						posY = -4
						scale = 0.21
					end
					local numLb=GetBMLabel("*"..v.num,G_FontAlliance)
					numLb:setScale(scale)
					numLb:setAnchorPoint(ccp(1,0))
					numLb:setPosition(ccp(icon:getContentSize().width-5+posX,5+posY))
					icon:addChild(numLb,1)
				else
					-- 产量200%
					if v.id==975 then
						local numLb=GetBMLabel("+200%",G_FontAlliance)
						numLb:setScale(0.18)
						numLb:setAnchorPoint(ccp(1,0))
						numLb:setPosition(ccp(icon:getContentSize().width-5,5))
						icon:addChild(numLb,1)
					-- 产量100%
					elseif v.id==976 then
						local numLb=GetBMLabel("+100%",G_FontAlliance)
						numLb:setScale(0.18)
						numLb:setAnchorPoint(ccp(1,0))
						numLb:setPosition(ccp(icon:getContentSize().width-5,5))
						icon:addChild(numLb,1)
						-- 产量50%
					elseif v.id==978 then
						local numLb=GetBMLabel("+50%",G_FontAlliance)
						numLb:setScale(0.18)
						numLb:setAnchorPoint(ccp(1,0))
						numLb:setPosition(ccp(icon:getContentSize().width-5,5))
						icon:addChild(numLb,1)
					end
				end
			end
		end

		posy=posy-68
		local cellBkg = G_addScale9Sp(cell, ccp(10,posy), "allianceWarNew_cellBkg2.png", CCRect(14,14,1,1), CCSizeMake(G_SW-20,160), {anchorCcp=ccp(0,1), chilNum=0} )
	    local titleBkg=G_addSp(cellBkg, ccp(0, G_getH(cellBkg)), "allianceWarNew_cellTitleBkg2.png", {anchorCcp=ccp(0,1)})
	    G_addWrapLb(titleBkg,ccp(10,G_getH(titleBkg)*0.5), getlocal("allianceWar2_reward2_title",{cityName}), 20, G_SW-20, {anchorCcp=ccp(0, 0.5)})


		local reward2Cfg
		if cityCfg and cityCfg.type and allianceWar2Cfg["activeReward"..cityCfg.type] and allianceWar2Cfg["reward"..cityCfg.type].reward then
			reward2Cfg=allianceWar2Cfg["activeReward"..cityCfg.type].reward
		end
		if reward2Cfg then
			posy=posy-110
			local awardTb2=FormatItem(reward2Cfg,nil,true)
			local num2=SizeOfTable(awardTb2)
			local totalH2 = math.max(G_SW, num2*spacew+30)
			local px,py=totalH2/2-spacew*(num2-1)/2,posy

			G_addRewardListTableView(cellBkg,CCSizeMake(G_getW(cellBkg)-20,G_getH(cellBkg)-20),ccp(10,-10),self.layerNum,awardTb2,{isShowFDJ=true,isShowNum=true,cellWidth=100,itemSpace=10})

			-- for k,v in pairs(awardTb2) do
			-- 	local px,py=cellWidth/2-spacew*(num2-1)/2+(k-1)*spacew,posy
			-- 	local icon=G_getItemIcon(v,90,true,self.layerNum+1,nil,self.tv,nil,nil,nil,false,90)
			-- 	icon:setPosition(ccp(px,py))
			-- 	icon:setTouchPriority(-(self.layerNum-1)*20-4)
			-- 	cell:addChild(icon,1)
			-- 	if v and v.num and v.num>0 then
			-- 		local posX = 0
			-- 		local posY = 0
			-- 		local scale = 0.18
			-- 		if v.type=="p" and v.id~=nil and v.id>=446 and v.id<=450 then
			-- 			posX = - 3
			-- 			posY = -4
			-- 			scale = 0.21
			-- 		end
			-- 		local numLb=GetBMLabel("*"..v.num,G_FontAlliance)
			-- 		numLb:setScale(scale)
			-- 		numLb:setAnchorPoint(ccp(1,0))
			-- 		numLb:setPosition(ccp(icon:getContentSize().width-5+posX,5+posY))
			-- 		icon:addChild(numLb,1)
			-- 	end
			-- end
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

--点击城市，显示城市信息，如果数据过期或者没有数据，就从后台拉数据，否则就显示缓存在内存中的数据
function allianceWar2OverviewDialog:showCityInfo(cityID)
	if cityID==nil then
		do return end
	end
	local cityData=allianceWar2VoApi:getCityDataByID(cityID)
	--数据缓存180秒
	-- print("cityID",cityID)
	if self.callBackNum==nil then
		self.callBackNum=0
	end
	-- if(cityData and base.serverTime-cityData.updateTime<180)then
	if(cityData and base.serverTime-allianceWar2VoApi:getCityUpdateTime()<180)then
		self.selectedCityID=cityID
		self.selectedCityData=cityData
		self:initTick()
		self:refresh()
		self.curMapDialog:showSelectedEffect(cityID)
	elseif self.callBackNum<5 then
		local function callback(resultcityID,result)
			if(result)then
				-- local function callback1(resultcityID1,result1)
				-- 	if(result1)then
                        if self and self.bgLayer then
                            self.selectedCityID=resultcityID
                            self.selectedCityData=allianceWar2VoApi:getCityDataByID(resultcityID)
                            self:initTick()
                            self:refresh()
                            self.curMapDialog:showSelectedEffect(resultcityID)
                            self.callBackNum=0
                        end
				-- 	end
				-- end
				-- local cityIndex1=2
				-- allianceWar2VoApi:requestCityInfo(cityIndex1,callback1)
			end
		end
		-- local cityIndex=1
		allianceWar2VoApi:requestCityInfo(cityID,callback)
		self.callBackNum=self.callBackNum+1
	end
end

function allianceWar2OverviewDialog:initPage()
    if self.bgLayer==nil then
        do return end
    end
	local mapDialog=allianceWar2MapDialog:new(self,1)
	local layer=mapDialog:init(self.layerNum)
	self.bgLayer:addChild(layer,1)
	layer:setPosition(ccp(30,G_VisibleSizeHeight-85-10-500))

	self.curMapDialog=mapDialog
	local page=1
	local isShowBg=false
	local isShowPageBtn=true
	local posY=G_VisibleSizeHeight-85-10-250
end

function allianceWar2OverviewDialog:initBtn()
    if self.bgLayer==nil then
        do return end
    end
	local fontSize = G_getLS(22, 20)
	local function clickDetaiBtn()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.selectedCityData and self.selectedCityData.id then
        	local cityID=self.selectedCityData.id
        	if allianceWar2Cfg.city and allianceWar2Cfg.city[cityID] and allianceWar2Cfg.city[cityID].type then
        		local cType=allianceWar2Cfg.city[cityID].type
        		allianceWar2VoApi:showDetailDialog(self.layerNum+1,self.selectedCityData,cType)
        	end
        end
	end

	local detailItem = GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",clickDetaiBtn,nil,getlocal("playerInfo"),fontSize,518)
	detailItem:setAnchorPoint(ccp(0,0))
	local detailBtn = CCMenu:createWithItem(detailItem);
	detailBtn:setAnchorPoint(ccp(0,0))
   	detailBtn:setPosition(ccp(60,28))
	detailBtn:setTouchPriority(-(self.layerNum-1)*20-8);
	self.bgLayer:addChild(detailBtn,3);

	local function onEnter()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:enterBattle()
	end
	-- 参战
	self.enterItem = GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onEnter,nil,getlocal("allianceWar_enterBattle"),fontSize,518)
	self.enterItem:setAnchorPoint(ccp(1,0))
	self.enterBtn = CCMenu:createWithItem(self.enterItem);
	self.enterBtn:setAnchorPoint(ccp(1,0))
	self.enterBtn:setTouchPriority(-(self.layerNum-1)*20-8);
	self.enterBtn:setPosition(ccp(self.bgLayer:getContentSize().width-60,28))
	self.bgLayer:addChild(self.enterBtn,3);
	self.enterItem:setVisible(false)
	self.enterItem:setEnabled(false)

	local function onSign()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:bidForCity()
	end
	-- 报名
	self.signItem = GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onSign,nil,getlocal("allianceWar_sign"),fontSize,518)
	self.signItem:setAnchorPoint(ccp(1,0))
	self.signBtn = CCMenu:createWithItem(self.signItem);
	self.signBtn:setAnchorPoint(ccp(1,0))
	self.signBtn:setTouchPriority(-(self.layerNum-1)*20-8);
	self.signBtn:setPosition(ccp(self.bgLayer:getContentSize().width-60,28))
	self.bgLayer:addChild(self.signBtn,3);
	self.signItem:setVisible(false)
	self.signItem:setEnabled(false)

	local function onReport()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        allianceWar2VoApi:showRecordDialog(self.layerNum+1)
	end
	-- 战报
	self.reportItem = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onReport,nil,getlocal("allianceWar_battleReport"),fontSize,518)
	self.reportItem:setAnchorPoint(ccp(1,0))
	self.reportBtn = CCMenu:createWithItem(self.reportItem);
	self.reportBtn:setAnchorPoint(ccp(1,0))
	self.reportBtn:setTouchPriority(-(self.layerNum-1)*20-8);
	self.reportBtn:setPosition(ccp(self.bgLayer:getContentSize().width-60,28))
	self.bgLayer:addChild(self.reportBtn,3);
	self.reportItem:setVisible(false)
	self.reportItem:setEnabled(false)

	self:refresh()


	local dataKey="allianceWar2@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	local function showInfo()
		PlayEffect(audioCfg.mouseClick)
		local tabStr={};
		local tabColor ={nil,nil,nil,nil,nil,nil,nil,nil,nil};
		local td=smallDialog:new()
		local timeStr1=allianceWar2VoApi:formatTimeStrByTb(allianceWar2VoApi.signUpTime.start)
		local timeStr2=allianceWar2VoApi:formatTimeStrByTb(allianceWar2VoApi.signUpTime.finish)
		tabStr = {"\n",getlocal("allianceWar2_tip_desc4",{allianceWar2Cfg.winPointMax}),"\n",getlocal("allianceWar2_tip_desc3"),"\n",getlocal("allianceWar2_tip_desc2",{allianceWar2Cfg.tankeTransRate}),"\n",getlocal("allianceWar2_tip_desc1",{timeStr1,timeStr2}),"\n"}
		local fontSize = 25
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			fontSize = 22
			if G_isIOS()==false then
				fontSize = fontSize - 2
			end
		end
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5,tabColor)
		sceneGame:addChild(dialog,self.layerNum+1)
		
		local boolData=CCUserDefault:sharedUserDefault():getBoolForKey(dataKey)
		if boolData==nil or boolData==false  then
			CCUserDefault:sharedUserDefault():setBoolForKey(dataKey,true)
			CCUserDefault:sharedUserDefault():flush()
			G_removeFlicker(self.infoItem)
		end
	end
	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
	infoItem:setAnchorPoint(ccp(1,1))
	local infoBtn = CCMenu:createWithItem(infoItem);
	infoBtn:setAnchorPoint(ccp(1,1))
	infoBtn:setPosition(ccp(self.bgLayer:getContentSize().width-20,G_VisibleSizeHeight-100))
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	-- countDownBg:addChild(infoBtn)
	self.bgLayer:addChild(infoBtn,5)
	self.infoItem=infoItem

	local boolData=CCUserDefault:sharedUserDefault():getBoolForKey(dataKey)
	if boolData==nil or boolData==false then
		G_addFlicker(infoItem,2,2)
	end

	
end

function allianceWar2OverviewDialog:resize()
	self.panelLineBg:setPositionY(G_VisibleSizeHeight/2-35)
	self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight-105))

end

function allianceWar2OverviewDialog:initTick()
	-- base:removeFromNeedRefresh(self)
	self.countdown=nil
	local status=allianceWar2VoApi:getStatus(self.selectedCityID)
	-- print("status",status)
	local endTime
	local zeroTime=G_getWeeTs(base.serverTime)
	if(status<10 or status>=40)then
		local isInOccupy,et=allianceWar2VoApi:getIsInOccupy(self.selectedCityID)
		-- print("isInOccupy,et",isInOccupy,et)
		if isInOccupy==true and et and et>0 then
			endTime=et
		else
			local signUpTime=G_getWeeTs(base.serverTime)+allianceWar2VoApi.signUpTime.start[1]*3600+allianceWar2VoApi.signUpTime.start[2]*60
			if allianceWar2VoApi:isOpenBattle()==true then
				if status==40 then
					endTime=signUpTime+86400*2
				else
					endTime=signUpTime
				end
			else
				endTime=signUpTime+86400
			end
		end
	elseif(status<20)then
		endTime=zeroTime+allianceWar2VoApi.signUpTime.finish[1]*3600+allianceWar2VoApi.signUpTime.finish[2]*60
	elseif(status<30)then
		local cityCfg=allianceWar2VoApi.startWarTime[self.selectedCityID]
		local tmpTime=zeroTime+cityCfg[1]*3600+cityCfg[2]*60
		if(status==20)then
		-- 	endTime=tmpTime-allianceWar2Cfg.prepareTime
		-- elseif(status==21)then
			endTime=tmpTime
		end
	elseif(status<40)then
		local cityCfg=allianceWar2VoApi.startWarTime[self.selectedCityID]
		local tmpTime=zeroTime+cityCfg[1]*3600+cityCfg[2]*60+allianceWar2Cfg.maxBattleTime
		endTime=tmpTime
	end
	-- print("endTime~~~~~~1",endTime)
	if(endTime)then
		self.countdown=endTime-base.serverTime
		if self.countdown<=0 then
			self.countdown=0
		end
		-- base:addNeedRefresh(self)
		-- print("self.countdown~~~~~~1",self.countdown)
	end
	if self.selectedCityID and self.status and self.status[self.selectedCityID]==-1 then
		self.status[self.selectedCityID]=status
	end
	if self.selectedCityID and self.cityStatus and self.cityStatus[self.selectedCityID]==-1 then
		self.cityStatus[self.selectedCityID]=status
	end
end

function allianceWar2OverviewDialog:tick()
	if allianceWar2VoApi.signUpTime==nil then
		do return end
	end
	local endTime
	local zeroTime=G_getWeeTs(base.serverTime)
	local status=allianceWar2VoApi:getStatus(self.selectedCityID)
	-- print("status",status)
	if self.selectedCityID and self.status and self.status[self.selectedCityID]>=0 and self.status[self.selectedCityID]~=status then
		self.status[self.selectedCityID]=status
		self:refreshCity(isUpdate)
	end
	if(status<10 or status>=40)then
		-- if(allianceVoApi:getSelfAlliance().alliancewar and allianceVoApi:getSelfAlliance().alliancewar.own_at)then
		-- 	local ownTime=tonumber(allianceVoApi:getSelfAlliance().alliancewar.own_at)
		-- 	if(ownTime)then
		-- 		endTime=ownTime+24*3600
		-- 	end
		-- end
		-- print("allianceWar2VoApi.signUpTime",allianceWar2VoApi.signUpTime)
		local isInOccupy,et=allianceWar2VoApi:getIsInOccupy(self.selectedCityID)
		-- print("isInOccupy,et",isInOccupy,et)
		if isInOccupy==true and et and et>0 then
			endTime=et
		else
			local signUpTime=G_getWeeTs(base.serverTime)+allianceWar2VoApi.signUpTime.start[1]*3600+allianceWar2VoApi.signUpTime.start[2]*60
			if allianceWar2VoApi:isOpenBattle()==true then
				if status==40 then
					endTime=signUpTime+86400*2
				else
					endTime=signUpTime
				end
			else
				endTime=signUpTime+86400
			end
		end
	elseif(status<20)then
		endTime=zeroTime+allianceWar2VoApi.signUpTime.finish[1]*3600+allianceWar2VoApi.signUpTime.finish[2]*60
	elseif(status<30)then
		local cityCfg=allianceWar2VoApi.startWarTime[self.selectedCityID]
		local tmpTime=zeroTime+cityCfg[1]*3600+cityCfg[2]*60
		if(status==20)then
		-- 	endTime=tmpTime-allianceWar2Cfg.prepareTime
		-- elseif(status==21)then
			endTime=tmpTime
		end
	elseif(status<40)then
		local cityCfg=allianceWar2VoApi.startWarTime[self.selectedCityID]
		local tmpTime=zeroTime+cityCfg[1]*3600+cityCfg[2]*60+allianceWar2Cfg.maxBattleTime
		endTime=tmpTime
	end
	-- print("endTime~~~~~~2",endTime)
	-- print("base.serverTime",base.serverTime)
	if(endTime)then
		self.countdown=endTime-base.serverTime
		if self.countdown<=0 then
			self.countdown=0
		end

		if self.cdTimeLabel then
			self.cdTimeLabel:setString(GetTimeStrForFleetSlot(self.countdown))
		end 
		
		if(self.countdown and self.countdown<=1)then
			if status==30 then
				local isEnd=allianceWar2VoApi:getIsEnd()
				if self.battleEnd==false and isEnd==true then
					self:refreshCity(isUpdate)
					self.battleEnd=isEnd
				end
			else
				self:refreshCity()
			end
		end
	end

	if self.selectedCityID and self.cityStatus and self.cityStatus[self.selectedCityID]==-1 then
		self.cityStatus[self.selectedCityID]=status
	end

	if self.cityStatus then
		for k,v in pairs(self.cityStatus) do
			if k>base.allianceWar2Switch then
				do break end
			end
			local cityStatus
			if k==self.selectedCityID then
				cityStatus=status
			else
				cityStatus=allianceWar2VoApi:getStatus(k)
			end
			if cityStatus and v and cityStatus~=v and self.curMapDialog and self.curMapDialog.refreshOccupy then
				self.cityStatus[k]=cityStatus
				self.curMapDialog:refreshOccupy()
			end
		end
	end
end

function allianceWar2OverviewDialog:refreshCity(isUpdate)
	-- if isUpdate==true or (self.callNum>=0 and self.callNum<5 and base.serverTime>self.expiredTime) then
	if isUpdate==true or (self.callNum>=0 and self.callNum<5) then
		local function callback(result)
			if(result)then
				allianceWar2VoApi:setCityInfoExpire()
				self:showCityInfo(self.selectedCityID)
				self.callNum=0
				-- self.expiredTime=base.serverTime+5
			end
		end
		allianceWar2VoApi:requestAllianceWarInfo(callback)
		self.callNum=self.callNum+1
	end
end

function allianceWar2OverviewDialog:refresh()
	if self.selectedCityID==nil then
		do return end
	end
	local status=allianceWar2VoApi:getStatus(self.selectedCityID)
	if status==nil then
		do return end
	end
	-- print("status",status)
	if(status<10)then
		if self.signItem then
			self.signItem:setVisible(true)
			self.signItem:setEnabled(false)
		end
		if self.enterItem then
			self.enterItem:setVisible(false)
			self.enterItem:setEnabled(false)
		end
		if self.reportItem then
			self.reportItem:setVisible(false)
			self.reportItem:setEnabled(false)
		end
	elseif(status>=10 and status<20)then
		if self.enterItem then
			self.enterItem:setVisible(false)
			self.enterItem:setEnabled(false)
		end
		if self.reportItem then
			self.reportItem:setVisible(false)
			self.reportItem:setEnabled(false)
		end
		if status==11 then
			if self.signItem then
				self.signItem:setVisible(true)
				self.signItem:setEnabled(true)
			end
		else
			if self.signItem then
				self.signItem:setVisible(true)
				self.signItem:setEnabled(false)
			end
		end
	elseif(status>=20 and status<=30)then
		if self.signItem then
			self.signItem:setVisible(false)
			self.signItem:setEnabled(false)
		end
		if self.enterItem then
			self.enterItem:setVisible(true)
			if(self.selectedCityID==allianceWar2VoApi.targetCity and (allianceWar2VoApi.targetState==1 or allianceWar2VoApi.targetState==2))then
				local isOneSign=allianceWar2VoApi:getIsOneSign(self.selectedCityID)
				if isOneSign==true then
					self.enterItem:setEnabled(false)
				else
					self.enterItem:setEnabled(true)
				end
			else
				self.enterItem:setEnabled(false)
			end
		end
		if self.reportItem then
			self.reportItem:setVisible(false)
			self.reportItem:setEnabled(false)
		end
	elseif(status==40)then
		if self.signItem then
			self.signItem:setVisible(false)
			self.signItem:setEnabled(false)
		end
		if self.enterItem then
			self.enterItem:setVisible(false)
			self.enterItem:setEnabled(false)
		end
		if self.reportItem then
			self.reportItem:setVisible(true)
			self.reportItem:setEnabled(true)
		end
	else
		if self.signItem then
			self.signItem:setVisible(true)
			self.signItem:setEnabled(false)
		end
		if self.enterItem then
			self.enterItem:setVisible(false)
			self.enterItem:setEnabled(false)
		end
		if self.reportItem then
			self.reportItem:setVisible(false)
			self.reportItem:setEnabled(false)
		end
	end

	if self and self.tv then
		self.tv:reloadData()
	end
	if self.curMapDialog then
		self.curMapDialog:refreshOccupy()
	end

end

function allianceWar2OverviewDialog:bidForCity()
	local canBid=allianceWar2VoApi:checkCanBid(self.selectedCityID)
	if(canBid==0)then
		-- local smallDialog=allianceWar2BidDialog:new(self,self.selectedCityID)
		-- smallDialog:init(self.layerNum+1)

		local td = allianceWar2BidDialog:new(self,self.selectedCityID)
		local titleStr=getlocal("allianceWar_bidTitle",{getlocal(allianceWar2Cfg.city[self.selectedCityID].name)})
        local params = {width = 540, height = 560, layerNum = self.layerNum+1, titleStr = titleStr}
        td:init(params)
	else
		local dialogStr
		if(canBid==1)then
			dialogStr=getlocal("allianceWar_errorNeedAlliance")
		elseif(canBid==2)then
			dialogStr=getlocal("allianceWar_errorNeedPermission")
		elseif(canBid==3)then
			dialogStr=getlocal("allianceWar_errorWrongArea")
		elseif(canBid==4)then
			dialogStr=getlocal("allianceWar_errorAlreadyOwned")
		elseif(canBid==5)then
			local cfg=allianceWar2VoApi:getCityCfgByID(allianceWar2VoApi.targetCity)
			dialogStr=getlocal("allianceWar_errorAlreadySigned",{getlocal(cfg.name)})
		elseif(canBid==6)then
			dialogStr=getlocal("allianceWar_notInSigntime")
		else
			dialogStr=getlocal("backstage9000")
		end
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),dialogStr,nil,self.layerNum+1)
		return false
	end
end

function allianceWar2OverviewDialog:showJoinedAllianceNum()
	local smallDialog=allianceWarCityRankDialog:new(self.selectedCityData,1)
	smallDialog:init(self.layerNum+1)
end

function allianceWar2OverviewDialog:showDetailAllianceRank()
	local smallDialog=allianceWarCityRankDialog:new(self.selectedCityData,2)
	smallDialog:init(self.layerNum+1)
end

function allianceWar2OverviewDialog:enterBattle()
	
	if(self.selectedCityID==allianceWar2VoApi.targetCity and (allianceWar2VoApi.targetState==1 or allianceWar2VoApi.targetState==2))then
		-- print("status",status)
		local status=allianceWar2VoApi:getStatus(self.selectedCityID)
		if(status>=20 or status<=30)then
			if allianceVoApi:isCanAllianceWar()==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8062"),30)
                do return end
            end

					local td=allianceWar2Dialog:new(self.layerNum+1)
					local tbArr={getlocal("battlefield"),getlocal("alliance_list_scene_name"),getlocal("fleetInfoTitle2")}
					local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,"",true,self.layerNum+1)
					sceneGame:addChild(dialog,self.layerNum+1)
		elseif(status==40)then
			local td=warRecordDialog:new()
			local tbArr={getlocal("alliance_war_record_title"),getlocal("alliance_war_stats")}
			local tbSubArr={}
			local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,tbSubArr,nil,getlocal("alliance_war_battle_stats"),true,self.layerNum+1)
			sceneGame:addChild(dialog,self.layerNum+1)
		end
	end
end

function allianceWar2OverviewDialog:dispose()
	self.callBackNum=nil
	self.mapList=nil
	self.dialogList=nil
	self.mapLayer=nil
	self.curMapDialog=nil
	self.selectedCityID=nil
	self.selectedCityData=nil
	self.countdown=nil
	self.status={-1,-1,-1,-1}
	self.cdSpTab={}
	self.lastNumSpTab={}
	self.battleEnd=false
	self.expiredTime=0
	self.callNum=0
	self.cityStatus={-1,-1,-1,-1}


	G_rp("public/allianceWarNew/allianceWarNew")

	G_AllianceWarDialogTb["allianceWar2OverviewDialog"]=nil
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("allianceWar/warMap.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("allianceWar/warMap.plist")

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.plist")

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/localWar/localWar2.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/localWar/localWar2.plist")

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("serverWar/serverWarBuilding.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("serverWar/serverWarBuilding.plist")

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/localWar/localWarImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/localWar/localWarImage.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("serverWar/serverWar2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("serverWar/serverWar2.plist")
end
