-- 跨服军演 设置部队一
crossDrillSetTroopTab1={}
function crossDrillSetTroopTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
	nc.type=G_FIGHT_TYPE_crossDrill1
    nc.oceanTanks={{},{},{},{},{},{}}
    nc.oceanWarHero={0,0,0,0,0,0}
    nc.oceanWarAI={0,0,0,0,0,0}
    nc.oceanWarEquip=0
    nc.oceanWarPlane=nil
    nc.oceanWarEquipSkill=nil
    nc.currentShow=1

	return nc
end

function crossDrillSetTroopTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function crossDrillSetTroopTab1:initTabLayer()
    local function callback(flag)
        self.currentShow=flag+1
    end
    self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
    self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))
    self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
    self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)
    self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)
    self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback,nil,nil,nil,G_VisibleSizeHeight-G_is5x(270,220))
    self:initSaveBtn()
    self:initFormationBtn()
end

function crossDrillSetTroopTab1:initSaveBtn()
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
    
end

function crossDrillSetTroopTab1:saveHandler(callback)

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

    local function setinfoHandler()
        -- local fleetInfo=tankVoApi:getTanksTbByType(self.type)
        -- if fleetInfo then
        --     for k,v in pairs(fleetInfo) do
        --         if v and v[1] and v[2] then
        --             local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
        --             local num=tonumber(v[2])
        --             tankVoApi:setTanksByType(self.type,k,tid,num)
        --         else
        --             tankVoApi:deleteTanksTbByType(self.type,k)
        --         end
        --     end
        -- end
        -- self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))

        -- local heroList=heroVoApi:getTroopsHeroList()
        -- heroVoApi:setHeroTroopsByType(self.type,heroList)
        -- self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))

        -- local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        -- AITroopsFleetVoApi:setAITroopsByType(self.type, aiTb)
        -- self.oceanWarAI=G_clone(aiTb)

        -- GF_saveTemTroops(self.type)

        -- local equipId = superEquipVoApi:getTmpEquip()
        -- equipId = superEquipVoApi:getMasterStrForBattle(equipId)
        -- superEquipVoApi:setBattleEquip(self.type,equipId)
        -- superEquipVoApi:setTmpEquip(equipId,self.type)
        -- self.oceanWarEquip = equipId

        -- local planePos = planeVoApi:getTmpEquip()
        -- planeVoApi:setBattleEquip(self.type,planePos)
        -- self.oceanWarPlane = planePos

        -- local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        -- redEquipVoApi:setBattleEquipSkill(self.type,equipSkillStr)
        -- self.oceanWarEquipSkill = equipSkillStr

        self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))

        self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))
        heroVoApi:setTroopsByTb(self.oceanWarHero)

        self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
        AITroopsFleetVoApi:setAITroopsTb(self.oceanWarAI)

        self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)

        self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)

        self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)

        if callback then
            callback()
        end
    end
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.type)
    end
    local aiTb=nil
    if AITroopsFleetVoApi:isHaveAITroops() then
        aiTb=AITroopsFleetVoApi:getAITroopsTb()
        aiTb=AITroopsFleetVoApi:getBindFleetAITroopsList(aiTb, fleetInfo, self.type)
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local equipSkillStr = redEquipVoApi:getTmpEquipSkill()

    local function saveCallback()
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        if equipId2 ~= -1 then
            local heroList = {}
            if hero then
                for pos,hid in pairs(hero) do
                    local hVo = heroVoApi:getHeroByHid(hid)
                    if hVo then
                        local tmpVo = {hVo.level,hVo.productOrder}
                        heroList[hid] = tmpVo
                    end
                end
            end
            crossDrillVoApi:requestSaveTroop(setinfoHandler,1,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
        end
    end

    local isChangeFleet=self:isChangeFleet()
    if isChangeFleet==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
    else
        saveCallback()
    end
end

function crossDrillSetTroopTab1:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self.oceanWarTanks,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.oceanWarHero,self.oceanWarTanks,self.type,false)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.type,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)
    -- AI部队
    local isAiSame=AITroopsFleetVoApi:isSameAI(self.type, self.oceanWarAI)

    local isSameOther=GF_isChangeTroops(self.type)
    if isSame==true and isSameHero==true and isSameOther==true and isAiSame then
        return false,costTanks
    else
        return true,costTanks
    end
end

function crossDrillSetTroopTab1:initFormationBtn()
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

function crossDrillSetTroopTab1:setTanksRestore()
    local tType=self.type
    for i=1,6 do
        local id=i 
        if self.oceanWarTanks and self.oceanWarTanks[id] and self.oceanWarTanks[id][1] then
            local tid=self.oceanWarTanks[id][1]
            local num=self.oceanWarTanks[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end

        if self.oceanWarHero then
            local hid=self.oceanWarHero[id]
            if hid then
                heroVoApi:setHeroTroopsByPos(id,hid,tType)
            else
                heroVoApi:setHeroTroopsByPos(id,0,tType)
            end
        end
        if self.oceanWarAI then
            local aid=self.oceanWarAI[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, tType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, tType)
            end
        end
    end
end

function crossDrillSetTroopTab1:refresh()
    self:setTanksRestore()
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.oceanWarTanks,self.oceanWarHero,self.oceanWarEquip,self.oceanWarPlane,self.oceanWarEquipSkill,self.oceanWarAI)  
end

function crossDrillSetTroopTab1:dispose()

    if G_editLayer and G_editLayer[self.type] and G_editLayer[self.type].dispose then
        G_editLayer[self.type]:dispose()
    end

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
