acXrdzSetTankDialog=commonDialog:new()

function acXrdzSetTankDialog:new( isDef, callback, costNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- self.parent=nil
    self.troopsType=51
    self.attackTanks={{},{},{},{},{},{}}
    self.attackHeros={0,0,0,0,0,0}
    self.attackAI={0,0,0,0,0,0}
    self.attackEmblem=nil
    self.attackPlanePos=nil
    self.attAirShipId=nil
    self.isShowTank=1
    self.isDef=isDef
    self.callback=callback

    self.bgLayer = nil
    self.layerNum = nil
    self.costNum=costNum
    return nc
end

-- function acXrdzSetTankDialog:init(layerNum,parent)
--     self.bgLayer=CCLayer:create()
--     self.layerNum=layerNum
--     self.parent=parent
--     self:updateData()
--     self:initTableView()
--     return self.bgLayer
-- end

function acXrdzSetTankDialog:initTableView()
    self.panelLineBg:setVisible(false)
    self:updateData()
    
    self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
    self.attackHeros=G_clone(heroVoApi:getAcMedalHeroList())
    self.attackAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.troopsType))
    self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
    self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
    self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
    self.attAirShipId=warAirShipTroopsVoApi:getAirShipId(self.troopsType)
    -- print("self.attackEmblem",self.attackEmblem)

    local function changeHandler(flag)
        self.isShowTank=flag+1
        
    end
    -- print(self.troopsType,self.bgLayer,self.layerNum,"....f.......")
	G_addSelectTankLayer(self.troopsType,self.bgLayer,self.layerNum,changeHandler,nil,nil,nil,G_VisibleSizeHeight-160)

    -- local function save()
    --     self:saveHandler()
    -- end
    -- local savetem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",save,nil,getlocal("arena_save"),25)
    -- local saveMenu=CCMenu:createWithItem(savetem);
    -- saveMenu:setPosition(ccp(120,80))
    -- saveMenu:setTouchPriority((-(self.layerNum-1)*20-4));
    -- self.bgLayer:addChild(saveMenu)

    local function formationHandler(tag,object)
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
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,self.troopsType,self.isShowTank,self.bgLayer)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, formationHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=6})


    local function touchFight()
        self:saveHandler()
        -- local attTankTb=tankVoApi:getTanksTbByType(self.troopsType)
        -- local function serverResponse(fn,data)
        --     G_cancleLoginLoading()
        --     local cresult,retTb=base:checkServerData(data)
        --     if cresult==true then
        --         retTb.data.report.w=retTb.data.report.r
        --         retTb.data.report.r=retTb.data.xrdz.reward
        --         retTb.battleType=51

        --         -- medalVoApi:initData(retTb.data.badge)

        --         if self.isDef then
        --             G_dadian2("xrdz_fight1",1)
        --         else
        --             playerVoApi:setGems(playerVoApi:getGems()-self.costNum)
        --             G_dadian2("xrdz_fight2",2)
        --         end

        --         battleScene:initData(retTb)
        --         self:close(false)
        --         acXrdzVoApi:updateData(retTb.data.xrdz)
        --         if self.callback then
        --             self:callback()
        --         end
        --     end
        -- end

        -- local isEableAttack=true
        -- local num=0;
        -- for k,v in pairs(attTankTb) do
        --     if SizeOfTable(v)==0 then
        --         num=num+1;
        --     end
        -- end
        -- if num==6 then
        --     isEableAttack=false
        -- end

        -- if isEableAttack==false then
        --     local function addFlicker()
        --     end
        --     smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("needFleet"),nil,self.layerNum+1,nil,addFlicker)
        -- else--向服务器发送请求
        --      local retTb={}
        --      for kk=1,6 do
        --         if attTankTb[kk]~=nil then
        --             retTb[kk]=attTankTb[kk] 
        --         else
        --             retTb[kk]={}
        --         end
        --      end

        --      self:saveHandler()
        --      local hTb=nil
        --      local equipId = superEquipVoApi:getTmpEquip()
        --      local planePos=planeVoApi:getTmpEquip()
        --      if heroVoApi:isHaveTroops() then
        --         hTb = heroVoApi:getAcMedalHeroList()
        --      end
            
        --     G_showLoginLoading()
        --     local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        --     socketHelper:xrdz_battle( (self.isDef==true and 0 or 1), hTb, equipId, retTb, planePos, aiTb, serverResponse)

        -- end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("collect_border_save"), G_UI_Btn5, G_UI_Btn5, touchFight, {anchorCcp=ccp(0.5, 0.5), touchNum=6})
end

function acXrdzSetTankDialog:saveHandler(callback)
    local tanks=tankVoApi:getTanksTbByType(self.troopsType)
    local isEableAttack=true
    local num=0;
    for k,v in pairs(tanks) do
        if SizeOfTable(v)==0 then
            num=num+1;
        end
    end
    if num==6 then
        isEableAttack=false
    end
    if isEableAttack==false then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("arena_noTroops"),nil,self.layerNum+1,nil)
        do return end
    end

    -- if self:judgeFight(callback) then
    --     do
    --         return
    --     end
    -- end

    local hTb={0,0,0,0,0,0}
    if heroVoApi:isHaveTroops() then
        hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(self.troopsType))
    end

    local tanks=tankVoApi:getTanksTbByType(self.troopsType)
    local emblemId=superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local sequipSkill = redEquipVoApi:getTmpEquipSkill()
    local aiTb=AITroopsFleetVoApi:getAITroopsTb()
    local airShipId=warAirShipTroopsVoApi:getTempAirShipId(self.troopsType)

    local troopsData={tanks=tanks,hero=hTb,emblemId=emblemId,plane=planePos,sequipSkill=sequipSkill, at=aiTb, airShipId}
    G_dayin(troopsData)
    acXrdzVoApi:setTroopsData(troopsData)
    heroVoApi:setAcMedalHeroList(hTb)
    superEquipVoApi:setBattleEquip(self.troopsType,emblemId)
    planeVoApi:setBattleEquip(self.troopsType,planePos)
    redEquipVoApi:setBattleEquipSkill(self.troopsType,skillStr)
    AITroopsFleetVoApi:setAITroopsByType(self.troopsType, aiTb)
    warAirShipTroopsVoApi:setAirShipId(self.troopsType, airShipId)

    self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
    self.attackHeros=G_clone(heroVoApi:getAcMedalHeroList())
    self.attackAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.troopsType))
    self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
    self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
    self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
    self.attAirShipId=airShipId
    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),30)
    if callback then
        callback()
    end

    local cb = function(fn,data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.xrdz then
            G_showTipsDialog(getlocal("save_success"))
        end
    end
    socketHelper:xrdz_setinfo(troopsData,cb)

end

function acXrdzSetTankDialog:judgeFight(callback)
    local bestTab2={}
    local allfight1=0
    local allfight2=0
    local bossTanks=acXrdzVoApi:getTroopsData()
    for k,v in pairs(bossTanks) do
        if SizeOfTable(v)>0 then
            local fight=tankVoApi:getBestTanksFighting(v[1],v[2])
            allfight1=allfight1+fight
        end
    end
    for k,v in pairs(tankVoApi:getTanksTbByType(self.troopsType)) do
        if SizeOfTable(v)>0 then
            local fight=tankVoApi:getBestTanksFighting(v[1],v[2])
            allfight2=allfight2+fight
        end
    end
    local isLow = false

    if allfight1>allfight2 then
        local hTb=nil
        if heroVoApi:isHaveTroops() then
            hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(self.troopsType))
        end

        local function gosave()
            local hTb={0,0,0,0,0,0}
            if heroVoApi:isHaveTroops() then
                hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(self.troopsType))
            end
            local tanks=tankVoApi:getTanksTbByType(self.troopsType)
            local emblemId=superEquipVoApi:getTmpEquip()
            local planePos=planeVoApi:getTmpEquip()
            local sequipSkill = redEquipVoApi:getTmpEquipSkill()
            local at=AITroopsFleetVoApi:getAITroopsTb()
            local airShipId=warAirShipTroopsVoApi:getTempAirShipId(self.troopsType)
            local troopsData={tanks=tanks,hero=hTb,emblemId=emblemId,plane=planePos,sequipSkill=sequipSkill,at=at, airShipId}
            acXrdzVoApi:setTroopsData(troopsData)
            heroVoApi:setAcMedalHeroList(hTb)
            superEquipVoApi:setBattleEquip(self.troopsType,emblemId)
            planeVoApi:setBattleEquip(self.troopsType,planePos)
            AITroopsFleetVoApi:setAITroopsByType(self.troopsType, at)
            warAirShipTroopsVoApi:setAirShipId(self.troopsType, airShipId)

            self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
            self.attackHeros=G_clone(heroVoApi:getAcMedalHeroList())
            self.attackAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.troopsType))
            self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
            self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
            self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
            self.attAirShipId=airShipId
            
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),30)
            if callback then
                callback()
            end
        end
        local function gocancel()
            self:refreshTroops()
            if callback then
                callback()
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gosave,getlocal("dialog_title_prompt"),getlocal("arena_powerLow"),nil,self.layerNum+1,nil,nil,gocancel)
        isLow = true

    end

    return isLow

end

function acXrdzSetTankDialog:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.troopsType)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self.attackTanks,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.attackHeros,self.attackTanks,self.troopsType,false)
    local heroList=heroVoApi:getTroopsHeroList()
    local hero2=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.troopsType,false)
    local isSameHero=heroVoApi:isSameHero(hero1,hero2)

    local isSameOther=GF_isChangeTroops(self.troopsType)
    if isSame==true and isSameHero==true and isSameOther==true then
        return false,costTanks
    else
        return true,costTanks
    end
end

function acXrdzSetTankDialog:refreshTroops()
    acXrdzVoApi:setMedalFleet(self.attackTanks,self.attackHeros,self.troopsType,self.attackEmblem,self.attackPlanePos, self.attackAI, self.attAirShipId)
    heroVoApi:clearTroops()
    superEquipVoApi:setTmpEquip(nil)
    redEquipVoApi:setTmpEquipSkill(nil)
    AITroopsFleetVoApi:clearAITroops()
    G_updateSelectTankLayer(51,self.bgLayer,self.layerNum,self.isShowTank,self.attackTanks,self.attackHeros,self.attackEmblem,self.attackPlanePos, self.attackAI, self.attAirShipId)
end

function acXrdzSetTankDialog:clearTouchSp()
    for i=1,6,1 do
        local spA=self.bgLayer:getChildByTag(i):getChildByTag(2)
        if spA~=nil then
            spA:removeFromParentAndCleanup(true)
        end
    end
    for k,v in pairs(tankVoApi:getTanksTbByType(self.troopsType)) do
        local sp=self.bgLayer:getChildByTag(k)
        if v[1]~=nil and v[2]~=nil then
            G_addTouchSp(self.troopsType,sp,v[1],v[2],self.layerNum,self.bgLayer,1)
        end
     end

end

function acXrdzSetTankDialog:updateData()
    local tanks,hero,emblemId,planePos,equipSkillStr=acXrdzVoApi:getTroopsData()
    -- print("tanks,hero",G_Json.encode(tanks),G_Json.encode(hero))
    acXrdzVoApi:setMedalFleet(tanks,hero,self.troopsType,emblemId,planePos,equipSkillStr)
    heroVoApi:clearTroops()
    superEquipVoApi:setTmpEquip(nil)
    planeVoApi:setTmpEquip(nil)
    redEquipVoApi:setTmpEquipSkill(nil)
end

function acXrdzSetTankDialog:dispose()
    self.isShowTank=1
    self:updateData()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.layerNum=nil
    self.attackTanks={{},{},{},{},{},{}}
    self.attackHeros={0,0,0,0,0,0}
    self.attackAI={0,0,0,0,0,0}
    self.attackEmblem=nil
    self.attackPlanePos=nil
    self.attAirShipId=nil
end


