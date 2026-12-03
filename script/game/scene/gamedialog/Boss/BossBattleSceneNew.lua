
BossBattleSceneNew = {
    UIContainer,
    container,
    
    battleBgLayer, --战斗背景
    shellLayer, --子弹层
    bulletLayer,
    tankLayer, --舰队层
    bombLayer, --爆炸效果层
    traceLayer, --痕迹层
    weatherLayer, --天气
    airshipLayer, -- 飞艇
    mechaLayer, -- 机甲

    topLayer, --UI下一层，静止层
    allT1 = {},
    allT2 = {},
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
    lFireIndex = 1, --左边开炮的坦克索引
    rFireIndex = 1, --右边开炮的坦克索引
    nextFire = 0, --下一次开火的是哪边的坦克  1:左边 2:右边
    fireIndex, --开火索引（用于检索后台返回的数据）
    fireIndexTotal, --开火索引总数
    startFire = false,
    fireTimer, --战斗开火计时器
    isBattleEnd = false,
    battleReward,
    battlePaused = false,
    isBattleing = false,
    isAttacker,
    isWin, --是否胜利(攻击者)
    
    isShakeing = false,
    ShakeStTime = 0,
    fastTickIndex = 0,
    
    endBtnItem = nil, --跳过按钮
    endBtnItemMenu = nil,
    
    resultStar = 1,
    heroSpTb = {},
    heroData = nil,
    isShowHero = false,
    firstValue1 = 1000,
    firstValue2 = 1000,
    otherWeatherType = nil,
    OceanTb = nil, --天气系统
    
    warSpeed = 1, --战斗播放速度
    enterBattleScene = false, --当前是否进入了战场
    fTickIndex = 0,
    
    speedIcon = nil, --战斗播放速度图标
    speedMul = nil,
    superEquipData = nil, --超级装备信息
    
    spcSkill = nil, --特殊技能，为了异性科技加的
    
    bfSkill, --开战前的BUF
    bfSkilledTb = {}, --已使用过的 开战前的BUF
    tenderData = nil, -- 补给舰数据
    tenderInfoSmallDialog = nil, -- 补给品信息小面板
    tenderBuffTb = nil, -- 补给舰buff数据
    airShipS7={-1, -1}, -- 飞艇s7技能的护盾初始层数
}

-- 初始化超时空补给品的图标
function BossBattleSceneNew:initTenderSp()
    if base.tenderSwitch ~= 1 then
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

function BossBattleSceneNew:initHeroSp()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")
    --乙方
    for k, v in pairs(self.allT2) do
        if self.heroData ~= nil and self.heroData[2] ~= nil and self.heroData[2][k] ~= nil and self.heroData[2][k] ~= "" then
            local heroVo = Split(self.heroData[2][k], "-")
            local heroSp = heroVoApi:getHeroIcon(heroVo[1], heroVo[3])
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
        
    end
    local infoItem = GetButtonItem("heroBtn1.png", "heroBtn2.png", "heroBtn1.png", showInfo, 11, nil, nil)
    infoItem:setAnchorPoint(ccp(0, 0))
    local infoBtn = CCMenu:createWithItem(infoItem);
    infoBtn:setAnchorPoint(ccp(0, 0))
    infoBtn:setPosition(ccp(20, self.container:getContentSize().height - 180))
    infoBtn:setTouchPriority(-281);
    self.container:addChild(infoBtn, 3);
    
    local fSp1 = CCSprite:createWithSpriteFrameName("positiveHead.png")
    fSp1:setPosition(ccp(120, 60))
    self.leftPlayerSp:addChild(fSp1)
    fSp1:setScale(0.7)
    
    local fSp2 = CCSprite:createWithSpriteFrameName("positiveHead.png")
    fSp2:setPosition(ccp(self.rightPlayerSp:getContentSize().width - 120, 60))
    self.rightPlayerSp:addChild(fSp2)
    fSp2:setScale(0.7)
    
    local leftPlayerLb1 = GetTTFLabel(self.firstValue2, 25)
    leftPlayerLb1:setAnchorPoint(ccp(0, 0.5))
    leftPlayerLb1:setPosition(ccp(fSp1:getContentSize().width + 3, fSp1:getContentSize().height / 2))
    fSp1:addChild(leftPlayerLb1)
    leftPlayerLb1:setColor(G_ColorYellow)
    
    local leftPlayerLb2 = GetTTFLabel(self.firstValue1, 25)
    leftPlayerLb2:setAnchorPoint(ccp(1, 0.5))
    leftPlayerLb2:setPosition(ccp(-3, fSp2:getContentSize().height / 2))
    fSp2:addChild(leftPlayerLb2)
    
end

function BossBattleSceneNew:init()
    self.bsUtils=battleSceneUtils:new(self)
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

    if base.armyUniformSwitch == 1 then
        G_ap("public/armyUniform/armyUniformImage4")
    end

    if coordinationCommandVoApi:checkSwitchOpen(false) == true then
        G_ap("public/warStatue/coordinationEff2")
    end

    if shipFormationVoApi:isOpen2() then
        G_ap("public/shipFormation/shipFormationBattleEffect")
    end

    if self.battleType == G_FIGHT_TYPE_YLBD then
        G_ap("public/acYlbd/acYlbdBattleImages1")
        G_ap("public/acYlbd/acYlbdBattleImages2")
        G_ap("public/acYlbd/acYlbdBattleImages3")
        -- G_ap("public/mecha/fight/mecha_battle") -- 龙脚下的水波

    end

    G_ap("public/dockRefit/dockRefitBattleEffectImage")
    
    local size = G_VisibleSize
    self.enterBattleScene = true
    
    self.container = CCLayer:create()
    self.UIContainer = CCLayer:create()
    self.UIContainer:setTouchEnabled(true)
    self.UIContainer:setBSwallowsTouches(true) --屏蔽底层响应
    self.UIContainer:setTouchPriority(-120)
    self.UIContainer:setContentSize(G_VisibleSize)
    
    self.leftPlayerSp = CCSprite:createWithSpriteFrameName("VS_leftInfo.png")
    self.rightPlayerSp = CCSprite:createWithSpriteFrameName("VS_rightInfo.png")
    
    self.leftPlayerSp:setAnchorPoint(ccp(0, 0))
    self.rightPlayerSp:setAnchorPoint(ccp(0, 0))
    
    --战斗双方信息显示
    local leftPName, rightPName
    if tonumber(self.playerData[2][1]) == nil or tonumber(self.playerData[2][1]) > 6 then
        leftPName = self.playerData[2][1]
        if tonumber(leftPName) ~= nil then
            leftPName = arenaVoApi:getNpcNameById(tonumber(leftPName))
        end
    else
        leftPName = getlocal("world_island_"..self.playerData[2][1])
    end
    if tonumber(self.playerData[1][1]) == nil or tonumber(self.playerData[1][1]) > 6 then
        rightPName = self.playerData[1][1]
        if tonumber(rightPName) ~= nil then
            rightPName = arenaVoApi:getNpcNameById(tonumber(rightPName))
        end
    else
        rightPName = getlocal("world_island_"..self.playerData[1][1])
    end
    local nameHeight = 70
    if platCfg.platUseUIWindow[G_curPlatName()] ~= nil and platCfg.platUseUIWindow[G_curPlatName()] == 2 then
        nameHeight = 65
    end
    
    if self.playerUid1 ~= nil and self.playerUid1 == 0 then
        rightPName = getlocal(rightPName)
    end
    if self.playerUid2 ~= nil and self.playerUid2 == 0 then
        leftPName = getlocal(leftPName)
    end
    
    -- local leftPlayerLb = GetTTFLabel(leftPName, G_getLS(22, 16))
    -- leftPlayerLb:setAnchorPoint(ccp(0, 1))
    -- leftPlayerLb:setPosition(ccp(110, 40))
    -- self.leftPlayerSp:addChild(leftPlayerLb)
    local leftPlayerLb = G_addWrapLb(self.leftPlayerSp, ccp(G_getW(self.leftPlayerSp)-75, 25), leftPName, G_getLS(22,16), 195, {anchorCcp=ccp(1, 0.5), lbType="right"})

    -- local rightPlayerLb = GetTTFLabel(rightPName, G_getLS(22, 16))
    -- rightPlayerLb:setAnchorPoint(ccp(1, 1))
    -- rightPlayerLb:setPosition(self.rightPlayerSp:getContentSize().width - 110, 40)
    -- self.rightPlayerSp:addChild(rightPlayerLb)
    local leftPlayerLb = G_addWrapLb(self.rightPlayerSp, ccp(70, 25), rightPName, G_getLS(22,16), 195, {anchorCcp=ccp(0, 0.5), lbType="left"})

    local leftPlayerLvLb = GetTTFLabel(G_LV()..self.playerData[2][2], 20)
    leftPlayerLvLb:setAnchorPoint(ccp(0, 1))
    leftPlayerLvLb:setPosition(ccp(20, nameHeight))
    self.leftPlayerSp:addChild(leftPlayerLvLb)
    leftPlayerLvLb:setColor(G_ColorYellow)
    local rightPlayerLvLb = GetTTFLabel(G_LV()..self.playerData[1][2], 20)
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
    self.container:setTouchPriority(-120)
    self.container:setContentSize(G_VisibleSize)
    
    self.battleBgLayer = CCLayer:create()
    self.traceLayer = CCLayer:create()
    self.tankLayer = CCLayer:create()
    self.shellLayer = CCLayer:create()
    self.bombLayer = CCLayer:create()
    self.topLayer = CCLayer:create()
    self.bulletLayer = CCLayer:create()
    self.weatherLayer = CCLayer:create()
    self.airshipLayer = CCLayer:create()
    self.mechaLayer = CCLayer:create()
    
    if self.OceanTb == nil then
        self.OceanTb = {1, 1, 2}
    end
    
    self:addOceanWeather()
    
    self.container:addChild(self.bulletLayer, 3) --鱼雷子弹层,3
    self.container:addChild(self.traceLayer, 4) --右边痕迹层,4
    self.container:addChild(self.tankLayer, 5) --右边坦克层,5
    self.container:addChild(self.shellLayer, 6) --右边子弹层6
    self.container:addChild(self.bombLayer, 7) --右边爆炸效果层7
    self.container:addChild(self.weatherLayer, 8)--天气层8
    self.container:addChild(self.airshipLayer, 9) -- 飞艇
    self.container:addChild(self.mechaLayer, 10) -- 飞艇
    
    local clipper = CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(size.width, size.height * 0.8))
    clipper:setAnchorPoint(ccp(0, 0))
    clipper:setPosition(0, 0)
    local stencil = CCDrawNode:getAPolygon(size, 0.25, 0.7)
    clipper:setStencil(stencil) --遮罩
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    
    self.topLayer:setAnchorPoint(ccp(0, 0))
    self.container:addChild(self.topLayer, 10)
    sceneGame:addChild(self.container, 5)
    sceneGame:addChild(self.UIContainer, 6)
    
    --隐藏面板
    storyScene:setHide(false)
    if storyScene.checkPointDialog[1] ~= nil then
        storyScene.checkPointDialog[1]:setHide()
    end
    if allianceFubenScene then
        allianceFubenScene:setHide()
    end
    for k, v in pairs(base.commonDialogOpened_WeakTb) do
        v:setDisplay(false) --隐藏所有commonDialog面板
    end
    for k, v in pairs(G_SmallDialogDialogTb) do
        if v and v.setDisplay then
            v:setDisplay(false) --隐藏所有smallDialog面板
        end
    end
    
    local function vsAction(...)
        --vs 动画
        self:showVSAction()
    end
    
    self.container:setScale(1.8)
    
    local ccfun = CCCallFunc:create(vsAction)
    local scaleto = CCScaleTo:create(1.5, 1, 1)
    local seq = CCSequence:createWithTwoActions(scaleto, ccfun)
    self.container:runAction(seq)
    
    local function showEndBtn()
        
        if self.isBattleEnd == false then
            self.endBtnItemMenu:setPosition(ccp(size.width - self.endBtnItem:getContentSize().width, 20))
        end
    end
    
    local function endFunc()
        PlayEffect(audioCfg.mouseClick)
        
        print("self.isBattleEnd:: ", self.isBattleEnd)
        if self.isBattleEnd == false then
            if self.fireTimer ~= nil then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
            end
            self.isBattleEnd = true
            self:showResuil()
        end
    end
    
    local btnTextSize = 30
    
    if G_getCurChoseLanguage() == "ru" then
        btnTextSize = 20
    end
    
    self.endBtnItem = GetButtonItem("skipPlaybtn.png", "skipPlaybtn.png", "skipPlaybtn.png", endFunc, nil, getlocal("skipPlay"), G_t8)
    self.endBtnItem:setPosition(0, 0)
    self.endBtnItem:setAnchorPoint(CCPointMake(0, 0))
    self.endBtnItemMenu = CCMenu:createWithItem(self.endBtnItem)
    
    self.endBtnItemMenu:setTouchPriority(-203)
    
    self.endBtnItemMenu:setPosition(ccp(size.width - self.endBtnItem:getContentSize().width + 10000, 20))
    self.UIContainer:addChild(self.endBtnItemMenu, 15)
    
    local ccdelay = CCDelayTime:create(3)
    local ffunc = CCCallFuncN:create(showEndBtn)
    local fseq = CCSequence:createWithTwoActions(ccdelay, ffunc)
    self.UIContainer:runAction(fseq)
    
    if self.warSpeed > 1 then
        self.warSpeed = 1
    end
    
    self:initTenderSp()
end

function BossBattleSceneNew:ChangeSpeed()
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

function BossBattleSceneNew:addOceanWeather()
    
    if self.OceanTb then
        print(self.OceanTb[1], self.OceanTb[2], self.OceanTb[3])
        self:addOceanSp()
        if self.OceanTb[2] then
            self:addWeather(self.OceanTb[2])
        end
        if self.OceanTb[3] then
            self:addBattleLand(self.OceanTb[3])
        end
    end
end

function BossBattleSceneNew:addWeather(wtype)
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

function BossBattleSceneNew:addOceanSp()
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
function BossBattleSceneNew:addWeatherByType(wtype)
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
function BossBattleSceneNew:addOtherWeatherByType(wtype)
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

function BossBattleSceneNew:addBattleLand(landtype)--战斗地形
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
function BossBattleSceneNew:initData(data, zOrder, closeResultPanelHandler)
    self.canTick=true
    print("开始战斗:_______________")
    -- G_dayin(data)
    self.isBattleing = true
    -- 保存初始化数据，用于重播战斗
    self.initialData = data
    --击杀炮头
    if data.destoryPaotou then
        self.destoryPaotou = data.destoryPaotou
    end
    if self.destoryPaotou == nil then
        self.destoryPaotou = {}
    end

    self.battleType = data.battleType

    if data.data.worldboss and data.data.worldboss.boss then
        self.bossDamage = data.data.worldboss.boss[5] - (data.data.worldboss.boss[2] - data.data.worldboss.boss[3])
    elseif self.battleType == G_FIGHT_TYPE_YLBD then
        self.bossDamage = self.initialData.dmg
    end
    if self.bossDamage == nil then
        self.bossDamage = 0
    end

    if closeResultPanelHandler then
        self.closeResultPanelHandler = closeResultPanelHandler
    end
    
    self.isAttacker = data.isAttacker
    if self.isAttacker == nil then
        self.isAttacker = true
    end
    self.battleData = data.data.report.d.d or data.data.report.d
    if self.battleType ~= G_FIGHT_TYPE_YLBD and self.initialData.isYbtzBoss ~= true then
        table.insert(self.battleData, {"999999-0", "999999-0", "999999-0", "999999-0", "999999-0", "999999-0"})
    end
    -- table.insert(self.battleData,{"9-0","9-0","9-0","9-0","9-0","9-0"})--飞机
    -- table.insert(self.battleData,{"999999-0","999999-0","999999-0","999999-0","999999-0","999999-0"})--开炮1
    -- table.insert(self.battleData,{"7-0","7-0","7-0","7-0","7-0","7-0"})--开炮2
    -- table.insert(self.battleData,{"6-0","6-0","6-0","6-0","6-0","6-0"})--开炮3
    -- table.insert(self.battleData,{"5-0","5-0","5-0","5-0","5-0","5-0"})--开炮4
    local t1 = {[2] = {"a99999", 1}}
    
    self.spcSkill = data.data.report.d.ab--特殊技能，为了异性科技加的
    self.playerData = data.data.report.p
    self.battleReward = data.data.report.r
    self.heroData = data.data.report.h
    self.superEquipData = data.data.report.se
    self.addResPathTb = {}
    if self.initialData.isYbtzBoss == true then
    elseif BossBattleVoApi then
        data.data.report.p[1] = {getlocal("BossBattle_name"), BossBattleVoApi:getBossLv(), 0, 0}
    end
    if self.battleType == G_FIGHT_TYPE_YLBD then
        data.data.report.p[1] = {getlocal("ac_ylbd_lb_bossName"), self.initialData.bLv, 0, 0}
    end
    data.data.report.t[1] = t1
    
    if platCfg.platCfgNewWayAddTankImage then
        for k, v in pairs(data.data.report.t[1]) do
            if v[1] then
                local tid = tonumber(RemoveFirstChar(v[1]))
                self:addRes(tid)
            end
        end
        for k, v in pairs(data.data.report.t[2]) do
            if v[1] then
                local tid = tonumber(RemoveFirstChar(v[1]))
                self:addRes(tid)
            end
        end
    end
    
    if data.data.report.ocean then
        self.OceanTb = data.data.report.ocean
    end
    self.resultStar = data.data.report.star
    
    self.bfSkill = G_clone(data.data.report.d.bfs) --开战前的BUF（特效显示等等）
    
    -- 补给舰数据
    if data.data.report.d.tender then
        self.tenderData = tenderVoApi:formatBattleTender(data.data.report.d.tender)
        if data.data.report.d.tds then
            -- 整理buff数据
            self.tenderBuffTb = tenderVoApi:formatBattleTenderBuff(data.data.report.d.tds)
        end
    end
    
    self:startBattle(data.data.report.t[1], data.data.report.t[2])
end

function BossBattleSceneNew:addRes(tid)

    local str
    local str2
    if tid == 99999 then
        str = "ship/t99999Image.plist"
        str2 = "ship/t99999Image.pvr.ccz"
    else
        local tid = GetTankOrderByTankId(tid)
        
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
    end
    
    local tb = {str, str2}
    table.insert(self.addResPathTb, tb)

    spriteController:addPlist(tb[1])
    spriteController:addTexture(tb[2])
end

function BossBattleSceneNew:removeRes()
    if self.addResPathTb and SizeOfTable(self.addResPathTb) > 0 then
        for k, v in pairs(self.addResPathTb) do
            spriteController:removePlist(v[1])
            spriteController:removeTexture(v[2])
        end
    end
end

--派坦克出战 t1:右上角  t2:左下角   格式:{[1]={1,13},[3]={2,190},[4]={3,56}}  {[位置索引]={船类型编号1-20,船数量}}
function BossBattleSceneNew:startBattle(t1, t2)
    self:init()
    -- local musicSetting=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_musicSetting")
    -- if musicSetting==2 then
    StopBackGroundMusic()
    PlayBackGroundEffect(audioCfg.battleGround)
    --    SimpleAudioEngine:sharedEngine():setBackgroundMusicVolume(1)
    -- end
    
    require "luascript/script/game/scene/tank/tank"
    require "luascript/script/game/scene/tank/plane"
    for k = 1, 6 do
        if t1[k] ~= nil and #t1[k] > 0 then
            if t1[k][2] > 0 then
                local tankSp
                if self.battleType == G_FIGHT_TYPE_4TH then
                    require "luascript/script/game/scene/tank/tank4th"
                    tankSp = tank4th:new(t1[k][1], t1[k][2], k, 1, false, self, nil, self.initialData)
                else
                    tankSp = tank:new(t1[k][1], -1, k, 1, false, self, nil, self.initialData)
                end

                self.allT1[k] = tankSp
            else
                local tankSp = tank:new("a99999", -1, k, 1, true, self)
                self.allT1[k] = tankSp
            end
        else
            local tankSp
            if self.battleType == G_FIGHT_TYPE_4TH then
                require "luascript/script/game/scene/tank/tank4th"
                tankSp = tank4th:new("a99997", -1, k, 1, true, self, nil, self.initialData)
            else
                tankSp = tank:new("a99999", -1, k, 1, true, self)
            end
            self.allT1[k] = tankSp

        end
        if t2[k] ~= nil and #t2[k] > 0 then
            if t2[k][2] > 0 then
                local tankSp = tank:new(t2[k][1], t2[k][2], k, 2, false, self, nil, self.initialData)
                self.allT2[k] = tankSp
            else
                local tid = tonumber(RemoveFirstChar("a10001"))
                self:addRes(tid)
                local tankSp = tank:new("a10001", 1, k, 2, true, self)
                self.allT2[k] = tankSp
            end
        else
            local tid = tonumber(RemoveFirstChar("a10001"))
            self:addRes(tid)
            local tankSp = tank:new("a10001", 1, k, 2, true, self)
            self.allT2[k] = tankSp
            self:addRes(tid)
        end
        
    end
    if base.heroSwitch == 1 then
        self:initHeroSp()
    end
end

function BossBattleSceneNew:showVSAction()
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
end

function BossBattleSceneNew:vsMoveAction()
    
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

function BossBattleSceneNew:moveToUp()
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

function BossBattleSceneNew:showHH() --显示回合
    local size = G_VisibleSize
    self.hhSp = CCSprite:createWithSpriteFrameName("VS_RoundBg.png")
    self.hhSp:setAnchorPoint(ccp(0.5, 0.5))
    self.hhSp:setPosition(ccp(size.width / 2, size.height - 91))
    self.UIContainer:addChild(self.hhSp, 20)
    --self.playerData=
    self.hhLb = GetTTFLabel(getlocal("battle_Count", {self.hhNum}), 22)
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

--播放装备动画
function BossBattleSceneNew:showSuperEquipAc()
    --战斗双方信息显示
    local leftPName, rightPName
    if tonumber(self.playerData[2][1]) == nil or tonumber(self.playerData[2][1]) > 6 then
        leftPName = self.playerData[2][1]
        if tonumber(leftPName) ~= nil then
            leftPName = arenaVoApi:getNpcNameById(tonumber(leftPName))
        end
    else
        leftPName = getlocal("world_island_"..self.playerData[2][1])
    end
    if tonumber(self.playerData[1][1]) == nil or tonumber(self.playerData[1][1]) > 6 then
        rightPName = self.playerData[1][1]
        if tonumber(rightPName) ~= nil then
            rightPName = arenaVoApi:getNpcNameById(tonumber(rightPName))
        end
    else
        rightPName = getlocal("world_island_"..self.playerData[1][1])
    end
    local nameHeight = 70
    if platCfg.platUseUIWindow[G_curPlatName()] ~= nil and platCfg.platUseUIWindow[G_curPlatName()] == 2 then
        nameHeight = 65
    end
    
    if self.playerUid1 ~= nil and self.playerUid1 == 0 then
        rightPName = getlocal(rightPName)
    end
    if self.playerUid2 ~= nil and self.playerUid2 == 0 then
        leftPName = getlocal(leftPName)
    end

    if self.battleType == G_FIGHT_TYPE_YLBD then -- 银龙部队
        rightPName =getlocal("ac_ylbd_lb_bossName")
    elseif self.initialData.isYbtzBoss == true then -- 佣兵挑战boss
        rightPName =getlocal("ybtz_lb_bName")
    end
    
    -- 区域战npc昵称
    if self.battleType == 1 then
        if tonumber(self.playerData[1][1]) == -1 then
            rightPName = getlocal("local_war_npc_name")
        end
        if tonumber(self.playerData[2][1]) == -1 then
            leftPName = getlocal("local_war_npc_name")
        end
    end
    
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
        end
        local leftPanel = CCSprite:createWithSpriteFrameName("superEquipBattle_bgBlue.png") --LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",capInSet,cellClick)--对话背景
        leftPanel:ignoreAnchorPointForPosition(false)
        leftPanel:setAnchorPoint(ccp(1, 0.5))
        leftPanel:setPosition(ccp(0, G_VisibleSizeHeight * 0.35))
        self.UIContainer:addChild(leftPanel)
        
        local leftPlayerLb = GetTTFLabel(leftPName, 22)
        leftPlayerLb:setAnchorPoint(ccp(0, 1))
        leftPlayerLb:setPosition(ccp(20, leftPanel:getContentSize().height - 10))
        leftPanel:addChild(leftPlayerLb)
        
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
            leftEquipIcon = superEquipVoApi:getEquipIconNoBg(leftEquipKey, 22)
        end
        leftEquipIcon:setAnchorPoint(ccp(0, 0))
        leftEquipIcon:setPosition(ccp(37, 35))
        leftPanel:addChild(leftEquipIcon)
        
        if attUp ~= nil then
            local startY = leftPanel:getContentSize().height - 80 -- 220- 10 - 50/2
            local startX = 230
            for k, v in pairs(attUp) do
                
                local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..k), 20)
                attNameLb:setAnchorPoint(ccp(0, 0))
                attNameLb:setPosition(ccp(startX, startY))
                leftPanel:addChild(attNameLb)
                
                self.attLbAdd = GetTTFLabel(redEquipVoApi:getEffectValueStr(k, v), 20)
                self.attLbAdd:setAnchorPoint(ccp(0, 0))
                self.attLbAdd:setPosition(ccp(startX + attNameLb:getContentSize().width, startY))
                self.attLbAdd:setColor(G_ColorGreen)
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
        end
        local rightPanel = CCSprite:createWithSpriteFrameName("superEquipBattle_bgRed.png")--LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",capInSet,cellClick)--对话背景
        rightPanel:ignoreAnchorPointForPosition(false)
        rightPanel:setAnchorPoint(ccp(0, 0.5))
        rightPanel:setPosition(ccp(G_VisibleSizeWidth, G_VisibleSizeHeight * 0.65))
        self.UIContainer:addChild(rightPanel)
        
        local rightPlayerLb = GetTTFLabel(rightPName, 22)
        rightPlayerLb:setAnchorPoint(ccp(1, 1))
        rightPlayerLb:setPosition(rightPanel:getContentSize().width - 20, rightPanel:getContentSize().height - 10)
        rightPanel:addChild(rightPlayerLb)
        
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
            rightEquipIcon = superEquipVoApi:getEquipIconNoBg(rightEquipKey, 22)
        end
        rightEquipIcon:setAnchorPoint(ccp(1, 0))
        rightEquipIcon:setPosition(ccp(rightPanel:getContentSize().width - 37, 35))
        rightPanel:addChild(rightEquipIcon)
        
        if attUp ~= nil then
            local startY = rightPanel:getContentSize().height - 80 -- 220- 10 - 50/2
            local startX = rightPanel:getContentSize().width - 300
            for k, v in pairs(attUp) do
                local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..k), 20)
                attNameLb:setAnchorPoint(ccp(0, 0))
                attNameLb:setPosition(ccp(startX, startY))
                rightPanel:addChild(attNameLb)
                
                self.attLbAdd = GetTTFLabel(redEquipVoApi:getEffectValueStr(k, v), 20)
                self.attLbAdd:setAnchorPoint(ccp(0, 0))
                self.attLbAdd:setPosition(ccp(startX + attNameLb:getContentSize().width, startY))
                self.attLbAdd:setColor(G_ColorGreen)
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
function BossBattleSceneNew:showFightUpAc()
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
                
                local fightAddLb = GetTTFLabel(getlocal("superEquip_fightAdd"), 20)
                fightAddLb:setColor(G_ColorGreenLine)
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
                
                local fightAddLb = GetTTFLabel(getlocal("superEquip_fightAdd"), 20)
                fightAddLb:setColor(G_ColorGreenLine)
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

function BossBattleSceneNew:fireTick(kzhzParm)
    print("BossBattleSceneNew:fireTick: ", self.fireIndex)
    --==========以下是空中轰炸==========
    local kzhz = nil
    if kzhzParm ~= nil and kzhzParm == true then
        kzhz = true
    end
    local cdData = self.battleData[self.fireIndex]
    
    if cdData ~= nil then
        if cdData[1] == "@" then --空中轰炸
            kzhz = true
            self.fireIndex = self.fireIndex + 1
        end
    end
    --==========以上是空中轰炸==========
    print("_____________玩家信息————————————————————")
    --G_dayin(self.playerData)
    local battleEnd = false
    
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
    
    local fireTank = nil --当前开火的坦克
    for k = self.lFireIndex, 6 do -- 左边先开火
        if self.allT2[k] ~= nil and self.allT2[k].isSpace == false and self.allT2[k].willDie == false then
            fireTank = self.allT2[k]
            self.lFireIndex = k + 1
            do
                break
            end
        end
    end
    
    if fireTank == nil then --左方 本轮没有要开火的坦克了
        self.lFireIndex = 7
        if self.initialData.isYbtzBoss == true and self.initialData.data.report.isdie == 1 then
            self.allT1[2].willDie = true
        end
        
        if self.allT1[2] ~= nil and self.allT1[2].isSpace == false and self.allT1[2].willDie == false then
            fireTank = self.allT1[2]
        end
        
        -- for k=self.rFireIndex,6 do  --右方开火 Boss开火
        --     if self.allT1[2]~=nil and self.allT1[2].isSpace==false and self.allT1[2].willDie==false then
        --         fireTank=self.allT1[2]
        --         self.rFireIndex=k+1
        --         do
        --             break
        --         end
        --     end
        -- end
        if fireTank == nil then --双方 本轮都没有要开火的坦克了
            if self:isBattleFinished() then
                battleEnd = true --结束战斗
            else
                -- 本轮双方都已开火
                do
                    return
                end
            end
        end
    end
    
    local btdata = self.battleData[self.fireIndex] --此次开火的数据
    self.fireIndex = self.fireIndex + 1
    --G_dayin(btdata)
    
    local isAttackSelf = false
    local islunkong = false
    if btdata == nil then
        do return end
    end
    
    if fireTank ~= nil then
        local beAttackedTanks, attackPos = self:getBeAttackedTanks(fireTank, kzhz, btdata)
        
        local len = SizeOfTable(beAttackedTanks)
        if len > 0 then
            if kzhz == nil then
                local realAttackData,isSingleData = nil,nil
                isAttackSelf, realAttackData, islunkong, isSingleData = self:checkIsAttackSelf(btdata[1])
                if isAttackSelf == true then
                    fireTank:attackedSelf(realAttackData)
                else
                    
                    -- 开火动画
                    if fireTank.area == 1 then -- boss 攻击进攻方所有船只，4个普通开火+飞机
                        fireTank:setFire(0.02, 4)
                    else
                        local fireNum = len
                        if tankCfg[fireTank.tankId].type == "8" then
                            fireNum = 3--todo 为什么是3航母不是应该是6吗？-- 答案：航母是开出去了3艘飞机
                        end
                        if islunkong==false then
                            fireTank:setFire(0.02, fireNum)
                        end
                    end
                    
                    if tankCfg[fireTank.tankId].type ~= "8" then
                        
                        local stindex = 1
                        local edindex = len
                        local stepindex = 1
                        
                        local isInvert = false
                        
                        if fireTank.area == 2 and tankCfg[fireTank.tankId].type == "1" then
                            
                            stindex = len
                            edindex = 1
                            stepindex = -1
                            isInvert = true
                        end
                        
                        for mm = stindex, edindex, stepindex do
                            --以下返回3个字段，攻击者的技能效果、被攻击者的技能效果、排除掉技能效果后的战斗数据（同旧的的数据格式一致，减少代码修改量）
                            print("mm: ", mm)
                            local attackerData, beAttackerData, retData = self:checkAnimEffectByData(btdata[mm])
                            if attackerData ~= nil then
                                for eindex = 1, #attackerData do
                                    print("mimimi=", attackerData[eindex])
                                    if attackerData[eindex] == "G" then
                                        fireTank.isG = true
                                        beAttackedTanks[mm]:animationCtrlByType(attackerData[eindex])
                                    else
                                        fireTank:animationCtrlByType(attackerData[eindex])
                                    end
                                end
                            end
                            if islunkong == false then
                                if tankCfg[fireTank.tankId].type == "1" then
                                    local fireShellPos = mm
                                    if fireTank.area == 2 then
                                        beAttackedTanks[mm]:beAttacked((0.3 + 0.15 * fireShellPos) / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[mm] or retData, nil, beAttackerData, fireTank.isG, nil, fireTank.pos, fireShellPos, nil, attackPos[mm])
                                    else
                                        beAttackedTanks[mm]:beAttacked((0.3 + 0.15 * fireShellPos) / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[mm] or retData, nil, beAttackerData, fireTank.isG, nil, fireTank.pos, fireShellPos)
                                    end
                                elseif tankCfg[fireTank.tankId].type == "4" then
                                    if fireTank.area == 2 then
                                        beAttackedTanks[mm]:beAttacked((0.4 + 0.5 * (mm - 1)) / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[mm] or retData, nil, beAttackerData, fireTank.isG, nil, fireTank.pos, mm, nil, attackPos[mm])
                                    else
                                        beAttackedTanks[mm]:beAttacked((0.4 + 0.5 * (mm - 1)) / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[mm] or retData, nil, beAttackerData, fireTank.isG, nil, fireTank.pos, mm)
                                    end
                                else
                                    beAttackedTanks[mm]:beAttacked(0.5 / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[mm] or retData, nil, beAttackerData, fireTank.isG, nil, fireTank.pos, nil, nil, attackPos[mm])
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
                        if tankCfg[fireTank.tankId].type == "8" then --火箭炮特殊处理
                            local curAttNums = 6
                            if (tankCfg[fireTank.tankId].abilityID and tankCfg[fireTank.tankId].abilityID == "bk") or battleScene:hasSpcSkil(fireTank.area, "bk", "a"..fireTank.tankId) or self.battleType == G_FIGHT_TYPE_YLBD or self.initialData.isYbtzBoss == true then
                                curAttNums = SizeOfTable(btdata)
                            end
                            for tsk = 1, curAttNums do
                                if tankCfg[fireTank.tankId].abilityID == "i" or tankCfg[fireTank.tankId].abilityID == "bk" or battleScene:hasSpcSkil(fireTank.area, "i", "a"..fireTank.tankId) or battleScene:hasSpcSkil(fireTank.area, "bk", "a"..fireTank.tankId) then --沙暴火箭炮
                                    
                                    if btdata[tsk] == nil then
                                        do
                                            break
                                        end
                                    end
                                    
                                    local attackerData, beAttackerData, retData = self:checkAnimEffectByData(btdata[tsk])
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
                                            print("sbhj...", tsk, sbhj)
                                            local retLeftNum = beAttackedTanks[dataID]:beAttacked((0.5 + tsk * 0.05) / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[tsk] or retData, true, beAttackerData, nil, nil, fireTank.pos, tsk)
                                            if retLeftNum == 0 then --第dataID个被摧毁了
                                                beAttackedTanks[dataID] = nil
                                            end
                                            do
                                                break
                                            end
                                        else
                                            dataID = dataID + 1
                                            if dataID > 6 then
                                                dataID = 1
                                            end
                                        end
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
                                    local isYlbdAtk = nil
                                    if fireTank and fireTank.isYlbd == true then
                                        isYlbdAtk = true
                                    end
                                    local otherParams = {}
                                    -- if hasIDs[tsk]~=nil then
                                    if (hasIDs[tsk] ~= nil and fireTank.area == 1) or (fireTank.area == 2 and BossBattleVoApi and BossBattleVoApi:checkPaoTouLive(tsk) == true and btdata[dataID] ~= nil) or ((self.battleType == G_FIGHT_TYPE_YLBD or self.initialData.battleType == G_FIGHT_TYPE_4TH) and btdata[dataID] ~= nil) then --此位置有目标坦克
                                        print("正常战斗~", tsk)
                                        print("获取数据id : ", dataID)
                                        local attackerData, beAttackerData, retData = self:checkAnimEffectByData(btdata[dataID])
                                        if islunkong == true then
                                            fireTank:animationCtrlByType(attackerData[1])
                                            do break end
                                        end
                                        if attackerData ~= nil then
                                            for eindex = 1, #attackerData do
                                                fireTank:animationCtrlByType(attackerData[eindex])
                                            end
                                        end
                                        otherParams.isYlbdAtk = isYlbdAtk
                                        otherParams.is4thBossAtk = fireTank.is4thBoss

                                        beAttackedTanks[dataID]:beAttacked((beAttackedTanks[dataID].pos > 3 and 0.5 or 0.55) / self.warSpeed, fireTank.tid, 23, retData == nil and btdata[tsk] or retData, true, beAttackerData, nil, nil, fireTank.pos, tsk, nil, nil, nil, nil, nil, otherParams)
                                        dataID = dataID + 1
                                    elseif fireTank.tankId == 10038 then -- 可能出现只打一个目标的概况，除了被攻击的位置，别的不处理
                                    else --打在空地上
                                        print("打在空地上了~~~", tsk)
                                        local dataTbs
                                        if fireTank.area == 1 then
                                            dataTbs = self.allT2
                                            dataTbs[tsk]:beAttacked((dataTbs[tsk].pos > 3 and 0.5 or 0.55) / self.warSpeed, fireTank.tid, 23, "23-1", true, nil, nil, nil, fireTank.pos, tsk)
                                        else
                                            dataTbs = self.allT1
                                            dataTbs[2]:beAttacked((dataTbs[tsk].pos > 3 and 0.5 or 0.55) / self.warSpeed, fireTank.tid, 23, "23-1", true, nil, nil, nil, fireTank.pos, tsk, true)
                                        end
                                        
                                    end
                                end
                            end
                        end
                    end
                end
            else --空中轰炸
                for mm = 1, len do
                    beAttackedTanks[mm]:beAttacked(beAttackedTanks[mm].pos > 3 and 0.2 or 0.3, 1, 23, btdata[mm], true, nil, nil, nil, nil, mm)
                end
            end
        end
    end

    if self.fireIndex > self.fireIndexTotal then
        battleEnd = true
    end

    if battleEnd == true then
        local function battleResult()
            if self.isBattleEnd == false then
                self.isBattleEnd = true
                if self.fireTimer ~= nil then
                    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
                end
                self:showResuil()
            end
        end

        -- 飞艇主动技能释放
        local function showAirshipSkill()
            -- 飞艇是不是还有技能需要释放
            if self.bsUtils:checkHasAirShipSkill_hhOver(self.hhNum) == true or self.bsUtils:checkHasAirShipSkill_hhOver(self.hhNum) == true then
                self.bsUtils:showAirShipSkillPanel(battleResult, self.hhNum, false)
            else
                battleResult()
            end
        end
        
        local timeDelay = 3
        local delayTime = CCDelayTime:create(timeDelay/self.warSpeed) --延时两秒再弹出结束面板
        local delayfunc = CCCallFuncN:create(showAirshipSkill)
        local seq = CCSequence:createWithTwoActions(delayTime, delayfunc)
        self.container:runAction(seq)
    end
    local nextDData = self.battleData[self.fireIndex]
    if nextDData ~= nil then
        if nextDData[1] == "$" then --本轮攻击要双击
            self.fireIndex = self.fireIndex + 1 -- 跳过这条没有的攻击数据
            self.lFireIndex = self.lFireIndex - 1-- 刚开炮的船再开炮一次
        end
    end
    if islunkong == true then
        self:fireTick()
    end
    if isAttackSelf == true and fireTank ~= nil and fireTank.isSpace ~= true then
        self.lFireIndex = self.lFireIndex - 1
        self:fireTick()
    end
end

function BossBattleSceneNew:tick()
    if self.isBattleEnd == true then
        do
            return
        end
    end
    if self.endBtnItemMenu ~= nil then
        self.endBtnItemMenu:setTouchPriority(-203)
    end
    
    if self.startFire == true then
        --这里正式启动战斗
        if self.battlePaused == true then
            
            do
                return
            end
        end
        
        local function fireTickHandler()
            self.fTickIndex = self.fTickIndex + 1
            -- if self.fireIndex == self.fireIndexTotal then
            --   if  self.fTickIndex%(4/self.warSpeed)==0 then
            --     self:fireTick()
            --   end
            -- else
            if self.fTickIndex % (2 / self.warSpeed) == 0 then
                self:fireTick()
            end
            -- end
        end
        self.fireIndex = 1
        self.fireIndexTotal = #self.battleData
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
    end
    for k, v in pairs(self.allT2) do
        v:tick()
    end
end

function BossBattleSceneNew:getBossTankNum()
    local tankTb = {}
    local paotou = {}
    if BossBattleVoApi then
        paotou = BossBattleVoApi:getBossPaotou()
    end
    if self.battleType == G_FIGHT_TYPE_YLBD or self.battleType == G_FIGHT_TYPE_4TH then
        paotou = {1, 1, 1, 1, 1, 1}
    end
    for k, v in pairs(paotou) do
        if v and v == 1 then
            tankTb[k] = self.allT1[2]
        end
    end
    return tankTb
end

--获取被开火坦克攻击的坦克
function BossBattleSceneNew:getBeAttackedTanks(fireTank, isSelectAll, battleData)
    local aimTanks
    local retTb = {}
    local attackPos = {}
    if fireTank.area == 1 then
        aimTanks = self.allT2
    else
        aimTanks = self:getBossTankNum()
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
    
    local attackType = fireTank.attackType[fireTank.tankId] --攻击类型 1:单体 2:横排 3:纵排 6:全体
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
            if aimTanks[v] ~= nil and aimTanks[v].isSpace == false then
                --retTb[v]=aimTanks[v]
                table.insert(retTb, aimTanks[v])
                table.insert(attackPos, v)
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
            
            print("v[1]: ", v[1])
            print("v[2]: ", v[2])
            
            print("aimTanks[v[1]]: ", aimTanks[v[1]])
            print("aimTanks[v[2]]: ", aimTanks[v[2]])
            if (aimTanks[v[1]] ~= nil and aimTanks[v[1]].isSpace == false) or (aimTanks[v[2]] ~= nil and aimTanks[v[2]].isSpace == false) then
                if aimTanks[v[1]] ~= nil and aimTanks[v[1]].isSpace == false then
                    table.insert(retTb, aimTanks[v[1]])
                    table.insert(attackPos, v[1])
                    print("add1: ", v[1])
                end
                if aimTanks[v[2]] ~= nil and aimTanks[v[2]].isSpace == false then
                    table.insert(retTb, aimTanks[v[2]])
                    table.insert(attackPos, v[2])
                    print("add1: ", v[2])
                end
                do
                    break -- 只能取出一组数据
                end
            end
        end
    elseif attackType == 3 then
        local tempTb = {{1, 4}, {2, 5}, {3, 6}} -- 战列舰横排选择，每次选3个。
        for k, v in pairs(tempTb) do
            if aimTanks[v[1]] ~= nil and aimTanks[v[1]].isSpace == false then
                table.insert(retTb, aimTanks[v[1]])
                table.insert(attackPos, v[1])
                print("战列舰add1: ", v[1])
            elseif aimTanks[v[2]] ~= nil and aimTanks[v[2]].isSpace == false then
                table.insert(retTb, aimTanks[v[2]])
                table.insert(attackPos, v[2])
                print("战列舰add2: ", v[2])
            end
        end
    elseif attackType == 6 then
        for k = 1, 6 do
            if aimTanks[k] ~= nil and aimTanks[k].isSpace == false then
                table.insert(retTb, aimTanks[k])
                table.insert(attackPos, k)
            end
        end
    elseif attackType == 7 then
        local tempTb = {{4, 1}, {5, 2}, {6, 3}}
        for k, v in pairs(tempTb) do
            if aimTanks[v[1]] ~= nil and aimTanks[v[1]].isSpace == false and aimTanks[v[1]].willDie == false then
                table.insert(retTb, aimTanks[v[1]])
            elseif aimTanks[v[2]] ~= nil and aimTanks[v[2]].isSpace == false and aimTanks[v[2]].willDie == false then
                table.insert(retTb, aimTanks[v[2]])
            end
        end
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
    return retTb, attackPos
end

--添加一个坑
function BossBattleSceneNew:addDig(area, pos, sp)
    sp:setPosition(pos)
    self.traceLayer:addChild(sp, 30)
    
end
--添加爆炸冒烟动画
function BossBattleSceneNew:addDie(area, pos, sp)
    sp:setPosition(pos)
    self.bombLayer:addChild(sp, 10)
end

function BossBattleSceneNew:addSubLife(area, pos, sp, bj)
    sp:setPosition(pos)
    self.topLayer:addChild(sp)
    sp:setScale(0.7)
    
    local function subMvEnd()
        sp:removeFromParentAndCleanup(true)
        sp = nil
    end
    local staPoint = pos
    local subMvTo = CCMoveTo:create(0.2 / self.warSpeed, ccp(staPoint.x, staPoint.y + 50))
    local delayTime = CCDelayTime:create(0.3 / self.warSpeed)
    local subMvTo2 = CCMoveTo:create(0.4 / self.warSpeed, ccp(staPoint.x, staPoint.y + 180))
    local subfunc = CCCallFuncN:create(subMvEnd);
    local fadeOut = CCFadeTo:create(0.4 / self.warSpeed, 0)
    local fadeArr = CCArray:create()
    fadeArr:addObject(subMvTo2)
    fadeArr:addObject(fadeOut)
    local spawn = CCSpawn:create(fadeArr)
    local acArr = CCArray:create()
    acArr:addObject(subMvTo)
    if bj == true then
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

function BossBattleSceneNew:addRestraintAni(area, pos, relativeNum)
    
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
    sp:setPosition(pos)
    self.topLayer:addChild(sp)
    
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

function BossBattleSceneNew:showResuil()
    local function callback(tag, object)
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
        if self.battleType == G_FIGHT_TYPE_YLBD then
            if self.closeResultPanelHandler then
                self.closeResultPanelHandler()
            end
        end
        self:close()
    end
    
    if self.battleType == G_FIGHT_TYPE_YLBD then
        smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("ac_ylbd_lb_hurtTips", {self.bossDamage}), nil, 7, nil, callback)
        do return end
    elseif self.initialData.isYbtzBoss == true then
        callback()
        do return end
    end

    local isKill = false
    require "luascript/script/config/gameconfig/bossCfg"
    if self.destoryPaotou then
        for k, v in pairs(self.destoryPaotou) do
            if v and bossCfg.paotou[v] and bossCfg.paotou[v] == 6 then
                isKill = true
            end
        end
    end
    if isKill == true then
        PlayEffect(audioCfg.battle_win)
        smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("BossBattle_result_kill", {getlocal("BossBattle_name"), self.bossDamage, getlocal("BossBattle_name")}), nil, 7, nil, callback)
    elseif SizeOfTable(self.destoryPaotou) > 0 then
        smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("BossBattle_result_destory", {getlocal("BossBattle_name"), self.bossDamage, SizeOfTable(self.destoryPaotou)}), nil, 7, nil, callback)
    else
        smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("BossBattle_result_damage", {getlocal("BossBattle_name"), self.bossDamage}), nil, 7, nil, callback)
    end
    
end

function BossBattleSceneNew:stopAction()
    if self.fireTimer ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
    end
    
    for k, v in pairs(self.allT1) do
        v.container:setVisible(false)
    end
    for k, v in pairs(self.allT2) do
        v.container:setVisible(false)
    end
end

function BossBattleSceneNew:isBattleFinished()
    local bossFail = true
    for k, v in pairs(self.allT1) do
        if v.isSpace == false and v.willDie == false then
            bossFail = false
        end
    end
    local fightFail = true
    for k, v in pairs(self.allT2) do
        if v.isSpace == false and v.willDie == false then
            fightFail = false
        end
    end
    if bossFail == true or fightFail == true then
        return true
    end
    return false
end

function BossBattleSceneNew:close()
    if true then
        storyScene:setShowWhenEndBattle()
        if storyScene.checkPointDialog[1] ~= nil then
            storyScene.checkPointDialog[1]:setShow()
        end
    end
    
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
end

function BossBattleSceneNew:fastTick()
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
end

function BossBattleSceneNew:runShakeAction()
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

function BossBattleSceneNew:mapShake(area)
    
    self.ShakeStTime = G_getCurDeviceMillTime()
end

function BossBattleSceneNew:showStarAni(parent, m_starnum)
    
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

function BossBattleSceneNew:checkIsAttackSelf(btdata)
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

function BossBattleSceneNew:checkAnimEffectByData(btdata) --根据后台返回的数据得出双方具体的技能动画效果
    if btdata == nil then
        do
            return nil, nil, nil
        end
    end
    local effectTB = Split(btdata, "-")
    
    if #effectTB >= 3 then --只有包含第3位的才可能有技能效果
        local effectData = effectTB[3]
        local effectData2 = effectTB[4]
        local attackerData = {}
        local beattackerData = {}
        local isAttackers = true
        local bjzd = 0
        if effectTB[1] == "*" then
            table.insert(attackerData, effectData)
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
                table.insert(attackerData, oneChar)
            end
            for i = numidx + 1, string.len(effectData2), 2 do
                local oneChar = string.sub(effectData2, i, i + 1)
                table.insert(beattackerData, oneChar)
            end
        end
        return attackerData, beattackerData, effectTB[1] .. "-"..effectTB[2] .. "-"..bjzd
    end
    local atkData = effectTB[1]
    if #effectTB >= 2 then
        atkData = effectTB[1] .. "-"..effectTB[2]
    end
    return nil, nil, atkData
end

function BossBattleSceneNew:disposeWhenChangeServer()
    if self.fireTimer ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
        self.fireTimer = nil
    end
end

-- 给部队整体加技能效果的一个处理（飞艇s7技能） skillData={sid=技能ID, shieldNum=护盾剩余层数}
function BossBattleSceneNew:addWholeSkillEff(isLeft, skillData)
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
                    if isLeft == false then
                        spTag = 6001
                    end
                    local shieldSp = self.tankLayer:getChildByTag(spTag)
                    local shieldZorder = 3
                    if num > 0 then -- 右侧护盾
                        if shieldSp then
                        else
                            shieldSp = G_addScale9Sp(self.tankLayer, shieldPosTb[i], "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(360, 300), {anchorCcp=ccp(0.5,0.5), chilNum=shieldZorder, opacity=100})
                            shieldSp:setTag(spTag)
                        end
                        local shieldNumLb = shieldSp:getChildByTag(111)

                        if shieldNumLb and tolua.cast(shieldNumLb, "CCLabelTTF") then
                            shieldNumLb:setString("x"..num)
                        else
                            shieldNumLb = G_addLb(shieldSp, ccp(G_getW(shieldSp)/2, G_getH(shieldSp)/2), "x"..num, 22, {anchorCcp=ccp(0.5,0.5), childNum=1, tag=111})
                        end
                        
                    else -- 右侧护盾移除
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

function BossBattleSceneNew:hasSpcSkil(director, stype, tid) --方向1或2、技能类型、坦克id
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

function BossBattleSceneNew:takeSpecialShow(idx)--战斗画面内特殊技能显示方法 idx 1.加效果 2.去掉效果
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
function BossBattleSceneNew:tenderBuffCheck(deadArea, deadPos)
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

function BossBattleSceneNew:setNewType(nType)--战斗逻辑内添加已使用过的技能type，为移除使用
    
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

function BossBattleSceneNew:dispose()
    -- local musicSetting=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_musicSetting")
    -- if musicSetting==2 then

    if self.bsUtils then
        self.bsUtils:dispose()
    end

    StopBackGroundMusic()
    PlayBackGroundEffect(audioCfg.backGround)
    -- end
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
    self.isBattleing = false
    self.isAttacker = nil
    
    self.ShakeStTime = 0 --震动开始时间
    self.isShakeing = false
    
    self.fastTickIndex = 0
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
    
    self.speedMul = nil
    self.speedIcon = nil
    
    self.bfSkill = nil
    self.bfSkilledTb = {}
    
    self.tenderData = nil -- 补给舰数据
    self.tenderInfoSmallDialog = nil -- 补给品信息小面板
    self.tenderBuffTb = nil -- 补给舰buff数据
    
    if self.tenderInfoSmallDialog ~= nil and self.tenderInfoSmallDialog.close then
        self.tenderInfoSmallDialog:close()
        self.tenderInfoSmallDialog = nil
    end
    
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
        
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage2.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage2.png")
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
    if base.armyUniformSwitch == 1 then
        G_rp("public/armyUniform/armyUniformImage4")
    end

    if shipFormationVoApi:isOpen2() then
        G_rp("public/shipFormation/shipFormationBattleEffect")
    end

    if self.battleType == G_FIGHT_TYPE_YLBD then
        G_rp("public/acYlbd/acYlbdBattleImages1")
        G_rp("public/acYlbd/acYlbdBattleImages2")
        G_rp("public/acYlbd/acYlbdBattleImages3")
        -- G_rp("public/mecha/fight/mecha_battle")
    end

    G_rp("public/dockRefit/dockRefitBattleEffectImage")

    -- 协同指挥技能
    if coordinationCommandVoApi:checkSwitchOpen(false) == true then
        G_rp("public/warStatue/coordinationEff2")
    end

    self.airShipS7={-1, -1}
    self.superEquipData = nil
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
    self:removeRes()
end
