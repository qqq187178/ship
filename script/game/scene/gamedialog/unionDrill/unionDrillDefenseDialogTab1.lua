-- 联合军演 设置防守部队
unionDrillDefenseDialogTab1={}

function unionDrillDefenseDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.type=G_troopType_unionDrill1

    self.formationBtn=nil

    self.currentShow=1

    self.localFleet={{},{},{},{},{},{}}
    self.localHero={0,0,0,0,0,0}
    self.localAI={0,0,0,0,0,0}
    self.localEquip=0
    self.localPlane=nil
    self.localEquipSkill=nil
    
    return nc
end

function unionDrillDefenseDialogTab1:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    self:initTabLayer()
    self:doUserHandler()

    return self.bgLayer
end

function unionDrillDefenseDialogTab1:initTabLayer()

    local function callback(flag)
        self.currentShow=flag+1
    end
    self.localFleet = G_clone(tankVoApi:getTanksTbByType(self.type))
    self.localHero = G_clone(heroVoApi:getUnionDrillHeroList())
    self.localAI=AITroopsFleetVoApi:getAITroopsByType(self.type)
    self.localEquip = superEquipVoApi:getBattleEquip(self.type)
    self.localPlane = planeVoApi:getBattleEquip(self.type)
    self.localEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback)
    self:initSaveBtn()
    self:initFormationBtn()
end

function unionDrillDefenseDialogTab1:initSaveBtn()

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
    self.saveBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("arena_save"), G_UI_Btn5, G_UI_Btn5, save, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
end

function unionDrillDefenseDialogTab1:saveHandler(callback)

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
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("allianceWarNoArmy"),nil,self.layerNum+1,nil)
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

    local function setinfoHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
            self.localFleet=G_clone(tankVoApi:getTanksTbByType(self.type))
            local heroList=heroVoApi:getTroopsHeroList()
            heroVoApi:setUnionDrillHeroList(heroList)
            self.localHero=G_clone(heroVoApi:getUnionDrillHeroList())

            local aiTb=AITroopsFleetVoApi:getAITroopsTb()
            AITroopsFleetVoApi:setAITroopsByType(self.type, aiTb)
            self.localAI=G_clone(aiTb)
            local equipId = superEquipVoApi:getTmpEquip()
            equipId = superEquipVoApi:getMasterStrForBattle(equipId)
            superEquipVoApi:setBattleEquip(self.type,equipId)
            self.localEquip = equipId
            local planePos = planeVoApi:getTmpEquip()
            planeVoApi:setBattleEquip(self.type,planePos)
            self.localPlane = planePos
            local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
            redEquipVoApi:setBattleEquipSkill(self.type,equipSkillStr)
            self.localEquipSkill = equipSkillStr

            GF_saveTemTroops(self.type)
            if callback then
                callback()
            end
        end
    end
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.type)
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
    local aiTb=AITroopsFleetVoApi:getAITroopsTb()
    local function saveCallback()
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        if equipId2 ~= -1 then
            socketHelper:unionDrillSaveDefense(setinfoHandler,unionDrillVoApi:getMyRoomId(),fleetInfo,hero,equipId2,planePos,equipSkillStr,aiTb)
        end
    end
    local isChangeFleet=self:isChangeFleet()
    if isChangeFleet==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
    else
        saveCallback()
    end
end

function unionDrillDefenseDialogTab1:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self.localFleet,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.localHero,self.localFleet,self.type,false)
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

function unionDrillDefenseDialogTab1:initFormationBtn()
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
    G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, showFormation, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})

end

function unionDrillDefenseDialogTab1:doUserHandler()

end

function unionDrillDefenseDialogTab1:refresh()
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.localFleet,self.localHero,self.localEquip,self.localPlane,self.localEquipSkill,self.localAI)  
end

function unionDrillDefenseDialogTab1:dispose()

    heroVoApi:clearTroops()
    superEquipVoApi:setTmpEquip(nil)
    redEquipVoApi:setTmpEquipSkill(nil)
    AITroopsFleetVoApi:clearAITroops()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer=nil
    self = nil

end




