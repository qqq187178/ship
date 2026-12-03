
-- 军团集结 设置阵型
armyGatherSetTroopsDialog=commonDialog:new()

function armyGatherSetTroopsDialog:new(data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.troopType=G_FIGHT_TYPE_armyGather
    nc.currentShow=1

    nc.targetData = data

    G_ap("public/armyGather/armyGatherImage")
    return nc
end

--设置对话框里的tableView
function armyGatherSetTroopsDialog:initTableView()

    self.panelLineBg:setVisible(false)

    if self.targetData.gatherTeamId then
        armyGatherVoApi:setGahterTroopFlag(2)
        self:initPartnerContent()
    else
        armyGatherVoApi:setGahterTroopFlag(1)
        self:initCaptainContent()
    end

end

-- 队长创建队伍界面
function armyGatherSetTroopsDialog:initCaptainContent()
    local function callback(flag)
        self.currentShow=flag+1
    end
    local startPosY = G_VisibleSizeHeight-G_is5x(200, 175)
    G_addSelectTankLayer(self.troopType,self.bgLayer,self.layerNum,callback,self.targetData,nil,nil,startPosY)
    
    local gatherPerTroopLb = GetTTFLabelWrap(getlocal("armyGather_gatherTroopNum",{armyGatherVoApi:getTeamTroopMaxNum()}),G_getLS(20,16),CCSizeMake(270,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    gatherPerTroopLb:setAnchorPoint(ccp(0,0))
    gatherPerTroopLb:setPosition(20,G_VisibleSizeHeight-G_is5x(130, 105))
    self.bgLayer:addChild(gatherPerTroopLb)

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("armyGather_grayBg.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(G_VisibleSizeWidth-38,G_is5x(200, 130)))
    contentBg:setPosition(G_VisibleSizeWidth / 2, G_is5x(120,100))
    self.bgLayer:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local titleBg = CCSprite:createWithSpriteFrameName("armyGather_grayTitleBg.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(bgWidth/2,bgHeight)
    contentBg:addChild(titleBg)

    -- 选择集结时间
    local fontLb1 = GetTTFLabelWrap(getlocal("armyGather_selectTime"),G_getLS(20,16),CCSizeMake(220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    fontLb1:setAnchorPoint(ccp(0.5,0.5))
    fontLb1:setPosition(getCenterPoint(titleBg))
    fontLb1:setColor(G_ColorWhite)
    titleBg:addChild(fontLb1)

    -- 开启集结将无法更改
    local fontLb2 = GetTTFLabelWrap(getlocal("armyGather_timePrompt"),G_t5,CCSizeMake(contentBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    fontLb2:setAnchorPoint(ccp(0.5,0))
    fontLb2:setPosition(bgWidth/2,10)
    fontLb2:setColor(G_PropertyColor21)
    contentBg:addChild(fontLb2)

    local tagOffset = 1000

    self.selectText = 0

    local checkBoxList = {}

    local function selectHandler(flag)
        self.selectText = flag
        for k,v in pairs(checkBoxList) do
            if k==flag then
                v:setVisible(true)
            else
                v:setVisible(false)
            end
        end
    end

    local function onSelect(object,fn,tag)
        PlayEffect(audioCfg.mouseClick)
        local text=tag-tagOffset
        if text~=self.selectText then
            selectHandler(text)
        end
    end

    local timeCfg = armyGatherVoApi:getGatherWaitTime(self.targetData.type)
    local timeNum = #timeCfg
    local cellSize = 180
    local posXTb = G_getIconSequencePosx(1,cellSize,35+cellSize/2,timeNum)
    for idx=1,timeNum do

        local background=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),onSelect)
        background:setTouchPriority(-(self.layerNum-1)*20-3)
        background:setContentSize(CCSizeMake(cellSize,bgHeight))
        background:setAnchorPoint(ccp(0.5, 0))
        background:setPosition(posXTb[idx],0)
        background:setTag(tagOffset+idx)
        background:setOpacity(0)
        contentBg:addChild(background)

        local uncheckBox=CCSprite:createWithSpriteFrameName("armyGather_checkBg.png")
        uncheckBox:setPosition(25,background:getContentSize().height/2)
        background:addChild(uncheckBox)

        local checkBox=CCSprite:createWithSpriteFrameName("armyGather_check.png")
        checkBox:setPosition(uncheckBox:getPositionX(),uncheckBox:getPositionY())
        checkBox:setVisible(false)
        background:addChild(checkBox)
        checkBoxList[idx]=checkBox

        local textLb = GetTTFLabelWrap(getlocal("activity_fundsRecruit_time",{math.floor(timeCfg[idx]/60)}),G_getLS(22,18),CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        textLb:setAnchorPoint(ccp(0,0.5))
        textLb:setPosition(checkBox:getPositionX()+checkBox:getContentSize().width/2+5,uncheckBox:getPositionY())
        background:addChild(textLb)

        -- 默认选择第一个
        if idx==1 then
            onSelect(nil,nil,tagOffset+idx)
        end
    end

    local function attackHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.targetData.type ~= G_landType_acYlc_t3 and armyGatherVoApi:checkPowerEnough(self.targetData.type) == false then
            do return end
        end
        self:attackHandler()
    end
    local attackItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",attackHandler,nil,getlocal("fireLand_aGather_btn"),22)
    attackItem:setPosition(520,G_troopsBtnY)

    -- 读取阵型
    local function formationHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function readCallback()
        end
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("save_formation"),readCallback,self.troopType,self.currentShow,self.bgLayer)
    end
    local formationItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",formationHandler,nil,getlocal("formation"),22)
    formationItem:setPosition(120,G_troopsBtnY)

    local btnMenu=CCMenu:createWithItem(attackItem)
    btnMenu:addChild(formationItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bgLayer:addChild(btnMenu,3)

    if self.targetData.type == G_landType_acYlc_t3 then
        
    else
        local propSp = armyGatherVoApi:getPowerSp()
        propSp:setAnchorPoint(ccp(0,0.5))
        propSp:setPosition(attackItem:getPositionX()-50, attackItem:getPositionY()+attackItem:getContentSize().height/2+22)
        self.bgLayer:addChild(propSp,3)

        local propNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{armyGatherVoApi:getPowerCurNum(), armyGatherVoApi:getGatherCostPower(self.targetData.type)}),G_t5)
        propNumLb:setAnchorPoint(ccp(0,0.5))
        propNumLb:setPosition(propSp:getPositionX()+propSp:getContentSize().width+5,propSp:getPositionY())
        self.bgLayer:addChild(propNumLb)
    end
end

-- 队员加入界面
function armyGatherSetTroopsDialog:initPartnerContent()

    local cellHeight = G_is5x(120,100)

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setContentSize(CCSize(G_VisibleSizeWidth,cellHeight*6+35))
    contentBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight-160)
    contentBg:setOpacity(0)
    self.bgLayer:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local function tipTouch()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local infoTb = {" "}
        for k = 1, 3 do
            table.insert(infoTb, getlocal("armyGather_setTroopInfo"..k))
            table.insert(infoTb, " ")
        end
        local tabColor = {G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite}
        infoTb = G_reverseTable(infoTb)
        tabColor = G_reverseTable(tabColor)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,infoTb,G_getLS(22,18),tabColor)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local tipItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",tipTouch,11,nil,nil)
    tipItem:setAnchorPoint(ccp(0,0.5))
    tipItem:setPosition(6+15,bgHeight + 35)
    local tipMenu = CCMenu:createWithItem(tipItem)
    tipMenu:setAnchorPoint(ccp(0,0))
    tipMenu:setPosition(ccp(0,0))
    tipMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    contentBg:addChild(tipMenu,2)

    local personTroopNumLb = GetTTFLabelWrap(getlocal("armyGather_personTroopNum",{playerVoApi:getTotalTroops(self.troopType,true)}),G_getLS(20,16),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    personTroopNumLb:setAnchorPoint(ccp(0,0))
    personTroopNumLb:setPosition(tipItem:getPositionX()+tipItem:getContentSize().width+10,tipItem:getPositionY()+2)
    contentBg:addChild(personTroopNumLb)

    local gatherTroopNumLb = GetTTFLabelWrap(getlocal("armyGather_gatherTroopNum",{armyGatherVoApi:getTeamTroopMaxNum()}),G_getLS(20,16),CCSizeMake(personTroopNumLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    gatherTroopNumLb:setAnchorPoint(ccp(0,1))
    gatherTroopNumLb:setPosition(personTroopNumLb:getPositionX(),tipItem:getPositionY()-2)
    contentBg:addChild(gatherTroopNumLb)

    self.selectNumTb = {}
    self.selectMaxNumTb = {}
    self.selectNumLb = {}
    local yOffSet = 5
    local startPosY = bgHeight - yOffSet
    local targetTroops = self.targetData.troops
    local tmp1,tmp2 = tankVoApi:getAllTanksInByType(self.troopType)
    self.canUseFleetTb = tmp2
    local iconHeight = G_is5x(80,65)
    for idx = 1, 6, 1 do

        local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(14, 14, 2, 2), function()end)
        cellBg:setAnchorPoint(ccp(0.5,1))
        cellBg:setContentSize(CCSize(bgWidth-6,cellHeight))
        cellBg:setPosition(bgWidth / 2, startPosY)
        contentBg:addChild(cellBg)

        startPosY = startPosY - cellHeight - yOffSet

        local v = targetTroops[idx]
        if v and v[1] then
            local fleetSp = tankVoApi:getFleetPicSp(v[1],function()end,4)
            fleetSp:setAnchorPoint(ccp(0, 0.5))
            fleetSp:setPosition(15, cellHeight/2)
            fleetSp:setScale(iconHeight / fleetSp:getContentSize().width)
            cellBg:addChild(fleetSp)

            local fleetNameLb = GetTTFLabelWrap(G_getFleetName(v[1]),G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            fleetNameLb:setAnchorPoint(ccp(0,1))
            fleetNameLb:setPosition(fleetSp:getPositionX() + fleetSp:getContentSize().width*fleetSp:getScale()+15, fleetSp:getPositionY() + fleetSp:getContentSize().height*fleetSp:getScale()/2)
            cellBg:addChild(fleetNameLb)

            local barPosY = fleetSp:getPositionY() - fleetSp:getContentSize().height*fleetSp:getScale()/2+15
            self:initSlider(cellBg,idx,fleetSp:getPositionX() + fleetSp:getContentSize().width*fleetSp:getScale()+15,barPosY)

            local numBg = CCSprite:createWithSpriteFrameName("armyGather_lbBg.png")
            numBg:setAnchorPoint(ccp(1,1))
            numBg:setPosition(cellBg:getContentSize().width-15, fleetNameLb:getPositionY()+G_is5x(7,10))
            numBg:setScale(120/numBg:getContentSize().width)
            cellBg:addChild(numBg)

            local maxNum = self:getMaxNum(idx)
            self.selectNumTb[idx] = 0
            self.selectMaxNumTb[idx] = maxNum
            -- getlocal("armyGather_troopLimit",{self.selectNumTb[idx], maxNum})
            local fleetNumLb = GetTTFLabelWrap(self.selectNumTb[idx],20,CCSizeMake(numBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            fleetNumLb:setAnchorPoint(ccp(0.5,0.5))
            fleetNumLb:setPosition(getCenterPoint(numBg))
            numBg:addChild(fleetNumLb)
            self.selectNumLb[idx] = fleetNumLb
        else
            self.selectNumTb[idx] = 0
            self.selectMaxNumTb[idx] = 0
            local nullLb = GetTTFLabelWrap(getlocal("alliance_info_content"),G_t4,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nullLb:setAnchorPoint(ccp(0.5,0.5))
            nullLb:setPosition(getCenterPoint(cellBg))
            cellBg:addChild(nullLb)
        end
    end

    local function attackHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.targetData.landType == G_landType_YbtzMonster then -- 是佣兵部队小怪并且活动体力足够
            local costPNum = ybtzVoApi:getCfg("asse")[2]
            local costP = ybtzVoApi:getEnergyPInfo()
            local ownNum = ybtzVoApi:getEnergy()
            if ownNum < costPNum then -- 数量
                G_showTipsDialog(getlocal("ac_gpsj_lb8", {costP.name}))
            else
                self:joinHandler()
            end
            do return end
        end
        if self.targetData.landType ~= G_landType_acYlc_t3 and armyGatherVoApi:checkPowerEnough(G_landType_infoStation_t3) == false then
            do return end
        end
        self:joinHandler()
    end
    local attackItem=GetButtonItem6("newUI_btn1.png",attackHandler,getlocal("newguide3_join"),G_getLS(20,16))
    attackItem:setPosition(G_VisibleSizeWidth/2,G_is5x(-90,-75))

    local btnMenu=CCMenu:createWithItem(attackItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority((-(self.layerNum-1)*20-4))
    contentBg:addChild(btnMenu,3)

    if self.targetData.landType == G_landType_acYlc_t3 then
    elseif self.targetData.landType == G_landType_YbtzMonster then
        local costPNum = ybtzVoApi:getCfg("asse")[2]
        local costP = ybtzVoApi:getEnergyPInfo()
        local ownNum = ybtzVoApi:getEnergy()
        local iconSize = 40
        local propSp = G_addItem(contentBg,self.layerNum,ccp(attackItem:getPositionX()-50, attackItem:getPositionY()+attackItem:getContentSize().height/2+25),iconSize,costP,{isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=3})
        local propNumLb = G_addLb(contentBg, ccp(propSp:getPositionX()+iconSize+5,propSp:getPositionY()), getlocal("ac_redbagback_lb3", {ownNum, costPNum}), 20, {anchorCcp=ccp(0,0.5), childNum=3})
    else
        local propSp = armyGatherVoApi:getPowerSp()
        propSp:setAnchorPoint(ccp(0,0.5))
        propSp:setPosition(attackItem:getPositionX()-50, attackItem:getPositionY()+attackItem:getContentSize().height/2+25)
        contentBg:addChild(propSp,3)

        local propNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{armyGatherVoApi:getPowerCurNum(), armyGatherVoApi:getGatherCostPower(G_landType_infoStation_t3)}),G_t5)
        propNumLb:setAnchorPoint(ccp(0,0.5))
        propNumLb:setPosition(propSp:getPositionX()+propSp:getContentSize().width+5,propSp:getPositionY())
        contentBg:addChild(propNumLb)
    end

    local troopTimeLb = GetTTFLabelWrap(getlocal("costTime2",{GetTimeStrForFleetSlot(armyGatherVoApi:getTroopNeedTime(self.targetData.landType))}),G_t5,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    troopTimeLb:setAnchorPoint(ccp(0.5,1))
    troopTimeLb:setPosition(G_VisibleSizeWidth/2, attackItem:getPositionY()-attackItem:getContentSize().height/2- G_is5x(15,5) )
    contentBg:addChild(troopTimeLb)
end

function armyGatherSetTroopsDialog:attackHandler(callback)
    local isEable=true
    -- 舰队为空的数量
    local num=0;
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
        self:close()
    end
    local fleetInfo=tankVoApi:getTanksTbByType(self.troopType)
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.troopType)
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local equipSkillStr=redEquipVoApi:getTmpEquipSkill()
    local aitroops
    if AITroopsFleetVoApi:isHaveAITroops() then
        local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        aitroops = AITroopsFleetVoApi:getBindFleetAITroopsList(aiTb, fleetInfo, self.troopType)
    end

    local function atkHandler()
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        if equipId2 ~= -1 then
            local targetid
            if self.targetData.infoStation.xy then
                targetid = {self.targetData.infoStation.xy[1], self.targetData.infoStation.xy[2]}
            else
                targetid = {self.targetData.x, self.targetData.y}
            end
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
            armyGatherVoApi:requestGatherCreate(setinfoHandler,targetid,self.selectText,self.targetData.infoStation.idx,fleetInfo,hero,equipId2,planePos,equipSkillStr,aitroops,heroList,self.targetData)
        end
    end
    atkHandler()
end

function armyGatherSetTroopsDialog:joinHandler()

    if armyGatherVoApi:checkCanCreateOrJoinGather(nil, nil,self.targetData.gatherTeamId) == false then
        do return end
    end

    local fleetInfo = {{},{},{},{},{},{}}
    local tmpTroop = self:getSelectFleet()
    local allIsZero = true
    for k, v in pairs(tmpTroop) do
        if v[1] and v[2] then
            fleetInfo[k][1] = tonumber(RemoveFirstChar(v[1]))
            fleetInfo[k][2] = v[2]
            if v[2] > 0 then
                allIsZero = false
            end
        end
    end

    if allIsZero == true then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyGather_setTroopPrompt"),28)
        do return end
    end
    
    local function joinCallBack()
        self:close()
    end
    armyGatherVoApi:requestGatherJoin(joinCallBack,fleetInfo,self.targetData.gatherTeamId,self.targetData)
end

function armyGatherSetTroopsDialog:getTargetFleetKey(idx)
    return self.targetData.troops[idx][1]
end

function armyGatherSetTroopsDialog:getTargetFleetNum(idx)
    return self.targetData.troops[idx][2]
end

function armyGatherSetTroopsDialog:addFleetSelectNum(idx, num)
    if self.fleetSelectTb == nil then
        self.fleetSelectTb = {}
    end
    local fleetKey = self:getTargetFleetKey(idx)
    if self.fleetSelectTb[fleetKey] then
        self.fleetSelectTb[fleetKey] = self.fleetSelectTb[fleetKey] + num
    else
        self.fleetSelectTb[fleetKey] = num
    end
end

function armyGatherSetTroopsDialog:getLeftNumByKey(fleetKey)
    local fleetId = tonumber(RemoveFirstChar(fleetKey))
    local selectNum = 0
    if self.fleetSelectTb and self.fleetSelectTb[fleetKey] then
        selectNum = self.fleetSelectTb[fleetKey]
    end
    local hasNum = 0
    if self.canUseFleetTb and self.canUseFleetTb[fleetId] and self.canUseFleetTb[fleetId][1] then
        hasNum = self.canUseFleetTb[fleetId][1]
    end
    hasNum = hasNum - selectNum
    if hasNum < 0 then
        hasNum = 0
    end
    return hasNum
end

function armyGatherSetTroopsDialog:getMaxNum(idx)
    local troopNum = armyGatherVoApi:getTeamTroopMaxNum() - self:getTargetFleetNum(idx)
    -- print("getMaxNum 111",troopNum)
    troopNum = math.min(troopNum, playerVoApi:getTotalTroops(self.troopType,true,2)) -- 2为集结增加带兵量标识
    -- print("getMaxNum 222",troopNum)
    local fleetId = tonumber(RemoveFirstChar(self:getTargetFleetKey(idx)))
    local hasNum = self:getLeftNumByKey(self:getTargetFleetKey(idx))
    -- print("getMaxNum 33333",fleetId,hasNum)
    return math.min(troopNum, hasNum)
end

function armyGatherSetTroopsDialog:refreshSliderMaxValue(idx,num)
    if self.sliderTb then
        for k, v in pairs(self.sliderTb) do
            if k ~= idx and self:getTargetFleetKey(k) == self:getTargetFleetKey(idx) then
                if v:getValue() <= num then
                    v:setMaximumValue(num)
                    if self.selectNumLb[k] then
                        self.selectMaxNumTb[k] = num
                        -- getlocal("armyGather_troopLimit",{math.floor(v:getValue()), num})
                        self.selectNumLb[k]:setString(math.floor(v:getValue()))
                    end
                end
            end
        end
    end
end

function armyGatherSetTroopsDialog:refreshFleetSelectNum(idx,num)
    if self.selectNumLb and self.selectNumLb[idx] then
        local tmp = self.selectNumTb[idx]
        self.selectNumTb[idx] = num
        if tmp == nil then
            self:addFleetSelectNum(idx, num)
        else
            self:addFleetSelectNum(idx, num-tmp)
        end
        -- getlocal("armyGather_troopLimit",{num, self.selectMaxNumTb[idx]})
        self.selectNumLb[idx]:setString(num)
    end
end

function armyGatherSetTroopsDialog:initSlider(cell,idx,x,y)
    local slider
    local function sliderTouch(handler,object)
        if slider then
            local num = math.floor(slider:getValue())
            if self.selectNumTb[idx] ~= num then
                self:refreshFleetSelectNum(idx, num)
                self:refreshSliderMaxValue(idx,self:getMaxNum(idx))
            end
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-2)
    slider:setIsSallow(true)
    slider:setMinimumValue(0)
    -- self.slider=slider

    local maxNum=self:getMaxNum(idx)
    local sy=y

    local moveX = x+40
    slider:setMaximumValue(maxNum)
    slider:setPosition(ccp(142.5+moveX,sy))
    slider:setTag(99)
    cell:addChild(slider,2)
    if self.sliderTb == nil then
        self.sliderTb = {}
    end
    self.sliderTb[idx] = slider
  
    local function touchAdd()
        slider:setValue(slider:getValue()+1)
    end

    local function touchMinus()
        if slider:getValue()-1>=0 then
            slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(slider:getPositionX()+slider:getContentSize().width/2+40,sy))
    cell:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-3)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(ccp(slider:getPositionX()-slider:getContentSize().width/2-40,sy))
    cell:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-3)

    slider:setValue(0)

    local function toMaxHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if slider then
            slider:setValue(self:getMaxNum(idx))
        end
    end
    local toMaxItem=GetButtonItem6("newUI_btn1.png",toMaxHandler,getlocal("prop_use_max_num"),G_getLS(20,16))
    toMaxItem:setAnchorPoint(ccp(1,0.5))
    toMaxItem:setPosition(cell:getContentSize().width-15,G_is5x(sy,sy-3))
    toMaxItem:setScale(120/toMaxItem:getContentSize().width)

    local btnMenu=CCMenu:createWithItem(toMaxItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority((-(self.layerNum-1)*20-3))
    cell:addChild(btnMenu,3)
end

function armyGatherSetTroopsDialog:getSelectFleet()
    local tb = {}
    if self.selectNumTb then
        for k, v in pairs(self.selectNumTb) do
            if v > 0 then
                local tmp = {}
                tmp[1] = self:getTargetFleetKey(k)
                tmp[2] = v
                table.insert(tb, tmp)
            else
                table.insert(tb, {})
            end
        end
    end
    return tb
end

function armyGatherSetTroopsDialog:dispose()
    armyGatherVoApi:setGahterTroopFlag(nil)
    tankVoApi:clearTanksTbByType(self.troopType)
    heroVoApi:clearTroops()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    G_rp("public/armyGather/armyGatherImage")
end

