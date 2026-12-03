localWarAllianceDialogTab1={}

function localWarAllianceDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.bgLayer=nil
	self.layerNum=nil
	self.tv=nil
	self.kingCity={}
	self.list={}

	return nc
end



function localWarAllianceDialogTab1:updateList()
	local selfAlliance=allianceVoApi:getSelfAlliance()
	local selfID
	if selfAlliance and selfAlliance.aid then
		selfID=selfAlliance.aid
	end
	
	local players=localWarFightVoApi:getPlayers()
	local battleMemNumTab={}
	for k,v in pairs(players) do
		if v and v.allianceID then
			if battleMemNumTab[v.allianceID] then
				battleMemNumTab[v.allianceID]=battleMemNumTab[v.allianceID]+1
			else
				battleMemNumTab[v.allianceID]=1
			end
		end
	end
	local cityList=localWarFightVoApi:getCityList()
	local occupiedNumTab={}
	local occupiedBaseNumTab={}
	for k,v in pairs(cityList) do
		if v and v.allianceID then
			if occupiedNumTab[v.allianceID] then
				occupiedNumTab[v.allianceID]=occupiedNumTab[v.allianceID]+1
			else
				occupiedNumTab[v.allianceID]=1
			end
			if v.cfg.type==1 then
				if occupiedBaseNumTab[v.allianceID] then
					occupiedBaseNumTab[v.allianceID]=occupiedBaseNumTab[v.allianceID]+1
				else
					occupiedBaseNumTab[v.allianceID]=1
				end
			end
		end
	end

	local kingCityData=localWarFightVoApi:getCity(localWarMapCfg.capitalID)
	local emptyStr=getlocal("alliance_info_content")
	self.kingCity={maxHp=kingCityData.cfg.hp,hp=kingCityData.hp,name=emptyStr,leaderName=emptyStr,battleMemNum=0,occupiedNum=0,occupiedBaseNum=0}
	local kingAllianceData=localWarFightVoApi:getDefenderAlliance()
	if kingAllianceData and kingAllianceData.id then
		if kingAllianceData.name and kingAllianceData.name~="" then
			self.kingCity.name=kingAllianceData.name
		end
		if kingAllianceData.commander and kingAllianceData.commander~="" then
			self.kingCity.leaderName=kingAllianceData.commander
		end
		self.kingCity.battleMemNum=battleMemNumTab[kingAllianceData.id] or 0
		self.kingCity.occupiedNum=occupiedNumTab[kingAllianceData.id] or 0
		self.kingCity.occupiedBaseNum=occupiedBaseNumTab[kingAllianceData.id] or 0
	end

	self.list={}
	local allianceList=localWarFightVoApi:getAllianceList()
	for k,v in pairs(allianceList) do
		if v and v.id then
			if kingAllianceData and kingAllianceData.id and kingAllianceData.id==v.id then
			else
				local itemData={name=emptyStr,leaderName=emptyStr,battleMemNum=0,occupiedNum=0}
				if v.name and v.name~="" then
					itemData.name=v.name
				end
				if v.commander and v.commander~="" then
					itemData.leaderName=v.commander
				end
				if battleMemNumTab[v.id] then
					itemData.battleMemNum=battleMemNumTab[v.id]
				end
				if occupiedNumTab[v.id] then
					itemData.occupiedNum=occupiedNumTab[v.id]
				end
				if occupiedBaseNumTab[v.id] then
					itemData.occupiedBaseNum=occupiedBaseNumTab[v.id]
				end
				-- local isDefeat=true
				-- local cityID=localWarMapCfg.baseCityID[side]
				-- if cityID then
				-- 	local cityData=localWarFightVoApi:getCity(cityID)
				-- 	if cityData and cityData.allianceID and cityData.allianceID==v.id then
				-- 		isDefeat=false
				-- 	end
				-- end
				-- itemData.isDefeat=isDefeat
				local isDefeat=false
				if itemData.occupiedBaseNum==nil or itemData.occupiedBaseNum==0 then
					isDefeat=true
				end
				local side=v.side
				if side and side<=4 then
					itemData.sortId=side
					if selfID and selfID==v.id then
						itemData.sortId=-1000
					else
						if isDefeat==true then
							itemData.sortId=side+10
						else
							if itemData.occupiedNum then
								itemData.sortId=side-5*itemData.occupiedNum
							end
						end
					end
				end
				table.insert(self.list,itemData)
			end
		end
	end
	if self.list and SizeOfTable(self.list)>0 then
		local function sortFunc(a,b)
			if a and b and a.sortId and b.sortId then
				return a.sortId<b.sortId
			end
		end
		table.sort(self.list,sortFunc)
	end

end

function localWarAllianceDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:updateList()
	self:initHeader()
	self:initTableView()
	return self.bgLayer
end

function localWarAllianceDialogTab1:initHeader()
	local headBg=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-100), "localWarNew_zkBanner.png", {anchorCcp=ccp(0.5,1), childNum=1})
	local bgWidth=headBg:getContentSize().width
	local bgHeight=headBg:getContentSize().height

	local kingAlliance=self.kingCity.name
	local kingAllianceLeader=self.kingCity.leaderName
	local defenderNum=self.kingCity.battleMemNum
	local occupiedNum=self.kingCity.occupiedNum
	local occupiedBaseNum=self.kingCity.occupiedBaseNum
	local curValue=self.kingCity.hp
	local totleValue=self.kingCity.maxHp

	local kingSpPic=localWarMapCfg.cityCfg[localWarMapCfg.capitalID].icon
	local kingSp=G_addSp(headBg, ccp(30, 30), kingSpPic, {anchorCcp=ccp(0,0), childNum=1})
	local lbBkg1=G_addSp(kingSp, ccp(G_getW(kingSp)*0.5, G_getH(kingSp)), "localWarNew_zkLbBkg3.png", {anchorCcp=ccp(0.5,1), childNum=2})
	G_addLb(lbBkg1, G_getC(lbBkg1), getlocal("scheduleChapter",{curValue,totleValue}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
	local lbBkg2=G_addSp(kingSp, ccp(G_getW(kingSp)*0.5, 0), "localWarNew_zkLbBkg4.png", {anchorCcp=ccp(0.5,0), childNum=2})
	G_addWrapLb(lbBkg2, ccp(5,G_getH(lbBkg2)*0.5), getlocal("local_war_king_city"), G_getLS(20,18), G_getW(lbBkg2)-10, {anchorCcp=ccp(0, 0.5), lbType="center"})

	local ly = bgHeight*0.5-50
	local lbBkg=G_addSp(headBg, ccp(280, ly+18+35), "localWarNew_zkLbBkg2.png", {anchorCcp=ccp(0,0), childNum=2})
	G_addLb(lbBkg, ccp(10, G_getH(lbBkg)*0.5), getlocal("local_war_alliance_belongs",{kingAlliance}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
	local lbBkg=G_addSp(headBg, ccp(280, ly+18), "localWarNew_zkLbBkg2.png", {anchorCcp=ccp(0,0), childNum=2})
	G_addLb(lbBkg, ccp(10, G_getH(lbBkg)*0.5), getlocal("local_war_alliance_heads",{kingAllianceLeader}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
	local lbBkg=G_addSp(headBg, ccp(280, ly-18), "localWarNew_zkLbBkg2.png", {anchorCcp=ccp(0,0), childNum=2})
	G_addLb(lbBkg, ccp(10, G_getH(lbBkg)*0.5), getlocal("local_war_alliance_defender",{defenderNum}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
	local lbBkg=G_addSp(headBg, ccp(280, ly-18-35), "localWarNew_zkLbBkg2.png", {anchorCcp=ccp(0,0), childNum=2})
	G_addLb(lbBkg, ccp(10, G_getH(lbBkg)*0.5), getlocal("local_war_alliance_occupied_area",{occupiedNum}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})

	local hSpace=50
	if occupiedBaseNum and occupiedBaseNum>0 then
		for i=1,occupiedBaseNum do
			local baseSp=CCSprite:createWithSpriteFrameName(localWarMapCfg.cityCfg["a1"].icon)
			baseSp:setScale(0.4)
			local bx=bgWidth-baseSp:getContentSize().width/2*0.6
			local by=(bgHeight-hSpace*2)/2+(i-1)*hSpace-50
			baseSp:setPosition(ccp(bx,by))
			headBg:addChild(baseSp,1)
		end
	end

	local function callback(...)
		return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(callback)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_getPy(headBg)-G_getH(headBg)-20),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setPosition(0,10)
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(80)
end

function localWarAllianceDialogTab1:initTableView()
	
end
function localWarAllianceDialogTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return SizeOfTable(self.list)
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(G_SW,170)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local lbPosX=15
		local posY=30
		local spaceY=35
		local cityData=self.list[idx+1]
		local allianceName=cityData.name
		local allianceLeader=cityData.leaderName
		local battleMemNum=cityData.battleMemNum
		local occupiedNum=cityData.occupiedNum
		local occupiedBaseNum=cityData.occupiedBaseNum or 0
		local selfAlliance=allianceVoApi:getSelfAlliance()

		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(20, 20, 10, 10);
		local function cellClick(hd,fn,idx)
		end
		local hei=200-5
		local backSprie
		backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("localWarNew_zkCellBkg.png",capInSet,cellClick)
		backSprie:setContentSize(CCSizeMake(627, 163))
		backSprie:ignoreAnchorPointForPosition(false)
		backSprie:setAnchorPoint(ccp(0,0))
		backSprie:setPosition(ccp(0,5))
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		cell:addChild(backSprie,1)

		local bgWidth=backSprie:getContentSize().width
		local bgHeight=backSprie:getContentSize().height
		G_addLb(backSprie, ccp(20, bgHeight-18), allianceName, G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})

		local ly = bgHeight*0.5-15
		local lbBkg=G_addSp(backSprie, ccp(250, ly+16), "localWarNew_zkLbBkg2.png", {anchorCcp=ccp(0,0), childNum=2})
		G_addLb(lbBkg, ccp(10, G_getH(lbBkg)*0.5), getlocal("local_war_alliance_heads",{allianceLeader}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
		local lbBkg=G_addSp(backSprie, ccp(250, ly-20), "localWarNew_zkLbBkg2.png", {anchorCcp=ccp(0,0), childNum=2})
		G_addLb(lbBkg, ccp(10, G_getH(lbBkg)*0.5), getlocal("local_war_alliance_battle_member_num",{battleMemNum}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
		local lbBkg=G_addSp(backSprie, ccp(250, ly-20-35), "localWarNew_zkLbBkg2.png", {anchorCcp=ccp(0,0), childNum=2})
		G_addLb(lbBkg, ccp(10, G_getH(lbBkg)*0.5), getlocal("local_war_alliance_occupied_area",{occupiedNum}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})

		local midX=120
		local midY=bgHeight/2-20
		local spaceX=100
		local spaceY=60
		if occupiedBaseNum>0 then
			for i=1,occupiedBaseNum do
				local scale
				local bx
				local by
				local baseSp=CCSprite:createWithSpriteFrameName(localWarMapCfg.cityCfg["a1"].icon)
				if occupiedBaseNum==1 then
					scale=1
					bx=midX
					by=midY+5
				elseif occupiedBaseNum==2 then
					scale=0.6
					bx=midX+(i-1.5)*spaceX
					by=midY
				elseif occupiedBaseNum==3 or occupiedBaseNum==4 then
					scale=0.4
					spaceY=60
					midY=bgHeight/2-15
					bx=midX-0.5*spaceX+((i-1)%2)*spaceX
					by=midY+spaceY/2-math.floor((i-1)/2)*spaceY
				end
				baseSp:setScale(scale)
				baseSp:setPosition(ccp(bx,by))
				backSprie:addChild(baseSp,1)
			end
		else --出局
			local function nilFunc()
			end
			local mask=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
			mask:setTouchPriority(-(self.layerNum-1)*20-2)
			local rect=CCSizeMake(backSprie:getContentSize().width,backSprie:getContentSize().height)
			mask:setContentSize(rect)
			mask:setOpacity(180)
			mask:setPosition(getCenterPoint(backSprie))
			backSprie:addChild(mask,5)
			local outLb=GetTTFLabelWrap(getlocal("local_war_alliance_already_out"),25,CCSizeMake(mask:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			outLb:setPosition(getCenterPoint(mask))
			outLb:setColor(G_ColorRed)
			mask:addChild(outLb,1)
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

function localWarAllianceDialogTab1:refresh()

end

function localWarAllianceDialogTab1:tick()
	
end

function localWarAllianceDialogTab1:dispose()
	self.bgLayer=nil
	self.layerNum=nil
	self.tv=nil
	self.kingCity={}
	self.list={}
end
