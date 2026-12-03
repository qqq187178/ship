platWarDialogSubTab22={}

function platWarDialogSubTab22:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	self.parent=nil

    self.maskSp=nil
    self.saveTimeLb=nil
    self.leftTimeLb=nil
    self.cannotSaveLb=nil

    self.selectedTabIndex=0
    self.bgLayer1=nil
    self.maxPowerBtn1=nil
    self.platWarTanks1={{},{},{},{},{},{}}
    self.platWarHero1={0,0,0,0,0,0}
    self.platWarAI1={0,0,0,0,0,0}
    self.platWarEquip1 = nil
    self.platWarPlane1=nil
    self.platWarEquipSkill1=nil
    self.currentShow=1

    return nc
end

function platWarDialogSubTab22:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.parent=parent

    self:initTableView()
    self:initTabLayer()
    self:doUserHandler()

    return self.bgLayer
end

--设置对话框里的tableView
function platWarDialogSubTab22:initTableView()
end

function platWarDialogSubTab22:initTabLayer()
    self:initTabLayer1()
    self:initSaveBtn()
    self:initFormationBtn()
end

function platWarDialogSubTab22:initTabLayer1()
	self.bgLayer1=CCLayer:create()
    self.bgLayer:addChild(self.bgLayer1,2)

    local function callback(flag)
        self.currentShow=flag+1
    end
    local type=self.selectedTabIndex+G_troopType_platWarTroop1
    self.platWarTanks1=G_clone(tankVoApi:getTanksTbByType(type))
    self.maxPowerBtn1=G_addSelectTankLayer(type,self.bgLayer1,self.layerNum,callback)
    self.platWarHero1=G_clone(heroVoApi:getPlatWarHeroList(self.selectedTabIndex+1))
    self.platWarAI1=G_clone(AITroopsFleetVoApi:getAITroopsByType(type))
    self.platWarEquip1 = superEquipVoApi:getBattleEquip(type)
    self.platWarPlane1 = planeVoApi:getBattleEquip(type)
    self.platWarEquipSkill1 = redEquipVoApi:getBattleEquipSkill(type)
    tankVoApi:setPlatWarTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
end

function platWarDialogSubTab22:initSaveBtn()
    local function save()
        self:saveHandler()
    end
    self.saveBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",save,nil,getlocal("arena_save"),25)
    local saveMenu=CCMenu:createWithItem(self.saveBtn)
    saveMenu:setPosition(ccp(520,80))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bgLayer:addChild(saveMenu,3)

    local saveTimeStr=getlocal("serverwar_left_save_time")
    -- saveTimeStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    self.saveTimeLb=GetTTFLabelWrap(saveTimeStr,25,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.saveTimeLb:setAnchorPoint(ccp(0.5,0))
    self.saveTimeLb:setPosition(ccp(520,150))
    self.bgLayer:addChild(self.saveTimeLb,3)
    self.saveTimeLb:setVisible(false)

    self.leftTimeLb=GetTTFLabel("0",25)
    self.leftTimeLb:setAnchorPoint(ccp(0.5,0))
    self.leftTimeLb:setPosition(ccp(520,120))
    self.bgLayer:addChild(self.leftTimeLb,3)
    self.leftTimeLb:setColor(G_ColorYellowPro)
    self.leftTimeLb:setVisible(false)

    local lastTime=platWarVoApi:getLastSetFleetTime(self.selectedTabIndex+1)
    if lastTime then
        local leftTime=platWarCfg.settingTroopsLimit-(base.serverTime-lastTime)
        if leftTime>0 then
            self.saveBtn:setEnabled(false)

            self.saveTimeLb:setVisible(true)
            self.leftTimeLb:setVisible(true)
            self.leftTimeLb:setString(GetTimeForItemStr(leftTime))
        end
    end
    
end

function platWarDialogSubTab22:saveHandler(callFunc)
    local type=self.selectedTabIndex+G_troopType_platWarTroop1
    local isCanSetFleet=platWarVoApi:getIsCanSetFleet(self.selectedTabIndex+1,self.layerNum)
    if isCanSetFleet==true then
        -- 检测带兵量是否变化
        local changeFlag = G_checkTroopsChanged(type,self.bgLayer,self.layerNum)
        if changeFlag==true then
            if self.bgLayer then
                -- 总带兵量
                local totalTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11055),"CCLabelTTF")
                if totalTroopsNumLb then
                    totalTroopsNumLb:setString(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(type)}))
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
                self.platWarTanks1=G_clone(tankVoApi:getTanksTbByType(type))

                local heroList=heroVoApi:getTroopsHeroList()
                heroVoApi:setPlatWarHeroList(self.selectedTabIndex+1,heroList)
                self.platWarHero1=G_clone(heroVoApi:getPlatWarHeroList(self.selectedTabIndex+1))

                local aiTb=AITroopsFleetVoApi:getAITroopsTb()
                AITroopsFleetVoApi:setAITroopsByType(type, aiTb)
                self.platWarAI1=G_clone(aiTb)

                platWarVoApi:setLastSetFleetTime(self.selectedTabIndex+1,base.serverTime)
                tankVoApi:setPlatWarTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
                
                local equipId = superEquipVoApi:getTmpEquip(type)
                superEquipVoApi:setBattleEquip(type,equipId)
                self.platWarEquip1 = equipId

                local planePos = planeVoApi:getTmpEquip(type)
                planeVoApi:setBattleEquip(type,planePos)
                self.platWarPlane1 = planePos
                
                local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
                redEquipVoApi:setBattleEquipSkill(type,equipSkillStr)
                self.platWarEquipSkill1 = equipSkillStr

                self:tick()
                if callFunc then
                    callFunc()
                end
            end
        end
        local fleetInfo=tankVoApi:getTanksTbByType(self.selectedTabIndex+G_troopType_platWarTroop1)
        local aName
        if allianceVoApi:isHasAlliance() then
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if selfAlliance and selfAlliance.name then
                aName=selfAlliance.name
            end
        end
        local wwhero=nil
        if heroVoApi:isHaveTroops()==true then
            local heroList=heroVoApi:getTroopsHeroList()
            wwhero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.selectedTabIndex+G_troopType_platWarTroop1)
        end
        -- 获取设置的超级装备
        local equipId = superEquipVoApi:getTmpEquip(self.selectedTabIndex+G_troopType_platWarTroop1)
        local planePos=planeVoApi:getTmpEquip(self.selectedTabIndex+G_troopType_platWarTroop1)
        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        local at=AITroopsFleetVoApi:getAITroopsTb()
        local function saveCallback()
            local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
            if equipId2 ~= -1 then
                socketHelper:platWarSetinfo(self.selectedTabIndex+1,fleetInfo,aName,wwhero,nil,callback,equipId2,planePos,equipSkillStr,at)
            end
        end
        local costTanks,isSame=tankVoApi:worldWarCostTanks(self.platWarTanks1,fleetInfo)
        local isChangeFleet=self:isChangeFleet()
        if isChangeFleet==false then
        -- if isSame==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
        else
            if costTanks and SizeOfTable(costTanks)>0 then
                smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costTanks,G_troopType_platWarTroop1)
            else
                saveCallback()
            end
        end
    end
end

function platWarDialogSubTab22:isChangeFleet()
    local type=self.selectedTabIndex+G_troopType_platWarTroop1
    local fleetInfo=tankVoApi:getTanksTbByType(type)
    local costTanks,isSame=tankVoApi:worldWarCostTanks(self.platWarTanks1,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.platWarHero1,self.platWarTanks1,type,false)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,type,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)

    local isSameOther=GF_isChangeTroops(type)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false,costTanks
    else
        return true,costTanks
    end
end

function platWarDialogSubTab22:initFormationBtn()
	local tType=self.selectedTabIndex+G_troopType_platWarTroop1
	local function readCallback()
    end
    local formationMenu=G_getFormationBtn(self.bgLayer1,self.layerNum,self.currentShow,tType,readCallback)
end

function platWarDialogSubTab22:doUserHandler()
    local function tmpFunc()
    end
    self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
    self.maskSp:setOpacity(255)
    local size=CCSizeMake(G_VisibleSize.width,G_VisibleSizeHeight-215)
    self.maskSp:setContentSize(size)
    self.maskSp:setAnchorPoint(ccp(0.5,0))
    self.maskSp:setPosition(ccp(G_VisibleSize.width/2,0))
    self.maskSp:setIsSallow(true)
    self.maskSp:setTouchPriority(-(self.layerNum-1)*20-9)
    self.bgLayer:addChild(self.maskSp,4)

    self.cannotSaveLb=GetTTFLabelWrap(getlocal("world_war_cannot_set_fleet2"),G_t4,CCSizeMake(self.maskSp:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.cannotSaveLb:setAnchorPoint(ccp(0.5,0.5))
    self.cannotSaveLb:setPosition(getCenterPoint(self.maskSp))
    self.maskSp:addChild(self.cannotSaveLb,2)

    self:tick()
end

function platWarDialogSubTab22:tick()
    if self then
        local setFleetStatus=platWarVoApi:getSetFleetStatus()
        if setFleetStatus and setFleetStatus>=0 then
            if setFleetStatus==0 then
                if self.maxPowerBtn1 then
                    self.maxPowerBtn1:setEnabled(true)
                end
                if self.saveBtn then
                    self.saveBtn:setEnabled(true)
                end
                if self.maskSp then
                    self.maskSp:setPosition(ccp(10000,0))
                end
            else
                if self.maxPowerBtn1 then
                    self.maxPowerBtn1:setEnabled(false)
                end
                if self.saveBtn then
                    self.saveBtn:setEnabled(false)
                end
                if self.maskSp then
                    self.maskSp:setPosition(ccp(G_VisibleSize.width/2,0))
                end

                if self.cannotSaveLb then
                    self.cannotSaveLb:setString(getlocal("world_war_cannot_set_fleet"..setFleetStatus))
                end
            end
        end

    	local lastTime=platWarVoApi:getLastSetFleetTime(self.selectedTabIndex+1) or 0
        local leftTime=platWarCfg.settingTroopsLimit-(base.serverTime-lastTime)
        if leftTime>0 then
            if self.saveBtn and self.saveBtn:isEnabled()==true then
                self.saveBtn:setEnabled(false)
            end

            if self.saveTimeLb then
                self.saveTimeLb:setVisible(true)
            end
            if self.leftTimeLb then
                self.leftTimeLb:setVisible(true)
                self.leftTimeLb:setString(GetTimeForItemStr(leftTime))
            end
        else
            if self.saveTimeLb then
                self.saveTimeLb:setVisible(false)
            end
            if self.leftTimeLb then
                self.leftTimeLb:setVisible(false)
            end
        end
    end
end

function platWarDialogSubTab22:setTanksRestore()
    local tType=self.selectedTabIndex+G_troopType_platWarTroop1
    for i=1,6 do
        local id=i
        if self.platWarTanks1 and self.platWarTanks1[id] and self.platWarTanks1[id][1] then
            local tid=self.platWarTanks1[id][1]
            local num=self.platWarTanks1[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end
        tankVoApi:setPlatWarTempTanks(self.platWarTanks1)

        if self.platWarHero1 then
            local hid=self.platWarHero1[id]
            if hid then
                heroVoApi:setPlatWarHeroByIndex(self.selectedTabIndex+1,id,hid)
            else
                heroVoApi:deletePlatWarTroopsByIndex(self.selectedTabIndex+1,id)
            end
        end

        if self.platWarAI1 then
            local aid=self.platWarAI1[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, tType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, tType)
            end
        end

        if self.platWarEquip1 then
            superEquipVoApi:setTmpEquip(self.platWarEquip1,tType)
        end

        if self.platWarPlane1 then
            planeVoApi:setTmpEquip(self.platWarPlane1,tType)
            planeVoApi:setBattleEquip(tType,self.platWarPlane1)
        end

        if self.platWarEquipSkill1 then
            redEquipVoApi:setTmpEquipSkill(self.platWarEquipSkill1)
        end
    end
end

function platWarDialogSubTab22:updateData()
    heroVoApi:clearTroops()
    self:setTanksRestore()
end
function platWarDialogSubTab22:refresh()
	self:updateData()
    G_updateSelectTankLayer(self.selectedTabIndex+G_troopType_platWarTroop1,self.bgLayer1,self.layerNum,self.currentShow)  
    self:tick()
end

function platWarDialogSubTab22:dispose()
    self:setTanksRestore()

    self.selectedTabIndex=0
    self.bgLayer1=nil
    self.maxPowerBtn1=nil
    self.platWarTanks1={{},{},{},{},{},{}}
    self.platWarHero1={0,0,0,0,0,0}
    self.platWarAI1={0,0,0,0,0,0}
    self.platWarEquip1 = nil
    self.platWarPlane1=nil
    self.platWarEquipSkill1 = nil
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.maskSp=nil
    self.saveTimeLb=nil
    self.leftTimeLb=nil
    self.cannotSaveLb=nil
    self.currentShow=1
end

