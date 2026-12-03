
-- 巅峰竞技场 设置挑战阵型
peakArenaSetTroopDialog=commonDialog:new()

function peakArenaSetTroopDialog:new(opponentIdx,opponentType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.troopType = G_troopType_peakArena2
    nc.currentShow = 1
    nc.opponentIdx = opponentIdx
    nc.opponentType = opponentType

    require "luascript/script/config/gameconfig/worldGroundCfg"
    return nc
end

--设置对话框里的tableView
function peakArenaSetTroopDialog:initTableView()

    self.panelLineBg:setVisible(false)

    local function callback(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(self.troopType,self.bgLayer,self.layerNum,callback,nil,nil,nil,G_VisibleSizeHeight-G_is5x(270,200))
    peakArenaVoApi:addSeaEffectInfo(self.bgLayer,35,G_textY,peakArenaVoApi:getAttackSeaType())

    local function attackHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.opponentType~=3 then
            if peakArenaVoApi:checkPeakStatus1(1)==false or peakArenaVoApi:checkPeakStatus2(3)==false or peakArenaVoApi:checkCanBattle()==false then
                do return end
            end
        elseif peakArenaVoApi:checkPeakStatus1(2)==false then
            do return end
        end
        self:attackHandler()
    end
    local attackItem=G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("alliance_challenge_fight"), G_UI_Btn5, G_UI_Btn5, attackHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})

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
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,self.troopType,self.currentShow,self.bgLayer)
    end
    local formationItem=G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, showFormation, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
end

function peakArenaSetTroopDialog:attackHandler(callback)
  
    local isEable=true
    -- 舰队为空的数量
    local num=0
    local type=self.troopType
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
    local changeFlag = G_checkTroopsChanged(self.troopType,self.bgLayer,self.layerNum)
    if changeFlag==true then
        if self.bgLayer then
            -- 总带兵量
            local totalTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11055),"CCLabelTTF")
            if totalTroopsNumLb then
                totalTroopsNumLb:setString(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(self.troopType)}))
            end
            -- 繁荣度带兵量
            local boomTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11056),"CCLabelTTF")
            if boomTroopsNumLb then
                local boomTroops = boomVoApi:getTroopsAdd()
                boomTroopsNumLb:setString("+"..boomTroops)
            end
        end
    end

    local oldGrade = peakArenaVoApi:getMyGrade()
    local oldRank = peakArenaVoApi:getMyRank()
    local function setinfoHandler(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            local fleetInfo=tankVoApi:getTanksTbByType(self.troopType)
            if fleetInfo then
                for k,v in pairs(fleetInfo) do
                    if v and v[1] and v[2] then
                        local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                        local num=tonumber(v[2])
                        tankVoApi:setTanksByType(self.troopType,k,tid,num)
                    else
                        tankVoApi:deleteTanksTbByType(self.troopType,k)
                    end
                end
            end

            local heroList=heroVoApi:getTroopsHeroList()
            heroVoApi:setPeakArenaAttackHeroList(heroList)

            local equipId = superEquipVoApi:getTmpEquip()
            equipId = superEquipVoApi:getMasterStrForBattle(equipId)
            superEquipVoApi:setBattleEquip(self.troopType,equipId)
            superEquipVoApi:setTmpEquip(equipId,self.troopType)

            local planePos = planeVoApi:getTmpEquip()
            planeVoApi:setBattleEquip(self.troopType,planePos)

            local aiTb=AITroopsFleetVoApi:getAITroopsTb()
            AITroopsFleetVoApi:setAITroopsByType(self.troopType, aiTb)

            GF_saveTemTroops(self.troopType)

            local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
            redEquipVoApi:setBattleEquipSkill(self.troopType,equipSkillStr)

            if sData.data.report then
                local battleData={}
                battleData.data={}
                battleData.battleType=G_troopType_peakArena2
                battleData.data.report=sData.data.report
                local function battleCloseCallBack()
                    if self.opponentType~=3 then
                        peakArenaVoApi:showGradeChangeHandler(self.layerNum+1,oldGrade,oldRank,2)
                        eventDispatcher:dispatchEvent("peakArena.main.refresh")
                    end
                end
                battleScene:initData(battleData,self.layerNum+1,battleCloseCallBack)
                self:close()
            end
        elseif sData.ret==-30610 or sData.ret==-30611 or sData.ret==-30612 or sData.ret==-30613 then
            local function refreshOpponentData()
                self:close()
                if sData.ret==-30611 then
                    peakArenaVoApi:showGradeChangeHandler(self.layerNum+1,oldGrade,oldRank,2)
                end
                eventDispatcher:dispatchEvent("peakArena.main.refresh")
            end
            peakArenaVoApi:requestInitData(refreshOpponentData,1,1)
        end
    end
    local fleetInfo=tankVoApi:getTanksTbByType(self.troopType)
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.troopType)
    end
    local aiTb=nil
    if AITroopsFleetVoApi:isHaveAITroops() then
        aiTb=AITroopsFleetVoApi:getAITroopsTb()
        aiTb=AITroopsFleetVoApi:getBindFleetAITroopsList(aiTb, fleetInfo, self.troopType)
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local equipSkillStr=redEquipVoApi:getTmpEquipSkill()
    local function atkHandler()
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        if equipId2 ~= -1 then
            socketHelper:peakArenaOpponentChallenge(setinfoHandler,fleetInfo,hero,equipId2,planePos,equipSkillStr,self.opponentIdx,self.opponentType,aiTb)
        end

    end
    atkHandler()
end

function peakArenaSetTroopDialog:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil    
end
