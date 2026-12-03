serverWarLocalTroopsSubTab21={}

function serverWarLocalTroopsSubTab21:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.type=24
    self.bgLayer=nil
    self.layerNum=nil
    self.selectedTabIndex=0
    self.parent=nil

    -- self.maskSp=nil
    -- self.saveTimeLb=nil
    -- self.leftTimeLb=nil
    -- self.cannotSaveLb=nil

    -- self.maxPowerBtn=nil
    -- self.fundsBtn=nil
    self.formationBtn=nil
    self.saveBtn=nil

    self.serverWarLocalTanks1={{},{},{},{},{},{}}
    self.serverWarLocalTanks2={{},{},{},{},{},{}}
    self.serverWarLocalTanks3={{},{},{},{},{},{}}
    self.serverWarLocalHero1={0,0,0,0,0,0}
    self.serverWarLocalHero2={0,0,0,0,0,0}
    self.serverWarLocalHero3={0,0,0,0,0,0}
    self.serverWarLocalAI1={0,0,0,0,0,0}
    self.serverWarLocalAI2={0,0,0,0,0,0}
    self.serverWarLocalAI3={0,0,0,0,0,0}
    self.serverWarLocalEmblem1=nil
    self.serverWarLocalEmblem2=nil
    self.serverWarLocalEmblem3=nil
    self.serverWarLocalPlane1=nil
    self.serverWarLocalPlane2=nil
    self.serverWarLocalPlane3=nil

    self.serverWarLocalEquipSkill1=nil

    self.currentShow={1,1,1}
    self.currentFundsLb=nil
    
    return nc
end

function serverWarLocalTroopsSubTab21:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTabLayer()
    self:doUserHandler()
    return self.bgLayer
end

function serverWarLocalTroopsSubTab21:initTabLayer()
    local type=self.type+self.selectedTabIndex
    local function callback(flag)
        self.currentShow[self.selectedTabIndex+1]=flag+1
    end
    self["serverWarLocalTanks"..(self.selectedTabIndex+1)]=G_clone(tankVoApi:getTanksTbByType(type))
    G_addSelectTankLayer(type,self.bgLayer,self.layerNum,callback,nil,nil,nil,G_VisibleSizeHeight-280)
    self["serverWarLocalHero"..(self.selectedTabIndex+1)]=G_clone(heroVoApi:getServerWarLocalHeroList(self.selectedTabIndex+1))

    self["serverWarLocalAI"..(self.selectedTabIndex+1)]=G_clone(AITroopsFleetVoApi:getAITroopsByType(type))

    tankVoApi:setServerWarLocalTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
    self["serverWarLocalEmblem"..(self.selectedTabIndex+1)]=G_clone(superEquipVoApi:getTmpEquip(type))
    self["serverWarLocalPlane"..(self.selectedTabIndex+1)]=G_clone(planeVoApi:getTmpEquip(type))
    self["serverWarLocalEquipSkill"..(self.selectedTabIndex+1)]=G_clone(redEquipVoApi:getTmpEquipSkill())
    self:initSaveBtn()
    self:initFormationBtn()
    self:initDesc()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        local setFleetStatus=serverWarLocalVoApi:getSetFleetStatus()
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

function serverWarLocalTroopsSubTab21:initSaveBtn()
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

    self.saveBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("arena_save"), G_UI_Btn5, G_UI_Btn5, save, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
    
    
end

function serverWarLocalTroopsSubTab21:saveHandler(callback)
    local setFleetStatus,tipStr=serverWarLocalVoApi:getSetFleetStatus()
    if setFleetStatus~=0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        do return end
    end

    -- local lastTime=serverWarLocalVoApi:getLastSetFleetTime()
    -- if lastTime then
    --     local leftTime=serverWarTeamCfg.settingTroopsLimit-(base.serverTime-lastTime)
    --     if leftTime>0 then
    --         do return end
    --     end
    -- end

    local isEable=true
    local num=0;
    local type=self.type+self.selectedTabIndex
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

    -- if self:judgeFight() then
    --     do
    --         return
    --     end
    -- end

    local function setinfoHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
            local type=self.type+self.selectedTabIndex
            self["serverWarLocalTanks"..(self.selectedTabIndex+1)]=G_clone(tankVoApi:getTanksTbByType(type))
            local heroList=heroVoApi:getTroopsHeroList()
            heroVoApi:setServerWarLocalHeroList(self.selectedTabIndex+1,heroList)

            local aiTb=AITroopsFleetVoApi:getAITroopsTb()
            AITroopsFleetVoApi:setAITroopsByType(type, aiTb)
            self["serverWarLocalAI"..(self.selectedTabIndex+1)]=G_clone(aiTb)

            print("jsdlfjdslfjdslfjdslfdskj", self.selectedTabIndex+1, type)

            self["serverWarLocalHero"..(self.selectedTabIndex+1)]=G_clone(heroVoApi:getServerWarLocalHeroList(self.selectedTabIndex+1))
            serverWarLocalVoApi:setLastSetFleetTimeByIdx(self.selectedTabIndex+1,base.serverTime)
            tankVoApi:setServerWarLocalTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
            
            local emblemId=superEquipVoApi:getTmpEquip(type)
            superEquipVoApi:setBattleEquip(type,emblemId)
            self["serverWarLocalEmblem"..(self.selectedTabIndex+1)]=emblemId

            local planePos=planeVoApi:getTmpEquip(type)
            planeVoApi:setBattleEquip(type,planePos)
            self["serverWarLocalPlane"..(self.selectedTabIndex+1)]=planePos

            local equipSkillStr=redEquipVoApi:getTmpEquipSkill()
            redEquipVoApi:setBattleEquipSkill(type,equipSkillStr)
            self["serverWarLocalEquipSkill"..(self.selectedTabIndex+1)]=equipSkillStr

            GF_saveTemTroops(type)

            self:tick()

            if(serverWarLocalFightVoApi and serverWarLocalFightVoApi.refreshData)then
                serverWarLocalFightVoApi:refreshData()
            end
            if(serverWarLocalMapScene and serverWarLocalMapScene.checkTroopAlert)then
                serverWarLocalMapScene:checkTroopAlert()
            end
            --部队现状变化
            if serverWarLocalFightVoApi:checkTroopInBase(self.selectedTabIndex+1)==false then
            else
                local tType=type+3
                tankVoApi:clearTanksTbByType(tType)
                local tmpTanks={{},{},{},{},{},{}}
                tmpTanks=G_clone(tankVoApi:getTanksTbByType(type))
                for k,v in pairs(tmpTanks) do
                    if v and v[1] and v[2] then
                        tankVoApi:setTanksByType(tType,k,v[1],v[2])
                    else
                        tankVoApi:deleteTanksTbByType(tType,k)
                    end
                end
                heroVoApi:deleteServerWarLocalCurTroopsByIndex(self.selectedTabIndex+1)
                local tmpHero=G_clone(heroVoApi:getServerWarLocalHeroList(self.selectedTabIndex+1))
                heroVoApi:setServerWarLocalCurHeroList(self.selectedTabIndex+1,tmpHero)

                local tmpAi=G_clone(AITroopsFleetVoApi:getAITroopsByType(type))
                AITroopsFleetVoApi:setAITroopsByType(tType, tmpAi)

                GF_troopsAToB(type, tType)
            end
            if callback then
                callback()
            end
        end
    end
    local fleetInfo=tankVoApi:getTanksTbByType(type)
    local hero={0,0,0,0,0,0}
    if heroVoApi:isHaveTroops()==true then
        -- local heroList=heroVoApi:getServerWarLocalHeroList(self.selectedTabIndex+1)
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,type)
    end
    -- local aName
    -- if allianceVoApi:isHasAlliance() then
    --     local selfAlliance=allianceVoApi:getSelfAlliance()
    --     if selfAlliance and selfAlliance.name then
    --         aName=selfAlliance.name
    --     end
    -- end
    
    local function saveCallback()
        local line=self.selectedTabIndex+1
        local emblemId=superEquipVoApi:getTmpEquip(type)
        local planePos=planeVoApi:getTmpEquip(type)
        local equipSkillStr=redEquipVoApi:getTmpEquipSkill()
        local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        serverWarLocalVoApi:setFleetAndFunds(nil,line,fleetInfo,hero,setinfoHandler,nil,emblemId,planePos,equipSkillStr,aiTb)
    end
    -- local costTanks,isSame=tankVoApi:setFleetCostTanks(self["serverWarLocalTanks"..(self.selectedTabIndex+1)],fleetInfo)
    local isChangeFleet,costTanks=self:isChangeFleet()
    if isChangeFleet==false then
    -- if isSame==true then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
    else
        if costTanks and SizeOfTable(costTanks)>0 then
            smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costTanks,6)
        else
            saveCallback()
        end
    end
end

function serverWarLocalTroopsSubTab21:isChangeFleet()
    local type=self.type+self.selectedTabIndex
    local fleetInfo=tankVoApi:getTanksTbByType(type)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self["serverWarLocalTanks"..(self.selectedTabIndex+1)],fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self["serverWarLocalHero"..(self.selectedTabIndex+1)],self["serverWarLocalTanks"..(self.selectedTabIndex+1)],type,false)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,type,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)
    
    local isSameOther=GF_isChangeTroops(type)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false,costTanks
    else
        return true,costTanks
    end
end

function serverWarLocalTroopsSubTab21:initFormationBtn()
    local type=self.type+self.selectedTabIndex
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
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,type,self.currentShow[self.selectedTabIndex+1],self.bgLayer)
    end
    self.formationBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, showFormation, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
end

function serverWarLocalTroopsSubTab21:initDesc()
    local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(20, 20, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    local descBg=LuaCCScale9Sprite:createWithSpriteFrameName("NoticeLine.png",capInSet,cellClick)
    descBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,100))
    descBg:setPosition(ccp(G_VisibleSizeWidth/2,G_textY))
    descBg:ignoreAnchorPointForPosition(false)
    descBg:setAnchorPoint(ccp(0.5,0))
    descBg:setIsSallow(false)
    descBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(descBg,3)

    local content={getlocal("local_war_troops_preset_desc3"),getlocal("local_war_troops_preset_desc4"),getlocal("serverWarLocal_troops_preset_desc")}
    local color={G_ColorWhite,G_ColorYellowPro,G_ColorRed}
    local tabelLb=G_LabelTableView(CCSizeMake(descBg:getContentSize().width-10,descBg:getContentSize().height-10),content,22,kCCTextAlignmentLeft,color)
    tabelLb:setPosition(ccp(5,5))
    tabelLb:setAnchorPoint(ccp(0,0))
    tabelLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tabelLb:setMaxDisToBottomOrTop(70)
    descBg:addChild(tabelLb,5)
end


function serverWarLocalTroopsSubTab21:doUserHandler()
    
end

function serverWarLocalTroopsSubTab21:tick()
    
end

function serverWarLocalTroopsSubTab21:setTanksRestore()
    local tType=self.type+self.selectedTabIndex
    for i=1,6 do
        local id=i 
        if self["serverWarLocalTanks"..(self.selectedTabIndex+1)] and self["serverWarLocalTanks"..(self.selectedTabIndex+1)][id] and self["serverWarLocalTanks"..(self.selectedTabIndex+1)][id][1] then
            local tid=self["serverWarLocalTanks"..(self.selectedTabIndex+1)][id][1]
            local num=self["serverWarLocalTanks"..(self.selectedTabIndex+1)][id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end
        -- tankVoApi:setServerWarLocalTempTanks(self["serverWarLocalTanks"..(self.selectedTabIndex+1)])

        if self["serverWarLocalHero"..(self.selectedTabIndex+1)] then
            local hid=self["serverWarLocalHero"..(self.selectedTabIndex+1)][id]
            if hid then
                heroVoApi:setServerWarLocalHeroByIndex(self.selectedTabIndex+1,id,hid)
            else
                heroVoApi:deleteServerWarLocalTroopsByIndex(self.selectedTabIndex+1)
            end
        end

        if self["serverWarLocalAI"..(self.selectedTabIndex+1)] then
            local aid=self["serverWarLocalAI"..(self.selectedTabIndex+1)][id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, tType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, tType)
            end
        end
    end
    if self["serverWarLocalTanks"..(self.selectedTabIndex+1)] then
        tankVoApi:setServerWarLocalTempTanks(G_clone(self["serverWarLocalTanks"..(self.selectedTabIndex+1)]))
    end
    superEquipVoApi:setTmpEquip(self["serverWarLocalEmblem"..(self.selectedTabIndex+1)],tType)
    planeVoApi:setTmpEquip(self["serverWarLocalPlane"..(self.selectedTabIndex+1)],tType)
    redEquipVoApi:setTmpEquipSkill(self["serverWarLocalEquipSkill"..(self.selectedTabIndex+1)],tType)
end

function serverWarLocalTroopsSubTab21:updateData()
    heroVoApi:clearTroops()
    self:setTanksRestore()
end
function serverWarLocalTroopsSubTab21:refresh()
    self:updateData()
    local tType=self.type+self.selectedTabIndex
    G_updateSelectTankLayer(tType,self.bgLayer,self.layerNum,self.currentShow[self.selectedTabIndex+1])  
    self:tick()
end

function serverWarLocalTroopsSubTab21:dispose()
    self:setTanksRestore()

    self.serverWarLocalTanks1={{},{},{},{},{},{}}
    self.serverWarLocalTanks2={{},{},{},{},{},{}}
    self.serverWarLocalTanks3={{},{},{},{},{},{}}
    self.serverWarLocalHero1={0,0,0,0,0,0}
    self.serverWarLocalHero2={0,0,0,0,0,0}
    self.serverWarLocalHero3={0,0,0,0,0,0}
    self.serverWarLocalAI1={0,0,0,0,0,0}
    self.serverWarLocalAI2={0,0,0,0,0,0}
    self.serverWarLocalAI3={0,0,0,0,0,0}
    self.serverWarLocalEmblem1=nil
    self.serverWarLocalEmblem2=nil
    self.serverWarLocalEmblem3=nil
    self.serverWarLocalPlane1=nil
    self.serverWarLocalPlane2=nil
    self.serverWarLocalPlane3=nil
    self.serverWarLocalEquipSkill1=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.selectedTabIndex=0

    -- self.maskSp=nil
    -- self.saveTimeLb=nil
    -- self.leftTimeLb=nil
    -- self.cannotSaveLb=nil
    -- self.maxPowerBtn=nil
    self.formationBtn=nil
    self.saveBtn=nil
    self.fundsBtn=nil
    self.currentShow={1,1,1}
    self.currentFundsLb=nil
    heroVoApi:clearTroops()
end




