BossBattleDialogTab3={}

function BossBattleDialogTab3:new( ... )
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.parent=nil
    self.selectedIndex = nil
    nc.bossSuperEquip = nil
    return nc
end

function BossBattleDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    -- 存储初始化时的超级装备
    self.bossSuperEquip = superEquipVoApi:getBattleEquip(12)
    -- 存储初始化时的超级装备
    self.bossPlanePos = planeVoApi:getTmpEquip(12)
    self.bossEquipSkill = redEquipVoApi:getTmpEquipSkill()
    self.airShipId=warAirShipTroopsVoApi:getTempAirShipId(12)
    return self.bgLayer
end


function BossBattleDialogTab3:checkIfHadNoSavedTroops()
    local tanks=G_clone(tankVoApi:getTanksTbByType(12))
    for i=1,6 do
        local t1 = tanks[i]
        local t2 = self.bossTanks[i]
        local s1 = SizeOfTable(t1)
        local s2 = SizeOfTable(t2) 
        if s1 ~= s2 then
            return true
        elseif s1 == 2 then
            if t1[1] ~= t2[1] then -- 种类不同
                return true
            elseif t1[2] ~= t2[2] then -- 个数不同
                return true
            end
        end
    end

    local heros=heroVoApi:getTroopsHeroList()
    if heros ~= nil then
        for k,v in pairs(heros) do
            print(k,v)
        end
    end

    if heros ~= nil and self.bossHeros ~= nil then
        for i=1,6 do
            local t1 = heros[i]
            local t2 = self.bossHeros[i]
            if t1 ~= t2 then
                print("英雄队列发生了改变: ", t1, t2)
                return true
            end
        end
    else
        local herosLen = 0
        local bossHerosLen = 0
        if heros ~= nil then 
            for k,v in pairs(heros) do
                if v and v > 0 then
                    herosLen = herosLen + 1
                end
            end
        end
        
        if self.bossHeros ~= nil then 
            for k,v in pairs(self.bossHeros) do
                if v and v > 0 then
                    bossHerosLen = bossHerosLen + 1
                end
            end
        end

        if herosLen ~= bossHerosLen then
            return true
        end
    end

    -- 判断是否更改超级装备
    if superEquipVoApi:getTmpEquip()~=self.bossSuperEquip then
        return true
    end
    if planeVoApi:getTmpEquip()~=self.bossPlanePos then
        return true
    end
    if redEquipVoApi:getTmpEquipSkill()~=self.bossEquipSkill then
        return true
    end
    if warAirShipTroopsVoApi:getTempAirShipId(12)~=self.airShipId then
        return true
    end
    return false
end


function BossBattleDialogTab3:resetTroops()
    tankVoApi.bossbattleTanks= G_clone(self.bossTanks)
    heroVoApi:setBossHeroList(self.bossHeros)
    superEquipVoApi:setTmpEquip(self.bossSuperEquip)
    planeVoApi:setTmpEquip(self.bossPlanePos)
    redEquipVoApi:setTmpEquipSkill(self.bossEquipSkill)
    AITroopsFleetVoApi:setAITroopsTb(self.aiTb)
    warAirShipTroopsVoApi:setTempAirShipId(12, self.airShipId)
    G_updateSelectTankLayer(12,self.bgLayer,self.layerNum,self.selectedIndex+1,self.bossTanks,self.bossHeros,self.bossSuperEquip,self.bossPlanePos,nil, self.at, self.airShipId) 
end

function BossBattleDialogTab3:saveTroop()
    local isEableAttack=true
    local num=0;
    for k,v in pairs(tankVoApi:getTanksTbByType(12)) do
        if SizeOfTable(v)==0 then
            num=num+1;
        end
    end
    if num==6 then
        isEableAttack=false
    end
    if isEableAttack==false then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("arena_noTroops"),nil,self.layerNum+1,nil)
        do return end
    end

    if self:judgeFight() then
        do
            return
        end
    end

    local hTb=nil
    if heroVoApi:isHaveTroops() then
        hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(12))
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos = planeVoApi:getTmpEquip()
    local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
    local aiTb=AITroopsFleetVoApi:getAITroopsTb()
    local function callback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),30)
            self.bossTanks=nil
            self.bossTanks={}
            self.bossTanks=G_clone(tankVoApi:getTanksTbByType(12))
            heroVoApi:setBossHeroList(hTb)
            self.bossHeros=G_clone(hTb)
            superEquipVoApi:setBattleEquip(12,equipId)
            self.bossSuperEquip = equipId
            planeVoApi:setBattleEquip(12,planePos)
            self.bossPlanePos = planePos
            redEquipVoApi:setBattleEquipSkill(12,equipSkillStr)
            self.bossEquipSkill = equipSkillStr
            AITroopsFleetVoApi:setAITroopsByType(12, aiTb)
            self.aiTb=aiTb
            GF_saveTemTroops(12)
            self.airShipId=warAirShipTroopsVoApi:getTempAirShipId(12)

            G_updateSelectTankLayer(12,self.bgLayer,self.layerNum,self.selectedIndex+1,self.bossTanks,self.bossHeros,equipId,planePos) 
            if sData.data.worldboss then
                BossBattleVoApi:onRefreshData(sData.data.worldboss)
            end
        end
    end
    local equipId2 = superEquipVoApi:getMasterStrForBattle(equipId)
    if equipId2 ~= -1 then
        socketHelper:BossBattleSettroops(tankVoApi:getTanksTbByType(12),callback,hTb,BossBattleVoApi:getAttackSelf(),equipId2,planePos,equipSkillStr,aiTb)  
    end   
end

function BossBattleDialogTab3:initTableView()
    local function updateSelect(index)
        self.selectedIndex = index
    end

    if self.selectedIndex == nil then
        self.selectedIndex = 0
    end

    self.bossTanks=G_clone(tankVoApi:getTanksTbByType(12))
    self.bossHeros=G_clone(heroVoApi:getBossHeroList())
	G_addSelectTankLayer(12,self.bgLayer,self.layerNum,updateSelect)

    local function save()
        return self:saveTroop()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("arena_save"), G_UI_Btn5, G_UI_Btn5, save, {anchorCcp=ccp(0.5, 0.5), touchNum=4})

end

function BossBattleDialogTab3:judgeFight()
    local bestTab2={}
    local allfight1=0
    local allfight2=0
    for k,v in pairs(self.bossTanks) do
        if SizeOfTable(v)>0 then
            local fight=tankVoApi:getBestTanksFighting(v[1],v[2])
            allfight1=allfight1+fight
        end
    end
    for k,v in pairs(tankVoApi:getTanksTbByType(12)) do
        if SizeOfTable(v)>0 then
            local fight=tankVoApi:getBestTanksFighting(v[1],v[2])
            allfight2=allfight2+fight
        end
    end
    local isLow = false

    if allfight1>allfight2 then
        local hTb=nil
            if heroVoApi:isHaveTroops() then
            hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(12))
        end
        local equipId = superEquipVoApi:getTmpEquip()
        local planePos = planeVoApi:getTmpEquip()
        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        local function gosave()
            local function callback(fn,data)
                local ret,sData =base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),30)
                    heroVoApi:setBossHeroList(hTb)
                    self.bossTanks=nil
                    self.bossTanks={}
                    self.bossTanks=G_clone(tankVoApi:getTanksTbByType(12))
                    self.bossHeros=G_clone(hTb)
                    superEquipVoApi:setBattleEquip(12,equipId)
                    self.bossSuperEquip = equipId
                    planeVoApi:setBattleEquip(12,planePos)
                    self.bossPlanePos = planePos
                    redEquipVoApi:setBattleEquipSkill(12,equipSkillStr)
                    self.bossEquipSkill = equipSkillStr
                    AITroopsFleetVoApi:setAITroopsByType(12, aiTb)
                    self.aiTb=aiTb
                    GF_saveTemTroops(12)
                    self.airShipId=warAirShipTroopsVoApi:getTempAirShipId(12)
                    G_updateSelectTankLayer(12,self.bgLayer,self.layerNum,self.selectedIndex+1,self.bossTanks,self.bossHeros,equipId,planePos) 
                    if sData.data.worldboss then
                        BossBattleVoApi:onRefreshData(sData.data.worldboss)
                    end
                end
            end
            local equipId2 = superEquipVoApi:getMasterStrForBattle(equipId)
            if equipId2 ~= -1 then
                socketHelper:BossBattleSettroops(tankVoApi:getTanksTbByType(12),callback,hTb,BossBattleVoApi:getAttackSelf(),equipId2,planePos,equipSkillStr,aiTb)
            end
        end

        local function cancelCallBack()
           self:resetTroops()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gosave,getlocal("dialog_title_prompt"),getlocal("arena_powerLow"),nil,self.layerNum+1,nil,nil,cancelCallBack)
        isLow = true
    end

    return isLow

end

function BossBattleDialogTab3:clearTouchSp()
    for i=1,6,1 do
        local spA=self.bgLayer:getChildByTag(i):getChildByTag(2)
        if spA~=nil then
            spA:removeFromParentAndCleanup(true)
        end
    end
    for k,v in pairs(tankVoApi:getTanksTbByType(12)) do
        local sp=self.bgLayer:getChildByTag(k)
        if v[1]~=nil and v[2]~=nil then
            G_addTouchSp(12,sp,v[1],v[2],self.layerNum,self.bgLayer,1)
        end
     end

end

function BossBattleDialogTab3:tick()
    -- 判断繁荣度是否变化
    if base.switchBoom==1 and base.boomTroops==1 then
        if self.bgLayer then
            -- 总带兵量
            local totalTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11055),"CCLabelTTF")
            if totalTroopsNumLb then
                totalTroopsNumLb:setString(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(12)}))
            end
            -- 繁荣度带兵量
            local boomTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11056),"CCLabelTTF")
            if boomTroopsNumLb then
                local boomTroops = boomVoApi:getTroopsAdd()
                boomTroopsNumLb:setString("+"..boomTroops)
            end
            -- 检测带兵量是否变化
            local flag = G_checkTroopsChanged(12,self.bgLayer,self.layerNum+1)
            if flag == true then
                self.bossTanks=G_clone(tankVoApi:getTanksTbByType(12))
                self:saveTroop()
            end
        end
    end
end

function BossBattleDialogTab3:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.layerNum=nil
    self.bossTank=nil
    self.bossHeros=nil
    self.selectedIndex = nil
    heroVoApi:clearTroops()
end


