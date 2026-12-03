acHglxSetTankDialog=commonDialog:new()

function acHglxSetTankDialog:new(callback)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- self.parent=nil
    self.troopsType=G_FIGHT_TYPE_4TH
    self.attackTanks={{},{},{},{},{},{}}
    self.attackHeros={0,0,0,0,0,0}
    self.attackAI={0,0,0,0,0,0}
    self.attackEmblem=nil
    self.attackPlanePos=nil
    self.isShowTank=1
    self.callback=callback

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

-- function acHglxSetTankDialog:init(layerNum,parent)
--     self.bgLayer=CCLayer:create()
--     self.layerNum=layerNum
--     self.parent=parent
--     self:updateData()
--     self:initTableView()
--     return self.bgLayer
-- end

function acHglxSetTankDialog:initTableView()
    if self.panelLineBg then
       self.panelLineBg:setVisible(false)
    end
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-8)

    self:updateData()
    
    self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
    self.attackHeros=G_clone(heroVoApi:get4thHeroList())
    self.attackAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.troopsType))
    self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
    self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
    self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
    -- print("self.attackEmblem",self.attackEmblem)

    local function changeHandler(flag)
        self.isShowTank=flag+1
        
    end
    -- print(self.troopsType,self.bgLayer,self.layerNum,"....f.......")
	G_addSelectTankLayer(self.troopsType,self.bgLayer,self.layerNum,changeHandler)

    local function save()
        self:saveHandler()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(500,G_troopsBtnY), getlocal("arena_save"), G_UI_Btn5, G_UI_Btn5, save, {anchorCcp=ccp(0.5, 0.5), touchNum=8})

end

function acHglxSetTankDialog:saveHandler(callback)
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

    local hTb={0,0,0,0,0,0}
    if heroVoApi:isHaveTroops() then
        hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(self.troopsType))
    end

    local tanks=tankVoApi:getTanksTbByType(self.troopsType)
    local emblemId=superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local sequipSkill = redEquipVoApi:getTmpEquipSkill()
    local at=AITroopsFleetVoApi:getAITroopsTb()
    local airship = warAirShipTroopsVoApi:getAirShipId(self.troopsType)
    local troopsData={tanks=tanks,hero=hTb,emblemId=emblemId,plane=planePos,sequipSkill=sequipSkill, at=at,airship = airship}
    self:setTroopsData(troopsData)
    heroVoApi:set4thHeroList(hTb)
    superEquipVoApi:setBattleEquip(self.troopsType,emblemId)
    planeVoApi:setBattleEquip(self.troopsType,planePos)
    redEquipVoApi:setBattleEquipSkill(self.troopsType,skillStr)
    AITroopsFleetVoApi:setAITroopsByType(self.troopsType, at)
    self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
    self.attackHeros=G_clone(heroVoApi:get4thHeroList())
    self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
    self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
    self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
    self.attackAI=AITroopsFleetVoApi:getAITroopsByType(self.troopsType)
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),30)
    if callback then
        callback()
    end
end

function acHglxSetTankDialog:clearTouchSp()
    for i=1,6,1 do
        local spA=self.bgLayer:getChildByTag(i):getChildByTag(2)
        if spA~=nil then
            spA:removeFromParentAndCleanup(true)
        end
    end
    for k,v in pairs(tankVoApi:getTanksTbByType(self.troopsType)) do
        local sp=self.bgLayer:getChildByTag(k)
        if v[1]~=nil and v[2]~=nil then
            G_addTouchSp(self.troopsType,sp,v[1],v[2],self.layerNum,self.bgLayer,1)
        end
     end

end

function acHglxSetTankDialog:updateData()
    local tanks,hero,emblemId,planePos,equipSkillStr,at,airShipId=self:getTroopsData()
    -- print("tanks,hero",G_Json.encode(tanks),G_Json.encode(hero))
    self:setMedalFleet(tanks,hero,self.troopsType,emblemId,planePos,equipSkillStr,at,airShipId)
    heroVoApi:clearTroops()
    AITroopsFleetVoApi:clearAITroops()
end

function acHglxSetTankDialog:setTroopsData(troopsData)
    if troopsData then
        troopsData=GF_reqAddTroops(troopsData,self.troopsType)
        local localData=G_Json.encode(troopsData)
        local dataKey="ac4th@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)

        CCUserDefault:sharedUserDefault():setStringForKey(dataKey,localData)
        CCUserDefault:sharedUserDefault():flush()
    end
end

--addTroops--
function acHglxSetTankDialog:getTroopsData()
    local tanks={{},{},{},{},{},{}}
    local hero={0,0,0,0,0,0}
    local emblemId=nil
    local planePos=nil
    local equipSkillStr=nil
    local at={0,0,0,0,0,0}
    local airShip=nil
    local dataKey="ac4th@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if(localData~=nil and localData~="")then
        local troopsDataTab=G_Json.decode(localData)
        if troopsDataTab and type(troopsDataTab)=="table" and troopsDataTab.tanks then
            tanks=troopsDataTab.tanks
            if troopsDataTab.hero then
                hero=troopsDataTab.hero
            end

            if troopsDataTab.emblemId then
                emblemId=troopsDataTab.emblemId
            end
            if troopsDataTab.plane then
                planePos=troopsDataTab.plane
            end 
            if troopsDataTab.sequipSkill then
                equipSkillStr=troopsDataTab.sequipSkill
            end
            if troopsDataTab.at then
                at=troopsDataTab.at
            end
            if troopsDataTab.airship then
                airShip=troopsDataTab.airship
            end
        end
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hglx_lb12"),30)
        do return end
    end
    return tanks,hero,emblemId,planePos,equipSkillStr,at,airShip
end

function acHglxSetTankDialog:setMedalFleet(tanks,hero,troopsType,emblemId,planePos,sequipSkill,at,airShipId)
    if tanks then
        for k,v in pairs(tanks) do
            if v and v[1] and v[2] and tonumber(v[2]) then
                local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                tankVoApi:setTanksByType(troopsType,k,tid,tonumber(v[2]))
            else
                tankVoApi:deleteTanksTbByType(troopsType,k)
            end
        end
    end
    if hero then
        heroVoApi:set4thHeroList(hero)
    end

    if emblemId then
        superEquipVoApi:setBattleEquip(troopsType,emblemId)
    end
    if planePos then
        planeVoApi:setBattleEquip(troopsType,planePos)
    end
    if sequipSkill then
        redEquipVoApi:setBattleEquipSkill(troopsType,sequipSkill)
    end
    if at then
        AITroopsFleetVoApi:setAITroopsByType(troopsType, at)
    end
    if airShipId then
        warAirShipTroopsVoApi:setAirShipId(troopsType, airShipId)
    end
end

function acHglxSetTankDialog:dispose()
    self.isShowTank=1
    self:updateData()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.layerNum=nil
    self.attackTanks={{},{},{},{},{},{}}
    self.attackHeros={0,0,0,0,0,0}
    self.attackAI={0,0,0,0,0,0}
    self.attackEmblem=nil
    self.attackPlanePos=nil
end


