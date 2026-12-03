allianceWar2TroopsDialogTab2={}

function allianceWar2TroopsDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.type=32
    self.bgLayer=nil
    self.layerNum=nil
    -- self.selectedTabIndex=0
    self.parent=nil

    -- self.maskSp=nil
    -- self.saveTimeLb=nil
    -- self.leftTimeLb=nil
    -- self.cannotSaveLb=nil

    -- self.maxPowerBtn=nil
    -- self.fundsBtn=nil
    self.formationBtn=nil

    self.allianceWar2Tanks={{},{},{},{},{},{}}
    self.allianceWar2Hero={0,0,0,0,0,0}
    self.allianceWar2AI={0,0,0,0,0,0}

    self.currentShow=1
    self.currentFundsLb=nil
    
    return nc
end

function allianceWar2TroopsDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTabLayer()
    self:doUserHandler()

    return self.bgLayer
end

function allianceWar2TroopsDialogTab2:initTabLayer()
    local function callback(flag)
        self.currentShow=flag+1
    end
    self.allianceWar2Tanks=G_clone(tankVoApi:getTanksTbByType(self.type))
    --G_dayin(self.allianceWar2Tanks)
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback)
    self.allianceWar2Hero=G_clone(heroVoApi:getAllianceWar2HeroList())
    self.allianceWar2AI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
    tankVoApi:setAllianceWar2TempTanks(G_clone(tankVoApi:getTanksTbByType(self.type)))

    self:initSaveBtn()
    self:initFormationBtn()
    self:initDesc()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        local setFleetStatus=allianceWar2VoApi:getSetFleetStatus()
        local isChangeFleet,costTanks=self:isChangeFleet()
        if setFleetStatus==0 and isChangeFleet==true then
            local function onConfirm()
                local function saveBack()
                    if self.parent and self.parent.close then
                        self.parent:close()
                    end
                end
                self:saveHandler(saveBack)
            end
            local function onCancle()
                if self.parent and self.parent.close then
                    self.parent:close()
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+1,nil,nil,onCancle)
        else
            if self.parent and self.parent.close then
                self.parent:close()
            end
        end
    end
    local closeBtnItem = GetButtonItem("closeBtn_2020.png","closeBtn_2020.png","closeBtn_2020.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    local closeMenu = CCMenu:createWithItem(closeBtnItem)
    closeMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    closeMenu:setPosition(ccp(self.bgLayer:getContentSize().width-closeBtnItem:getContentSize().width,self.bgLayer:getContentSize().height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeMenu)
end

function allianceWar2TroopsDialogTab2:initSaveBtn()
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

    self.saveBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("arena_save"), "newUI_btn4.png", "newUI_btn4.png", save, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})

end

function allianceWar2TroopsDialogTab2:saveHandler(callback)
    local setFleetStatus,tipStr=allianceWar2VoApi:getSetFleetStatus()
    if setFleetStatus~=0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        do return end
    end


    local isEable=true
    local num=0;
    local type=self.type
    for k,v in pairs(tankVoApi:getTanksTbByType(type)) do
        if SizeOfTable(v)==0 then
            num=num+1;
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

    -- if self:judgeFight() then
    --     do
    --         return
    --     end
    -- end

    local function setinfoHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local cityID=allianceWar2VoApi:getTargetCity()
            local status=allianceWar2VoApi:getStatus(cityID)
            local function callbackHandler(ret1,sData1)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
                allianceWar2VoApi:setInitFlag(1)
                local type=self.type
                self.allianceWar2Tanks=G_clone(tankVoApi:getTanksTbByType(type))
                local heroList=heroVoApi:getTroopsHeroList()
                heroVoApi:setAllianceWar2HeroList(heroList)
                self.allianceWar2Hero=G_clone(heroVoApi:getAllianceWar2HeroList())
                allianceWar2VoApi:setLastSetFleetTime(base.serverTime)
                -- 超级装备
                local equipId = superEquipVoApi:getTmpEquip()
                superEquipVoApi:setBattleEquip(self.type,equipId)
                local planePos = planeVoApi:getTmpEquip()
                planeVoApi:setBattleEquip(self.type,planePos)
                local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
                redEquipVoApi:setBattleEquipSkill(self.type,equipSkillStr)
                local aiTb=AITroopsFleetVoApi:getAITroopsTb()
                AITroopsFleetVoApi:setAITroopsByType(32, aiTb)
                self.allianceWar2AI=G_clone(aiTb)
                GF_saveTemTroops(32)
                local savedTroops={tanks=G_clone(tankVoApi:getTanksTbByType(type)),hero=G_clone(heroVoApi:getAllianceWar2HeroList()),equip=equipId, at=aiTb}
                savedTroops=GF_reqAddTroops(savedTroops, 32)
                allianceWar2VoApi:setSavedTroops(savedTroops)
                tankVoApi:setAllianceWar2TempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
                -- 设置将领
                allianceWar2VoApi:setCurHero(sData1)
                -- 设置装备
                allianceWar2VoApi:setCurEquip(sData1)
                
                -- 获取当前部队
                local curTanksTb=tankVoApi:getTanksTbByType(31)
                -- 当前是否有部队
                local isUseCurTroops = false 
                -- 预设部队成功之后，需要保存当前部队 
                if status==30 and curTanksTb and SizeOfTable(curTanksTb)>0 then
                    for k,v in pairs(curTanksTb) do
                        if v and v[1] and v[2] and tonumber(v[2])>0 then
                            -- 有部队
                            isUseCurTroops = true
                        end
                    end
                    if isUseCurTroops==false then
                        for k,v in pairs(savedTroops.tanks) do
                            tankVoApi:setTanksByType(31,k,v[1],v[2])
                        end
                    end
                end

                local asId = warAirShipTroopsVoApi:getTempAirShipId(32)
                warAirShipTroopsVoApi:setTempAirShipId(31, asId)

                local mechaIdTemp = mechaTroopsVoApi:getTempMechaId(32)
                if mechaIdTemp == nil or mechaIdTemp == "" then
                    mechaTroopsVoApi:setTempMechaId(31,nil)
                else
                    mechaTroopsVoApi:setTempMechaId(31, mechaIdTemp)
                end

                self:tick()
                if callback then
                    callback()
                end
            end
            -- 状态为战斗中
            if status==30 then
                local function requestCallback(fn1,data1)
                    local ret1,sData1=base:checkServerData(data1)
                    G_isShowTip=true
                    if ret1==true then
                        callbackHandler(ret1,sData1)
                    end
                end
                local initFlag=nil
                if allianceWar2VoApi:getInitFlag()==-1 then
                    initFlag=true
                end
                G_isShowTip=false
                socketHelper:alliancewarnewGet(allianceWar2VoApi:getTargetCity(),initFlag,requestCallback)
            else
                callbackHandler()
            end
        end
    end
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        -- local heroList=heroVoApi:getAllianceWar2HeroList()
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.type)
    end
    local equipId = superEquipVoApi:getTmpEquip()    
    local planePos = planeVoApi:getTmpEquip()
    local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
    local at=AITroopsFleetVoApi:getAITroopsTb()
    local function saveCallback()
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        if equipId2 ~= -1 then
            socketHelper:alliancewarnewSetinfo(fleetInfo,hero,setinfoHandler,equipId2,planePos,equipSkillStr,at)
        end
    end
    -- local costTanks,isSame=tankVoApi:setFleetCostTanks(self.allianceWar2Tanks,fleetInfo)
    local isChangeFleet,costTanks=self:isChangeFleet()
    -- print("isChangeFleet",isChangeFleet)
    if isChangeFleet==false then
    -- if isSame==true then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
    else
        if costTanks and SizeOfTable(costTanks)>0 then
            smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costTanks,1)
        else
            saveCallback()
        end
    end
end

function allianceWar2TroopsDialogTab2:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self.allianceWar2Tanks,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.allianceWar2Hero,self.allianceWar2Tanks,self.type,false)
    -- local heroList=heroVoApi:getWorldWarHeroList(self.selectedTabIndex+1)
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

function allianceWar2TroopsDialogTab2:initFormationBtn()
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
    self.formationBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, showFormation, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
end

function allianceWar2TroopsDialogTab2:initDesc()
    local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(304, 70, 1, 1)
    local function cellClick(hd,fn,idx)
    end
    local descBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceWarNew_troops_bkg.png",capInSet,cellClick)
    descBg:setContentSize(CCSizeMake(608,142))
    descBg:ignoreAnchorPointForPosition(false)
    descBg:setAnchorPoint(ccp(0.5,0))
    descBg:setIsSallow(false)
    descBg:setTouchPriority(-(self.layerNum-1)*20-2)
    descBg:setPosition(ccp(G_VisibleSizeWidth/2,G_textY))
    self.bgLayer:addChild(descBg,3)

    local content={getlocal("local_war_troops_preset_desc3"),getlocal("local_war_troops_preset_desc4")}
    local color={G_subTitleColor,G_textColor}--{G_ColorWhite,G_ColorYellowPro}
    local tabelLb=G_LabelTableView(CCSizeMake(descBg:getContentSize().width-30,descBg:getContentSize().height-10),content,22,kCCTextAlignmentLeft,color)
    tabelLb:setPosition(ccp(15,5))
    tabelLb:setAnchorPoint(ccp(0,0))
    tabelLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tabelLb:setMaxDisToBottomOrTop(70)
    descBg:addChild(tabelLb,5)
end


function allianceWar2TroopsDialogTab2:doUserHandler()
    
end

function allianceWar2TroopsDialogTab2:tick()
    
end

function allianceWar2TroopsDialogTab2:setTanksRestore()
    local tType=self.type
    for i=1,6 do
        local id=i 
        if self.allianceWar2Tanks and self.allianceWar2Tanks[id] and self.allianceWar2Tanks[id][1] then
            local tid=self.allianceWar2Tanks[id][1]
            local num=self.allianceWar2Tanks[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end

        if self.allianceWar2Hero then
            local hid=self.allianceWar2Hero[id]
            if hid then
                heroVoApi:setAllianceWar2HeroByPos(id,hid)
            else
                heroVoApi:clearAllianceWar2Troops()
            end
        end
    end
end

function allianceWar2TroopsDialogTab2:refresh()
    heroVoApi:clearTroops()
    self:setTanksRestore()
    G_updateSelectTankLayer(self.type,self.bgLayer,self.layerNum,self.currentShow)  
    self:tick()
end

function allianceWar2TroopsDialogTab2:dispose()
    self:setTanksRestore()

    self.allianceWar2Tanks={{},{},{},{},{},{}}
    self.allianceWar2Hero={0,0,0,0,0,0}

    self.bgLayer=nil
    self.layerNum=nil
    -- self.selectedTabIndex=0

    -- self.maskSp=nil
    -- self.saveTimeLb=nil
    -- self.leftTimeLb=nil
    -- self.cannotSaveLb=nil
    -- self.maxPowerBtn=nil
    self.formationBtn=nil
    self.fundsBtn=nil
    self.currentShow=1
    self.currentFundsLb=nil
    heroVoApi:clearTroops()
end




