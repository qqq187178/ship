acHhzfSetTroopTab22={}
function acHhzfSetTroopTab22:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.type=G_FIGHT_TYPE_hhzfb2
    self.troopsType=self.type
    self.attackTanks={{},{},{},{},{},{}}
    self.attackHeros={0,0,0,0,0,0}
    self.attackAI={0,0,0,0,0,0}
    self.airShipId = nil
    self.attackEmblem=nil
    self.attackPlanePos=nil
    self.currentShow=1

    return nc
end

function acHhzfSetTroopTab22:dispose()
    eventDispatcher:removeEventListener("medal.troops.change",self.refreshFun)
    if G_editLayer and G_editLayer[self.type] and G_editLayer[self.type].dispose then
        G_editLayer[self.type]:dispose()
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end

function acHhzfSetTroopTab22:init(layerNum,parent,isShiQu)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.isShiQu = isShiQu

    local function refreshFun()
        print("ffff")
        self:refreshLb()
    end
    self.refreshFun = refreshFun
    eventDispatcher:addEventListener("medal.troops.change",self.refreshFun)

    self:initTabLayer()
    return self.bgLayer
end

function acHhzfSetTroopTab22:initTabLayer()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local function callback(flag)
        self.currentShow=flag+1
    end

    self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
    self.attackHeros=G_clone(heroVoApi:getHeroTroopsByType(self.troopsType))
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

    local sysIdxTb = {}
    for i=1,#cfg.disableSystem do
        table.insert(sysIdxTb, i)
    end
    G_addSelectTankLayer(self.type,self.bgLayer,self.layerNum+1,callback,nil,nil,nil,G_SH-220)
    acHhzfVoApi:forbidSystemToEditTroopsLayer(self.type, sysIdxTb)

    local str = acHhzfVoApi:getTroopState(2)
    local btnStr = str
    if btnStr=="" then
        if self.isShiQu==nil then
            btnStr = getlocal("tankAtk")
        else
            btnStr = getlocal("ac_hhzf_fight_sq")
        end
    end
    local function attFun()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:attHandler()
    end
    local saveBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",attFun,nil,btnStr,G_getLS(22,18))
    local saveMenu=CCMenu:createWithItem(saveBtn)
    saveMenu:setPosition(ccp(520,G_troopsBtnY))
    saveMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bgLayer:addChild(saveMenu,3)

    if str~="" then
        saveBtn:setEnabled(false)
        local function touchFun()
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("ac_hhzf_fight_no_clk_troop"),nil,self.layerNum+2,nil)
        end
        G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH-220), {anchorCcp=ccp(0,0), opacity=255, childNum=99, callFun=touchFun, layerNum=self.layerNum+1, touchNum=9} )

    end

    local sx = G_SW*0.5
    local sy = G_SH-235
    self.moveTimeLb=G_addLb(self.bgLayer, ccp(sx,sy), 0, G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    sy=sy-25
    self.fleetLb=G_addLb(self.bgLayer, ccp(sx,sy), 0, G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    self:refreshLb()
end

function acHhzfSetTroopTab22:tick()
    self:refreshLb()
end

function acHhzfSetTroopTab22:refreshLb()
    local vo = acHhzfVoApi:getAcVo()
    if self.moveTimeLb then
        local moveTime = self:getMoveTime()
        self.moveTimeLb:setString(getlocal("costTime2",{moveTime}).."s")
        local capacity = self:getCapacity()
        self.fleetLb:setString(getlocal("fleetload",{FormatNumber(capacity)}))
    end
end

function acHhzfSetTroopTab22:getCapacity()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()

    local weight = 0
    local tankTb = tankVoApi:getTanksTbByType(self.type)
    for k,v in pairs(tankTb) do
        if v~=nil and SizeOfTable(v)>0 then
            local troopLevel = tonumber(tankCfg[v[1]].troopLevel)
            for wk,wv in pairs(cfg.weightList) do
                if wv.l==troopLevel then
                    weight = weight+wv.w*v[2]
                end
            end
        end
    end
    if vo.capacity and vo.capacity>0 then
        weight = weight+math.floor(weight*vo.capacity)
    end
    return math.ceil(weight)
end

function acHhzfSetTroopTab22:getMoveTime()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()

    local speed=tonumber(vo.speed)
    if vo.skills.s3 then
        speed=speed+cfg.skillList.s3.v[1]
    end

    local tpos=self:getTargetPos()
    local x = math.pow( tpos[1] - vo.x ,2)
    local y = math.pow( tpos[2] - vo.y ,2 )
    local baseSec = cfg.baseSec -- 基础时间
    local baseCellSec =cfg.baseCellSec  --单元格基础时间
    local sec =  ( math.sqrt(x +y ) * baseCellSec + baseSec ) / ( 1 + speed)
    return math.max(math.floor(sec)-2, cfg.baseSec)
end

function acHhzfSetTroopTab22:getTargetPos()
    local cfg = acHhzfVoApi:getCfg()
    local tpos = {self.parent.targetInfo.x, self.parent.targetInfo.y}
    if self.parent.targetInfo.type==4 then
        tpos = cfg.center
    end
    return tpos
end

function acHhzfSetTroopTab22:attHandler()
    local isEable=true
    -- 舰队为空的数量
    local num=0
    local fleetInfo = tankVoApi:getTanksTbByType(self.type)
    for k,v in pairs(fleetInfo) do
        if SizeOfTable(v)==0 then
            num=num+1
        end
    end
    if num>5 then
        isEable=false
    end
    if isEable==false then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("ac_hhzf_troops_no_troop"),nil,self.layerNum+1,nil)
        do return end
    end

    local heroList = {}
    if hTb then
        for pos,hid in pairs(self.attackHeros) do
            local hVo = heroVoApi:getHeroByHid(hid)
            if hVo then
                local tmpVo = {hVo.level,hVo.productOrder}
                heroList[hid] = tmpVo
            end
        end
    end
    local troopsData={fleetinfo=fleetInfo,hero=self.attackHeros,equip=self.attackEmblem,plane=self.attackPlanePos,sequipSkill=self.attackEquipSkill, at=self.attackAI, heroList=heroList, airship=self.airShipId}
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true and sData.data then
            acHhzfVoApi:updateSpecialData(sData.data)
            self.parent:close()
        end
    end
    troopsData.cid = 2
    troopsData.attack = self.isShiQu and 0 or 1
    troopsData.targetid = self:getTargetPos()
    socketHelper2:seawarserver_attack(realSwitchSubTab, troopsData)
end


function acHhzfSetTroopTab22:setTanksRestore()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local tType=self.type
    local allShipTb = G_clone(vo.troops) --所有预备役
    for i=1,6 do
        local id=i 
        if self.attackTanks and self.attackTanks[id] and self.attackTanks[id][1] then
            local tid=self.attackTanks[id][1]
            local num=self.attackTanks[id][2] or 0
            local hasNum = tonumber(allShipTb["a"..tid])
            num = math.min(num, hasNum or 0)
            if num==0 then
                tankVoApi:deleteTanksTbByType(tType,id)
            else
                allShipTb["a"..tid] = hasNum - num
                tankVoApi:setTanksByType(tType,id,tid,num)
            end
        else
            tankVoApi:deleteTanksTbByType(tType,id)
        end

        if self.attackHeros then
            local hid=self.attackHeros[id]
            if hid then
                heroVoApi:setHeroTroopsByPos(id,hid,tType)
            else
                heroVoApi:setHeroTroopsByPos(id,0,tType)
            end
        end
        if self.attackAI then
            local aid=self.attackAI[id]
            if aid then
                AITroopsFleetVoApi:setAITroopsByPos(id, aid, tType)
            else
                AITroopsFleetVoApi:setAITroopsByPos(id, 0, tType)
            end
        end
    end
    self.attackTanks=G_clone(tankVoApi:getTanksTbByType(self.troopsType))
end

function acHhzfSetTroopTab22:refresh()
    self:setTanksRestore()
    GF_refreshTroops(self.type,self.bgLayer,self.layerNum,self.currentShow,self.attackTanks,self.attackHeros,self.attackEmblem,self.attackPlanePos,self.attackEquipSkill,self.attackAI,self.airShipId)  
    self:refreshLb()
end


