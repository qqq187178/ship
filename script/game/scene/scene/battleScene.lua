
battleScene = {
    UIContainer,
    container,
    
    battleBgLayer, --战斗背景
    shellLayer, --子弹层
    bulletLayer,
    tankLayer, --舰队层
    bombLayer, --爆炸效果层
    traceLayer, --痕迹层
    weatherLayer, --天气
    paoTaLayer, -- 海域战争炮塔动画层
    airshipLayer, -- 飞艇
    mechaLayer, -- 机甲
    planeLayer, -- 大飞机
    
    topLayer, --UI下一层，静止层
    allT1 = {}, -- 右方
    allT2 = {}, -- 左方
    tickIndex = 1,
    leftPlayerSp,
    rightPlayerSp,
    VSp, --字母V
    SSp, --字母S
    scheIndex,
    battleData,
    hhLb, --显示回合文本框
    hhSp, --回合原件
    playerData, --战斗玩家信息
    hhNum = 1, --回合数
    lFireIndex = 1, --右边边开炮的坦克索引
    rFireIndex = 1, --左边开炮的坦克索引
    nextFire = 0, --下一次开火的是哪边的坦克  1:右边 2:左边
    fireIndex, --开火索引（用于检索后台返回的数据）
    fireIndexTotal, --开火索引总数
    startFire = false,
    fireTimer, --战斗开火计时器
    isBattleEnd = false,
    battleReward,
    battleAcReward,
    battlePaused = false,
    isBattleing = false,
    zwTickIndex = 0,
    zwTreeTb = {4, 2, 3, 1},
    isAttacker,
    isReport, --是否是战报回放
    isFuben, --是否是军团副本
    isWin, --是否胜利(攻击者)
    
    isShakeing = false,
    ShakeStTime = 0,
    fastTickIndex = 0,
    
    endBtnItem = nil, --跳过按钮
    endBtnItemMenu = nil,
    
    resultStar = 1,
    serverWarType = nil,
    serverWarTeam = nil,
    heroSpTb = {},
    heroData = nil,
    isShowHero = false,
    firstValue1 = 1000,
    firstValue2 = 1000,
    is10074Skill = false, --10074 坦克技能专用
    is10094Skill = false, --10094 坦克技能专用
    spcSkill = nil, --特殊技能，为了异性科技加的
    bfSkill, --开战前的BUF
    bfSkilledTb = {}, --已使用过的 开战前的BUF
    otherWeatherType = nil,
    OceanTb = nil, --天气系统
    
    warSpeed = 1, --战斗播放速度
    enterBattleScene = false, --当前是否进入了战场
    fTickIndex = 0,
    
    speedIcon = nil, --战斗播放速度图标
    speedMul = nil,
    
    chapterReward = nil, --第一次通过章节的奖励
    
    getEgg = nil, --得到的彩蛋（复活节彩蛋大搜寻活动使用的）
    
    zOrder = nil,
    
    isAddFuSheBo = nil, --是否添加辐射波
    superEquipData = nil, --超级装备信息
    isNewBufShow = true,
    
    battleType = nil, --战斗类型，是哪个战斗场景,1:区域战,2:超级武器关卡战斗,3:超级武器抢夺碎片,4:平台战战报,5:军事演习,6:群雄争霸,7:异星武器护航,8:异星武器掠夺,9:异星武器探索,10:夺海奇兵,12:抵抗叛军
    rebel = nil, --叛军数据
    alienBattleData = nil, -- 异星数据
    closeResultPanelHandler = nil, --关闭结算面板回调函数
    ecId = nil, --装备探索id
    
    initialData = nil, -- 初始化数据，用于重播战斗（2017版战斗结算）
    isReplay = false, -- 是否为重播战斗（2017版战斗结算）
    shamRankChange = 0, -- 排名变化（2017版战斗结算）
    
    isAddPaoTa = nil, -- 是否添加炮塔动画
    
    fjFireIndex = 0, --飞机开火索引
    fjFireIndexTotal = 0, --飞机开火索引总数
    fjNextFire = 0, --下一次开火的是哪边的飞机  1:左边 2:右边
    fjIsFire = false,
    allPlane = {}, --第7战斗位：左右两架飞机
    firstData = {}, --原始数据，用于战斗回放
    fjSkillCd = nil, -- 飞机技能cd
    fjWaitForFly = nil, -- 等待大飞机攻击
    
    tenderData = nil, -- 补给舰数据
    tenderInfoSmallDialog = nil, -- 补给品信息小面板
    tenderBuffTb = nil, -- 补给舰buff数据
    
    demage = nil, --徽章活动副本加的key，战斗伤害比
    
    allAI1 = {}, --ai部队1 tb
    allAI2 = {}, --ai部队2 tb
    aiFireIndex, --ai开火索引（用于检索后台返回的数据）
    aiFireIndexTotal,
    aiIsBlank = {}, --攻击类型的ai部队的空击表
    waitForAiTime = 0, -- 等待AI播放

    maxRoundNum = 40, -- 战报顶上显示的最大回合数
    bsUtils=nil,
    airShipS7={-1, -1}, -- 飞艇s7技能的护盾初始层数

    dockRefitDataIdx = {["EK"]=1, ["EP"]=1}, -- 船坞改造厂 反伤技能数据索引
    loadDockRefitImageFlag = false, -- 是否加载了船坞技能特效
    loadShipFormationImageFlag = false, -- 是否加载了舰队编制技能特效
    loadPoseidonImageFlag = false, -- 是否加载了海神雕像技能特效
}

-- 初始化超时空补给品的图标
function battleScene:initTenderSp()
    if base.tenderSwitch ~= 1 then
        do return end
    end
    if self.tenderData == nil then
        do return end
    end
    for k, v in pairs(self.tenderData) do
        if v.key then
            local propBuffCfg = tenderVoApi:getPropCfg(v.key)
            local function touchTender(p1, p2, p3)
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                if self.isBattleEnd == true then
                    do return end
                end
                if self.tenderInfoSmallDialog ~= nil and self.tenderInfoSmallDialog.dialogLayer then
                    self.tenderInfoSmallDialog.dialogLayer:removeFromParentAndCleanup(true)
                    self.tenderInfoSmallDialog = nil
                end
                local function closeCallBack()
                    self.tenderInfoSmallDialog = nil
                end
                self.tenderInfoSmallDialog = tenderVoApi:showTenderBattleInfoSmallDialog(20, v, closeCallBack)
            end
            local iconSp = LuaCCSprite:createWithSpriteFrameName(propBuffCfg.icon, touchTender)
            iconSp:setTag(k)
            iconSp:setTouchPriority(-281)
            iconSp:setScale(50 / iconSp:getContentSize().height)
            if k == 1 then
                iconSp:setAnchorPoint(ccp(1, 1))
                iconSp:setPosition(self.leftPlayerSp:getContentSize().width - 50, -35)
                self.leftPlayerSp:addChild(iconSp, 1)
            else
                iconSp:setAnchorPoint(ccp(0, 1))
                iconSp:setPosition(50, -35)
                self.rightPlayerSp:addChild(iconSp, 1)
            end
        end
    end
end

function battleScene:initHeroSp()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")
    --对方
    for k, v in pairs(self.allT1) do
        if self.heroData ~= nil and self.heroData[1] ~= nil and self.heroData[1][k] ~= nil and self.heroData[1][k] ~= "" then
            local heroVo = Split(self.heroData[1][k], "-")
            local adjutants = heroAdjutantVoApi:decodeAdjutant(self.heroData[1][k])
            local heroSp=heroVoApi:getHeroIcon(heroVo[1],heroVo[3],nil,nil,nil,nil,nil,{adjutants=adjutants})
            table.insert(self.heroSpTb, heroSp)
            heroSp:setScale(0.3)
            heroSp:setAnchorPoint(ccp(0.5, 0))
            -- if k==1 or k==2 or k==3 then
            --    heroSp:setPosition(ccp(v.sprite:getContentSize().width/2-50,v.sprite:getContentSize().height-5))
            -- else
            --    heroSp:setPosition(ccp(v.sprite:getContentSize().width/2-20,v.sprite:getContentSize().height-5))
            -- end
            heroSp:setPosition(ccp(v.sprite:getContentSize().width / 2 + 10, v.sprite:getContentSize().height / 2 + 30))
            v.sprite:addChild(heroSp)
            heroSp:setVisible(false)
        end
    end
    --乙方
    for k, v in pairs(self.allT2) do
        if self.heroData ~= nil and self.heroData[2] ~= nil and self.heroData[2][k] ~= nil and self.heroData[2][k] ~= "" then
            local heroVo = Split(self.heroData[2][k], "-")
            local adjutants = heroAdjutantVoApi:decodeAdjutant(self.heroData[2][k])
            local heroSp=heroVoApi:getHeroIcon(heroVo[1],heroVo[3],nil,nil,nil,nil,nil,{adjutants=adjutants})
            table.insert(self.heroSpTb, heroSp)
            heroSp:setScale(0.3)
            heroSp:setAnchorPoint(ccp(0.5, 0))
            -- heroSp:setPosition(ccp(v.sprite:getContentSize().width/2,v.sprite:getContentSize().height))
            heroSp:setPosition(ccp(v.sprite:getContentSize().width / 2 + 10, v.sprite:getContentSize().height / 2 + 30))
            v.sprite:addChild(heroSp)
            heroSp:setVisible(false)
            
        end
    end
    
    local function showInfo()
        if self.isShowHero == false then
            for k, v in pairs(self.heroSpTb) do
                v:setVisible(true)
            end
            self.isShowHero = true
        else
            for k, v in pairs(self.heroSpTb) do
                v:setVisible(false)
            end
            self.isShowHero = false
        end
        for k, v in pairs(self.allT1) do
            if v.bufShowMask then
                v.bufShowMask:setVisible(false)
            end
        end
        for k, v in pairs(self.allT2) do
            if v.bufShowMask then
                v.bufShowMask:setVisible(false)
            end
        end
        self.isNewBufShow = false
        
    end
    local infoItem = GetButtonItem("heroBtn1.png", "heroBtn2.png", "heroBtn1.png", showInfo, 11, nil, nil)
    infoItem:setAnchorPoint(ccp(0, 0))
    local infoBtn = CCMenu:createWithItem(infoItem);
    infoBtn:setAnchorPoint(ccp(0, 0))
    infoBtn:setPosition(ccp(20, self.container:getContentSize().height - 180))
    infoBtn:setTouchPriority(-281);
    self.UIContainer:addChild(infoBtn, 3);
    if self.battleType == G_killRace_battleType then
        infoItem:setVisible(false)
    end
    
    local fSp1 = CCSprite:createWithSpriteFrameName("positiveHead.png")
    fSp1:setPosition(ccp(120, 60))
    self.leftPlayerSp:addChild(fSp1)
    fSp1:setScale(0.7)
    
    local fSp2 = CCSprite:createWithSpriteFrameName("positiveHead.png")
    fSp2:setPosition(ccp(self.rightPlayerSp:getContentSize().width - 120, 60))
    self.rightPlayerSp:addChild(fSp2)
    fSp2:setScale(0.7)
    
    local leftPlayerLb1 = GetTTFLabel(self.firstValue2, G_t11)
    leftPlayerLb1:setAnchorPoint(ccp(0, 0.5))
    leftPlayerLb1:setPosition(ccp(fSp1:getContentSize().width + 3, fSp1:getContentSize().height / 2))
    fSp1:addChild(leftPlayerLb1)
    -- leftPlayerLb1:setColor(G_ColorYellow)
    
    local leftPlayerLb2 = GetTTFLabel(self.firstValue1, G_t11)
    leftPlayerLb2:setAnchorPoint(ccp(1, 0.5))
    leftPlayerLb2:setPosition(ccp(-3, fSp2:getContentSize().height / 2))
    fSp2:addChild(leftPlayerLb2)
    
end

function battleScene:init()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/new_image_ocean.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ship/tankRestraint.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBoat/boatBuffSkill.plist")
    -- 异星武器无敌技能展示
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienWeapon/aw_battle_skillImage.plist")
    -- 精英战舰技能
    if base.eliteShipSwitch==1 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/eliteShip/eliteShipBattleImage.plist")
    end
    --新版战斗图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage3.plist")
    -- 飞机战斗图片
    if self.fjTb then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/plane/battleImage/battlesPlaneCommon.plist")
    end

    -- 超级装备相关技能
    if base.superEquipSwitch == 1 then
        G_ap("public/superEquip/superEquip_battleSkillImages")
    end

    -- 飞艇战斗图集
    if self.initialData and self.initialData.data.report.d.asreport then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airshipBattleImages.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airshipBattleImages1.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airshipBattleImages2.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airshipBattleImages3.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airshipBattleImages4.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airshipBattleImages5.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/plane/battleImage/battlesPlaneCommon.plist")
    end

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/aiTroops/aiTroops_ship_new2.plist")

    if self.initialData and self.initialData.data.report.d.dtEquip then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/domainTech/domainTechBattleImage.plist")
    end

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/dormitory/dormitorySkillImage.plist")

    if base.armyUniformSwitch == 1 then
        spriteController:addPlist("public/armyUniform/armyUniformImage4.plist")
        spriteController:addTexture("public/armyUniform/armyUniformImage4.pvr.ccz")
    end

    if self.initialData and self.initialData.data and self.initialData.data.islandType == G_landType_YbtzMonster then
        G_ap("public/ybtz/ybtzBattleImages1")
    end

    G_ap("boatImage/pressedPkg/otherBattleSkillImg")
    G_ap("boatImage/pressedPkg/otherBattleSkillImg2")
    G_ap("boatImage/pressedPkg/otherBattleSkillImg3")
    G_ap("public/warStatue/coordinationEff2")
    G_ap("public/alienMonster/alienMonsterEffImage1")

    local size = G_VisibleSize
    self.enterBattleScene = true

    -- 欧米伽小队战报最大回合数要读配置
    if self.initialData.data.islandType == G_landType_omegaTeam then
        self.maxRoundNum = omegaTeamVoApi:getOmegaTeamCfg("bTurn")
    else
        self.maxRoundNum = 40
    end
    
    self.container = CCLayer:create()
    self.UIContainer = CCLayer:create()
    self.UIContainer:setTouchEnabled(true)
    self.UIContainer:setBSwallowsTouches(true) --屏蔽底层响应
    if self.zOrder and self.zOrder > 7 then
        self.UIContainer:setTouchPriority(-(self.zOrder - 1) * 20 - 1)
    else
        self.UIContainer:setTouchPriority(-120)
    end
    self.UIContainer:setContentSize(G_VisibleSize)
    
    self.leftPlayerSp = CCSprite:createWithSpriteFrameName("VS_leftInfo.png")
    self.rightPlayerSp = CCSprite:createWithSpriteFrameName("VS_rightInfo.png")
    -- self.rightPlayerSp:setFlipX(true)
    
    self.leftPlayerSp:setAnchorPoint(ccp(0, 0))
    self.rightPlayerSp:setAnchorPoint(ccp(0, 0))
    
    --战斗双方信息显示
    local leftPName, rightPName
    local nameHeight = 70
    if platCfg.platUseUIWindow[G_curPlatName()] ~= nil and platCfg.platUseUIWindow[G_curPlatName()] == 2 then
        nameHeight = 65
    end
    
    -- 联合军演
    local lType=self.initialData.data.islandType
    if lType == 10 then
        local leftInfoData = self.initialData.data.attacker
        local rightInfoData = self.initialData.data.defender
        if self.initialData.isAttacker == true then
            leftPName = leftInfoData.name
            rightPName = unionDrillVoApi:getNpcName("n"..rightInfoData.id, rightInfoData.name)
        else
            leftPName = unionDrillVoApi:getNpcName("n"..leftInfoData.id, leftInfoData.name)
            rightPName = rightInfoData.name
        end
    elseif lType == G_landType_alienMoster then -- 异星怪兽战斗
        leftPName = self.initialData.data.attacker.name
        rightPName = alienMonsterVoApi:getMonsterNameStr_new(self.initialData.data)
    elseif lType == G_landType_omegaTeam then -- 欧米伽小队
        leftPName = self.initialData.data.attacker.name
        rightPName = omegaTeamVoApi:getOmegaTeamName()
    elseif lType==G_landType_infoStation_t1 or lType==G_landType_infoStation_t2 or lType==G_landType_infoStation_t3 or lType==G_landType_infoStation_t4 then
        leftPName = self.initialData.data.attacker.name
        rightPName = infoStationVoApi:getMapNpcName(lType)
    elseif lType==G_landType_acYlc_t1 or lType==G_landType_acYlc_t2 or lType==G_landType_acYlc_t3 then
        leftPName = self.initialData.data.attacker.name
        rightPName = acYlcVoApi:getMapNpcName(lType)
    else
        if self.playerData[2][1] == 8 and self.anneal then
            leftPName = G_getIslandName(self.playerData[2][1], nil, self.anneal.Lv)
        elseif tonumber(self.playerData[2][1]) == nil or tonumber(self.playerData[2][1]) > 7 then
            leftPName = self.playerData[2][1]
            if tonumber(leftPName) ~= nil then
                leftPName = arenaVoApi:getNpcNameById(tonumber(leftPName))
            end
        else
            if self.alienBattleData then
                leftPName = getlocal("alienMines_island_name_"..self.playerData[2][1])
            else
                if self.playerData[2][1] == 7 then
                    local rebelLv, rebelID = 1, 1
                    if self.rebel then
                        rebelLv, rebelID = self.rebel.rebelLv or 1, self.rebel.rebelID or 1
                    end
                    leftPName = G_getIslandName(self.playerData[2][1], nil, rebelLv, rebelID, false)
                else
                    leftPName = getlocal("world_island_"..self.playerData[2][1])
                end
            end
        end
        
        if self.playerData[1][1] == 8 and self.anneal then
            rightPName = G_getIslandName(self.playerData[1][1], nil, self.anneal.Lv)
        elseif tonumber(self.playerData[1][1]) == nil or tonumber(self.playerData[1][1]) > 7 then
            rightPName = self.playerData[1][1]
            if tonumber(rightPName) ~= nil then
                rightPName = arenaVoApi:getNpcNameById(tonumber(rightPName))
            end
        else
            if self.alienBattleData then
                rightPName = getlocal("alienMines_island_name_"..self.playerData[1][1])
            else
                if self.playerData[1][1] == 7 then
                    local rebelLv, rebelID = 1, 1
                    if self.rebel then
                        rebelLv, rebelID = self.rebel.rebelLv or 1, self.rebel.rebelID or 1
                    end
                    rightPName = G_getIslandName(self.playerData[1][1], nil, rebelLv, rebelID, false)
                else
                    rightPName = getlocal("world_island_"..self.playerData[1][1])
                end
            end
        end
        
        if self.playerUid1 ~= nil and self.playerUid1 == 0 then
            rightPName = getlocal(rightPName)
        end
        if self.playerUid2 ~= nil and self.playerUid2 == 0 then
            leftPName = getlocal(leftPName)
        end
        -- 区域战npc昵称
        if self.battleType == 1 then
            if tonumber(self.playerData[1][1]) == -1 then
                rightPName = getlocal("local_war_npc_name")
            end
            if tonumber(self.playerData[2][1]) == -1 then
                leftPName = getlocal("local_war_npc_name")
            end
        elseif self.battleType == 5 then
            if tonumber(self.playerData[1][1]) then
                rightPName = arenaVoApi:getNpcNameById(tonumber(self.playerData[1][1]))
            end
        elseif self.battleType == 6 then
            if tonumber(self.playerData[1][1]) == -1 then
                rightPName = getlocal("local_war_npc_name")
            elseif tonumber(self.playerData[1][1]) == 0 then
                rightPName = getlocal("serverWarLocal_npc_boss")
            end
            if tonumber(self.playerData[2][1]) == -1 then
                leftPName = getlocal("local_war_npc_name")
            elseif tonumber(self.playerData[2][1]) == 0 then
                leftPName = getlocal("serverWarLocal_npc_boss")
            end
        elseif self.battleType == 8 then
            -- 被攻击方的名字处理一下，如果是机器人的话，需要显示机器人名字
            if self.playerData[1][1] then
                rightPName = alienWeaponTradeVoApi:getRobotNameStr(self.playerData[1][1])
            end
        elseif lType == G_FIGHT_TYPE_ETJTB then -- 欧米伽小队
            rightPName =getlocal("ac_etjtb_enemy_name")
        elseif self.battleType == 9 then -- 异星武器  神秘海域
            rightPName = getlocal("alienWeapon_explore_boss_name")
        elseif self.battleType == G_killRace_battleType or self.battleType == G_FIGHT_TYPE_tradeWar_pRob then
            rightPName = alienWeaponTradeVoApi:getRobotNameStr(self.playerData[1][1])
        elseif self.battleType == G_warDirector_battleType then
            rightPName = getlocal("warDirect_challengeNpcName")
        elseif self.battleType == G_troopType_peakArena2 then
            rightPName = peakArenaVoApi:getChallengerName(self.playerData[1][1])
        elseif self.battleType == G_FIGHT_TYPE_crossDrill1 then
            leftPName = crossDrillVoApi:formatRobotName(self.playerData[2][1])
            rightPName = crossDrillVoApi:formatRobotName(self.playerData[1][1])
        elseif self.battleType == G_defenceEnemy_battleType then -- 抵抗叛军
            rightPName = defenceEnemyVoApi:getRebelTypeStr(self.playerData[1][1])
        elseif self.battleType == G_RescueOperation_battleType then
            local lbstr = "ac_yjxd_boss_name_"..acYjxdVoApi:getCileiType()
            rightPName = getlocal(lbstr)
        elseif self.battleType == G_FIGHT_TYPE_LLDJ then
          if self.playerData[1][1] then
            if acLldjVoApi then
              rightPName = acLldjVoApi:getPlayerNameStr(self.playerData[1][1])
            end
          end
        elseif self.battleType == G_FIGHT_TYPE_ServerSea1 then
            rightPName, self.initialData.piaoLeiFlag = serverSeaWarTeamVoApi:getBattleEnemyName(self.playerData[1][1])
        elseif self.battleType == G_FIGHT_TYPE_kingBattle1 then
            rightPName, self.initialData.piaoLeiFlag = kingBattleVoApi:getBattleEnemyName(self.playerData[1][1])
        elseif self.battleType == G_FIGHT_TYPE_YLBD_M then -- 银龙部队
            rightPName =getlocal("ac_ylbd_lb_rewardTitle1")
        elseif self.battleType == G_FIGHT_TYPE_blueCave then -- 海底蓝洞
            rightPName = getlocal("blueCave_battleNpcName")
        elseif self.initialData.data.islandType == G_landType_YbtzMonster then
            rightPName = getlocal("ybtz_lb_mName")
        end
    end
    
    local leftPlayerLb = GetTTFLabel(leftPName, G_t19)
    leftPlayerLb:setAnchorPoint(ccp(0.5, 1))
    leftPlayerLb:setPosition(ccp(180, 40))
    self.leftPlayerSp:addChild(leftPlayerLb)
    local rightPlayerLb = GetTTFLabel(rightPName, G_t21)
    rightPlayerLb:setAnchorPoint(ccp(0.5, 1))
    rightPlayerLb:setPosition(self.rightPlayerSp:getContentSize().width - 160, 40)
    self.rightPlayerSp:addChild(rightPlayerLb)
    
    local leftPlayerLvLb = GetTTFLabel(G_LV()..self.playerData[2][2], G_t11)
    leftPlayerLvLb:setAnchorPoint(ccp(0, 1))
    leftPlayerLvLb:setPosition(ccp(20, nameHeight))
    self.leftPlayerSp:addChild(leftPlayerLvLb)
    -- leftPlayerLvLb:setColor(G_ColorYellow)
    local rightPlayerLvLb = GetTTFLabel(G_LV()..self.playerData[1][2], G_t11)
    rightPlayerLvLb:setAnchorPoint(ccp(1, 1))
    rightPlayerLvLb:setPosition(self.rightPlayerSp:getContentSize().width - 20, nameHeight)
    self.rightPlayerSp:addChild(rightPlayerLvLb)
    
    self.leftPlayerSp:setPosition(ccp(-self.leftPlayerSp:getContentSize().width, size.height / 2))
    self.rightPlayerSp:setPosition(ccp(size.width, size.height / 2))
    
    --
    self.UIContainer:addChild(self.leftPlayerSp, 10)
    self.UIContainer:addChild(self.rightPlayerSp, 10)
    self.container:setTouchEnabled(true)
    self.container:setBSwallowsTouches(true) --屏蔽底层响应
    if self.zOrder and self.zOrder > 7 then
        self.container:setTouchPriority(-(self.zOrder - 1) * 20 - 1)
    else
        self.container:setTouchPriority(-120)
    end
    self.container:setContentSize(G_VisibleSize)
    
    self.battleBgLayer = CCLayer:create()
    self.traceLayer = CCLayer:create()
    self.tankLayer = CCLayer:create()
    self.shellLayer = CCLayer:create()
    self.bombLayer = CCLayer:create()
    self.topLayer = CCLayer:create()
    self.bulletLayer = CCLayer:create()
    self.weatherLayer = CCLayer:create()
    self.paoTaLayer = CCLayer:create()
    self.airshipLayer = CCLayer:create()
    self.piaoLeiLayer = CCLayer:create()
    self.mechaLayer = CCLayer:create()
    self.planeLayer = CCLayer:create()
    
    if self.OceanTb == nil then
        self.OceanTb = {1, 1, 2}
    end
    
    self:addOceanWeather()
    
    self.container:addChild(self.bulletLayer, 3) -- 鱼雷子弹层,3
    self.container:addChild(self.traceLayer, 4) -- 痕迹层,4
    self.container:addChild(self.tankLayer, 5) -- 坦克层,5
    self.container:addChild(self.mechaLayer, 6) -- 机甲
    self.container:addChild(self.planeLayer, 9) -- 大飞机
    self.container:addChild(self.airshipLayer, 9) -- 飞艇
    self.container:addChild(self.shellLayer, 15) -- 子弹层6
    self.container:addChild(self.bombLayer, 15) -- 爆炸效果层7
    self.container:addChild(self.paoTaLayer, 19) -- 炮塔动画层
    self.container:addChild(self.piaoLeiLayer, 19) -- 漂雷动画层
    self.container:addChild(self.weatherLayer, 20) -- 天气层8

    self.bsUtils=battleSceneUtils:new(self)
    
    self.topLayer:setAnchorPoint(ccp(0, 0))
    self.container:addChild(self.topLayer, 16)
    if self.zOrder then
        sceneGame:addChild(self.container, self.zOrder)
        sceneGame:addChild(self.UIContainer, self.zOrder + 1)
    else
        sceneGame:addChild(self.container, 5)
        sceneGame:addChild(self.UIContainer, 6)
    end
    
    --隐藏面板
    storyScene:setHide(false)
    if storyScene.checkPointDialog[1] ~= nil then
        storyScene.checkPointDialog[1]:setHide()
    end
    if allianceFubenScene then
        allianceFubenScene:setHide()
    end
    for k, v in pairs(base.commonDialogOpened_WeakTb) do
        if v and v.setDisplay then
            v:setDisplay(false) --隐藏所有commonDialog面板
        end
    end
    for k, v in pairs(G_SmallDialogDialogTb) do
        if v and v.setDisplay then
            v:setDisplay(false) --隐藏所有smallDialog面板
        end
    end
    
    -- 区域战地图
    if localWarMapScene then
        if localWarMapScene.setDisplay then
            localWarMapScene:setDisplay(false)
        end
    end
    
    --self:vsMoveAction() --VS 动画
    
    local function vsAction(...)
        --vs 动画
        self:showVSAction()
    end
    -- self.battleBgLayer:setScaleX(5)
    -- self.battleBgLayer:setScaleY(5)
    self.container:setScale(1.8)
    
    local ccfun = CCCallFunc:create(vsAction)
    local scaleto = CCScaleTo:create(1.5, 1, 1)
    local seq = CCSequence:createWithTwoActions(scaleto, ccfun)
    self.container:runAction(seq)
    
    -- self.tankLayer:setPosition(ccp(0,200))
    -- local moveto = CCMoveTo:create(1.5,ccp(0,0))
    -- self.tankLayer:runAction(moveto)
    
    local function showEndBtn()
        
        if self.isBattleEnd == false then
            self.endBtnItemMenu:setPosition(ccp(size.width - self.endBtnItem:getContentSize().width, 20))
        end
    end
    
    local function endFunc()
        SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
        PlayEffect(audioCfg.mouseClick)
        
        if self.isBattleEnd == false then
            if self.fireTimer ~= nil then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
            end
            self.isBattleEnd = true
            self:showResuil()
            if newGuidMgr:isNewGuiding() == true then
                self.endBtnItemMenu:setPosition(ccp(100000, 20))
                newGuidMgr:toNextStep()
            end
        end
        -- end
        --self:stopAction()
    end
    
    local btnTextSize = 30
    
    if G_getCurChoseLanguage() == "ru" then
        btnTextSize = 20
    end
    
    self.endBtnItem = GetButtonItem("skipPlaybtn.png", "skipPlaybtn.png", "skipPlaybtn.png", endFunc, nil, getlocal("skipPlay"), G_t8)
    self.endBtnItem:setPosition(0, 0)
    self.endBtnItem:setAnchorPoint(CCPointMake(0, 0))
    self.endBtnItemMenu = CCMenu:createWithItem(self.endBtnItem)
    
    if newGuidMgr:isNewGuiding() == true then
        self.endBtnItemMenu:setTouchPriority(-322)
    else
        self.endBtnItemMenu:setTouchPriority(-203)
    end
    
    self.endBtnItemMenu:setPosition(ccp(size.width - self.endBtnItem:getContentSize().width + 10000, 20))
    self.UIContainer:addChild(self.endBtnItemMenu, 15)
    
    if newGuidMgr:isNewGuiding() == false then
        local delayTime = 3 -- 动画延迟时间
        -- 如果为战报重放或者重播战斗则无延迟
        if self.isReport == true or self.isReplay == true then
            delayTime = 0
        end
        local ccdelay = CCDelayTime:create(delayTime)
        local ffunc = CCCallFuncN:create(showEndBtn)
        local fseq = CCSequence:createWithTwoActions(ccdelay, ffunc)
        self.UIContainer:runAction(fseq)
    end
    -- 如果为战报重放或者重播战斗则变更速度
    if self.isReport == true or self.isReplay == true or self.battleType == G_killRace_battleType then
        self:ChangeSpeed()
    else
        if self.warSpeed > 1 then
            self.warSpeed = 1
        end
    end
    
    self:initTenderSp()
end

function battleScene:ChangeSpeed()
    if self.speedMul ~= nil then
        self.speedMul:removeFromParentAndCleanup(true)
        self.speedMul = nil
    end
    if self.speedIcon ~= nil then
        self.speedIcon:removeFromParentAndCleanup(true)
        self.speedIcon = nil
    end
    local settingsValue = CCUserDefault:sharedUserDefault():getStringForKey("battleSpeed")
    if settingsValue ~= nil and settingsValue ~= "" then
        self.warSpeed = tonumber(settingsValue)
    end
    local function Change(...)
        if self.speedIcon then
            
            if self.speedMul ~= nil then
                self.speedMul:removeFromParentAndCleanup(true)
                self.speedMul = nil
            end
            
            self.speedMul = CCSprite:createWithSpriteFrameName("battleSpeed_"..self.warSpeed..".png")
            self.speedMul:setPosition(self.speedIcon:getContentSize().width / 2 + 10, self.speedIcon:getContentSize().height)
            self.speedIcon:addChild(self.speedMul)
        end
    end
    local function click(...)
        self.warSpeed = (self.warSpeed == 1 and 2 or 1)
        Change()
        
        CCUserDefault:sharedUserDefault():setStringForKey("battleSpeed", self.warSpeed)
        CCUserDefault:sharedUserDefault():flush()
    end
    self.speedIcon = LuaCCSprite:createWithSpriteFrameName("battleSpeed_Icon.png", click)
    self.speedIcon:setAnchorPoint(ccp(0, 0))
    self.speedIcon:setTouchPriority(-203)
    self.speedIcon:setPosition(10, 10)
    self.UIContainer:addChild(self.speedIcon, 5)
    Change()
    
end

function battleScene:addOceanWeather()
    
    if self.OceanTb then
        self:addOceanSp()
        if self.OceanTb[2] then
            self:addWeather(self.OceanTb[2])
        end
        if self.OceanTb[3] then
            self:addBattleLand(self.OceanTb[3])
        end
    end
end

function battleScene:addWeather(wtype)
    -- wtype=2
    if wtype == nil then
        do return end
    end
    if wtype then
        if wtype == 1 then
            do return end
        elseif wtype == 2 then --下雨加闪电礁石
            self:addWeatherByType(1)
            self:addOtherWeatherByType(1)
        elseif wtype == 3 then --下雪
            self:addWeatherByType(2)
        elseif wtype == 4 then--飘云
            self:addOtherWeatherByType(2)
        end
    end
end

function battleScene:addOceanSp()
    local oceanid = 1
    if self.OceanTb and self.OceanTb[1] ~= nil then
        oceanid = self.OceanTb[1]
    end
    if oceanid == 1 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        
        self.battleBgLayer = CCSprite:createWithSpriteFrameName("Ocean_1.jpg")
        
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        
        local dustArr = CCArray:create()
        for kk = 1, 6 do
            local nameStr = "Ocean_"..kk..".jpg"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            dustArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(dustArr)
        animation:setDelayPerUnit(0.08)
        local animate = CCAnimate:create(animation)
        local repeatForever = CCRepeatForever:create(animate)
        self.battleBgLayer:setScaleY(G_VisibleSize.height / 512)
        self.battleBgLayer:setScaleX(G_VisibleSize.width / 288)
        self.battleBgLayer:setAnchorPoint(ccp(0, 0))
        self.battleBgLayer:setPosition(ccp(0, 0))
        self.battleBgLayer:runAction(repeatForever)
        -- self.battleBgLayer:setOpacity(225)
        self.battleBgLayer:setAnchorPoint(ccp(0.5, 0.5))
        self.battleBgLayer:setPosition(G_VisibleSize.width / 2, G_VisibleSize.height / 2)
        self.container:addChild(self.battleBgLayer, 2)
    end
end
function battleScene:addWeatherByType(wtype)
    if wtype == 1 then -- 下雨
        local particleS = CCParticleSystemQuad:create("boatImage/rain.plist")
        particleS.positionType = kCCPositionTypeFree
        particleS:setAnchorPoint(ccp(0.5, 0.5))
        particleS:setPosition(ccp(G_VisibleSize.width / 2, G_VisibleSize.height))
        self.weatherLayer:addChild(particleS, 11)
        
        local particleS = CCParticleSystemQuad:create("boatImage/Raindrop.plist")
        particleS.positionType = kCCPositionTypeFree
        particleS:setPosition(ccp(G_VisibleSize.width / 2, G_VisibleSize.height))
        self.weatherLayer:addChild(particleS, 11)
    elseif wtype == 2 then --下雪
        local particleS = CCParticleSystemQuad:create("boatImage/Snow.plist")
        particleS.positionType = kCCPositionTypeFree
        particleS:setAnchorPoint(ccp(0.5, 0.5))
        particleS:setPosition(ccp(G_VisibleSize.width / 2, G_VisibleSize.height))
        self.weatherLayer:addChild(particleS, 11)
        -- particleS:setSpeed(1000)
    end
end
function battleScene:addOtherWeatherByType(wtype)
    if wtype == nil then
        do return end
    else
        self.otherWeatherType = wtype
    end
    if self.otherWeatherType then
        if self.otherWeatherType == 1 then -- 闪电
            if self.tickIndex % (60 * 15) == 0 then
                if self.LightningSp ~= nil then
                    self.LightningSp:stopAllActions()
                    self.LightningSp:removeFromParentAndCleanup(true)
                    self.LightningSp = nil
                end
                if self.whiteLightSp ~= nil then
                    self.whiteLightSp:stopAllActions()
                    self.whiteLightSp:removeFromParentAndCleanup(true)
                    self.whiteLightSp = nil
                end
                PlayEffect(audioCfg.lightningMusic)
                self.LightningSp = CCSprite:createWithSpriteFrameName("Lightning_1.png")
                self.LightningSp:setPosition(0, G_VisibleSize.height)
                local function removeLightSP()
                    if self.LightningSp ~= nil then
                        self.LightningSp:stopAllActions()
                        self.LightningSp:removeFromParentAndCleanup(true)
                        self.LightningSp = nil
                    end
                    if self.whiteLightSp ~= nil then
                        self.whiteLightSp:stopAllActions()
                        self.whiteLightSp:removeFromParentAndCleanup(true)
                        self.whiteLightSp = nil
                    end
                    local function removeLightSP1()
                        
                        if self.LightningSp ~= nil then
                            self.LightningSp:stopAllActions()
                            self.LightningSp:removeFromParentAndCleanup(true)
                            self.LightningSp = nil
                        end
                    end
                    
                    local function whiteLightSPReMove(...)
                        if self.whiteLightSp ~= nil then
                            self.whiteLightSp:stopAllActions()
                            self.whiteLightSp:removeFromParentAndCleanup(true)
                            self.whiteLightSp = nil
                        end
                    end
                    
                    self.whiteLightSp = CCSprite:createWithSpriteFrameName("WhiteLightning.png")
                    self.whiteLightSp:setScaleX(G_VisibleSize.width / self.whiteLightSp:getContentSize().width)
                    self.whiteLightSp:setScaleY(G_VisibleSize.height / self.whiteLightSp:getContentSize().height)
                    self.whiteLightSp:setPosition(G_VisibleSize.width / 2, G_VisibleSize.height / 2)
                    self.weatherLayer:addChild(self.whiteLightSp, 12)
                    
                    PlayEffect(audioCfg.lightningMusic)
                    self.LightningSp = CCSprite:createWithSpriteFrameName("Lightning_2.png")
                    self.LightningSp:setPosition(0, G_VisibleSize.height)
                    self.LightningSp:setAnchorPoint(ccp(0, 1))
                    self.weatherLayer:addChild(self.LightningSp, 13)
                    -- local lightDelay = CCDelayTime:create(0.5)
                    self.LightningSp:setOpacity(0)
                    local fadeto = CCFadeTo:create(0.1, 200)
                    local fadeOut = CCFadeTo:create(0.1, 0)
                    local lightRemoveFun = CCCallFunc:create(removeLightSP1)
                    local arr = CCArray:create()
                    -- arr:addObject(lightDelay)
                    arr:addObject(fadeto)
                    arr:addObject(fadeOut)
                    arr:addObject(lightRemoveFun)
                    local seq = CCSequence:create(arr)
                    self.LightningSp:runAction(seq)
                    
                    local whiteLightArr = CCArray:create()
                    local whitelightFun = CCCallFunc:create(whiteLightSPReMove)
                    self.whiteLightSp:setOpacity(0)
                    local fadeto1 = CCFadeTo:create(0.1, 100)
                    local fadeOut1 = CCFadeTo:create(0.1, 0)
                    whiteLightArr:addObject(fadeto1)
                    whiteLightArr:addObject(fadeOut1)
                    whiteLightArr:addObject(lightRemoveFun)
                    local seq = CCSequence:create(whiteLightArr)
                    self.whiteLightSp:runAction(seq)
                    
                end
                
                local function whiteLightSPReMove(...)
                    if self.whiteLightSp ~= nil then
                        self.whiteLightSp:removeFromParentAndCleanup(true)
                        self.whiteLightSp = nil
                    end
                end
                self.whiteLightSp = CCSprite:createWithSpriteFrameName("WhiteLightning.png")
                self.whiteLightSp:setScaleX(G_VisibleSize.width / self.whiteLightSp:getContentSize().width)
                self.whiteLightSp:setScaleY(G_VisibleSize.height / self.whiteLightSp:getContentSize().height)
                self.whiteLightSp:setPosition(G_VisibleSize.width / 2, G_VisibleSize.height / 2)
                self.weatherLayer:addChild(self.whiteLightSp, 12)
                
                self.LightningSp:setAnchorPoint(ccp(0, 1))
                self.weatherLayer:addChild(self.LightningSp, 13)
                -- local lightDelay = CCDelayTime:create(0.05)
                self.LightningSp:setOpacity(0)
                local fadeto = CCFadeTo:create(0.1, 200)
                local fadeOut = CCFadeTo:create(0.1, 0)
                local lightRemoveFun = CCCallFunc:create(removeLightSP)
                local arr = CCArray:create()
                
                -- arr:addObject(lightDelay)
                arr:addObject(fadeto)
                arr:addObject(fadeOut)
                arr:addObject(lightRemoveFun)
                local seq = CCSequence:create(arr)
                self.LightningSp:runAction(seq)
                
                local whiteLightArr = CCArray:create()
                local whitelightFun = CCCallFunc:create(whiteLightSPReMove)
                self.whiteLightSp:setOpacity(0)
                local fadeto1 = CCFadeTo:create(0.1, 100)
                local fadeOut1 = CCFadeTo:create(0.1, 0)
                whiteLightArr:addObject(fadeto1)
                whiteLightArr:addObject(fadeOut1)
                whiteLightArr:addObject(lightRemoveFun)
                local seq = CCSequence:create(whiteLightArr)
                self.whiteLightSp:runAction(seq)
            end
        elseif self.otherWeatherType == 2 then -- 飘云
            if self.cloudsTb == nil then
                self.cloudsTb = {}
                for i = 1, 6 do
                    local cloudsSp = CCSprite:createWithSpriteFrameName("clouds_"..i..".png")
                    cloudsSp:setPosition(G_VisibleSize.width / i, G_VisibleSize.height / (6 - i + 1))
                    self.weatherLayer:addChild(cloudsSp, 10)
                    table.insert(self.cloudsTb, cloudsSp)
                end
            else
                if self.tickIndex % 100 == 0 then
                    for k, v in pairs(self.cloudsTb) do
                        if v then
                            v:setPosition(v:getPositionX() + 1, v:getPositionY() + 1)
                        end
                    end
                end
            end
        elseif self.otherWeatherType == 3 then --飞鸟
        end
    end
end

function battleScene:addBattleLand(landtype)--战斗地形
    --1:无 2：山石 3：礁石 4：冰山
    if landtype == nil then
        do return end
    end
    if landtype == 1 then
        
    elseif landtype == 2 then
        
        local mountSP1 = CCSprite:createWithSpriteFrameName("mount_1.png")
        mountSP1:setAnchorPoint(ccp(0, 1))
        mountSP1:setPosition(0, self.battleBgLayer:getContentSize().height)
        self.battleBgLayer:addChild(mountSP1, 10)
        mountSP1:setScale(0.5)
        
        local mountSP2 = CCSprite:createWithSpriteFrameName("mount_2.png")
        mountSP2:setAnchorPoint(ccp(1, 0))
        mountSP2:setPosition(self.battleBgLayer:getContentSize().width + 35, 15)
        self.battleBgLayer:addChild(mountSP2, 10)
        mountSP2:setScale(0.5)
        
    elseif landtype == 3 then--礁石
        local rockSP1 = CCSprite:createWithSpriteFrameName("rock_1.png")
        rockSP1:setAnchorPoint(ccp(0, 1))
        rockSP1:setPosition(0, self.battleBgLayer:getContentSize().height)
        self.battleBgLayer:addChild(rockSP1, 10)
        rockSP1:setScale(0.5)
        
        local rockSP2 = CCSprite:createWithSpriteFrameName("rock_2.png")
        rockSP2:setAnchorPoint(ccp(1, 0))
        rockSP2:setPosition(self.battleBgLayer:getContentSize().width + 35, 15)
        self.battleBgLayer:addChild(rockSP2, 10)
        rockSP2:setScale(0.5)
        
    elseif landtype == 2 then --冰山
        local iceSP1 = CCSprite:createWithSpriteFrameName("Ice_1.png")
        iceSP1:setAnchorPoint(ccp(0, 1))
        iceSP1:setPosition(0, self.battleBgLayer:getContentSize().height)
        self.battleBgLayer:addChild(iceSP1, 10)
        iceSP1:setScale(0.5)
        local iceSP2 = CCSprite:createWithSpriteFrameName("Ice_2.png")
        iceSP2:setAnchorPoint(ccp(1, 0))
        iceSP2:setPosition(self.battleBgLayer:getContentSize().width + 35, 15)
        self.battleBgLayer:addChild(iceSP2, 10)
        iceSP2:setScale(0.5)
    end
end
--初始化后台返回的战斗数据
function battleScene:initData(data, zOrder, closeResultPanelHandler)
    self.canTick=true
    -- 保存初始化数据，用于重播战斗
    self.initialData = data
    -- 是否为重播战斗
    if data.isReplay then
        self.isReplay = data.isReplay
    end
    -- 排名变化
    if data.shamRankChange then
        self.shamRankChange = data.shamRankChange
    end
    
    if closeResultPanelHandler then
        self.closeResultPanelHandler = closeResultPanelHandler
    end

    -- if dockRefitVoApi:checkOpen() then
        G_ap("public/dockRefit/dockRefitBattleEffectImage")
        self.loadDockRefitImageFlag = true
    -- end

    --舰队编制技能图集
    -- if shipFormationVoApi:isOpen2() then
        G_ap("public/shipFormation/shipFormationBattleEffect")
        self.loadShipFormationImageFlag = true
    -- end

    --海神雕像
    -- if poseidonVoApi:isOpen2() then
        G_ap("public/poseidon/poseidonBattleEffect")
        self.loadPoseidonImageFlag = true
    -- end

    self.isBattleing = true
    --[[
    ]]
    --local retTb={}
    --local t1={[1]={1,10},[2]={1,10},[3]={1,10},[4]={1,20},[5]={1,20},[6]={1,20}}
    --local t2={[1]={1,10},[2]={1,20},[3]={1,10},[4]={1,20},[5]={1,10},[6]={1,20}}
    --数据顺序  p {右边}，{左边}   d:{{第一炮扣血量-剩余坦克数量,第二炮扣血量-剩余坦克数量,....},{第一炮扣血量-剩余坦克数量,第二炮扣血量-剩余坦克数量,....}} 双方有多少个坦克开过炮就有多少条数据记录,如果此次攻击被攻击坦克数量没有减少可以不返回”剩余坦克数量,“（即 --剩余坦克数量）
    --[[
     retTb={p={{"帝国舰队",3,0},{"坦克英雄",16,1}},t={t1,t2},d={{"23-5-1"},{"21-6"},{"0"},{"23-0"},{"23-1"},{"23-5"},{"23-5"},{"23-0"},{"23-5"},{"23-5"},{"23-0"},{"23-5"},{"23-5"},{"23-5"},{"23-0"},{"23-5"},{"23-5"},{"23-0"},{"23-5"},{"23-0"},{"23-0"},{"23-5"},{"23-5"},{"23-5"},{"25-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"}},r={"1002-3","1104-5"}}
     ]]
    retTb = {p = {{"帝国舰队", 3, 0}, {"战舰英雄", 16, 1}}, t = {t1, t2}, d = {{"23-5-1", "23-5-1", "23-5-1"}, {"21-6", "21-6", "21-6"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}, {"23-5-1", "23-5-1", "23-5-1"}}, r = {"1002-3", "1104-5"}}
    
    if zOrder then
        self.zOrder = zOrder
    end
    self.getEgg = data.data.egg or nil
    --retTb=data
    --是否是军团副本
    self.isFuben = data.isFuben
    if self.isFuben == nil then
        self.isFuben = false
    end

    if data.displayFlag ~= nil  then
        self.displayFlag = data.displayFlag
    end
    --是否是战报回放
    self.isReport = data.isReport
    if self.isReport == nil then
        self.isReport = false
    end
    self.isAttacker = data.isAttacker
    if self.isAttacker == nil then
        self.isAttacker = true
    end
    self.serverWarTeam = data.serverWarTeam
    self.serverWarType = data.serverWarType
    self.alienBattleData = data.alienBattleData
    self.demage = data.data.report.demage
    self.isWin = data.data.report.w
    self.fw = data.data.report.fw
    self.curLv = base:getCurChallengeId()
    base:setCurChallengeId(nil)
    self.battleData = data.data.report.d.d or data.data.report.d
    self.spcSkill = data.data.report.d.ab
    self.bfSkill = G_clone(data.data.report.d.bfs) --开战前的BUF（特效显示等等）

    self.bfpSkill = G_clone(data.data.report.d.bfp) -- 海神雕像的buff 战前播放
    
    self.fjfdTb = data.data.report.d.fd -- 飞机战斗数据
    self.planeShellsNumTb = data.data.report.d.pn or {}--飞机能量点数最大值（5以上的能量值 = 飞机 + 飞机技能）
    
    ------专门用于开发阶段，调试，测试 使用，--------------------------------------
    -- self.fjfdTb = {}
    -- local noInitFjData = data.data.report.d.fd or {} -- 飞机战斗数据
    -- print("SizeOfTable(noInitFjData)----fj--->",SizeOfTable(noInitFjData))
    -- local noInitfjDataIndex = 1
    -- for k,v in pairs(noInitFjData) do
    --     -- print("noInitFjData------v----------->",v)
    --     if type(v) =="string" and string.sub(v,1,3) =="#--" then
    --       -- table.remove(noInitFjData,k)
    --       print("noInitfjDataIndex------>",noInitfjDataIndex)
    --       noInitfjDataIndex = noInitfjDataIndex + 1
    --     else
    --         table.insert(self.fjfdTb,v)
    --     end
    -- end
    -- print("SizeOfTable(noInitFjData)----fj-22222-->",SizeOfTable(noInitFjData))
    --------------------------------------------------------------------------
    
    self.fjFireIndexTotal = self.fjfdTb ~= nil and #self.fjfdTb or 0
    self.fjTb = data.data.report.d.fj--(用于飞机图片使用) ,{{"p3","1313"},{"p4","1313"}}:1313  ---飞机相关数据 用于转换出技能名称
    self.skillCD = {["be"] = 1, ["bf"] = 1}--技能动画延时的KEY和回合数[除非策划要求修改，否则该表内的数据不要动，只用作判断即可,判断后台是否传回要求取消延时效果的字段
    
    self.battleType = data.battleType
    
    self.playerData = data.data.report.p
    self.battleReward = data.data.report.r
    -- 获取第一次通过章节的奖励信息
    self.chapterReward = data.data.report.rr
    if checkPointVoApi and self.chapterReward then
        -- 存入
        checkPointVoApi:setPassChapterReward(self.chapterReward)
        checkPointVoApi:setIsPassedChapter(true)
    end
    
    ------------------------------- AI 部 队 ----------------------------------
    local aiInfo = data.data.report.d.aiinfo or {}
    
    local checkTb = {{}, {}}
    for k, v in pairs(aiInfo) do
        for k2, v2 in pairs(v) do
            -- print(k2)
            -- G_dayin(v2)
            if v2 and v2 ~= 0 and v2.sk then
                checkTb[k][v2.aiid] = v2.sk[2]
            end
        end
    end
    self.aiTb = {}--{{"a9","a5","a5","a5","a5","a5"},{"a6",}}--(ai部队图片使用) {{"2","1"},{"4","2"}} (数字0 占位)
    self.aiBufTb = {}--{ { {["ca"] = 2},{},{},{},{},{} } }--{}  --ai部队 给己方单体坦克释放buf或护盾 的 位置表
    self.aiAttHH = {}--各个攻击部队的攻击回合数
    if data.data.report.d.an then
        self.aiTb[1] = {}
        self.aiTb[2] = {}
        for i = 1, 6 do
            local aiId1 = (data.data.report.d.an[2]["p"..i] and type(data.data.report.d.an[2]["p"..i]) ~= "userdata") and data.data.report.d.an[2]["p"..i] or 0
            self.aiTb[1][i] = checkTb[2][aiId1] and checkTb[2][aiId1] > 0 and aiId1 or 0
            local aiId2 = (data.data.report.d.an[1]["p"..i] and type(data.data.report.d.an[1]["p"..i]) ~= "userdata") and data.data.report.d.an[1]["p"..i] or 0
            self.aiTb[2][i] = checkTb[1][aiId2] and checkTb[1][aiId2] > 0 and aiId2 or 0
        end
        
    end
    
    if data.data.report.d.ai then
        self.aiBufTb[1] = data.data.report.d.ai[2]
        self.aiBufTb[2] = data.data.report.d.ai[1]
    end
    
    self.aiSkillTb = {} --ai部队各部队技能详情----只应用己方部队buf或护盾特效，己方ai部队出现时一次性释放buf或护盾使用
    self.aiResNeedTipTb = {} --用于给ai部队技能资源加载使用
    if self.aiTb and SizeOfTable(self.aiTb) > 0 then
        local oriTb = {}
        if data.data.report.d.ah then
            oriTb[1] = data.data.report.d.ah[2]
            oriTb[2] = data.data.report.d.ah[1]
            for k, v in pairs(self.aiTb) do
                if oriTb[k] and SizeOfTable(oriTb) > 0 then
                    self.aiAttHH[k] = {}
                    for m, n in pairs(oriTb[k]) do
                        local attTb = Split(n, "-")
                        self.aiAttHH[k][tonumber(attTb[1])] = tonumber(attTb[2])
                    end
                end
            end
        end
        
        for k, v in pairs(self.aiTb) do
            if v then
                self.aiSkillTb[k] = {}
                for m, n in pairs(v) do
                    if n and n ~= 0 then
                        local aiVo = aiVo:new(n)
                        local skillCfg = aiVo.defSkillCfg
                        self.aiSkillTb[k][n] = {}
                        self.aiSkillTb[k][n][1] = skillCfg.sid--技能id
                        -- 1全体增加属性。2攻击技能 3随机一个单位获得护盾 4全体减伤 5如果该位置军舰是a加伤 6同5减伤
                        self.aiSkillTb[k][n][2] = skillCfg.skillType--技能type 1-6
                        if self.aiSkillTb[k][n][2] > 0 and self.aiResNeedTipTb[self.aiSkillTb[k][n][2]] == nil then--ai部队资源加载的 标识（目前就3种：1，2，3）
                            self.aiResNeedTipTb[self.aiSkillTb[k][n][2]] = true
                        end
                        
                        if self.aiSkillTb[k][n][2] == 3 then -- 盾 或 buf
                            if self.aiBufTb[k] and self.aiBufTb[k][m] and self.aiBufTb[k][m] ~= 0 then
                                self.aiSkillTb[k][n][3] = self.aiBufTb[k][m][1]["ce"]--放置被释放的坦克位置
                            end
                        end
                    end
                end
            end
        end
    end
    
    self.aiBattleData = data.data.report.d.ad or {}--{{"10000-100-1"}}
    
    self:addAiRes()
    ---------------------------------------------------------------------------
    
    local challengeData = data.data.challenge
    if challengeData then
        local sid--此次通关的关卡ID
        for k, v in pairs(challengeData) do
            if v then
                sid = (tonumber(k) or tonumber(RemoveFirstChar(k)))
            end
        end
        
        if sid and sid > 0 then
            local passFirst = data.data.report.fw
            if passFirst and passFirst == 1 then
                G_chapterLv()
                checkPointVoApi:setPassFirstChapter(sid)
                --某一关卡首次通关奖励
                local passReward = data.data.report.extra--"extra":{"am":{"m5":1}},
                if checkPointVoApi and passReward then
                    local accessory = data.data.report.accReward
                    if accessory then
                        accessoryVoApi:addNewData(accessory)
                    end
                    local amreward = data.data.report.amreward
                    if amreward then
                        for k, v in pairs(amreward) do
                            armorMatrixVoApi:addArmorInfoById(k, v)
                        end
                    end
                    --存入
                    checkPointVoApi:setPassReward(passReward)
                end
            end
        end
    end
    
    self.heroData = data.data.report.h
    self.superEquipData = data.data.report.se
    self.addResPathTb = {}
    
    if platCfg.platCfgNewWayAddTankImage then
        if armyGatherVoApi:checkIsGatherBoss(self.initialData) == false then
            for k, v in pairs(data.data.report.t[1]) do
                if v[1] then
                    local tid = tonumber(RemoveFirstChar(v[1]))
                    if not (tid == 99999 or tid == 99997) then
                        self:addRes(tid)
                    end
                end
            end
        end
        for k, v in pairs(data.data.report.t[2]) do
            if v[1] then
                local tid = tonumber(RemoveFirstChar(v[1]))
                self:addRes(tid)
            end
        end
    end
    
    if self.playerData[1][4] ~= nil then
        self.firstValue1 = self.playerData[1][4]
    end
    if self.playerData[2][4] ~= nil then
        self.firstValue2 = self.playerData[2][4]
    end
    if self.playerData[1][5] ~= nil then
        self.playerUid1 = self.playerData[1][5]
    end
    if self.playerData[2][5] ~= nil then
        self.playerUid2 = self.playerData[2][5]
    end
    if data.data.report.acaward then
        self.battleAcReward = data.data.report.acaward
    end
    if data.data.report.ocean then
        self.OceanTb = data.data.report.ocean
    end
    self.resultStar = data.data.report.star
    self.rebel = data.data.rebel --叛军数据
    if data.ecId then
        self.ecId = data.ecId
    end
    
    self.anneal = data.data.heroTrialData--名将试炼目标点
    
    if data.data.report.d.tender then
        self.tenderData = tenderVoApi:formatBattleTender(data.data.report.d.tender)
        if data.data.report.d.tds then
            -- 整理buff数据
            self.tenderBuffTb = tenderVoApi:formatBattleTenderBuff(data.data.report.d.tds)
        end
    end

    if armyGatherVoApi:checkIsGatherBoss(self.initialData) then
        armyGatherVoApi:addBossPlist()
    end
    
    self:startBattle(data.data.report.t[1], data.data.report.t[2], self.aiTb, self.aiSkillTb)

    
end

function battleScene:addRes(tid)
    
    local tid = GetTankOrderByTankId(tid)
    local str
    local str2
    if G_isPressedPkg() == true then
        str = "boatImage/pressedPkg/newBoat/boat"..tid.."Image.plist"
        str2 = "boatImage/pressedPkg/newBoat/boat"..tid.."Image.png"
    else
        str = "boatImage/boat/boat"..tid.."Image.plist"
        str2 = "boatImage/boat/boat"..tid.."Image.pvr.ccz"
        if tid == 3 or (tid >= 11 and tid <= 15) then
            str = "boatImage/newBoat/boat"..tid.."Image.plist"
            str2 = "boatImage/newBoat/boat"..tid.."Image.pvr.ccz"
        end
    end
    local tb = {str, str2}
    table.insert(self.addResPathTb, tb)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(str)
    
end

function battleScene:removeRes()
    if self.addResPathTb and SizeOfTable(self.addResPathTb) > 0 then
        for k, v in pairs(self.addResPathTb) do
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(v[1])
            if G_isPressedPkg() == false then
                CCTextureCache:sharedTextureCache():removeTextureForKey(v[2])
            end
        end
    end
    
    -- if base.AITroopsSwitch == 1 and self.aiTb and SizeOfTable(self.aiTb) > 0 then
        -- spriteController:removePlist("public/aiTroops/aiTroops_ship_new.plist")
        -- spriteController:removeTexture("public/aiTroops/aiTroops_ship_new.png")
        
        -- for k, v in pairs(self.aiResNeedTipTb) do
        --     if v then
        --         spriteController:removePlist("public/aiTroops/aiTroops_fightSkill"..k..".plist")
        --         spriteController:removeTexture("public/aiTroops/aiTroops_fightSkill"..k..".png")
        --     end
        -- end
    -- end
end

function battleScene:addAiRes()
    -- if base.AITroopsSwitch == 1 and self.aiTb and SizeOfTable(self.aiTb) > 0 then
        -- spriteController:addPlist("public/aiTroops/aiTroops_ship_new.plist")
        -- spriteController:addTexture("public/aiTroops/aiTroops_ship_new.png")
        
        for k, v in pairs(self.aiResNeedTipTb) do
            if v then
                spriteController:addPlist("public/aiTroops/aiTroops_fightSkill"..k..".plist")
                spriteController:addTexture("public/aiTroops/aiTroops_fightSkill"..k..".png")
            end
        end
    -- end
end

--派坦克出战 t1:右上角  t2:左下角   格式:{[1]={1,13},[3]={2,190},[4]={3,56}}  {[位置索引]={船类型编号1-20,船数量}}
function battleScene:startBattle(t1, t2, aiTb, aiSkillTb)
    self:init()
    -- local musicSetting=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_musicSetting")
    -- if musicSetting==2 and newGuidMgr:checkIfForBidPlayMusic() == false then
    if newGuidMgr:checkIfForBidPlayMusic() == false then
        StopBackGroundMusic()
        PlayBackGroundEffect(audioCfg.battleGround)
        -- SimpleAudioEngine:sharedEngine():setBackgroundMusicVolume(1)
        -- local function musiCallback( ... )
        --   PlayBackGroundEffect(audioCfg.battleGround2)
        --   CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.musicTimer)
        -- end
        
        -- self.musicTimer=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(musiCallback,4.36,false)
    end
    
    require "luascript/script/game/scene/tank/tank"
    require "luascript/script/game/scene/tank/aiTank"
    require "luascript/script/game/scene/tank/plane"

    local function addNullTank(k,area)
        local tankSp
        if armyGatherVoApi:checkIsGatherBoss(self.initialData) then
            require "luascript/script/game/scene/tank/tank4th"
            tankSp = tank4th:new("a99997", -1, k, 1, true, self, nil, self.initialData)
        else
            local tid = tonumber(RemoveFirstChar("a10001"))
            self:addRes(tid)
            tankSp = tank:new("a10001", 1, k, area, true, self)
        end
        return tankSp
    end

    for k = 6, 1, -1 do
        local aiTankSp1 = nil--层级问题，所以需要ai部队跟坦克一起创建
        if t1[k] ~= nil and #t1[k] > 0 then
            if t1[k][2] > 0 then
                local tankSp
                if armyGatherVoApi:checkIsGatherBoss(self.initialData) then -- 将敌方的船展示成集结boss
                    require "luascript/script/game/scene/tank/tank4th"
                    tankSp = tank4th:new("a99997", t1[k][2], k, 1, false, self, nil, self.initialData)
                elseif self.battleType == G_FIGHT_TYPE_4TH then
                    require "luascript/script/game/scene/tank/tank4th"
                    tankSp = tank4th:new(t1[k][1], t1[k][2], k, 1, false, self, nil, self.initialData)
                else
                    tankSp = tank:new(t1[k][1], t1[k][2], k, 1, false, self, nil, self.initialData)
                end
                self.allT1[k] = tankSp
            else
                self.allT1[k] = addNullTank(k,1)
            end
        else
            self.allT1[k] = addNullTank(k,1)
        end
        ------------------------- aiTank -------------------------防守方 【2】
        if aiTb and aiTb[1] and aiTb[1][k] and aiTb[1][k] ~= 0 then
            aiTankSp1 = aiTank:new(aiTb[1][k], k, 1, false, self, nil, aiSkillTb[1][aiTb[1][k]])
        end
        self.allAI1[k] = aiTankSp1
    end
    
    for k = 1, 6 do
        local aiTankSp2 = nil
        if t2[k] ~= nil and #t2[k] > 0 then
            if t2[k][2] > 0 then
                local tankSp
                if self.battleType == G_FIGHT_TYPE_4TH then
                    require "luascript/script/game/scene/tank/tank4th"
                    tankSp = tank4th:new(t2[k][1], t2[k][2], k, 2, false, self, nil, self.initialData)
                else
                    tankSp = tank:new(t2[k][1], t2[k][2], k, 2, false, self, nil, self.initialData)
                end
                self.allT2[k] = tankSp
            else
                self.allT2[k] = addNullTank(k,2)
            end
        else
            self.allT2[k] = addNullTank(k,2)
        end
        ------------------------- aiTank -------------------------攻击方 【1】
        if aiTb and aiTb[2] and aiTb[2][k] and aiTb[2][k] ~= 0 then
            aiTankSp2 = aiTank:new(aiTb[2][k], k, 2, false, self, nil, aiSkillTb[2][aiTb[2][k]])
        end
        self.allAI2[k] = aiTankSp2
        ----------------------------------------------------------
    end
    if base.heroSwitch == 1 then
        self:initHeroSp()
    end
    
    -----上面是tank 下面是plane
    if base.plane == 1 and self.fjTb and SizeOfTable(self.fjTb) > 0 then
        for i = 1, 2 do
            local fjPoint = 3 - i
            if self.fjTb[i] and #self.fjTb[i] > 0 then
                local planeSp = plane:new(self.fjTb[i][1], i, fjPoint, self.fjTb[i][2], false, self, nil, self.planeShellsNumTb[i])
                self.allPlane[fjPoint] = planeSp
            end
        end
    end
end

function battleScene:showVSAction()
    local size = G_VisibleSize
    
    local function reSetRight()
        if self.UIContainer == nil then
            do return end
        end
        self.rightPlayerSp:stopAllActions()
        
        self.BadgeSp = CCSprite:createWithSpriteFrameName("BadgeSp.png")
        self.BadgeSp:setAnchorPoint(ccp(0.5, 0))
        self.BadgeSp:setPosition(size.width / 2, size.height / 2)
        self.UIContainer:addChild(self.BadgeSp, 14)
        
        self:vsMoveAction()
    end
    local rightFunc = CCCallFuncN:create(reSetRight);
    local rightMoveTo = CCMoveTo:create(0.2 / self.warSpeed, ccp(size.width - self.rightPlayerSp:getContentSize().width - 3, size.height / 2))
    local rightseq = CCSequence:createWithTwoActions(rightMoveTo, rightFunc)
    self.rightPlayerSp:runAction(rightseq)
    
    local function reSetLeft()
        self.leftPlayerSp:stopAllActions()
    end
    local leftFunc = CCCallFuncN:create(reSetLeft);
    local leftMoveTo = CCMoveTo:create(0.2 / self.warSpeed, ccp(3, size.height / 2))
    local leftseq = CCSequence:createWithTwoActions(leftMoveTo, leftFunc)
    self.leftPlayerSp:runAction(leftseq)
    
    --PlayEffect(audioCfg.battle_VS)
end

function battleScene:vsMoveAction()
    
    --VS动画
    local size = G_VisibleSize
    self.VSp = CCSprite:createWithSpriteFrameName("V.png")
    self.SSp = CCSprite:createWithSpriteFrameName("S.png")
    self.VSp:setAnchorPoint(ccp(0.5, 0))
    self.SSp:setAnchorPoint(ccp(0.5, 0))
    self.VSp:setPosition(ccp(-self.VSp:getContentSize().width / 2, size.height))
    self.SSp:setPosition(ccp(size.width + self.VSp:getContentSize().width / 2, 0))
    local VaimPos = ccp(size.width / 2 - self.VSp:getContentSize().width / 2 + 5, size.height / 2)
    local SaimPos = ccp(size.width / 2 + self.SSp:getContentSize().width / 2 - 5, size.height / 2)
    local function reSetV()
        --vs碰撞动画
        if self.UIContainer == nil then
            do return end
        end
        local pzFrameName = "vs1.png" --碰撞动画
        local vsPzSp = CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr = CCArray:create()
        for kk = 1, 10 do
            local nameStr = "vs"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.05 / self.warSpeed)
        local animate = CCAnimate:create(animation)
        vsPzSp:setAnchorPoint(ccp(0.5, 0.5))
        vsPzSp:setPosition(ccp(size.width / 2, size.height / 2))
        self.UIContainer:addChild(vsPzSp, 20)
        vsPzSp:setScale(5)
        local function removePzSp()
            vsPzSp:removeFromParentAndCleanup(true)
        end
        local animEnd = CCCallFuncN:create(removePzSp)
        local pzSeq = CCSequence:createWithTwoActions(animate, animEnd)
        vsPzSp:runAction(pzSeq)
    end
    local VFunc = CCCallFuncN:create(reSetV);
    local VMoveTo = CCMoveTo:create(0.3 / self.warSpeed, VaimPos)
    local Vseq = CCSequence:createWithTwoActions(VMoveTo, VFunc)
    self.VSp:runAction(Vseq)
    
    local function reSetS()
        self:moveToUp()
    end
    local SFunc = CCCallFuncN:create(reSetS);
    local SMoveTo = CCMoveTo:create(0.3 / self.warSpeed, SaimPos)
    local Sseq = CCSequence:createWithTwoActions(SMoveTo, SFunc)
    self.SSp:runAction(Sseq)
    self.UIContainer:addChild(self.VSp, 15)
    self.UIContainer:addChild(self.SSp, 15)
    -- PlayEffect(audioCfg.battle_VS)
end

function battleScene:moveToUp()
    local size = G_VisibleSize
    local function vMoveEnd(...)
        if self.VSp then
            self.VSp:stopAllActions()
        end
    end
    local vFunc = CCCallFuncN:create(vMoveEnd);
    local delay = CCDelayTime:create(0.5 / self.warSpeed)
    local vMvTo = CCMoveTo:create(0.3 / self.warSpeed, ccp(size.width / 2 - self.VSp:getContentSize().width / 2 + 5, size.height - 80))
    local vArray = CCArray:create()
    vArray:addObject(delay)
    vArray:addObject(vMvTo)
    vArray:addObject(vFunc)
    local upVSeq = CCSequence:create(vArray)
    self.VSp:runAction(upVSeq)
    
    local function sMoveEnd(...)
        if self.SSp then
            self.SSp:stopAllActions()
        end
    end
    local sFunc = CCCallFuncN:create(sMoveEnd);
    local sMvTo = CCMoveTo:create(0.3 / self.warSpeed, ccp(size.width / 2 + self.SSp:getContentSize().width / 2 - 5, size.height - 80))
    local sArray = CCArray:create()
    sArray:addObject(delay)
    sArray:addObject(sMvTo)
    sArray:addObject(sFunc)
    local upSSeq = CCSequence:create(sArray)
    self.SSp:runAction(upSSeq)
    
    local function leftMoveEnd(...)
        if self.leftPlayerSp then
            self.leftPlayerSp:stopAllActions()
        end
    end
    local leftFunc = CCCallFuncN:create(leftMoveEnd);
    local leftMvTo = CCMoveTo:create(0.3 / self.warSpeed, ccp(3, size.height - self.leftPlayerSp:getContentSize().height - 3))
    local leftArray = CCArray:create()
    leftArray:addObject(delay)
    leftArray:addObject(leftMvTo)
    leftArray:addObject(leftFunc)
    local upLeftSeq = CCSequence:create(leftArray)
    self.leftPlayerSp:runAction(upLeftSeq)
    
    local function RightMoveEnd(...)
        if self.rightPlayerSp then
            self.rightPlayerSp:stopAllActions()
        end
    end
    local rightFunc = CCCallFuncN:create(RightMoveEnd);
    local rightMvTo = CCMoveTo:create(0.3 / self.warSpeed, ccp(size.width - self.rightPlayerSp:getContentSize().width - 3, size.height - self.rightPlayerSp:getContentSize().height - 3))
    local rightArray = CCArray:create()
    rightArray:addObject(delay)
    rightArray:addObject(rightMvTo)
    rightArray:addObject(rightFunc)
    local upRightSeq = CCSequence:create(rightArray)
    self.rightPlayerSp:runAction(upRightSeq)
    
    local function BadgeSpMoveEnd(...)
        if self.BadgeSp then
            self.BadgeSp:stopAllActions()
            self:showHH()
            if base.superEquipSwitch == 1 and self.superEquipData ~= nil and SizeOfTable(self.superEquipData) == 2 and (self.superEquipData[1] ~= 0 or self.superEquipData[2] ~= 0) then
                self:showSuperEquipAc()
            else
                -- self.startFire = true 在 battleSceneUtils的这个方法里面有处理
                self.bsUtils:showStartEffList()
            end
        end
    end
    local BadgeSpFunc = CCCallFuncN:create(BadgeSpMoveEnd);
    local BadgeMvTo = CCMoveTo:create(0.3 / self.warSpeed, ccp(size.width / 2, size.height - 80))
    local BadgeSpArray = CCArray:create()
    BadgeSpArray:addObject(delay)
    BadgeSpArray:addObject(BadgeMvTo)
    BadgeSpArray:addObject(BadgeSpFunc)
    local upBadgeSpSeq = CCSequence:create(BadgeSpArray)
    self.BadgeSp:runAction(upBadgeSpSeq)
    
end

function battleScene:showHH() --显示回合
    local size = G_VisibleSize
    self.hhSp = CCSprite:createWithSpriteFrameName("VS_RoundBg.png")
    self.hhSp:setAnchorPoint(ccp(0.5, 0.5))
    self.hhSp:setPosition(ccp(size.width / 2, size.height - 91))
    self.UIContainer:addChild(self.hhSp, 20)
    --self.playerData=
    self.hhLb = GetTTFLabel(getlocal("battle_Count_withTwoParams", {self.hhNum, self.maxRoundNum}), G_t11)
    self.hhLb:setAnchorPoint(ccp(0.5, 0.5))
    self.hhLb:setPosition(ccp(self.hhSp:getContentSize().width / 2, self.hhSp:getContentSize().height / 2))
    self.hhSp:addChild(self.hhLb, 1)
    local pzFrameName = "VSacross1.png" --回合动画
    local vsPzSp = CCSprite:createWithSpriteFrameName(pzFrameName)
    local pzArr = CCArray:create()
    for kk = 1, 6 do
        local nameStr = "VSacross"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
    end
    local animation = CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.05 / self.warSpeed)
    local animate = CCAnimate:create(animation)
    vsPzSp:setAnchorPoint(ccp(0.5, 0.5))
    vsPzSp:setPosition(ccp(self.hhSp:getContentSize().width / 2, self.hhSp:getContentSize().height / 2))
    self.hhSp:addChild(vsPzSp, 3)
    vsPzSp:setScale(4)
    local function removePzSp()
        vsPzSp:removeFromParentAndCleanup(true)
    end
    local animEnd = CCCallFuncN:create(removePzSp)
    local pzSeq = CCSequence:createWithTwoActions(animate, animEnd)
    vsPzSp:runAction(pzSeq)
end

function battleScene:getPlayerName()
    -- 联合军演
    local lType=self.initialData.data.islandType
    if lType == 10 then
        local leftInfoData = self.initialData.data.attacker
        local rightInfoData = self.initialData.data.defender
        if self.initialData.isAttacker == true then
            leftPName = leftInfoData.name
            rightPName = unionDrillVoApi:getNpcName("n"..rightInfoData.id, rightInfoData.name)
        else
            leftPName = unionDrillVoApi:getNpcName("n"..leftInfoData.id, leftInfoData.name)
            rightPName = rightInfoData.name
        end
    elseif lType == G_landType_alienMoster then -- 异星怪兽战斗
        leftPName = self.initialData.data.attacker.name
        rightPName = alienMonsterVoApi:getMonsterNameStr_new(self.initialData.data)
    elseif lType == G_landType_omegaTeam then -- 欧米伽小队
        leftPName = self.initialData.data.attacker.name
        rightPName = omegaTeamVoApi:getOmegaTeamName()
    elseif lType==G_landType_infoStation_t1 or lType==G_landType_infoStation_t2 or lType==G_landType_infoStation_t3 or lType==G_landType_infoStation_t4 then
        leftPName = self.initialData.data.attacker.name
        rightPName = infoStationVoApi:getMapNpcName(lType)
    elseif lType==G_landType_acYlc_t1 or lType==G_landType_acYlc_t2 or lType==G_landType_acYlc_t3 then
        leftPName = self.initialData.data.attacker.name
        rightPName = acYlcVoApi:getMapNpcName(lType)
    else
        if self.playerData[2][1] == 8 and self.anneal then
            leftPName = G_getIslandName(self.playerData[2][1], nil, self.anneal.Lv)
        elseif tonumber(self.playerData[2][1]) == nil or tonumber(self.playerData[2][1]) > 7 then
            leftPName = self.playerData[2][1]
            if tonumber(leftPName) ~= nil then
                leftPName = arenaVoApi:getNpcNameById(tonumber(leftPName))
            end
        else
            if self.alienBattleData then
                leftPName = getlocal("alienMines_island_name_"..self.playerData[2][1])
            else
                if self.playerData[2][1] == 7 then
                    local rebelLv, rebelID = 1, 1
                    if self.rebel then
                        rebelLv, rebelID = self.rebel.rebelLv or 1, self.rebel.rebelID or 1
                    end
                    leftPName = G_getIslandName(self.playerData[2][1], nil, rebelLv, rebelID, false)
                else
                    leftPName = getlocal("world_island_"..self.playerData[2][1])
                end
            end
        end
        
        if self.playerData[1][1] == 8 and self.anneal then
            rightPName = G_getIslandName(self.playerData[1][1], nil, self.anneal.Lv)
        elseif tonumber(self.playerData[1][1]) == nil or tonumber(self.playerData[1][1]) > 7 then
            rightPName = self.playerData[1][1]
            if tonumber(rightPName) ~= nil then
                rightPName = arenaVoApi:getNpcNameById(tonumber(rightPName))
            end
        else
            if self.alienBattleData then
                rightPName = getlocal("alienMines_island_name_"..self.playerData[1][1])
            else
                if self.playerData[1][1] == 7 then
                    local rebelLv, rebelID = 1, 1
                    if self.rebel then
                        rebelLv, rebelID = self.rebel.rebelLv or 1, self.rebel.rebelID or 1
                    end
                    rightPName = G_getIslandName(self.playerData[1][1], nil, rebelLv, rebelID, false)
                else
                    rightPName = getlocal("world_island_"..self.playerData[1][1])
                end
            end
        end
        
        if self.playerUid1 ~= nil and self.playerUid1 == 0 then
            rightPName = getlocal(rightPName)
        end
        if self.playerUid2 ~= nil and self.playerUid2 == 0 then
            leftPName = getlocal(leftPName)
        end
        -- 区域战npc昵称
        if self.battleType == 1 then
            if tonumber(self.playerData[1][1]) == -1 then
                rightPName = getlocal("local_war_npc_name")
            end
            if tonumber(self.playerData[2][1]) == -1 then
                leftPName = getlocal("local_war_npc_name")
            end
        elseif self.battleType == 5 then
            if tonumber(self.playerData[1][1]) then
                rightPName = arenaVoApi:getNpcNameById(tonumber(self.playerData[1][1]))
            end
        elseif self.battleType == 6 then
            if tonumber(self.playerData[1][1]) == -1 then
                rightPName = getlocal("local_war_npc_name")
            elseif tonumber(self.playerData[1][1]) == 0 then
                rightPName = getlocal("serverWarLocal_npc_boss")
            end
            if tonumber(self.playerData[2][1]) == -1 then
                leftPName = getlocal("local_war_npc_name")
            elseif tonumber(self.playerData[2][1]) == 0 then
                leftPName = getlocal("serverWarLocal_npc_boss")
            end
        elseif self.battleType == 8 then
            -- 被攻击方的名字处理一下，如果是机器人的话，需要显示机器人名字
            if self.playerData[1][1] then
                rightPName = alienWeaponTradeVoApi:getRobotNameStr(self.playerData[1][1])
            end
        elseif lType == G_FIGHT_TYPE_ETJTB then -- 欧米伽小队
            rightPName =getlocal("ac_etjtb_enemy_name")
        elseif self.battleType == 9 then -- 异星武器  神秘海域
            rightPName = getlocal("alienWeapon_explore_boss_name")
        elseif self.battleType == G_killRace_battleType or self.battleType == G_FIGHT_TYPE_tradeWar_pRob then
            rightPName = alienWeaponTradeVoApi:getRobotNameStr(self.playerData[1][1])
        elseif self.battleType == G_warDirector_battleType then
            rightPName = getlocal("warDirect_challengeNpcName")
        elseif self.battleType == G_troopType_peakArena2 then
            rightPName = peakArenaVoApi:getChallengerName(self.playerData[1][1])
        elseif self.battleType == G_FIGHT_TYPE_crossDrill1 then
            leftPName = crossDrillVoApi:formatRobotName(self.playerData[2][1])
            rightPName = crossDrillVoApi:formatRobotName(self.playerData[1][1])
        elseif self.battleType == G_defenceEnemy_battleType then -- 抵抗叛军
            rightPName = defenceEnemyVoApi:getRebelTypeStr(self.playerData[1][1])
        elseif self.battleType == G_RescueOperation_battleType then
            local lbstr = "ac_yjxd_boss_name_"..acYjxdVoApi:getCileiType()
            rightPName = getlocal(lbstr)
        elseif self.battleType == G_FIGHT_TYPE_LLDJ then
          if self.playerData[1][1] then
            if acLldjVoApi then
              rightPName = acLldjVoApi:getPlayerNameStr(self.playerData[1][1])
            end
          end
        elseif self.battleType == G_FIGHT_TYPE_ServerSea1 then
            rightPName, self.initialData.piaoLeiFlag = serverSeaWarTeamVoApi:getBattleEnemyName(self.playerData[1][1])
        elseif self.battleType == G_FIGHT_TYPE_kingBattle1 then
            rightPName, self.initialData.piaoLeiFlag = kingBattleVoApi:getBattleEnemyName(self.playerData[1][1])
        elseif self.battleType == G_FIGHT_TYPE_YLBD_M then -- 银龙部队
            rightPName =getlocal("ac_ylbd_lb_rewardTitle1")
        elseif self.battleType == G_FIGHT_TYPE_blueCave then -- 海底蓝洞
            rightPName = getlocal("blueCave_battleNpcName")
        elseif self.initialData.data.islandType == G_landType_YbtzMonster then
            rightPName = getlocal("ybtz_lb_mName")
        end
    end
    return leftPName, rightPName
end

--播放装备动画
function battleScene:showSuperEquipAc()
    --战斗双方信息显示
    local leftPName, rightPName = self:getPlayerName()
    -- if tonumber(self.playerData[2][1]) == nil or tonumber(self.playerData[2][1]) > 7 then
    --     leftPName = self.playerData[2][1]
    --     if tonumber(leftPName) ~= nil then
    --         leftPName = arenaVoApi:getNpcNameById(tonumber(leftPName))
    --     end
    -- else
    --     if self.alienBattleData then
    --         leftPName = getlocal("alienMines_island_name_"..self.playerData[2][1])
    --     else
    --         if self.playerData[2][1] == 7 then
    --             local rebelLv, rebelID = 1, 1
    --             if self.rebel then
    --                 rebelLv, rebelID = self.rebel.rebelLv or 1, self.rebel.rebelID or 1
    --             end
    --             leftPName = G_getIslandName(self.playerData[2][1], nil, rebelLv, rebelID, false)
    --         else
    --             leftPName = getlocal("world_island_"..self.playerData[2][1])
    --         end
    --     end
    -- end
    -- if tonumber(self.playerData[1][1]) == nil or tonumber(self.playerData[1][1]) > 7 then
    --     rightPName = self.playerData[1][1]
    --     if tonumber(rightPName) ~= nil then
    --         rightPName = arenaVoApi:getNpcNameById(tonumber(rightPName))
    --     end
    -- else
    --     if self.alienBattleData then
    --         rightPName = getlocal("alienMines_island_name_"..self.playerData[1][1])
    --     else
    --         if self.playerData[1][1] == 7 then
    --             local rebelLv, rebelID = 1, 1
    --             if self.rebel then
    --                 rebelLv, rebelID = self.rebel.rebelLv or 1, self.rebel.rebelID or 1
    --             end
    --             rightPName = G_getIslandName(self.playerData[1][1], nil, rebelLv, rebelID, false)
    --         else
    --             rightPName = getlocal("world_island_"..self.playerData[1][1])
    --         end
    --     end
    -- end
    
    -- local nameHeight = 70
    -- if platCfg.platUseUIWindow[G_curPlatName()] ~= nil and platCfg.platUseUIWindow[G_curPlatName()] == 2 then
    --     nameHeight = 65
    -- end
    
    -- if self.playerUid1 ~= nil and self.playerUid1 == 0 then
    --     rightPName = getlocal(rightPName)
    -- end
    -- if self.playerUid2 ~= nil and self.playerUid2 == 0 then
    --     leftPName = getlocal(leftPName)
    -- end
    
    -- -- 区域战npc昵称
    -- if self.battleType == 1 then
    --     if tonumber(self.playerData[1][1]) == -1 then
    --         rightPName = getlocal("local_war_npc_name")
    --     end
    --     if tonumber(self.playerData[2][1]) == -1 then
    --         leftPName = getlocal("local_war_npc_name")
    --     end
    -- end
    
    local leftEquipId = self.superEquipData[2] ~= 0 and self.superEquipData[2] or nil
    local rightEquipId = self.superEquipData[1] ~= 0 and self.superEquipData[1] or nil
    
    local rect = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);
    local function cellClick(hd, fn, idx)
        
    end
    if leftEquipId ~= nil then
        local leftEquipKey
        local seArr = Split(leftEquipId, "-")
        local isMaster = false
        if seArr and SizeOfTable(seArr) > 1 then--装备大师"e901-e63_2-0-0-109-hp-dmg-accuracy-evade-crit-anticrit'
            isMaster = true
            leftEquipKey = seArr[1]
        else
            leftEquipKey = leftEquipId
        end
        if leftEquipKey == nil then
            do return end
        end
        
        local leftEquipCfg = superEquipVoApi:getEquipCfgById(leftEquipKey)
        if leftEquipCfg == nil then
            do return end
        else
            if leftEquipCfg.redKey then
                leftEquipKey = leftEquipCfg.redKey
            end
        end
        local leftPanel = CCSprite:createWithSpriteFrameName("superEquipBattle_bgBlue.png") --LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",capInSet,cellClick)--对话背景
        leftPanel:ignoreAnchorPointForPosition(false)
        leftPanel:setAnchorPoint(ccp(1, 0.5))
        leftPanel:setPosition(ccp(0, G_VisibleSizeHeight * 0.35))
        self.UIContainer:addChild(leftPanel)
        
        local leftPlayerLb = GetTTFLabel(leftPName, G_t4)
        leftPlayerLb:setAnchorPoint(ccp(0, 1))
        leftPlayerLb:setPosition(ccp(20, leftPanel:getContentSize().height - 10))
        leftPanel:addChild(leftPlayerLb)
        
        local gsize = 22
        if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
            gsize = 18
        end
        
        local attUp, strong, posTb, maxWashStrong
        if isMaster == true then
            attUp, strong, posTb, maxWashStrong = superEquipVoApi:getAttAndStrongAndSkillForReport(seArr)
        else
            attUp = leftEquipCfg.attUp
        end
        
        local leftEquipIcon
        if isMaster == true then
            leftEquipIcon = superEquipVoApi:getMasterIconByType(leftEquipKey, strong, maxWashStrong, posTb, 50)
        else
            leftEquipIcon = superEquipVoApi:getEquipIconNoBg(leftEquipKey, gsize)
        end
        
        leftEquipIcon:setAnchorPoint(ccp(0, 0))
        leftEquipIcon:setPosition(ccp(37, 35))
        leftPanel:addChild(leftEquipIcon)
        
        if attUp ~= nil then
            local startY = leftPanel:getContentSize().height - 80 -- 220- 10 - 50/2
            if isMaster == true then
                startY = startY + 10
            end
            local startX = 230
            local showAttup = superEquipVoApi:getEquipAttUpForShow(attUp or {})
            for k, v in pairs(showAttup) do
                
                local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..v[1]), G_t11)
                attNameLb:setAnchorPoint(ccp(0, 0))
                attNameLb:setPosition(ccp(startX, startY))
                leftPanel:addChild(attNameLb)
                
                self.attLbAdd = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1], v[2]), G_t13)
                self.attLbAdd:setAnchorPoint(ccp(0, 0))
                self.attLbAdd:setPosition(ccp(startX + attNameLb:getContentSize().width, startY))
                -- self.attLbAdd:setColor(G_ColorGreen)
                leftPanel:addChild(self.attLbAdd)
                startY = startY - 30
            end
        end
        local moveto = CCMoveTo:create(0.2 / self.warSpeed, CCPointMake(leftPanel:getContentSize().width > G_VisibleSizeWidth and G_VisibleSizeWidth or leftPanel:getContentSize().width, G_VisibleSizeHeight * 0.35))
        local delay = CCDelayTime:create(1.5 / self.warSpeed)
        local moveBack = CCMoveTo:create(0.2 / self.warSpeed, CCPointMake(0, G_VisibleSizeHeight * 0.35))
        local function removeLeftPanel()
            leftPanel:stopAllActions()
            leftPanel:removeAllChildrenWithCleanup(true)
            leftPanel:removeFromParentAndCleanup(true)
            leftPanel = nil
            if rightEquipId == nil then
                self:showFightUpAc()
            end
        end
        local clearFun = CCCallFuncN:create(removeLeftPanel)
        local acArr = CCArray:create()
        acArr:addObject(moveto)
        acArr:addObject(delay)
        acArr:addObject(moveBack)
        acArr:addObject(clearFun)
        
        local seq = CCSequence:create(acArr)
        leftPanel:runAction(seq)
    end
    
    local rightEquipCfg
    if rightEquipId ~= nil then
        local seArr = Split(rightEquipId, "-")
        local rightEquipKey
        local isMaster = false
        local masterData
        if seArr and SizeOfTable(seArr) > 1 then--装备大师
            isMaster = true
            rightEquipKey = seArr[1]
        else
            rightEquipKey = rightEquipId
        end
        if rightEquipKey == nil then
            do return end
        end
        
        rightEquipCfg = superEquipVoApi:getEquipCfgById(rightEquipKey)
        if rightEquipCfg == nil then
            do return end
        else
            if rightEquipCfg.redKey then
                rightEquipKey = rightEquipCfg.redKey
            end
        end
        local rightPanel = CCSprite:createWithSpriteFrameName("superEquipBattle_bgRed.png")--LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",capInSet,cellClick)--对话背景
        rightPanel:ignoreAnchorPointForPosition(false)
        rightPanel:setAnchorPoint(ccp(0, 0.5))
        rightPanel:setPosition(ccp(G_VisibleSizeWidth, G_VisibleSizeHeight * 0.65))
        self.UIContainer:addChild(rightPanel)
        
        local rightPlayerLb = GetTTFLabel(rightPName, G_t4)
        rightPlayerLb:setAnchorPoint(ccp(1, 1))
        rightPlayerLb:setPosition(rightPanel:getContentSize().width - 20, rightPanel:getContentSize().height - 10)
        rightPanel:addChild(rightPlayerLb)
        
        local gsize = 22
        if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
            gsize = 18
        end
        local attUp, strong, posTb, maxWashStrong
        if isMaster == true then
            attUp, strong, posTb, maxWashStrong = superEquipVoApi:getAttAndStrongAndSkillForReport(seArr)
        else
            attUp = rightEquipCfg.attUp
        end
        
        local rightEquipIcon
        if isMaster == true then
            rightEquipIcon = superEquipVoApi:getMasterIconByType(rightEquipKey, strong, maxWashStrong, posTb, 50)
        else
            rightEquipIcon = superEquipVoApi:getEquipIconNoBg(rightEquipKey, gsize)
        end
        rightEquipIcon:setAnchorPoint(ccp(1, 0))
        rightEquipIcon:setPosition(ccp(rightPanel:getContentSize().width - 37, 35))
        rightPanel:addChild(rightEquipIcon)
        
        if attUp ~= nil then
            local startY = rightPanel:getContentSize().height - 80 -- 220- 10 - 50/2
            if isMaster == true then
                startY = startY + 10
            end
            local startX = rightPanel:getContentSize().width - 300
            local showAttup = superEquipVoApi:getEquipAttUpForShow(attUp or {})
            for k, v in pairs(showAttup) do
                local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..v[1]), G_t11)
                attNameLb:setAnchorPoint(ccp(0, 0))
                attNameLb:setPosition(ccp(startX, startY))
                rightPanel:addChild(attNameLb)
                
                self.attLbAdd = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1], v[2]), G_t13)
                self.attLbAdd:setAnchorPoint(ccp(0, 0))
                self.attLbAdd:setPosition(ccp(startX + attNameLb:getContentSize().width, startY))
                -- self.attLbAdd:setColor(G_ColorGreen)
                rightPanel:addChild(self.attLbAdd)
                startY = startY - 30
            end
        end
        
        local rMoveto = CCMoveTo:create(0.2 / self.warSpeed, CCPointMake(rightPanel:getContentSize().width >= G_VisibleSizeWidth and 0 or G_VisibleSizeWidth - rightPanel:getContentSize().width, G_VisibleSizeHeight * 0.65))
        local rDelay = CCDelayTime:create(1.5 / self.warSpeed)
        local rMoveBack = CCMoveTo:create(0.2 / self.warSpeed, CCPointMake(G_VisibleSizeWidth, G_VisibleSizeHeight * 0.65))
        local function removeRightPanel()
            rightPanel:stopAllActions()
            rightPanel:removeAllChildrenWithCleanup(true)
            rightPanel:removeFromParentAndCleanup(true)
            rightPanel = nil
            self:showFightUpAc()
        end
        local rClearFun = CCCallFuncN:create(removeRightPanel)
        local rAcArr = CCArray:create()
        rAcArr:addObject(rMoveto)
        rAcArr:addObject(rDelay)
        rAcArr:addObject(rMoveBack)
        rAcArr:addObject(rClearFun)
        
        local rSeq = CCSequence:create(rAcArr)
        rightPanel:runAction(rSeq)
    end
end

--播放战斗力提升的动画
function battleScene:showFightUpAc()
    self.superequipAcTb = {}
    --乙方
    if self.superEquipData ~= nil then
        if self.superEquipData[1] ~= 0 then
            --对方
            local spX, spY
            for k, v in pairs(self.allT1) do
                spX = v.sprite:getContentSize().width / 2 - 50
                spY = v.sprite:getContentSize().height / 2 + 20
                local fightAddSp = CCSprite:createWithSpriteFrameName("superEquip_addFight1.png")
                fightAddSp:setAnchorPoint(ccp(1, 0))
                fightAddSp:setPosition(ccp(spX, spY))
                v.sprite:addChild(fightAddSp)
                local pzArr = CCArray:create()
                for kk = 2, 8 do
                    local nameStr = "superEquip_addFight"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    pzArr:addObject(frame)
                end
                local animation = CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.12 / self.warSpeed)
                local animate = CCAnimate:create(animation)
                local repeatForever = CCRepeatForever:create(animate)
                fightAddSp:runAction(repeatForever)
                table.insert(self.superequipAcTb, fightAddSp)
                
                local fightAddLb = GetTTFLabelWrap(getlocal("superEquip_fightAdd"), G_t13, CCSize(150, 50), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                -- fightAddLb:setColor(G_ColorGreenLine)
                fightAddLb:setAnchorPoint(ccp(0, 1))
                fightAddLb:setPosition(ccp(spX, spY - fightAddLb:getContentSize().height))
                v.sprite:addChild(fightAddLb)
                fightAddLb:setOpacity(0)
                table.insert(self.superequipAcTb, fightAddLb)
                
                local fadeIn = CCFadeIn:create(0.5 / self.warSpeed)
                local moveTo1 = CCMoveTo:create(0.5 / self.warSpeed, ccp(spX, spY + fightAddSp:getContentSize().height / 2))
                local fadeInArr = CCArray:create()
                fadeInArr:addObject(fadeIn)
                fadeInArr:addObject(moveTo1)
                local fadeInSpawn = CCSpawn:create(fadeInArr)
                local fadeOut = CCFadeOut:create(0.5 / self.warSpeed)
                local moveTo2 = CCMoveTo:create(0.5 / self.warSpeed, ccp(spX, spY + fightAddSp:getContentSize().height))
                local fadeOutArr = CCArray:create()
                fadeOutArr:addObject(fadeOut)
                fadeOutArr:addObject(moveTo2)
                local fadeOutSpawn = CCSpawn:create(fadeOutArr)
                local delay = CCDelayTime:create(0.8 / self.warSpeed)
                local acArr = CCArray:create()
                acArr:addObject(fadeInSpawn)
                acArr:addObject(fadeOutSpawn)
                local seq = CCSequence:create(acArr)
                fightAddLb:runAction(seq)
            end
        end
        if self.superEquipData[2] ~= 0 then
            local spX, spY
            for k, v in pairs(self.allT2) do
                spX = v.sprite:getContentSize().width / 2 - 50 --+ 10
                spY = v.sprite:getContentSize().height / 2 + 20
                local fightAddSp = CCSprite:createWithSpriteFrameName("superEquip_addFight1.png")
                fightAddSp:setAnchorPoint(ccp(1, 0))
                fightAddSp:setPosition(ccp(spX, spY))
                v.sprite:addChild(fightAddSp)
                local pzArr = CCArray:create()
                for kk = 2, 8 do
                    local nameStr = "superEquip_addFight"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    pzArr:addObject(frame)
                end
                local animation = CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.12 / self.warSpeed)
                local animate = CCAnimate:create(animation)
                fightAddSp:runAction(animate)
                table.insert(self.superequipAcTb, fightAddSp)
                
                local fightAddLb = GetTTFLabelWrap(getlocal("superEquip_fightAdd"), G_t13, CCSize(150, 50), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                -- fightAddLb:setColor(G_ColorGreenLine)
                fightAddLb:setAnchorPoint(ccp(0, 1))
                fightAddLb:setPosition(ccp(spX, spY - fightAddLb:getContentSize().height))
                v.sprite:addChild(fightAddLb)
                fightAddLb:setOpacity(0)
                table.insert(self.superequipAcTb, fightAddLb)
                
                local fadeIn = CCFadeIn:create(0.5 / self.warSpeed)
                local moveTo1 = CCMoveTo:create(0.5 / self.warSpeed, ccp(spX, spY + fightAddSp:getContentSize().height / 2))
                local fadeInArr = CCArray:create()
                fadeInArr:addObject(fadeIn)
                fadeInArr:addObject(moveTo1)
                local fadeInSpawn = CCSpawn:create(fadeInArr)
                local fadeOut = CCFadeOut:create(0.5 / self.warSpeed)
                local moveTo2 = CCMoveTo:create(0.5 / self.warSpeed, ccp(spX, spY + fightAddSp:getContentSize().height))
                local fadeOutArr = CCArray:create()
                fadeOutArr:addObject(fadeOut)
                fadeOutArr:addObject(moveTo2)
                local fadeOutSpawn = CCSpawn:create(fadeOutArr)
                local delay = CCDelayTime:create(0.8 / self.warSpeed)
                local acArr = CCArray:create()
                acArr:addObject(fadeInSpawn)
                acArr:addObject(fadeOutSpawn)
                local seq = CCSequence:create(acArr)
                fightAddLb:runAction(seq)
            end
        end
    end
    
    local delay = CCDelayTime:create(1.1)
    local function startFire()
        if self.superequipAcTb then
            for k, v in pairs(self.superequipAcTb) do
                if v then
                    v:stopAllActions()
                    v:removeFromParentAndCleanup(true)
                    v = nil
                end
            end
            self.superequipAcTb = nil
        end
        self.bsUtils:showStartEffList()
    end
    local startFun = CCCallFuncN:create(startFire)
    local seq = CCSequence:createWithTwoActions(delay, startFun)
    self.container:runAction(seq)
end

function battleScene:fireTick(kzhzParm)
    if self.battleData == nil then
        do return end
    end

    -- 首轮开始
    if self.hhNum == 1 and self.nextFire == 0 then
        self:showArmyUniformUbSkill()
    end
    
    --==========以下是空中轰炸==========
    self.waitForPlane = nil
    local kzhz = nil
    local fuSheBo = nil
    local adPaoTa = nil -- 海域争夺战 炮塔攻击
    local sswtPiaoLei = nil -- 海域争霸 漂雷首轮爆炸
    if kzhzParm ~= nil and kzhzParm == true then
        kzhz = true
    end
    local cdData = self.battleData[self.fireIndex]
    
    if cdData ~= nil then
        if cdData[1] == "@" then --空中轰炸
            kzhz = true
            self.fireIndex = self.fireIndex + 1
        elseif cdData[1] == "@1" then
            fuSheBo = true
            kzhz = true
            self.fireIndex = self.fireIndex + 1
        elseif cdData[1] == "@2" then
            adPaoTa = true
            kzhz = true
            self.fireIndex = self.fireIndex + 1
        elseif cdData[1] == "@3" then
            sswtPiaoLei = true
            kzhz = true
            self.fireIndex = self.fireIndex + 1
        end
        if self.cxCd and self.cxCd > 0 and (cdData[1] == "@" or cdData[1] == "@1" or cdData[1] == "@2" or cdData[1] == "@3") then
            self.cxCd = self.cxCd - 1
        end
    end
    --==========以上是空中轰炸==========
    
    local battleEnd = false
    if self.nextFire == 0 then
        if self.playerData[1][3] == 1 then --左边先手
            self.nextFire = 1
        else --右边先手
            self.nextFire = 2
        end
        self.lFireIndex = 1
        self.rFireIndex = 1
    end
    
    --------------以下是开战前添加或删除的BUF（特效显示，等等）---------------------
    if self.bfSkill ~= nil and SizeOfTable(self.bfSkill) > 0 then
        if self.hhNum == 1 then
            self:takeSpecialShow(1)
        end
    end

   
    
    -- 只要有未移除的bfs 技能buff  每回合都检测
    if self.bfSkilledTb ~= nil and SizeOfTable(self.bfSkilledTb) > 0 then
        self:takeSpecialShow(2)
    end
    
    -- 检测是否有补给舰技能
    self:tenderBuffCheck()
    
    --------------以上是开战前添加或删除的BUF（特效显示，等等）---------------------

    local fireTank = nil --当前开火的坦克
    local aiFireTank = nil --当前开火的AI坦克
    local fireTankPos
    G_log("kzhz, self.nextFire", kzhz, self.nextFire)
    if kzhz == nil then
        if self.nextFire == 1 then
            for k = self.lFireIndex, 6 do
                if self.allT1[k] ~= nil and self.allT1[k].isSpace == false and self.allT1[k].willDie == false then
                    fireTank = self.allT1[k]
                    fireTankPos = k
                    self.lFireIndex = k + 1
                    do break end
                elseif self.allAI1[k] and self.allAI1[k].isCanAtt and self.aiBattleData[self.aiFireIndex] then
                    aiFireTank = self.allAI1[k]
                    self.lFireIndex = k + 1
                    do break end
                end
            end
            self.nextFire = 2
            if fireTank == nil and aiFireTank == nil then --左方 本轮没有要开火的坦克了
                self.lFireIndex = 7
                for k = self.rFireIndex, 6 do --右方开火
                    if self.allT2[k] ~= nil and self.allT2[k].isSpace == false and self.allT2[k].willDie == false then
                        fireTank = self.allT2[k]
                        fireTankPos = k
                        self.rFireIndex = k + 1
                        do break end
                    elseif self.allAI2[k] and self.allAI2[k].isCanAtt and self.aiBattleData[self.aiFireIndex] then
                        aiFireTank = self.allAI2[k]
                        self.rFireIndex = k + 1
                        do break end
                    end
                end
                if fireTank == nil and aiFireTank == nil then --双方 本轮都没有要开火的坦克了
                    if self:isBattleFinished() then
                        G_log("战斗在这结束了")
                        battleEnd = true --结束战斗
                    else
                        if self.fjTb then
                            self.fjIsFire = true
                            self:fjFireTick()
                        else
                            self:toNextTurn()
                            G_log("下一轮开火了要")
                            -- self:fireTick() --立即开始一轮交火
                        end
                        do return end
                    end
                end
                self.nextFire = 1
            end
        elseif self.nextFire == 2 then
            for k = self.rFireIndex, 6 do
                if self.allT2[k] ~= nil and self.allT2[k].isSpace == false and self.allT2[k].willDie == false then
                    fireTank = self.allT2[k]
                    fireTankPos = k
                    self.rFireIndex = k + 1
                    do break end
                elseif self.allAI2[k] and self.allAI2[k].isCanAtt and self.aiBattleData[self.aiFireIndex] then
                    aiFireTank = self.allAI2[k]
                    self.rFireIndex = k + 1
                    do break end
                end
            end
            self.nextFire = 1
            if fireTank == nil and aiFireTank == nil then --右方 本轮没有要开火的坦克了
                self.rFireIndex = 7
                for k = self.lFireIndex, 6 do --左方开火
                    if self.allT1[k] ~= nil and self.allT1[k].isSpace == false and self.allT1[k].willDie == false then
                        fireTank = self.allT1[k]
                        fireTankPos = k
                        self.lFireIndex = k + 1
                        do break end
                    elseif self.allAI1[k] and self.allAI1[k].isCanAtt and self.aiBattleData[self.aiFireIndex] then
                        aiFireTank = self.allAI1[k]
                        self.lFireIndex = k + 1
                        do break end
                    end
                end
                if fireTank == nil and aiFireTank == nil then --双方 本轮都没有要开火的坦克了
                    if self:isBattleFinished() then
                        battleEnd = true --结束战斗
                    else
                        if self.fjTb then
                            self.fjIsFire = true
                            self:fjFireTick()
                        else
                            self:toNextTurn()
                            print("这是 self.nextFire==2的下一轮开火")
                            -- self:fireTick() --立即开始一轮交火
                        end
                        do return end
                    end
                end
                self.nextFire = 2
            end
        end
    else--空中轰炸
        if adPaoTa == true or sswtPiaoLei == true then -- 炮塔永远伤害进攻者
            for k = self.lFireIndex, 6 do
                if self.allT1[k] ~= nil and self.allT1[k].isSpace == false and self.allT1[k].willDie == false then
                    fireTank = self.allT1[k]
                    fireTankPos = k
                    do break end
                end
            end
        else
            for k = self.rFireIndex, 6 do
                if self.allT2[k] ~= nil and self.allT2[k].isSpace == false and self.allT2[k].willDie == false then
                    fireTank = self.allT2[k]
                    fireTankPos = k
                    do break end
                end
            end
        end
        if fireTank == nil then --右方 本轮没有要开火的坦克了
            if adPaoTa == true or sswtPiaoLei == true then
                for k = self.rFireIndex, 6 do
                    if self.allT2[k] ~= nil and self.allT2[k].isSpace == false and self.allT2[k].willDie == false then
                        fireTank = self.allT2[k]
                        fireTankPos = k
                        do break end
                    end
                end
            else
                for k = self.lFireIndex, 6 do --左方开火
                    if self.allT1[k] ~= nil and self.allT1[k].isSpace == false and self.allT1[k].willDie == false then
                        fireTank = self.allT1[k]
                        fireTankPos = k
                        do break end
                    end
                end
            end
            if fireTank == nil then --双方 本轮都没有要开火的坦克了
                if self:isBattleFinished() then
                    battleEnd = true --结束战斗
                else
                    self:toNextTurn(true)
                    G_log("空中轰炸的下一轮开火")
                    -- self:fireTick(true) --立即开始一轮交火
                    do return end
                end
            end
        end
    end
    ---处理 ai部队 攻击数据 与被攻击的坦克的逻辑
    if aiFireTank and self.aiBattleData[self.aiFireIndex] then---处理 ai部队 攻击数据 与被攻击的坦克的逻辑
        -- 第一回合刚出来，不攻击，下回合开始
        -- if aiFireTank.attNum>0 then
        if aiFireTank.attNum < self.aiAttHH[tonumber(aiFireTank.area)][tonumber(aiFireTank.pos)] then
            aiFireTank.attNum = aiFireTank.attNum + 1
        else
            aiFireTank.isCanAtt = false
        end
        aiFireTank:showLaserFire(self.aiBattleData[self.aiFireIndex])
        self.aiFireIndex = self.aiFireIndex + 1
        -- else
        --    aiFireTank.attNum=aiFireTank.attNum+1
        -- end
        do return end
    end

    if fireTank then
        if self.bsUtils and self.bsUtils.mechaFollowShip then
            self.bsUtils:mechaFollowShip(fireTank, self.hhNum)
        end
    end
    
    local isAttackSelf = false
    local islunkong = false
    local esSkill_s5 = nil -- 精英战舰技能 分担伤害
    local preData = self.battleData[self.fireIndex-1]
    if preData and preData[1]=="$" and preData[2]=="K" and (preData[3]=="ES" or preData[3]=="UB"  or preData[3]=="UD") then -- 此为分担伤害技能的掉血轮次
        esSkill_s5 = true
    end
    local btdata = self.battleData[self.fireIndex] --此次开火的数据

    local tempFireIndex = self.fireIndex
    
    self.fireIndex = self.fireIndex + 1

    if self.cxCd and self.cxCd > 0 then
        self.cxCd = self.cxCd - 1
    end

    local tnextDData = self.battleData[self.fireIndex]
    if tnextDData ~= nil then
        if tnextDData[1] == "$" then --本轮攻击要双击
            self.is10074Skill = true
            self.is10094Skill = true
        end
    end
    if btdata == nil then
        -- 船没有战斗数据，判断战斗如果还未结束，说明机甲还有战斗，则开火船需要播放转圈特效
        self:checkNeedShowEnd(battleEnd,fireTank)
        do return end
    end

    btdata=G_clone(btdata)

    -- 处理FC技能，飞艇技能，死了某船后，给幸存者加护盾，需要把数据剔除出来，播放个技能
    local fStr="fc"
    local fTb={}
    if fireTank then
        local tankTb=self:getBeAttackedTanks(fireTank, true, btdata)
        while (fStr~=nil) do
            local function findFun()
                for k,v in pairs(btdata) do
                    if string.find(v, "FC") then
                        local tb=Split(v, "_")
                        for m,n in pairs(tankTb) do
                            if tonumber(n.pos)==tonumber(tb[#tb]) then
                                table.insert(fTb, n)
                            end
                        end
                        table.remove(btdata, k)
                        return true
                    end
                end
            end
            if findFun()==nil then
                fStr=nil
            end
        end
    end

    local function showSkill()
        if fTb and #fTb > 0 then
            local tank=table.remove(fTb, 1)
            if tank then
                tank:animationCtrlByType("FC")
            end
        end
    end
    
    
    if fireTank ~= nil then
        if fireTank.tankId == 99997 or tankCfg[fireTank.tankId].type == "8" then
            self.waitForPlane = true
        end
        local beAttackedTanks = nil
        if esSkill_s5==true then
            btdata,beAttackedTanks = battleScene:formatDataWithEliteSkill(btdata,fireTank)
        else
            beAttackedTanks = self:getBeAttackedTanks(fireTank, kzhz, btdata)
        end
        self.bsUtils:checkFirePre(fireTank, self.hhNum)
        local len = SizeOfTable(beAttackedTanks)
        if len > 0 then
            if kzhz == nil then
                local isPiaoLei = nil
                -- 漂雷攻击，播放爆炸动画
                if self.initialData and self.initialData.piaoLeiFlag == true and fireTank.area == 1 then
                    self:runPiaoLeiAction(beAttackedTanks)
                    isPiaoLei = true
                end
                local realAttackData,isSingleData = nil,nil
                if esSkill_s5~=true then
                    isAttackSelf, realAttackData, islunkong, isSingleData = self:checkIsAttackSelf(btdata[1])
                end
                if isAttackSelf == true then
                    fireTank:attackedSelf(realAttackData)
                else
                    local fireNum = len
                    local curAttNums = 6
                    if fireTank.tankId == 99997 or tankCfg[fireTank.tankId].type == "8" then
                        fireNum = 3
                    end
                    if islunkong==false and esSkill_s5~=true then
                        if tankCfg[fireTank.tankId] and (tankCfg[fireTank.tankId].abilityID and tankCfg[fireTank.tankId].abilityID == "bk") or self:hasSpcSkil(fireTank.area, "bk", "a"..fireTank.tankId) then
                            curAttNums = SizeOfTable(btdata)
                        end
                        fireTank:setFire(0.02, fireNum)
                    end
                    if self.is10074Skill == false then
                        fireTank:removeBeAtked10074()
                    else
                        self.is10074Skill = false
                    end
                    if self.is10094Skill == false then
                        fireTank:removeBeAtked10094()
                    else
                        self.is10094Skill = false
                    end
                    if tankCfg[fireTank.tankId] and tankCfg[fireTank.tankId].type ~= "8" then
                        local stindex = 1
                        local edindex = len
                        local stepindex = 1
                        if fireTank.area == 2 and tankCfg[fireTank.tankId].type == "1" then
                            stindex = len
                            edindex = 1
                            stepindex = -1
                        end
                        -- local showDelay = 0.3
                        for mm = stindex, edindex, stepindex do
                            --以下返回3个字段，攻击者的技能效果、被攻击者的技能效果、排除掉技能效果后的战斗数据（同旧的的数据格式一致，减少代码修改量）
                            if btdata[mm] ~= nil then
                                local attackerData, beAttackerData, retData, asSkillInfo, extraHurt,effectData8 = self:checkAnimEffectByData(btdata[mm], fireTank)
                                if attackerData ~= nil then
                                    for eindex = 1, #attackerData do
                                        if attackerData[eindex] == "G" or string.find(attackerData[eindex], "EW") then
                                            fireTank.isG = true
                                            beAttackedTanks[mm]:animationCtrlByType(attackerData[eindex])
                                        else
                                            fireTank:animationCtrlByType(attackerData[eindex])
                                        end
                                    end
                                end
                                local function checkSkill()
                                    showSkill()
                                    if effectData8 ~= nil and effectData8 ~= "" and beAttackedTanks[mm] then
                                        local strTb = Split(effectData8, "&")
                                        for k, v in pairs(strTb) do
                                            -- 如果触发护盾反伤，直接表现对应船掉血
                                            if string.sub(v, 1, 2) == "HD" then
                                                local tb = Split(v, "HD_")
                                                local tb2 = Split(tb[2] or {}, "_")

                                                function splitsss(str, delimiter)
                                                    local result = {}
                                                    local pattern = "(.-)"..delimiter.."()"
                                                    local last_pos = 1
                                                    for part, pos in str:gmatch(pattern) do
                                                        table.insert(result, part)
                                                        last_pos = pos
                                                    end
                                                    -- 添加最后一个分隔符后的内容
                                                    table.insert(result, str:sub(last_pos))
                                                    return result
                                                end

                                                for k,v in pairs(tb2) do
                                                    local infoTb = splitsss(v, "%.")
                                                    local area = beAttackedTanks[mm].area
                                                    local posIdx = tonumber(infoTb[1])
                                                    local attNum = tonumber(infoTb[2])
                                                    local hpNum = tonumber(infoTb[3])
                                                    local target = self.bsUtils:getMechaAttackTarget(area, posIdx)
                                                    if posIdx<7 then
                                                        target:beAttacked(0, target.tid, attNum, attNum.."-"..hpNum, true, nil, nil, nil, nil, target.pos, nil, nil, nil, nil, nil, {})
                                                    elseif posIdx==7 then
                                                        local data = {hpLose=attNum, hpCur=hpNum}
                                                        if target and target:checkCanBattle() then
                                                            target:beAttacked(data,0.1)
                                                        end
                                                    end
                                                end
                                            elseif string.sub(v, 1, 2) == "ms" then
                                                local area = 3-beAttackedTanks[mm].area
                                                local posIdx = beAttackedTanks[mm].pos
                                                local target = self.bsUtils:getMechaAttackTarget(area, posIdx)
                                                if posIdx<7 then
                                                    target:animationCtrlByType("ms")
                                                elseif posIdx==7 then
                                                    target:showExtraAttackAction("ms")
                                                end
                                            else
                                                table.insert(attackerData, v)
                                            end
                                        end
                                    end
                                end
                                local fireShellPos = mm
                                if islunkong == false then
                                    if tankCfg[fireTank.tankId].type == "1" then
                                        if fireTank.area == 2 then
                                            fireShellPos = len - mm + 1
                                        end
                                        beAttackedTanks[mm]:beAttacked((0.3 + 0.15 * fireShellPos) / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[mm] or retData, nil, beAttackerData, fireTank.isG, nil, fireTank.pos, fireShellPos, nil, nil, nil, nil, armyGatherVoApi:checkIsGatherBoss(self.initialData), {esSkill_s5=esSkill_s5, effectEndCallback=checkSkill, fireTank=fireTank})
                                    elseif tankCfg[fireTank.tankId].type == "4" then
                                        beAttackedTanks[mm]:beAttacked((0.4 + 0.5 * (mm - 1)) / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[mm] or retData, nil, beAttackerData, fireTank.isG, nil, fireTank.pos, mm, nil, nil, nil, nil, armyGatherVoApi:checkIsGatherBoss(self.initialData), {esSkill_s5=esSkill_s5, effectEndCallback=checkSkill, fireTank=fireTank})
                                        if extraHurt then
                                            local function attackFunc()
                                                beAttackedTanks[mm]:beAttacked((0.4 + 0.5 * (mm - 1)) / self.warSpeed, fireTank.tid, 23, extraHurt, nil, beAttackerData, fireTank.isG, nil, fireTank.pos, mm, nil, nil, nil, nil, armyGatherVoApi:checkIsGatherBoss(self.initialData), {esSkill_s5=esSkill_s5, effectEndCallback=checkSkill, fireTank=fireTank})
                                            end
                                            self.container:runAction(G_getActionSequence({CCDelayTime:create(1/self.warSpeed), CCCallFunc:create(attackFunc)}))
                                            -- showDelay = showDelay + 0.3
                                        end
                                    else
                                        beAttackedTanks[mm]:beAttacked(0.5 / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[mm] or retData, nil, beAttackerData, fireTank.isG, nil, fireTank.pos, nil, nil, nil, nil, nil, armyGatherVoApi:checkIsGatherBoss(self.initialData), {esSkill_s5=esSkill_s5, effectEndCallback=checkSkill, fireTank=fireTank})
                                    end
                                end

                                -- 飞艇的技能数据处理（目前包括：反伤甲、……）
                                if asSkillInfo ~= nil then
                                    self:showAsSkillEff(asSkillInfo, beAttackedTanks[mm], fireTank, fireTankPos, tempFireIndex)
                                end
                            end
                        end
                    else
                        local hasIDs, singlePos = {}, 0
                        for mm = 1, len do
                            if islunkong == true and btdata[mm] == nil then
                                do break end
                            end
                            hasIDs[beAttackedTanks[mm].pos] = 1
                            if isSingleData then--用于解除沉默技能
                                singlePos = beAttackedTanks[mm].pos
                            end
                        end
                        local dataID = 1
                        if fireTank.tankId == 99997 or tankCfg[fireTank.tankId].type == "8" then --火箭炮特殊处理
                            for tsk = 1, curAttNums do
                                if islunkong == true and btdata[tsk] == nil then
                                    do break end
                                end
                                -- i=库兹涅佐夫的寻踪打击，bk=山东舰的技能
                                if (tankCfg[fireTank.tankId] and tankCfg[fireTank.tankId].abilityID == "i") or (tankCfg[fireTank.tankId] and tankCfg[fireTank.tankId].abilityID == "bk") or battleScene:hasSpcSkil(fireTank.area, "i", "a"..fireTank.tankId) or battleScene:hasSpcSkil(fireTank.area, "bk", "a"..fireTank.tankId) then --沙暴火箭炮
                                    if btdata[tsk] == nil then
                                        do break end
                                    end
                                    local attackerData, beAttackerData, retData, asSkillInfo = self:checkAnimEffectByData(btdata[tsk], fireTank)
                                    if islunkong == true then
                                        fireTank:animationCtrlByType(attackerData[1])
                                        do break end
                                    end
                                    if attackerData ~= nil then
                                        for eindex = 1, #attackerData do
                                            fireTank:animationCtrlByType(attackerData[eindex])
                                        end
                                    end

                                    for sbhj = 1, 6 do
                                        if beAttackedTanks[dataID] ~= nil then
                                            local retLeftNum = beAttackedTanks[dataID]:beAttacked((0.5 + tsk * 0.05) / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[tsk] or retData, true, beAttackerData, nil, nil, fireTank.pos, tsk, nil, nil, nil, nil, armyGatherVoApi:checkIsGatherBoss(self.initialData), {esSkill_s5=esSkill_s5, effectEndCallback=showSkill, fireTank=fireTank})
                                            if retLeftNum == 0 then --第dataID个被摧毁了
                                                beAttackedTanks[dataID] = nil
                                            end
                                            do break end
                                        else
                                            dataID = dataID + 1
                                            if dataID > 6 then
                                                dataID = 1
                                            end
                                        end
                                    end

                                    -- 飞艇的技能数据处理
                                    if asSkillInfo ~= nil then
                                        self:showAsSkillEff(asSkillInfo, beAttackedTanks[dataID], fireTank, fireTankPos, tempFireIndex)
                                    end

                                    dataID = dataID + 1
                                    if dataID > 6 then
                                        dataID = 1
                                    end
                                else
                                    if isSingleData then
                                        tsk = singlePos
                                        isSingleData = false
                                    end
                                    if hasIDs[tsk] ~= nil then --此位置有目标坦克
                                        local attackerData, beAttackerData, retData, asSkillInfo, extraHurtInfo,effectData8 = self:checkAnimEffectByData(btdata[dataID], fireTank)
                                        if islunkong == true then
                                            fireTank:animationCtrlByType(attackerData[1])
                                            do break end
                                        end
                                        if attackerData ~= nil then
                                            for eindex = 1, #attackerData do
                                                fireTank:animationCtrlByType(attackerData[eindex])
                                            end
                                        end
                                        local beAttackedTank = beAttackedTanks[dataID]
                                        local function checkSkill()
                                            showSkill()
                                            if effectData8 ~= nil and effectData8 ~= "" and beAttackedTank then
                                                local strTb = Split(effectData8, "&")
                                                for k, v in pairs(strTb) do
                                                    -- 如果触发护盾反伤，直接表现对应船掉血
                                                    if string.sub(v, 1, 2) == "HD" then
                                                        local tb = Split(v, "HD_")
                                                        local tb2 = Split(tb[2] or {}, "_")

                                                        function splitsss(str, delimiter)
                                                            local result = {}
                                                            local pattern = "(.-)"..delimiter.."()"
                                                            local last_pos = 1
                                                            for part, pos in str:gmatch(pattern) do
                                                                table.insert(result, part)
                                                                last_pos = pos
                                                            end
                                                            -- 添加最后一个分隔符后的内容
                                                            table.insert(result, str:sub(last_pos))
                                                            return result
                                                        end

                                                        for k,v in pairs(tb2) do
                                                            local infoTb = splitsss(v, "%.")
                                                            local area = beAttackedTank.area
                                                            local posIdx = tonumber(infoTb[1])
                                                            local attNum = tonumber(infoTb[2])
                                                            local hpNum = tonumber(infoTb[3])
                                                            local target = self.bsUtils:getMechaAttackTarget(area, posIdx)
                                                            if posIdx<7 then
                                                                target:beAttacked(0, target.tid, attNum, attNum.."-"..hpNum, true, nil, nil, nil, nil, target.pos, nil, nil, nil, nil, nil, {})
                                                            elseif posIdx==7 then
                                                                local data = {hpLose=attNum, hpCur=hpNum}
                                                                if target and target:checkCanBattle() then
                                                                    target:beAttacked(data,0.1)
                                                                end
                                                            end
                                                        end
                                                    elseif string.sub(v, 1, 2) == "ms" then
                                                        local area = 3-beAttackedTank.area
                                                        local posIdx = beAttackedTank.pos
                                                        local target = self.bsUtils:getMechaAttackTarget(area, posIdx)
                                                        if posIdx<7 then
                                                            target:animationCtrlByType("ms")
                                                        elseif posIdx==7 then
                                                            target:showExtraAttackAction("ms")
                                                        end
                                                    else
                                                        table.insert(attackerData, v)
                                                    end
                                                end
                                            end
                                        end
                                        beAttackedTanks[dataID]:beAttacked((beAttackedTanks[dataID].pos > 3 and 0.5 or 0.55) / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[tsk] or retData, true, beAttackerData, nil, nil, fireTank.pos, tsk, nil, nil, nil, nil, armyGatherVoApi:checkIsGatherBoss(self.initialData), {esSkill_s5=esSkill_s5, effectEndCallback=checkSkill, isPiaoLei=isPiaoLei, fireTank=fireTank})

                                        -- 飞艇的技能数据处理
                                        if asSkillInfo ~= nil then
                                            self:showAsSkillEff(asSkillInfo, beAttackedTanks[dataID], fireTank, fireTankPos, tempFireIndex)
                                        end

                                        dataID = dataID + 1
                                    elseif fireTank.tankId == 10038 then -- 可能出现只打一个目标的概况，除了被攻击的位置，别的不处理
                                    else --打在空地上
                                        if esSkill_s5 ~= true then
                                            local dataTbs
                                            if fireTank.area == 1 then
                                                dataTbs = self.allT2
                                            else
                                                dataTbs = self.allT1
                                            end
                                            if dataTbs[tsk] then
                                                dataTbs[tsk]:beAttacked((dataTbs[tsk].pos > 3 and 0.5 or 0.55) / self.warSpeed, fireTank.tid, 23, "23-1", true, nil, nil, nil, fireTank.pos, tsk, nil, nil, nil, nil, armyGatherVoApi:checkIsGatherBoss(self.initialData), {esSkill_s5=esSkill_s5, isPiaoLei=isPiaoLei, fireTank=fireTank})
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end

                    if self.cxFireData and self.cxCd and self.cxCd <= 0 then
                        self:addCxEff(self.cxFireData[1], self.cxFireData[2], self.cxFireData[3], self.cxFireData[4])
                    end
                end
            else --空中轰炸
                local isNeedPlane = true
                local isFuSheBo = nil
                if fuSheBo and fuSheBo == true then--目前仅适用于”@1“(异次元战场)
                    isNeedPlane = nil
                    isFuSheBo = true
                    self:runFuSheBo()
                end
                local isPaoTa = nil
                if adPaoTa == true then
                    isNeedPlane = nil
                    isPaoTa = true
                    self:runPaoTa()
                end
                local isPiaoLei = nil  -- 海域争霸 漂雷 @3
                if sswtPiaoLei == true then
                    isNeedPlane = nil
                    isPiaoLei = true
                    self:runPaoTa()
                    -- self:runPiaoLeiAction(beAttackedTanks)
                end
                local paramTb = {isPiaoLei=isPiaoLei, fireTank=fireTank}
                for mm = 1, len do
                    beAttackedTanks[mm]:beAttacked(beAttackedTanks[mm].pos > 3 and 0.2 or 0.3, 1, 23, btdata[mm], true, nil, nil, nil, nil, mm, nil, nil, isFuSheBo, isPaoTa, nil, paramTb)
                end
            end
        end
    end
    
    self:checkNeedShowEnd(battleEnd)
    
    local nextDData = self.battleData[self.fireIndex]
    if nextDData ~= nil then
        if nextDData[2] == "K" then --乘胜追击
            --播放动画
            if newGuidMgr:isNewGuiding() == false then
                local function playerAnim()
                    if fireTank then
                        fireTank:animationCtrlByType("K")
                    end
                end
                local callFunc = CCCallFunc:create(playerAnim)
                local delay = CCDelayTime:create(2)
                local acArr = CCArray:create()
                acArr:addObject(delay)
                acArr:addObject(callFunc)
                local seq = CCSequence:create(acArr)
                sceneGame:runAction(seq)
            end
            
        end
        if nextDData[1] == "$" then --本轮攻击要双击
            self.fireIndex = self.fireIndex + 1
            if self.cxCd and self.cxCd > 0 then
                self.cxCd = self.cxCd - 1
            end
            if self.nextFire == 2 then
                self.nextFire = 1
                self.lFireIndex = self.lFireIndex - 1
            else
                self.nextFire = 2
                self.rFireIndex = self.rFireIndex - 1
                
            end
        end
    end
    if islunkong == true then
        self:fireTick()
    end
    if isAttackSelf == true and fireTank ~= nil and fireTank.isSpace ~= true then
        if self.nextFire == 2 then
            self.nextFire = 1
            self.lFireIndex = self.lFireIndex - 1
        else
            self.nextFire = 2
            self.rFireIndex = self.rFireIndex - 1
        end
        
        self:fireTick()
    end
end

function battleScene:checkNeedShowEnd(battleEnd,fireTank)
    local delayAdd = 0
    if self:checkBattleEnd() == true then
        battleEnd = true
        if newGuidMgr:isNewGuiding() == true then
            self.endBtnItemMenu:setPosition(ccp(100000, 20))
        end
        if base.plane and base.plane == 1 and self.fjTb and SizeOfTable(self.fjTb) > 0 then
            if self.fjFireIndex >= self.fjFireIndexTotal then
                delayAdd = 1
            else
                battleEnd = false
            end
        end
    end
    if battleEnd == true and self.bsUtils:isOpenMecha() == true and self.bsUtils:checkTurnHasMechaReport(self.hhNum) == true then
        delayAdd = delayAdd + self.bsUtils:getCurTurnMechaReportLen(self.hhNum)
    end
    -- 飞艇是不是还有技能需要释放
    if battleEnd == true and (self.bsUtils:checkHasAirShipSkill_hhBeign(self.hhNum+1) == true or self.bsUtils:checkHasAirShipSkill_hhOver(self.hhNum) == true) then
        delayAdd = delayAdd + 3
    end
    if fireTank and fireTank.willDie == false and fireTank.isSpace == false then
        fireTank:showCircleLight()
    end
    if battleEnd == true then
        local function battleResult()
            if self.isBattleEnd == false then
                self.isBattleEnd = true
                if self.fireTimer ~= nil then
                    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
                end
                self:showResuil()
                newGuidMgr:toNextAfterDone()
            end
        end
        local delayTime = CCDelayTime:create((3 + delayAdd) / self.warSpeed) --延时两秒再弹出结束面板
        local delayfunc = CCCallFuncN:create(battleResult)
        local seq = CCSequence:createWithTwoActions(delayTime, delayfunc)
        self.container:runAction(seq)
    end
end

function battleScene:tick()
    
    if self.isBattleEnd == true then
        do
            return
        end
    end
    if newGuidMgr:isNewGuiding() == true then
        self.endBtnItemMenu:setTouchPriority(-322)
        self.endBtnItemMenu:setPosition(ccp(G_VisibleSize.width - self.endBtnItem:getContentSize().width, 20))
        
    else
        if self.endBtnItemMenu ~= nil then
            self.endBtnItemMenu:setTouchPriority(-203)
        end
    end
    
    if self.startFire == true then
        --这里正式启动战斗
        if self.battlePaused == true then
            
            do
                return
            end
        end
        
        G_log("开始战斗")
        local function fireTickHandler()
            self.fTickIndex = self.fTickIndex + 1
            local waitTime = 2
            if self.waitForPlane == true then
                waitTime = waitTime + 2
            end
            if self.fjWaitForFly then
                waitTime = waitTime + self.fjWaitForFly
            end
            waitTime = waitTime + self.waitForAiTime
            
            G_log("定时器1秒一次, fTickIndex, waitTime", self.fTickIndex, waitTime)
            G_log("self.waitForPlane, self.fjWaitForFly, self.waitForAiTime", self.waitForPlane, self.fjWaitForFly, self.waitForAiTime)
            G_log("是否可以继续开火", self.fTickIndex % (waitTime / self.warSpeed) == 0)
            if self.fTickIndex % (waitTime / self.warSpeed) == 0 then
                self.waitForAiTime = 0
                if self.fjIsFire and self.fjTb then
                    self.fjWaitForFly = nil
                    G_log("飞机开火")
                    self:fjFireTick()
                else
                    G_log("继续开火")
                    self:fireTick()
                end
            end
        end
        self.fireIndex = 1
        self.aiFireIndex = 1
        self.fireIndexTotal = #self.battleData
        self.aiFireIndexTotal = #self.aiBattleData
        G_log("fireTick调用, fireIndexTotal, aiFireIndexTotal", self.fireIndexTotal, self.aiFireIndexTotal)
        self:fireTick()
        self.fireTimer = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(fireTickHandler, 1, false)
        self.startFire = false
    end
    self.tickIndex = self.tickIndex + 1
    if self.otherWeatherType then
        self:addOtherWeatherByType(self.otherWeatherType)
    end
    for k, v in pairs(self.allT1) do
        v:tick()
        if v.bufShowMask then --
            if self.isNewBufShow == false then
                v.bufShowMask:setVisible(false)
            end
        end
    end
    for k, v in pairs(self.allT2) do
        v:tick()
        if v.bufShowMask then
            if self.isNewBufShow == false then
                v.bufShowMask:setVisible(false)
            end
        end
    end
end

function battleScene:takeSpecialShow(idx)--战斗画面内特殊技能显示方法 idx 1.加效果 2.去掉效果
    if idx == 1 then
        local bfsTb_1 = self.bfSkill[1]
        local bfsTb_2 = self.bfSkill[2]
        if self.bfSkill[1] ~= nil and SizeOfTable(self.bfSkill[1]) > 0 then
            local bufTb = {}
            for k, v in pairs(self.bfSkill[1]) do
                if v ~= "" then
                    local len = string.len(v)
                    for i = 1, len + 1, 2 do
                        local twoChar = string.sub(v, i, i + 1)
                        if twoChar ~= nil and tostring(twoChar) ~= nil then
                            self.allT1[k]:animationCtrlByType(twoChar)
                            self:setNewType(twoChar)
                        end
                    end
                    self.bfSkill[1][k] = ""-----------当这辆tank的技能全部使用完毕，置空
                end
            end
        end
        if self.bfSkill[2] ~= nil and SizeOfTable(self.bfSkill[2]) > 0 then
            for k, v in pairs(self.bfSkill[2]) do
                if v ~= "" then
                    local len = string.len(v)
                    for i = 1, len + 1, 2 do
                        local twoChar = string.sub(v, i, i + 1)
                        if twoChar ~= nil and tostring(twoChar) ~= nil then
                            self.allT2[k]:animationCtrlByType(twoChar)
                            self:setNewType(twoChar)
                        end
                    end
                    self.bfSkill[2][k] = ""
                end
            end
        end
    elseif idx == 2 then --去除技能特效
        local removIdx = nil
        for i = 1, #self.bfSkilledTb do
            if self.bfSkilledTb[i] == "AT" then----------判断是否是要删除的技能，如果有新技能需要判断 在里面添加即可
                for m, n in pairs(self.allT1) do
                    if m > 3 and n ~= nil then
                        n:animationCtrlByType("at")
                    end
                end
                for m, n in pairs(self.allT2) do
                    if m > 3 and n ~= nil then
                        n:animationCtrlByType("at")
                    end
                end
                table.remove(self.bfSkilledTb, i)
                i = i - 1
            elseif self.bfSkilledTb[i] == "CB" or self.bfSkilledTb[i] == "CC" or self.bfSkilledTb[i] == "CD" or self.bfSkilledTb[i] == "CH" or self.bfSkilledTb[i] == "CG" then
                local lowerType = string.lower(self.bfSkilledTb[i])
                local abSkillCfg = abilityCfg[lowerType][1]
                -- 如果turn=5，则第六回合移除
                if abSkillCfg and abSkillCfg.turn and self.hhNum == (abSkillCfg.turn + 1) then
                    for m, n in pairs(self.allT1) do
                        n:animationCtrlByType(lowerType)
                    end
                    for m, n in pairs(self.allT2) do
                        n:animationCtrlByType(lowerType)
                    end
                    table.remove(self.bfSkilledTb, i)
                    i = i - 1
                end
            end
        end
        
        if self.bfSkill then
            local isAllFaild = true
            for k, v in pairs(self.bfSkill) do
                for m, n in pairs(v) do
                    if n ~= "" then
                        isAllFaild = false
                    end
                end
            end
            if isAllFaild == true then
                self.bfSkill = nil
            end
        end
    end
end

-- 补给舰特殊buff处理逻辑
-- deadPos：死亡舰队的阵营  1或2
-- deadArea：死亡舰队的位置 123456
function battleScene:tenderBuffCheck(deadArea, deadPos)
    if base.tenderSwitch ~= 1 then
        do return end
    end
    if self.tenderBuffTb == nil then
        do return end
    end
    
    local function showOrHideBuffIcon(buffType, pos, areaTb)
        local shipTb = pos == 1 and self.allT2 or self.allT1
        for m, n in pairs(shipTb) do
            if areaTb[m] == true then
                n:animationCtrlByType(buffType)
            end
        end
    end
    -- 遍历两个阵营
    for k, v in pairs(self.tenderBuffTb) do
        local removeIdxTb = {}
        -- 遍历buff数据
        for kk, vv in pairs(v) do
            -- 判断回合数
            if vv.turn == self.hhNum then
                -- 是否需要判断舰队死亡
                if vv.deadPos ~= 0 and vv.deadArea ~= 0 then
                    -- print("########",vv.deadPos,deadPos,vv.deadArea,deadArea)
                    if (3 - vv.deadArea) == deadArea and vv.deadPos == deadPos then
                        showOrHideBuffIcon(vv.type, k, vv.area)
                        table.insert(removeIdxTb, kk)
                    end
                else
                    showOrHideBuffIcon(vv.type, k, vv.area)
                    table.insert(removeIdxTb, kk)
                end
            end
        end
        for i = #removeIdxTb, 1, -1 do
            table.remove(v, removeIdxTb[i])
        end
    end
end

function battleScene:setNewType(nType)--战斗逻辑内添加已使用过的技能type，为移除使用
    
    local isHas = false
    for k, v in pairs(self.bfSkilledTb) do
        if v == nType then
            isHas = true
            do break end
        end
    end
    if isHas == false then
        table.insert(self.bfSkilledTb, nType)
    end
end

function battleScene:showZWTick()
    if self.isBattleing == false then
        do
            return
        end
    end
    --if self.zwTickIndex%3==0 then
    --self:addZW(self.zwTickIndex)
    
    --end
    self.zwTickIndex = self.zwTickIndex + 1
end

--获取被开火坦克攻击的坦克
function battleScene:getBeAttackedTanks(fireTank, isSelectAll, battleData)
    local aimTanks
    local retTb = {}
    if fireTank.area == 1 then
        aimTanks = self.allT2
    else
        aimTanks = self.allT1
    end
    
    if isSelectAll ~= nil then
        
        for k = 1, 6 do
            if aimTanks[k] ~= nil and aimTanks[k].isSpace == false and aimTanks[k].willDie == false then
                table.insert(retTb, aimTanks[k])
            end
        end
        do
            return retTb
        end
    end
    
    local attackType = fireTank.attackType[fireTank.tankId] --攻击类型 1:单体 2:纵排 3:横排 6:全体 7 优先攻击后排
    local fireTankPos = fireTank.pos --开火的坦克在阵型中的位置
    if attackType == 1 then
        local tmpPos = (fireTankPos > 3 and (fireTankPos - 3) or fireTankPos)
        local orderTb = {}
        if tmpPos == 1 then
            orderTb = {1, 4, 2, 5, 3, 6}
        elseif tmpPos == 2 then
            orderTb = {2, 5, 3, 6, 1, 4}
        elseif tmpPos == 3 then
            orderTb = {3, 6, 2, 5, 1, 4}
        end
        for k, v in pairs(orderTb) do
            
            if aimTanks[v] ~= nil and aimTanks[v].isSpace == false and aimTanks[v].willDie == false then
                --retTb[v]=aimTanks[v]
                table.insert(retTb, aimTanks[v])
                do
                    break -- 只能取出一个数据
                end
            end
        end
    elseif attackType == 2 then
        local tmpPos = (fireTankPos > 3 and (fireTankPos - 3) or fireTankPos)
        local orderTb = {}
        if tmpPos == 1 then
            orderTb = {{1, 4}, {2, 5}, {3, 6}}
        elseif tmpPos == 2 then
            orderTb = {{2, 5}, {3, 6}, {1, 4}}
        elseif tmpPos == 3 then
            orderTb = {{3, 6}, {2, 5}, {1, 4}}
        end
        for k, v in pairs(orderTb) do
            if (aimTanks[v[1]] ~= nil and aimTanks[v[1]].isSpace == false and aimTanks[v[1]].willDie == false) or (aimTanks[v[2]] ~= nil and aimTanks[v[2]].isSpace == false and aimTanks[v[2]].willDie == false) then
                if aimTanks[v[1]] ~= nil and aimTanks[v[1]].isSpace == false and aimTanks[v[1]].willDie == false then
                    table.insert(retTb, aimTanks[v[1]])
                end
                if aimTanks[v[2]] ~= nil and aimTanks[v[2]].isSpace == false and aimTanks[v[2]].willDie == false then
                    table.insert(retTb, aimTanks[v[2]])
                end
                do
                    break -- 只能取出一组数据
                end
            end
        end
    elseif attackType == 3 then
        local tempTb = {{1, 4}, {2, 5}, {3, 6}}
        for k, v in pairs(tempTb) do
            if aimTanks[v[1]] ~= nil and aimTanks[v[1]].isSpace == false and aimTanks[v[1]].willDie == false then
                table.insert(retTb, aimTanks[v[1]])
            elseif aimTanks[v[2]] ~= nil and aimTanks[v[2]].isSpace == false and aimTanks[v[2]].willDie == false then
                table.insert(retTb, aimTanks[v[2]])
            end
        end
    elseif attackType == 6 then
        for k = 1, 6 do
            if aimTanks[k] ~= nil and aimTanks[k].isSpace == false and aimTanks[k].willDie == false then
                table.insert(retTb, aimTanks[k])
            end
        end
    -- elseif attackType == 7 then
    --     local tempTb = {{4, 1}, {5, 2}, {6, 3}}
    --     for k, v in pairs(tempTb) do
    --         if aimTanks[v[1]] ~= nil and aimTanks[v[1]].isSpace == false and aimTanks[v[1]].willDie == false then
    --             table.insert(retTb, aimTanks[v[1]])
    --         elseif aimTanks[v[2]] ~= nil and aimTanks[v[2]].isSpace == false and aimTanks[v[2]].willDie == false then
    --             table.insert(retTb, aimTanks[v[2]])
    --         end
    --     end
    else -- 特殊的不能确定攻击攻击位置的攻击方式（后端给传） 8 对敌方最高血量和最低血量的单位各攻击一次
        if battleData and SizeOfTable(battleData) > 0  then
            local tempTb = {}
            for k, v in pairs(battleData) do
                local strArr = Split(v, "-")
                if strArr and strArr[7] then
                    local attackPos = tonumber(strArr[7])
                    if attackPos > 0 then
                        table.insert(tempTb, attackPos)
                    end

                end
            end

            for k, v in pairs(tempTb) do
                if aimTanks[v] ~= nil and aimTanks[v].isSpace == false and aimTanks[v].willDie == false then
                    table.insert(retTb, aimTanks[v])
                end
            end
        end
    end
    return retTb
end

--添加命中效果
function battleScene:addMzEffect(area, pos, sp)
    -- local parentLayer
    -- local tankLayer
    -- if area==2 then  --左边
    --     parentLayer=self.bombLayer
    --     tankLayer=self.tankLayer
    -- else --右边
    --     parentLayer=self.bombLayer
    --     tankLayer=self.tankLayer
    -- end
    -- local worldPos=tankLayer:convertToWorldSpace(pos)
    -- local parentLayerPos=parentLayer:convertToNodeSpace(worldPos)
    -- sp:setPosition(parentLayerPos)
    -- parentLayer:addChild(sp)
    
    sp:setPosition(pos)
    self.bombLayer:addChild(sp)
end
--添加弹壳效果
function battleScene:addShellEffect(area, pos, sp)
    -- local parentLayer
    -- local tankLayer
    -- if area==2 then  --左边
    --     parentLayer=self.bombLayer
    --     tankLayer=self.tankLayer
    -- else --右边
    --     parentLayer=self.bombLayer
    --     tankLayer=self.tankLayer
    -- end
    -- local worldPos=tankLayer:convertToWorldSpace(pos)
    -- local parentLayerPos=parentLayer:convertToNodeSpace(worldPos)
    -- sp:setPosition(parentLayerPos)
    -- parentLayer:addChild(sp)
    
    sp:setPosition(pos)
    self.bombLayer:addChild(sp)
    
end

--添加开炮地面效果
function battleScene:addDustEffect(area, pos, sp)
    sp:setPosition(pos)
    self.traceLayer:addChild(sp)
end

--添加一个坑
function battleScene:addDig(area, pos, sp)
    sp:setPosition(pos)
    self.traceLayer:addChild(sp, 30)
    
end
--添加爆炸冒烟动画
function battleScene:addDie(area, pos, sp)
    sp:setPosition(pos)
    self.bombLayer:addChild(sp, 10)
end

function battleScene:addSubLife(area, pos, sp, bj)
    sp:setPosition(pos)
    self.topLayer:addChild(sp)
    sp:setScale(0.7)
    
    local function subMvEnd()
        sp:removeFromParentAndCleanup(true)
        sp = nil
    end
    --[[
    local function bjHandler()
        sp:setScale(1.4)
    end
    ]]
    local staPoint = pos
    local subMvTo = CCMoveTo:create(0.2 / self.warSpeed, ccp(staPoint.x, staPoint.y + 50))
    local delayTime = CCDelayTime:create(0.3 / self.warSpeed)
    local subMvTo2 = CCMoveTo:create(0.4 / self.warSpeed, ccp(staPoint.x, staPoint.y + 180))
    local subfunc = CCCallFuncN:create(subMvEnd);
    --local  bjfunc=CCCallFuncN:create(bjHandler);
    local fadeOut = CCFadeTo:create(0.4 / self.warSpeed, 0)
    local fadeArr = CCArray:create()
    fadeArr:addObject(subMvTo2)
    fadeArr:addObject(fadeOut)
    local spawn = CCSpawn:create(fadeArr)
    local acArr = CCArray:create()
    acArr:addObject(subMvTo)
    if bj == true then
        --acArr:addObject(bjfunc)
        local wzScaleTo = CCScaleTo:create(0.2 / self.warSpeed, 2)
        local wzScaleBack = CCScaleTo:create(0.2 / self.warSpeed, 1.3)
        acArr:addObject(wzScaleTo)
        acArr:addObject(wzScaleBack)
    end
    acArr:addObject(delayTime)
    acArr:addObject(spawn)
    acArr:addObject(subfunc)
    local subseq = CCSequence:create(acArr)
    sp:runAction(subseq)
    
end
function battleScene:addRestraintAni(area, pos, relativeNum)
    
    local tankLayer
    local sp = nil
    if area == 2 then
        tankLayer = self.tankLayer
        sp = CCSprite:createWithSpriteFrameName("atkAnimation_1.png")
    else --右边
        sp = CCSprite:createWithSpriteFrameName("defAnimation_1.png")
        tankLayer = self.tankLayer
    end
    sp:setScale(1.5)
    
    local metalSp = CCSprite:createWithSpriteFrameName("CircleEffect_1.png")
    local pzArr = CCArray:create()
    if area == 2 then
        for kk = 1, 13 do
            local nameStr = "atkAnimation_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
    else
        for kk = 1, 17 do
            local nameStr = "defAnimation_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
    end
    
    local animation = CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.08 / self.warSpeed)
    local animate = CCAnimate:create(animation)
    -- local worldPos=tankLayer:convertToWorldSpace(pos)
    sp:setPosition(pos)
    self.topLayer:addChild(sp)
    --[[
    local numStr=""
    local numLb=GetTTFLabel(numStr,30)
    if relativeNum>0 then
       numStr="+"..relativeNum.."%"
       numLb:setColor(G_ColorGreen)
    else
       numStr=relativeNum.."%"
       numLb:setColor(G_ColorRed)
    end
    numLb:setString(numStr)
    numLb:setPosition(worldPos)
    self.topLayer:addChild(numLb)
    local  function callFunLb()
        numLb:removeFromParentAndCleanup(true)
        numLb=nil
    end 
    local moveto = CCMoveTo:create(0.5/self.warSpeed,ccp(worldPos.x+80,worldPos.y))
    local  lbfunc=CCCallFuncN:create(callFunLb);
    local delay=CCDelayTime:create(0.5/self.warSpeed)
    local aniArr1=CCArray:create()
    aniArr1:addObject(moveto)
    aniArr1:addObject(delay)
    aniArr1:addObject(lbfunc)
    local seq1=CCSequence:create(aniArr1)
    numLb:runAction(seq1)
    ]]
    
    local function callFun()
        sp:removeFromParentAndCleanup(true)
        sp = nil
    end
    local subfunc = CCCallFunc:create(callFun);
    local aniArr = CCArray:create()
    aniArr:addObject(animate)
    aniArr:addObject(subfunc)
    local seq = CCSequence:create(aniArr)
    sp:runAction(seq)
    
end

-- 战斗动画播完之后的逻辑
function battleScene:showResuil()
    if newGuidMgr:checkIfForBidBattleResuil() == true then
        do
            return
        end
    end
    if self.tenderInfoSmallDialog ~= nil and self.tenderInfoSmallDialog.close then
        self.tenderInfoSmallDialog:close()
        self.tenderInfoSmallDialog = nil
    end
    local function callback()
        if newGuidMgr:checkIfEndBattle() == true then
            self:close()
            -- 下面代码实现了打完关卡后直接关闭所有关卡面板
            storyScene:disposeForNewGuid()
        else
            for k, v in pairs(base.commonDialogOpened_WeakTb) do
                if v and v.setDisplay then
                    v:setDisplay(true) --显示原有的所有smallDialog面板
                end
            end
            for k, v in pairs(G_SmallDialogDialogTb) do
                if v and v.setDisplay then
                    v:setDisplay(true) --显示原有的所有smallDialog面板
                end
            end
            -- 显示区域战地图界面
            if localWarMapScene then
                if localWarMapScene.setDisplay then
                    localWarMapScene:setDisplay(true)
                end
            end
            if self.serverWarType then
                if self.serverWarType == 1 and serverWarPersonalTeamScene and serverWarPersonalTeamScene.layerNum then
                    serverWarPersonalTeamScene:setVisible(true)
                elseif self.serverWarType == 2 and serverWarPersonalKnockOutScene and serverWarPersonalKnockOutScene.layerNum then
                    serverWarPersonalKnockOutScene:setVisible(true)
                end
            end
            if self.serverWarTeam == 1 then
                if serverWarTeamOutScene and serverWarTeamOutScene.layerNum then
                    serverWarTeamOutScene:setVisible(true)
                end
            end
            if (self.ecId or self.battleType == 45 or self.battleType == G_troopType_peakArena2 or self.battleType == G_FIGHT_TYPE_ETJTB) and self.closeResultPanelHandler then
                if self.battleType == 45 then
                    local isVictory = false
                    if self.battleReward == -1 then
                        isVictory = false
                    else
                        isVictory = true
                    end
                    self.closeResultPanelHandler(isVictory)
                else
                    self.closeResultPanelHandler()
                end
            end
            self:close()
            newGuidMgr:checkIfBattleContinue()
        end
        -- 显示第一次通过章节的奖励信息
        G_showChapterRewardDialog(10)
        if achievementVoApi and achievementVoApi:isOpen() == 1 then
            achievementVoApi:showWaitingPop()
        end
    end
    -- 重播结束特殊化处理
    if self.isReplay == true then
        -- 需要把结算小面板重新显示出来
        for k, v in pairs(base.commonDialogOpened_WeakTb) do
            if v and v.setDisplay then
                v:setDisplay(true) --显示原有的所有smallDialog面板
            end
        end
        for k, v in pairs(G_SmallDialogDialogTb) do
            if v and v.setDisplay then
                v:setDisplay(true) --显示原有的所有smallDialog面板
            end
        end
        -- 显示区域战地图界面
        if localWarMapScene then
            if localWarMapScene.setDisplay then
                localWarMapScene:setDisplay(true)
            end
        end
        -- for k, v in pairs(G_SmallDialogDialogTb) do
        --     -- 只显示结算面板
        --     if v and v.dialogNameStr == "battleResult" and v.setDisplay then
        --         v:setDisplay(true)
        --         do break end
        --     end
        -- end
        self:close()
        do return end
    end
    if self.isReport == true then
        callback()
        do return end
    end
    
    local isVictory
    local award
    local isFubenTmp = self.isFuben == true and true or nil
    if self.isFuben == true then
        if self.isWin and self.isWin == 1 then
            isVictory = true
        else
            isVictory = false
        end
        if self.battleReward and type(self.battleReward) == "table" and SizeOfTable(self.battleReward) then
            award = FormatItem(self.battleReward)
        end
        if isVictory == true then
            PlayEffect(audioCfg.battle_win)
        end
    elseif self.battleType == G_warDirector_battleType then
        if self.isWin == 1 then
            isVictory = true
        else
            isVictory = false
        end
        if self.battleReward and type(self.battleReward) == "table" and SizeOfTable(self.battleReward) then
            award = FormatItem(self.battleReward)
        end
    elseif self.battleType == 45 then --军团锦标赛战斗结算处理
        if self.battleReward == -1 then
            isVictory = false
        else
            isVictory = true
        end
        if isVictory == true then
            award = {{name = getlocal("championshipWar_Juan"), pic = "champ_juan.png", num = self.resultStar}}
            self.resultStar = self.resultStar / 3
        end
        
        --[[
        local diffId = self.initialData.diffId or 1 --个人战关卡难易程度
        local troops = self.initialData.troops or {{}, {}, {}, {}, {}, {}}--我方出战部队
        local dieTroops =  {{}, {}, {}, {}, {}, {}} --损失的部队
        if self.initialData.data and self.initialData.data.report then
          dieTroops = self.initialData.data.report.dietroops
        end
        if isVictory == false then --我方输了的话，部队全部损伤
          dieTroops = troops
        end
 
        local result = {star = self.resultStar / diffId, dieTroops = dieTroops, diffId = diffId, troops = troops}
        championshipWarVoApi:showPersonalWarBattleResultDialog(isVictory, result, false, 8, callback, self)
        ]]
    elseif self.battleType == 51 then --徽章活动副本
        award = {}
        for k, v in pairs(self.battleReward) do
            for k2, v2 in pairs(FormatItem(v)) do
                table.insert(award, v2)
            end
        end
        if self.isWin and self.isWin == 1 then
            isVictory = true
        else
            isVictory = false
        end
    elseif self.battleType == G_FIGHT_TYPE_4TH or self.battleType == G_troopType_peakArena2 or self.battleType == G_FIGHT_TYPE_tradeWar_pRob then
        award = {}
        local rdTb = FormatItem2(self.battleReward)
        for k2, v2 in pairs(rdTb) do
            table.insert(award, v2)
        end
        if self.isWin and self.isWin == 1 then
            isVictory = true
        else
            isVictory = false
        end
    
    else
        if self.isAttacker == true then
            if self.battleReward == -1 then
                isVictory = false
            else
                isVictory = true
                if self.battleReward and type(self.battleReward) == "table" and SizeOfTable(self.battleReward) then
                    if self.alienBattleData and type(self.alienBattleData) == "table" and self.alienBattleData.islandType then
                        if self.battleReward and self.battleReward.u and self.battleReward.u.r4 then
                            local num = tonumber(self.battleReward.u.r4) or 0
                            local resType = self.alienBattleData.islandType
                            if alienMineCfg and alienMineCfg.collect and alienMineCfg.collect[resType] and alienMineCfg.collect[resType].rate then
                                local rate = alienMineCfg.collect[resType].rate
                                self.battleReward.r = {}
                                self.battleReward.r["r"..resType] = math.floor(num * rate)
                            end
                        end
                    end
                    award = FormatItem(self.battleReward)
                end

                -- 军团盛宴的材料掉落
                if self.battleReward and type(self.battleReward) == "table" and self.battleReward.allianceDinner then
                    local rTb = FormatItem(self.battleReward.allianceDinner)
                    for k, v in pairs(rTb) do
                        table.insert(award, v)
                    end
                end

                if self.battleAcReward and type(self.battleAcReward) == "table" and SizeOfTable(self.battleAcReward) then
                    for k, v in pairs(self.battleAcReward) do
                        local typeAndKey = Split(k, "_")
                        if typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "zongzizuozhan" then
                            local mKey = typeAndKey[2]
                            if mKey == "z1" or mKey == "z2" or mKey == "z3" or mKey == "z4" then
                                local acDragonBFVo = activityVoApi:getActivityVo("zongzizuozhan")
                                if acDragonBFVo ~= nil and activityVoApi:isStart(acDragonBFVo) == true then
                                    table.insert(award, {name = getlocal("activity_dragonBF_"..mKey), num = tonumber(v), pic = "acDragonBF_"..mKey..".png", desc = "activity_dragonBF_"..mKey, type = "zongzizuozhan", index = SizeOfTable(award) + 1})
                                end
                            end
                        elseif acAutumnCarnivalVoApi then
                            local cfg = acAutumnCarnivalVoApi:getGiftCfgForShow()
                            if cfg then
                                local acCfg = cfg[k]
                                if acCfg then
                                    table.insert(award, {name = getlocal(acCfg.name), num = v, pic = acCfg.icon, desc = acCfg.des, id = nil, type = nil, index = SizeOfTable(award) + 1, key = nil, eType = nil, equipId = nil})
                                end
                            end
                        end
                    end
                end
                if self.battleAcReward and self.battleAcReward.egg2 then
                    table.insert(award, {name = getlocal("activity_searchEasterEgg_egg2"), num = self.battleAcReward.egg2, pic = "searchEasterEgg2.png", desc = getlocal("activity_searchEasterEgg_egg2"), type = "egg", index = SizeOfTable(award) + 1})
                elseif self.getEgg and self.getEgg.egg2 then
                    table.insert(award, {name = getlocal("activity_searchEasterEgg_egg2"), num = self.getEgg.egg2, pic = "searchEasterEgg2.png", desc = getlocal("activity_searchEasterEgg_egg2"), type = "egg", index = SizeOfTable(award) + 1})
                end
                
                local passReward, extratype = checkPointVoApi:getPassReward()
                if passReward ~= nil then
                    if extratype == nil or extratype == 0 then
                        local reward = FormatItem(passReward)
                        if reward then
                            for k, v in pairs(reward) do
                                local isHad = false
                                for k1, v1 in pairs(award) do
                                    if v1.type == v.type and v1.key == v.key and v1.id == v.id then
                                        v1.num = v1.num + v.num
                                        isHad = true
                                        break
                                    end
                                end
                                if isHad == false then
                                    table.insert(award, v)
                                end
                            end
                        end
                    end
                end
                
            end
        else
            if self.battleReward ~= -1 then
                isVictory = false
            else
                isVictory = true
            end
        end
        
        -- 异星武器 掠夺战斗结果
        if self.battleType == 8 then
            if self.isWin and self.isWin == 1 then
                isVictory = true
            else
                isVictory = false
            end
        end
        if isVictory == true then
            PlayEffect(audioCfg.battle_win)
        end
    end
    -- 夺海奇兵 有自己的结算面板
    if self.battleType == G_killRace_battleType then
        if killRaceVoApi then
            local layerNum = 7
            killRaceVoApi:showKillRaceBattleResultDialog(layerNum, self.initialData, isVictory, callback)
        end

    elseif self.battleType == G_RescueOperation_battleType then 
        if isVictory == true then
            eventDispatcher:dispatchEvent("ac_yjxd_refresh_map")
            -- 显示结算面板
            if acYjxdVoApi then
                if acYjxdVoApi:getCileiIsBoss() == true then
                    eventDispatcher:dispatchEvent("ac_yjxd_refresh_loseAndwinBack")
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdResultDialog"
                    local td = acYjxdResultDialog:new()
                    td:setData(1)
                    local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_report"), true, self.zOrder+1);
                    sceneGame:addChild(dialog, self.zOrder + 1)
                    self:close()
                else
                    smallDialog:showBattleResultDialog("battle_result_bg.png", CCSizeMake(600, 400), CCRect(0, 0, 400, 350), CCRect(315, 108, 1, 1), isVictory, callback, true, self.zOrder and self.zOrder + 2 or 7, award, self.resultStar, isFubenTmp, self.battleType, self.initialData, self.demage,{lv=self.curLv,fw=self.fw})
                end
            else
                smallDialog:showBattleResultDialog("battle_result_bg.png", CCSizeMake(600, 400), CCRect(0, 0, 400, 350), CCRect(315, 108, 1, 1), isVictory, callback, true, self.zOrder and self.zOrder + 2 or 7, award, self.resultStar, isFubenTmp, self.battleType, self.initialData, self.demage,{lv=self.curLv,fw=self.fw})
            end
            if acYjxdVoApi:getCileiIsBoss() == false then

                require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdBuffAndHeroDialog"
                local td = acYjxdBuffAndHeroDialog:new()
                local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_select"), true, self.zOrder);
                sceneGame:addChild(dialog, self.zOrder)
            end
        else
            eventDispatcher:dispatchEvent("ac_yjxd_refresh_loseAndwinBack")
            require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdResultDialog"
            local td = acYjxdResultDialog:new()
            td:setData(2)
            local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_report"), true, self.zOrder+1);
            sceneGame:addChild(dialog, self.zOrder + 1)
            self:close()
        end
    elseif self.battleType == G_FIGHT_TYPE_ZZZJ then
        if self.battleReward == 1 then
            isVictory = true
          else
            isVictory = false
          end  
          local layerNum = 7    
          warTaleVoApi:showBattleResultDialog(layerNum,isVictory, callback)
    else
        -- 显示结算面板
        smallDialog:showBattleResultDialog("battle_result_bg.png", CCSizeMake(600, 400), CCRect(0, 0, 400, 350), CCRect(315, 108, 1, 1), isVictory, callback, true, self.zOrder and self.zOrder + 2 or 7, award, self.resultStar, isFubenTmp, self.battleType, self.initialData, self.demage,{lv=self.curLv,fw=self.fw})
    end
end

function battleScene:stopAction()
    --CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.scheIndex) --停止计时器
    if self.fireTimer ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
    end
    -- self.l_grossLayer:stopAllActions()
    -- self.r_grossLayer:stopAllActions()
    -- -- self.traceLayer:stopAllActions()
    -- self.traceLayer:stopAllActions()
    
    for k, v in pairs(self.allT1) do
        v.container:setVisible(false)
    end
    for k, v in pairs(self.allT2) do
        v.container:setVisible(false)
    end
end

function battleScene:isBattleFinished()
    local allDie = true -- 任意一侧是否全灭了
    for k, v in pairs(self.allT1) do
        if v.isSpace == false and v.willDie == false then
            allDie = false
            do break end
        end
    end
    -- 右侧船全灭，判断右侧机甲是否存活
    if allDie == true then
        self:addWholeSkillEff(true, {sid="s7",shieldNum={-1, -1}})
    end
    if self.bsUtils:checkMechaAlive(1) == true then
        allDie = false
    end
    if allDie == true then
        return allDie
    end

    allDie = true
    for k, v in pairs(self.allT2) do
        if v.isSpace == false and v.willDie == false then
            allDie = false
            do break end
        end
    end
    if allDie == true then
        self:addWholeSkillEff(false, {sid="s7",shieldNum={-1, -1}})
    end
    if self.bsUtils:checkMechaAlive(2) == true then
        allDie = false
    end
    return allDie
end

--添加绿地
function battleScene:addLD(idx)
    --左边
    local ldSp = CCSprite:createWithSpriteFrameName("d_1.png")
    ldSp:setAnchorPoint(ccp(0.5, 0.5))
    winPos = ccp(600, G_VisibleSize.height * 0.7)
    
    self.traceLayer:addChild(ldSp)
    
    local layerPos = self.traceLayer:convertToNodeSpace(winPos)
    ldSp:setPosition(layerPos)
    --右边
    
end
function battleScene:addZW(idx)
    
    if idx % 5 == 0 then
        local treeIndex = 0
        for i = 1, 4 do
            treeIndex = math.ceil((deviceHelper:getRandom() / 100) * 4)
            
            if treeIndex == 0 then
                treeIndex = 1
            end
            local zwSp = CCSprite:createWithSpriteFrameName("zawu_"..self.zwTreeTb[treeIndex] .. ".png")
            zwSp:setAnchorPoint(ccp(0.5, 0))
            local winPos
            local randNum
            if i == 1 then --左上边
                randNum = math.ceil((deviceHelper:getRandom() / 100) * 60)
                winPos = ccp(310 - randNum, G_VisibleSize.height * 0.7 - 120)
                randNum = 120 - randNum
            elseif i == 2 then --左下边
                randNum = math.ceil((deviceHelper:getRandom() / 100) * 50)
                winPos = ccp(640 + 80 + randNum, G_VisibleSize.height * 0.25 - 110)
                
            elseif i == 3 then --右上边
                randNum = math.ceil((deviceHelper:getRandom() / 100) * 50)
                winPos = ccp(-60 - randNum, G_VisibleSize.height * 0.7 + 20)
                randNum = 100 - randNum
            else --右下边
                randNum = math.ceil((deviceHelper:getRandom() / 100) * 50)
                winPos = ccp(640 - 200 + randNum, G_VisibleSize.height * 0.25 + 20)
            end
            local layerPos
            randNum = randNum + 20
            if i == 1 then
                layerPos = self.traceLayer:convertToNodeSpace(winPos)
                self.traceLayer:addChild(zwSp, randNum)
            elseif i == 2 then
                layerPos = self.bombLayer:convertToNodeSpace(winPos)
                self.bombLayer:addChild(zwSp, randNum)
            elseif i == 3 then
                layerPos = self.traceLayer:convertToNodeSpace(winPos)
                self.traceLayer:addChild(zwSp, randNum)
            else
                layerPos = self.bombLayer:convertToNodeSpace(winPos)
                self.bombLayer:addChild(zwSp, randNum)
            end
            zwSp:setPosition(layerPos)
            
            local function removeZWHandler()
                zwSp:removeFromParentAndCleanup(true)
                zwSp = nil
            end
            local ccdelay = CCDelayTime:create(5 / self.warSpeed)
            local ffunc = CCCallFuncN:create(removeZWHandler)
            local fseq = CCSequence:createWithTwoActions(ccdelay, ffunc)
            zwSp:runAction(fseq)
        end
    end
    
    if idx % 4 == 0 then --添加破旧房屋
        for i = 1, 1 do
            local zIndex = math.ceil((deviceHelper:getRandom() / 100) * 7)
            if zIndex == 0 then
                zIndex = 1
            end
            local zwSp = CCSprite:createWithSpriteFrameName("zawu_"..zIndex..".png")
            zwSp:setAnchorPoint(ccp(0.5, 0))
            local winPos
            local randNum
            if i == 1 then --左上边
                randNum = math.ceil((deviceHelper:getRandom() / 100) * 60)
                winPos = ccp(310 - randNum, G_VisibleSize.height * 0.7 - 30)
                
            elseif i == 2 then --左下边
                randNum = math.ceil((deviceHelper:getRandom() / 100) * 50)
                winPos = ccp(640 + 80 + randNum, G_VisibleSize.height * 0.25 - 110)
                
            elseif i == 3 then --右上边
                randNum = math.ceil((deviceHelper:getRandom() / 100) * 50)
                winPos = ccp(-60 - randNum, G_VisibleSize.height * 0.7 + 20)
                randNum = 100 - randNum
            else --右下边
                randNum = math.ceil((deviceHelper:getRandom() / 100) * 50)
                winPos = ccp(640 - 300 + randNum, G_VisibleSize.height * 0.25 + 50)
            end
            local layerPos
            randNum = randNum + 20
            if i == 1 then
                layerPos = self.traceLayer:convertToNodeSpace(winPos)
                self.traceLayer:addChild(zwSp, 18)
            elseif i == 2 then
                layerPos = self.bombLayer:convertToNodeSpace(winPos)
                self.bombLayer:addChild(zwSp, 18)
            elseif i == 3 then
                layerPos = self.traceLayer:convertToNodeSpace(winPos)
                self.traceLayer:addChild(zwSp, randNum)
            else
                layerPos = self.bombLayer:convertToNodeSpace(winPos)
                self.bombLayer:addChild(zwSp, randNum)
            end
            zwSp:setPosition(layerPos)
            
            local function removeZWHandler()
                zwSp:removeFromParentAndCleanup(true)
                zwSp = nil
            end
            local ccdelay = CCDelayTime:create(5 / self.warSpeed)
            local ffunc = CCCallFuncN:create(removeZWHandler)
            local fseq = CCSequence:createWithTwoActions(ccdelay, ffunc)
            zwSp:runAction(fseq)
        end
        
    end
end

function battleScene:close()
    if self.isFuben == true then
        require "luascript/script/game/scene/scene/allianceFubenScene"
        allianceFubenScene:setShowWhenEndBattle()
        -- if G_WeakTb.allianceDialog then
        --     G_WeakTb.allianceDialog:setDisplay(true)
        -- end
    else
        storyScene:setShowWhenEndBattle()
        if storyScene.checkPointDialog[1] ~= nil then
            storyScene.checkPointDialog[1]:setShow()
        end
    end
    if self.displayFlag == true then
        for k,v in pairs(base.commonDialogOpened_WeakTb) do
            if(v and v.setDisplayOld)then
                v:setDisplayOld(true) --显示原有的所有commonDialog面板
                v:setDisplay(true)
            end
        end
    end

    --[[
    if self.scheIndex ~= nil then
      CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.scheIndex) --停止计时器
    end
    ]] 
    if self.fireTimer ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
    end
    if self.container ~= nil then
        self.container:removeFromParentAndCleanup(true)
    end
    if self.UIContainer ~= nil then
        self.UIContainer:removeFromParentAndCleanup(true)
    end
    self:dispose()

    if G_getCache("hcgc_task_guid11")=="true" then
        hcgcGuide:toNextStep(11, 8, "hcgc_task_guid11")
    end
end

function battleScene:fastTick()
    if self.enterBattleScene == false then
        do
            return
        end
    end
    if self.canTick==false then
        if self.bsUtils and self.bsUtils:getShakeStatus() == true then
            self:runShakeAction()
        end
        do return end
    end
    self.fastTickIndex = self.fastTickIndex + 1
    self:tick()
    if self.fastTickIndex % 2 == 0 then
        do
            return
        end
    end
    self:runShakeAction()
    
    -- if self.r_ShakeStTime~=0 and (curTime-self.r_ShakeStTime)<=1000 then
    --      self.r_isShakeing=true
    --      local rndx =5-(deviceHelper:getRandom()/100)*10
    --      local rndy =5-(deviceHelper:getRandom()/100)*10
    --      self.r_container:setPosition(ccp(rndx,rndy))
    -- else
    --      if self.r_isShakeing==true then
    --          self.r_container:setPosition(ccp(0,0))
    --          self.r_isShakeing=false
    --      end
    -- end
    -- if self.l_ShakeStTime~=0 and (curTime-self.l_ShakeStTime)<=1000 then
    --      self.l_isShakeing=true
    --      local rndx =5-(deviceHelper:getRandom()/100)*10
    --      local rndy =5-(deviceHelper:getRandom()/100)*10
    --      self.l_container:setPosition(ccp(rndx,rndy))
    -- else
    --      if self.l_isShakeing==true then
    --          self.l_container:setPosition(ccp(0,0))
    --          self.l_isShakeing=false
    --      end
    -- end
end

function battleScene:runShakeAction()

    local curTime = G_getCurDeviceMillTime()
    if self.ShakeStTime ~= 0 and (curTime - self.ShakeStTime) <= 1500 then
        self.isShakeing = true
        local rndx = 3 - (deviceHelper:getRandom() / 100) * 10
        local rndy = 3 - (deviceHelper:getRandom() / 100) * 10
        self.container:setPosition(ccp(rndx, rndy))
    else
        if self.isShakeing == true then
            self.container:setPosition(ccp(0, 0))
            self.isShakeing = false
            self.bsUtils:setShakeStatus(false)
        end
    end
end

function battleScene:mapShake(area)
    -- if area==1 then
    --      self.r_ShakeStTime=G_getCurDeviceMillTime()
    -- else
    --      self.l_ShakeStTime=G_getCurDeviceMillTime()
    -- end
    self.ShakeStTime = G_getCurDeviceMillTime()
end

-- 移除星星的粒子特效
function battleScene:removeStarParticle()
    if self.playStarParticleTb then
        for k, v in pairs(self.playStarParticleTb) do
            v:removeFromParentAndCleanup(true)
            self.playStarParticleTb[k] = nil
        end
        self.playStarParticleTb = nil
    end
end

-- 新的星星特效
function battleScene:showStarAniNew(parent, m_starnum)
    
    local starheight = parent:getContentSize().height / 2 - 135;
    
    local xOff = 0
    local leftStarPosX = 18
    
    local star1 = CCSprite:createWithSpriteFrameName("battle_result_star_black.png");
    star1:ignoreAnchorPointForPosition(false);
    star1:setAnchorPoint(ccp(0.5, 0.5));
    star1:setPosition(ccp(parent:getContentSize().width / 2 - 115 - xOff, starheight + leftStarPosX));
    star1:setScale(0.8);
    parent:addChild(star1);
    
    local star2 = CCSprite:createWithSpriteFrameName("battle_result_star_black.png");
    star2:ignoreAnchorPointForPosition(false);
    star2:setAnchorPoint(ccp(0.5, 0.5));
    star2:setScale(0.8);
    star2:setPosition(ccp(parent:getContentSize().width / 2 - xOff, starheight));
    parent:addChild(star2);
    
    local star3 = CCSprite:createWithSpriteFrameName("battle_result_star_black.png");
    star3:ignoreAnchorPointForPosition(false);
    star3:setAnchorPoint(ccp(0.5, 0.5));
    star3:setPosition(ccp(parent:getContentSize().width / 2 + 115 - xOff, starheight + leftStarPosX));
    star3:setScale(0.8);
    parent:addChild(star3);
    
    local star1_1 = CCSprite:createWithSpriteFrameName("battle_result_star.png");
    star1_1:ignoreAnchorPointForPosition(false);
    star1_1:setAnchorPoint(ccp(0.5, 0.5));
    star1_1:setPosition(ccp(parent:getContentSize().width / 2 - 115 - xOff, starheight + leftStarPosX));
    star1_1:setScale(0.8);
    star1_1:setVisible(false);
    parent:addChild(star1_1);
    
    local star2_1 = CCSprite:createWithSpriteFrameName("battle_result_star.png");
    star2_1:ignoreAnchorPointForPosition(false);
    star2_1:setAnchorPoint(ccp(0.5, 0.5));
    star2_1:setScale(0.8);
    star2_1:setPosition(ccp(parent:getContentSize().width / 2 - xOff, starheight));
    star2_1:setVisible(false);
    star2_1:setTag(-10000);
    parent:addChild(star2_1);
    
    local star3_1 = CCSprite:createWithSpriteFrameName("battle_result_star.png");
    star3_1:ignoreAnchorPointForPosition(false);
    star3_1:setAnchorPoint(ccp(0.5, 0.5));
    star3_1:setPosition(ccp(parent:getContentSize().width / 2 + 115 - xOff, starheight + leftStarPosX));
    star3_1:setScale(0.8);
    star3_1:setTag(-11000);
    star3_1:setVisible(false);
    parent:addChild(star3_1);
    
    -- 星星爆炸特效
    local function addStarBombFunc(object)
        local starSp = tolua.cast(object, "CCSprite")
        local bombParticle = CCParticleSystemQuad:create("public/btnParticle/starBombParticle.plist")
        bombParticle.positionType = kCCPositionTypeFree
        bombParticle:setPosition(ccp(starSp:getContentSize().width / 2, starSp:getContentSize().height / 2))
        starSp:addChild(bombParticle, 1)
        
        local lightParticle = CCParticleSystemQuad:create("public/btnParticle/starBgParticle.plist")
        lightParticle.positionType = kCCPositionTypeFree
        lightParticle:setPosition(ccp(starSp:getContentSize().width / 2, starSp:getContentSize().height / 2))
        starSp:addChild(lightParticle, -1)
    end
    
    local function playMusic()
        PlayEffect(audioCfg.battle_star)
    end
    
    local spcArr = CCArray:create()
    
    for kk = 1, 5 do
        local nameStr = "battle_result_star.png" --"star_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        spcArr:addObject(frame)
    end
    
    local animation = CCAnimation:createWithSpriteFrames(spcArr)
    animation:setRestoreOriginalFrame(true);
    animation:setDelayPerUnit(0.6 / self.warSpeed / 8)
    local animate = CCAnimate:create(animation)
    local starTime = 0.1;
    
    local scaleTo = CCScaleTo:create(0, 0.8);
    local scaleBy = CCScaleBy:create(starTime / self.warSpeed, 0.8 * 0.8);
    local fadeTo = CCFadeTo:create(starTime / self.warSpeed, 255);
    
    local carray = CCArray:create()
    carray:addObject(animate)
    carray:addObject(scaleTo)
    local spa = CCSpawn:create(carray)
    -- local spa = scaleTo
    
    local carray1 = CCArray:create()
    carray1:addObject(scaleBy)
    carray1:addObject(fadeTo)
    local spa2 = CCSpawn:create(carray1)
    local block1 = CCScaleTo:create(0, 0.8);
    local block2 = CCFadeTo:create(0, 255);
    star1_1:setVisible(true);
    star1_1:setScale(3 * 0.8);
    star1_1:setOpacity(125);
    
    local function createBlockActionStarTwo()
        local starTime = 0.1;
        star2_1 : setVisible(true);
        star2_1 : setScale(3);
        star2_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, 1);
        local scaleBy = CCScaleTo:create(starTime / self.warSpeed, 0.8);
        local fadeTo = CCFadeTo:create(starTime / self.warSpeed, 125);
        
        local carray = CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa = CCSpawn:create(carray)
        
        local carray1 = CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2 = CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, 0.8);
        local block2 = CCFadeTo:create(0, 255);
        
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local addStarBombCall = CCCallFuncN:create(addStarBombFunc)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(callFuncmusic)
        carray3:addObject(addStarBombCall)
        local spa3 = CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local seq = CCSequence:create(acArr)
        star2_1:runAction(seq);
        
    end
    
    local function createBlock3InBlock3()
        local starTime = 0.1;
        star3_1 : setVisible(true);
        star3_1 : setScale(3 * 0.8);
        star3_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, 1);
        local scaleBy = CCScaleTo:create(starTime / self.warSpeed, 0.8 * 0.8);
        local fadeTo = CCFadeTo:create(starTime / self.warSpeed, 125);
        
        local carray = CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa = CCSpawn:create(carray)
        
        local carray1 = CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2 = CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, 0.8);
        local block2 = CCFadeTo:create(0, 255);
        
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local addStarBombCall = CCCallFuncN:create(addStarBombFunc)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(addStarBombCall)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local seq = CCSequence:create(acArr)
        star3_1:runAction(seq);
        
    end
    
    local function createBlockActionStarThree()
        local starTime = 0.1;
        star2_1 : setVisible(true);
        star2_1 : setScale(3);
        star2_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, 1);
        local scaleBy = CCScaleTo:create(starTime / self.warSpeed, 0.8);
        local fadeTo = CCFadeTo:create(starTime / self.warSpeed, 125);
        
        local carray = CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa = CCSpawn:create(carray)
        
        local carray1 = CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2 = CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, 0.8);
        local block2 = CCFadeTo:create(0, 255);
        
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local addStarBombCall = CCCallFuncN:create(addStarBombFunc)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(addStarBombCall)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local callFunc = CCCallFunc:create(createBlock3InBlock3)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        star2_1:runAction(seq);
        
    end
    
    if m_starnum == 1 then
        
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        
        local addStarBombCall = CCCallFuncN:create(addStarBombFunc)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(addStarBombCall)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local seq = CCSequence:create(acArr)
        star1_1:runAction(seq);
        
    elseif m_starnum == 2 then
        
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local addStarBombCall = CCCallFuncN:create(addStarBombFunc)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(addStarBombCall)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local callFunc = CCCallFunc:create(createBlockActionStarTwo)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        star1_1:runAction(seq);
        
    elseif m_starnum == 3 then
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local addStarBombCall = CCCallFuncN:create(addStarBombFunc)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(addStarBombCall)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local callFunc = CCCallFunc:create(createBlockActionStarThree)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        star1_1:runAction(seq);
        
    end
end

function battleScene:showStarAni(parent, m_starnum)
    
    self:showStarAniNew(parent, m_starnum)
    do return end

    --[[
    local parent=CCSprite:createWithSpriteFrameName("SuccessHeader.png");
    parent:setPosition(320,480)
    sceneGame:addChild(parent,99)
    ]]
    
    local starheight = parent:getContentSize().height / 2 + 30;
    
    local star1 = CCSprite:createWithSpriteFrameName("gameoverstar_black.png");
    star1:ignoreAnchorPointForPosition(false);
    star1:setAnchorPoint(ccp(0.5, 0.5));
    star1:setPosition(ccp(parent:getContentSize().width / 2 - 100, starheight));
    star1:setScale(0.8);
    parent:addChild(star1);
    
    local star2 = CCSprite:createWithSpriteFrameName("gameoverstar_black.png");
    star2:ignoreAnchorPointForPosition(false);
    star2:setAnchorPoint(ccp(0.5, 0.5));
    star2:setPosition(ccp(parent:getContentSize().width / 2, starheight));
    parent:addChild(star2);
    
    local star3 = CCSprite:createWithSpriteFrameName("gameoverstar_black.png");
    star3:ignoreAnchorPointForPosition(false);
    star3:setAnchorPoint(ccp(0.5, 0.5));
    star3:setPosition(ccp(parent:getContentSize().width / 2 + 100, starheight));
    star3:setScale(0.8);
    parent:addChild(star3);
    
    local star1_1 = CCSprite:createWithSpriteFrameName("gameoverstar_gray.png");
    star1_1:ignoreAnchorPointForPosition(false);
    star1_1:setAnchorPoint(ccp(0.5, 0.5));
    star1_1:setPosition(ccp(parent:getContentSize().width / 2 - 100, starheight));
    star1_1:setScale(0.8);
    star1_1:setVisible(false);
    parent:addChild(star1_1);
    
    local star2_1 = CCSprite:createWithSpriteFrameName("gameoverstar_gray.png");
    star2_1:ignoreAnchorPointForPosition(false);
    star2_1:setAnchorPoint(ccp(0.5, 0.5));
    star2_1:setPosition(ccp(parent:getContentSize().width / 2, starheight));
    star2_1:setVisible(false);
    star2_1:setTag(-10000);
    parent:addChild(star2_1);
    
    local star3_1 = CCSprite:createWithSpriteFrameName("gameoverstar_gray.png");
    star3_1:ignoreAnchorPointForPosition(false);
    star3_1:setAnchorPoint(ccp(0.5, 0.5));
    star3_1:setPosition(ccp(parent:getContentSize().width / 2 + 100, starheight));
    star3_1:setScale(0.8);
    star3_1:setTag(-11000);
    star3_1:setVisible(false);
    parent:addChild(star3_1);
    
    local function playMusic()
        PlayEffect(audioCfg.battle_star)
    end
    
    local spcArr = CCArray:create()
    
    for kk = 1, 10 do
        local nameStr = "star_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        spcArr:addObject(frame)
    end
    
    local animation = CCAnimation:createWithSpriteFrames(spcArr)
    animation:setRestoreOriginalFrame(true);
    animation:setDelayPerUnit(0.6 / self.warSpeed / 10)
    local animate = CCAnimate:create(animation)
    local starTime = 0.1;
    
    local scaleTo = CCScaleTo:create(0, 0.8);
    local scaleBy = CCScaleBy:create(starTime / self.warSpeed, 0.8 * 0.8);
    local fadeTo = CCFadeTo:create(starTime / self.warSpeed, 255);
    
    local carray = CCArray:create()
    carray:addObject(animate)
    carray:addObject(scaleTo)
    local spa = CCSpawn:create(carray)
    
    local carray1 = CCArray:create()
    carray1:addObject(scaleBy)
    carray1:addObject(fadeTo)
    local spa2 = CCSpawn:create(carray1)
    local block1 = CCScaleTo:create(0, 0.8);
    local block2 = CCFadeTo:create(0, 255);
    star1_1:setVisible(true);
    star1_1:setScale(3 * 0.8);
    star1_1:setOpacity(125);
    
    local function createBlockActionStarTwo()
        local starTime = 0.1;
        star2_1 : setVisible(true);
        star2_1 : setScale(3);
        star2_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, 1);
        local scaleBy = CCScaleTo:create(starTime / self.warSpeed, 0.8);
        local fadeTo = CCFadeTo:create(starTime / self.warSpeed, 125);
        
        local carray = CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa = CCSpawn:create(carray)
        
        local carray1 = CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2 = CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, 1);
        local block2 = CCFadeTo:create(0, 255);
        
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local seq = CCSequence:create(acArr)
        star2_1:runAction(seq);
        
    end
    
    local function createBlock3InBlock3()
        local starTime = 0.1;
        star3_1 : setVisible(true);
        star3_1 : setScale(3 * 0.8);
        star3_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, 1);
        local scaleBy = CCScaleTo:create(starTime / self.warSpeed, 0.8 * 0.8);
        local fadeTo = CCFadeTo:create(starTime / self.warSpeed, 125);
        
        local carray = CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa = CCSpawn:create(carray)
        
        local carray1 = CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2 = CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, 0.8);
        local block2 = CCFadeTo:create(0, 255);
        
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local seq = CCSequence:create(acArr)
        star3_1:runAction(seq);
        
    end
    
    local function createBlockActionStarThree()
        local starTime = 0.1;
        star2_1 : setVisible(true);
        star2_1 : setScale(3);
        star2_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, 1);
        local scaleBy = CCScaleTo:create(starTime / self.warSpeed, 0.8);
        local fadeTo = CCFadeTo:create(starTime / self.warSpeed, 125);
        
        local carray = CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa = CCSpawn:create(carray)
        
        local carray1 = CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2 = CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, 1);
        local block2 = CCFadeTo:create(0, 255);
        
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local callFunc = CCCallFunc:create(createBlock3InBlock3)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        star2_1:runAction(seq);
        
    end
    
    if m_starnum == 1 then
        
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local seq = CCSequence:create(acArr)
        star1_1:runAction(seq);
        
    elseif m_starnum == 2 then
        
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local callFunc = CCCallFunc:create(createBlockActionStarTwo)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        star1_1:runAction(seq);
        
    elseif m_starnum == 3 then
        local acArr = CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local callFuncmusic = CCCallFunc:create(playMusic)
        local carray3 = CCArray:create()
        carray3:addObject(spa)
        carray3:addObject(callFuncmusic)
        local spa3 = CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local callFunc = CCCallFunc:create(createBlockActionStarThree)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        star1_1:runAction(seq);
        
    end
    
end

function battleScene:checkIsAttackSelf(btdata)
    local isAttackSelf, realAttackData, islunkong, isSingleData = false, nil, false, false
    if btdata and btdata[1] then
        realAttackData = {}
        local index = 0
        for k, v in pairs(btdata) do
            local effectTB = Split(v, "-")
            local firstData = effectTB[1]
            if firstData ~= nil then
                if string.sub(firstData, 1, 1) == "D" then
                    isAttackSelf = true
                    effectTB[1] = string.sub(firstData, 2)
                    realAttackData[k] = effectTB[1] .. "-"..effectTB[2]
                elseif string.len(firstData) >= 2 and string.sub(firstData, 1, 2) == "AY" then
                    isAttackSelf = true
                    effectTB[1] = string.sub(firstData, 3)
                    realAttackData[k] = effectTB[1] .. "-"..effectTB[2]
                elseif tostring(firstData) ~= nil and tostring(firstData) == "*" then
                    index = index + 1
                    isSingleData = true
                end
            end
        end
        if index == SizeOfTable(btdata) then
            islunkong = true
        end
        return isAttackSelf, realAttackData, islunkong, isSingleData
    else
        local effectTB = Split(btdata, "-")
        local firstData = effectTB[1]
        if firstData ~= nil then
            if string.sub(firstData, 1, 1) == "D" then
                isAttackSelf = true
                effectTB[1] = string.sub(firstData, 2)
                return isAttackSelf, effectTB[1] .. "-"..effectTB[2], false
            elseif tostring(firstData) ~= nil and tostring(firstData) == "*" then
                return isAttackSelf, nil, true, true
            end
        end
        return isAttackSelf, nil, false
    end
end

function battleScene:checkAnimEffectByData(btdata) --根据后台返回的数据得出双方具体的技能动画效果
    if btdata == nil then
        do
            return nil, nil, nil
        end
    end
    local effectTB = Split(btdata, "-")
    

    if #effectTB >= 3 then --只有包含第3位的才可能有技能效果
        local effectData = effectTB[3]
        local effectData2 = effectTB[4]
        local effectData3 = effectTB[5]  -- 如果没有飞艇相关的数据的话，第五位需要做个占位
        local effectData4 = effectTB[6] -- 军装7件套特战护卫舰技能（额外攻击次数造成的伤害值
        local effectData8 = effectTB[8] -- 机甲m6的技能，别的技能也可以走这里通用,格式为两个字母的技能，多个技能&拼接，支持技能后面带参数 ms&HD_1.158.280
        local attackerData = {}
        local beattackerData = {}
        local isAttackers = true
        local asSkillInfo-- 飞艇的技能数据
        local bjzd = 0
        local extraHurtInfo
        if effectTB[1] == "*" then
            if self.skillCD[effectData] and fireTank then
                fireTank.beSkillCD[effectData] = 1
            else
                table.insert(attackerData, effectData)
            end
        else
            for i = 1, string.len(effectData), 1 do
                local oneChar = string.sub(effectData, i, i)
                if tonumber(oneChar) ~= nil then
                    isAttackers = false
                    bjzd = tonumber(oneChar)
                end
                if tonumber(oneChar) == nil then
                    if isAttackers == true then
                        table.insert(attackerData, oneChar)
                    else
                        table.insert(beattackerData, oneChar)
                    end
                end
            end
        end
        
        if effectData2 ~= nil then
            local numidx = 1
            for i = 1, string.len(effectData2), 1 do
                local oneChar = string.sub(effectData2, i, i)
                if tonumber(oneChar) ~= nil then
                    numidx = i
                end
            end
            for i = 1, numidx - 1, 2 do
                local oneChar = string.sub(effectData2, i, i + 1)
                if self.skillCD[oneChar] and fireTank then
                    fireTank.beSkillCD[oneChar] = 1
                else
                    table.insert(attackerData, oneChar)
                end
            end
            for i = numidx + 1, string.len(effectData2), 2 do
                local oneChar = string.sub(effectData2, i, i + 1)
                table.insert(beattackerData, oneChar)
            end
        end

        -- 飞艇的技能数据
        if effectData3 ~= nil and effectData3 ~= "" then
            asSkillInfo = Split(effectData3, "|")
        end

        -- 787143-1129-0-0-0-0-4-ms&HD_1.203254.1912
        -- ms&HD_1.203254.1912
        -- if effectData8 and beAttackedTank==nil then
        --     print(a.b.c)
        -- end
        -- if effectData8 ~= nil and effectData8 ~= "" and beAttackedTank then
        --     local strTb = Split(effectData8, "&")
        --     print("ddddd....")
        --     G_dayin(strTb)
        --     for k, v in pairs(strTb) do
        --         -- 如果触发护盾反伤，直接表现对应船掉血
        --         if string.sub(v, 1, 2) == "HD" then
        --             print("fj2fdsfsdfsw........", v)
        --             local tb = Split(v, "HD_")
        --             local tb2 = Split(tb[2] or {}, "_")
        --             G_dayin(tb)
        --             G_dayin(tb2)

        --             function splitsss(str, delimiter)
        --                 local result = {}
        --                 local pattern = "(.-)"..delimiter.."()"
        --                 local last_pos = 1
        --                 for part, pos in str:gmatch(pattern) do
        --                     table.insert(result, part)
        --                     last_pos = pos
        --                 end
        --                 -- 添加最后一个分隔符后的内容
        --                 table.insert(result, str:sub(last_pos))
        --                 return result
        --             end

        --             for k,v in pairs(tb2) do
        --                 print("ff...", k, v)
        --                 local infoTb = splitsss(v, "%.")
        --                 local area = beAttackedTank.area
        --                 local posIdx = tonumber(infoTb[1])
        --                 local attNum = tonumber(infoTb[2])
        --                 local hpNum = tonumber(infoTb[3])
        --                 local target = self.bsUtils:getMechaAttackTarget(area, posIdx)
        --                 if posIdx<7 then
        --                     target:beAttacked(0, target.tid, attNum, attNum.."-"..hpNum, true, nil, nil, nil, nil, target.pos, nil, nil, nil, nil, nil, {})
        --                 elseif posIdx==7 then
        --                     local data = {hpLose=attNum, hpCur=hpNum}
        --                     if target and target:checkCanBattle() then
        --                         target:beAttacked(data,0.1)
        --                     end
        --                 end
        --             end
        --         elseif string.sub(v, 1, 2) == "ms" then
        --             local area = 3-beAttackedTank.area
        --             local posIdx = beAttackedTank.pos
        --             local target = self.bsUtils:getMechaAttackTarget(area, posIdx)
        --             print("ms....", area, posIdx, target)
        --             if posIdx<7 then
        --                 target:animationCtrlByType("ms")
        --             elseif posIdx==7 then
        --                 target:showExtraAttackAction("ms")
        --             end
        --         else
        --             table.insert(attackerData, v)
        --         end
        --     end
        -- end
    
        local attackInfo = effectTB[1] .. "-"..effectTB[2] .. "-"..bjzd
        ------- 护卫舰额外攻击的处理 -------
        for k, v in pairs(attackerData) do
            if v == "DN" then
                if effectData4 then -- 有攻击伤害（没miss的情况）
                    local extraHurtData = Split(effectData4, "_")

                    local extraHurtNum = tonumber(extraHurtData[1])
                    local extraDiscount = tonumber(extraHurtData[2]) or 0

                    local hurtNum = tonumber(effectTB[1]) - extraHurtNum
                    attackInfo = hurtNum .. "-"..(effectTB[2]+extraDiscount) .. "-"..bjzd
                    extraHurtInfo = extraHurtNum.."-"..effectTB[2].."-"..bjzd
                elseif effectTB[1] == "0" then -- 闪避的情况
                    attackInfo = "0"
                    extraHurtInfo = "0"
                end
                do break end
            end
        end
        ------- 护卫舰额外攻击的处理 -------
-- print("检查数据....", btdata, string.find(btdata, "FB"), string.find(btdata, "FZ"))
        if string.find(btdata, "FB") ~= nil then
            attackInfo = attackInfo.."FB_"..Split(btdata, "FB_")[2]
        elseif string.find(btdata, "FZ") ~= nil then
            attackInfo = attackInfo.."FZ_"..Split(btdata, "FZ_")[2]
        end

        return attackerData, beattackerData, attackInfo, asSkillInfo, extraHurtInfo,effectData8
    end
    local atkData = effectTB[1]
    if #effectTB >= 2 then
        atkData = effectTB[1] .. "-"..effectTB[2]
    end
    return nil, nil, atkData, asSkillInfo
end

function battleScene:disposeWhenChangeServer()
    if self.fireTimer ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
        self.fireTimer = nil
    end
    --[[
    if self.scheIndex~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.scheIndex)
        self.scheIndex=nil
    end
    ]]
end

-- 飞艇技能效果处理
function battleScene:showAsSkillEff(effData, beAttackedTank, fireTank, fireTankPos, fireIndex)
    local len = SizeOfTable(effData)
    for i = 1, len, 1 do
        local singleData = effData[i]

        local tb = Split(singleData, "_") -- FB_14119_560_2
        local sType = tb[1]
        local hurtValue = tb[2]
        local leftNum = tb[3]
        -- local posNum = tb[4]
        if sType == "FB" and fireTankPos then -- 飞艇荆棘甲板反伤技能的处理
            local removeFlag = false
            if tb[5] and tonumber(tb[5]) <= 0 then
                removeFlag = true
            end
            if beAttackedTank then
                local asSkillData = beAttackedTank.asSkillInfo["s5"]
                local hasImprint = asSkillData.hasImprint
                if hasImprint == true then
                    local function attackEnd()
                        -- 如果反伤次数达到限制值的时候，移除被攻击船的反伤甲动画， 重置反伤印记的状态
                        if removeFlag == true then
                            -- 印记移除
                            local tagValue = beAttackedTank.asSkillSpTagCfg["s5"]
                            local effChild = beAttackedTank.container:getChildByTag(tagValue)
                            if effChild and tolua.cast(effChild, "CCSprite") then
                                effChild:setVisible(false)
                            end
                            beAttackedTank.asSkillInfo["s5"].hasImprint = false -- 印记状态重置
                        end
                    end
                    fireTank:beAttacked(0.5/self.warSpeed, beAttackedTank.tid, 23, hurtValue.."-"..(leftNum), nil, nil, nil, nil, fireTankPos, nil, nil, nil, nil, nil, nil, {isFanshang=true, effectEndCallback=attackEnd})
                end
            end
        elseif sType == "cx" and fireTankPos then -- 超级装备191技能效果
            self.cxCd = 0
            self.cxFireData = {fireTank, sType, hurtValue, leftNum}
            -- 判断下面是不是也有分担伤害的数据
            if fireIndex and self.battleData[fireIndex + 1] then
                local nextData = self.battleData[fireIndex + 1]
                if nextData[1]=="$" and nextData[2]=="K" and (nextData[3]=="ES" or nextData[3]=="UB"  or nextData[3]=="UD") then -- 此为分担伤害技能的掉血轮次
                    self.cxCd = 1
                end
            end
            if self.cxCd <= 0 then
                self:addCxEff(fireTank, sType, hurtValue, leftNum)
            end
        end

    end
end

function battleScene:addCxEff(fireTank, sType, hurtValue, leftNum)
    local function showSkillEff()
        -- 技能生效的动画            
        fireTank:animationCtrlByType(sType)
        -- 自己掉血
        fireTank:attackedSelf(hurtValue.."-"..(leftNum))
        self.cxCd = 0
        self.cxFireData = nil
    end
    local effDelay = CCDelayTime:create(0.5 / self.warSpeed)
    local callFunc = CCCallFuncN:create(showSkillEff)
    local acArr = CCArray:create()
    acArr:addObject(effDelay)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    self.UIContainer:runAction(seq)
end

-- 给部队整体加技能效果的一个处理（飞艇s7技能） skillData={sid=技能ID, shieldNum=护盾剩余层数}
function battleScene:addWholeSkillEff(isLeft, skillData)
    local skillId = skillData.sid
    if skillId then
        if skillId == "s7" then -- 飞艇s7技能
            local shieldNumTb = self.airShipS7
            if skillData.shieldNum then
                shieldNumTb = skillData.shieldNum
            end
            local effArea = isLeft == true and 1 or 2
            local shieldPosTb = {ccp(180, 264), ccp(534, 883)} -- 护盾位置


            for i = 1, #shieldNumTb, 1 do
                if i == effArea then
                    local num = shieldNumTb[i]
                    local spTag = 6000
                    local numTag = 7000
                    if isLeft == false then
                        spTag = 6001
                        numTag = 7001
                    end
                    local shieldSp = self.tankLayer:getChildByTag(spTag)
                    local shieldZorder = 3
                    if num >= 0 then
                        if shieldSp then
                            shieldSp:removeFromParentAndCleanup(true)
                            shieldSp = nil
                        end

                        local function hideLb()
                            if shieldNumLb and tolua.cast(shieldNumLb, "CCLabelTTF") then
                                shieldNumLb:setVisible(false)
                            end
                        end
                        shieldSp = G_addOneEff(self.tankLayer, shieldPosTb[i], 9, "warAirShip_s7ShieldEff_", {startIdx=0,delay=0.1, childNum=shieldZorder, anchorCcp=ccp(0.5, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}, scale=2.0, isOne=true, callBack=hideLb})
                        shieldSp:setTag(spTag)

                        local numStr = ""
                        if num > 0 then
                            numStr = "x"..num
                        end
                        local numLb = G_addLb(shieldSp, getCenterPoint(shieldSp), "x"..num, 22, {anchorCcp=ccp(0.5,0.5), childNum=1})
                        numLb:setScale(0.5)
                    else
                        if shieldSp then
                            shieldSp:removeAllChildrenWithCleanup(true)
                            shieldSp = nil
                        end

                    end
                end
            end
        end
    end
end

function battleScene:hasSpcSkil(director, stype, tid) --方向1或2、技能类型、坦克id
    if self.spcSkill ~= nil then
        local allSkillTB = self.spcSkill[director]
        if allSkillTB[stype] ~= nil then
            for kk, vv in pairs(allSkillTB[stype]) do
                if vv == tid then
                    do
                        return true
                    end
                end
            end
        end
    end
    return false
end

function battleScene:runFuSheBo()
    -- if self.l_container then
    if self.traceLayer then
        local fuSheBo1 = CCSprite:create("public/dimensionalWar/dwRadiationBigSkill.png")
        fuSheBo1:setPosition(ccp(G_VisibleSizeWidth * 0.35, G_VisibleSizeHeight * 0.25))
        fuSheBo1:setAnchorPoint(ccp(0.5, 0.5))
        self.traceLayer:addChild(fuSheBo1, 2)
        fuSheBo1:setScale(2)
        
        local delayTime = CCDelayTime:create(0)
        local fadeIn = CCFadeIn:create(0.1)
        local scalBig = CCScaleTo:create(0.2, 5)
        local fadeOut = CCFadeOut:create(0.1)
        
        local carray1 = CCArray:create()
        carray1:addObject(fadeOut)
        local carray2 = CCArray:create()
        carray2:addObject(scalBig)
        local spawn1 = CCSpawn:create(carray1)
        local spawn2 = CCSpawn:create(carray2)
        local actionFuSheBo = CCSequence:createWithTwoActions(spawn2, spawn1)
        local cceaseOut = CCEaseOut:create(actionFuSheBo, 0.8)
        
        local function stopRun()
            fuSheBo1:stopAllActions()
            fuSheBo1:removeFromParentAndCleanup(true)
            fuSheBo1 = nil
        end
        local ccFunc = CCCallFuncN:create(stopRun)
        local carray3 = CCArray:create()
        carray3:addObject(delayTime)
        carray3:addObject(cceaseOut)
        carray3:addObject(ccFunc)
        local seq1 = CCSequence:create(carray3)
        fuSheBo1:runAction(seq1)
        -----------------
        local fuSheBo2 = CCSprite:create("public/dimensionalWar/dwRadiationBigSkill.png")
        fuSheBo2:setPosition(ccp(G_VisibleSizeWidth * 0.35, G_VisibleSizeHeight * 0.25))
        fuSheBo2:setAnchorPoint(ccp(0.5, 0.5))
        self.traceLayer:addChild(fuSheBo2, 2)
        fuSheBo2:setScale(1.5)
        fuSheBo2:setOpacity(200)
        fuSheBo2:setVisible(false)
        
        local delayTime2 = CCDelayTime:create(0.15)
        local fadeIn2 = CCFadeIn:create(0.1)
        local scalBig2 = CCScaleTo:create(0.25, 4.5)
        local fadeOut2 = CCFadeOut:create(0.15)
        
        local carray11 = CCArray:create()
        carray11:addObject(fadeOut2)
        local carray22 = CCArray:create()
        carray22:addObject(scalBig2)
        local spawn11 = CCSpawn:create(carray11)
        local spawn22 = CCSpawn:create(carray22)
        local actionFuSheBo2 = CCSequence:createWithTwoActions(spawn22, spawn11)
        local cceaseOut1 = CCEaseOut:create(actionFuSheBo2, 0.7)
        
        local function stopRun2()
            fuSheBo2:stopAllActions()
            fuSheBo2:removeFromParentAndCleanup(true)
            fuSheBo2 = nil
        end
        local function showSelf()
            fuSheBo2:setVisible(true)
        end
        local ccFunc33 = CCCallFuncN:create(showSelf)
        local ccFunc2 = CCCallFuncN:create(stopRun2)
        local carray33 = CCArray:create()
        carray33:addObject(ccFunc33)
        carray33:addObject(delayTime2)
        carray33:addObject(cceaseOut1)
        carray33:addObject(ccFunc2)
        local seq11 = CCSequence:create(carray33)
        fuSheBo2:runAction(seq11)
        
        -- end
        ----------------------------------------------------------------------------------------------------------------------------------------
        ----------------------------------------------------------------------------------------------------------------------------------------
        -- if self.r_container then
        -- if self.traceLayer then
        local fuSheBo1 = CCSprite:create("public/dimensionalWar/dwRadiationBigSkill.png")
        fuSheBo1:setPosition(ccp(G_VisibleSizeWidth * 0.65, G_VisibleSizeHeight * 0.75))
        fuSheBo1:setAnchorPoint(ccp(0.5, 0.5))
        self.traceLayer:addChild(fuSheBo1, 2)
        fuSheBo1:setScale(2)
        fuSheBo1:setVisible(false)
        
        local delayTime = CCDelayTime:create(0.5)
        local fadeIn = CCFadeIn:create(0.1)
        local scalBig = CCScaleTo:create(0.25, 5)
        local fadeOut = CCFadeOut:create(0.15)
        
        local carray1 = CCArray:create()
        carray1:addObject(fadeOut)
        local carray2 = CCArray:create()
        carray2:addObject(scalBig)
        local spawn1 = CCSpawn:create(carray1)
        local spawn2 = CCSpawn:create(carray2)
        local actionFuSheBo = CCSequence:createWithTwoActions(spawn2, spawn1)
        local cceaseOut = CCEaseOut:create(actionFuSheBo, 0.8)
        
        local function stopRun()
            fuSheBo1:stopAllActions()
            fuSheBo1:removeFromParentAndCleanup(true)
            fuSheBo1 = nil
        end
        local function showSelf2()
            fuSheBo1:setVisible(true)
        end
        local ccFunc44 = CCCallFuncN:create(showSelf2)
        local ccFunc = CCCallFuncN:create(stopRun)
        local carray3 = CCArray:create()
        carray3:addObject(delayTime)
        carray3:addObject(ccFunc44)
        carray3:addObject(cceaseOut)
        carray3:addObject(ccFunc)
        local seq1 = CCSequence:create(carray3)
        fuSheBo1:runAction(seq1)
        -----------------
        local fuSheBo2 = CCSprite:create("public/dimensionalWar/dwRadiationBigSkill.png")
        fuSheBo2:setPosition(ccp(G_VisibleSizeWidth * 0.65, G_VisibleSizeHeight * 0.75))
        fuSheBo2:setAnchorPoint(ccp(0.5, 0.5))
        self.traceLayer:addChild(fuSheBo2, 2)
        fuSheBo2:setScale(1.5)
        fuSheBo2:setOpacity(200)
        fuSheBo2:setVisible(false)
        
        local delayTime2 = CCDelayTime:create(0.8)
        local fadeIn2 = CCFadeIn:create(0.1)
        local scalBig2 = CCScaleTo:create(0.25, 4.5)
        local fadeOut2 = CCFadeOut:create(0.15)
        
        local carray11 = CCArray:create()
        carray11:addObject(fadeOut2)
        local carray22 = CCArray:create()
        carray22:addObject(scalBig2)
        local spawn11 = CCSpawn:create(carray11)
        local spawn22 = CCSpawn:create(carray22)
        local actionFuSheBo2 = CCSequence:createWithTwoActions(spawn22, spawn11)
        local cceaseOut1 = CCEaseOut:create(actionFuSheBo2, 0.7)
        
        local function stopRun2()
            fuSheBo2:stopAllActions()
            fuSheBo2:removeFromParentAndCleanup(true)
            fuSheBo2 = nil
        end
        local function showSelf()
            fuSheBo2:setVisible(true)
        end
        local ccFunc33 = CCCallFuncN:create(showSelf)
        local ccFunc2 = CCCallFuncN:create(stopRun2)
        local carray33 = CCArray:create()
        carray33:addObject(delayTime2)
        carray33:addObject(ccFunc33)
        carray33:addObject(cceaseOut1)
        carray33:addObject(ccFunc2)
        local seq11 = CCSequence:create(carray33)
        fuSheBo2:runAction(seq11)
        self.isAddFuSheBo = true
    end
end

function battleScene:showPoseidonEff()
    if self.bfpSkill ~= nil and ((self.bfpSkill[1] ~= nil and SizeOfTable(self.bfpSkill[1]) > 0) or (self.bfpSkill[2] ~= nil and SizeOfTable(self.bfpSkill[2]) > 0)) then
        self:runPoseiDon()
    end
end

function battleScene:runPoseiDon(effIndex, subIndex)
    local effIndex = effIndex or 1  -- 主特效组索引
    local subIndex = subIndex or 1  -- 子特效索引
    local efftb = {
        -- [1] = {
        --     [1] = "@5",
        --     [2] = "@101",
        -- },
        -- [2] = {
        --     [1] = "@5",
        --     [2] = "@101",
        -- },
    }
    local efftb = self.bfpSkill
    -- 递归终止条件
    if effIndex > #efftb then
        self.bsUtils:setStartFire(true)
        return
    end

    if self.bombLayer then
        local currentGroup = efftb[effIndex]
        -- 新增空表检查逻辑
        if next(currentGroup) == nil then  -- 判断当前组是否为空表
            self:runPoseiDon(effIndex + 1, 1)  -- 直接切换到下一组
            return
        end

        local max = 10
        local pos = ccp(G_SW / 2,400)
        if effIndex == 2 then
            pos = ccp(G_SW / 2,G_SH - 280)
        end
        local effName = "pdn_battle_dmg_reduce_eff"
        if currentGroup[subIndex] == "@101" then
            max = 20
            pos = ccp(255,G_SH - G_isIPad(650,900))
            if effIndex == 2 then
                pos = ccp(405,G_SH - 285)
            end
            effName = "pdn_battle_atk_reduce_eff"
        end
        -- 播放当前子特效
        G_addOneEff(self.bombLayer,pos,max,effName,{
            callBack = function()
                -- 播放完成回调后处理后续逻辑
                if subIndex < #currentGroup then
                    -- 继续播放下一个子特效
                    self:runPoseiDon(effIndex, subIndex + 1)
                else
                    -- 当前组全部播放完成，切换到下一组
                    self:runPoseiDon(effIndex + 1, 1)
                end
            end,
            childNum = 20 + effIndex,  -- 层级递增
            -- scale = 1 + (effIndex-1)*0.2, 
            isOne = true,
            anchorCcp = ccp(0.5,0.5),
            blendInfo = {GL_SRC_ALPHA,GL_ONE},
            scale = 2
        })
    end
end

function battleScene:runPaoTa()
    
    if self.paoTaLayer then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainPaoTaImage.plist")
        self.isAddPaoTa = true
        
        local paoTaBg = CCSprite:createWithSpriteFrameName("ad_paoTa_bg.png")
        paoTaBg:setAnchorPoint(ccp(0, 0.5))
        paoTaBg:setPosition(G_VisibleSizeWidth, G_VisibleSizeHeight / 2)
        self.paoTaLayer:addChild(paoTaBg, 2)
        
        local bgMoveTo = CCMoveTo:create(0.3 / self.warSpeed, ccp(0, G_VisibleSizeHeight / 2))
        local function bgMoveEnd()
            
            local paoGuanSp = CCSprite:createWithSpriteFrameName("ad_paoTa_pao.png")
            paoGuanSp:setAnchorPoint(ccp(1, 0.5))
            paoGuanSp:setPosition(420, 150)
            paoTaBg:addChild(paoGuanSp, 1)
            
            local circleSp
            local fireSp
            local function circleRunEnd()
                
                local function fireRunEnd()
                    
                    local function removeSelf(selfSp)
                        local function fadeRunEnd()
                            if selfSp then
                                selfSp:removeFromParentAndCleanup(true)
                                selfSp = nil
                            end
                        end
                        local fadeOut = CCFadeOut:create(0.2)
                        local fadeEndFunc = CCCallFunc:create(fadeRunEnd)
                        local seq = CCSequence:createWithTwoActions(fadeOut, fadeEndFunc)
                        selfSp:runAction(seq)
                    end
                    
                    if fireSp then
                        removeSelf(fireSp)
                    end
                    if circleSp then
                        removeSelf(circleSp)
                    end
                    if paoGuanSp then
                        removeSelf(paoGuanSp)
                    end
                    if paoTaBg then
                        removeSelf(paoTaBg)
                    end
                end
                
                fireSp = CCSprite:createWithSpriteFrameName("ad_paoTa_fire_1.png")
                fireSp:setAnchorPoint(ccp(1, 0.5))
                fireSp:setPosition(circleSp:getContentSize().width - 5, circleSp:getContentSize().height / 2 + 6)
                circleSp:addChild(fireSp, 1)
                
                local pzArr = CCArray:create()
                for kk = 1, 8 do
                    local nameStr = "ad_paoTa_fire_"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    pzArr:addObject(frame)
                end
                local animation = CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.05 / self.warSpeed)
                local animate = CCAnimate:create(animation)
                local fireEndFunc = CCCallFunc:create(fireRunEnd)
                local seq = CCSequence:createWithTwoActions(animate, fireEndFunc)
                fireSp:runAction(seq)
            end
            
            circleSp = CCSprite:createWithSpriteFrameName("ad_paoTa_circle_1.png")
            circleSp:setPosition(17, 25.5)
            paoGuanSp:addChild(circleSp, 2)
            
            local moveBy1 = CCMoveBy:create(0.25 / self.warSpeed, ccp(14, 0))
            local moveBy2 = CCMoveBy:create(0.15 / self.warSpeed, ccp(6, 0))
            local moveBy3 = CCMoveBy:create(0.1 / self.warSpeed, ccp(-20, 0))
            local paoGuanArr = CCArray:create()
            paoGuanArr:addObject(moveBy1)
            paoGuanArr:addObject(moveBy2)
            paoGuanArr:addObject(moveBy3)
            local paoGuanSeq = CCSequence:create(paoGuanArr)
            paoGuanSp:runAction(paoGuanSeq)
            
            local pzArr = CCArray:create()
            for kk = 1, 10 do
                local nameStr = "ad_paoTa_circle_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.05 / self.warSpeed)
            local animate = CCAnimate:create(animation)
            local circleEndFunc = CCCallFunc:create(circleRunEnd)
            local seq = CCSequence:createWithTwoActions(animate, circleEndFunc)
            circleSp:runAction(seq)
        end
        local bgMoveFunc = CCCallFunc:create(bgMoveEnd)
        local seq = CCSequence:createWithTwoActions(bgMoveTo, bgMoveFunc)
        paoTaBg:runAction(seq)
    end
    
end

function battleScene:getPiaoLeiAttackPos(fleetTb)
    if fleetTb then
        for k,v in pairs(fleetTb) do
            if v.leftDownPos then
                return v.leftDownPos
            end
        end
    end
end

function battleScene:runPiaoLeiAction(beAttackfleetTb)
    local posTb = self:getPiaoLeiAttackPos(beAttackfleetTb)
    if self.piaoLeiLayer and posTb then
        for k = 1, 6 do
            local bombSp = CCSprite:createWithSpriteFrameName("newDestory1_1.png")
            local width, height = G_SW / 2, 275
            bombSp:setPosition(posTb[k].x, posTb[k].y+35)
            bombSp:setScale(1.3)
            self.piaoLeiLayer:addChild(bombSp)

            local fade1 = CCFadeIn:create(0.1)
            local action = G_getImageSequenceAnimate("newDestory1_", 1, 22)
            local fade2 = CCFadeIn:create(0.1)
            local function audioHandler()
                PlayEffect(audioCfg.tankHit)
            end
            local audioFunc = CCCallFunc:create(audioHandler)
            local function removeSelf()
                bombSp:removeFromParentAndCleanup(true)
                bombSp = nil
            end
            local removeFunc = CCCallFunc:create(removeSelf)
            bombSp:runAction(G_getActionSequence({CCDelayTime:create(0.1 * k), fade, audioFunc, action, fade2, removeFunc}))
        end
    end
end

function battleScene:fjFireTick()
    local firePlane = nil --当前开火的飞机
    if self.fjFireIndex >= self.fjFireIndexTotal and self:checkBattleEnd() == true then
        -- self:readyToEnd()
        self:checkNeedShowEnd(true)
    end
    if self.fjNextFire < 2 and self.fjFireIndex < self.fjFireIndexTotal then--self.fjNextFire:当前这一轮坦克攻击完后 飞机的攻击次数（默认一轮 是对攻各一次 普攻+技能攻击）
        self.fjNextFire = self.fjNextFire + 1
        self.fjFireIndex = self.fjFireIndex + 1
        local beAttackedTank = nil--普攻被攻击坦克（默认从序列最小开始）
        local whiNum = 1 --左右那一方坦克挨揍，默认为右侧
        local skilledAttTanks, selfTanks = {}, {}
        -- print("self.fjNextFire----->",self.fjNextFire)
        if self.playerData[2][3] == 1 then--左侧先开火
            if self.allPlane[3 - self.fjNextFire] then--and self.allPlane[self.fjNextFire].isSpace == false then
                firePlane = self.allPlane[3 - self.fjNextFire]--确定左右哪一方飞机出场
                if self.fjNextFire == 1 then
                    for k, v in pairs(self.allT1) do
                        if self.allT1[k] ~= nil and self.allT1[k].isSpace == false then
                            beAttackedTank = self.allT1[k]--确定当前被普攻的坦克
                            skilledAttTanks = self.allT1
                            selfTanks = self.allT2
                            do break end
                        end
                    end
                elseif self.fjNextFire == 2 then
                    whiNum = 2
                    for k, v in pairs(self.allT2) do
                        if self.allT2[k] ~= nil and self.allT2[k].isSpace == false then
                            beAttackedTank = self.allT2[k]--确定当前被普攻的坦克
                            skilledAttTanks = self.allT2
                            selfTanks = self.allT1
                            do break end
                        end
                    end
                end
            else
                self.fjFireIndex = self.fjFireIndex - 1--判断当前如果没有飞机开火，回退到上一次飞机开火数据序列
            end
        else--右侧先开火
            if self.allPlane[self.fjNextFire] then
                firePlane = self.allPlane[self.fjNextFire]
                if self.fjNextFire == 2 then
                    for k, v in pairs(self.allT1) do
                        if self.allT1[k] ~= nil and self.allT1[k].isSpace == false then
                            beAttackedTank = self.allT1[k]
                            skilledAttTanks = self.allT1
                            selfTanks = self.allT2
                            do break end
                        end
                    end
                elseif self.fjNextFire == 1 then
                    whiNum = 2
                    for k, v in pairs(self.allT2) do
                        if self.allT2[k] ~= nil and self.allT2[k].isSpace == false then
                            beAttackedTank = self.allT2[k]
                            skilledAttTanks = self.allT2
                            selfTanks = self.allT1
                            do break end
                        end
                    end
                end
            else
                self.fjFireIndex = self.fjFireIndex - 1
            end
        end
        local btdata = self.fjFireIndex > 0 and self.fjfdTb[self.fjFireIndex] or nil --此次开火的数据(普攻)
        local skdata = {}--技能开火的数据（全体攻击)
        -- print("btdata------------->",btdata)
        local len = btdata and SizeOfTable(btdata) or 0--普攻开火次数
        local randIndx = math.random(3, 5)
        if btdata == nil or len == 0 or beAttackedTank == nil then
            -- print("firePlane---len---btdata--->",firePlane,len,btdata,beAttackedTank)
            G_log("没有战斗数据，或者没有被攻击的坦克了，再次调用fireTick")
            self:fireTick()
            do return end
        end
        self.fjWaitForFly = 2
        -- print("self.fjfdTb[self.fjFireIndex+1]------>",self.fjfdTb[self.fjFireIndex+1])
        -- G_dayin(self.fjfdTb[self.fjFireIndex+1])
        local willData = (self.fjfdTb[self.fjFireIndex + 1] and type(self.fjfdTb[self.fjFireIndex + 1]) ~= "table") and Split(self.fjfdTb[self.fjFireIndex + 1], "-") or {}
        -- print("firePlane.sId---->",firePlane.sId)
        -- G_dayin(willData)
        local curSkill = (firePlane and firePlane.sId) and planeCfg.skillCfg[firePlane.sId].planeAnim or nil
        -- print("curSkill",curSkill)
        if willData[1] == "@" then
            self.fjWaitForFly = 4
            firePlane:runSkillAction()
            self.fjFireIndex = self.fjFireIndex + 2
            skdata = self.fjfdTb[self.fjFireIndex]
        elseif curSkill and self.hhNum >= planeCfg.skillCfg[firePlane.sId].CD then
            local isSkill = false
            if firePlane.skillCD < planeCfg.skillCfg[firePlane.sId].skillCD then
                isSkill = firePlane.skillCD == 0 and true
                firePlane.skillCD = firePlane.skillCD + 1
            else
                firePlane.skillCD = 0
            end
            if isSkill then
                local isShowSkill = false
                local useKey = {bd = 1, bh = 1, bg = 1, bj = 1, bi = 1}
                -- if curSkill =="bd" or curSkill =="bg" or curSkill =="bj" or curSkill =="bi" or curSkill =="bj" then--这里忽略大小写
                if useKey[curSkill] then
                    willData[2] = string.upper(curSkill)
                    isShowSkill = true
                elseif curSkill == "bb" then
                    willData[4] = string.upper(curSkill)
                    isShowSkill = true
                end
                if isShowSkill then
                    self.fjWaitForFly = 4
                    firePlane:runSkillAction()
                    self.fjFireIndex = self.fjFireIndex + 1
                    skdata = self.fjfdTb[self.fjFireIndex]
                end
            end
        end
        firePlane:beginAttAction()--飞机飞过动画
        -- beAttackedTank:showPlaneAttEff(randIndx,whiNum)--普通攻击动画
        -- print("here after普通攻击动画~~~~~~~~~ ")
        local skLen = skdata and SizeOfTable(skdata) or nil
        for mm = 1, len do--开始攻击（普通攻击动画）
            local fireShellPos = mm
            if firePlane.area == 2 then
                fireShellPos = len - mm + 1
            end
            local attackerData, beAttackerData, retData = self:checkAnimEffectByData(btdata[mm])--普通：没有用到attackerData，beAttackerData 这两个数据
            self:minShieldNum(beAttackedTank.area)
            beAttackedTank:beAttacked((1 + mm * 0.15) / self.warSpeed, 1, 23, retData == nil and btdata[mm] or retData, nil, beAttackerData, firePlane.isG, nil, 1, fireShellPos, nil, nil, nil, nil, true)
        end
        if skLen and skLen > 0 then--技能攻击动画
            -- print("开始 技能攻击动画")
            local curDelayT = 3--目前技能动画（不是技能攻击动画）统一延时时间
            -- firePlane:runSkillAnimation(whiNum == 2 and self.tankLayer or self.tankLayer,20,1.5,whiNum)--20:层级
            local skIndex = 1
            -- print("skilledAttTanks",SizeOfTable(skilledAttTanks))
            for i = 1, SizeOfTable(skilledAttTanks) do
                if skilledAttTanks[i] and skilledAttTanks[i].isSpace == false and skilledAttTanks[i].willDie == false then
                    -- print("skdata[skIndex]------>",skdata[skIndex])
                    local fireShellPos = i
                    if firePlane.area == 2 then
                        fireShellPos = len - i + 1
                    end
                    local attackerData, beAttackerData, retData = self:checkAnimEffectByData(skdata[skIndex])--普通：没有用到attackerData，beAttackerData 这两个数据
                    self:minShieldNum(skilledAttTanks[i].area)
                    skilledAttTanks[i]:beAttacked((1 + i * 0.05) / self.warSpeed, 1, 23, skdata[skIndex], true, beAttackerData, nil, nil, 1, fireShellPos, nil, nil, nil, nil, true)
                    skIndex = skIndex < skLen and skIndex + 1 or skIndex
                end
            end
            local selfTb = {BD = 1, BG = 1, BH = 1, BI = 1, BJ = 1}--针对自己的群体技能
            local skillSelf, idSelf, skillYou, idYou = willData[2], tonumber(willData[3]), willData[4], tonumber(willData[5])
            -- print("skillSelf---------skillYou------->",skillSelf,idSelf,skillYou,idYou)
            if skillSelf and tonumber(skillSelf) == nil then
                self.fjWaitForFly = 4
                if skillSelf == "BC" and idSelf and selfTanks[idSelf] and selfTanks[idSelf].isSpace == false and selfTanks[idSelf].willDie == false then
                    selfTanks[tonumber(idSelf)]:animationCtrlByType(skillSelf, nil, true, curDelayT)
                elseif selfTb[skillSelf] then
                    for k, v in pairs(selfTanks) do
                        if selfTanks[k] and selfTanks[k].isSpace == false and selfTanks[k].willDie == false then
                            selfTanks[k]:animationCtrlByType(skillSelf, nil, true, curDelayT)
                        end
                    end
                end
            end
            
            if skillYou and tonumber(skillYou) == nil then
                self.fjWaitForFly = 4
                local upperSkill = string.upper(skillYou)--如果有小写的字符（去掉效果的字段），需转换成 大写，用于判断使用，仅用于判断使用
                local singleYouTb = {BA = 1, BE = 1, BF = 1}--针对敌方的单体技能  (upperSkill =="BA" or  upperSkill =="BE" or upperSkill =="BF")
                if singleYouTb[upperSkill] and idYou and skilledAttTanks[idYou] and skilledAttTanks[idYou].isSpace == false and skilledAttTanks[idYou].willDie == false then
                    skilledAttTanks[idYou]:animationCtrlByType(skillYou, nil, true, curDelayT)
                elseif skillYou == "BB" then
                    for k, v in pairs(skilledAttTanks) do
                        if skilledAttTanks[k] and skilledAttTanks[k].isSpace == false and skilledAttTanks[k].willDie == false then
                            -- print("skilledAttTanks[k]tid--------->",skilledAttTanks[k].tid)
                            skilledAttTanks[k]:animationCtrlByType(skillYou, nil, true, curDelayT)
                        end
                    end
                end
            end
        end
        if (self.fjNextFire == 2 and SizeOfTable(self.fjTb[1]) > 0 and SizeOfTable(self.fjTb[2]) > 0) or (self.fjNextFire == 1 and (SizeOfTable(self.fjTb[1]) == 0 or SizeOfTable(self.fjTb[2]) == 0)) then
            self:cleanCurHHSkill()
        end
    else
        self.fjIsFire = false
        self.fjNextFire = 0

        -- 更新飞机能量点的显示
        local function refreshShellsNum()
            for k, v in pairs(self.allPlane) do
                local curShellsNum=self:getShellsNum(self.hhNum, self.allPlane[k].area)
                self.allPlane[k]:refNewShells(curShellsNum)
            end
        end

        self:toNextTurn(nil, refreshShellsNum)
        G_log("调用了一次fireTick， 下一轮开火")
        -- self:fireTick() --立即开始一轮交火
    end
end

-- 减少飞艇s7技能携带的护盾层数 area -- 被攻击的是哪一方
function battleScene:minShieldNum(area)
    if self.airShipS7 then
                
        local isLeft = true
        local shieldNumTb
        if area == 1 then
            isLeft = false
            shieldNumTb = {self.airShipS7[1], self.airShipS7[2]-1}
        else
            shieldNumTb = {self.airShipS7[1]-1, self.airShipS7[2]}
        end
        for k, v in pairs(shieldNumTb) do
            self.airShipS7[k] = v
        end
        self:addWholeSkillEff(isLeft, {sid="s7",shieldNum=shieldNumTb})
    end
end

-- 超级装备技能会给打飞机增加能量点，检测是否战斗是否携带了该技能，然后增加对应点
function battleScene:getShellsNum(hhNum, area)
    if self.superEquipData==nil then
        return hhNum
    end
    if area==1 then
      area=2
    else
      area=1
    end
    local idTb={}
    local addNum=0
    local equipId=self.superEquipData[area]

    -- print("...s..s.......")
    local leftEquipKey
    local seArr=Split(equipId,"-")
    -- G_dayin(seArr)
    if seArr and SizeOfTable(seArr) > 1 then--装备大师"e901-e63_2-0-0-109-hp-dmg-accuracy-evade-crit-anticrit'
        idTb={seArr[2], seArr[3], seArr[4]}
        -- 装备大师进化增加4、5号位
        if superEquipVoApi:checkMasterUpIsOpen() == true then
            if seArr[13] then
                table.insert(idTb,seArr[13])
            end
            if seArr[14] then
                table.insert(idTb,seArr[14])
            end
        end
    else
        idTb[1] = equipId
    end

    for k,v in pairs(idTb) do
        local seCfg=superEquipVoApi:getEquipCfgById(v)
        if seCfg and seCfg.skill then
            local skillId=seCfg.skill and seCfg.skill[1]
            if k > 3 and superEquipVoApi:checkMasterSkillActivedByReportStr(seArr[15],k) == false then
                skillId = nil
            end
            if skillId and (skillId=="s22" or skillId=="s24") then
                local seLevel=seCfg.skill[2]
                local skillCfg=superEquipListCfg.skillCfg[skillId]
                local valueCfg=skillCfg["value"..math.floor(seLevel)]
                addNum=addNum+valueCfg[2]
            end
        end
    end
    return hhNum+addNum
end

-- 清除本回合后台返回的告知的消除技能特效
function battleScene:cleanCurHHSkill()
    local function callback()
        for k, v in pairs(self.allT1) do
            if self.allT1[k] and self.allT1[k].isSpace == false then
                for m, n in pairs(self.allT1[k].beSkillCD) do
                    if self.allT1[k].beSkillCD[m] then
                        self.allT1[k].beSkillCD[m] = nil
                        self.allT1[k]:animationCtrlByType(m, nil)
                    end
                end
            end
        end
        for k, v in pairs(self.allT2) do
            if self.allT2[k] and self.allT2[k].isSpace == false then
                for m, n in pairs(self.allT2[k].beSkillCD) do
                    if self.allT2[k].beSkillCD[m] then
                        self.allT2[k].beSkillCD[m] = nil
                        self.allT2[k]:animationCtrlByType(m, nil)
                    end
                end
            end
        end
    end
    
    local det = CCDelayTime:create(2 / self.warSpeed)
    local callFunc = CCCallFuncN:create(callback)
    local acArr = CCArray:create()
    acArr:addObject(det)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    self.container:runAction(seq)
end

function battleScene:readyToEnd()
    local function battleResult()
        if self.isBattleEnd == false then
            self.isBattleEnd = true
            if self.fireTimer ~= nil then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
            end
            self:showResuil()
            if newGuidMgr:isNewGuiding() == true then
                newGuidMgr:toNextStep()
            end
        end
    end
    local delayTime = CCDelayTime:create(3 / self.warSpeed) --延时两秒再弹出结束面板
    local delayfunc = CCCallFuncN:create(battleResult)
    local seq = CCSequence:createWithTwoActions(delayTime, delayfunc)
    self.container:runAction(seq)
end

-- 处理数据格式用于显示精英战舰技能s5分担伤害（因为战斗数据每一条不可为空，需要找出装备该技能的船在几号位，重新封装数据）
function battleScene:formatDataWithEliteSkill(oldData,fireFleet)
    local newData = { "" }
    local targetIdx = 1
    for k,v in pairs(oldData) do
        if v=="null" then
        else
            targetIdx = k
            newData[1] = v
            do break end
        end
    end
    local tmp = nil
    if fireFleet.area == 1 then
        tmp = self.allT2
    else
        tmp = self.allT1
    end
    local aimFleet = tmp[targetIdx] -- 装备分担伤害的船
    local newBeAttacked = {}
    -- print("esSkill_s5~~~~~~~~~~ ",aimFleet.curTankNums)
    -- G_dayin(newData)
    newData = self:checkEliteSkill5LeftNum(newData, aimFleet.curTankNums)
    -- G_dayin(newData)
    if aimFleet and aimFleet.isSpace == false and aimFleet.willDie == false then
        table.insert(newBeAttacked,aimFleet)
    end
    return newData,newBeAttacked
end

-- 精英战舰分担伤害技能，后端传的值有可能已过期，需要前端判断是否大于当前剩余船数，如果是，则说明数据过期，取当前船的curTankNums
function battleScene:checkEliteSkill5LeftNum(data, curTankNums)
    if data and data[1] ~= "" and curTankNums and type(curTankNums) == "number" then
        local strTb = Split(data[1], "-")
        if strTb[2] and tonumber(strTb[2]) then
            strTb[2] = math.min(tonumber(strTb[2]), curTankNums)
            local dataStr = nil
            for k, v in pairs(strTb) do
                if dataStr == nil then
                    dataStr = v
                else
                    dataStr = dataStr .. "-" .. v
                end
            end
            data[1] = dataStr
        end
    end
    return data
end

-- 获取军装技能展现在几号位 ua:展示一个  ub:展现两个
function battleScene:getArmyUniformSkillShowPos(area, skillKey)
    local pos1, pos2 = nil, nil
    if self.initialData and self.initialData.data and self.initialData.data.report and self.initialData.data.report.d and self.initialData.data.report.d.armyreport then
        local teamIdx = area
        if self.isAttacker == true then
            teamIdx = area % 2 + 1
        end
        local key = string.lower(skillKey)
        if G_checkIsSameString(key,"ua") == true then
            pos1 = self.initialData.data.report.d.armyreport[teamIdx][key]
        elseif G_checkIsSameString(key,"ub") == true then
            local tmpNum = nil
            if self.initialData.data.report.d.armyreport[teamIdx][key] then
                tmpNum = self.initialData.data.report.d.armyreport[teamIdx][key][self.hhNum]
            end
            if tmpNum then
                pos1 = math.floor(tmpNum / 10)
                pos2 = tmpNum % 10
            end
        end
    end
    return pos1, pos2
end

-- 军装套装技能 为队友增加护盾,队友的数据在d.armyReport里面
function battleScene:showArmyUniformSkill(area, skillKey)
    if G_checkIsSameString(string.lower(skillKey),"ua") == true then
        local pos = self:getArmyUniformSkillShowPos(area, skillKey)
        if pos then
            if self["allT"..area][pos] then
                self["allT"..area][pos]:animationCtrlByType(skillKey)
            end
        end
    elseif G_checkIsSameString(string.lower(skillKey),"ub") == true then
        local pos1, pos2 = self:getArmyUniformSkillShowPos(area, skillKey)
        if pos1 then
            if self["allT"..area][pos1] then
                self["allT"..area][pos1]:animationCtrlByType(skillKey)
            end
        end
        if pos2 then
            if self["allT"..area][pos2] then
                self["allT"..area][pos2]:animationCtrlByType(skillKey)
            end
        end
    end
end

-- 显示军装套装7技能  连锁效应
function battleScene:showArmyUniformUbSkill()
    if base.armyUniformSwitch == 1 then
        for area = 1, 2 do
            self:showArmyUniformSkill(area, "UB")
        end
    end
end

-- 停止战斗
function battleScene:stopFight()
    self.canTick=false
    if self.fireTimer ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
    end
    
end

-- 继续播放战斗
function battleScene:goOnFight(isTrue)
    self.canTick=true
    local function fireTickHandler()
        self.fTickIndex = self.fTickIndex + 1
        local waitTime = 2
        if self.waitForPlane == true then
            waitTime = waitTime + 2
        end
        if self.fjWaitForFly then
            waitTime = waitTime + self.fjWaitForFly
        end
        waitTime = waitTime + self.waitForAiTime
        
        if self.fTickIndex % (waitTime / self.warSpeed) == 0 then
            self.waitForAiTime = 0
            if self.fjIsFire and self.fjTb then
                self.fjWaitForFly = nil
                G_log("飞机开火")
                self:fjFireTick()
            else
                G_log("继续开火")
                self:fireTick()
            end
        end
    end
    self.fireTimer = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(fireTickHandler, 1, false)

    self.nextFire = 0 --重新开始一轮交火
    self.hhNum = self.hhNum + 1
    if self.hhNum <= self.maxRoundNum then
        self.hhLb:setString(getlocal("battle_Count_withTwoParams", {self.hhNum, self.maxRoundNum}))
    end

    self:showArmyUniformUbSkill()

    self:fireTick(isTrue)
end

-- 进入下一回合
function battleScene:toNextTurn(isTrue, callFunc)
    local function goOnFun()
        -- 战斗没结束的话继续播放动画
        if self:isBattleFinished() == false then
            self:goOnFight(isTrue)
            if callFunc then
                callFunc()
            end
        end
    end

    if self.bsUtils:isOpen_airShip() or self.bsUtils:isOpenMecha() then
        self:stopFight()
        self.bsUtils:HHOver(goOnFun, self.hhNum)
    else
        if self.isBattleEnd == false then
            self:stopFight()
            goOnFun()
        end
    end
end

-- 通过数据判断战斗是否结束
function battleScene:checkBattleEnd()
    local bRet = false
    if self.fireIndex > self.fireIndexTotal then
        bRet = true
        -- print("当前回合：",self.hhNum)
        -- 机甲还有战斗数据未播放，战斗继续
        if self.bsUtils:checkTurnHasMechaReport(self.hhNum + 1) == true then
            bRet = false
        end
        -- print("checkBattleEnd == ",bRet)
    end
    return bRet
end

function battleScene:getReportBattleData(key)
    if self.initialData and self.initialData.data and self.initialData.data.report and self.initialData.data.report.d and  self.initialData.data.report.d[key] then
        return self.initialData.data.report.d[key]
    end
end

function battleScene:getDockRefitSkillData(key)
    local bRet = nil
    local effectKey = key == "EL" and "EK" or key
    local allData = self:getReportBattleData("dockreport")
    if allData then
        local data = allData[effectKey]
        local curIdx = self.dockRefitDataIdx[effectKey]
        -- print("getDockRefitSkillData == ",key,effectKey,curIdx)
        if data and data[curIdx] then
            bRet = data[curIdx]
            -- G_dayin(bRet)
            self.dockRefitDataIdx[effectKey] = self.dockRefitDataIdx[effectKey] + 1
        end
    end
    return bRet
end

-- 船坞改造厂技能 反伤 EK EL EP
-- beAttacker:被攻击的目标（反伤攻击者）
-- effectKey:特效key（abilityCfg）
function battleScene:showDockRefitSkill(beAttacker,effectKey)
    local targets = beAttacker.area == 1 and self.allT2 or self.allT1
    local dataTb = self:getDockRefitSkillData(effectKey)
    if dataTb then
        for k, v in pairs(dataTb) do
            local data = Split(v, "-")
            local pos = tonumber(data[1]) -- 几号位
            if targets[pos] then
                local dmg = data[2] -- 伤害数值
                local left = data[3] -- 剩余船数
                -- if effectKey ~= "EK" then
                --     targets[pos]:animationCtrlByType(effectKey,nil,nil,nil,true)
                -- end
                -- print(targets[pos].area.."方"..pos.."号位被反伤，伤害="..dmg.."，剩余船数="..left)
                targets[pos]:attackedSelf(dmg.."-"..left)
            end
        end
    end
end

function battleScene:dispose()
    -- self:stopAction()
    
    if self.bsUtils then
        self.bsUtils:dispose()
        self.bsUtils = nil
    end
    if self.isAddFuSheBo == true then
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/dimensionalWar/dwRadiationBigSkill.png")
    end
    self.isAddFuSheBo = nil
    
    if self.isAddPaoTa == true then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceDomain/allianceDomainPaoTaImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/allianceDomainPaoTaImage.pvr.ccz")
    end
    self.isAddPaoTa = nil

    self.dockRefitDataIdx = {["EK"]=1, ["EP"]=1}
    if self.loadDockRefitImageFlag == true then
        G_rp("public/dockRefit/dockRefitBattleEffectImage")
    end
    self.loadDockRefitImageFlag = nil

    if self.loadShipFormationImageFlag == true then
        G_rp("public/shipFormation/shipFormationBattleEffect")
    end
    self.loadShipFormationImageFlag = nil

    if self.loadPoseidonImageFlag == true then
        G_rp("public/poseidon/poseidonBattleEffect")
    end
    self.loadPoseidonImageFlag = nil
    
    -- local musicSetting=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_musicSetting")
    -- if musicSetting==2 then
    StopBackGroundMusic()
    PlayBackGroundEffect(audioCfg.backGround)
    -- end
    --[[if self.superequipAcTb then
        for k,v in pairs(self.superequipAcTb) do
            if v then
                v:stopAllActions()
                v:removeFromParentAndCleanup(true)
                v = nil
            end
        end
        self.superequipAcTb = nil
    end--]]
    self.superequipAcTb = nil
    for k, v in pairs(self.allT1) do
        v:dispose()
        v = nil
    end
    for k, v in pairs(self.allT2) do
        v:dispose()
        v = nil
    end
    self.enterBattleScene = false
    self.fTickIndex = 0
    self.container = nil
    self.UIContainer = nil
    shellLayer = nil--子弹层
    tankLayer = nil--舰队层
    bombLayer = nil--爆炸效果层
    self.bulletLayer = nil
    self.weatherLayer = nil
    self.battleBgLayer = nil
    
    self.traceLayer = nil --痕迹2层
    self.shellLayer = nil --飞弹4层
    self.tankLayer = nil --坦克3层
    self.bombLayer = nil --爆炸效果5层
    self.topLayer = nil
    self.airshipLayer = nil
    self.mechaLayer = nil
    self.planeLayer = nil
    self.endBtnItemMenu = nil
    self.allT1 = nil
    self.allT1 = {}
    self.allT2 = nil
    self.allT2 = {}
    self.tickIndex = 1
    self.leftPlayerSp = nil
    self.rightPlayerSp = nil
    self.VSp = nil
    self.SSp = nil
    self.battleData = nil
    self.scheIndex = nil
    self.hhNum = 1
    self.startFire = false
    self.lFireIndex = 1
    self.rFireIndex = 1
    self.nextFire = 0
    self.isBattleEnd = false
    self.battleReward = nil
    self.chapterReward = nil --第一次通过章节的奖励
    self.battleAcReward = nil
    self.isBattleing = false
    self.isAttacker = nil
    self.isReport = false
    self.isFuben = false
    self.displayFlag = false
    self.isWin = nil --是否胜利(攻击者)
    
    self.ShakeStTime = 0 --震动开始时间
    self.isShakeing = false
    
    self.fastTickIndex = 0
    self.serverWarType = nil
    self.serverWarTeam = nil
    self.alienBattleData = nil
    self.heroData = nil
    self.heroSpTb = {}
    self.isShowHero = false
    G_releaseHeroImage()
    self.firstValue1 = 1000
    self.firstValue2 = 1000
    
    self.LightningSp = nil
    self.whiteLightSp = nil
    self.cloudsTb = nil
    self.otherWeatherType = nil
    self.OceanTb = nil
    self.waitForPlane = nil
    
    self.speedMul = nil
    self.speedIcon = nil
    self.isNewBufShow = true
    self.bfSkill = nil
    self.bfSkilledTb = {}
    self.rebel = nil
    self.anneal = nil

    self.maxRoundNum = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ship/tankRestraint.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("ship/tankRestraint.pvr.ccz")
    
    if newGuidMgr and newGuidMgr:isNewGuiding() == false then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/new_image_ocean.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/new_image_ocean.png")
        --新版战斗图片
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage.png")
        
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage2.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage2.png")
        
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage3.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage3.png")
        --旧版战斗图片
        -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/new_image_battle.plist")
        -- CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/new_image_battle.png")
        
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBoat/boatBuffSkill.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBoat/boatBuffSkill.png")
        
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienWeapon/aw_battle_skillImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/aw_battle_skillImage.pvr.ccz")

        if base.eliteShipSwitch==1 then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/eliteShip/eliteShipBattleImage.plist")
            CCTextureCache:sharedTextureCache():removeTextureForKey("public/eliteShip/eliteShipBattleImage.pvr.ccz")
        end
    end
    
    if self.fjTb then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/plane/battleImage/battlesPlaneCommon.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/plane/battleImage/battlesPlaneCommon.png")
    end

    if self.initialData and self.initialData.data.report.d.asreport then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/warAirShip/airshipBattleImages.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/warAirShip/airshipBattleImages.pvr.ccz")
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/warAirShip/airshipBattleImages1.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/warAirShip/airshipBattleImages1.pvr.ccz")
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/warAirShip/airshipBattleImages2.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/warAirShip/airshipBattleImages2.pvr.ccz")
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/warAirShip/airshipBattleImages3.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/warAirShip/airshipBattleImages3.pvr.ccz")
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/warAirShip/airshipBattleImages4.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/warAirShip/airshipBattleImages4.pvr.ccz")
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/warAirShip/airshipBattleImages5.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/warAirShip/airshipBattleImages5.pvr.ccz")
    end

    if self.initialData and self.initialData.data.report.d.dtEquip then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/domainTech/domainTechBattleImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/domainTech/domainTechBattleImage.pvr.ccz")
    end

    if base.armyUniformSwitch == 1 then
        spriteController:removePlist("public/armyUniform/armyUniformImage4.plist")
        spriteController:removeTexture("public/armyUniform/armyUniformImage4.pvr.ccz")
    end

    -- 超级装备相关技能
    if base.superEquipSwitch == 1 then
        G_rp("public/superEquip/superEquip_battleSkillImages")
    end

    if self.initialData and self.initialData.data and self.initialData.data.islandType == G_landType_YbtzMonster then
        G_rp("public/ybtz/ybtzBattleImages1")
    end

    G_rp("boatImage/pressedPkg/otherBattleSkillImg")
    G_rp("boatImage/pressedPkg/otherBattleSkillImg2")
    G_rp("boatImage/pressedPkg/otherBattleSkillImg3")
    G_rp("public/warStatue/coordinationEff2")
    G_rp("public/alienMonster/alienMonsterEffImage1")

    self.getEgg = nil
    self.zOrder = nil
    self.battleType = nil
    self.superEquipData = nil
    self.ecId = nil
    self.closeResultPanelHandler = nil
    self.initialData = nil
    self.isReplay = false
    self.shamRankChange = nil
    
    self.paoTaLayer = nil
    self.piaoLeiLayer = nil
    
    self.fjFireIndex = 0 --飞机开火索引
    self.fjFireIndexTotal = 0 --飞机开火索引总数
    self.fjNextFire = 0 --下一次开火的是哪边的飞机  1:左边 2:右边
    self.fjIsFire = false
    self.allPlane = {} --第7战斗位：左右两架飞机
    self.firstData = {} --原始数据，用于战斗回放
    self.fjSkillCd = nil -- 飞机技能cd
    self.fjWaitForFly = nil
    self.fjTb = nil
    
    self.tenderData = nil -- 补给舰数据
    self.tenderInfoSmallDialog = nil -- 补给品信息小面板
    self.tenderBuffTb = nil -- 补给舰buff数据
    
    if self.tenderInfoSmallDialog ~= nil and self.tenderInfoSmallDialog.close then
        self.tenderInfoSmallDialog:close()
        self.tenderInfoSmallDialog = nil
    end
    
    self.aiTb = nil
    self.aiBattleData = nil
    self.aiIsBlank = {}
    self.airShipS7={-1, -1}

    if armyGatherVoApi:checkIsGatherBoss(self.initialData) then
        armyGatherVoApi:removeBossPlist()
    end
    self.gatherDamageId = nil
    self.bfpSkill = nil
end
