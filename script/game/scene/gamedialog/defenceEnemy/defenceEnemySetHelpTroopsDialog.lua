-- 抵抗叛军 派遣协防部队界面
defenceEnemySetHelpTroopsDialog=commonDialog:new()

function defenceEnemySetHelpTroopsDialog:new(uid, bid, callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
    self.bgLayer=nil
    self.layerNum=nil

	self.uid = uid
	self.bid = bid
    self.callBack = callBack

    self.bgLayer4=nil
    self.maxPowerBtn4=nil
    self.defenceEnemyTanks4={{},{},{},{},{},{}}
    self.defenceEnemyHero4={0,0,0,0,0,0}
    self.defenceEnemyAI4={0,0,0,0,0,0}
    self.defenceEnemyEquip4 = nil
    self.defenceEnemyPlane4=nil
    self.defenceEnemyEquipSkill4=nil
    self.currentShow=1

    return nc
end

--设置对话框里的tableView
function defenceEnemySetHelpTroopsDialog:initTableView()

	if self.panelLineBg then
		self.panelLineBg:setVisible(false)
	end

	self:initTabLayer1()
    self:initSaveBtn()
    self:initFormationBtn()

end

function defenceEnemySetHelpTroopsDialog:initTabLayer1()
	self.bgLayer4=CCLayer:create()
    self.bgLayer:addChild(self.bgLayer4,2)

    local function callback(flag)
        self.currentShow=flag+1
    end
    local type=G_troopType_defenceEnemy_troop4
	self.type = type
    self.defenceEnemyTanks4=G_clone(tankVoApi:getTanksTbByType(type))
    self.maxPowerBtn4=G_addSelectTankLayer(type,self.bgLayer4,self.layerNum,callback)
    self.defenceEnemyHero4=G_clone(heroVoApi:getDefenceEnemyHeroList(4))
    self.defenceEnemyAI4=G_clone(AITroopsFleetVoApi:getAITroopsByType(type))
    self.defenceEnemyEquip4 = superEquipVoApi:getBattleEquip(type)
    self.defenceEnemyPlane4 = planeVoApi:getBattleEquip(type)
    self.defenceEnemyEquipSkill4 = redEquipVoApi:getBattleEquipSkill(type)
    tankVoApi:setDefenceEnemyTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
end

function defenceEnemySetHelpTroopsDialog:initSaveBtn()
    local function save()
        local acNowDays = defenceEnemyVoApi:getAcNowDays()
        if defenceEnemyVoApi:getDefenceEndFlag() == 1 then  -- 抵抗结束了
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
            do return end
        end

        local openSt, openEt = defenceEnemyVoApi:getOpenTimeStage()
        if base.serverTime >= openEt and defenceEnemyVoApi:getAcOpenFlag() == 0 then -- 活动没开
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb3"),30)
            do return end
        end
            
        local helpOtherCount = defenceEnemyVoApi:helpOtherTroopsCount()
        if helpOtherCount >= defenceEnemyVoApi:getMaxHelpOtherTroops() then -- 派遣部队数量达到上限
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb71"), 28)
            do return end
        end

        self:saveHandler()
    end
    self.saveBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",save,nil,getlocal("arena_save"),25)
    local saveMenu=CCMenu:createWithItem(self.saveBtn)
    saveMenu:setPosition(ccp(520,80))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bgLayer:addChild(saveMenu,3)

	-- 描述文字
	local descLbView=G_addLabelView(self.bgLayer, self.layerNum, ccp(20, saveMenu:getPositionY() + G_getH(self.saveBtn)/2 + 10), CCSizeMake(G_SW - 40, 80), getlocal("rebelReactor_lb43"), {lbType="center"})
end

function defenceEnemySetHelpTroopsDialog:saveHandler(callFunc)
    local isCanSetFleet=defenceEnemyVoApi:getIsCanSetFleet(4,self.layerNum)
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
                self.defenceEnemyTanks4=G_clone(tankVoApi:getTanksTbByType(type))

                local heroList=heroVoApi:getTroopsHeroList()
                heroVoApi:setDefenceEnemyHeroList(4,heroList)
                self.defenceEnemyHero4=G_clone(heroVoApi:getDefenceEnemyHeroList(4))

                local aiTb=AITroopsFleetVoApi:getAITroopsTb()
                AITroopsFleetVoApi:setAITroopsByType(type, aiTb)
                self.defenceEnemyAI4=G_clone(aiTb)

                GF_saveTemTroops(type)

                tankVoApi:setDefenceEnemyTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
                
                local equipId = superEquipVoApi:getTmpEquip(type)
                superEquipVoApi:setBattleEquip(type,equipId)
                self.defenceEnemyEquip4 = equipId

                local planePos = planeVoApi:getTmpEquip(type)
                planeVoApi:setBattleEquip(type,planePos)
                self.defenceEnemyPlane4 = planePos
                
                local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
                redEquipVoApi:setBattleEquipSkill(type,equipSkillStr)
                self.defenceEnemyEquipSkill4 = equipSkillStr

                self:tick()
                if callFunc then
                    callFunc()
                end

                if self.callBack then
                    self.callBack()
                    self:close()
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
                socketHelper:defenceEnemySetTroops(4,self.bid,self.uid,fleetInfo,wwhero,callback,equipId2,planePos,equipSkillStr,at)
            end
        end

        saveCallback()
        do return end

        local costTanks,isSame=tankVoApi:worldWarCostTanks(self.defenceEnemyTanks4,fleetInfo)
        local isChangeFleet=self:isChangeFleet()
        if isChangeFleet==false then
        -- if isSame==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
        else
            if costTanks and SizeOfTable(costTanks)>0 then
                smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costTanks,G_troopType_defenceEnemy_troop1)
            else
                saveCallback()
            end
        end
    end
end

function defenceEnemySetHelpTroopsDialog:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:worldWarCostTanks(self.defenceEnemyTanks4,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.defenceEnemyHero4,self.defenceEnemyTanks4,self.type,false)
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

function defenceEnemySetHelpTroopsDialog:initFormationBtn()
	local tType=self.type
	local function readCallback()
    end
    local formationMenu=G_getFormationBtn(self.bgLayer4,self.layerNum,self.currentShow,tType,readCallback)
end

function defenceEnemySetHelpTroopsDialog:tick()

end

function defenceEnemySetHelpTroopsDialog:setTanksRestore()
    local tType=self.type
    for i=1,6 do
        local id=i
        if self.defenceEnemyTanks4 and self.defenceEnemyTanks4[id] and self.defenceEnemyTanks4[id][1] then
            local tid=self.defenceEnemyTanks4[id][1]
            local num=self.defenceEnemyTanks4[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end
        tankVoApi:setDefenceEnemyTempTanks(self.defenceEnemyTanks4)

        if self.defenceEnemyHero4 then
            local hid=self.defenceEnemyHero4[id]
            if hid then
                heroVoApi:setDefenceEnemyHeroByIndex(4,id,hid)
            else
                heroVoApi:deleteDefenceEnemyTroopsByIndex(4,id)
            end
        end

        if self.defenceEnemyAI4 then
            local aid=self.defenceEnemyAI4[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, tType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, tType)
            end
        end

        if self.defenceEnemyEquip4 then
            superEquipVoApi:setTmpEquip(self.defenceEnemyEquip4,tType)
        end

        if self.defenceEnemyPlane4 then
            planeVoApi:setTmpEquip(self.defenceEnemyPlane4,tType)
            planeVoApi:setBattleEquip(tType,self.defenceEnemyPlane4)
        end

        if self.defenceEnemyEquipSkill4 then
            redEquipVoApi:setTmpEquipSkill(self.defenceEnemyEquipSkill4)
        end
    end
end

function defenceEnemySetHelpTroopsDialog:updateData()
    heroVoApi:clearTroops()
    self:setTanksRestore()
end

function defenceEnemySetHelpTroopsDialog:refresh()
	self:updateData()
    G_updateSelectTankLayer(self.type,self.bgLayer4,self.layerNum,self.currentShow)  
    self:tick()
end


function defenceEnemySetHelpTroopsDialog:dispose()
	self:setTanksRestore()

    self.bgLayer4=nil
    self.maxPowerBtn4=nil
    self.defenceEnemyTanks4={{},{},{},{},{},{}}
    self.defenceEnemyHero4={0,0,0,0,0,0}
    self.defenceEnemyAI4={0,0,0,0,0,0}
    self.defenceEnemyEquip4 = nil
    self.defenceEnemyPlane4=nil
    self.defenceEnemyEquipSkill4 = nil

    self.bgLayer=nil
    self.layerNum=nil
    self.currentShow=1
end