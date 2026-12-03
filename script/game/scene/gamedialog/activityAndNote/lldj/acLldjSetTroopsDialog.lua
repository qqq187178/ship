--布阵界面 设置部队
acLldjSetTroopsDialog=commonDialog:new()

function acLldjSetTroopsDialog:new(fromType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- self.parent=nil
    self.troopsType=G_FIGHT_TYPE_LLDJ
    self.attackTanks={{},{},{},{},{},{}}
    self.attackHeros={0,0,0,0,0,0}
    self.attackAI={0,0,0,0,0,0}
    self.airShipId = nil
    self.attackEmblem=nil
    self.attackPlanePos=nil
    self.isShowTank=1
    
    self.fromType = fromType --从哪里进来的

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

-- function acLldjSetTroopsDialog:init(layerNum,parent)
--     self.bgLayer=CCLayer:create()
--     self.layerNum=layerNum
--     self.parent=parent
--     self:updateData()
--     self:initTableView()
--     return self.bgLayer
-- end

function acLldjSetTroopsDialog:initTableView()
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    if self.panelLineBg then
      self.panelLineBg:setVisible(false)
    end

    self.saveTroopsFlag = false --是否点了保存部队

    self.closeLis = function() 
        --当即将跨主题了收到这个消息，处于结算中，必须到主界面
        self.fromType = nil
        self:close()
    end
    eventDispatcher:addEventListener("lldj.page.close", self.closeLis)   
    -- eventDispatcher:addEventListener("troops.set.refresh", self.troopsSetRefreshListener)

    self:updateData()
    
    self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
    self.attackHeros=G_clone(heroVoApi:get4thHeroList())
    self.attackAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.troopsType))
    self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
    self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
    self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
    self.airShipId=warAirShipTroopsVoApi:getAirShipId(self.troopsType)

    if self.attackEmblem then
        superEquipVoApi:setBattleEquip(self.troopsType,self.attackEmblem)
    end
    if self.attackEquipSkill then
        redEquipVoApi:setBattleEquipSkill(self.troopsType, self.attackEquipSkill)
    end

    local function changeHandler(flag)
        self.isShowTank=flag+1
        
    end
    
    local openedTb = acLldjVoApi:getCurrentSysOpened() --已开放生效的系统
    local paramsForSet = {mecha={disable=true}} -- 机甲默认禁用
    for sysKey, able in pairs(openedTb) do --生效的系统
        paramsForSet[sysKey] = {disable = not able}
        if able==false then
            paramsForSet[sysKey].disableTip = getlocal(string.format("lldj_plane_unlock"))
        end
    end

    G_addSelectTankLayer(self.troopsType,self.bgLayer,self.layerNum,changeHandler,nil,nil,nil,nil,{paramsForSet=paramsForSet})

    local function save()
        self:saveHandler()
    end
    local savetem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",save,nil,getlocal("arena_save"),22)
    local saveMenu=CCMenu:createWithItem(savetem);
    saveMenu:setPosition(ccp(500,G_troopsBtnY))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-8));
    self.bgLayer:addChild(saveMenu)

    self:refreshThemeBuffList()

    self.troopsSetRefreshListener = function ( ... )
        self:refreshThemeBuffList()
    end
end

function acLldjSetTroopsDialog:refreshThemeBuffList()
    if self.buffListLayer then
        self.buffListLayer:removeFromParentAndCleanup(true)
        self.buffListLayer = nil
    end

    --主题buff
    local bgY = G_is5x(120, 70)
    local bgH = G_is5x(120, 100)
    local buffShowBg = G_addScale9Sp(self.bgLayer, ccp(G_SW * 0.5, bgY), "ac_common_infoBkg2.png",CCRect(46, 39, 1, 1), CCSizeMake(G_SW-40, bgH), {anchorCcp = ccp(0.5,0)})
    self.buffListLayer = buffShowBg

    local sysLb = G_addLb(buffShowBg, ccp(0, 0), getlocal("lldj_jjc_chall_sys"), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5)})
    G_setP(sysLb, ccp(60 + G_getW(sysLb) * 0.5, G_getH(buffShowBg) - 25))

    -- local strengthTxtLb = G_addLb(buffShowBg, ccp(0, 0), getlocal("plane_power"), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5)})
    -- G_setP(strengthTxtLb, ccp(G_getPx(sysLb) + G_getW(sysLb) * 0.5 + 150, G_getPy(sysLb)))

    local fontSize = G_getLS(20, 18)
    local posY = G_getPy(sysLb) - G_getH(sysLb)

    local openedTb = acLldjVoApi:getCurrentSysOpened() --已开放生效的系统
    for k, v in pairs(openedTb) do
        if v == true then
            local sysNameLb = G_addLb(buffShowBg, ccp(0, 0), getlocal(string.format("lldj_sys_%s", k)), fontSize, {anchorCcp = ccp(0.5,0.5)})
            G_setP(sysNameLb, ccp(G_getPx(sysLb), posY - G_getH(sysNameLb) * 0.5))

            local strengthValue = 0
            if k == "armor" then
                -- strengthValue = armorMatrixVoApi:getUsedArmorFighting()
            elseif k == "alien" then

            end

            -- local strengthLb = G_addLb(buffShowBg, ccp(0, 0), strengthValue, fontSize, {anchorCcp = ccp(0.5,0.5)})
            -- G_setP(strengthLb, ccp(G_getPx(strengthTxtLb), G_getPy(sysNameLb)))
    
            posY = posY - G_getH(sysNameLb) - 5
        end
    end

    local buffLb = G_addLb(buffShowBg, ccp(350, G_getPy(sysLb)), getlocal("lldj_buff"), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5)})

    local themeId = acLldjVoApi:getCurrentTheme().selectThemeIdx 
    local buffCfg = acLldjVoApi:getEffectiveBuff()[themeId]
    local bLb
    if buffCfg then
        bLb = G_addLb(buffShowBg, ccp(350, 60), getlocal(buffEffectCfg[buffKeyMatchCodeCfg[buffCfg.id]].name) .. "+".. (buffCfg.value * 100) .. "%", G_getLS(20, 16), {anchorCcp = ccp(0.5,0.5)})
    else
        bLb = G_addLb(buffShowBg, ccp(350, 60), getlocal("fight_content_null"), G_getLS(20, 16), {anchorCcp = ccp(0.5,0.5)})
    end
    bLb:setPositionY(G_getPy(sysLb) - G_getH(sysLb) - G_getH(bLb)/2 - 5)
end

function acLldjSetTroopsDialog:saveHandler(callback)
    if not acLldjVoApi:getVo():isRankOpen() then 
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
            getlocal("lldj_chal_time_limit"), 28)
        self:close()
        return
    end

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

    local function saveCallback()
        local hTb={0,0,0,0,0,0}
        if heroVoApi:isHaveTroops() then
            hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(self.troopsType))
        end

        local tanks=tankVoApi:getTanksTbByType(self.troopsType)
        local emblemId=superEquipVoApi:getTmpEquip()
        local planePos=planeVoApi:getTmpEquip()
        local sequipSkill = redEquipVoApi:getTmpEquipSkill()
        local at=AITroopsFleetVoApi:getAITroopsTb()
        local heroList = {}
        if hTb then
            for pos,hid in pairs(hTb) do
                local hVo = heroVoApi:getHeroByHid(hid)
                if hVo then
                    local tmpVo = {hVo.level,hVo.productOrder}
                    heroList[hid] = tmpVo
                end
            end
        end
        local airShipId=warAirShipTroopsVoApi:getTempAirShipId(self.troopsType)
        local troopsData={fleetinfo=tanks,hero=hTb,emblemId=emblemId,plane=planePos,sequipSkill=sequipSkill, at=at, heroList=heroList, airship=airShipId}
        
        acLldjVoApi:setTroops(troopsData, function ( ... )
            if callback then
                callback()
            end

            
            self:setTroopsData(troopsData)
            heroVoApi:set4thHeroList(hTb)
            superEquipVoApi:setBattleEquip(self.troopsType,emblemId)
            planeVoApi:setBattleEquip(self.troopsType,planePos)
            redEquipVoApi:setBattleEquipSkill(self.troopsType,skillStr)
            AITroopsFleetVoApi:setAITroopsByType(self.troopsType, at)
            warAirShipTroopsVoApi:setAirShipId(self.troopsType, airShipId)
            self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
            self.attackHeros=G_clone(heroVoApi:get4thHeroList())
            self.attackEmblem=superEquipVoApi:getBattleEquip(self.troopsType)
            self.attackPlanePos=planeVoApi:getBattleEquip(self.troopsType)
            self.attackEquipSkill=redEquipVoApi:getBattleEquipSkill(self.troopsType)
            self.attackAI=AITroopsFleetVoApi:getAITroopsByType(self.troopsType)
            self.airShipId=warAirShipTroopsVoApi:getAirShipId(self.troopsType)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),30)

            self.saveTroopsFlag = true
        end)
    end
    
    local tanks=tankVoApi:getTanksTbByType(self.troopsType)
    local costTanks,isSame=tankVoApi:worldWarCostTanks(self.attackTanks,tanks)
    local isChangeFleet=self:isChangeFleet()
    if isChangeFleet==false then
    -- if isSame==true then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
    else
        if costTanks and SizeOfTable(costTanks)>0 then
            smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costTanks,self.troopsType)
        else
            saveCallback()
        end
    end
end

function acLldjSetTroopsDialog:isChangeFleet()
    local type=self.troopsType
    local fleetInfo=tankVoApi:getTanksTbByType(type)
    local costTanks,isSame=tankVoApi:worldWarCostTanks(self.attackTanks,fleetInfo)

    local hero1=heroVoApi:getBindFleetHeroList(self.attackHeros,self.attackTanks,type,false)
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

function acLldjSetTroopsDialog:clearTouchSp()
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

function acLldjSetTroopsDialog:updateData()
    local tanks,hero,emblemId,planePos,equipSkillStr,at,airShipId=self:getTroopsData()
    self:setMedalFleet(tanks,hero,self.troopsType,emblemId,planePos,equipSkillStr,at,airShipId)
    heroVoApi:clearTroops()
    AITroopsFleetVoApi:clearAITroops()
end

function acLldjSetTroopsDialog:setTroopsData(troopsData)
    if troopsData then
        troopsData=GF_reqAddTroops(troopsData,self.troopsType)
        local localData=G_Json.encode(troopsData)
        local dataKey="aclltj@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)

        CCUserDefault:sharedUserDefault():setStringForKey(dataKey,localData)
        CCUserDefault:sharedUserDefault():flush()
    end
end

--addTroops--
function acLldjSetTroopsDialog:getTroopsData()
    local fleetinfo={{},{},{},{},{},{}}
    local hero={0,0,0,0,0,0}
    local emblemId=nil
    local planePos=nil
    local equipSkillStr=nil
    local at={0,0,0,0,0,0}
    local airShip=nil
    fleetinfo=tankVoApi:getTanksTbByType(self.troopsType)
    at = AITroopsFleetVoApi:getAITroopsByType(self.troopsType)
    return fleetinfo,hero,emblemId,planePos,equipSkillStr,at,airShip
end

function acLldjSetTroopsDialog:setMedalFleet(tanks,hero,troopsType,emblemId,planePos,sequipSkill,at,airShipId)
    if tanks then
        for k,v in pairs(tanks) do
            if v and v[1] and v[2] and tonumber(v[2]) then
                local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                tankVoApi:setTanksByType(troopsType,k,tid,tonumber(v[2]))
            else
                tankVoApi:deleteTanksTbByType(troopsType,k)
            end
        end
    end
    if hero then
        heroVoApi:set4thHeroList(hero)
    end

    if emblemId then
        superEquipVoApi:setBattleEquip(troopsType,emblemId)
    end
    if planePos then
        planeVoApi:setBattleEquip(troopsType,planePos)
    end
    if sequipSkill then
        redEquipVoApi:setBattleEquipSkill(troopsType,sequipSkill)
    end
    if at then
        AITroopsFleetVoApi:setAITroopsByType(troopsType, at)
    end
    if airShipId then
        warAirShipTroopsVoApi:setAirShipId(troopsType, airShipId)
    end
end

function acLldjSetTroopsDialog:dispose()
    -- if self.troopsSetRefreshListener then
    --     eventDispatcher:removeEventListener("troops.set.refresh", self.troopsSetRefreshListener)
    --     self.troopsSetRefreshListener = nil
    -- end
    if G_editLayer and G_editLayer[self.troopsType] and G_editLayer[self.troopsType].dispose then
        G_editLayer[self.troopsType]:dispose()
    end
    eventDispatcher:removeEventListener("lldj.page.close", self.closeLis)
    --从主界面进来，保存部队后，关闭进入挑战界面
    -- if self.fromType and self.fromType == 1 then 
    --     if self.saveTroopsFlag then 
    --         acLldjVoApi:matching(function()
    --             acLldjVoApi:openJjcChallengeDialog( self.layerNum + 1)
    --         end)
    --     end
    -- end
    self.isShowTank=1
    self:updateData()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.layerNum=nil
    self.attackTanks={{},{},{},{},{},{}}
    self.attackHeros={0,0,0,0,0,0}
    self.attackAI={0,0,0,0,0,0}
    self.airShipId=nil
    self.attackEmblem=nil
    self.attackPlanePos=nil
end


