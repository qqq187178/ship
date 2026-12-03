serverWarLocalTroopsSubTab23={}

function serverWarLocalTroopsSubTab23:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.type=24
    self.bgLayer=nil
    self.layerNum=nil
    self.selectedTabIndex=2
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

    self.currentShow={1,1,1}
    self.currentFundsLb=nil
    
    return nc
end

function serverWarLocalTroopsSubTab23:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTabLayer()
    self:doUserHandler()
    return self.bgLayer
end

function serverWarLocalTroopsSubTab23:initTabLayer()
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
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    local closeMenu = CCMenu:createWithItem(closeBtnItem)
    closeMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    closeMenu:setPosition(ccp(self.bgLayer:getContentSize().width-closeBtnItem:getContentSize().width,self.bgLayer:getContentSize().height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeMenu)
end

function serverWarLocalTroopsSubTab23:initSaveBtn()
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
    self.saveBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",save,nil,getlocal("arena_save"),25)
    local saveMenu=CCMenu:createWithItem(self.saveBtn)
    saveMenu:setPosition(ccp(520,70))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bgLayer:addChild(saveMenu,3)

    -- local saveTimeStr=getlocal("serverwar_left_save_time")
    -- -- saveTimeStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    -- self.saveTimeLb=GetTTFLabelWrap(saveTimeStr,25,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    -- self.saveTimeLb:setAnchorPoint(ccp(0.5,0))
    -- self.saveTimeLb:setPosition(ccp(520,150))
    -- self.bgLayer:addChild(self.saveTimeLb,3)
    -- self.saveTimeLb:setVisible(false)

    -- self.leftTimeLb=GetTTFLabel("0",25)
    -- self.leftTimeLb:setAnchorPoint(ccp(0.5,0))
    -- self.leftTimeLb:setPosition(ccp(520,120))
    -- self.bgLayer:addChild(self.leftTimeLb,3)
    -- self.leftTimeLb:setColor(G_ColorYellowPro)
    -- self.leftTimeLb:setVisible(false)

    -- local lastTime=serverWarLocalVoApi:getLastSetFleetTime()
    -- if lastTime then
    --     local leftTime=serverWarTeamCfg.settingTroopsLimit-(base.serverTime-lastTime)
    --     if leftTime>0 then
    --         self.saveBtn:setEnabled(false)

    --         self.saveTimeLb:setVisible(true)
    --         self.leftTimeLb:setVisible(true)
    --         self.leftTimeLb:setString(GetTimeForItemStr(leftTime))
    --     end
    -- end
    
end

function serverWarLocalTroopsSubTab23:saveHandler(callback)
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

            self["serverWarLocalHero"..(self.selectedTabIndex+1)]=G_clone(heroVoApi:getServerWarLocalHeroList(self.selectedTabIndex+1))
            serverWarLocalVoApi:setLastSetFleetTimeByIdx(self.selectedTabIndex+1,base.serverTime)
            tankVoApi:setServerWarLocalTempTanks(G_clone(tankVoApi:getTanksTbByType(type)))

            local aiTb=AITroopsFleetVoApi:getAITroopsTb()
            AITroopsFleetVoApi:setAITroopsByType(type, aiTb)
            self["serverWarLocalAI"..(self.selectedTabIndex+1)]=G_clone(aiTb)
            print("jsdlfjdslfjdslfjdslfdskj3", self.selectedTabIndex+1, type)

            local emblemId=superEquipVoApi:getTmpEquip(type)
            superEquipVoApi:setBattleEquip(type,emblemId)
            self["serverWarLocalEmblem"..(self.selectedTabIndex+1)]=emblemId

            local planePos=planeVoApi:getTmpEquip(type)
            planeVoApi:setBattleEquip(type,planePos)
            self["serverWarLocalPlane"..(self.selectedTabIndex+1)]=planePos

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
        local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        serverWarLocalVoApi:setFleetAndFunds(nil,line,fleetInfo,hero,setinfoHandler,nil,emblemId,planePos,aiTb)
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

function serverWarLocalTroopsSubTab23:isChangeFleet()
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

function serverWarLocalTroopsSubTab23:initFormationBtn()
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
    self.formationBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",showFormation,nil,getlocal("formation"),25)
    local fundsMenu=CCMenu:createWithItem(self.formationBtn)
    fundsMenu:setPosition(ccp(120,70))
    fundsMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bgLayer:addChild(fundsMenu,3)

    -- self.tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
    -- self.tipSp:setPosition(ccp(self.formationBtn:getContentSize().width-10,self.formationBtn:getContentSize().height-10))
    -- self.tipSp:setTag(11)
    -- self.tipSp:setVisible(false)
    -- self.formationBtn:addChild(self.tipSp)
end

function serverWarLocalTroopsSubTab23:initDesc()
    local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(20, 20, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    local descBg=LuaCCScale9Sprite:createWithSpriteFrameName("NoticeLine.png",capInSet,cellClick)
    if G_isIphone5()==true then
        -- descBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-90,G_VisibleSizeHeight-870-20-90))
        -- descBg:setPosition(ccp(G_VisibleSizeWidth/2,125-20))
        descBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-90,G_VisibleSizeHeight-870-140))
        descBg:setPosition(ccp(G_VisibleSizeWidth/2,125))
    else
        descBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-90,G_VisibleSizeHeight-875))
        descBg:setPosition(ccp(G_VisibleSizeWidth/2,125-15))
    end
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


-- function serverWarLocalTroopsSubTab23:judgeFight()
--     local bestTab2={}
--     local allfight1=0
--     local allfight2=0
--     for k,v in pairs(self.arenaTanks) do
--         if SizeOfTable(v)>0 then
--             local fight=tankVoApi:getBestTanksFighting(v[1],v[2])
--             allfight1=allfight1+fight
--         end
--     end
--     for k,v in pairs(tankVoApi:getDeArenaTanks()) do
--         if SizeOfTable(v)>0 then
--             local fight=tankVoApi:getBestTanksFighting(v[1],v[2])
--             allfight2=allfight2+fight
--         end
--     end
--     local isLow = false

--     if allfight1>allfight2 then
            
--         local function gosave()
--             local function callback(fn,data)
--             if base:checkServerData(data)==true then
--                 smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_saveOk"),30)
                
--             end
--         end

--         socketHelper:militarySettroops(tankVoApi:getDeArenaTanks(),callback)
--         end
--         smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gosave,getlocal("dialog_title_prompt"),getlocal("arena_powerLow"),nil,self.layerNum+1)
--         isLow = true

--     end

--     return isLow

-- end

function serverWarLocalTroopsSubTab23:doUserHandler()
    -- local function tipTouch()
    --     if G_checkClickEnable()==false then
    --         do
    --             return
    --         end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     local sd=smallDialog:new()
    --     local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("serverwarteam_tanks_tip5")," ",getlocal("serverwarteam_tanks_tip4")," ",getlocal("serverwarteam_tanks_tip3")," ",getlocal("serverwarteam_tanks_tip2",{math.floor(serverWarTeamCfg.setTroopsLimit/60)})," ",getlocal("serverwarteam_tanks_tip1")," "},25,{nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil})
    --     sceneGame:addChild(dialogLayer,self.layerNum+1)
    --     dialogLayer:setPosition(ccp(0,0))
    -- end
    -- local tipItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",tipTouch,11,nil,nil)
    -- local spScale=1
    -- tipItem:setScale(spScale)
    -- local tipMenu = CCMenu:createWithItem(tipItem)
    -- tipMenu:setPosition(ccp(self.bgLayer:getContentSize().width-tipItem:getContentSize().width/2*spScale-30-100,G_VisibleSize.height-250))
    -- tipMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    -- self.bgLayer:addChild(tipMenu,5)
    

    -- local function tmpFunc()
    -- end
    -- self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
    -- self.maskSp:setOpacity(255)
    -- local size=CCSizeMake(G_VisibleSize.width-50,G_VisibleSizeHeight-235+40)
    -- self.maskSp:setContentSize(size)
    -- self.maskSp:setAnchorPoint(ccp(0.5,0))
    -- self.maskSp:setPosition(ccp(G_VisibleSize.width/2,30))
    -- self.maskSp:setIsSallow(true)
    -- self.maskSp:setTouchPriority(-(self.layerNum-1)*20-5)
    -- self.bgLayer:addChild(self.maskSp,4)

    -- self.cannotSaveLb=GetTTFLabelWrap(getlocal("serverwar_cannot_set_fleet2"),30,CCSizeMake(self.maskSp:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- self.cannotSaveLb:setAnchorPoint(ccp(0.5,0.5))
    -- self.cannotSaveLb:setPosition(getCenterPoint(self.maskSp))
    -- self.maskSp:addChild(self.cannotSaveLb,2)
    -- self.cannotSaveLb:setColor(G_ColorYellowPro)

    
    -- local gems=serverWarLocalVoApi:getGems()
    -- self.currentFundsLb=GetAllTTFLabel(getlocal("serverwarteam_funds_current",{gems}),28,ccp(0.5,0.5),ccp(G_VisibleSizeWidth/2,197),self.bgLayer,1,G_ColorYellowPro,CCSize(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- local fundsDescLb=GetAllTTFLabel(getlocal("serverwarteam_funds_desc1"),25,ccp(0.5,0.5),ccp(G_VisibleSizeWidth/2,143),self.bgLayer,1,nil,CCSize(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    
    -- local str="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    -- local currentFundsLb=GetAllTTFLabel(str,28,ccp(0.5,0.5),ccp(G_VisibleSizeWidth/2,197),self.bgLayer,1,G_ColorYellowPro,CCSize(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- local fundsDescLb=GetAllTTFLabel(str,25,ccp(0.5,0.5),ccp(G_VisibleSizeWidth/2,143),self.bgLayer,1,nil,CCSize(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    

    -- self:tick()
end

function serverWarLocalTroopsSubTab23:tick()
    -- if self then
    --     local setFleetStatus=serverWarLocalVoApi:getSetFleetStatus()
    --     if setFleetStatus and setFleetStatus>=0 then
    --         if setFleetStatus==0 then
    --             -- if self.maxPowerBtn then
    --             --     self.maxPowerBtn:setEnabled(true)
    --             -- end
    --             if self.saveBtn then
    --                 self.saveBtn:setEnabled(true)
    --             end
    --             -- if self.maskSp then
    --             --     self.maskSp:setPosition(ccp(10000,0))
    --             -- end
    --         else
    --             -- if self.maxPowerBtn then
    --             --     self.maxPowerBtn:setEnabled(false)
    --             -- end
    --             if self.saveBtn then
    --                 self.saveBtn:setEnabled(false)
    --             end
    --             -- if self.maskSp then
    --             --     self.maskSp:setPosition(ccp(G_VisibleSize.width/2,30))
    --             -- end

    --             -- if self.cannotSaveLb then
    --             --     if setFleetStatus==1 then
    --             --         self.cannotSaveLb:setString(getlocal("serverwar_cannot_set_fleet1"))
    --             --     elseif setFleetStatus==2 then
    --             --         self.cannotSaveLb:setString(getlocal("serverwar_cannot_set_fleet2"))
    --             --     elseif setFleetStatus==3 then
    --             --         self.cannotSaveLb:setString(getlocal("serverwar_cannot_set_fleet3"))
    --             --     elseif setFleetStatus==4 then
    --             --         self.cannotSaveLb:setString(getlocal("serverwar_cannot_set_fleet4"))
    --             --     elseif setFleetStatus==5 then
    --             --         self.cannotSaveLb:setString(getlocal("serverwar_cannot_set_fleet5"))
    --             --     end
    --             -- end
    --         end
    --     end

    --     -- if self.currentFundsLb then
    --     --     local gems=serverWarLocalVoApi:getGems()
    --     --     self.currentFundsLb:setString(getlocal("serverwarteam_funds_current",{gems}))
    --     -- end

    --     -- if serverWarLocalVoApi:getLeftGems()==true then
    --     --     self.tipSp:setVisible(true)
    --     -- else
    --     --     self.tipSp:setVisible(false)
    --     -- end

    --     -- local lastTime=serverWarLocalVoApi:getLastSetFleetTime() or 0
    --  --    local leftTime=serverWarTeamCfg.settingTroopsLimit-(base.serverTime-lastTime)
    --  --    if leftTime>0 then
    --  --        if self.saveBtn and self.saveBtn:isEnabled()==true then
    --  --            self.saveBtn:setEnabled(false)
    --  --        end

    --  --        if self.saveTimeLb then
    --  --            self.saveTimeLb:setVisible(true)
    --  --        end
    --  --        if self.leftTimeLb then
    --  --            self.leftTimeLb:setVisible(true)
    --  --            self.leftTimeLb:setString(GetTimeForItemStr(leftTime))
    --  --        end
    --  --    else
    --  --        if self.saveTimeLb then
    --  --            self.saveTimeLb:setVisible(false)
    --  --        end
    --  --        if self.leftTimeLb then
    --  --            self.leftTimeLb:setVisible(false)
    --  --        end
    --  --    end
    -- end
end

function serverWarLocalTroopsSubTab23:setTanksRestore()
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
end

function serverWarLocalTroopsSubTab23:updateData()
    heroVoApi:clearTroops()
    self:setTanksRestore()
end
function serverWarLocalTroopsSubTab23:refresh()
    self:updateData()
    local tType=self.type+self.selectedTabIndex
    G_updateSelectTankLayer(tType,self.bgLayer,self.layerNum,self.currentShow[self.selectedTabIndex+1])  
    self:tick()
end

function serverWarLocalTroopsSubTab23:dispose()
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




