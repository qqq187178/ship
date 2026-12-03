defenceEnemySetTankTab2={}

function defenceEnemySetTankTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	self.parent=nil

    -- self.maskSp=nil
    self.saveTimeLb=nil
    self.leftTimeLb=nil
    self.cannotSaveLb=nil

    self.selectedTabIndex=0
    self.bgLayer1=nil
    self.maxPowerBtn1=nil
    self.defenceEnemyTanks1={{},{},{},{},{},{}}
    self.defenceEnemyHero1={0,0,0,0,0,0}
    self.defenceEnemyAI1={0,0,0,0,0,0}
    self.defenceEnemyEquip1 = nil
    self.defenceEnemyPlane1=nil
    self.defenceEnemyEquipSkill1=nil
    self.currentShow=1

    return nc
end

function defenceEnemySetTankTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.parent=parent

    self:initTableView()
    self:initTabLayer()
    self:doUserHandler()

    return self.bgLayer
end

--设置对话框里的tableView
function defenceEnemySetTankTab2:initTableView()
end

function defenceEnemySetTankTab2:initTabLayer()
    self:initTabLayer1()
    self:initSaveBtn()
    self:initFormationBtn()
end

function defenceEnemySetTankTab2:initTabLayer1()
	self.bgLayer1=CCLayer:create()
    self.bgLayer:addChild(self.bgLayer1,2)

    local function callback(flag)
        self.currentShow=flag+1
    end
    local type=self.selectedTabIndex+G_troopType_defenceEnemy_troop1
    self.defenceEnemyTanks1=G_clone(tankVoApi:getTanksTbByType(type))
    self.maxPowerBtn1=G_addSelectTankLayer(type,self.bgLayer1,self.layerNum,callback)
    self.defenceEnemyHero1=G_clone(heroVoApi:getDefenceEnemyHeroList(self.selectedTabIndex+1))
    self.defenceEnemyAI1=G_clone(AITroopsFleetVoApi:getAITroopsByType(type))
    self.defenceEnemyEquip1 = superEquipVoApi:getBattleEquip(type)
    self.defenceEnemyPlane1 = planeVoApi:getBattleEquip(type)
    self.defenceEnemyEquipSkill1 = redEquipVoApi:getBattleEquipSkill(type)
    tankVoApi:setDefenceEnemyTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))

    self.type = type
end

function defenceEnemySetTankTab2:initSaveBtn()
    local function save()
        if defenceEnemyVoApi:getAcOpenFlag() == 1 then  -- 活动开了就不能设置部队
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb69"),30)
            do return end
        end

        local openSt, openEt = defenceEnemyVoApi:getOpenTimeStage()
        if base.serverTime >= openEt and defenceEnemyVoApi:getAcOpenFlag() == 0 then -- 活动没开
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb3"),30)
            do return end
        end

        self:saveHandler()
    end
    self.saveBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",save,nil,getlocal("arena_save"),25)
    local saveMenu=CCMenu:createWithItem(self.saveBtn)
    saveMenu:setPosition(ccp(520,G_troopsBtnY))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bgLayer:addChild(saveMenu,3)
    
end

function defenceEnemySetTankTab2:saveHandler(callFunc)
    local isCanSetFleet=defenceEnemyVoApi:getIsCanSetFleet(self.selectedTabIndex+1,self.layerNum)
    if isCanSetFleet==true then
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
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
                local type=self.type
                self.defenceEnemyTanks1=G_clone(tankVoApi:getTanksTbByType(type))

                local heroList=heroVoApi:getTroopsHeroList()
                heroVoApi:setDefenceEnemyHeroList(self.selectedTabIndex+1,heroList)
                self.defenceEnemyHero1=G_clone(heroVoApi:getDefenceEnemyHeroList(self.selectedTabIndex+1))

                local aiTb=AITroopsFleetVoApi:getAITroopsTb()
                AITroopsFleetVoApi:setAITroopsByType(type, aiTb)
                self.defenceEnemyAI1=G_clone(aiTb)

                GF_saveTemTroops(type)

                tankVoApi:setDefenceEnemyTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
                
                local equipId = superEquipVoApi:getTmpEquip(type)
                superEquipVoApi:setBattleEquip(type,equipId)
                self.defenceEnemyEquip1 = equipId

                local planePos = planeVoApi:getTmpEquip(type)
                planeVoApi:setBattleEquip(type,planePos)
                self.defenceEnemyPlane1 = planePos
                
                local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
                redEquipVoApi:setBattleEquipSkill(type,equipSkillStr)
                self.defenceEnemyEquipSkill1 = equipSkillStr

                self:tick()
                if callFunc then
                    callFunc()
                end

                if self.parent and self.parent.refreshFunc then
                    self.parent.refreshFunc()
                end
            end
        end
        local fleetInfo=tankVoApi:getTanksTbByType(self.type)

        local wwhero=nil
        if heroVoApi:isHaveTroops()==true then
            local heroList=heroVoApi:getTroopsHeroList()
            wwhero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.type)
        end
        -- 获取设置的超级装备
        local equipId = superEquipVoApi:getTmpEquip(self.type)
        local planePos=planeVoApi:getTmpEquip(self.type)
        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        local at=AITroopsFleetVoApi:getAITroopsTb()

        local bid = defenceEnemyVoApi:getOpenTimes() -- 期数
        local uid = 0 -- 协防的uid

        local function saveCallback()
            local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
            if equipId2 ~= -1 then
                socketHelper:defenceEnemySetTroops(self.selectedTabIndex+1,bid,uid,fleetInfo,wwhero,callback,equipId2,planePos,equipSkillStr,at)
            end
        end

        local isChangeFleet=self:isChangeFleet()
        if isChangeFleet==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
        else
            saveCallback()
        end
    end
end

function defenceEnemySetTankTab2:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:worldWarCostTanks(self.defenceEnemyTanks1,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.defenceEnemyHero1,self.defenceEnemyTanks1,self.type,false)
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

function defenceEnemySetTankTab2:initFormationBtn()
	local tType=self.type
	local function readCallback()
    end
    local formationMenu=G_getFormationBtn(self.bgLayer1,self.layerNum,self.currentShow,tType,readCallback)
end

function defenceEnemySetTankTab2:doUserHandler()
    self:tick()
end

function defenceEnemySetTankTab2:tick()
    if self then
        if defenceEnemyVoApi:getAcOpenFlag() == 1 and self.maxPowerBtn1 then
            self.maxPowerBtn1:setEnabled(false)
        end
    end
end

function defenceEnemySetTankTab2:setTanksRestore()
    local tType=self.type
    for i=1,6 do
        local id=i
        if self.defenceEnemyTanks1 and self.defenceEnemyTanks1[id] and self.defenceEnemyTanks1[id][1] then
            local tid=self.defenceEnemyTanks1[id][1]
            local num=self.defenceEnemyTanks1[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end
        tankVoApi:setDefenceEnemyTempTanks(self.defenceEnemyTanks1)

        if self.defenceEnemyHero1 then
            local hid=self.defenceEnemyHero1[id]
            if hid then
                heroVoApi:setDefenceEnemyHeroByIndex(self.selectedTabIndex+1,id,hid)
            else
                heroVoApi:deleteDefenceEnemyTroopsByIndex(self.selectedTabIndex+1,id)
            end
        end

        if self.defenceEnemyAI1 then
            local aid=self.defenceEnemyAI1[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, tType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, tType)
            end
        end

        if self.defenceEnemyEquip1 then
            superEquipVoApi:setTmpEquip(self.defenceEnemyEquip1,tType)
        end

        if self.defenceEnemyPlane1 then
            planeVoApi:setTmpEquip(self.defenceEnemyPlane1,tType)
            planeVoApi:setBattleEquip(tType,self.defenceEnemyPlane1)
        end

        if self.defenceEnemyEquipSkill1 then
            redEquipVoApi:setTmpEquipSkill(self.defenceEnemyEquipSkill1)
        end
    end
end

function defenceEnemySetTankTab2:updateData()
    heroVoApi:clearTroops()
    self:setTanksRestore()
end
function defenceEnemySetTankTab2:refresh()
	self:updateData()
    G_updateSelectTankLayer(self.type,self.bgLayer1,self.layerNum,self.currentShow)  
    self:tick()
end

function defenceEnemySetTankTab2:dispose()
    self:setTanksRestore()

    self.selectedTabIndex=0
    self.bgLayer1=nil
    self.maxPowerBtn1=nil
    self.defenceEnemyTanks1={{},{},{},{},{},{}}
    self.defenceEnemyHero1={0,0,0,0,0,0}
    self.defenceEnemyAI1={0,0,0,0,0,0}
    self.defenceEnemyEquip1 = nil
    self.defenceEnemyPlane1=nil
    self.defenceEnemyEquipSkill1 = nil
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    -- self.maskSp=nil
    self.saveTimeLb=nil
    self.leftTimeLb=nil
    self.cannotSaveLb=nil
    self.currentShow=1
end