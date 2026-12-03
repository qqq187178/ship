
-- 贸易战 个人护航or掠夺设置部队
tradeWarPersonSetTroopDialog=commonDialog:new()

function tradeWarPersonSetTroopDialog:new(tType,tradeData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tType=tType
    nc.type=0
    nc.oceanTanks={{},{},{},{},{},{}}
    nc.oceanWarHero={0,0,0,0,0,0}
    nc.oceanWarAI={0,0,0,0,0,0}
    nc.oceanWarEquip=0
    nc.oceanWarPlane=nil
    nc.oceanWarEquipSkill=nil
    nc.currentShow=1
    nc.tradeData = tradeData
    nc.forbidSysTb = nil

    G_ap("public/tradeWar/tradeWarSetTroopImage")
    return nc
end

function tradeWarPersonSetTroopDialog:dispose()

    if self.operateFlag ~= true then
        tankVoApi:clearOtherTroops(self.type)
        heroVoApi:clearOtherHeroTroops(self.type)
        AITroopsFleetVoApi:setAITroopsByType(self.type, {0,0,0,0,0,0})
        superEquipVoApi:clearOtherEquipTroops(self.type)
        planeVoApi:clearOtherPlaneTroops(self.type)
        redEquipVoApi:clearBattleEquipSkill(self.type)
        warAirShipTroopsVoApi:setAirShipId(self.type, nil)
        mechaTroopsVoApi:setMechaId(self.type, nil)
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    G_rp("public/tradeWar/tradeWarSetTroopImage")
end

function tradeWarPersonSetTroopDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)

    if self.tType == 1 then -- 设置个人护航部队
        self.type = G_FIGHT_TYPE_tradeWar_pTrade1 + self.tradeData.pQueueIdx - 1
    elseif self.tType == 2 then -- 设置个人掠夺部队
        self.type = G_FIGHT_TYPE_tradeWar_pRob
    elseif self.tType == 3 then -- 个人查看部队
        self.type = G_FIGHT_TYPE_tradeWar_other1
        self.noTouch = true
    end

    if self.tType == 2 and self.tradeData and self.tradeData.trade and self.tradeData.trade.sys and (#self.tradeData.trade.sys) > 0 then
        self.forbidSysTb = self.tradeData.trade.sys
    end

    if self.tType == 3 then
        self.forbidSysTb = tradeWarVoApi:getOtherSysTb(self.type)
    end

    self:initContent()
end

function tradeWarPersonSetTroopDialog:initContent()

    local function callback(flag)
        self.currentShow=flag+1
    end
    self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
    tankVoApi:setOtherWarTempTanks(self.type,self.oceanWarTanks)
    self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))
    self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
    self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)
    self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)
    self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)
    self.startPosY = G_SH-G_is5x(250,220)
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback,nil,nil,self.noTouch,self.startPosY,{isTradeWarShow=true})

    if self.tType ~= 3 then
        self:initSaveBtn()
    end

    if self.tType == 1 then
        local function selectCallBack(selectTb)
            if selectTb then
                self.forbidSysTb = selectTb
                tradeWarVoApi:forbidSystemToEditTroopsLayer(self.type, selectTb)
            end
        end
        tradeWarVoApi:showForbidSystemSD(self.layerNum+1,self,selectCallBack,self.tradeData)
    elseif self.tType == 2 and self.forbidSysTb and (#self.forbidSysTb) > 0 then
        tradeWarVoApi:forbidSystemToEditTroopsLayer(self.type, self.forbidSysTb)
    end

    if self.tType == 3 and self.forbidSysTb and (#self.forbidSysTb) > 0 then
        tradeWarVoApi:forbidSystemToEditTroopsLayer(self.type, self.forbidSysTb)
    end
end

function tradeWarPersonSetTroopDialog:initSaveBtn()

    local saveMenu=CCMenu:create()
    saveMenu:setPosition(0,0)
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.bgLayer:addChild(saveMenu,3)

    local function save()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function cb()
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
            eventDispatcher:dispatchEvent("tradeWar.main.refresh1",{tab=1})
            self:close()
        end
        self:saveHandler(cb)
    end
    local saveBtnStr = self.tType == 1 and getlocal("doubleCoverGo") or getlocal("challenge")
    local saveBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",save,nil,saveBtnStr,G_getLS(22,18))
    saveBtn:setAnchorPoint(ccp(0.5,0.5))
    saveBtn:setPosition(520,G_troopsBtnY2)
    saveMenu:addChild(saveBtn)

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
    local formationBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",showFormation,nil,getlocal("formation"),G_getLS(22,18))
    formationBtn:setPosition(ccp(120,G_troopsBtnY2))
    saveMenu:addChild(formationBtn)

    if self.tType == 1 then
        local function showForbidHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function selectCallBack(selectTb)
                if selectTb then
                    self.forbidSysTb = selectTb
                    tradeWarVoApi:forbidSystemToEditTroopsLayer(self.type, self.forbidSysTb)
                end
            end
            tradeWarVoApi:showForbidSystemSD(self.layerNum+1,self,selectCallBack,nil,self.forbidSysTb)
        end
        local forbidBtn=GetButtonItem6("tradeWar_troop_forbid1.png",showForbidHandler)
        forbidBtn:setPosition(ccp(20+G_getW(forbidBtn)/2,self.startPosY-G_getH(forbidBtn)/2-20))
        saveMenu:addChild(forbidBtn)
    end
end

function tradeWarPersonSetTroopDialog:saveHandler(callback)

    local num = 0
    for k,v in pairs(tankVoApi:getTanksTbByType(self.type)) do
        if SizeOfTable(v)==0 then
            num = num + 1
        end
    end
    if num == 6 then
        G_showTipsDialog(getlocal("needFleet"))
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

    local function setinfoHandler()

        self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))

        self.oceanWarHero=G_clone(heroVoApi:getHeroTroopsByType(self.type))
        heroVoApi:setTroopsByTb(self.oceanWarHero)

        self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
        AITroopsFleetVoApi:setAITroopsTb(self.oceanWarAI)

        self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)

        self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)

        self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)
        
        self.operateFlag = true

        if callback then
            callback()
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
            local tb={fleetinfo=fleetInfo,hero=hero,equip=equipId,plane=planePos,sequipSkill=equipSkillStr,at=aiTb,heroList=heroList}
            if self.tType == 1 then
                tb.id = self.tradeData.pQueueIdx
                tb.sys = self.forbidSysTb
                local curNum = tradeWarVoApi:getPersonTradingCurNum()
                local needGems = 0
                if curNum >= tradeWarVoApi:getCfg("sinfree") then
                    local num = curNum - tradeWarVoApi:getCfg("sinfree") + 1
                    needGems = tradeWarVoApi:getCfg("sinpay")[num]
                end
                if needGems > 0 then
                    tb.gems = needGems
                    local function confirm()
                        if needGems > playerVoApi:getGems() then --金币不足
                            GemsNotEnoughDialog(nil,nil,needGems-playerVoApi:getGems(),self.layerNum+2,needGems)
                        else
                            tradeWarVoApi:requestCreatePersonTrade(setinfoHandler,tb)
                        end
                    end
                    G_showSureAndCancle2(self.layerNum+1,getlocal("tradeWar_pTradePrompt3",{tradeWarVoApi:getCfg("sinfree"),needGems}),confirm)
                else
                    tradeWarVoApi:requestCreatePersonTrade(setinfoHandler,tb)
                end
            else
                tb.targetid = self.tradeData.zid.."-"..self.tradeData.uid.."-"..self.tradeData.slot.."-"..self.tradeData.trade.bs.."-"..self.tradeData.utype
                local function gotoMapHandler()
                    tradeWarVoApi:showTradeMapDialog(self.layerNum,self.tradeData)
                    self:close()
                end
                tradeWarVoApi:requestPersonRobSetTroop(gotoMapHandler,tb,self)
            end
        end
    end

    local isChangeFleet=self:isChangeFleet()
    if isChangeFleet==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),28)
    end
    saveCallback()
end

function tradeWarPersonSetTroopDialog:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local isSame=tankVoApi:checkFleetChanged(self.oceanWarTanks,fleetInfo)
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

function tradeWarPersonSetTroopDialog:setTanksRestore()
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
                heroVoApi:setHeroTroopsByPos(id,hid,tType)
            else
                heroVoApi:setHeroTroopsByPos(id,0,tType)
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

function tradeWarPersonSetTroopDialog:refresh()
    self:setTanksRestore()
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.oceanWarTanks,self.oceanWarHero,self.oceanWarEquip,self.oceanWarPlane,self.oceanWarEquipSkill,self.oceanWarAI)  
end

function tradeWarPersonSetTroopDialog:initTableView()
    
end