--军团锦标赛军团战个人设置部队页面
championshipWarAllianceTroopDialog = commonDialog:new()

function championshipWarAllianceTroopDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function championshipWarAllianceTroopDialog:doUserHandler()
    self.type = 46
    self:reInitTroop()
end

function championshipWarAllianceTroopDialog:reInitTroop()
    self.allianceWarTrooop = G_clone(tankVoApi:getTanksTbByType(self.type)) --坦克
    self.allianceWarHero = G_clone(heroVoApi:getChampionshipWarHeroTb()) --将领
    self.allianceWarAI = G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type)) --AI
    tankVoApi:setChampionshipWarTempTanks(G_clone(tankVoApi:getTanksTbByType(self.type)))
    self.allianceWarEmblem = superEquipVoApi:getBattleEquip(self.type)
    self.allianceWarPlane = planeVoApi:getBattleEquip(self.type)
    self.allianceWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)
end

function championshipWarAllianceTroopDialog:initTableView()
    self.panelLineBg:setVisible(false)
    
    local troopLayer = CCLayer:create()
    troopLayer:setPosition(0, 0)
    self.bgLayer:addChild(troopLayer)
    self.troopLayer = troopLayer
    G_addSelectTankLayer(self.type, self.troopLayer, self.layerNum)
    
    local settroopTipLb = GetTTFLabelWrap(getlocal("championshipWar_settroop_tip"), G_textFSize, CCSize(G_VisibleSizeWidth- 110, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    settroopTipLb:setAnchorPoint(ccp(0,0.5))
    settroopTipLb:setColor(G_ColorRed)
    settroopTipLb:setPosition(30, G_textY+25)
    self.troopLayer:addChild(settroopTipLb)
    
    local btnScale, priority, btnFontSize = 1, -(self.layerNum - 1) * 20 - 4, 25

    --属性总览
    local function switchHandler()
        championshipWarVoApi:showAttTotalDialog(self.layerNum+1)
    end
    G_createBotton(self.bgLayer, ccp(G_VisibleSizeWidth - 60 , G_textY+25), nil, "champ_attBtn.png","champ_attBtn_down.png","champ_attBtn_down.png", switchHandler, btnScale, priority)
    
    --阵型
    local function formationHandler(tank, hero)
        
    end
    self.formationBtn = G_getFormationBtn(self.troopLayer, self.layerNum, 1, self.type, formationHandler, ccp(G_VisibleSizeWidth / 2 - 220, G_troopsBtnY), priority, btnScale)

    --保存部队
    local function saveTroop()
        self:saveHandler()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth / 2 + 220,G_troopsBtnY), getlocal("setFleet"), G_UI_Btn5, G_UI_Btn5, saveTroop, {anchorCcp=ccp(0.5, 0.5), touchNum=6})
end

function championshipWarAllianceTroopDialog:close(hasAnim)
    local flag = championshipWarVoApi:isCanSetTroop()
    local changeFlag, costTanks = self:isChangeTroop()
    if flag == 1 and changeFlag == true then
        local function onConfirm()
            local function saveBack()
                self:close2(hasAnim)
            end
            self:saveHandler(saveBack)
        end
        local function onCancle()
            self:close2(hasAnim)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), getlocal("world_war_set_changed_fleet"), nil, self.layerNum + 1, nil, nil, onCancle)
    else
        self:close2(hasAnim)
    end
end

function championshipWarAllianceTroopDialog:saveHandler(callback)
    local flag = championshipWarVoApi:isCanSetTroop()
    if flag ~= 1 then
        if flag == -1 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_set_troop_toooften"), 30)
        elseif flag == 0 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notset_troop"), 30)
        end
        do return end
    end
    
    local isEable = true
    local num = 0
    local tankTb = tankVoApi:getTanksTbByType(self.type)
    for k, v in pairs(tankTb) do
        if SizeOfTable(v) == 0 then
            num = num + 1
        end
    end
    if num == 6 then
        isEable = false
    end
    if isEable == false then
        smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("allianceWarNoArmy"), nil, self.layerNum + 1, nil)
        do return end
    end
    
    local function setinfoHandler(troopsReward)
        local tipsStr = getlocal("save_success")
        if troopsReward then
            local rewardTb = FormatItem(troopsReward)
            for k, v in pairs(rewardTb) do
                G_addPlayerAward(v.type, v.key, v.id, v.num, nil, true)
            end
            tipsStr = getlocal("save_success") .. "," .. getlocal("championshipWar_grantGoldTips")
        end
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipsStr, 30)
        local heroList = heroVoApi:getTroopsHeroList()
        heroVoApi:setChampionshipWarHeroTb(heroList)
        --AI部队
        local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        AITroopsFleetVoApi:setAITroopsByType(self.type, aiTb)
        local emblemID = superEquipVoApi:getTmpEquip(self.type)
        superEquipVoApi:setBattleEquip(self.type, emblemID)
        local planePos = planeVoApi:getTmpEquip()
        planeVoApi:setBattleEquip(self.type, planePos)
        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        redEquipVoApi:setBattleEquipSkill(self.type,equipSkillStr)
        self:reInitTroop()
    end
    local tankTb = tankVoApi:getTanksTbByType(self.type)
    local hero = nil
    if heroVoApi:isHaveTroops() == true then
        local heroList = heroVoApi:getTroopsHeroList()
        hero = heroVoApi:getBindFleetHeroList(heroList, tankTb, self.type)
    end

    local aitroops
    if AITroopsFleetVoApi:isHaveAITroops() then
        local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        aitroops = AITroopsFleetVoApi:getBindFleetAITroopsList(aiTb, tankTb, self.type)
    end

    GF_saveTemTroops(self.type)

    local emblemID = superEquipVoApi:getTmpEquip(self.type)
    local planePos = planeVoApi:getTmpEquip()
    local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
    local function saveCallback()
        championshipWarVoApi:championshipWarSetTroops(tankTb, hero, emblemID, planePos, aitroops, setinfoHandler,equipSkillStr)
    end
    local isChangeTroop, costTanks = self:isChangeTroop()
    if isChangeTroop == false then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("world_war_no_change_save"), 30)
    else
        if costTanks and SizeOfTable(costTanks) > 0 then
            smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png", CCSizeMake(550, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), true, self.layerNum + 1, saveCallback, costTanks, self.type)
        else
            saveCallback()
        end
    end
end

function championshipWarAllianceTroopDialog:isChangeTroop()
    local tankTb = tankVoApi:getTanksTbByType(self.type)
    local costTanks, isSame = tankVoApi:setFleetCostTanks(self.allianceWarTrooop, tankTb)
    
    local hero1 = heroVoApi:getBindFleetHeroList(self.allianceWarHero, self.allianceWarTrooop, self.type, false)
    local heroList = heroVoApi:getTroopsHeroList()
    local hero2 = heroVoApi:getBindFleetHeroList(heroList, tankTb, self.type, false)
    local isSameHero = heroVoApi:isSameHero(hero1, hero2)

    local isSameOther=GF_isChangeTroops(self.type)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false,costTanks
    else
        return true,costTanks
    end
end

--恢复原来的保存部队
function championshipWarAllianceTroopDialog:restoreTroop()
    for id = 1, 6 do
        if self.allianceWarTrooop and self.allianceWarTrooop[id] and self.allianceWarTrooop[id][1] then
            local tid = self.allianceWarTrooop[id][1]
            local num = self.allianceWarTrooop[id][2] or 0
            tankVoApi:setTanksByType(self.type, id, tid, num)
        else
            tankVoApi:deleteTanksTbByType(self.type, id)
        end
        
        if self.allianceWarHero then --将领
            local hid = self.allianceWarHero[id]
            if hid then
                heroVoApi:setChampionshipWarHeroByPos(id, hid)
            else
                heroVoApi:clearChampionshipWarHeroTb()
            end
        end

        if self.allianceWarAI then --将领
            local aid = self.allianceWarAI[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, self.type)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, self.type)
            end
        end
    end
    superEquipVoApi:setBattleEquip(self.type, self.allianceWarEmblem)
    planeVoApi:setBattleEquip(self.type, self.allianceWarPlane)
    tankVoApi:setChampionshipWarTempTanks(G_clone(tankVoApi:getTanksTbByType(self.type)))
    redEquipVoApi:setBattleEquipSkill(self.type,self.allianceWarEquipSkill)
end

function championshipWarAllianceTroopDialog:dispose()
    AITroopsFleetVoApi:clearAITroops()
    self:restoreTroop()
    self.type = nil
    self.allianceWarTrooop = nil
    self.allianceWarHero = nil
    self.allianceWarAI = nil
    self.allianceWarEmblem = nil
    self.allianceWarPlane = nil
    if G_editLayer[self.type] and G_editLayer[self.type].dispose then
        G_editLayer[self.type]:dispose()
    end
end
