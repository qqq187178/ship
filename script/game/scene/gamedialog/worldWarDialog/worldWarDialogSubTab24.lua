worldWarDialogSubTab24={}

function worldWarDialogSubTab24:new()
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

    self.selectedTabIndex=2
    self.bgLayer3=nil
    self.maxPowerBtn3=nil
    self.worldWarTanks3={{},{},{},{},{},{}}
    self.worldWarHero3={0,0,0,0,0,0}
    self.worldWarAI3={0,0,0,0,0,0}
    self.worldWarEquip3 = nil
    self.worldWarPlane3=nil
    self.worldWarEquipSkill3=nil
    self.currentShow=1
	
    return nc
end

function worldWarDialogSubTab24:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.parent=parent

    self:initTableView()
    self:initTabLayer()
    self:doUserHandler()

    return self.bgLayer
end

--设置对话框里的tableView
function worldWarDialogSubTab24:initTableView()
    local function callBack(...)
    	-- return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-50,G_VisibleSizeHeight),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setPosition(ccp(50,115))
    -- self.bgLayer:addChild(self.tv,1)
    -- self.tv:setMaxDisToBottomOrTop(self.normalHeight)
end

function worldWarDialogSubTab24:initTabLayer()
    self:initTabLayer1()
    self:initSaveBtn()
    self:initFormationBtn()
end

function worldWarDialogSubTab24:initTabLayer1()
	self.bgLayer3=CCLayer:create()
    self.bgLayer:addChild(self.bgLayer3,2)

    local function callback(flag)
        self.currentShow=flag+1
    end
    local type=self.selectedTabIndex+13
    self.worldWarTanks3=G_clone(tankVoApi:getTanksTbByType(type))
    self.maxPowerBtn3=G_addSelectTankLayer(type,self.bgLayer3,self.layerNum,callback)
    self.worldWarHero3=G_clone(heroVoApi:getWorldWarHeroList(self.selectedTabIndex+1))
    self.worldWarEquip3 = superEquipVoApi:getBattleEquip(type)
    self.worldWarAI3=G_clone(AITroopsFleetVoApi:getAITroopsByType(type))
    self.worldWarPlane3 = planeVoApi:getBattleEquip(type)
    self.worldWarEquipSkill3 = redEquipVoApi:getBattleEquipSkill(type)
    tankVoApi:setWorldWarTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
end

function worldWarDialogSubTab24:initSaveBtn()
    local function save()
        self:saveHandler()
    end
    self.saveBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("arena_save"), G_UI_Btn5, G_UI_Btn5, save, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=3})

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

    local lastTime=worldWarVoApi:getLastSetFleetTime(self.selectedTabIndex+1)
    if lastTime then
        local leftTime=worldWarCfg.settingTroopsLimit-(base.serverTime-lastTime)
        if leftTime>0 then
            self.saveBtn:setEnabled(false)

            self.saveTimeLb:setVisible(true)
            self.leftTimeLb:setVisible(true)
            self.leftTimeLb:setString(GetTimeForItemStr(leftTime))
        end
    end
    
end


function worldWarDialogSubTab24:saveHandler(callFunc)
    local type=self.selectedTabIndex+13
    local isCanSetFleet=worldWarVoApi:getIsCanSetFleet(self.selectedTabIndex+1,self.layerNum)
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
                self.worldWarTanks3=G_clone(tankVoApi:getTanksTbByType(type))
                local heroList=heroVoApi:getTroopsHeroList()
                heroVoApi:setWorldWarHeroList(self.selectedTabIndex+1,heroList)
                self.worldWarHero3=G_clone(heroVoApi:getWorldWarHeroList(self.selectedTabIndex+1))
                worldWarVoApi:setLastSetFleetTime(self.selectedTabIndex+1,base.serverTime)
                tankVoApi:setWorldWarTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))

                local aiTb=AITroopsFleetVoApi:getAITroopsTb()
                AITroopsFleetVoApi:setAITroopsByType(type, aiTb)
                self.worldWarAI3=G_clone(aiTb)

                GF_saveTemTroops(type)

                local equipId = superEquipVoApi:getTmpEquip(type)
                superEquipVoApi:setBattleEquip(type,equipId)
                self.worldWarEquip3 = equipId

                local planePos = planeVoApi:getTmpEquip(type)
                planeVoApi:setBattleEquip(type,planePos)
                self.worldWarPlane3 = planePos

                local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
                redEquipVoApi:setBattleEquipSkill(type,equipSkillStr)
                self.worldWarEquipSkill3 = equipSkillStr

                self:tick()
                if callFunc then
                    callFunc()
                end
            end
        end
        local fleetInfo=tankVoApi:getTanksTbByType(self.selectedTabIndex+13)
        local aName
        if allianceVoApi:isHasAlliance() then
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if selfAlliance and selfAlliance.name then
                aName=selfAlliance.name
            end
        end
        local wwhero=nil
        print("heroVoApi:isHaveTroops()",heroVoApi:isHaveTroops())
        if heroVoApi:isHaveTroops()==true then
            -- local heroList=heroVoApi:getWorldWarHeroList(self.selectedTabIndex+1)
            local heroList=heroVoApi:getTroopsHeroList()
            wwhero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.selectedTabIndex+13)
        end
        -- 获取设置的超级装备
        local equipId = superEquipVoApi:getTmpEquip(self.selectedTabIndex+13)
        local planePos=planeVoApi:getTmpEquip(self.selectedTabIndex+13)
        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        local at=AITroopsFleetVoApi:getAITroopsTb()
        local function saveCallback()
            local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
            if equipId2 ~= -1 then
                socketHelper:worldwarSetinfo(self.selectedTabIndex+1,fleetInfo,aName,wwhero,nil,callback,equipId2,planePos,equipSkillStr,at)
            end
        end
        local costTanks,isSame=tankVoApi:worldWarCostTanks(self.worldWarTanks3,fleetInfo)
        local isChangeFleet=self:isChangeFleet()
        if isChangeFleet==false then
        -- if isSame==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
        else
            if costTanks and SizeOfTable(costTanks)>0 then
                smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costTanks,4)
            else
                saveCallback()
            end
        end
    end
end

function worldWarDialogSubTab24:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.selectedTabIndex+13)
    local costTanks,isSame=tankVoApi:worldWarCostTanks(self.worldWarTanks3,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.worldWarHero3,self.worldWarTanks3,self.selectedTabIndex+13,false)
    -- local heroList=heroVoApi:getWorldWarHeroList(self.selectedTabIndex+1)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.selectedTabIndex+13,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)
    
    local isSameOther=GF_isChangeTroops(self.selectedTabIndex+13)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false,costTanks
    else
        return true,costTanks
    end
end

function worldWarDialogSubTab24:initFormationBtn()
	local tType=self.selectedTabIndex+13
	local function readCallback()
    end
    local formationMenu=G_getFormationBtn(self.bgLayer3,self.layerNum,self.currentShow,tType,readCallback)
end

function worldWarDialogSubTab24:doUserHandler()
    local function tmpFunc()
    end
    self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
    self.maskSp:setOpacity(255)
    local size=CCSizeMake(G_VisibleSize.width,G_VisibleSizeHeight-210)
    self.maskSp:setContentSize(size)
    self.maskSp:setAnchorPoint(ccp(0.5,0))
    self.maskSp:setPosition(ccp(G_VisibleSize.width/2,0))
    self.maskSp:setIsSallow(true)
    self.maskSp:setTouchPriority(-(self.layerNum-1)*20-9)
    self.bgLayer:addChild(self.maskSp,4)

    self.cannotSaveLb=GetTTFLabelWrap(getlocal("world_war_cannot_set_fleet2"),30,CCSizeMake(self.maskSp:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.cannotSaveLb:setAnchorPoint(ccp(0.5,0.5))
    self.cannotSaveLb:setPosition(getCenterPoint(self.maskSp))
    self.maskSp:addChild(self.cannotSaveLb,2)
    self.cannotSaveLb:setColor(G_ColorYellowPro)

    self:tick()
end

function worldWarDialogSubTab24:tick()
    if self then
        local setFleetStatus=worldWarVoApi:getSetFleetStatus()
        if setFleetStatus and setFleetStatus>=0 then
            if setFleetStatus==0 then
                if self.maxPowerBtn3 then
                    self.maxPowerBtn3:setEnabled(true)
                end
                if self.saveBtn then
                    self.saveBtn:setEnabled(true)
                end
                if self.maskSp then
                    self.maskSp:setPosition(ccp(10000,0))
                end
            else
                if self.maxPowerBtn3 then
                    self.maxPowerBtn3:setEnabled(false)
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

    	local lastTime=worldWarVoApi:getLastSetFleetTime(self.selectedTabIndex+1) or 0
        local leftTime=worldWarCfg.settingTroopsLimit-(base.serverTime-lastTime)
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

function worldWarDialogSubTab24:setTanksRestore()
    local tType=self.selectedTabIndex+13
    for i=1,6 do
        local id=i
        if self.worldWarTanks3 and self.worldWarTanks3[id] and self.worldWarTanks3[id][1] then
            local tid=self.worldWarTanks3[id][1]
            local num=self.worldWarTanks3[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end
        tankVoApi:setWorldWarTempTanks(self.worldWarTanks3)

        if self.worldWarHero3 then
            local hid=self.worldWarHero3[id]
            if hid then
                heroVoApi:setWorldWarHeroByIndex(self.selectedTabIndex+1,id,hid)
            else
                heroVoApi:deleteWorldWarTroopsByIndex(self.selectedTabIndex+1,id)
            end
        end

        if self.worldWarAI3 then
            local aid=self.worldWarAI3[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, tType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, tType)
            end
        end

        if self.worldWarEquip3 then
            superEquipVoApi:setTmpEquip(self.worldWarEquip3,tType)
        end
        if self.worldWarPlane3 then
            planeVoApi:setTmpEquip(self.worldWarPlane3,tType)
            planeVoApi:setBattleEquip(tType,self.worldWarPlane3)
        end

        if self.worldWarEquipSkill3 then
            redEquipVoApi:setTmpEquipSkill(self.worldWarEquipSkill3)
        end

        -- 设置飞艇
        GF_troopsSaveToTemp(tType)
    end
end

function worldWarDialogSubTab24:updateData()
    heroVoApi:clearTroops()
    self:setTanksRestore()
end
function worldWarDialogSubTab24:refresh()
	heroVoApi:clearTroops()
    self:setTanksRestore()
    G_updateSelectTankLayer(self.selectedTabIndex+13,self.bgLayer3,self.layerNum,self.currentShow)  
    self:tick()
end

function worldWarDialogSubTab24:dispose()
    self:setTanksRestore()

    self.selectedTabIndex=2
    self.bgLayer3=nil
    self.maxPowerBtn3=nil
    self.worldWarTanks3={{},{},{},{},{},{}}
    self.worldWarHero3={0,0,0,0,0,0}
    self.worldWarAI3={0,0,0,0,0,0}
    self.worldWarEquip3 = nil
    self.worldWarPlane3=nil
    self.worldWarEquipSkill3 = nil
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.maskSp=nil
    self.saveTimeLb=nil
    self.leftTimeLb=nil
    self.cannotSaveLb=nil
    self.currentShow=1
end

