oceanExpeditionDialogTab3={}
-- 远洋出征设置部队
function oceanExpeditionDialogTab3:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
	nc.type=41
    nc.oceanTanks={{},{},{},{},{},{}}
    nc.oceanWarHero={0,0,0,0,0,0}
    nc.oceanWarAI={0,0,0,0,0,0}
    nc.oceanWarEquip=0
    nc.oceanWarPlane=nil
    nc.oceanWarEquipSkill=nil
    nc.currentShow=1

	return nc
end

function oceanExpeditionDialogTab3:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function oceanExpeditionDialogTab3:initTabLayer()
    local function callback(flag)
        self.currentShow=flag+1
    end
    self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
    self.oceanWarHero=G_clone(heroVoApi:getOceanExpeditionHeroList())
    self.oceanWarAI=G_clone(AITroopsFleetVoApi:getAITroopsByType(self.type))
    self.oceanWarEquip = superEquipVoApi:getBattleEquip(self.type)
    self.oceanWarPlane = planeVoApi:getBattleEquip(self.type)
    self.oceanWarEquipSkill = redEquipVoApi:getBattleEquipSkill(self.type)
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum,callback)
    self:initSaveBtn()
    self:initFormationBtn()
    self:initDesc()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        local isChangeFleet,costTanks=self:isChangeFleet()
        if oceanExpeditionVoApi:checkCanSetTroops()==0 and isChangeFleet==true then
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

    if oceanExpeditionVoApi:getStatus()==8 then
        local blackSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
        blackSp:setContentSize(CCSizeMake(self.parent.panelLineBg:getContentSize().width,self.parent.panelLineBg:getContentSize().height+300))
        blackSp:setAnchorPoint(ccp(0.5,1))
        blackSp:setPosition(self.parent.panelLineBg:getPositionX(),self.parent.panelLineBg:getPositionY())
        blackSp:setTouchPriority(-(self.layerNum-1)*20-12)
        self.bgLayer:addChild(blackSp,100)
    end
end

function oceanExpeditionDialogTab3:initSaveBtn()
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
    local saveBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("arena_save"), G_UI_Btn5, G_UI_Btn5, save, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
    
end

function oceanExpeditionDialogTab3:saveHandler(callback)
    local checkFlag,param = oceanExpeditionVoApi:checkCanSetTroops(true)
    if checkFlag>0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_setTroop_prompt_"..checkFlag,{param}),28)
        do return end
    end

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
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
        self.oceanWarTanks=G_clone(tankVoApi:getTanksTbByType(self.type))
        tankVoApi:setOceanExpeditionTempTanks(self.oceanWarTanks)

        local heroList=heroVoApi:getTroopsHeroList()
        heroVoApi:setOceanExpeditionHeroList(heroList)
        self.oceanWarHero=G_clone(heroVoApi:getOceanExpeditionHeroList())

        local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        AITroopsFleetVoApi:setAITroopsByType(self.type, aiTb)
        self.oceanWarAI=G_clone(aiTb)

        GF_saveTemTroops(self.type)

        local equipId = superEquipVoApi:getTmpEquip()
        equipId = superEquipVoApi:getMasterStrForBattle(equipId)
        superEquipVoApi:setBattleEquip(self.type,equipId)
        superEquipVoApi:setTmpEquip(equipId,self.type)
        self.oceanWarEquip = equipId

        local planePos = planeVoApi:getTmpEquip()
        planeVoApi:setBattleEquip(self.type,planePos)
        self.oceanWarPlane = planePos

        local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
        redEquipVoApi:setBattleEquipSkill(self.type,equipSkillStr)
        self.oceanWarEquipSkill = equipSkillStr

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
            oceanExpeditionVoApi:requestSaveTroops(setinfoHandler,fleetInfo,hero,equipId2,planePos,heroList,equipSkillStr,aiTb)
        end
    end

    local isChangeFleet,costTanks=self:isChangeFleet()
    if isChangeFleet==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_war_no_change_save"),30)
    else
        if costTanks and SizeOfTable(costTanks)>0 then
            smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costTanks,7)
        else
            saveCallback()
        end
    end
end

function oceanExpeditionDialogTab3:isChangeFleet()
    local fleetInfo=tankVoApi:getTanksTbByType(self.type)
    local costTanks,isSame=tankVoApi:setFleetCostTanks(self.oceanWarTanks,fleetInfo)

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

function oceanExpeditionDialogTab3:initFormationBtn()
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
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,41,self.currentShow,self.bgLayer)
    end
    local formationBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, showFormation, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
end

function oceanExpeditionDialogTab3:initDesc()
    local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(20, 20, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    local descBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
    descBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,100))
    descBg:ignoreAnchorPointForPosition(false)
    descBg:setAnchorPoint(ccp(0.5,0))
    descBg:setIsSallow(false)
    descBg:setTouchPriority(-(self.layerNum-1)*20-2)
    descBg:setPosition(ccp(G_VisibleSizeWidth/2,G_textY))
    descBg:setOpacity(0)
    self.bgLayer:addChild(descBg,3)

    local content={getlocal("oceanExpedition_troop_desc_1"),getlocal("oceanExpedition_troop_desc_2",{oceanExpeditionCfg.ratio}),getlocal("oceanExpedition_troop_desc_3",{oceanExpeditionCfg.diffTime})}
    local color={G_ColorWhite,G_ColorWhite,G_ColorWhite}
    local tabelLb=G_LabelTableView(CCSizeMake(descBg:getContentSize().width-10,descBg:getContentSize().height-10),content,22,kCCTextAlignmentLeft,color)
    tabelLb:setPosition(ccp(5,5))
    tabelLb:setAnchorPoint(ccp(0,0))
    tabelLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tabelLb:setMaxDisToBottomOrTop(70)
    descBg:addChild(tabelLb,5)
end

function oceanExpeditionDialogTab3:setTanksRestore()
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
                heroVoApi:setOceanExpeditionHeroByPos(id,hid)
            else
                heroVoApi:setOceanExpeditionHeroByPos(id,0)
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

function oceanExpeditionDialogTab3:refresh()
    self:setTanksRestore()
    local airShipId=warAirShipTroopsVoApi:getAirShipId(self.type)
    G_updateSelectTankLayer(self.type,self.bgLayer,self.layerNum,self.currentShow,self.oceanWarTanks,self.oceanWarHero,self.oceanWarEquip,self.oceanWarPlane,nil,self.oceanWarAI,airShipId)  
end

function oceanExpeditionDialogTab3:dispose()

	self:setTanksRestore()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

    self.oceanWarTanks={{},{},{},{},{},{}}
    self.oceanWarHero={0,0,0,0,0,0}
    self.oceanWarAI={0,0,0,0,0,0}
    self.oceanWarEquip=0
    self.oceanWarPlane=nil
	self.currentShow=1
	heroVoApi:clearTroops()

	self = nil
end