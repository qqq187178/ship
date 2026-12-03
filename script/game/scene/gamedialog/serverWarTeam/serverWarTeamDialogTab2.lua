serverWarTeamDialogTab2={}

function serverWarTeamDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	-- self.selectedTabIndex=0
	self.serverWarDialog=nil

    -- self.maskSp=nil
    -- self.saveTimeLb=nil
    -- self.leftTimeLb=nil
    self.cannotSaveLb=nil

    self.maxPowerBtn=nil
    self.fundsBtn=nil

    self.serverWarTeamTanks={{},{},{},{},{},{}}
    self.serverWarTeamHero={0,0,0,0,0,0}
    self.serverWarTeamAI={0,0,0,0,0,0}
    self.serverWarTeamEquip=nil
    self.serverWarTeamPlane=nil
    self.serverWarTeamEquipSkill=nil

    self.currentShow=1
    self.currentFundsLb=nil
	
    return nc
end

function serverWarTeamDialogTab2:init(layerNum,serverWarDialog)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.serverWarDialog=serverWarDialog



    self:initTableView()
    self:initTabLayer()
    self:doUserHandler()

    return self.bgLayer
end

--设置对话框里的tableView
function serverWarTeamDialogTab2:initTableView()
    local function callBack(...)
    	-- return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-50,G_VisibleSizeHeight),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setPosition(ccp(50,115))
    -- self.bgLayer:addChild(self.tv,1)
    -- self.tv:setMaxDisToBottomOrTop(self.normalHeight)
end

function serverWarTeamDialogTab2:initTabLayer()
    local function callback(flag)
        self.currentShow=flag+1
    end
    self.serverWarTeamTanks=G_clone(tankVoApi:getTanksTbByType(10))
    self.maxPowerBtn=G_addSelectTankLayer(10,self.bgLayer,self.layerNum,callback,nil,0)
    self.serverWarTeamHero=G_clone(heroVoApi:getServerWarTeamHeroList())
    self.serverWarTeamAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(10))
    self.serverWarTeamEquip = superEquipVoApi:getBattleEquip(10)
    self.serverWarTeamPlane=planeVoApi:getBattleEquip(10)
    self.serverWarTeamEquipSkill=redEquipVoApi:getBattleEquipSkill(10)
    tankVoApi:setServerWarTeamTempTanks(G_clone(tankVoApi:getTanksTbByType(10)))
    self:initSaveBtn()
    self:initfundsBtn()
end

function serverWarTeamDialogTab2:initSaveBtn()
    local function save()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        local isEable=true
        local num=0;
        local type=10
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
        local function setBattleInfoHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
                local type=10
                self.serverWarTeamTanks=G_clone(tankVoApi:getTanksTbByType(type))
                self.serverWarTeamHero=G_clone(heroVoApi:getServerWarTeamHeroList())

                local aiTb=AITroopsFleetVoApi:getAITroopsTb()
                self.serverWarTeamAI=G_clone(aiTb)
                AITroopsFleetVoApi:setAITroopsByType(type, aiTb)

                GF_saveTemTroops(type)

                -- 超级装备
                local equipId = superEquipVoApi:getTmpEquip()
                equipId = superEquipVoApi:getMasterStrForBattle(equipId)
                superEquipVoApi:setBattleEquip(type,equipId)
                self.serverWarTeamEquip = equipId
                -- 飞机
                local planePos=planeVoApi:getTmpEquip()
                planeVoApi:setBattleEquip(type,equipId)
                self.serverWarTeamPlane=planePos

                local equipSkillStr=redEquipVoApi:getTmpEquipSkill()
                redEquipVoApi:setBattleEquipSkill(type,equipSkillStr)
                self.serverWarTeamEquipSkill=equipSkillStr

                serverWarTeamVoApi:setLastSetFleetTime(base.serverTime)
                tankVoApi:setServerWarTeamTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))
                self:tick()
            elseif sData.ret==-21013 then
                local function sureCallBackHandler()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    local function clearSetFleetHandler(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            self.serverWarTeamTanks={{},{},{},{},{},{}}
                            self.serverWarTeamHero={0,0,0,0,0,0}
                            self.serverWarTeamAI={0,0,0,0,0,0}
                            self.serverWarTeamEquip = nil
                            self.serverWarTeamPlane=nil
                            self.serverWarTeamEquipSkill=nil
                            self:setTanksRestore()
                            if self.bgLayer then
                                G_updateSelectTankLayer(10,self.bgLayer,self.layerNum,self.currentShow)
                            end 
                        end
                    end
                    socketHelper:acrossSetinfo(nil,nil,nil,nil,1,clearSetFleetHandler)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBackHandler,getlocal("dialog_title_prompt"),getlocal("backstage5015"),nil,self.layerNum+1)
            end
        end
        local fleetInfo=tankVoApi:getTanksTbByType(10)
        local hero=nil
        if heroVoApi:isHaveTroops()==true then
            local heroList=heroVoApi:getServerWarTeamHeroList()
            hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,10)
        end
        local at=nil
        if AITroopsFleetVoApi:isHaveAITroops() then
            local aiTb=AITroopsFleetVoApi:getAITroopsTb()
            at=AITroopsFleetVoApi:getBindFleetAITroopsList(aiTb, fleetInfo, 10)
        end
        local aName
        if allianceVoApi:isHasAlliance() then
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if selfAlliance and selfAlliance.name then
                aName=selfAlliance.name
            end
        end
        -- 超级装备
        local equipId = superEquipVoApi:getTmpEquip()
        local planePos=planeVoApi:getTmpEquip()
        local equipSkillStr=redEquipVoApi:getTmpEquipSkill()
        local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        local function saveSocket()
            local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
            if equipId2 ~= -1 then
                socketHelper:acrossSetinfo(nil,fleetInfo,hero,aName,nil,setBattleInfoHandler,equipId2,planePos,equipSkillStr,aiTb)
            end
        end
        -- 判断是否改变
        local isChangeFleet,costTanks=self:isChangeFleet()
        if isChangeFleet==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
        else
            if costTanks and SizeOfTable(costTanks)>0 then
                smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveSocket,costTanks,5)
            else
                saveSocket()
            end
        end
    end

    self.fundsBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("arena_save"), G_UI_Btn5, G_UI_Btn5, save, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
    
end

function serverWarTeamDialogTab2:isChangeFleet()
    local tType=10
    local fleetInfo=tankVoApi:getTanksTbByType(tType)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self.serverWarTeamTanks,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.serverWarTeamHero,self.serverWarTeamTanks,tType,false)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,tType,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)
    
    local isSameOther=GF_isChangeTroops(10)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false,costTanks
    else
        return true,costTanks
    end
end

function serverWarTeamDialogTab2:initfundsBtn()
    local function showFundsDialog()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        smallDialog:showBattleFundsDialog("PanelHeaderPopup.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("serverwarteam_funds_title"),nil)
    end
    self.fundsBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("serverwarteam_funds"), G_UI_Btn5, G_UI_Btn5, showFundsDialog, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})

    self.tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
    self.tipSp:setPosition(ccp(self.fundsBtn:getContentSize().width-10,self.fundsBtn:getContentSize().height-10))
    self.tipSp:setTag(11)
    self.tipSp:setVisible(false)
    self.fundsBtn:addChild(self.tipSp)
end


function serverWarTeamDialogTab2:doUserHandler()
   

    local swtdSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        swtdSize = 20
    end
    local gems=serverWarTeamVoApi:getGems()
    self.currentFundsLb=GetAllTTFLabel(getlocal("serverwarteam_funds_current",{gems}),G_textFSize+2,ccp(0.5,0.5),ccp(G_SW/2,G_textY+35),self.bgLayer,1,G_ColorYellowPro,CCSize(G_SW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local fundsDescLb=GetAllTTFLabel(getlocal("serverwarteam_funds_desc1"),G_textFSize,ccp(0.5,0.5),ccp(G_SW/2,G_textY),self.bgLayer,1,nil,CCSize(G_SW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    
    self:tick()
end

function serverWarTeamDialogTab2:tick()
    if self then
        local setFleetStatus=serverWarTeamVoApi:getSetFleetStatus()
        if setFleetStatus and setFleetStatus>=0 then
            if setFleetStatus==0 then
                if self.maxPowerBtn then
                    self.maxPowerBtn:setEnabled(true)
                end
                if self.saveBtn then
                    self.saveBtn:setEnabled(true)
                end
                -- if self.maskSp then
                --     self.maskSp:setPosition(ccp(10000,0))
                -- end
            else
                if self.maxPowerBtn then
                    self.maxPowerBtn:setEnabled(false)
                end
                if self.saveBtn then
                    self.saveBtn:setEnabled(false)
                end
            end
        end

        if self.currentFundsLb then
            local gems=serverWarTeamVoApi:getGems()
            self.currentFundsLb:setString(getlocal("serverwarteam_funds_current",{gems}))
        end

        if serverWarTeamVoApi:getLeftGems()==true then
            self.tipSp:setVisible(true)
        else
            self.tipSp:setVisible(false)
        end

    end
end

function serverWarTeamDialogTab2:setTanksRestore()
    local tType=10
    for i=1,6 do
        local id=i 
        if self.serverWarTeamTanks and self.serverWarTeamTanks[id] and self.serverWarTeamTanks[id][1] then
            local tid=self.serverWarTeamTanks[id][1]
            local num=self.serverWarTeamTanks[id][2] or 0
            tankVoApi:setTanksByType(tType,id,tid,num)
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end

        if self.serverWarTeamHero then
            local hid=self.serverWarTeamHero[id]
            if hid then
                heroVoApi:setServerWarTeamHeroByPos(id,hid)
            else
                heroVoApi:clearServerWarTeamTroops()
            end
        end

        if self.serverWarTeamAI then
            local atid=self.serverWarTeamAI[id]
            if atid then
                AITroopsFleetVoApi:setAITroopsByPos(10,id,atid)
            else
                AITroopsFleetVoApi:setAITroopsByPos(10,id,0)
            end
        end
    end
    superEquipVoApi:setBattleEquip(tType,self.serverWarTeamEquip)
    planeVoApi:setBattleEquip(tType,self.serverWarTeamPlane)
    redEquipVoApi:setBattleEquipSkill(tType,self.serverWarTeamEquipSkill)
end

function serverWarTeamDialogTab2:refresh()

end

function serverWarTeamDialogTab2:dispose()
    self:setTanksRestore()

    self.serverWarTeamTanks={{},{},{},{},{},{}}
    self.serverWarTeamHero={0,0,0,0,0,0}
    self.serverWarTeamAI={0,0,0,0,0,0}
    self.serverWarTeamEquip=nil
    self.serverWarTeamPlane=nil
    self.serverWarTeamEquipSkill=nil
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	self.selectedTabIndex=0
    self.serverWarTanks=nil
    -- self.maskSp=nil
    -- self.saveTimeLb=nil
    -- self.leftTimeLb=nil
    self.cannotSaveLb=nil
    self.maxPowerBtn=nil
    self.fundsBtn=nil
    self.currentShow=1
    self.currentFundsLb=nil
    heroVoApi:clearTroops()
end






