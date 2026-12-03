defenceEnemySetTankTab4={}

function defenceEnemySetTankTab4:new()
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

    self.selectedTabIndex=2
    self.bgLayer3=nil
    self.maxPowerBtn3=nil
    self.defenceEnemyTanks3={{},{},{},{},{},{}}
    self.defenceEnemyHero3={0,0,0,0,0,0}
    self.defenceEnemyAI3={0,0,0,0,0,0}
    self.defenceEnemyEquip3 = nil
    self.defenceEnemyPlane3=nil
    self.defenceEnemyEquipSkill3=nil
    self.currentShow=1
	
    return nc
end

function defenceEnemySetTankTab4:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.parent=parent

    self:initTableView()
    self:initTabLayer()
    self:doUserHandler()

    return self.bgLayer
end

--设置对话框里的tableView
function defenceEnemySetTankTab4:initTableView()
end

function defenceEnemySetTankTab4:initTabLayer()
    self:initTabLayer1()
    self:initSaveBtn()
    self:initFormationBtn()
end

function defenceEnemySetTankTab4:initTabLayer1()
	self.bgLayer3=CCLayer:create()
    self.bgLayer:addChild(self.bgLayer3,2)

    local function callback(flag)
        self.currentShow=flag+1
    end
    local type=self.selectedTabIndex+G_troopType_defenceEnemy_troop1
    self.defenceEnemyTanks3=G_clone(tankVoApi:getTanksTbByType(type))
    self.maxPowerBtn3=G_addSelectTankLayer(type,self.bgLayer3,self.layerNum,callback)
    self.defenceEnemyHero3=G_clone(heroVoApi:getDefenceEnemyHeroList(self.selectedTabIndex+1))
    self.defenceEnemyEquip3 = superEquipVoApi:getBattleEquip(type)
    self.defenceEnemyAI3=G_clone(AITroopsFleetVoApi:getAITroopsByType(type))
    self.defenceEnemyPlane3 = planeVoApi:getBattleEquip(type)
    self.defenceEnemyEquipSkill3 = redEquipVoApi:getBattleEquipSkill(type)
    tankVoApi:setDefenceEnemyTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
    
    self.type = type
end

function defenceEnemySetTankTab4:initSaveBtn()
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


function defenceEnemySetTankTab4:saveHandler(callFunc)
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
                self.defenceEnemyTanks3=G_clone(tankVoApi:getTanksTbByType(type))
                local heroList=heroVoApi:getTroopsHeroList()
                heroVoApi:setDefenceEnemyHeroList(self.selectedTabIndex+1,heroList)
                self.defenceEnemyHero3=G_clone(heroVoApi:getDefenceEnemyHeroList(self.selectedTabIndex+1))
                -- platWarVoApi:setLastSetFleetTime(self.selectedTabIndex+1,base.serverTime)
                tankVoApi:setDefenceEnemyTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))

                local aiTb=AITroopsFleetVoApi:getAITroopsTb()
                AITroopsFleetVoApi:setAITroopsByType(type, aiTb)
                self.defenceEnemyAI3=G_clone(aiTb)

                GF_saveTemTroops(type)

                local equipId = superEquipVoApi:getTmpEquip(type)
                superEquipVoApi:setBattleEquip(type,equipId)
                self.defenceEnemyEquip3 = equipId

                local planePos = planeVoApi:getTmpEquip(type)
                planeVoApi:setBattleEquip(type,planePos)
                self.defenceEnemyPlane3 = planePos

                local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
                redEquipVoApi:setBattleEquipSkill(type,equipSkillStr)
                self.defenceEnemyEquipSkill3 = equipSkillStr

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
        print("heroVoApi:isHaveTroops()",heroVoApi:isHaveTroops())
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

function defenceEnemySetTankTab4:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:worldWarCostTanks(self.defenceEnemyTanks3,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.defenceEnemyHero3,self.defenceEnemyTanks3,self.type,false)
    -- local heroList=heroVoApi:getPlatWarHeroList(self.selectedTabIndex+1)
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

function defenceEnemySetTankTab4:initFormationBtn()
	local tType=self.type
	local function readCallback()
    end
    local formationMenu=G_getFormationBtn(self.bgLayer3,self.layerNum,self.currentShow,tType,readCallback)
end

function defenceEnemySetTankTab4:doUserHandler()
    -- local function tmpFunc()
    -- end
    -- self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
    -- self.maskSp:setOpacity(255)
    -- local size=CCSizeMake(G_VisibleSize.width,G_VisibleSizeHeight-215)
    -- self.maskSp:setContentSize(size)
    -- self.maskSp:setAnchorPoint(ccp(0.5,0))
    -- self.maskSp:setPosition(ccp(G_VisibleSize.width/2,0))
    -- self.maskSp:setIsSallow(true)
    -- self.maskSp:setTouchPriority(-(self.layerNum-1)*20-9)
    -- self.bgLayer:addChild(self.maskSp,4)

    -- self.cannotSaveLb=GetTTFLabelWrap(getlocal("world_war_cannot_set_fleet2"),G_t4,CCSizeMake(self.maskSp:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- self.cannotSaveLb:setAnchorPoint(ccp(0.5,0.5))
    -- self.cannotSaveLb:setPosition(getCenterPoint(self.maskSp))
    -- self.maskSp:addChild(self.cannotSaveLb,2)

    self:tick()
end

function defenceEnemySetTankTab4:tick()
    if self then
        if defenceEnemyVoApi:getAcOpenFlag() == 1 and self.maxPowerBtn3 then
            self.maxPowerBtn3:setEnabled(false)
        end
    end
end

function defenceEnemySetTankTab4:setTanksRestore()
    local tType=self.type
    for i=1,6 do
        local id=i
        if self.defenceEnemyTanks3 and self.defenceEnemyTanks3[id] and self.defenceEnemyTanks3[id][1] then
            local tid=self.defenceEnemyTanks3[id][1]
            local num=self.defenceEnemyTanks3[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end
        tankVoApi:setDefenceEnemyTempTanks(self.defenceEnemyTanks3)

        if self.defenceEnemyHero3 then
            local hid=self.defenceEnemyHero3[id]
            if hid then
                heroVoApi:setDefenceEnemyHeroByIndex(self.selectedTabIndex+1,id,hid)
            else
                heroVoApi:deleteDefenceEnemyTroopsByIndex(self.selectedTabIndex+1,id)
            end
        end

        if self.defenceEnemyAI3 then
            local aid=self.defenceEnemyAI3[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, tType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, tType)
            end
        end

        if self.defenceEnemyEquip3 then
            superEquipVoApi:setTmpEquip(self.defenceEnemyEquip3,tType)
        end
        if self.defenceEnemyPlane3 then
            planeVoApi:setTmpEquip(self.defenceEnemyPlane3,tType)
            planeVoApi:setBattleEquip(tType,self.defenceEnemyPlane3)
        end

        if self.defenceEnemyEquipSkill3 then
            redEquipVoApi:setTmpEquipSkill(self.defenceEnemyEquipSkill3)
        end
    end
end

function defenceEnemySetTankTab4:updateData()
    heroVoApi:clearTroops()
    self:setTanksRestore()
end
function defenceEnemySetTankTab4:refresh()
	heroVoApi:clearTroops()
    self:setTanksRestore()
    G_updateSelectTankLayer(self.type,self.bgLayer3,self.layerNum,self.currentShow)  
    self:tick()
end

function defenceEnemySetTankTab4:dispose()
    self:setTanksRestore()

    self.selectedTabIndex=2
    self.bgLayer3=nil
    self.maxPowerBtn3=nil
    self.defenceEnemyTanks3={{},{},{},{},{},{}}
    self.defenceEnemyHero3={0,0,0,0,0,0}
    self.defenceEnemyAI3={0,0,0,0,0,0}
    self.defenceEnemyEquip3 = nil
    self.defenceEnemyPlane3=nil
    self.defenceEnemyEquipSkill3 = nil
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    -- self.maskSp=nil
    self.saveTimeLb=nil
    self.leftTimeLb=nil
    self.cannotSaveLb=nil
    self.currentShow=1
end