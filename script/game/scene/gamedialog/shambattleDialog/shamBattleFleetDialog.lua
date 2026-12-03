shamBattleFleetDialog = commonDialog:new()

function shamBattleFleetDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.currentShow = 1 -- 当前显示舰队还是将领

    return nc
end

function shamBattleFleetDialog:resetTab()
    -- self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    -- self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
end

function shamBattleFleetDialog:initTableView()
end

function shamBattleFleetDialog:doUserHandler()
	self:initTabLayer()
end


function shamBattleFleetDialog:initTabLayer()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local tHeight = G_VisibleSize.height-200
    self.arenaTanks=G_clone(tankVoApi:getTanksTbByType(5))

    local function updateShowTank(flag)
        self.currentShow=flag+1
    end
    -- 军事演习界面
    G_addSelectTankLayer(5,self.bgLayer,self.layerNum,updateShowTank)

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
        -- local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        local aiTb
        if AITroopsFleetVoApi:isHaveAITroops() then
            aiTb = AITroopsFleetVoApi:getMatchAITroopsList(tankVoApi:getTanksTbByType(5))
            local canAiTb=AITroopsFleetVoApi:getCanUseAITroopsList(5, nil, nil, G_clone(aiTb))
           
            for k,v in pairs(aiTb) do
                local isFind=false
                for k2,v2 in pairs(canAiTb) do
                    if v2==v or v==0 then
                        isFind=true
                    end
                end
                if isFind==false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("error_tips_lb1"),30)
                    return
                end
            end
        end
        local equipId = superEquipVoApi:getTmpEquip()
        local planePos = planeVoApi:getTmpEquip()
        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        local function callback(fn,data)
            
            if base:checkServerData(data)==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_saveOk"),30)
                self.arenaTanks=nil
                self.arenaTanks={}
                self.arenaTanks=G_clone(tankVoApi:getTanksTbByType(5))
                heroVoApi:setArenaHeroList(hTb)
                equipId = superEquipVoApi:getMasterStrForBattle(equipId)
                superEquipVoApi:setBattleEquip(5,equipId)
                planeVoApi:setBattleEquip(5,planePos)
                redEquipVoApi:setBattleEquipSkill(5,equipSkillStr)
                AITroopsFleetVoApi:setArenaAITroopsList(aiTb)
                GF_saveTemTroops(5)
            end
        end
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        if equipId2 ~= -1 then
            socketHelper:militarySettroops(tankVoApi:getTanksTbByType(5),callback,hTb,equipId2,planePos,equipSkillStr, aiTb)
        end
    end
    local savetem=GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,save,nil,getlocal("arena_save"),G_troopsFSize)
    local saveMenu=CCMenu:createWithItem(savetem);
    saveMenu:setPosition(ccp(520,G_troopsBtnY))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-4));
    self.bgLayer:addChild(saveMenu)

    local descLb=GetTTFLabelWrap(getlocal("shamBattle_troops_des"),G_t5,CCSizeMake(G_SW-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0))
    descLb:setPosition(30,G_textY)
    self.bgLayer:addChild(descLb,1)



    
end

function shamBattleFleetDialog:judgeFight()
    local bestTab2={}
    local allfight1=0
    local allfight2=0
    for k,v in pairs(self.arenaTanks) do
        if SizeOfTable(v)>0 then
            local fight=tankVoApi:getBestTanksFighting(v[1],v[2])
            allfight1=allfight1+fight
        end
    end
    allfight1 = math.floor(allfight1)
    for k,v in pairs(tankVoApi:getTanksTbByType(5)) do
        if SizeOfTable(v)>0 then
            local fight=tankVoApi:getBestTanksFighting(v[1],v[2])
            allfight2=allfight2+fight
        end
    end
    allfight2 = math.floor(allfight2)
    local isLow = false

    if allfight1>allfight2 then
        local hTb=nil
        if heroVoApi:isHaveTroops() then
            hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(5))
        end
        local equipId = superEquipVoApi:getTmpEquip()
        local planePos = planeVoApi:getTmpEquip()
        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        -- local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        local aiTb
        if AITroopsFleetVoApi:isHaveAITroops() then
            aiTb = AITroopsFleetVoApi:getMatchAITroopsList(tankVoApi:getTanksTbByType(5))
        end
        local function gosave()
            local function callback(fn,data)
                if base:checkServerData(data)==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_saveOk"),30)
                    heroVoApi:setArenaHeroList(hTb)

                    local equipId3 = superEquipVoApi:getMasterStrForBattle(equipId)
                    superEquipVoApi:setBattleEquip(5,equipId3)

                    redEquipVoApi:setBattleEquipSkill(5,equipSkillStr)
                    AITroopsFleetVoApi:setArenaAITroopsList(aiTb)
                    GF_saveTemTroops(5)
                end
            end
            local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
            if equipId2 ~= -1 then
                socketHelper:militarySettroops(tankVoApi:getTanksTbByType(5),callback,hTb,equipId2,planePos,equipSkillStr, aiTb)
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gosave,getlocal("dialog_title_prompt"),getlocal("arena_powerLow"),nil,self.layerNum+1)
        isLow = true
    end

    return isLow

end
function shamBattleFleetDialog:clearTouchSp()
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


function shamBattleFleetDialog:tick()

end

function shamBattleFleetDialog:dispose()
    if(self and self.bgLayer)then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil;
        self.layerNum=nil;
        self.arenaTanks=nil
    end
    heroVoApi:clearTroops()
end