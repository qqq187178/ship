serverWarTeamCurTroopsDialog=commonDialog:new()

function serverWarTeamCurTroopsDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	-- self.serverWarTeamCurTanks={{},{},{},{},{},{}}
 --    self.serverWarTeamCurHero={0,0,0,0,0,0}
    self.troopsType=34
    self.currentShow=1

	return nc
end

function serverWarTeamCurTroopsDialog:initTableView()
	self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgLayer:getContentSize().height-105))
	self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-30))

	local function callBack(...)
		-- return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight),nil)
	-- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	-- self.tv:setAnchorPoint(ccp(0,0))
	-- self.tv:setPosition(ccp(20,40))
	-- self.tv:setMaxDisToBottomOrTop(120)
	-- self.bgLayer:addChild(self.tv)

	local function callback(flag)
        self.currentShow=flag+1
    end
	-- self.serverWarTeamCurTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
    G_addSelectTankLayer(self.troopsType,self.bgLayer,self.layerNum,callback,nil,nil,true)
    -- self.serverWarTeamCurHero=G_clone(heroVoApi:getServerWarTeamCurHeroList())

	local function getTroopsCallback(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
			if sData.data and sData.data.acrossserver then
				-- local isEmpty=true
				local troops={{},{},{},{},{},{}}
				if sData.data.acrossserver.troops then
					troops=sData.data.acrossserver.troops
				end
				-- if troops and SizeOfTable(troops)>0 then
				-- 	for k,v in pairs(troops) do
				-- 		if v and v[1] and v[2] and v[2]>0 then
				-- 			isEmpty=false
				-- 		end
				-- 	end
				-- end
				-- if isEmpty==true then
				-- 	troops=G_clone(tankVoApi:getTanksTbByType(10))
				-- end
				tankVoApi:clearTanksTbByType(self.troopsType)
	            for k,v in pairs(troops) do
	                if v and SizeOfTable(v)>0 and v[2] and v[2]>0 then
	                    local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
	                    tankVoApi:setTanksByType(self.troopsType,k,tid,v[2])
	                else
	                	tankVoApi:deleteTanksTbByType(self.troopsType,k)
					end
				end

				local hero=sData.data.acrossserver.hero
				hero=heroVoApi:getBindFleetHeroList(hero,troops,self.troopsType)
				heroVoApi:setServerWarTeamCurHeroList(hero)

				local equipId = sData.data.acrossserver.equip
				superEquipVoApi:setBattleEquip(self.troopsType,equipId)

				local planePos = sData.data.acrossserver.plane
				planeVoApi:setBattleEquip(self.troopsType,planePos)

				local equipSkillStr = sData.data.acrossserver.sequipSkill
				redEquipVoApi:setBattleEquipSkill(self.troopsType,equipSkillStr)

				local aiTb=sData.data.acrossserver.aitroops
				if aiTb then
					AITroopsFleetVoApi:setAITroopsByType(self.troopsType, aiTb)
					AITroopsFleetVoApi:setAITroopsByType(34, aiTb)
				end

				GF_setTroops(self.troopsType, sData.data.acrossserver)
				GF_setTroops(34, sData.data.acrossserver)

				local tankTb,heroTb=G_clone(tankVoApi:getTanksTbByType(self.troopsType)),G_clone(heroVoApi:getServerWarTeamCurHeroList())
				G_updateSelectTankLayer(self.troopsType,self.bgLayer,self.layerNum,self.currentShow,tankTb,heroTb,equipId,planePos,equipSkillStr)  
			end
		end
	end
	local warId,aid,roundID,battleID=serverWarTeamVoApi:getServerWarId(),playerVoApi:getPlayerAid(),serverWarTeamFightVoApi.battleData.roundID,serverWarTeamFightVoApi.battleData.battleID
	if warId and aid and roundID and battleID then
	    socketHelper2:acrossserverGetactiontroops(warId,aid,roundID,battleID,getTroopsCallback)
	end


    local function nilFunc()
    end
    local descBg=LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_bottom_bg.png",CCRect(96, 33, 1, 1),nilFunc)
    descBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50,220))
    descBg:setAnchorPoint(ccp(0.5,1))
    descBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight-180-480-40))
    self.bgLayer:addChild(descBg,1)

    self.leftTimeLb=GetTTFLabel(getlocal("costTime1",{0}),25)
    self.leftTimeLb:setAnchorPoint(ccp(0.5,0.5))
    self.leftTimeLb:setPosition(ccp(descBg:getContentSize().width/2,descBg:getContentSize().height/4*3-5))
    descBg:addChild(self.leftTimeLb,1)
    self.leftTimeLb:setColor(G_ColorYellowPro)
    self.leftTimeLb:setVisible(false)

    self.descLb=GetTTFLabelWrap("",25,CCSizeMake(descBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.descLb:setAnchorPoint(ccp(0.5,0.5))
    self.descLb:setPosition(ccp(descBg:getContentSize().width/2,descBg:getContentSize().height/2-10))
    descBg:addChild(self.descLb,1)

    self:tick()
end

function serverWarTeamCurTroopsDialog:tick()
	local descStr=""
    local leftTime=0
    local isVisible=false
	local player=serverWarTeamFightVoApi:getPlayer()
	if player then
		if player.canMoveTime and player.canMoveTime>base.serverTime then
			--复活中
			isVisible=true
			leftTime=player.canMoveTime-base.serverTime
			descStr=getlocal("serverwarteam_troops_desc1")
		elseif player.arriveTime and player.arriveTime>base.serverTime then
			--行进中
			isVisible=true
			leftTime=player.arriveTime-base.serverTime
			descStr=getlocal("serverwarteam_troops_desc2")
		else
			local cityList=serverWarTeamFightVoApi:getCityList()
			local cityID=serverWarTeamFightVoApi:getPlayer().cityID
			if cityID and cityList and cityList[cityID] then
				local cityVo=cityList[cityID]
				if cityVo then
					local cityName=getlocal(cityVo.cfg.name)
					descStr=getlocal("serverwarteam_troops_desc3",{cityName})
				end
			end
		end
	end
	-- isVisible=true
	-- descStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
	if self.leftTimeLb then
		self.leftTimeLb:setVisible(isVisible)
		self.leftTimeLb:setString(getlocal("costTime1",{leftTime}))
	end
	if self.descLb then
		self.descLb:setString(descStr)
	end
end

function serverWarTeamCurTroopsDialog:dispose()
	heroVoApi:clearTroops()
	self.currentShow=1
end