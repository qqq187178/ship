-- 海底蓝洞 设置部队
blueCaveSetTroopDialog=commonDialog:new()
function blueCaveSetTroopDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
	nc.type=G_FIGHT_TYPE_blueCave
    nc.oceanTanks={{},{},{},{},{},{}}
    nc.oceanWarHero={0,0,0,0,0,0}
    nc.oceanWarAI={0,0,0,0,0,0}
    nc.oceanWarEquip=0
    nc.oceanWarPlane=nil
    nc.oceanWarEquipSkill=nil
    nc.currentShow=1

    nc.saveFlag = false

	return nc
end

function blueCaveSetTroopDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)

    blueCaveVoApi:resetTroopFleetLine()

    self:initTabLayer()
end

function blueCaveSetTroopDialog:initTableView()
    
end

function blueCaveSetTroopDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    -- if G_isNull(self.partUpBtnItem) == false then
    --     if mechaVoApi:checkPartUpCanUpgrade(self.selectId) == true then
    --         G_addRedPointSp(self.partUpBtnItem,ccp(55,55))
    --     else
    --         G_removeRedPointSp(self.partUpBtnItem)
    --     end
    -- end
end

function blueCaveSetTroopDialog:initTabLayer()
    local function callback(flag)
        self.currentShow=flag+1
    end
    self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
    tankVoApi:setOtherWarTempTanks(self.type,self.oceanWarTanks)
    self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))
    self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
    self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)
    self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)
    self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback,nil,nil,false,G_VisibleSizeHeight-G_is5x(250,220))
    self:initSaveBtn()
end

function blueCaveSetTroopDialog:initSaveBtn()

    local saveMenu=CCMenu:create()
    saveMenu:setPosition(0,0)
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.bgLayer:addChild(saveMenu,3)

    local function save()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if blueCaveVoApi:getTurnAttackNum() > 0 then
            local function requestCallBack()
                self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
                tankVoApi:setOtherWarTempTanks(self.type,self.oceanWarTanks)
                self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))
                self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
                GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.oceanWarTanks,self.oceanWarHero,self.oceanWarEquip,self.oceanWarPlane,self.oceanWarEquipSkill,self.oceanWarAI)  
            end
            blueCaveVoApi:requestTroopExchangeFleet(requestCallBack)
        else
            self:saveHandler()
        end
    end
    local saveBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",save,nil,getlocal("arena_save"),G_getLS(22,18))
    saveBtn:setAnchorPoint(ccp(0.5,0.5))
    saveBtn:setPosition(520,G_troopsBtnY)
    saveMenu:addChild(saveBtn)

    if blueCaveVoApi:getTurnAttackNum() > 0 then
        do return end
    end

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
    formationBtn:setPosition(ccp(120,G_troopsBtnY))
    saveMenu:addChild(formationBtn)
end

function blueCaveSetTroopDialog:saveHandler(callback)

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

        self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))

        self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))
        heroVoApi:setTroopsByTb(self.oceanWarHero)

        self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
        AITroopsFleetVoApi:setAITroopsTb(self.oceanWarAI)

        self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)

        self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)

        self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)

        self.saveFlag = true
        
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
            blueCaveVoApi:requestSetTroop(setinfoHandler,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
        end
    end

    local isChangeFleet=self:isChangeFleet()
    if isChangeFleet==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),28)
    else
        saveCallback()
    end
end

function blueCaveSetTroopDialog:isChangeFleet()
    if blueCaveVoApi:getTurnAttackNum() > 0 then
        do return false end
    end
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local isSame=tankVoApi:checkFleetChanged(self.oceanWarTanks,fleetInfo)
    local hero1=heroVoApi:getBindFleetHeroList(self.oceanWarHero,self.oceanWarTanks,self.type,false)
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

function blueCaveSetTroopDialog:setTanksRestore()
    if blueCaveVoApi:getTurnAttackNum() > 0 then
        do return end
    end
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

function blueCaveSetTroopDialog:refresh()
    if blueCaveVoApi:getTurnAttackNum() > 0 then
        do return end
    end
    self:setTanksRestore()
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.oceanWarTanks,self.oceanWarHero,self.oceanWarEquip,self.oceanWarPlane,self.oceanWarEquipSkill,self.oceanWarAI)  
end

function blueCaveSetTroopDialog:close()
    local isChangeFleet=self:isChangeFleet()
    if isChangeFleet==true then
        local function onConfirm()
            local function saveBack()
                self:close2(hasAnim)
            end
            self:saveHandler(saveBack)
        end
        local function onCancle()
            self:setTanksRestore()
            self:close2(hasAnim)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+1,nil,nil,onCancle)
    else
        self:close2(hasAnim)
    end
end

function blueCaveSetTroopDialog:dispose()

    if self.saveFlag == true then
        eventDispatcher:dispatchEvent("blueCave.main.refresh",{})
    end

    if G_editLayer and G_editLayer[self.type] and G_editLayer[self.type].dispose then
        G_editLayer[self.type]:dispose()
    end

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
