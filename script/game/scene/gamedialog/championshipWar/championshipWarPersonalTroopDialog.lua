--军团锦标赛个人战设置部队页面
championshipWarPersonalTroopDialog = commonDialog:new()

function championshipWarPersonalTroopDialog:new(diffId,preDialog,autoFlag)
    local nc = {
        diffId = diffId,
        preDialog = preDialog,
        autoFlag = autoFlag -- 自动战斗的标识
    }
    
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function championshipWarPersonalTroopDialog:doUserHandler()
    self.panelLineBg:setVisible(false)

    self.type = 45
    if self.diffId then
        championshipWarVoApi:setAttackCheckpointDiffId(self.diffId)
    end
    --进入设置部队前将之前的部队数据清空，每次都重新设置部队
    tankVoApi:clearTanksTbByType(self.type)
    heroVoApi:clearChampionshipWarPersonalHeroTb()
    superEquipVoApi:setBattleEquip(self.type, nil)
    planeVoApi:setBattleEquip(self.type, nil)
end

function championshipWarPersonalTroopDialog:initTableView()    
    G_addSelectTankLayer(self.type, self.bgLayer, self.layerNum)
    
    local btnScale, priority, btnFontSize, zorder = 1, -(self.layerNum - 1) * 20 - 4, 25,3
    --属性总览
    local function switchHandler()
        championshipWarVoApi:showAttTotalDialog(self.layerNum+1)
    end
    G_createBotton(self.bgLayer, ccp(G_VisibleSizeWidth - 60, G_textY+20), nil, "champ_attBtn.png","champ_attBtn_down.png","champ_attBtn_down.png", switchHandler, btnScale, priority)

    --挑战
    local function attack()
        local state = championshipWarVoApi:getWarState()
        if state ~= 10 then --不在个人战期间
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
            do return end
        end
        local checkpointId = championshipWarVoApi:getCurrentCheckpointId()
        local function attackHandler()
            if self.preDialog and self.preDialog.close then
                self.preDialog:close()
            end
            self:close()
        end
        local function battleResultHandler(isVictory) --如果战斗胜利则在战斗结算页面关闭后弹出每五关的奖励页面
            print("~~~~~~~~`battleResultHandler: ", isVictory)
            if isVictory ~= true then
                eventDispatcher:dispatchEvent("championshipWarPersonalDialog.refreshUI")
                do return end
            end
            local function refresh() --刷新一些页面
                eventDispatcher:dispatchEvent("championshipWarPersonalDialog.refreshUI", {refreshType = 3})
            end
            local warCfg = championshipWarVoApi:getWarCfg()
            if checkpointId > 0 and checkpointId % warCfg.extraStageReward == 0 then --达到5关标准
                championshipWarVoApi:showFiveStageRewardDialog(true, self.layerNum + 1, refresh)
            else
                refresh()
            end
        end
        local fleetinfo = tankVoApi:getTanksTbByType(self.type)
        local num = 0
        for k, v in pairs(fleetinfo) do
            local tankId, tankNum = v[1], v[2]
            if tankId and tankNum and tonumber(tankNum) > 0 then
                num = num + 1
            end
        end
        if num == 0 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("allianceWarNoArmy"), 30)
            do return end
        end
        local hero
        if heroVoApi:isHaveTroops() then
            hero = heroVoApi:getMachiningHeroList(fleetinfo)
        end
        local aitroops
        if AITroopsFleetVoApi:isHaveAITroops() then
            aitroops = AITroopsFleetVoApi:getMatchAITroopsList(fleetinfo)
        end
        local emblemID = superEquipVoApi:getTmpEquip(self.type)
        local planePos = planeVoApi:getTmpEquip(self.type)
        local realEmblemId = emblemID --superEquipVoApi:getEquipIdForBattle(emblemID)
        if realEmblemId ~= -1 then
            if self.autoFlag == 1 then -- 自动战斗的逻辑处理
                championshipWarVoApi:personalWarAutoBattle(fleetinfo, hero, realEmblemId, planePos, aitroops, 1, attackHandler, 1, self.layerNum+1)
            else
                championshipWarVoApi:personalWarBattle(checkpointId, fleetinfo, hero, realEmblemId, planePos, aitroops, self.diffId, attackHandler, battleResultHandler)
            end
        end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW*0.5+220,G_troopsBtnY), getlocal("alliance_challenge_fight"), G_UI_Btn5, G_UI_Btn5, attack, {anchorCcp=ccp(0.5, 0.5), touchNum=4})
    --阵型
    local function formationHandler(tank, hero)
        
    end
    self.formationBtn = G_getFormationBtn(self.bgLayer, self.layerNum, 1, self.type, formationHandler, ccp(G_VisibleSizeWidth / 2 - 220, G_troopsBtnY), priority, btnScale)
end

function championshipWarPersonalTroopDialog:dispose()
    self.diffId = nil
    self.preDialog = nil
    self.type = nil
    if G_editLayer[self.type] and G_editLayer[self.type].dispose then
        G_editLayer[self.type]:dispose()
    end
    heroVoApi:clearTroops()
    self.formationBtn = nil
end
