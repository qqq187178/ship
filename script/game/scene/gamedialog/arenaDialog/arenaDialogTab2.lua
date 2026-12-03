arenaDialogTab2={

}

function arenaDialogTab2:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    self.bgLayer=nil
    self.parentDialog=nil
   
    return nc
end



function arenaDialogTab2:init(layerNum,parentDialog)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parentDialog=parentDialog
    self:initTabLayer()
    return self.bgLayer
end



function arenaDialogTab2:initTabLayer()
    local tHeight = G_VisibleSize.height-200
    self.arenaTanks=G_clone(tankVoApi:getTanksTbByType(5))

    G_addSelectTankLayer(5,self.bgLayer,self.layerNum)

    local function save()
        local isEableAttack=true
        local num=0;
        for k,v in pairs(tankVoApi:getTanksTbByType(5)) do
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
            hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(5))
        end
        -- local aiTb=AITroopsFleetVoApi:getAITroopsByType(5)
        local aiTb
        if AITroopsFleetVoApi:isHaveAITroops() then
            aiTb = AITroopsFleetVoApi:getMatchAITroopsList(tankVoApi:getTanksTbByType(5))
        end
        local function callback(fn,data)
            if base:checkServerData(data)==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_saveOk"),30)
                self.arenaTanks=nil
                self.arenaTanks={}
                self.arenaTanks=G_clone(tankVoApi:getTanksTbByType(5))
                heroVoApi:setArenaHeroList(hTb)
                local equipId = superEquipVoApi:getTmpEquip()
                equipId = superEquipVoApi:getMasterStrForBattle(equipId)
                superEquipVoApi:setBattleEquip(5,equipId)
                AITroopsFleetVoApi:setAITroopsByType(5, aiTb)
                GF_saveTemTroops(5)
            end
        end
        local equipId = superEquipVoApi:getTmpEquip()
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        if equipId2 ~= -1 then
            socketHelper:militarySettroops(tankVoApi:getTanksTbByType(5),callback,hTb,equipId2,nil,nil, aiTb)
        end
    end
    local savetem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",save,nil,getlocal("arena_save"),25)
    local saveMenu=CCMenu:createWithItem(savetem);
    saveMenu:setPosition(ccp(520,80))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-4));
    self.bgLayer:addChild(saveMenu)
    
end

function arenaDialogTab2:judgeFight()
    local bestTab2={}
    local allfight1=0
    local allfight2=0
    for k,v in pairs(self.arenaTanks) do
        if SizeOfTable(v)>0 then
            local fight=tankVoApi:getBestTanksFighting(v[1],v[2])
            allfight1=allfight1+fight
        end
    end
    for k,v in pairs(tankVoApi:getTanksTbByType(5)) do
        if SizeOfTable(v)>0 then
            local fight=tankVoApi:getBestTanksFighting(v[1],v[2])
            allfight2=allfight2+fight
        end
    end
    local isLow = false

    if allfight1>allfight2 then
        local hTb=nil
        if heroVoApi:isHaveTroops() then
            hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(5))
        end
        -- local aiTb=AITroopsFleetVoApi:getAITroopsByType(5)
        local aiTb
        if AITroopsFleetVoApi:isHaveAITroops() then
            aiTb = AITroopsFleetVoApi:getMatchAITroopsList(tankVoApi:getTanksTbByType(5))
        end
        local function gosave()
            local function callback(fn,data)
                if base:checkServerData(data)==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_saveOk"),30)
                    heroVoApi:setArenaHeroList(hTb)
                    local equipId = superEquipVoApi:getTmpEquip()
                    equipId = superEquipVoApi:getMasterStrForBattle(equipId)
                    superEquipVoApi:setBattleEquip(5,equipId)
                    AITroopsFleetVoApi:setArenaAITroopsList(aiTb)
                    GF_saveTemTroops(5)
                end
            end
            local equipId = superEquipVoApi:getTmpEquip()
            local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
            if equipId2 ~= -1 then
                socketHelper:militarySettroops(tankVoApi:getTanksTbByType(5),callback,hTb,equipId2,nil,nil, aiTb)
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gosave,getlocal("dialog_title_prompt"),getlocal("arena_powerLow"),nil,self.layerNum+1)
        isLow = true
    end

    return isLow

end
function arenaDialogTab2:clearTouchSp()
    for i=1,6,1 do
        local spA=self.bgLayer:getChildByTag(i):getChildByTag(2)
        if spA~=nil then
            spA:removeFromParentAndCleanup(true)
        end
    end
    for k,v in pairs(tankVoApi:getTanksTbByType(5)) do
        local sp=self.bgLayer:getChildByTag(k)
        if v[1]~=nil and v[2]~=nil then
            G_addTouchSp(5,sp,v[1],v[2],self.layerNum,self.bgLayer,1)
        end
     end

end


function arenaDialogTab2:tick()

end

function arenaDialogTab2:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil;
    self.layerNum=nil;
    self.arenaTanks=nil
    heroVoApi:clearTroops()
end