-- 海域战争 设置进攻部队
serverSeaWarTeamSetTroopDialogTab1={}
function serverSeaWarTeamSetTroopDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
	nc.type=G_FIGHT_TYPE_ServerSea1
    nc.oceanTanks={{},{},{},{},{},{}}
    nc.oceanWarHero={0,0,0,0,0,0}
    nc.oceanWarAI={0,0,0,0,0,0}
    nc.oceanWarEquip=0
    nc.oceanWarPlane=nil
    nc.oceanWarEquipSkill=nil
    nc.currentShow=1

	return nc
end

function serverSeaWarTeamSetTroopDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function serverSeaWarTeamSetTroopDialogTab1:initTabLayer()
    local function callback(flag)
        self.currentShow=flag+1
    end
    self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
    tankVoApi:setOtherWarTempTanks(self.type,self.oceanWarTanks)
    self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))
    self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
    self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)
    self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)
    self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback,nil,nil,serverSeaWarTeamVoApi:checkIsPrepare()==false,G_VisibleSizeHeight-G_is5x(250,220))
    self:initSaveBtn()
    self:initResumeTroopSchedule()
    serverSeaWarTeamVoApi:addTroopInfoBtn(self.bgLayer,self.layerNum,ccp(G_VisibleSizeWidth-85,G_VisibleSizeHeight-G_is5x(265,235)))
end

function serverSeaWarTeamSetTroopDialogTab1:initSaveBtn()

    local function showTroopLog()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        serverSeaWarTeamVoApi:showFleetPoolSD(self.layerNum+1,G_FIGHT_TYPE_ServerSea1)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-60,G_SH-G_is5x(350,320)), nil, "seaWar_troopLog.png", "seaWar_troopLog.png", showTroopLog, {anchorCcp=ccp(0.5,0.5),touchNum=11,childNum=9})

    local function save()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:saveHandler()
    end
    local saveBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",save,nil,getlocal("arena_save"),G_getLS(22,18))
    saveBtn:setAnchorPoint(ccp(0.5,0.5))
    saveBtn:setPosition(520,G_troopsBtnY)

    local function showFormation()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function readCallback(tank,hero)
        end
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,self.type,self.currentShow,self.bgLayer)
    end
    local formationBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",showFormation,nil,getlocal("formation"),G_getLS(22,18))
    formationBtn:setPosition(ccp(120,G_troopsBtnY))

    local saveMenu=CCMenu:create()
    if serverSeaWarTeamVoApi:checkCanSetTroops(true) then
        saveMenu:addChild(saveBtn)
        saveMenu:addChild(formationBtn)
    end
    saveMenu:setPosition(0,0)
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.bgLayer:addChild(saveMenu,3)
end

function serverSeaWarTeamSetTroopDialogTab1:initResumeTroopSchedule()
    if self.pauseTick == true then
        do return end
    end
    self.pauseTick = true
    if serverSeaWarTeamVoApi:checkIsBattle() == false then
        do return end
    end
    local time,point,totalTime,recoverTimes = serverSeaWarTeamVoApi:getResumeTroopTime()
    if self.recoverTimes and self.recoverTimes ~= recoverTimes then
        self.recoverTimes = nil
        self:refreshTroops()
        if recoverTimes == nil then
            if self.resumeTroopBar then
                self.resumeTroopBar:removeFromParentAndCleanup(true)
                self.resumeTroopBar = nil
            end
            if self.resumeTroopBarBg then
                self.resumeTroopBarBg:removeFromParentAndCleanup(true)
                self.resumeTroopBarBg = nil
            end
            if self.gemsRecoverMenu then
                self.gemsRecoverMenu:removeFromParentAndCleanup(true)
                self.gemsRecoverMenu = nil
            end
            self.resumeTroopLb = nil
        end
        self.pauseTick = nil
        do return end
    end
    if time > 0 then
        if recoverTimes then
            self.recoverTimes = recoverTimes
        end
        if self.resumeTroopBar == nil then
            self.resumeTroopBar = AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth/2,G_SH-G_is5x(910,865)),11,22,"","seaWar_resume_barBg.png","seaWar_resume_bar.png",33,nil,nil,nil,G_getLS(20,16))
            self.resumeTroopLb = tolua.cast(self.resumeTroopBar:getChildByTag(22),"CCLabelTTF")
            self.resumeTroopBarBg = tolua.cast(self.bgLayer:getChildByTag(33),"CCSprite")
            self.resumeTroopLb:setAnchorPoint(ccp(0,0))
            self.resumeTroopLb:setPosition(0,22)

            local function gemsRecoverHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local needGem=serverSeaWarTeamVoApi:getRecoverCost()-playerVoApi:getGems()
                if needGem>0 then
                    GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,serverSeaWarTeamVoApi:getRecoverCost())
                    do return end
                else
                    local function confirm()
                        local function requestCallBack()    
                            self:refreshTroops()
                            self:initResumeTroopSchedule()
                        end
                        serverSeaWarTeamVoApi:requestRecover(requestCallBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("serverSeaWarTeam_gemsRecoverPrompt",{serverSeaWarTeamVoApi:getRecoverCost()}),nil,self.layerNum+1)
                end
            end
            self.gemsRecoverItem=GetButtonItem6("newUI_btn5.png",gemsRecoverHandler,getlocal("serverSeaWarTeam_gemsRecover"),G_getLS(22,18))
            self.gemsRecoverItem:setPosition(G_VisibleSizeWidth/2,self.resumeTroopBar:getPositionY()-70)
            self.gemsRecoverMenu=CCMenu:createWithItem(self.gemsRecoverItem)
            self.gemsRecoverMenu:setPosition(0.5,1)
            self.gemsRecoverMenu:setTouchPriority((-(self.layerNum-1)*20-6))
            self.bgLayer:addChild(self.gemsRecoverMenu,3)

            G_addSp(self.gemsRecoverItem,ccp(G_getW(self.gemsRecoverItem)/2-10,G_getH(self.gemsRecoverItem)+15),"IconGold.png",{anchorCcp=ccp(1,0.5)})
            G_addLb(self.gemsRecoverItem, ccp(G_getW(self.gemsRecoverItem)/2-5,G_getH(self.gemsRecoverItem)+15), serverSeaWarTeamVoApi:getRecoverCost(), G_t5, {anchorCcp=ccp(0,0.5)})
        end
        if self.resumeTroopBar then
            self.resumeTroopBar:setPercentage((totalTime-time)/totalTime*100)
        end
        if self.resumeTroopLb then
            self.resumeTroopLb:setString(getlocal("serverSeaWarTeam_resumeTroop",{GetTimeStrForFleetSlot(time),point}))
        end
    end
    self.pauseTick = nil
end

function serverSeaWarTeamSetTroopDialogTab1:tick()
    if self and self.parent and self.parent:checkCanRefresh() then
        self:initResumeTroopSchedule()
    end
end

function serverSeaWarTeamSetTroopDialogTab1:saveHandler(callback)

    local isEable=true
    -- 舰队为空的数量
    local num=0
    local type=self.type
    for k,v in pairs(tankVoApi:getTanksTbByType(type)) do
        if SizeOfTable(v)==0 then
            num=num+1
        end
    end
    if num==6 then
        isEable=false
    end
    if isEable==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWarNoArmy"),28)
        do return end
    end

    -- 检测带兵量是否变化
    local changeFlag = G_checkTroopsChanged(self.type,self.bgLayer,self.layerNum)
    if changeFlag==true then
        if self.bgLayer then
            -- 总带兵量
            local totalTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11055),"CCLabelTTF")
            if totalTroopsNumLb then
                totalTroopsNumLb:setString(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(self.type)}))
            end
            -- 繁荣度带兵量
            local boomTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11056),"CCLabelTTF")
            if boomTroopsNumLb then
                local boomTroops = boomVoApi:getTroopsAdd()
                boomTroopsNumLb:setString("+"..boomTroops)
            end
        end
    end

    local function setinfoHandler()

        self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))

        self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))
        heroVoApi:setTroopsByTb(self.oceanWarHero)

        self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
        AITroopsFleetVoApi:setAITroopsTb(self.oceanWarAI)

        self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)

        self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)

        self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)

        if callback then
            callback()
        end
    end
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.type)
    end
    local aiTb=nil
    if AITroopsFleetVoApi:isHaveAITroops() then
        aiTb=AITroopsFleetVoApi:getAITroopsTb()
        aiTb=AITroopsFleetVoApi:getBindFleetAITroopsList(aiTb, fleetInfo, self.type)
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local equipSkillStr = redEquipVoApi:getTmpEquipSkill()

    local function saveCallback()
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        if equipId2 ~= -1 then
            local heroList = {}
            if hero then
                for pos,hid in pairs(hero) do
                    local hVo = heroVoApi:getHeroByHid(hid)
                    if hVo then
                        local tmpVo = {hVo.level,hVo.productOrder}
                        heroList[hid] = tmpVo
                    end
                end
            end
            serverSeaWarTeamVoApi:requestSetTroop(setinfoHandler,1,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
        end
    end

    local isChangeFleet=self:isChangeFleet()
    if isChangeFleet==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),28)
    else
        if serverSeaWarTeamVoApi:checkRate() == true then
            local costFleets = tankVoApi:checkFleetPoolEnough(self.type,fleetInfo,true)
            if costFleets and SizeOfTable(costFleets)>0 then
                smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costFleets,self.type)
            else
                saveCallback()
            end
        else
            saveCallback()
        end
    end
end

function serverSeaWarTeamSetTroopDialogTab1:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local isSame=tankVoApi:checkFleetChanged(self.oceanWarTanks,fleetInfo)
    local hero1=heroVoApi:getBindFleetHeroList(self.oceanWarHero,self.oceanWarTanks,self.type,false)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.type,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)
    local isSameOther=GF_isChangeTroops(self.type)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false,costTanks
    else
        return true,costTanks
    end
end

function serverSeaWarTeamSetTroopDialogTab1:setTanksRestore()
    if serverSeaWarTeamVoApi:checkCanSetTroops(true) == false then
        do return end
    end
    local tType=self.type
    for i=1,6 do
        local id=i 
        if self.oceanWarTanks and self.oceanWarTanks[id] and self.oceanWarTanks[id][1] then
            local tid=self.oceanWarTanks[id][1]
            local num=self.oceanWarTanks[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end

        if self.oceanWarHero then
            local hid=self.oceanWarHero[id]
            if hid then
                heroVoApi:setHeroTroopsByPos(id,hid,tType)
            else
                heroVoApi:setHeroTroopsByPos(id,0,tType)
            end
        end
        if self.oceanWarAI then
            local aid=self.oceanWarAI[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, tType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, tType)
            end
        end
    end
end

function serverSeaWarTeamSetTroopDialogTab1:refresh()
    if serverSeaWarTeamVoApi:checkCanSetTroops(true) == false then
        do return end
    end
    self:setTanksRestore()
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.oceanWarTanks,self.oceanWarHero,self.oceanWarEquip,self.oceanWarPlane,self.oceanWarEquipSkill,self.oceanWarAI)  
end

function serverSeaWarTeamSetTroopDialogTab1:refreshTroops()
    print("refreshTroops  1111")
    G_dayin(self.oceanWarTanks)
    self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
    G_dayin(self.oceanWarTanks)
    tankVoApi:setOtherWarTempTanks(self.type,self.oceanWarTanks)
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.oceanWarTanks,self.oceanWarHero,self.oceanWarEquip,self.oceanWarPlane,self.oceanWarEquipSkill,self.oceanWarAI)  
end

function serverSeaWarTeamSetTroopDialogTab1:dispose()

    if G_editLayer and G_editLayer[self.type] and G_editLayer[self.type].dispose then
        G_editLayer[self.type]:dispose()
    end

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
