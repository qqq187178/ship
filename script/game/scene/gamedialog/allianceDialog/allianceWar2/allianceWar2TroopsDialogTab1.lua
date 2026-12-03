allianceWar2TroopsDialogTab1={}

function allianceWar2TroopsDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.type=31
    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil
    self.currentShow=1
    self.currentFundsLb=nil
    self.timeLb=nil
    
    return nc
end

function allianceWar2TroopsDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTabLayer()
    return self.bgLayer
end

function allianceWar2TroopsDialogTab1:initTabLayer()
    local function callback(flag)
        self.currentShow=flag+1
    end

    self:updateData()
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback,nil,nil,true)
    
    self:initDesc()
    self:initRepair()
    self:tick()
end

function allianceWar2TroopsDialogTab1:initDesc()
    local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(304, 70, 1, 1)
    local function cellClick(hd,fn,idx)
    end
    local descBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceWarNew_troops_bkg.png",capInSet,cellClick)
    descBg:setContentSize(CCSizeMake(608, 140))
    descBg:ignoreAnchorPointForPosition(false)
    descBg:setAnchorPoint(ccp(0.5,0))
    descBg:setIsSallow(false)
    descBg:setTouchPriority(-(self.layerNum-1)*20-2)
    descBg:setPosition(ccp(G_VisibleSizeWidth/2,G_textY))
    self.bgLayer:addChild(descBg,3)

    local content={getlocal("local_war_troops_preset_desc1"),getlocal("local_war_troops_preset_desc2")}
    local color={G_subTitleColor,G_textColor}--{G_ColorWhite,G_ColorYellowPro}
    local tabelLb=G_LabelTableView(CCSizeMake(descBg:getContentSize().width-30,descBg:getContentSize().height-10),content,22,kCCTextAlignmentLeft,color)
    tabelLb:setPosition(ccp(15,5))
    tabelLb:setAnchorPoint(ccp(0,0))
    tabelLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tabelLb:setMaxDisToBottomOrTop(70)
    descBg:addChild(tabelLb,5)
end

function allianceWar2TroopsDialogTab1:initRepair()
	local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(20, 20, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    self.repairBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
    self.repairBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,90))
    self.repairBg:ignoreAnchorPointForPosition(false)
    self.repairBg:setAnchorPoint(ccp(0.5,0))
    self.repairBg:setIsSallow(false)
    self.repairBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.repairBg:setPosition(ccp(G_VisibleSizeWidth/2,20))
    self.bgLayer:addChild(self.repairBg,3)
    self.repairBg:setPosition(ccp(10000,20))

    local icon=CCSprite:createWithSpriteFrameName("buildingIcon.png")
    icon:setPosition(ccp(icon:getContentSize().width/2+20,self.repairBg:getContentSize().height/2))
    self.repairBg:addChild(icon,2)
    local repairLb=GetTTFLabelWrap(getlocal("local_war_troops_repair"),22,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- local repairLb=GetTTFLabelWrap("啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊",22,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    repairLb:setAnchorPoint(ccp(0,0.5))
    repairLb:setPosition(ccp(icon:getContentSize().width+30,self.repairBg:getContentSize().height/2+15))
    self.repairBg:addChild(repairLb,2)
    local timeStr=GetTimeStr(0)
    self.timeLb=GetTTFLabel(timeStr,22)
    self.timeLb:setAnchorPoint(ccp(0,0.5))
    self.timeLb:setPosition(ccp(icon:getContentSize().width+30,self.repairBg:getContentSize().height/2-15))
    self.repairBg:addChild(self.timeLb,2)
    self.timeLb:setColor(G_ColorYellowPro)
    
    local function repairHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local setFleetStatus,tipStr=allianceWar2VoApi:getSetFleetStatus()
        if setFleetStatus~=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tipStr"),30)
            do return end
        end

    end
    local scale=0.8
    local repairBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",repairHandler,nil,getlocal("local_war_troops_quick_repair"),G_t8)
    repairBtn:setScale(scale)
    local repairMenu=CCMenu:createWithItem(repairBtn)
    repairMenu:setPosition(ccp(self.repairBg:getContentSize().width-repairBtn:getContentSize().width/2*scale-20,self.repairBg:getContentSize().height/2))
    repairMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.repairBg:addChild(repairMenu,3)
end

function allianceWar2TroopsDialogTab1:tick()
   
end

function allianceWar2TroopsDialogTab1:updateData()
    local isUseCurTroops=false
    local tanksTb=tankVoApi:getTanksTbByType(self.type)
    local cityID=allianceWar2VoApi:getTargetCity()
    local status=allianceWar2VoApi:getStatus(cityID)
    if status==30 and tanksTb and SizeOfTable(tanksTb)>0 then
        for k,v in pairs(tanksTb) do
            if v and v[1] and v[2] and tonumber(v[2])>0 then
                isUseCurTroops=true
            end
        end
    end
    if isUseCurTroops==true then
    else
        tankVoApi:clearTanksTbByType(self.type)
        local tmpTanks={{},{},{},{},{},{}}
        local savedTroops=allianceWar2VoApi:getSavedTroops()
        if savedTroops and savedTroops.tanks then
            tmpTanks=savedTroops.tanks
        else
            tmpTanks=tankVoApi:getTanksTbByType(32)
        end
        for k,v in pairs(tmpTanks) do
            if v and v[1] and v[2] then
                tankVoApi:setTanksByType(self.type,k,v[1],v[2])
            else
                tankVoApi:deleteTanksTbByType(self.type,k)
            end
        end
        local hero=G_clone(heroVoApi:getAllianceWar2HeroList())
        heroVoApi:setAllianceWar2CurHeroList(hero)
        local equipId = superEquipVoApi:getBattleEquip(32)
        superEquipVoApi:setBattleEquip(self.type,equipId)
        local planePos = planeVoApi:getBattleEquip(32)
        planeVoApi:setBattleEquip(self.type,planePos)
        local equipSkillStr = redEquipVoApi:getBattleEquipSkill(32)
        redEquipVoApi:setBattleEquipSkill(self.type,equipSkillStr)
        if savedTroops and savedTroops.at then
            AITroopsFleetVoApi:setAITroopsByType(self.type, savedTroops.at)
        end
        -- if savedTroops and savedTroops.airship then
        --     warAirShipTroopsVoApi:setAirShipId(self.type, savedTroops.airship)
        -- end
        -- if savedTroops and savedTroops.mecha then
        --     mechaTroopsVoApi:setMechaId(self.type, savedTroops.mecha)
        -- end
        GF_setTroops(self.type, savedTroops)
    end
end

function allianceWar2TroopsDialogTab1:refresh()
    if self and self.bgLayer then
        heroVoApi:clearTroops()
        self:updateData()
        G_updateSelectTankLayer(self.type,self.bgLayer,self.layerNum,self.currentShow)  
    end
end

function allianceWar2TroopsDialogTab1:dispose()
    self.bgLayer=nil
    self.currentShow=1
    self.currentFundsLb=nil
    self.timeLb=nil
    heroVoApi:clearTroops()
end




