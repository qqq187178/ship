
-- 异能塔 设置阵型
alienTowerSetTroopDialog=commonDialog:new()

function alienTowerSetTroopDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.troopType=G_FIGHT_TYPE_YNT
    nc.currentShow=1

    return nc
end

--设置对话框里的tableView
function alienTowerSetTroopDialog:initTableView()

    -- self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    -- self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95)
    -- self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-125))

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local function callback(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(self.troopType,self.bgLayer,self.layerNum,callback)

    local function attackHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:attackHandler()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("RankScene_attack"), G_UI_Btn5, G_UI_Btn5, attackHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=4})

    local function watchHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local troop = G_saveBeforeDisplayOther(self.troopType)
        local function closeCallBack()
            G_updateSelectTankLayer(self.troopType,self.bgLayer,self.layerNum,self.currentShow,troop.troops,troop.hero,troop.equip,troop.plane,troop.sequipSkill)
        end
        alienArmsVoApi:showTroopInfoSmallDialog(self.layerNum+1,self,closeCallBack)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("alliance_list_check_info"), G_UI_Btn5, G_UI_Btn5, watchHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=4})
end

function alienTowerSetTroopDialog:attackHandler(callback)
    -- if greatRouteVoApi:checkSignUp()==false then
    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_setTroop_prompt_1"),28)
    --     do return end
    -- end

    local isEable=true
    -- 舰队为空的数量
    local num=0;
    local type=self.troopType
    for k,v in pairs(tankVoApi:getTanksTbByType(type)) do
        if SizeOfTable(v)==0 then
            num=num+1
        end
    end
    if num==6 then
        isEable=false
    end
    if isEable==false then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("allianceWarNoArmy"),nil,self.layerNum+1,nil)
        do return end
    end

    -- 检测带兵量是否变化
    local changeFlag = G_checkTroopsChanged(self.troopType,self.bgLayer,self.layerNum)
    if changeFlag==true then
        if self.bgLayer then
            -- 总带兵量
            local totalTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11055),"CCLabelTTF")
            if totalTroopsNumLb then
                totalTroopsNumLb:setString(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(self.troopType)}))
            end
            -- 繁荣度带兵量
            local boomTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11056),"CCLabelTTF")
            if boomTroopsNumLb then
                local boomTroops = boomVoApi:getTroopsAdd()
                boomTroopsNumLb:setString("+"..boomTroops)
            end
        end
    end

    local function setinfoHandler(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData.data.report then
                local function closeHandler(isVictory)
                    self:close()
                    if isVictory==true then
                        local previousLayerNum = alienArmsVoApi:getTowerLayerNum()-1
                        if alienArmsVoApi:checkHasStarShop(previousLayerNum)==true then
                            alienArmsVoApi:showTowerBuyBuffSmallDialog(self.layerNum)
                        end
                    end
                    eventDispatcher:dispatchEvent("alienTower.main.refresh")
                end
                local battleData={}
                battleData.data={}
                battleData.data.report=sData.data.report
                battleData.greatRouteShowReward = closeHandler
                battleScene:initData(battleData,self.layerNum + 1)
            end
        end
    end
    local fleetInfo=tankVoApi:getTanksTbByType(self.troopType)
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.troopType)
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local equipSkillStr=redEquipVoApi:getTmpEquipSkill()
    local aitroops
    if AITroopsFleetVoApi:isHaveAITroops() then
        local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        aitroops = AITroopsFleetVoApi:getBindFleetAITroopsList(aiTb, fleetInfo, self.troopType)
    end
    local function atkHandler()
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        if equipId2 ~= -1 then
            socketHelper:alienTowerAttack(setinfoHandler,fleetInfo,hero,equipId2,planePos,alienArmsVoApi:getTowerLayerNum(),alienArmsVoApi:getSelectedDifficult(),equipSkillStr,aitroops)
        end

    end
    atkHandler()

    -- local isChangeFleet=self:isChangeFleet()
    -- if isChangeFleet==false then
    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
    -- else
    --     saveCallback()
    -- end
end

function alienTowerSetTroopDialog:dispose()

    tankVoApi:clearTanksTbByType(self.troopType)
    heroVoApi:clearTroops()
    superEquipVoApi:setBattleEquip(self.troopType,nil)
    planeVoApi:setBattleEquip(self.troopType,nil)
    warAirShipTroopsVoApi:setAirShipId(self.troopType, nil)
    mechaTroopsVoApi:setMechaId(self.troopType, nil)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end
