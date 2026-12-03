--异次元大战，战场中的部队面板
dimensionalWarTroopDialog=commonDialog:new()
function dimensionalWarTroopDialog:new()
	local nc = {}
	setmetatable(nc,self)
	self.__index =self
	return nc
end

function dimensionalWarTroopDialog:resetTab()
	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40,G_VisibleSizeHeight - 110))
	self.panelLineBg:setAnchorPoint(ccp(0.5,0))
	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,20))
end

function dimensionalWarTroopDialog:initTableView()
	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight - 140),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-12)
	self.tv:setPosition(00,30)
	self.tv:setMaxDisToBottomOrTop(50)
	self.bgLayer:addChild(self.tv)
end

function dimensionalWarTroopDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return 6
	elseif fn=="tableCellSizeForIndex" then
		if(idx==0 or idx==2 or idx==4)then
			return CCSizeMake(G_VisibleSizeWidth,45)
		elseif(idx==1)then
			return CCSizeMake(G_VisibleSizeWidth,100)
		elseif(idx==3)then
			local buffNum=0
			if(dimensionalWarFightVoApi:getBuffData().add)then
				for k,v in pairs(dimensionalWarFightVoApi:getBuffData().add) do
					buffNum=buffNum + 1
				end
			end
			local buffHeight
			if(buffNum>0)then
				buffHeight=math.ceil(buffNum/5)*105
			else
				buffHeight=105
			end
			local debuffNum=0
			if(dimensionalWarFightVoApi:getBuffData().del)then
				for k,v in pairs(dimensionalWarFightVoApi:getBuffData().del) do
					debuffNum=debuffNum + 1
				end
			end
			local debuffHeight
			if(debuffNum>0)then
				debuffHeight=math.ceil(debuffNum/5)*105
			else
				debuffHeight=105
			end
			return CCSizeMake(G_VisibleSizeWidth,buffHeight + debuffHeight)
		elseif(idx==5)then
			return CCSizeMake(G_VisibleSizeWidth,550)
		end
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		if(idx==0 or idx==2 or idx==4)then
			local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("HelpHeaderBg.png",CCRect(213,0,2,47),function ()end)
			titleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,45))
			titleBg:setPosition((G_VisibleSizeWidth)/2,45/2)
			cell:addChild(titleBg)
			local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
			lineSp:setScaleX((G_VisibleSizeWidth-60)/lineSp:getContentSize().width)
			lineSp:setPosition((G_VisibleSizeWidth)/2,2)
			cell:addChild(lineSp)
			local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
			lineSp:setScaleX((G_VisibleSizeWidth-60)/lineSp:getContentSize().width)
			lineSp:setPosition((G_VisibleSizeWidth)/2,43)
			cell:addChild(lineSp)
			local titleLb
			if(idx==0)then
				titleLb=GetTTFLabel(getlocal("state"),G_t4)
			elseif(idx==2)then
				titleLb=GetTTFLabel(getlocal("help4_t1"),G_t4)
			else
				titleLb=GetTTFLabel(getlocal("playerInfo"),G_t4)
			end
			-- titleLb:setColor(G_ColorYellowPro)
			titleLb:setPosition((G_VisibleSizeWidth)/2,22.5)
			cell:addChild(titleLb)
		elseif(idx==1)then
			self:initStatusCell(cell)
		elseif(idx==3)then
			self:initBuffCell(cell)
		elseif(idx==5)then
			self:initTroopCell(cell)
		end
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	elseif fn=="ccScrollEnable" then
		return true
	end
end

function dimensionalWarTroopDialog:initStatusCell(cell)

	local posX = 30
	local ssz = 25
	if G_getCurChoseLanguage()=="ru" then
		ssz = 18
	end
	local statusLb=GetTTFLabel(getlocal("dimensionalWar_curStatus",{getlocal("dimensionalWar_status"..dimensionalWarFightVoApi:getPlayerStatus())}),G_t5)
	statusLb:setAnchorPoint(ccp(0,0.5))
	statusLb:setPosition(ccp(posX,75))
	cell:addChild(statusLb)
	local ssz = 25
	if G_getCurChoseLanguage()=="ru" then
		ssz = 18
	end
	local energyLb=GetTTFLabel(getlocal("dimensionalWar_energy",{dimensionalWarFightVoApi:getEnergy()}),G_t5)
	energyLb:setAnchorPoint(ccp(0,0.5))
	energyLb:setPosition(G_VisibleSizeWidth/2+posX,75)
	cell:addChild(energyLb)
	local fullTankTb=tankVoApi:getTanksTbByType(33)
	local curTankTb=dimensionalWarFightVoApi:getTroops()
	local percent
	if(curTankTb and curTankTb.troops)then
		local leftTank=0
		for k,v in pairs(curTankTb.troops) do
			if(v[2])then
				leftTank=leftTank + v[2]
			end
		end
		local totalTank=0
		for k,v in pairs(fullTankTb) do
			if(v[2])then
				totalTank=totalTank + v[2]
			end
		end
		percent=leftTank/totalTank
	else
		percent=0
	end
	local troopStr
	if(percent>=0.8)then
		troopStr=getlocal("dimensionalWar_troopStatus1")
	elseif(percent>=0.4)then
		troopStr=getlocal("dimensionalWar_troopStatus2")
	else
		troopStr=getlocal("dimensionalWar_troopStatus3")
	end
	local ssz = 25
	if G_getCurChoseLanguage()=="ru" then
		ssz = 18
	end
	local troopLb=GetTTFLabel(getlocal("dimensionalWar_troopStatus",{troopStr}),G_t5)
	troopLb:setAnchorPoint(ccp(0,0.5))
	troopLb:setPosition(posX,45)
	cell:addChild(troopLb)
	local pointLb=GetTTFLabel(getlocal("serverwar_reward_desc2",{dimensionalWarFightVoApi:getPoint()}),G_t5)
	pointLb:setAnchorPoint(ccp(0,0.5))
	pointLb:setPosition(G_VisibleSizeWidth/2+posX,45)
	cell:addChild(pointLb)
	local surviveRound,zombieRound
	if(dimensionalWarFightVoApi:getPlayerStatus()==0)then
		surviveRound=GetTTFLabel(getlocal("dimensionalWar_survive_round")..": "..(dimensionalWarFightVoApi:getCurRound() - 1),G_t5)
		zombieRound=GetTTFLabel(getlocal("dimensionalWar_zombieRound",{0}),G_t5)
		zombieRound:setVisible(false)
	elseif(dimensionalWarFightVoApi:getPlayerStatus()==1)then
		surviveRound=GetTTFLabel(getlocal("dimensionalWar_survive_round")..": "..(dimensionalWarFightVoApi:getZombieRound() - 1),G_t5)
		zombieRound=GetTTFLabel(getlocal("dimensionalWar_zombieRound",{dimensionalWarFightVoApi:getCurRound() - dimensionalWarFightVoApi:getZombieRound()}),G_t5)
	else
		surviveRound=GetTTFLabel(getlocal("dimensionalWar_survive_round")..": "..(dimensionalWarFightVoApi:getZombieRound() - 1),G_t5)
		zombieRound=GetTTFLabel(getlocal("dimensionalWar_zombieRound",{dimensionalWarFightVoApi:getDieRound() - dimensionalWarFightVoApi:getZombieRound()}),G_t5)
	end
	surviveRound:setAnchorPoint(ccp(0,0.5))
	surviveRound:setPosition(posX,15)
	cell:addChild(surviveRound)
	zombieRound:setAnchorPoint(ccp(0,0.5))
	zombieRound:setPosition(G_VisibleSizeWidth/2+posX,15)
	cell:addChild(zombieRound)
end

function dimensionalWarTroopDialog:initBuffCell(cell)
	local function sortFunc(a,b)
		return tonumber(RemoveFirstChar(a[1]))<tonumber(RemoveFirstChar(b[1]))
	end
	local buffTb={}
	if(dimensionalWarFightVoApi:getBuffData().add)then
		for k,v in pairs(dimensionalWarFightVoApi:getBuffData().add) do
			table.insert(buffTb,{k,v})
		end
	end
	local debuffTb={}
	if(dimensionalWarFightVoApi:getBuffData().del)then
		for k,v in pairs(dimensionalWarFightVoApi:getBuffData().del) do
			table.insert(debuffTb,{k,v})
		end
	end
	table.sort(buffTb,sortFunc)
	table.sort(debuffTb,sortFunc)
	local buffHeight=math.max(math.ceil((#buffTb)/5)*105,105)
	local debuffHeight=math.max(math.ceil((#debuffTb)/5)*105,105)
	local totalHeight=buffHeight + debuffHeight

	local function onClickBuff(object,fn,tag)
		if(tag and buffTb[tag])then
			local buffID=buffTb[tag][1]
			self:showBuffDesc(buffID,1)
		end
	end
	for k,v in pairs(buffTb) do
		local effectIcon=LuaCCSprite:createWithSpriteFrameName("dwBuff"..v[1]..".png",onClickBuff)
		effectIcon:setTag(k)
		effectIcon:setTouchPriority(-(self.layerNum-1)*20-2)
		local xIndex=(k - 1)%5
		local yIndex=math.ceil(k/5)
		effectIcon:setPosition(140 + xIndex*105,totalHeight - (yIndex - 1)*105 - 52.5)
		cell:addChild(effectIcon)
		local lb=GetTTFLabel(v[2],G_t5)
		lb:setAnchorPoint(ccp(1,0))
		lb:setPosition(effectIcon:getContentSize().width - 10,10)
		effectIcon:addChild(lb)
	end
	local upArrow=CCSprite:createWithSpriteFrameName("dwArrow1.png")
	upArrow:setPosition(60,totalHeight - buffHeight/2)
	cell:addChild(upArrow)

	local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
	lineSp:setScaleX((G_VisibleSizeWidth-60)/lineSp:getContentSize().width)
	lineSp:setPosition((G_VisibleSizeWidth)/2,totalHeight - buffHeight)
	cell:addChild(lineSp)

	local function onClickDebuff(object,fn,tag)
		if(tag and debuffTb[tag])then
			local debuffID=debuffTb[tag][1]
			self:showBuffDesc(debuffID,2)
		end
	end
	for k,v in pairs(debuffTb) do
		local effectIcon=LuaCCSprite:createWithSpriteFrameName("dwDebuff"..v[1]..".png",onClickDebuff)
		effectIcon:setTag(k)
		effectIcon:setTouchPriority(-(self.layerNum-1)*20-2)
		local xIndex=(k - 1)%5
		local yIndex=math.ceil(k/5)
		effectIcon:setPosition(140 + xIndex*105,debuffHeight - (yIndex - 1)*105 - 52.5)
		cell:addChild(effectIcon)
		local lb=GetTTFLabel(v[2],G_t5)
		lb:setAnchorPoint(ccp(1,0))
		lb:setPosition(effectIcon:getContentSize().width - 10,10)
		effectIcon:addChild(lb)
	end
	local downArrow=CCSprite:createWithSpriteFrameName("dwArrow2.png")
	downArrow:setPosition(60,debuffHeight/2)
	cell:addChild(downArrow)
end

function dimensionalWarTroopDialog:showBuffDesc(id,type)
	local function onHide()
		if(self.buffLayer)then
			self.buffLayer:removeFromParentAndCleanup(true)
			self.buffLayer=nil
		end
	end
	if(self.buffLayer)then
		onHide()
	end
	local layerNum=self.layerNum + 1
	self.buffLayer=CCLayer:create()
	self.bgLayer:addChild(self.buffLayer,2)
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),onHide)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	touchDialogBg:setOpacity(180)
	touchDialogBg:setAnchorPoint(ccp(0,0))
	touchDialogBg:setPosition(ccp(0,0))
	self.buffLayer:addChild(touchDialogBg)
	local buffDesc=GetTTFLabelWrap(dimensionalWarFightVoApi:getBuffDesc(id,type),G_t5,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	local height=buffDesc:getContentSize().height
	local totalHeight=height + 30 + 20 + 100 + 80
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),onHide)
	dialogBg:setContentSize(CCSizeMake(500,totalHeight))
	dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.buffLayer:addChild(dialogBg)
	local buffIcon,buffName,dataTb
	if(type==1)then
		buffIcon=CCSprite:createWithSpriteFrameName("dwBuff"..id..".png")
		buffName=GetTTFLabelWrap(getlocal("dimensionalWar_buffName"..id),G_t5,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		dataTb=dimensionalWarFightVoApi:getBuffData().add or {}
	else
		buffIcon=CCSprite:createWithSpriteFrameName("dwDebuff"..id..".png")
		buffName=GetTTFLabelWrap(getlocal("dimensionalWar_debuffName"..id),G_t5,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
		dataTb=dimensionalWarFightVoApi:getBuffData().del or {}
	end
	buffIcon:setPosition(90,totalHeight - 90)
	dialogBg:addChild(buffIcon)
	-- buffName:setColor(G_ColorYellowPro)
	buffName:setAnchorPoint(ccp(0,1))
	buffName:setPosition(160,totalHeight - 40)
	dialogBg:addChild(buffName)
	local timeLb=GetTTFLabel(getlocal("dimensionalWar_buffTime",{dataTb[id] or 0}),G_t5)
	timeLb:setAnchorPoint(ccp(0,0))
	timeLb:setPosition(160,totalHeight - 140)
	dialogBg:addChild(timeLb)
	local descBg=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(15, 15, 10, 10),onHide)
	descBg:setContentSize(CCSizeMake(440,height + 30))
	descBg:setAnchorPoint(ccp(0.5,1))
	descBg:setPosition(250,totalHeight - 160)
	dialogBg:addChild(descBg)
	buffDesc:setAnchorPoint(ccp(0,0.5))
	buffDesc:setPosition(50,totalHeight - 160 - 15 - height/2)
	dialogBg:addChild(buffDesc)
end

function dimensionalWarTroopDialog:initTroopCell(cell)
	local totalHeight=550
	G_addSelectTankLayer(33,cell,self.layerNum,callback,nil,nil,true,totalHeight - 55)

end