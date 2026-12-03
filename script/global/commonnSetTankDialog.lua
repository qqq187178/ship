commonnSetTankDialog=commonDialog:new()

function commonnSetTankDialog:new(troopsType, ptb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.troopsType=troopsType
    self.attackTanks={{},{},{},{},{},{}}
    self.attackHeros={0,0,0,0,0,0}
    self.attackAI={0,0,0,0,0,0}
    self.attackEmblem=nil
    self.attackPlanePos=nil
    self.attAirShipId=nil
    self.cIdx=1
    self.isDef=isDef

    local ptb=ptb or {}
    self.ptb = ptb
    self.fightFun=ptb.fightFun

    self.bgLayer = nil
    self.layerNum = nil
    self.costNum=costNum
    return nc
end

function commonnSetTankDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
    self.attackHeros=G_clone(heroVoApi:getHeroTroopsByType(self.troopsType))
    self.attackAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.troopsType))
    self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
    self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
    self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
    self.attAirShipId=warAirShipTroopsVoApi:getAirShipId(self.troopsType)
    
    local function changeHandler(flag)
        self.cIdx=flag+1
    end
    G_addSelectTankLayer(self.troopsType,self.bgLayer,self.layerNum,changeHandler)

    local function formationHandler(tag,object)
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
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,self.troopsType,self.cIdx,self.bgLayer)
    end
    local formationItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",formationHandler,nil,getlocal("formation"),25)
    local formationMenu=CCMenu:createWithItem(formationItem)
    formationMenu:setPosition(ccp(120,G_troopsBtnY))
    formationMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.bgLayer:addChild(formationMenu)


    local function touchFight()
        local tankTb,heroTb,aiTb,equipId,planePos,equipSkillStr,warAirShipId,mechaId=G_getTankTroopsByType(self.troopsType)
        -- 提示部队不能为空
        local num=0;
        for k,v in pairs(tankTb) do
            if SizeOfTable(v)==0 then
                num=num+1;
            end
        end
        if num==6 then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("allianceWarNoArmy"),nil,self.layerNum+1,nil)
            do return end
        end
        
        local fightParmTb={}
        fightParmTb.fleetinfo=tankTb
        fightParmTb.hero=heroTb
        fightParmTb.at=aiTb
        fightParmTb.equip=equipId
        fightParmTb.plane=planePos
        fightParmTb.sequipSkill=equipSkillStr
        fightParmTb.airship = warAirShipId
        fightParmTb.mecha = mechaId

        superEquipVoApi:setBattleEquip(self.troopsType,equipId)
        planeVoApi:setBattleEquip(self.troopsType,planePos)
        warAirShipTroopsVoApi:setAirShipId(self.troopsType,warAirShipId)
        mechaTroopsVoApi:setMechaId(self.troopsType, mechaId)

        self:close()
        self.fightFun(fightParmTb)
    end
    local btnStr = getlocal("attackGo")
    if self.ptb and self.ptb.btnStr then
        btnStr = self.ptb.btnStr
    end
    local fightItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",touchFight,nil,btnStr,25)
    local fightMenu=CCMenu:createWithItem(fightItem);
    fightMenu:setPosition(ccp(520,G_troopsBtnY))
    fightMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.bgLayer:addChild(fightMenu)
end

function commonnSetTankDialog:saveHandler(callback)
    local tanks=tankVoApi:getTanksTbByType(self.troopsType)
    local isEableAttack=true
    local num=0;
    for k,v in pairs(tanks) do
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

    -- if self:judgeFight(callback) then
    --     do
    --         return
    --     end
    -- end

    local hTb={0,0,0,0,0,0}
    if heroVoApi:isHaveTroops() then
        hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(self.troopsType))
    end

    local tanks=tankVoApi:getTanksTbByType(self.troopsType)
    local emblemId=superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local sequipSkill = redEquipVoApi:getTmpEquipSkill()
    local aiTb=AITroopsFleetVoApi:getAITroopsTb()
    local airShipId=warAirShipTroopsVoApi:getTempAirShipId(self.troopsType)
    local troopsData={tanks=tanks,hero=hTb,emblemId=emblemId,plane=planePos,sequipSkill=sequipSkill, at=aiTb, airship=airShipId}
    acSirenVoApi:setTroopsData(troopsData)
    heroVoApi:setAcMedalHeroList(hTb)
    superEquipVoApi:setBattleEquip(self.troopsType,emblemId)
    planeVoApi:setBattleEquip(self.troopsType,planePos)
    redEquipVoApi:setBattleEquipSkill(self.troopsType,sequipSkill)
    AITroopsFleetVoApi:setAITroopsByType(self.troopsType, aiTb)
    warAirShipTroopsVoApi:setAirShipId(self.troopsType, airShipId)

    self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
    self.attackHeros=G_clone(heroVoApi:getHeroTroopsByType(self.troopsType))
    self.attackAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.troopsType))
    self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
    self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
    self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
    self.attAirShipId=airShipId
    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),30)
    if callback then
        callback()
    end
end

function commonnSetTankDialog:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.troopsType)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self.attackTanks,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.attackHeros,self.attackTanks,self.troopsType,false)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.troopsType,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)

    local isSameOther=GF_isChangeTroops(self.troopsType)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false,costTanks
    else
        return true,costTanks
    end
end

function commonnSetTankDialog:refreshTroops()
    acSirenVoApi:setMedalFleet(self.attackTanks,self.attackHeros,self.troopsType,self.attackEmblem,self.attackPlanePos, self.attackAI, self.attAirShipId)
    heroVoApi:clearTroops()
    superEquipVoApi:setTmpEquip(nil)
    redEquipVoApi:setTmpEquipSkill(nil)
    AITroopsFleetVoApi:clearAITroops()
    G_updateSelectTankLayer(51,self.bgLayer,self.layerNum,self.cIdx,self.attackTanks,self.attackHeros,self.attackEmblem,self.attackPlanePos, self.attackAI, self.attAirShipId)
end

-- function commonnSetTankDialog:clearTouchSp()
--     for i=1,6,1 do
--         local spA=self.bgLayer:getChildByTag(i):getChildByTag(2)
--         if spA~=nil then
--             spA:removeFromParentAndCleanup(true)
--         end
--     end
--     for k,v in pairs(tankVoApi:getTanksTbByType(self.troopsType)) do
--         local sp=self.bgLayer:getChildByTag(k)
--         if v[1]~=nil and v[2]~=nil then
--             G_addTouchSp(self.troopsType,sp,v[1],v[2],self.layerNum,self.bgLayer,1)
--         end
--      end
-- end

function commonnSetTankDialog:dispose()
    -- G_cleanTroops()
    self.cIdx=1
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.layerNum=nil
    self.attackTanks={{},{},{},{},{},{}}
    self.attackHeros={0,0,0,0,0,0}
    self.attackAI={0,0,0,0,0,0}
    self.attackEmblem=nil
    self.attackPlanePos=nil
    self.attAirShipId=nil
end


