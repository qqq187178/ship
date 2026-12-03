playSettingFleetDialog = commonDialog:new()

function playSettingFleetDialog:new(type)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.currentShow = 1 -- 当前显示舰队还是将领
    self.troopsType = type--47 关卡扫荡部队  48剧情战役扫荡部队  49装备探索扫荡部队
    self.troopsTb = {}--部队

    self.oldDataValue = nil--打开时的数据

    return nc
end

function playSettingFleetDialog:resetTab()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
end

function playSettingFleetDialog:initTableView()
end

function playSettingFleetDialog:doUserHandler()
    local dataKey="play"..self.troopsType.."@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    -- print("~~~~~~~~~~dataValue: ", dataValue, dataKey)
    self.oldDataValue = dataValue
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"@")
        local tankValue = dataArr[1]
        local tankValueArr = {}
        if tankValue and tankValue ~= "" then
            tankValueArr = Split(tankValue,",")
        end
        local heroValue = dataArr[2]
        local heroValueArr = {}
        if heroValue and heroValue ~= "" then
            heroValueArr=Split(heroValue,",")
        end
        local equipId = dataArr[3]
        local planePos = dataArr[4]
        local equipSkillStr = dataArr[5]

        local aiStr = dataArr[6]
        local aiTb = {}
        if aiStr and aiStr ~= "" then
            aiTb=Split(aiStr,",")
        end
        local airShipId = dataArr[7]
        for i=1,6 do
            if tankValueArr[i] and tankValueArr[i] ~= "" then
                local arr = Split(tankValueArr[i],"_")
                tankVoApi:setTanksByType(self.troopsType,i,tonumber(arr[1]),tonumber(arr[2]))
            else
                tankVoApi:deleteTanksTbByType(self.troopsType,i)
            end

            if heroValueArr[i] and heroValueArr[i] ~= "" then
                heroVoApi:setTroopsByPos(i,heroValueArr[i],self.troopsType)
            else
                heroVoApi:setTroopsByPos(i,0,self.troopsType)
            end

            if aiTb[i] and aiTb[i] ~= "" then
                AITroopsFleetVoApi:setAITroopsByPos(i,aiTb[i],self.troopsType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(i,0,self.troopsType)
            end
        end
        if equipId and equipId ~= "" then
            superEquipVoApi:setBattleEquip(self.troopsType,equipId)
        end
        if planePos and planePos ~= "" then
            planeVoApi:setBattleEquip(self.troopsType,tonumber(planePos))
        end
        if equipSkillStr and equipSkillStr ~= "" then
            redEquipVoApi:setBattleEquipSkill(self.troopsType,equipSkillStr)
        end
        if airShipId and airShipId ~= "" then
            warAirShipTroopsVoApi:setAirShipId(self.troopsType, airShipId)
        end
    end

    self.troopsTb=tankVoApi:getTanksTbByType(self.troopsType)
	self:initTabLayer()
end


function playSettingFleetDialog:initTabLayer()
    local tHeight = G_VisibleSize.height-200
    

    local function updateShowTank(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(self.troopsType,self.bgLayer,self.layerNum,updateShowTank)

    local function save()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local num=0
        local tankTb = tankVoApi:getTanksTbByType(self.troopsType)
        for i=1,6 do
            local v = tankTb[i]
            if SizeOfTable(v)==0 or v[2] == 0 then
                num=num+1
            end
        end
        if num==6 then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("arena_noTroops"),nil,self.layerNum+1,nil)
            do return end
        end

        if self:judgeFight() then
            do return end
        end

        self:saveTroops()
    end
    local savetem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",save,nil,getlocal("arena_save"),25)
    local saveMenu=CCMenu:createWithItem(savetem);
    saveMenu:setPosition(ccp(520,80))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-4));
    self.bgLayer:addChild(saveMenu)

    local backSprie2=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(20, 20, 1, 1),function () do return end end)
    backSprie2:setContentSize(CCSizeMake(600,160))
    backSprie2:setAnchorPoint(ccp(0.5,0.5))
    backSprie2:setPosition(self.bgLayer:getContentSize().width/2,(self.bgLayer:getContentSize().height-535)/2)
    self.bgLayer:addChild(backSprie2)

    local descLb=GetTTFLabelWrap(getlocal("play_raid_setFleetDesc"),G_t5,CCSizeMake(self.bgLayer:getContentSize().width-150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(backSprie2:getContentSize().width/2,backSprie2:getContentSize().height/2))
    backSprie2:addChild(descLb,1)
end

function playSettingFleetDialog:judgeFight()
    local bestTab2={}
    local allfight1=0
    local allfight2=0
    for k,v in pairs(self.troopsTb) do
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
        local function gosave()
            self:saveTroops()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gosave,getlocal("dialog_title_prompt"),getlocal("arena_powerLow"),nil,self.layerNum+1)
        isLow = true
    end

    return isLow
end
function playSettingFleetDialog:clearTouchSp()
    -- for i=1,6,1 do
    --     local spA=self.bgLayer:getChildByTag(i):getChildByTag(2)
    --     if spA~=nil then
    --         spA:removeFromParentAndCleanup(true)
    --     end
    -- end
    -- for k,v in pairs(tankVoApi:getTanksTbByType(5)) do
    --     local sp=self.bgLayer:getChildByTag(k)
    --     if v[1]~=nil and v[2]~=nil then
    --         G_addTouchSp(5,sp,v[1],v[2],self.layerNum,self.bgLayer,1)
    --     end
    -- end
end

function playSettingFleetDialog:saveTroops()
    local tankValue

    local num=0
    local tankTb = tankVoApi:getTanksTbByType(self.troopsType)
    for i=1,6 do
        local v = tankTb[i]
        if SizeOfTable(v)==0 or v[2] == 0 then
            if tankValue == nil then
                tankValue = ""
            else
                tankValue = tankValue..","
            end
            num=num+1
        else
            if tankValue == nil then
                tankValue = v[1].."_"..v[2]
            else
                tankValue = tankValue..","..v[1].."_"..v[2]
            end
        end
    end
    if tankValue == nil then
        tankValue = ""
    end
    
    if num==6 then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("arena_noTroops"),nil,self.layerNum+1,nil)
        do return end
    end

    local hTb=nil
    if heroVoApi:isHaveTroops() then
        hTb = heroVoApi:getMachiningHeroList(tankVoApi:getTanksTbByType(self.troopsType))
    end
    local heroValue
    if hTb then
        for i=1,6 do
            local v = hTb[i]
            if v == 0 then
                if heroValue == nil then
                    heroValue = ""
                else
                    heroValue = heroValue..","
                end
                num=num+1
            else
                if heroValue == nil then
                    heroValue = tostring(v)
                else
                    heroValue = heroValue..","..v
                end
            end
        end
    end
    if heroValue == nil then
        heroValue = ""
    end

    local equipId = superEquipVoApi:getTmpEquip()
    local planePos = planeVoApi:getTmpEquip() or ""
    local equipSkillStr = redEquipVoApi:getTmpEquipSkill() or ""
    equipId = superEquipVoApi:getMasterStrForBattle(equipId) or ""
    local airShipId=warAirShipTroopsVoApi:getTempAirShipId(self.troopsType)

    local aiValue=nil
    if base.AITroopsSwitch==1 then
        local aiTb={0,0,0,0,0,0}
        if AITroopsFleetVoApi:isHaveAITroops() then
            aiTb = AITroopsFleetVoApi:getMatchAITroopsList(tankVoApi:getTanksTbByType(self.troopsType))
        end
        if aiTb then
            for i=1,6 do
                local v = aiTb[i]
                if v == 0 then
                    if aiValue == nil then
                        aiValue = ""
                    else
                        aiValue = aiValue..","
                    end
                else
                    if aiValue == nil then
                        aiValue = tostring(v)
                    else
                        aiValue = aiValue..","..v
                    end
                end
            end
        end
        if aiValue == nil then
            aiValue = ""
        end
    end

    if equipId ~= -1 then
        local dataValue = tankValue.."@"..heroValue.."@"..equipId.."@"..planePos.."@"..equipSkillStr.."@"..aiValue.."@"..airShipId
        -- if aiValue~=nil then
        --     dataValue = dataValue.."@"..aiValue.."@"
        -- end
        print("~~~~~~~~~save dataValue: ", dataValue)
        if dataValue == self.oldDataValue then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arrange_nochange_troops_tip"),30)
        else
            self.oldDataValue  = dataValue
            local dataKey="play"..self.troopsType.."@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            CCUserDefault:sharedUserDefault():setStringForKey(dataKey,dataValue)
            CCUserDefault:sharedUserDefault():flush()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
        end
    end

end

function playSettingFleetDialog:tick()

end

function playSettingFleetDialog:dispose()
    self.currentShow = nil
    self.troopsType = nil
    self.troopsTb=nil
    self.oldDataValue = nil

    self.layerNum=nil   
    if(self and self.bgLayer)then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    heroVoApi:clearTroops()
end