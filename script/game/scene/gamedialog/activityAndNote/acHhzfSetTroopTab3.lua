acHhzfSetTroopTab3={}
function acHhzfSetTroopTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.type=G_FIGHT_TYPE_hhzf3
    self.troopsType=G_FIGHT_TYPE_hhzf3
    self.attackTanks={{},{},{},{},{},{}}
    self.attackHeros={0,0,0,0,0,0}
    self.attackAI={0,0,0,0,0,0}
    self.airShipId = nil
    self.attackEmblem=nil
    self.attackPlanePos=nil
    self.currentShow=1

    return nc
end

function acHhzfSetTroopTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTabLayer()
    return self.bgLayer
end

function acHhzfSetTroopTab3:initTabLayer()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local function callback(flag)
        self.currentShow=flag+1
    end

    self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
    self.attackHeros=G_clone(heroVoApi:getHeroTroopsByType(self.troopsType))
    self.attackAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.troopsType))
    self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
    self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
    self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
    self.airShipId=warAirShipTroopsVoApi:getAirShipId(self.troopsType)
    if self.attackEmblem then
        superEquipVoApi:setBattleEquip(self.troopsType,self.attackEmblem)
    end
    if self.attackEquipSkill then
        redEquipVoApi:setBattleEquipSkill(self.troopsType, self.attackEquipSkill)
    end

    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum+1,callback,nil,nil,nil,G_VisibleSizeHeight-G_is5x(270,220))
    acHhzfVoApi:forbidSystemToEditTroopsLayer(self.type, vo.sys)
    self:initSaveBtn()
    self:initFormationBtn()
end

function acHhzfSetTroopTab3:initSaveBtn()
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
    local saveMenu=CCMenu:createWithItem(saveBtn)
    saveMenu:setPosition(ccp(520,G_troopsBtnY))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bgLayer:addChild(saveMenu,3)
    
    G_addWrapLb(self.bgLayer, ccp(20, 150), getlocal("ac_hhzf_set_troop_tips1"), G_getLS(18,16), 600, {anchorCcp=ccp(0, 0.5),lbType="center"})
    G_addWrapLb(self.bgLayer, ccp(20, 105), getlocal("ac_hhzf_troops_tips9"), G_getLS(18,16), 600, {anchorCcp=ccp(0, 0.5),lbType="center"})
        
end

function acHhzfSetTroopTab3:checkCanSet()
    local canSet = nil
    local vo = acHhzfVoApi:getAcVo()
    local fightState = acHhzfVoApi:curFightState()
    local troopsTb = vo.tinfo and vo.tinfo.troops
    if fightState==1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_troop_set_tips2"),30)
        return
    end
    if troopsTb==nil or troopsTb[3]==nil or SizeOfTable(troopsTb[3])==0 then
        if fightState==1 or fightState==2 or fightState==3 or fightState==4 then
            canSet = true
        end
    end
    if (fightState==1 or fightState==2 or fightState==3) and canSet==nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_skill_tips2"),30)
        return
    elseif fightState~=4 and canSet==nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_skill_tips5"),30)
        return
    end
    return true
end

function acHhzfSetTroopTab3:saveHandler(callback)
    if not self:checkCanSet() then
        return
    end

    local isEable=true
    -- 舰队为空的数量
    local num=0
    local type=self.type
    for k,v in pairs(tankVoApi:getTanksTbByType(type)) do
        if SizeOfTable(v)==0 then
            num=num+1
        end
    end
    if num>0 then
        isEable=false
    end
    if isEable==false then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("ac_hhzf_troops_tips6"),nil,self.layerNum+2,nil)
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

    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:worldWarCostTanks(self.attackTanks,fleetInfo)
    local function saveCallback()
        local hTb={0,0,0,0,0,0}
        if heroVoApi:isHaveTroops() then
            hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(self.troopsType))
        end

        local tanks=tankVoApi:getTanksTbByType(self.troopsType)
        local emblemId=superEquipVoApi:getTmpEquip()
        local planePos=planeVoApi:getTmpEquip()
        local sequipSkill = redEquipVoApi:getTmpEquipSkill()
        local at=AITroopsFleetVoApi:getAITroopsTb()
        local heroList = {}
        if hTb then
            for pos,hid in pairs(hTb) do
                local hVo = heroVoApi:getHeroByHid(hid)
                if hVo then
                    local tmpVo = {hVo.level,hVo.productOrder}
                    heroList[hid] = tmpVo
                end
            end
        end
        local airShipId=warAirShipTroopsVoApi:getTempAirShipId(self.troopsType)
        local troopsData={fleetinfo=tanks,hero=hTb,equip=emblemId,plane=planePos,sequipSkill=sequipSkill, at=at, heroList=heroList, airship=airShipId}

        local function setinfoHandler()
            heroVoApi:setTroopsByTb(hTb)
            heroVoApi:setHeroTroopsByType(self.troopsType, hTb)
            superEquipVoApi:setBattleEquip(self.troopsType,emblemId)
            planeVoApi:setBattleEquip(self.troopsType,planePos)
            redEquipVoApi:setBattleEquipSkill(self.troopsType,skillStr)
            AITroopsFleetVoApi:setAITroopsByType(self.troopsType, at)
            AITroopsFleetVoApi:setAITroopsTb(at)
            warAirShipTroopsVoApi:setAirShipId(self.troopsType, airShipId)
            self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
            self.attackHeros=G_clone(heroVoApi:getHeroTroopsByType(self.troopsType))
            self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
            self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
            self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
            self.attackAI=AITroopsFleetVoApi:getAITroopsByType(self.troopsType)
            self.airShipId=warAirShipTroopsVoApi:getAirShipId(self.troopsType)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),30)

            if callback then
                callback()
            end
        end

        acHhzfVoApi:requestSaveTroop(setinfoHandler,self.type,3,troopsData)
    end

    local isChangeFleet=self:isChangeFleet()
    if isChangeFleet==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
    else
        if costTanks and SizeOfTable(costTanks)>0 then
            smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+2,saveCallback,costTanks,self.type)
        else
            saveCallback()
        end
    end
end

function acHhzfSetTroopTab3:isChangeFleet()
    local type=self.troopsType
    local fleetInfo=tankVoApi:getTanksTbByType(type)
    local costTanks,isSame=tankVoApi:worldWarCostTanks(self.attackTanks,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.attackHeros,self.attackTanks,type,false)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,type,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)

    local isSameOther=GF_isChangeTroops(type)
    G_dayin(hero1)
    G_dayin(hero2)
    G_dayin(self.attackHeros)
    print("dsfdsf.....", isSameHero, isSame, isSameOther)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false,costTanks
    else
        return true,costTanks
    end
end

function acHhzfSetTroopTab3:initFormationBtn()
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
    local fundsMenu=CCMenu:createWithItem(formationBtn)
    fundsMenu:setPosition(ccp(120,G_troopsBtnY))
    fundsMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bgLayer:addChild(fundsMenu,3)
end

function acHhzfSetTroopTab3:setTanksRestore()
    local tType=self.type
    for i=1,6 do
        local id=i 
        if self.attackTanks and self.attackTanks[id] and self.attackTanks[id][1] then
            local tid=self.attackTanks[id][1]
            local num=self.attackTanks[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end

        if self.attackHeros then
            local hid=self.attackHeros[id]
            if hid then
                heroVoApi:setHeroTroopsByPos(id,hid,tType)
            else
                heroVoApi:setHeroTroopsByPos(id,0,tType)
            end
        end
        if self.attackAI then
            local aid=self.attackAI[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, tType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, tType)
            end
        end
    end
end

function acHhzfSetTroopTab3:refresh()
    self:setTanksRestore()
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.attackTanks,self.attackHeros,self.attackEmblem,self.attackPlanePos,self.attackEquipSkill,self.attackAI,self.airShipId)  
end

function acHhzfSetTroopTab3:dispose()
    if G_editLayer and G_editLayer[self.type] and G_editLayer[self.type].dispose then
        G_editLayer[self.type]:dispose()
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end
