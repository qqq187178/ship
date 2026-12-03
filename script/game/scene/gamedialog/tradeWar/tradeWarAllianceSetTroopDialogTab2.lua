-- 贸易战 设置军团护航部队1~3
tradeWarAllianceSetTroopDialogTab2={}
function tradeWarAllianceSetTroopDialogTab2:new(troopIdx,tType,tradeData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
    nc.troopIdx = troopIdx
    nc.tType = tType -- 1=护航 2=掠夺 3=查看剩余部队
	nc.type = 0
    nc.oceanTanks={{},{},{},{},{},{}}
    nc.oceanWarHero={0,0,0,0,0,0}
    nc.oceanWarAI={0,0,0,0,0,0}
    nc.oceanWarEquip=0
    nc.oceanWarPlane=nil
    nc.oceanWarEquipSkill=nil
    nc.currentShow=1
    nc.tradeData = tradeData
    nc.forbidSysTb = tradeData["tinfo"..troopIdx] and tradeData["tinfo"..troopIdx].sys or nil
    nc.initShowForbid = nil

    G_ap("public/tradeWar/tradeWarSetTroopImage")
	return nc
end

function tradeWarAllianceSetTroopDialogTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    if self.tType == 1 then
        self.type = G_FIGHT_TYPE_tradeWar_aTrade1 + self.troopIdx - 1
    elseif self.tType == 2 then
        self.type = G_FIGHT_TYPE_tradeWar_aRob1 + self.troopIdx - 1
    elseif self.tType == 3 then
        self.type = G_FIGHT_TYPE_tradeWar_other1 + self.troopIdx - 1
        self.noTouch = true
    end

	self:initTabLayer()
	return self.bgLayer
end

function tradeWarAllianceSetTroopDialogTab2:initTabLayer()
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
    self.startPosY = G_SH-G_is5x(250,220)
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback,nil,nil,self.noTouch,self.startPosY,{isTradeWarShow=true})
    if self.tType ~= 3 and self.forbidSysTb and #self.forbidSysTb > 0 then
        tradeWarVoApi:forbidSystemToEditTroopsLayer(self.type, self.forbidSysTb)
    end
    if self.tType ~= 3 then
        self:initSaveBtn()
    end
end

function tradeWarAllianceSetTroopDialogTab2:initSaveBtn()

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
    saveBtn:setPosition(520,G_troopsBtnY2)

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
    formationBtn:setPosition(ccp(120,G_troopsBtnY2))

    local saveMenu=CCMenu:create()
    saveMenu:addChild(saveBtn)
    saveMenu:addChild(formationBtn)
    saveMenu:setPosition(0,0)
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.bgLayer:addChild(saveMenu,3)

    if self.tType == 1 then
        local function showForbidHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:showForbidSystem()
        end
        local forbidBtn=GetButtonItem6("tradeWar_troop_forbid1.png",showForbidHandler)
        forbidBtn:setPosition(ccp(20+G_getW(forbidBtn)/2,self.startPosY-G_getH(forbidBtn)/2-20))
        saveMenu:addChild(forbidBtn)
    end
end

function tradeWarAllianceSetTroopDialogTab2:tick()
end

function tradeWarAllianceSetTroopDialogTab2:saveHandler(callback,refreshFlag)

    local num = 0
    for k,v in pairs(tankVoApi:getTanksTbByType(self.type)) do
        if SizeOfTable(v)==0 then
            num = num + 1
        end
    end
    if num == 6 then
        G_showTipsDialog(getlocal("needFleet"))
        if refreshFlag == true then
            self:refresh()
        end
        if callback then
            callback()
        end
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

        if self.tType == 1 then
            tradeWarVoApi:initAllianceTradeTroopData()
        end

        G_showTipsDialog(getlocal("save_success"))

        self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))

        self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))
        heroVoApi:setTroopsByTb(self.oceanWarHero)

        self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
        AITroopsFleetVoApi:setAITroopsTb(self.oceanWarAI)

        self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)

        self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)

        self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)

        if self.tType == 1 then
            eventDispatcher:dispatchEvent("tradeWar.main.refresh1",{tab=1, rType="troop"})
        else
            eventDispatcher:dispatchEvent("tradeWar.aTradeSetRob.refresh",{troopIdx=self.troopIdx})
        end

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
            local tb={fleetinfo=fleetInfo,hero=hero,equip=equipId,plane=planePos,sequipSkill=equipSkillStr,at=aiTb,heroList=heroList}
            tb.idx = self.troopIdx
            if self.tType == 1 then
                tb.sys = self.forbidSysTb
                tradeWarVoApi:requestAllianceTradeSetTroop(setinfoHandler,tb)
            else
                tb.targetid = self.tradeData.zid.."-"..self.tradeData.aid.."-"..self.tradeData.slot.."-"..self.tradeData.trade.bs
                tradeWarVoApi:requestAllianceRobSetTroop(setinfoHandler,tb,self.parent)
            end
        end
    end

    -- local isChangeFleet=self:isChangeFleet()
    -- if isChangeFleet==false then
    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),28)
    -- else
        saveCallback()
    -- end
end

function tradeWarAllianceSetTroopDialogTab2:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local isSame=tankVoApi:checkFleetChanged(self.oceanWarTanks,fleetInfo)
    local hero1=heroVoApi:getBindFleetHeroList(self.oceanWarHero,self.oceanWarTanks,self.type,false)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.type,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)
    local isSameOther=GF_isChangeTroops(self.type)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false
    else
        return true
    end
end

function tradeWarAllianceSetTroopDialogTab2:setTanksRestore()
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

function tradeWarAllianceSetTroopDialogTab2:refresh()
    self:setTanksRestore()
    superEquipVoApi:setTmpEquip(nil,self.type)
    redEquipVoApi:setTmpEquipSkill(nil)
    planeVoApi:setTmpEquip(nil,self.type)
    warAirShipTroopsVoApi:setTempAirShipId(self.type, nil)
    AITroopsFleetVoApi:clearAITroops()
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.oceanWarTanks,self.oceanWarHero,self.oceanWarEquip,self.oceanWarPlane,self.oceanWarEquipSkill,self.oceanWarAI)  
end

function tradeWarAllianceSetTroopDialogTab2:refreshTroops()
    self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
    tankVoApi:setOtherWarTempTanks(self.type,self.oceanWarTanks)
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.oceanWarTanks,self.oceanWarHero,self.oceanWarEquip,self.oceanWarPlane,self.oceanWarEquipSkill,self.oceanWarAI)  
end

function tradeWarAllianceSetTroopDialogTab2:showForbidSystem()
    if self.tType == 3 then
        do return end
    end
    local function selectCallBack(selectTb)
        if selectTb then
            self.forbidSysTb = selectTb
            tradeWarVoApi:forbidSystemToEditTroopsLayer(self.type, selectTb)
        end
    end
    tradeWarVoApi:showForbidSystemSD(self.layerNum+1,self,selectCallBack,self.tradeData,self.forbidSysTb)
end

function tradeWarAllianceSetTroopDialogTab2:checkIfShowForbid()
    if self.tType == 2 then
        do return end
    end
    if self.forbidSysTb and #self.forbidSysTb > 0 then
        self.initShowForbid = true
    end
    if self.oceanWarTanks then
        for k, v in pairs(self.oceanWarTanks) do
            if v[1] and v[2] > 0 then
                self.initShowForbid = true
                break
            end
        end
    end
    if self.initShowForbid ~= true then
        self.initShowForbid = true
        self:showForbidSystem()
    end
end

function tradeWarAllianceSetTroopDialogTab2:dispose()

    if G_editLayer and G_editLayer[self.type] and G_editLayer[self.type].dispose then
        G_editLayer[self.type]:dispose()
    end

    if self.tType == 2 then -- 掠夺设置部队，关闭界面清除数据
        tankVoApi:clearOtherTroops(self.type)
        heroVoApi:clearOtherHeroTroops(self.type)
        AITroopsFleetVoApi:setAITroopsByType(self.type, {0,0,0,0,0,0})
        superEquipVoApi:clearOtherEquipTroops(self.type)
        planeVoApi:clearOtherPlaneTroops(self.type)
        redEquipVoApi:clearBattleEquipSkill(self.type)
        warAirShipTroopsVoApi:setAirShipId(self.type, nil)
        mechaTroopsVoApi:setMechaId(self.type, nil)
    end

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

    G_rp("public/tradeWar/tradeWarSetTroopImage")
end
