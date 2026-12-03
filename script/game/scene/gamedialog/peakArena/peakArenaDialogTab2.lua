-- 巅峰竞技场 设置防守部队
peakArenaDialogTab2={}
function peakArenaDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
	nc.type=G_troopType_peakArena1
    nc.oceanTanks={{},{},{},{},{},{}}
    nc.oceanWarHero={0,0,0,0,0,0}
    nc.oceanWarAI={0,0,0,0,0,0}
    nc.oceanWarEquip=0
    nc.oceanWarPlane=nil
    nc.oceanWarEquipSkill=nil
    nc.currentShow=1

	return nc
end

function peakArenaDialogTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function peakArenaDialogTab2:initTabLayer()
    local function callback(flag)
        self.currentShow=flag+1
    end
    self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
    self.oceanWarHero=G_clone(heroVoApi:getPeakArenaDefenseHeroList())
    self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
    self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)
    self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)
    self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback,nil,nil,nil,G_VisibleSizeHeight-G_is5x(270,220))
    self:initSaveBtn()
    self:initFormationBtn()
    peakArenaVoApi:addSeaEffectInfo(self.bgLayer,35,G_textY,peakArenaVoApi:getAttackSeaType())

    -- local function close()
    --     PlayEffect(audioCfg.mouseClick)
    --     local isChangeFleet=self:isChangeFleet()
    --     if isChangeFleet==true then
    --         local function onConfirm()
    --             local function saveBack()
    --                 if self.parent and self.parent.close then
    --                     self.parent:close()
    --                 end
    --             end
    --             self:saveHandler(saveBack)
    --         end
    --         local function onCancle()
    --             if self.parent and self.parent.close then
    --                 self.parent:close()
    --             end
    --         end
    --         smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+1,nil,nil,onCancle)
    --     else
    --         if self.parent and self.parent.close then
    --             self.parent:close()
    --         end
    --     end
    -- end
    -- local closeBtnItem = GetButtonItem("newUI_clost_btn.png","newUI_clost_btn_down.png","newUI_clost_btn_down.png",close,nil,nil,nil);
    -- closeBtnItem:setPosition(0,0)
    -- closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    -- local closeMenu = CCMenu:createWithItem(closeBtnItem)
    -- closeMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    -- closeMenu:setPosition(ccp(self.bgLayer:getContentSize().width-closeBtnItem:getContentSize().width,self.bgLayer:getContentSize().height-closeBtnItem:getContentSize().height))
    -- self.bgLayer:addChild(closeMenu)
end

function peakArenaDialogTab2:initSaveBtn()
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
    local saveBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("arena_save"), G_UI_Btn5, G_UI_Btn5, save, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
    
end

function peakArenaDialogTab2:saveHandler(callback)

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

    local function setinfoHandler(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then

            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)

            local fleetInfo=tankVoApi:getTanksTbByType(self.type)
            if fleetInfo then
                for k,v in pairs(fleetInfo) do
                    if v and v[1] and v[2] then
                        local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                        local num=tonumber(v[2])
                        tankVoApi:setTanksByType(self.type,k,tid,num)
                    else
                        tankVoApi:deleteTanksTbByType(self.type,k)
                    end
                end
            end
            self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))

            local heroList=heroVoApi:getTroopsHeroList()
            heroVoApi:setPeakArenaDefenseHeroList(heroList)
            self.oceanWarHero=G_clone(heroVoApi:getPeakArenaDefenseHeroList())

            local aiTb=AITroopsFleetVoApi:getAITroopsTb()
            AITroopsFleetVoApi:setAITroopsByType(self.type, aiTb)
            self.oceanWarAI=G_clone(aiTb)

            GF_saveTemTroops(self.type)

            local equipId = superEquipVoApi:getTmpEquip()
            equipId = superEquipVoApi:getMasterStrForBattle(equipId)
            superEquipVoApi:setBattleEquip(self.type,equipId)
            superEquipVoApi:setTmpEquip(equipId,self.type)
            self.oceanWarEquip = equipId

            local planePos = planeVoApi:getTmpEquip()
            planeVoApi:setBattleEquip(self.type,planePos)
            self.oceanWarPlane = planePos

            local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
            redEquipVoApi:setBattleEquipSkill(self.type,equipSkillStr)
            self.oceanWarEquipSkill = equipSkillStr

            if callback then
                callback()
            end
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
            socketHelper:peakArenaOpponentSetTroops(setinfoHandler,fleetInfo,hero,equipId,planePos,heroList,equipSkillStr,aiTb)
        end
    end

    local isChangeFleet=self:isChangeFleet()
    if isChangeFleet==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
    else
        saveCallback()
    end
end

function peakArenaDialogTab2:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self.oceanWarTanks,fleetInfo)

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

function peakArenaDialogTab2:initFormationBtn()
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
    local formationBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, showFormation, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
end

function peakArenaDialogTab2:setTanksRestore()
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
                heroVoApi:setPeakArenaDefenseHeroByPos(id,hid)
            else
                heroVoApi:setPeakArenaDefenseHeroByPos(id,0)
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

function peakArenaDialogTab2:refresh()
    self:setTanksRestore()
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.oceanWarTanks,self.oceanWarHero,self.oceanWarEquip,self.oceanWarPlane,self.oceanWarEquipSkill,self.oceanWarAI)  
end

function peakArenaDialogTab2:dispose()

	self:setTanksRestore()
    heroVoApi:clearTroops()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
