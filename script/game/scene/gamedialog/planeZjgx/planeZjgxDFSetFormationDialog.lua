-- 战机革新死斗设置防守部队界面 planeZjgxDFSetFormationDialog
planeZjgxDFSetFormationDialog=commonDialog:new()

function planeZjgxDFSetFormationDialog:new(callback)
    local nc={
    }
    setmetatable(nc,self)
    nc.battleType=G_FIGHT_TYPE_planeZjgx
    nc.lastDefenseTanks={}
    nc.callback=callback
    
    self.__index=self

    return nc
end

function planeZjgxDFSetFormationDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer==nil then
        do return end
    end

    local heroTb=G_clone(heroVoApi:getHeroTroopsByType(self.battleType))
    heroVoApi:setTroopsByTb(heroTb)
    self.heroTb=heroTb

    self.AITroopsTb=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.battleType))
    AITroopsFleetVoApi:setAITroopsTb(self.AITroopsTb)

    local function changeHandler(flag)
        
    end
    G_addSelectTankLayer(self.battleType,self.bgLayer,self.layerNum,changeHandler)

    local posY = G_is5x(200, 150)

    -- 部署提示
    local defPromptLb = GetTTFLabelWrap(getlocal("setFleet_des"),G_t15,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    defPromptLb:setAnchorPoint(ccp(0,1))
    defPromptLb:setPosition(ccp(40,defPromptLb:getContentSize().height+posY))

    local minRate = planeZjgxVoApi:getNewSkillCfg("s20LowTroop")
    local descLb1 = G_addWrapLb(self.bgLayer, ccp(40, posY), getlocal("plane_skill_lb_formationDesc1", {minRate*100}), G_getLS(20, 18), G_SW-60 , {anchorCcp=ccp(0, 1), lbType="left", fColor = ccc3(227, 139, 105)})

    -- 当前上阵的兵的数量
    local curTroopsNum = self:getCurTotalTroops()

    -- 需要上阵的兵的最低数量
    local totalTroops = playerVoApi:getTotalTroops(self.battleType)
    local lowRate = planeZjgxVoApi:getNewSkillCfg("s20LowTroop")
    local needNum = math.floor(totalTroops * 6 * lowRate)

    local descLb2 = G_addWrapLb(self.bgLayer, ccp(descLb1:getPositionX(), descLb1:getPositionY()-G_getH(descLb1)-10), getlocal("plane_skill_lb_formationDesc2", {curTroopsNum, needNum}), G_getLS(20, 18), G_SW-60 , {anchorCcp=ccp(0, 1), lbType="left", fColor = ccc3(227, 139, 105)})
    self.descLb2 = descLb2
    -- 部署按钮
    local function formationHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 当前最大带兵量
        local totalTroops = playerVoApi:getTotalTroops(self.battleType)

        -- 当前上阵的兵的数量
        local curTroopsNum = self:getCurTotalTroops()

        -- 需要上阵的兵的最低数量
        local lowRate = planeZjgxVoApi:getNewSkillCfg("s20LowTroop")
        local needNum = math.floor(totalTroops * 6 * lowRate)
        if needNum > curTroopsNum then
            local tipStr = getlocal("plane_skill_setDefenseTips_troopsNotEnough", {lowRate*100})
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
            do return end
        end

        self:arrangeTroops()
    end
    local setTroopsItem=GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,formationHandler,nil,getlocal("arrange_name"),22)
    local formationMenu=CCMenu:createWithItem(setTroopsItem)
    formationMenu:setPosition(ccp(520,G_troopsBtnY))
    formationMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    self.bgLayer:addChild(formationMenu)

    for k,v in pairs(tankVoApi:getTanksTbByType(self.battleType)) do
        local tid=v[1]
        local num=v[2]
        self.lastDefenseTanks[k]={tid,num}
    end
    
end

function planeZjgxDFSetFormationDialog:refreshNowTroopsNum()
    -- 当前上阵的兵的数量
    local curTroopsNum = self:getCurTotalTroops()

    -- 需要上阵的兵的最低数量
    local totalTroops = playerVoApi:getTotalTroops(self.battleType)
    local lowRate = planeZjgxVoApi:getNewSkillCfg("s20LowTroop")
    local needNum = math.floor(totalTroops * 6 * lowRate)
    if self.descLb2 and tolua.cast(self.descLb2, "CCLabelTTF") then
        self.descLb2:setString(getlocal("plane_skill_lb_formationDesc2", {curTroopsNum, needNum}))
    end
end

function planeZjgxDFSetFormationDialog:getCurTotalTroops()
    local curTroops = tankVoApi:getTankTroopsByType(self.battleType)
    local curTotalNum = 0
    for k, v in pairs(curTroops) do
        if v and v[2] then
            curTotalNum = curTotalNum + v[2]
        end
    end
    return curTotalNum
end

function planeZjgxDFSetFormationDialog:arrangeTroops()
    local isChange=self:isTroopsChanged()
    local defenseTab=tankVoApi:getTanksTbByType(self.battleType)
    local htb = heroVoApi:getMachiningHeroList(defenseTab)
    local aiTb=AITroopsFleetVoApi:getMatchAITroopsList(defenseTab)
    local airShipId=warAirShipTroopsVoApi:getTempAirShipId(self.battleType)
    local tipStr
    local hasTroops=heroVoApi:isHaveTroops()
    if hasTroops==false then
        htb=nil
    end
    if isChange==false then
        tipStr=getlocal("arrange_nochange_troops_tip")
    end
    if tipStr then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
    end

    if isChange==true then
        local function serverSetdefenseTroop(fn,data)

            if base:checkServerData(data)==true then
                if htb==nil then
                    htb={0,0,0,0,0,0}
                end
                heroVoApi:setHeroTroopsByType(self.battleType, htb)

                AITroopsFleetVoApi:setAITroopsByType(self.battleType, aiTb)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_skill_setDefenseSuccess"),30)

                for k,v in pairs(defenseTab) do
                    local tid=v[1]
                    local num=v[2]
                    self.lastDefenseTanks[k]={tid,num}
                end
                self.heroTb=heroVoApi:getHeroTroopsByType(self.battleType)
                local equipId = superEquipVoApi:getTmpEquip()
                superEquipVoApi:setBattleEquip(self.battleType,equipId)
                local planePos = planeVoApi:getTmpEquip()
                planeVoApi:setBattleEquip(self.battleType,planePos)
                local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
                redEquipVoApi:setBattleEquipSkill(self.battleType,equipSkillStr)
                self.AITroopsTb=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.battleType))
                GF_saveTemTroops(self.battleType)
            end
        end
        local equipId = superEquipVoApi:getTmpEquip()
        local planePos = planeVoApi:getTmpEquip()
        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        local t1={fleetinfo=defenseTab,hero=htb,equip=equipId,plane=planePos,sequipSkill=equipSkillStr, at=aiTb}
        t1=GF_reqAddTroops(t1, self.battleType)
        socketHelper:planeNewSkillSetDefense(t1,serverSetdefenseTroop)
    end
end

function planeZjgxDFSetFormationDialog:isTroopsChanged()
    local isChange=false
    local defenseTab=tankVoApi:getTanksTbByType(self.battleType)
    for k,v in pairs(defenseTab) do
        if v[1]~=self.lastDefenseTanks[k][1] or v[2]~=self.lastDefenseTanks[k][2] then
            isChange=true
        end
        if v[2]==0 then
            isChange=false
            break
        end
    end
    local htb=nil
    htb = heroVoApi:getMachiningHeroList(defenseTab)
    if htb~=nil then
        for k,v in pairs(htb) do
            if v~=self.heroTb[k] then
                isChange=true
                break
            end
        end
    end
    
    local isSameOther=GF_isChangeTroops(self.battleType)
    if isSameOther==false then
        isChange=true
    end

    return isChange
end

function planeZjgxDFSetFormationDialog:tick()
    self:refreshNowTroopsNum()
end

function planeZjgxDFSetFormationDialog:dispose()
    heroVoApi:clearTroops()
    superEquipVoApi:setTmpEquip(nil)
    planeVoApi:setTmpEquip(nil)
    redEquipVoApi:setTmpEquipSkill(nil)
    AITroopsFleetVoApi:clearAITroops()

    -- G_cleanTroops()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
