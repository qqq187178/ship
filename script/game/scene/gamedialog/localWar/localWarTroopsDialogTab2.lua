localWarTroopsDialogTab2={}

function localWarTroopsDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.type=17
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

    self.localWarTanks={{},{},{},{},{},{}}
    self.localWarHero={0,0,0,0,0,0}
    self.localWarAI={0,0,0,0,0,0}
    self.localwarEquip=0
    self.localWarPlane=nil
    self.currentShow=1
    self.currentFundsLb=nil
    
    return nc
end

function localWarTroopsDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTabLayer()
    self:doUserHandler()

    return self.bgLayer
end

function localWarTroopsDialogTab2:initTabLayer()
    local function callback(flag)
        self.currentShow=flag+1
    end
    self.localWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
    self.localwarEquip = superEquipVoApi:getBattleEquip(self.type)
    self.localWarPlane = planeVoApi:getBattleEquip(self.type)
    self.localWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback)
    self.localWarHero=G_clone(heroVoApi:getLocalWarHeroList())
    self.localWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
    tankVoApi:setLocalWarTempTanks(G_clone(tankVoApi:getTanksTbByType(self.type)))
    self:initSaveBtn()
    self:initFormationBtn()
    self:initDesc()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        local setFleetStatus=localWarVoApi:getSetFleetStatus()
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
    closeMenu:setPosition(ccp(self.bgLayer:getContentSize().width-closeBtnItem:getContentSize().width+5,self.bgLayer:getContentSize().height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeMenu)
end

function localWarTroopsDialogTab2:initSaveBtn()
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

function localWarTroopsDialogTab2:saveHandler(callback)
    local setFleetStatus,tipStr=localWarVoApi:getSetFleetStatus()
    if setFleetStatus~=0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        do return end
    end

    -- local lastTime=localWarVoApi:getLastSetFleetTime()
    -- if lastTime then
    --     local leftTime=serverWarTeamCfg.settingTroopsLimit-(base.serverTime-lastTime)
    --     if leftTime>0 then
    --         do return end
    --     end
    -- end

    local isEable=true
    -- 舰队为空的数量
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

    local function setinfoHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
            local type=self.type
            self.localWarTanks=G_clone(tankVoApi:getTanksTbByType(type))
            local heroList=heroVoApi:getTroopsHeroList()
            heroVoApi:setLocalWarHeroList(heroList)
            self.localWarHero=G_clone(heroVoApi:getLocalWarHeroList())
            localWarVoApi:setLastSetFleetTime(base.serverTime)
            tankVoApi:setLocalWarTempTanks(G_clone(tankVoApi:getTanksTbByType(self.type)))
            self:tick()

            local aiTb=AITroopsFleetVoApi:getAITroopsTb()
            AITroopsFleetVoApi:setAITroopsByType(type, aiTb)
            self.localWarAI=G_clone(aiTb)

            GF_saveTemTroops(type)

            local equipId = superEquipVoApi:getTmpEquip()
            equipId = superEquipVoApi:getMasterStrForBattle(equipId)
            superEquipVoApi:setBattleEquip(self.type,equipId)
            self.localwarEquip = equipId
            local planePos = planeVoApi:getTmpEquip()
            planeVoApi:setBattleEquip(self.type,planePos)
            self.localWarPlane = planePos
            local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
            redEquipVoApi:setBattleEquipSkill(self.type,equipSkillStr)
            self.localWarEquipSkill = equipSkillStr
            if(localWarFightVoApi and localWarFightVoApi.refreshData)then
                localWarFightVoApi:refreshData()
            end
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
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
    local function saveCallback()
        -- wcount   连胜次数    waid  王城的军团id  acount  报名的数量
        local acount,wcount,waid=0,0,0
        local ownCity=localWarVoApi:getOwnCityInfo()
        if ownCity and ownCity.aid then
            local ownAid=tonumber(ownCity.aid) or 0
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if selfAlliance and selfAlliance.aid==ownAid then
            else
                acount=localWarVoApi:getApplyAllianceNum() or 0
                if ownCity.wcount then
                    wcount=tonumber(ownCity.wcount) or 0
                end
                waid=tonumber(ownCity.aid) or 0
            end
        end
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        local at=AITroopsFleetVoApi:getAITroopsTb()
        if equipId2 ~= -1 then
            socketHelper:areawarSetinfo(fleetInfo,hero,wcount,waid,acount,setinfoHandler,equipId2,planePos,equipSkillStr,at)
        end
    end

    local isChangeFleet,costTanks=self:isChangeFleet()
    if isChangeFleet==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
    else
        if costTanks and SizeOfTable(costTanks)>0 then
            smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costTanks)
        else
            saveCallback()
        end
    end
end

function localWarTroopsDialogTab2:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self.localWarTanks,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.localWarHero,self.localWarTanks,self.type,false)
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

function localWarTroopsDialogTab2:initFormationBtn()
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
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,17,self.currentShow,self.bgLayer)
    end

    self.formationBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, showFormation, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
end

function localWarTroopsDialogTab2:initDesc()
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
    local color={G_ColorWhite,G_ColorYellowPro}
    local tabelLb=G_LabelTableView(CCSizeMake(descBg:getContentSize().width-30,descBg:getContentSize().height-10),content,22,kCCTextAlignmentLeft,color)
    tabelLb:setPosition(ccp(15,5))
    tabelLb:setAnchorPoint(ccp(0,0))
    tabelLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tabelLb:setMaxDisToBottomOrTop(70)
    descBg:addChild(tabelLb,5)
end



function localWarTroopsDialogTab2:doUserHandler()
    
end

function localWarTroopsDialogTab2:tick()
    
end

function localWarTroopsDialogTab2:setTanksRestore()
    local tType=self.type
    for i=1,6 do
        local id=i 
        if self.localWarTanks and self.localWarTanks[id] and self.localWarTanks[id][1] then
            local tid=self.localWarTanks[id][1]
            local num=self.localWarTanks[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end

        if self.localWarHero then
            local hid=self.localWarHero[id]
            if hid then
                heroVoApi:setLocalWarHeroByPos(id,hid)
            else
                heroVoApi:setLocalWarHeroByPos(id,0)
            end
        end

        if self.localWarAI then
            local aid=self.localWarAI[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, 17)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, 17)
            end
        end
    end
end

function localWarTroopsDialogTab2:refresh()
    heroVoApi:clearTroops()
    AITroopsFleetVoApi:clearAITroops()
    self:setTanksRestore()
    G_updateSelectTankLayer(self.type,self.bgLayer,self.layerNum,self.currentShow)  
    self:tick()
end

function localWarTroopsDialogTab2:dispose()
    self:setTanksRestore()

    self.localWarTanks={{},{},{},{},{},{}}
    self.localWarHero={0,0,0,0,0,0}
	self.localWarAI={0,0,0,0,0,0}
    self.localwarEquip=0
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




