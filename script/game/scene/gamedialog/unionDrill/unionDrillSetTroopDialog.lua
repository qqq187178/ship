
-- 联合军演 出征设置阵型
unionDrillSetTroopDialog=commonDialog:new()

function unionDrillSetTroopDialog:new(islandKey,operateCallBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.troopType = G_troopType_unionDrill2
    nc.currentShow = 1

    nc.islandKey = islandKey
    nc.operateCallBack = operateCallBack

    return nc
end

--设置对话框里的tableView
function unionDrillSetTroopDialog:initTableView()

    heroVoApi:clearTroops()

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-125))
    self.panelLineBg:setVisible(false)

    local function callback(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(self.troopType,self.bgLayer,self.layerNum,callback)

    local function attackHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:attackHandler()
    end
    -- local attackItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",attackHandler,nil,getlocal("unionDrill_attack"),25)
    -- attackItem:setPosition(520,80)

    local attackItem=G_addBtn(self.bgLayer, self.layerNum, ccp(520,G_troopsBtnY), getlocal("unionDrill_attack"), G_UI_Btn5, G_UI_Btn5, attackHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})

    local function watchHandler()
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
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,self.troopType,self.currentShow,self.bgLayer)
    end
    local watchItem=G_addBtn(self.bgLayer, self.layerNum, ccp(120,G_troopsBtnY), getlocal("formation"), G_UI_Btn5, G_UI_Btn5, watchHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=5})
    -- local watchItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",watchHandler,nil,getlocal("formation"),25)
    -- watchItem:setPosition(120,80)

    -- local btnMenu=CCMenu:createWithItem(attackItem)
    -- btnMenu:addChild(watchItem)
    -- btnMenu:setPosition(0,0)
    -- btnMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    -- self.bgLayer:addChild(btnMenu,3)
end

function unionDrillSetTroopDialog:attackHandler(callback)

    if unionDrillVoApi:checkCanAttackTroop()==false then
        do return end
    end
    
    local isEable=true
    -- 舰队为空的数量
    local num=0
    local type=self.troopType
    for k,v in pairs(tankVoApi:getTanksTbByType(type)) do
        if SizeOfTable(v)==0 then
            num=num+1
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
    local changeFlag = G_checkTroopsChanged(self.troopType,self.bgLayer,self.layerNum)
    if changeFlag==true then
        if self.bgLayer then
            -- 总带兵量
            local totalTroopsNumLb = tolua.cast(self.bgLayer:getChildByTag(11055),"CCLabelTTF")
            if totalTroopsNumLb then
                totalTroopsNumLb:setString(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(self.troopType)}))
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
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if self.operateCallBack then
                self.operateCallBack()
            end
            self:close()
            eventDispatcher:dispatchEvent("unionDrill.map.refresh",{flag=1})
        end
    end
    local fleetInfo=tankVoApi:getTanksTbByType(self.troopType)
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.troopType)
    end
    local aiTb=nil
    if AITroopsFleetVoApi:isHaveAITroops() then
        aiTb=AITroopsFleetVoApi:getAITroopsTb()
        aiTb=AITroopsFleetVoApi:getBindFleetAITroopsList(aiTb, fleetInfo, self.troopType)
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local equipSkillStr=redEquipVoApi:getTmpEquipSkill()
    local aiTb=AITroopsFleetVoApi:getAITroopsTb()
    local function atkHandler()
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
            socketHelper:unionDrillAttack(setinfoHandler,unionDrillVoApi:getMyRoomId(),self.islandKey,fleetInfo,hero,equipId2,planePos,equipSkillStr,heroList,aiTb)
        end
    end
    atkHandler()
end

function unionDrillSetTroopDialog:dispose()

    tankVoApi:clearTanksTbByType(self.troopType)
    heroVoApi:clearTroops()
    superEquipVoApi:setTmpEquip(nil)
    redEquipVoApi:setTmpEquipSkill(nil)
    AITroopsFleetVoApi:clearAITroops()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil    
end
