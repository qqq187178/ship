local Tank = class("Tank")

local TankCtrl = G_requireLua("game/crazytank/tank/TankCtrl")
local CTB_Tank_BattleCfg = G_requireLua("game/scene/crazytank/CTB_Tank_BattleCfg")
local battleScene = G_requireLua("game/scene/crazytank/CrazytankBattleScene")

local speed = 1/1.8
-- speed = 1
function Tank:ctor(tankId, hp, area, stationId, battleType, role,airShipId)
    self.tankId = tonumber(tankId)
    self.hp = tonumber(hp)
    self.maxhp = tonumber(hp)
    self.area = tonumber(area)
    self.stationId = tonumber(stationId)
    self.battleType = tonumber(battleType)
    self.isDied = false
    self.role = role --1：主坦克，2：副坦克（宠物）
    self.airShipId = airShipId --光环ID
    self.debuffDataTb = {} --受击方挂载的debuff列表
    self.buffTextNum = -1
    self.specialFireDelay = 0.95--反击和激战开火的延迟 会受到speed影响
    self:init()
end

function Tank:init()
    self.proAniTime = 0.4--进度条变动动画 总时间
    self.proBarFixNum1 = 0--进度条变动动画 进度条需要变更的总值，正数代表进度条值增加
    self.proBarFixNum2 = 0--进度条变动动画 进度条已经变更的值
    self.proBarFixNum3 = 0--进度条变动动画 进度条变更目标的值
    self.boxTb = {}
    self.battleMap = battleScene:getInstance():getBattleMap()
    self.BMSize = 1 --图片字的size
    self.container = CCNode:create()
    self.container:setAnchorPoint(ccp(0.5, 0.5))

    self.TankRootNode = CCNode:create()
    self.TankRootNode:setScale(1)
    self.TankRootNode:setAnchorPoint(ccp(0.5, 0.5))
    self.TankRootNode:setPosition(getCenterPoint(self.container))
    self.container:addChild(self.TankRootNode)

    self.selectBeAttEffId = battleScene:getInstance().selectBeAttEffIdTb[self.area]

    local hpBarPos, bzorder = ccp(0, 0), 2

    local scale = 1

    local tid = self.tankId --string.format("t%d", self.tankId)
    local hpBar, hpBarBg, hpBarPosX = "crazytank_hpbar.png", "crazytank_hpbg.png", 0
    local hpBarText = ""
    local oldId = GetTankOrderByTankId(tid)
    local tIcon = "t" .. oldId  .. "_1" .. ".png"
    if self.area == 1 then
        tIcon = "t" .. oldId  .. "_2" .. ".png"
    end
    -- tIcon = "t81_1.png"
    -- if CTB_Tank_BattleCfg.tankCfg.isPaoTaiFire[tid] then
        self.curFireFrameIndex = 6

        --阴影
        -- self.ShadowSp = G_addSp3(self.TankRootNode, getCenterPoint(self.TankRootNode), string.format("CTB_Tk%d_Area%d_SD.png", self.tankId, self.area), {anchorCcp = Anchor.MiddleCenter})
       
        self.ShadowSp = CCParticleSystemQuad:create("boatImage/Ripple.plist")
        self.ShadowSp:setPositionType(kCCPositionTypeGrouped)
        self.ShadowSp:setPosition(getCenterPoint(self.TankRootNode))
        self.ShadowSp:setScale(1.5)
        self.TankRootNode:addChild(self.ShadowSp)

        --坦克主体
        -- self.MainSp = G_addSp3(self.TankRootNode, getCenterPoint(self.TankRootNode), string.format("CTB_Tk%d_Area%d_Main.png", self.tankId, self.area), {anchorCcp = Anchor.MiddleCenter})
        self.MainSp = G_addSp3(self.TankRootNode, getCenterPoint(self.TankRootNode), tIcon, {anchorCcp = Anchor.MiddleCenter})
        
        if crazytankVoApi:isFuncOpen(4) then
            if self.airShipId and self.airShipId > 0 then
                local airshipSp = crazytankVoApi:createAirShipEffect(self.airShipId)
                airshipSp:setPosition(G_getW(self.MainSp) * 0.5, G_getH(self.MainSp) * 0.5)
                self.MainSp:addChild(airshipSp)
            end
        end 

        -- --炮管
        -- self.PGSp = G_addSp3(self.TankRootNode, getCenterPoint(self.TankRootNode), string.format("CTB_Tk%d_Area%d_PG%d_Fire1.png", self.tankId, self.area, self.curFireFrameIndex), {anchorCcp = Anchor.MiddleCenter})
        -- --炮头
        -- self.PTSp = G_addSp3(self.TankRootNode, getCenterPoint(self.TankRootNode), string.format("CTB_Tk%d_Area%d_PT%d.png", self.tankId, self.area, self.curFireFrameIndex), {anchorCcp = Anchor.MiddleCenter})
        -- self.PTSp:setVisible(false)
        -- self.PGSp:setVisible(false)
        -- if tid == "t1" then
        --     --雷达
        --     self.RadarSp = G_addSp3(self.TankRootNode, getCenterPoint(self.TankRootNode), string.format("CTB_Tk1_Area%d_Radar.png", self.area), {anchorCcp = Anchor.MiddleCenter})
        -- end

        hpBarPos = ccp(G_getW(self.container) * 0.5, G_getH(self.container) * 0.5 + ((self.area == 1) and 90 or 60))
    -- elseif CTB_Tank_BattleCfg.tankCfg.isBossType[tid] then
    --     self.curFireFrameIndex = 1
    --     self.TankRootNode:setScale(0.85)
    --     --坦克主体
    --     self.MainSp = G_addSp3(self.TankRootNode, getCenterPoint(self.TankRootNode), string.format("CTB_Tk%d_A%d_body_10.png", self.tankId, self.area), {anchorCcp = Anchor.MiddleCenter, scale = scale, zorder = bzorder})
    --     G_addSp3(self.TankRootNode, ccp(G_getW(self.TankRootNode) / 2, G_getH(self.TankRootNode) / 2 - 10), string.format("CTB_Tk%d_A%d_shadow.png", self.tankId, self.area), {anchorCcp = ccp(0.5, 0.5), childNum = 0, })

    --     hpBarPos = ccp(0, 130)
    --     hpBar, hpBarBg = "crazytank_boss_hpbar.png", "crazytank_boss_hpbg.png"
    --     hpBarPosX = 0

    --     local boxSp = CCSprite:createWithSpriteFrameName("crazyBoss_newBox.png")
    --     boxSp:setAnchorPoint(ccp(0.5, 0.5))
    --     boxSp:setPosition(ccp(-95, 130))
    --     self.container:addChild(boxSp, 9)
    --     local numBg = G_addSp3(boxSp, ccp(G_getW(boxSp), 0), "crazyBoss_boxNumBg.png", {anchorCcp = Anchor.MiddleCenter, zorder = 6})
    --     self.boxNumLb = G_addLb(numBg, ccp(G_getW(numBg) / 2, G_getH(numBg) / 2), 0, 20, {anchorCcp = ccp(0.5, 0.5), fColor = nil})
    --     self.hpBarBox = boxSp
    --     self.BMSize = 1
    --     self.bossAni = G_addOneEff(self.MainSp, getCenterPoint(self.MainSp), 13, "CTB_Tk99_A2_body_", {scale = 1,startIdx = 1,delay = 0.04, isOne = false,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    --     self.bossAni:setOpacity(0)
    -- else
    --     --坦克主体
    --     self.MainSp = G_addSp3(self.TankRootNode, getCenterPoint(self.TankRootNode), "t82_1.png", {anchorCcp = Anchor.MiddleCenter, scale = scale, zorder = bzorder})

    --     hpBarPos = ccp(G_getW(self.container) * 0.5, G_getH(self.container) * 0.5 + ((self.area == 1) and 120 or 90))
    -- end

    self.HPBg = G_addSp3(self.container, hpBarPos, hpBarBg, {anchorCcp = Anchor.MiddleCenter, zorder = 6})
    self.HPBar = AddProgramTimer(self.HPBg, ccp(G_getW(self.HPBg) / 2 + hpBarPosX, G_getH(self.HPBg) / 2), 9, 74751, hpBarText, nil, hpBar, nil, nil, nil, nil, nil, 18)

    self:updateHP()

    -- local march = CTB_Tank_BattleCfg.tankMarch[self.area][self.stationId]
    -- if self.battleType == 4 then
     local  march = CTB_Tank_BattleCfg.tankMarch[3][self.area][self.stationId]
    -- end
    self.container:setPosition(march[1])
    self.battleMap:addChild(self.container, CTB_Tank_BattleCfg.zorder[self.area][self.stationId])

    -- local heroId = battleScene:getInstance():getHeroId(self.area)
    -- if self.role == 1 and heroId and heroId > 0 then
    --     self.HPBg:setOpacity(0)

    --     local quality = crazytankVoApi:getCfg().mountslist[heroId].ra
    --     local heroBlackBg = G_addSp3(self.container, hpBarPos, "crazytank_heroinfobg.png", {anchorCcp = ccp(1, 0.5), zorder = 5})
    --     local heroQualityBg = G_addSp3(heroBlackBg, ccp(21, 21.5), string.format("CTB_Mount_Quality%d.png", quality), {anchorCcp = ccp(0.5, 0.5)})
    --     local heroIconSp = G_addSp3(heroQualityBg, ccp(G_getW(heroQualityBg) * 0.5, G_getH(heroQualityBg) * 0.5 + 5), string.format("CTB_Mount_Icon%d.png", heroId), {anchorCcp = ccp(0.5, 0.5)})

    --     if self.area == 1 then
    --         heroBlackBg:setAnchorPoint(ccp(98.5 / 152, 33.5 / 43))
    --         heroQualityBg:setPosition(ccp(21, 21.5))
    --     elseif self.area == 2 then
    --         heroBlackBg:setAnchorPoint(ccp(98.5 / 152, 33.5 / 43))
    --         heroQualityBg:setPosition(ccp(21, 21.5))
    --     end
    -- end
end

--攻击 atkstr 本次攻击的数据串
function Tank:fire(attacker_firedata, defender_firedata)
    local tid = string.format("t%d", self.tankId)

    self:stopSeek()

    local defenderTank = TankCtrl:getInstance():getTank(attacker_firedata.target_area, attacker_firedata.target_pos)

    if CTB_Tank_BattleCfg.tankCfg.isPaoTaiFire[tid] then
        -- local fireFrameIndex = CTB_Tank_BattleCfg.tankCfg.fireFrameIndex[tid][self.area][self.stationId][defenderTank.stationId]
        -- if self.battleType == 4 then
        --     fireFrameIndex = math.min((fireFrameIndex + 2), 12)
        -- end
        -- local frameOrder = {}
        -- if fireFrameIndex > self.curFireFrameIndex then
        --     for k = self.curFireFrameIndex + 1, fireFrameIndex do
        --         table.insert(frameOrder, k)
        --     end
        -- elseif fireFrameIndex < self.curFireFrameIndex then
        --     for k = self.curFireFrameIndex - 1, fireFrameIndex, -1 do
        --         table.insert(frameOrder, k)
        --     end
        -- end

        -- self.curFireFrameIndex = fireFrameIndex + 0
        -- if frameOrder and next(frameOrder) then
        --     local ptxzarr = CCArray:create()
        --     local pgxzarr = CCArray:create()
        --     for k, v in pairs(frameOrder) do
        --         ptxzarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_Area%d_PT%d.png", self.tankId, self.area, v)))
        --         pgxzarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_Area%d_PG%d_Fire1.png", self.tankId, self.area, v)))
        --     end
        --     local ptAnim = CCAnimation:createWithSpriteFrames(ptxzarr)
        --     ptAnim:setDelayPerUnit(0.1 * speed)
        --     local pgAnim = CCAnimation:createWithSpriteFrames(pgxzarr)
        --     pgAnim:setDelayPerUnit(0.1 * speed)
        --     self.PTSp:runAction(CCAnimate:create(ptAnim))
        --     self.PGSp:runAction(CCAnimate:create(pgAnim))

        --     local fc = #frameOrder
        --     self.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create((fc * 0.1 + 0.2) * speed), CCCallFunc:create(function (...)
        --         -- self:showHeroTalk(attacker_firedata, defender_firedata, function ( ... )
        --         self:doFire(defenderTank, function (...)
        --             self:onFireEndCallback(attacker_firedata, defender_firedata)
        --         end)
        --         -- end)
        --     end)))
        -- else
        --     -- self:showHeroTalk(attacker_firedata, defender_firedata, function ( ... )
        --     self:doFire(defenderTank, function (...)
        --         self:onFireEndCallback(attacker_firedata, defender_firedata)
        --     end)
        --     -- end)
        -- end
    else
        -- self:showHeroTalk(attacker_firedata, defender_firedata, function ( ... )
        self:doFire(defenderTank, function (...)
            self:onFireEndCallback(attacker_firedata, defender_firedata)
        end)
        -- end)
    end
end

function Tank:showHeroTalk(attacker_firedata, defender_firedata, callback)
    local hasTalk = true
    local talkPos = ccp(G_getPx(self.container), G_getPy(self.container))
    if attacker_firedata.isDoubleHit then
        battleScene:getInstance():showHeroTalk(self.area, "JZ", talkPos)
    elseif defender_firedata.isCrit then
        battleScene:getInstance():showHeroTalk(self.area, "ZC", talkPos)
    elseif defender_firedata.isDazed then
        battleScene:getInstance():showHeroTalk(self.area, "YH", talkPos)
    else
        hasTalk = false
    end

    if hasTalk then
        self.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.5), CCCallFunc:create(function (...)
            if callback and type(callback) == "function" then
                callback()
            end
        end)))
    else
        if callback and type(callback) == "function" then
            callback()
        end
    end
end

function Tank:doFire(defenderTank, doFireEndCallback)
    if self.isDied then
        do return end
    end
    local tid = string.format("t%d", self.tankId)


    if CTB_Tank_BattleCfg.tankCfg.huojiancheFireAudioCfg[tid] then
        if self.role == 1 then
            -- PlayEffect(audioCrazypetCfg.huojianche_att_role1)
        else
            -- PlayEffect(audioCrazypetCfg.huojianche_att_role2)
        end

    else        
        if self.role == 1 then
            -- PlayEffect(audioCrazypetCfg.tank_att_role1)
        else
            -- PlayEffect(audioCrazypetCfg.tank_att_role2)
        end
    end

    local aimPos = CTB_Tank_BattleCfg.tankFireAnim[self.area][self.stationId]
    if self.battleType == 4 then
        aimPos = CTB_Tank_BattleCfg.tankFireAnim[3][self.area][self.stationId]
    end
    local curTankPos = ccp(G_getPx(self.container), G_getPy(self.container))
    if CTB_Tank_BattleCfg.tankCfg.isPaoTaiFire[tid] then
        -- local fireFrameIndex = CTB_Tank_BattleCfg.tankCfg.fireFrameIndex[tid][self.area][self.stationId][defenderTank.stationId]
        -- if self.battleType == 4 then
        --     fireFrameIndex = math.min((fireFrameIndex + 2), 12)
        -- end
        
        -- local pgssarr = CCArray:create()
        -- for k = 1, 5 do
        --     pgssarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_Area%d_PG%d_Fire%d.png", self.tankId, self.area, fireFrameIndex, k)))
        -- end
        -- local pgAnim = CCAnimation:createWithSpriteFrames(pgssarr)
        -- pgAnim:setDelayPerUnit(0.1 * speed)
        -- self.PGSp:runAction(CCAnimate:create(pgAnim))
    elseif CTB_Tank_BattleCfg.tankCfg.isBossType[tid] then
        -- self.MainSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_A%d_body_10.png", self.tankId, self.area)))
    else
        -- self.MainSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_Area%d_Main%d.png", self.tankId, self.area, CTB_Tank_BattleCfg.tankCfg.fireFrameIndex["t6"][self.area][self.stationId][defenderTank.stationId])))
    end

    local hzywSp = G_addSp3(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container)), "CTB_Tk_RecoilDust1.png", {anchorCcp = Anchor.MiddleCenter})
    local hzywarr = CCArray:create()
    for k = 1, 9 do
        hzywarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk_RecoilDust%d.png", k)))
    end
    local hzywAnim = CCAnimation:createWithSpriteFrames(hzywarr)
    hzywAnim:setDelayPerUnit(0.1 * speed)
    hzywSp:runAction(CCAnimate:create(hzywAnim))
    hzywSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(hzywAnim), CCCallFunc:create(function (...)
        hzywSp:removeFromParentAndCleanup(true)
        hzywSp = nil
    end)))

    local bx, by = G_getPx(self.container), G_getPy(self.container)
    local tx, ty = G_getPx(defenderTank.container), G_getPy(defenderTank.container)

    local ddcfg = {ddtype = 2,ddscaley = 1,ddNum = 1}  --CTB_Tank_BattleCfg.tankCfg.dandao[tid]
    local ddflipx = (self.area == 1) and true or false
    local ddscaley = ddcfg.ddscaley or 1
    local ddadddelay = 1
    local ddanchor = CTB_Tank_BattleCfg.ddanchor[ddcfg.ddtype][self.area]

    if ddcfg.ddtype == 1 then
        local firePoint = CTB_Tank_BattleCfg.tankCfg.firePoint[tid][self.area][self.curFireFrameIndex]
        local fireRotation = CTB_Tank_BattleCfg.tankCfg.fireRotation[tid][self.area][self.curFireFrameIndex]

        
        local fireNode = CCNode:create()
        fireNode:setAnchorPoint(ccp(0.5, 0.5))
        fireNode:setPosition(ccp(5,8))
        self.TankRootNode:addChild(fireNode, 3)

        -- print("tid, area, curFireFrameIndex ==== ", tid, self.area, self.curFireFrameIndex, firePoint.x, firePoint.y, fireRotation)

        --开火特效
        local fireScale = CTB_Tank_BattleCfg.tankCfg.fireScale[tid]
        local fireEffectSp = G_addSp3(fireNode, getCenterPoint(fireNode), "CTB_PG_Fire1.png", {anchorCcp = ccp(0.5, 0.5), rotate = fireRotation, scale = fireScale})
        G_playFrame(fireEffectSp, {frmn = 19, perdelay = 1 / 30, frname = "CTB_PG_Fire", callback = function ()
            fireNode:removeFromParentAndCleanup(true)
            fireNode = nil
            fireNode = nil
            fireEffectSp = nil
        end})

        --以下是弹道处理
        local fireWorldPoint = fireNode:convertToWorldSpace(ccp(0, 0))
        local dandaoPoint = self.battleMap:convertToNodeSpace(fireWorldPoint)
        bx = dandaoPoint.x
        by = dandaoPoint.y

        local bzpos, bzanchor = ccp(0, 0), ccp(0, 0)
        local ddw, ddh = 0, 0 --弹道的实际宽高

        local ddrotate = (self.area == 2) and (fireRotation - 180) or fireRotation

        local dandaoSp = G_addSp3(self.battleMap, ccp(bx, by), "crazytank_linear_dd1.png", {anchorCcp = ddanchor, rotate = ddrotate, scaleY = ddscaley, flipX = ddflipx, zorder = 30})

        local ddscalex = 1
        if self.area == 2 then
            ddscalex = (ccpDistance(ccp(bx, by), ccp(tx, ty)) - 45) / 658
        else
            ddscalex = ccpDistance(ccp(bx, by), ccp(tx, ty)) / 658
        end

        dandaoSp:setScaleX(ddscalex)

        ddw, ddh = G_getW(dandaoSp, true) * ((self.area == 1) and (1 - ddanchor.x) or ddanchor.x), G_getH(dandaoSp, true)

        local ddarr = CCArray:create()
        for k = 1, 10 do
            ddarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("crazytank_linear_dd%d.png", k)))
        end
        local ddAnim = CCAnimation:createWithSpriteFrames(ddarr)
        ddAnim:setDelayPerUnit(0.1 * speed)
        dandaoSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(ddAnim), CCCallFunc:create(function (...)
            dandaoSp:removeFromParentAndCleanup(true)
            dandaoSp = nil
        end)))

        local fixPosX,fixPosY
        if self.area == 1 then
            bzpos = ccp(ddw, ddh * 0.5)
            bzanchor = ccp(0, 0.5)
            fixPosX = 15
            fixPosY = 15
        elseif self.area == 2 then
            bzpos = ccp(0, ddh * 0.5)
            bzanchor = ccp(1, 0.5)
            fixPosX = -25
            fixPosY = -25
        end

        local bznode = G_addNode(self.battleMap, ccp(bx+fixPosX, by+fixPosY), {anchorCcp = bzanchor, rotate = ddrotate, size = CCSizeMake(ddw, ddh), zorder = 30})
        -- local bznode = G_addScale9Sp(self.battleMap, ccp(bx, by), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(ddw, ddh), {anchorCcp = bzanchor, rotate = ddrotate, zorder = 30, opacity = 0.35 * 255})

        bznode:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.6 * speed), CCCallFunc:create(function (...)

            self:BombShow(tid,self.role,bznode,bzpos,speed,defenderTank)
            -- local hiteffectSp = G_addSp3(bznode, bzpos, "CTB_Bomb_COM1.png", {anchorCcp = Anchor.MiddleCenter})
            -- local hiteffectArr = CCArray:create()
            -- for kk = 1, 10 do
            --     hiteffectArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Bomb_COM%d.png", kk)))
            -- end
            -- local hitAnim = CCAnimation:createWithSpriteFrames(hiteffectArr)
            -- hitAnim:setDelayPerUnit(0.1 * speed)
            -- hiteffectSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(hitAnim), CCCallFunc:create(function (...)
            --     hiteffectSp:removeFromParentAndCleanup(true)
            --     hiteffectSp = nil

            --     bznode:removeFromParentAndCleanup(true)
            --     bznode = nil
            -- end)))

        end)))
    elseif ddcfg.ddtype == 2 then

        function showDD(ddIdx, zorder)

            local ddrotate = 0 --360度制 正数顺时针
            local bzpos, bzanchor = ccp(0, 0), ccp(0, 0)
            local ddw, ddh = 0, 0 --弹道的实际宽高
            local fireOffset = {-15, -10, -5, 0, 5, 10, 15}
            -- local firePoint = CTB_Tank_BattleCfg.tankCfg.firePoint[tid][self.area][CTB_Tank_BattleCfg.tankCfg.fireFrameIndex["t6"][self.area][self.stationId][defenderTank.stationId]][ddIdx]

            local fireNode = CCNode:create()
            fireNode:setAnchorPoint(ccp(0.5, 0.5))
            fireNode:setPosition(ccp(5,8))
            self.TankRootNode:addChild(fireNode, 3)

            --开火特效
            local fireScale = 0.5
            local fireEffectSp = G_addSp3(fireNode, getCenterPoint(fireNode), "CTB_PG_Fire1.png", {anchorCcp = ccp(0.5, 0.5), rotate = fireRotation, scale = fireScale})
            G_playFrame(fireEffectSp, {frmn = 19, perdelay = 1 / 30, frname = "CTB_PG_Fire", callback = function ()
                fireNode:removeFromParentAndCleanup(true)
                fireNode = nil
                fireNode = nil
                fireEffectSp = nil
            end})

            --以下是弹道处理
            local fireWorldPoint = fireNode:convertToWorldSpace(ccp(0, 0))
            local dandaoPoint = self.battleMap:convertToNodeSpace(fireWorldPoint)
            bx = dandaoPoint.x
            by = dandaoPoint.y

            local bzpos, bzanchor = ccp(0, 0), ccp(0, 0)
            local ddw, ddh = 0, 0 --弹道的实际宽高
            math.randomseed(base.serverTime / 20 * ddIdx)
            local randomXTb = {math.random(-5, -3), math.random(-3, 3), math.random(3, 5), math.random(-5, -3), math.random(-3, 3), math.random(3, 5), }
            local useTx = tx + randomXTb[ddIdx]
            math.randomseed(base.serverTime / 20 * ddIdx)
            local randomYTb = {math.random(5, 8), math.random(-5, 5), math.random(-8, -5), math.random(5, 8), math.random(-5, 5), math.random(-8, -5), }
            local useTy = ty + randomYTb[ddIdx]
            ddrotate = -math.abs(math.deg(math.asin((useTy - by) / (math.sqrt((useTx - bx) * (useTx - bx) + (useTy - by) * (useTy - by))))))
            local ddPic = "crazytank_parabolaNew_dd"..self.area.."_"
            local dandaoSp

            if self.stationId == 1 then
                dandaoSp = G_addSp3(self.battleMap, ccp(bx, by), ddPic.."0.png", {anchorCcp = ddanchor, rotate = ddrotate, scaleY = ddscaley, flipX = ddflipx, zorder = zorder})
            else
                dandaoSp = G_addSp3(self.battleMap, ccp(bx, by), "crazytank_parabola_dd1.png", {anchorCcp = ddanchor, rotate = ddrotate, scaleY = ddscaley, flipX = ddflipx, zorder = zorder})
            end
            local ddscalex = 1
            if self.stationId == 1 then
                if self.area == 2 then
                    ddscalex = (ccpDistance(ccp(bx, by), ccp(useTx, useTy)) - 45) / 320
                else
                    ddscalex = ccpDistance(ccp(bx, by), ccp(useTx, useTy)) / 215
                end
            else
                if self.area == 2 then
                    ddscalex = (ccpDistance(ccp(bx, by), ccp(useTx, useTy)) - 45) / 658
                else
                    ddscalex = ccpDistance(ccp(bx, by), ccp(useTx, useTy)) / 658
                end
            end

            dandaoSp:setScaleX(ddscalex)
            ddw, ddh = G_getW(dandaoSp, true) * ((self.area == 1) and (1 - ddanchor.x) or ddanchor.x), G_getH(dandaoSp, true)

            if self.stationId == 1 then
                local ddarr = CCArray:create()
                for k = 0, 6 do
                    ddarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(ddPic..string.format("%d.png", k)))
                end
                local ddAnim = CCAnimation:createWithSpriteFrames(ddarr)
                ddAnim:setDelayPerUnit(0.1 * speed)
                dandaoSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(ddAnim), CCCallFunc:create(function (...)
                    dandaoSp:removeFromParentAndCleanup(true)
                    dandaoSp = nil
                end)))
            else
                local ddarr = CCArray:create()
                for k = 1, 10 do
                    ddarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("crazytank_parabola_dd%d.png", k)))
                end
                local ddAnim = CCAnimation:createWithSpriteFrames(ddarr)
                ddAnim:setDelayPerUnit(0.1 * speed)
                dandaoSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(ddAnim), CCCallFunc:create(function (...)
                    dandaoSp:removeFromParentAndCleanup(true)
                    dandaoSp = nil
                end)))    
            end
            

            if self.area == 1 then
                bzpos = ccp(ddw, ddh * 0.5)
                bzanchor = ccp(0, 0.5)
            elseif self.area == 2 then
                bzpos = ccp(0, ddh * 0.5)
                bzanchor = ccp(1, 0.5)
            end

            -- local bznode = G_addNode(self.battleMap, ccp(bx, by), {anchorCcp = bzanchor, rotate = ddrotate, size = CCSizeMake(ddw, ddh), zorder = 30})
            local bznode = G_addNode(self.battleMap, ccp(useTx, useTy+20), {anchorCcp = bzanchor, rotate = ddrotate, size = CCSizeMake(ddw, ddh), zorder = 30})

            bznode:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.6 * speed), CCCallFunc:create(function (...)

                -- self:BombShow(tid,self.role,bznode,bzpos,speed)
                local hiteParentSp = self.battleMap
                local hiteParentSpPos = ccp(useTx, useTy+20)
                local hitSpStr = "CTB_Bomb_COM1.png"
                local sfSpStr = "CTB_Bomb_COM%d.png"
                local beEfScale = 1
                local addPosy = 0
                local addPosx = 0
                if self.selectBeAttEffId then
                    local selectBeAttEffId = self.selectBeAttEffId
                    hitSpStr = "ct_beAttEff_"..selectBeAttEffId.."_1.png"
                    sfSpStr = "ct_beAttEff_"..selectBeAttEffId.."_%d.png"
                    if self.selectBeAttEffId == 3 then
                        beEfScale = 0.7
                        if defenderTank and defenderTank.container then
                                hiteParentSp = defenderTank.container
                                hiteParentSpPos = ccpAdd(getCenterPoint(defenderTank.container),ccp(0,20))
                        end
                    end
                end

                self:beAttSound(tid,self.role)
                local hiteffectSp = G_addSp3(hiteParentSp, hiteParentSpPos, hitSpStr, {anchorCcp = Anchor.MiddleCenter, zorder = 30,scale = beEfScale})

                local hiteffectArr = CCArray:create()
                for kk = 1, 10 do
                    hiteffectArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format(sfSpStr, kk)))
                end
                local hitAnim = CCAnimation:createWithSpriteFrames(hiteffectArr)
                hitAnim:setDelayPerUnit(0.1 * speed)
                hiteffectSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(hitAnim), CCCallFunc:create(function (...)
                    hiteffectSp:removeFromParentAndCleanup(true)
                    hiteffectSp = nil
                    if self.selectBeAttEffId ~= 3 then
                        bznode:removeFromParentAndCleanup(true)
                        bznode = nil
                    end
                end)))

            end)))
        end

        local fireNum = ddcfg.ddNum or 3
        local tb = {}
        for i = 1, fireNum, 1 do
            tb[i] = i
        end
        local fireArr = CCArray:create()
        for i = 1, fireNum, 1 do
            local zorder = CTB_Tank_BattleCfg.zorder[self.area][self.stationId]
            if self.area == 1 then
                zorder = zorder - 1
            elseif self.area == 2 then
                zorder = zorder * 2
            end
            local rn = math.random(1, #tb)
            local id = tb[rn]
            table.remove(tb, rn)
            local launchDelay = 0.1 * i * speed
            fireArr:addObject(CCCallFunc:create(function (...)
                showDD(id, zorder)
            end))
            fireArr:addObject(CCDelayTime:create(launchDelay))
            ddadddelay = ddadddelay + 0.2
        end
        self.battleMap:runAction(CCSequence:create(fireArr))

    elseif ddcfg.ddtype == 3 then
        local firePoint = CTB_Tank_BattleCfg.tankCfg.firePoint[tid][self.area][self.curFireFrameIndex]
        local fireRotation = CTB_Tank_BattleCfg.tankCfg.fireRotation[tid][self.area][self.curFireFrameIndex]

        local fireNode = CCNode:create()
        fireNode:setAnchorPoint(ccp(0.5, 0.5))
        fireNode:setPosition(ccp(5,8))
        -- fireNode:setPosition(firePoint)
        self.TankRootNode:addChild(fireNode, 3)

        -- print("tid, area, curFireFrameIndex ==== ", tid, self.area, self.curFireFrameIndex, firePoint.x, firePoint.y, fireRotation)

        --开火特效
        local fireScale = CTB_Tank_BattleCfg.tankCfg.fireScale[tid]
        local fireEffectSp = G_addSp3(fireNode, getCenterPoint(fireNode), "CTB_PG_Fire1.png", {anchorCcp = ccp(0.5, 0.5), rotate = fireRotation, scale = fireScale})
        G_playFrame(fireEffectSp, {frmn = 19, perdelay = 1 / 30, frname = "CTB_PG_Fire", callback = function ()
            fireNode:removeFromParentAndCleanup(true)
            fireNode = nil
            fireNode = nil
            fireEffectSp = nil
        end})

        --以下是弹道处理
        local fireWorldPoint = fireNode:convertToWorldSpace(ccp(0, 0))
        local dandaoPoint = self.battleMap:convertToNodeSpace(fireWorldPoint)
        bx = dandaoPoint.x
        by = dandaoPoint.y

        local bzpos, bzanchor = ccp(0, 0), ccp(0, 0)
        local ddw, ddh = 0, 0 --弹道的实际宽高

        local ddrotate = (self.area == 2) and (fireRotation - 180) or fireRotation

        local dandaoSp1 = G_addSp3(self.battleMap, ccp(bx, by), "crazytank_linear_dd1.png", {anchorCcp = ddanchor, rotate = ddrotate, scaleY = ddscaley, flipX = ddflipx, zorder = 30})
        local dandaoSp2 = G_addSp3(self.battleMap, ccp(bx - 30, by + 20), "crazytank_linear_dd1.png", {anchorCcp = ddanchor, rotate = ddrotate, scaleY = ddscaley, flipX = ddflipx, zorder = 30})

        local ddscalex = 1
        if self.area == 2 then
            ddscalex = (ccpDistance(ccp(bx, by), ccp(tx, ty)) - 45) / 658
        else
            ddscalex = ccpDistance(ccp(bx, by), ccp(tx, ty)) / 658
        end

        dandaoSp1:setScaleX(ddscalex)
        dandaoSp2:setScaleX(ddscalex)

        ddw, ddh = G_getW(dandaoSp1, true) * ((self.area == 1) and (1 - ddanchor.x) or ddanchor.x), G_getH(dandaoSp1, true)

        local ddarr = CCArray:create()
        for k = 1, 10 do
            ddarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("crazytank_linear_dd%d.png", k)))
        end
        local ddAnim = CCAnimation:createWithSpriteFrames(ddarr)
        ddAnim:setDelayPerUnit(0.1 * speed)
        dandaoSp1:runAction(CCSequence:createWithTwoActions(CCAnimate:create(ddAnim), CCCallFunc:create(function (...)
            dandaoSp1:removeFromParentAndCleanup(true)
            dandaoSp1 = nil
        end)))
        dandaoSp2:runAction(CCSequence:createWithTwoActions(CCAnimate:create(ddAnim), CCCallFunc:create(function (...)
            dandaoSp2:removeFromParentAndCleanup(true)
            dandaoSp2 = nil
        end)))

        if self.area == 1 then
            bzpos = ccp(ddw, ddh * 0.5)
            bzanchor = ccp(0, 0.5)
        elseif self.area == 2 then
            bzpos = ccp(0, ddh * 0.5)
            bzanchor = ccp(1, 0.5)
        end

        local bznode = G_addNode(self.battleMap, ccp(bx-18, by-30), {anchorCcp = bzanchor, rotate = ddrotate, size = CCSizeMake(ddw, ddh), zorder = 30})
        -- local bznode = G_addScale9Sp(self.battleMap, ccp(bx, by), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(ddw, ddh), {anchorCcp = bzanchor, rotate = ddrotate, zorder = 30, opacity = 0.35 * 255})

        bznode:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.6 * speed), CCCallFunc:create(function (...)

            self:BombShow(tid,self.role,bznode,bzpos,speed,defenderTank)
            -- local hiteffectSp = G_addSp3(bznode, bzpos, "CTB_Bomb_COM1.png", {anchorCcp = Anchor.MiddleCenter})
            -- local hiteffectArr = CCArray:create()
            -- for kk = 1, 10 do
            --     hiteffectArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Bomb_COM%d.png", kk)))
            -- end
            -- local hitAnim = CCAnimation:createWithSpriteFrames(hiteffectArr)
            -- hitAnim:setDelayPerUnit(0.1 * speed)
            -- hiteffectSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(hitAnim), CCCallFunc:create(function (...)
            --     hiteffectSp:removeFromParentAndCleanup(true)
            --     hiteffectSp = nil

            --     bznode:removeFromParentAndCleanup(true)
            --     bznode = nil
            -- end)))

        end)))
    end

    local ft = 1 / 30
    local arr = CCArray:create()
    ddadddelay = 0.5
    arr:addObject(CCMoveTo:create(ft * speed, aimPos))
    arr:addObject(CCMoveTo:create(2 * ft * speed, curTankPos))
    arr:addObject(CCDelayTime:create((0.2 + ddadddelay) * speed))
    arr:addObject(CCCallFunc:create(function (...)

        if doFireEndCallback and type(doFireEndCallback) == "function" then
            doFireEndCallback()
        end

    end))
    self.container:runAction(CCSequence:create(arr))
end

function Tank:BombShow(tid,role,bznode,bzpos,speed,beAttTankData)
    local hitSpStr = "CTB_Bomb_COM1.png"
    local sfSpStr = "CTB_Bomb_COM%d.png"
    local beAttEffRotataion = 0
    local effScale = 1
    local addPosy = 0
    local addPosx = 0
    if self.selectBeAttEffId then
        local selectBeAttEffId = self.selectBeAttEffId
        hitSpStr = "ct_beAttEff_"..selectBeAttEffId.."_1.png"
        sfSpStr = "ct_beAttEff_"..selectBeAttEffId.."_%d.png"
        if self.selectBeAttEffId == 3 then
            effScale = 0.7
            if beAttTankData and beAttTankData.container then
                    bznode = beAttTankData.container
                    bzpos = ccpAdd(getCenterPoint(beAttTankData.container),ccp(0,20))
            end
        end
    end


    self:beAttSound(tid,role)
    local hiteffectSp = G_addSp3(bznode, ccp(bzpos.x + addPosx,bzpos.y + addPosy), hitSpStr, {anchorCcp = Anchor.MiddleCenter,rotate = beAttEffRotataion,scale = effScale})

    local hiteffectArr = CCArray:create()
    for kk = 1, 10 do
        hiteffectArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format(sfSpStr, kk)))
    end
    local hitAnim = CCAnimation:createWithSpriteFrames(hiteffectArr)
    hitAnim:setDelayPerUnit(0.1 * speed)
    hiteffectSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(hitAnim), CCCallFunc:create(function (...)
        hiteffectSp:removeFromParentAndCleanup(true)
        hiteffectSp = nil
        if self.selectBeAttEffId ~= 3 then
            bznode:removeFromParentAndCleanup(true)
            bznode = nil
        end
    end)))
end

function Tank:beAttSound(tid,role)
    if CTB_Tank_BattleCfg.tankCfg.huojiancheFireAudioCfg[tid] then
        if role == 1 then
            -- PlayEffect(audioCrazypetCfg.huojianche_beAtt_role1)
        else
            -- PlayEffect(audioCrazypetCfg.huojianche_beAtt_role2)
        end
    else
        if role == 1 then
            -- PlayEffect(audioCrazypetCfg.tank_beAtt_role1)
        else
            -- PlayEffect(audioCrazypetCfg.tank_beAtt_role2)
        end
    end
end

function Tank:onFireEndCallback(attacker_firedata, defender_firedata)
    self.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1 * speed), CCCallFunc:create(function (...)
        -- self:doSeek() --本次开火结束后开始执行炮头巡逻动作
    end)))

    local talkPos = ccp(G_getPx(self.container), G_getPy(self.container))

    if attacker_firedata.suckhp and attacker_firedata.suckhp > 0 then --本次攻击有吸血
        self:onTriggerSuckblood(attacker_firedata.suckhp, attacker_firedata.curhp)
    end
    if attacker_firedata.isDoubleHit then --上一次攻击结束后，处理连击
        self:showBuffAnimEffect("JZ")
        self.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(self.specialFireDelay * speed), CCCallFunc:create(function (...)
            battleScene:getInstance():toNextFire()
        end)))
    end
    if attacker_firedata.EnemyBackDmg and next(attacker_firedata.EnemyBackDmg) then --受击方后排造成伤害
        --受击方后排造成伤害，更新敌方血量
        local defender_area, defender_pos = attacker_firedata.EnemyBackDmg[1], attacker_firedata.EnemyBackDmg[2]
        local defender_hp = attacker_firedata.EnemyBackDmg[4]
        local backDefenderTank = TankCtrl:getInstance():getTank(defender_area, defender_pos)
        backDefenderTank:updateHP(defender_hp)

        backDefenderTank.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.25), CCCallFunc:create(function ( ... )
            local enemyBackDmg = attacker_firedata.EnemyBackDmg[3]
            backDefenderTank:showDiffHpAnim(enemyBackDmg, false)
        end)))
    end
    local defenderTank = TankCtrl:getInstance():getTank(attacker_firedata.target_area, attacker_firedata.target_pos)
    if defenderTank then
        defenderTank:beAttacked(defender_firedata, attacker_firedata)
    end
end

--被攻击
function Tank:beAttacked(defender_firedata, attacker_firedata)
    local isAttackerDoubleHit = attacker_firedata.isDoubleHit
    if defender_firedata.curhp and defender_firedata.dmg and defender_firedata.dmg > 0 then
        self.hp = defender_firedata.curhp
        self:updateHP()
    end

    if defender_firedata.isEvade then --闪避
        self:onTriggerEvade()
    end
    if defender_firedata.isDazed then --被击晕
        self:beDazed()
    end
    if defender_firedata.isCrit then --被暴击
        self:beCriticallyHit(defender_firedata.dmg)
    elseif not defender_firedata.isEvade then
        local dmgLb = G_addBMLb(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container) + G_getH(self.container) * 0.5 + ((self.area == 1) and 15 or 5)), string.format("-%d", defender_firedata.dmg), G_CrazyBattleRedFontSrc, 24, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
        dmgLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
            dmgLb:removeFromParentAndCleanup(true)
            dmgLb = nil
        end)))
        dmgLb:setScale(self.BMSize)
    end
    if defender_firedata.isFireBack then --反击
        self:showBuffAnimEffect("FJ")
        self.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(self.specialFireDelay * speed), CCCallFunc:create(function (...)
            battleScene:getInstance():toNextFire()
        end)))
    elseif not isAttackerDoubleHit then
        self.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(3 * speed), CCCallFunc:create(function (...)
            battleScene:getInstance():toNextFire()
        end)))
    end

    if defender_firedata.AtkReduce and next(defender_firedata.AtkReduce) then --被触发攻击力奖励
        self:refreshTankDebuffData(defender_firedata.AtkReduce)
    end
    if defender_firedata.SelfIgnite and next(defender_firedata.SelfIgnite) then --被触发自燃
        self:refreshTankDebuffData(defender_firedata.SelfIgnite)
    end
    if defender_firedata.Avulsion and next(defender_firedata.Avulsion) then --被触发撕裂
        self:refreshTankDebuffData(defender_firedata.Avulsion)
    end
    if defender_firedata.ReboundDmg and next(defender_firedata.ReboundDmg) then --反弹敌方伤害
        --反弹伤害，更新触发反弹攻击方的血量
        local attacker_area, attacker_pos = defender_firedata.ReboundDmg[1], defender_firedata.ReboundDmg[2]
        local attacker_hp = defender_firedata.ReboundDmg[4]
        local attackerTank = TankCtrl:getInstance():getTank(attacker_area, attacker_pos)
        attackerTank:updateHP(attacker_hp)

        attackerTank.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.25), CCCallFunc:create(function ( ... )
            local reboundDmg = defender_firedata.ReboundDmg[3]
            attackerTank:showDiffHpAnim(reboundDmg, false,true)
        end)))
    end

    self:refreshTankDebuffs()
end

function Tank:getBoxNum()
    return #self.boxTb
end

function Tank:recycleBox()
    if #self.boxTb <= 0 then
        return
    end
    local endPos = ccp(-95 + self.container:getPositionX(), 130 + self.container:getPositionY())
    for k, v in pairs(self.boxTb) do
        for kk, vv in pairs(v) do
            -- vv:runAction(CCMoveTo:create(0.35, endPos))
        end
        self.boxTb[k] = {}
    end
end

function Tank:playBoxAni(i)
    local tid = string.format("t%d", self.tankId)
    if CTB_Tank_BattleCfg.tankCfg.isBossType[tid] and self.battleType == 4 then
        math.randomseed(base.serverTime / 8 * i)
        for j = 1, math.random(3, 5), 1 do
            --宝箱掉落
            math.randomseed(base.serverTime / j * i)
            local posXTb = {math.random(-150, 0), math.random(-210, -150)}
            local posYTb = {math.random(-145, -75), math.random(-145, 80)}
            local randomParam1 = math.random(1, 2)
            local posX = posXTb[j % 2 + 1] + self.container:getPositionX()
            local posY = posYTb[j % 2 + 1] + self.container:getPositionY()

            local boxSp = CCSprite:createWithSpriteFrameName("crazyBoss_newBox.png")
            boxSp:setAnchorPoint(ccp(0.5, 0.5))
            -- boxSp:setPosition(ccp(posX,posY))
            boxSp:setPosition(ccp(self.container:getPositionX(), self.container:getPositionY()))
            boxSp:setScale(0.7)
            if self.boxTb[i] == nil then
                self.boxTb[i] = {}
            end
            self.boxTb[i][j] = boxSp
            self.battleMap:addChild(boxSp, 9)

            local bezier = ccBezierConfig()
            bezier.controlPoint_1 = ccp((self.container:getPositionX() + posX) / 2, math.max(self.container:getPositionY(), posY) + 20)
            bezier.controlPoint_2 = ccp((self.container:getPositionX() + posX) / 2, math.max(self.container:getPositionY(), posY) + 20)
            bezier.endPosition = ccp(posX, posY)
            local bezierEffect = CCBezierTo:create(0.5, bezier)
            local delay=CCDelayTime:create(0.25)
            local endPos = ccp(-95 + self.container:getPositionX(), 130 + self.container:getPositionY())
            local ccMoveTo=CCMoveTo:create(0.3, endPos)

            local spwanArr = CCArray:create()
            spwanArr:addObject(bezierEffect)
            spwanArr:addObject(delay)
            spwanArr:addObject(ccMoveTo)
            local acseq = CCSequence:create(spwanArr)
            boxSp:runAction(acseq)
        end
    end
end

function Tank:playProBarAni(dt)
    -- self.proBarFixNum1 = 0--进度条变动动画 进度条需要变更的总值，正数代表进度条值增加
    -- self.proBarFixNum2 = 0--进度条变动动画 进度条已经变更的值
    -- self.proBarFixNum3 = 0--进度条变动动画 进度条变更目标的值
    if math.abs(self.proBarFixNum2) >= math.abs(self.proBarFixNum1) then
        do
            return
        end
    end
    if self == nil or self.HPBar == nil or tolua.cast(self.HPBar, "CCProgressTimer") == nil then
        do
            return
        end
    end

    local curNum = self.HPBar:getPercentage() or 0
    local goalNum = math.max(curNum + (self.proBarFixNum1 / self.proAniTime * dt), 0)
    if goalNum > 100 then
        goalNum = goalNum - 100
    end
    self.HPBar:setPercentage(goalNum)
    self.proBarFixNum2 = self.proBarFixNum2 + self.proBarFixNum1 / self.proAniTime * dt

    if math.abs(self.proBarFixNum2) >= math.abs(self.proBarFixNum1) then
        self.proBarFixNum1 = 0
        self.proBarFixNum2 = 0
        self.HPBar:setPercentage(self.proBarFixNum3)
    end
end

function Tank:endProAni()
    if self.proBarFixNum1 ~= 0 then
        self.proBarFixNum1 = 0
        self.proBarFixNum2 = 0
        self.HPBar:setPercentage(self.proBarFixNum3)
    end
end

function Tank:shakeBox()
    -- 箱子晃来晃去的动画
    if self.hpBarBox then
        self.hpBarBox:stopAllActions()
        local rotate1 = CCRotateTo:create(3 / 30, -5)
        local rotate2 = CCRotateTo:create(4 / 30, 5)
        local rotate3 = CCRotateTo:create(3 / 30, 0)
        local rotate4 = CCRotateTo:create(3 / 30, -7)
        local rotate5 = CCRotateTo:create(4 / 30, 7)
        local rotate6 = CCRotateTo:create(3 / 30, 0)
        local acArr = CCArray:create()
        acArr:addObject(rotate1)
        acArr:addObject(rotate2)
        acArr:addObject(rotate3)
        acArr:addObject(rotate4)
        acArr:addObject(rotate5)
        acArr:addObject(rotate6)
        local seq = CCSequence:create(acArr)
        G_addOneEff(self.battleMap, ccp(-95 + self.container:getPositionX(), 130 + self.container:getPositionY() + 15), 9, "crazyBoss_bossBoxAni_", {startIdx = 0, delay = 0.1, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15, scale = 1.5})
        self.hpBarBox:runAction(seq)
    end
end

function Tank:updateHP(hp)
    if self.isDied then
        do return end
    end
    if hp then
        self.hp = hp
    end
    if self.battleType == 4 then
        self:endProAni()
        local tid = string.format("t%d", self.tankId)
        if CTB_Tank_BattleCfg.tankCfg.isBossType[tid] and self.battleType == 4 then
            local crazyBossCfg = crazytankVoApi:getBossCfg()
            local curNum, maxNum, lastNum, curBoxNum = (self.maxhp - self.hp), crazyBossCfg.dmgreward[#crazyBossCfg.dmgreward].value, 0, 0
            local proBarPer, proBarText
            local vo = crazytankVoApi:getActiveVo()
            local needShowNum = (vo.bossData[3] or 0) - crazytankVoApi:getNewBoxNum()
            for k, v in pairs(crazyBossCfg.dmgreward) do
                if k > needShowNum then
                    if v.value > curNum then
                        maxNum = v.value
                        break
                    else
                        lastNum = v.value
                        curBoxNum = k
                    end
                end
            end
            local addBoxNum = 0

            if curBoxNum > #self.boxTb then
                for i = (#self.boxTb + 1), curBoxNum, 1 do
                    self:playBoxAni(i)
                    addBoxNum = addBoxNum + 1
                end
            end
            if addBoxNum > 0 then
                self:shakeBox()
                self.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.8), CCCallFunc:create(function (...)
                    self:recycleBox()
                end)))
            end
            self.boxNumLb:setString(curBoxNum)
            self.proBarFixNum1 = addBoxNum * 100 + ((curNum - lastNum) / (maxNum - lastNum) * 100) - (self.HPBar:getPercentage() or 0)
            self.proBarFixNum3 = ((curNum - lastNum) / (maxNum - lastNum) * 100)
            -- self.HPBar:setPercentage((curNum - lastNum) / (maxNum - lastNum) * 100)
            if tolua.cast(self.HPBar:getChildByTag(74751), "CCLabelTTF") then
                tolua.cast(self.HPBar:getChildByTag(74751), "CCLabelTTF"):setString(FormatNumber(curNum) .. "/"..FormatNumber(maxNum))
            end
        else
            self.proBarFixNum1 = (self.hp / self.maxhp * 100) - (self.HPBar:getPercentage() or 0)
            self.proBarFixNum3 = (self.hp / self.maxhp * 100)
            -- self.HPBar:setPercentage(self.hp / self.maxhp * 100)
            if self.hp <= 0 then
                self:onDied()
                self.isDied = true
            end
        end
    else
        self.HPBar:setPercentage(self.hp / self.maxhp * 100)
        if self.hp <= 0 then
            self:onDied()
            self.isDied = true
        end
    end
end

--回血
function Tank:recoverHP(addhp, curhp)
    -- PlayEffect(audioCrazypetCfg.backBlood)
    local hpaSp = CCSprite:createWithSpriteFrameName("CTB_SuckHp1.png")
    hpaSp:setPosition(getCenterPoint(self.container))
    self.container:addChild(hpaSp, 30)
    local hpaarr = CCArray:create()
    for kk = 1, 10 do
        hpaarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_SuckHp%d.png", kk)))
    end
    local hpaAnim = CCAnimation:createWithSpriteFrames(hpaarr)
    hpaAnim:setDelayPerUnit(0.1 * speed)
    hpaSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(hpaAnim), CCCallFunc:create(function (...)
        hpaSp:removeFromParentAndCleanup(true)
        hpaSp = nil
    end)))

    local recoverHpLb = G_addBMLb(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container) + G_getH(self.container) * 0.5 + ((self.area == 1) and 15 or 5)), string.format("+%d", addhp), G_CrazyBattleGreenFontSrc, 24, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
    recoverHpLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
        recoverHpLb:removeFromParentAndCleanup(true)
        recoverHpLb = nil
    end)))
    recoverHpLb:setScale(self.BMSize)
    self:showBuffAnimEffect("KSXF")

    local talkPos = ccp(G_getPx(self.container), G_getPy(self.container))
    battleScene:getInstance():showHeroTalk(self.area, "KSXF", talkPos)

    self:updateHP(curhp)
end

--被眩晕
function Tank:beDazed()
    if self.isDied then
        do return end
    end
    self:relieveDaze()
    local dizzPosX, dizzPosY = G_getW(self.container) * 0.5, G_getH(self.container) * 0.5 + ((self.area == 1) and 90 or 60)
    if self.tankId == 1 then
        dizzPosY = G_getH(self.container) * 0.5 + ((self.area == 1) and 55 or 35)
    elseif self.tankId == 35 then
        dizzPosY = G_getH(self.container) * 0.5 + ((self.area == 1) and 90 or 90)
    end
    self.dazeSp = G_addSp3(self.container, ccp(dizzPosX, dizzPosY), "crazytank_dizz1.png", {anchorCcp = Anchor.MiddleCenter, zorder = 5, scaleY = 0.85})
    G_setBlendFunc(self.dazeSp, GL_SRC_ALPHA, GL_ONE)
    G_playFrame(self.dazeSp, {frmn = 7, perdelay = 1 / 10 * speed, frname = "crazytank_dizz", forever = {0}})
    self:showBuffAnimEffect("YH")
end

--解除击晕
function Tank:relieveDaze()
    if self.dazeSp and tolua.cast(self.dazeSp, "CCSprite") then
        self.dazeSp = tolua.cast(self.dazeSp, "CCSprite")
        self.dazeSp:stopAllActions()
        self.dazeSp:removeFromParentAndCleanup(true)
        self.dazeSp = nil
    end
end

--被暴击
function Tank:beCriticallyHit(dmg)
    self:showBuffAnimEffect("ZC")
    local dmgLb = G_addBMLb(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container) + G_getH(self.container) * 0.5 + ((self.area == 1) and 15 or 5)), string.format("-%d", dmg), G_CrazyBattleRedFontSrc, 24, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
    local spMark = G_addSp3(self.battleMap, ccp(dmgLb:getPositionX() - G_getW(dmgLb)/2, dmgLb:getPositionY()), "crazytank_ZCMark.png", {anchorCcp = ccp(1,0.5),scale = 1,childNum = 2})
    dmgLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
        dmgLb:removeFromParentAndCleanup(true)
        dmgLb = nil
    end)))
    dmgLb:setScale(self.BMSize)
    spMark:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
        spMark:removeFromParentAndCleanup(true)
        spMark = nil
    end)))
    spMark:setScale(self.BMSize)
end

--自身触发闪避
function Tank:onTriggerEvade(evadeEndCallback)
    -- local evadeSp = G_addSp3(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container)), "MISS.png", {anchorCcp = Anchor.MiddleCenter, zorder = 30})

    -- local fadeArr = CCArray:create()
    -- fadeArr:addObject(CCMoveBy:create(0.5 * speed, ccp(0, 60)))
    -- fadeArr:addObject(CCFadeTo:create(0.5 * speed, 0))
    -- local spawn = CCSpawn:create(fadeArr)

    -- local arr = CCArray:create()
    -- arr:addObject(spawn)
    -- arr:addObject(CCCallFunc:create(function (...)
    --     evadeSp:removeFromParentAndCleanup(true)
    --     evadeSp = nil
    -- end))
    -- evadeSp:runAction(CCSequence:create(arr))

    self:showBuffAnimEffect("MY")
end

--自身触发吸血
function Tank:onTriggerSuckblood(suckhp, curhp)
    -- local talkPos = ccp(G_getPx(self.container), G_getPy(self.container))
    -- battleScene:getInstance():showHeroTalk(self.area, "XS", talkPos)

    self:updateHP(curhp)

    local suckAnimSp = CCSprite:createWithSpriteFrameName("CTB_SuckHp1.png")
    suckAnimSp:setPosition(getCenterPoint(self.container))
    G_setBlendFunc(suckAnimSp, GL_SRC_ALPHA, GL_ONE)
    self.container:addChild(suckAnimSp, 30)
    local arr = CCArray:create()
    for kk = 1, 10 do
        arr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_SuckHp%d.png", kk)))
    end
    local sockAnim = CCAnimation:createWithSpriteFrames(arr)
    sockAnim:setDelayPerUnit(0.1 * speed)
    suckAnimSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(sockAnim), CCCallFunc:create(function (...)
        suckAnimSp:removeFromParentAndCleanup(true)
        suckAnimSp = nil
    end)))

    local sockHpLb = G_addBMLb(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container) + G_getH(self.container) * 0.5 + ((self.area == 1) and 15 or 5)), string.format("+%d", suckhp), G_CrazyBattleGreenFontSrc, 24, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
    sockHpLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
        sockHpLb:removeFromParentAndCleanup(true)
        sockHpLb = nil
    end)))
    sockHpLb:setScale(self.BMSize)
end

function Tank:onDied()
    -- PlayEffect(audioCrazypetCfg.tankDestroy)
    self.container:stopAllActions()
    self.container:removeAllChildrenWithCleanup(true)

    if self.heroIcon and tolua.cast(self.heroIcon, "CCNode") then
        self.heroIcon:removeFromParentAndCleanup(true)
        self.heroIcon = nil
    end

    self.ShadowSp         = nil
    self.MainSp           = nil
    self.PGSp             = nil
    self.PTSp             = nil
    self.dazeSp           = nil
    self.heroIcon         = nil
    self.zrDebuffAnimSp   = nil
    self.debuffDataTb     = {}
    self.selectBeAttEffId = nil
    if self.debuffContainer and tolua.cast(self.debuffContainer, "CCNode") then
        self.debuffContainer:removeFromParentAndCleanup(true)
        self.debuffContainer = nil
    end

    local scale = 0.47

    local tid = string.format("t%d", self.tankId)

    if CTB_Tank_BattleCfg.tankCfg.isPaoTaiFire[tid] then
        -- local ShadowSp = G_addSp3(self.container, getCenterPoint(self.container), string.format("CTB_Tk%d_Area%d_SD.png", self.tankId, self.area), {anchorCcp = Anchor.MiddleCenter, scale = scale})
    end
    self:playDieAnim()
    -- local DieMainSp = G_addSp3(self.container, getCenterPoint(self.container), string.format("CTB_Tk%d_Area%d_Die.png", self.tankId, self.area), {anchorCcp = Anchor.MiddleCenter, scale = scale})
end


function Tank:playDieAnim(callBack) --播放死亡烟雾动画
    local bombPosTb = {
        {{1, ccp(0, 0), 1}, {2, ccp(-1, -11), 1.1}},
        {{2, ccp(44, -26), 0.85}},
        {{2, ccp(-58, -4), 0.85}},
        {{2, ccp(30, -54), 0.6}},
        {{2, ccp(-72, 28), 0.6}},
    {{1, ccp(72, -44), 0.45}}}
    local num = SizeOfTable(bombPosTb)
    local destoryAc = CCNode:create()--若干爆炸动画
    for k, v in pairs(bombPosTb) do
        for i, j in pairs(v) do
            local frameType = j[1]
            local totalFrames = 22
            if frameType == 2 then
                totalFrames = 27
            end
            local dieSp = CCSprite:createWithSpriteFrameName("newDestory"..frameType.."_1.png")
            local animArr = CCArray:create()
            
            for kk = 1, totalFrames do
                local nameStr = "newDestory"..frameType.."_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                animArr:addObject(frame)
            end
            
            local function spCallBack()
                dieSp:stopAllActions()
                dieSp:removeFromParentAndCleanup(true)
            end
            local funcHandler = CCCallFunc:create(spCallBack)
            
            local animation = CCAnimation:createWithSpriteFrames(animArr)
            animation:setDelayPerUnit(0.08 / 1)
            local animate = CCAnimate:create(animation)
            local delay = CCDelayTime:create((0.2 * (k - 1)) / 1)
            local arr = CCArray:create()
            arr:addObject(delay)
            arr:addObject(animate)
            arr:addObject(funcHandler)
            local seq = CCSequence:create(arr)
            dieSp:runAction(seq)
            dieSp:setAnchorPoint(ccp(0.5, 0.5))
            dieSp:setScale(j[3])
            dieSp:setPosition(j[2])
            destoryAc:addChild(dieSp)
        end
    end
    local midP = getCenterPoint(self.container)
    local x,y = self.container:getPosition()
    local posX, posY = x / 2, y / 2--self.container:getPosition()
    destoryAc:setPosition(midP)
    self.container:addChild(destoryAc, 10)
    
   
    if self.container then
        local destoryLayer = CCNode:create()
        destoryLayer:setPosition(midP)
        self.container:addChild(destoryLayer,10)
        
        local waveCfg = {
            {ccp(71 - 65, 35 - 41), 1.5, 255, 0},
            {ccp(47 - 65, 35 - 45), 0.8, 200, 0},
            {ccp(69 - 65, 35 - 61), 0.5, 255, -16},
            {ccp(102 - 65, 35 - 33), 0.7, 255, 0},
            {ccp(25 - 65, 35 - 13), 1.1, 200, 0},
            {ccp(107 - 65, 35 - 58), 1.1, 200, 0},
        }
        
        local diePic = "newBoatDie.png"
        -- if tankCfg[self.tankId].type == 2 or tankCfg[self.tankId].type == 4 then
        --     diePic = "newBoatDie2.png"
        -- end
        local dieSp = CCSprite:createWithSpriteFrameName(diePic)
        destoryLayer:addChild(dieSp, 7)
        
        --水波
        for k, v in pairs(waveCfg) do
            local mzArr = CCArray:create()
            local wave1 = CCSprite:createWithSpriteFrameName("newBoatDie_wave_1.png")
            for kk = 1, 10 do
                local nameStr = "newBoatDie_wave_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                mzArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(mzArr)
            animation:setDelayPerUnit(0.08 / 1)
            local animate = CCAnimate:create(animation)
            wave1:runAction(CCRepeatForever:create(animate))
            wave1:setPosition(v[1])
            wave1:setScale(v[2])
            wave1:setOpacity(v[3])
            wave1:setRotation(v[4])
            destoryLayer:addChild(wave1)
        end
        
        local mzArr = CCArray:create()
        local mzSp = CCSprite:createWithSpriteFrameName("newDie_1.png")--命中动画
        for kk = 1, 14 do
            local nameStr = "newDie_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            mzArr:addObject(frame)
        end
        
        local animation = CCAnimation:createWithSpriteFrames(mzArr)
        animation:setDelayPerUnit(0.08 / 1)
        local animate = CCAnimate:create(animation)
        
        local repeatForever = CCRepeatForever:create(animate)
        mzSp:runAction(repeatForever)
        
        mzSp:setPosition(5, 51)
        destoryLayer:addChild(mzSp, 8)
        
        -- local moveTo1 = CCMoveTo:create(1, ccp(posX, posY))
        -- local moveTo2 = CCMoveTo:create(1, ccp(posX, posY))
        -- local seq = CCSequence:createWithTwoActions(moveTo1, moveTo2)
        -- self.container:stopAllActions()
        -- destoryLayer:runAction(CCRepeatForever:create(seq))
        self.destoryLayer = destoryLayer
    end
    -- if self.parent and self.parent.tenderBuffCheck then
    --     self.parent:tenderBuffCheck(self.area, self.pos)
    -- end
end


function Tank:refreshTankDebuffData(debuff)
    for k, v in pairs(self.debuffDataTb) do
        --连续触发debuff的话，直接覆盖
        if v[1] == debuff[1] then
            self.debuffDataTb[k] = debuff
            do return end
        end
    end
    table.insert(self.debuffDataTb, debuff)
end

function Tank:refreshTankDebuffs()
    if self.debuffContainer and tolua.cast(self.debuffContainer, "CCNode") then
        self.debuffContainer:removeFromParentAndCleanup(true)
        self.debuffContainer = nil
    end

    if self.isDied then
        do return end
    end

    if self.debuffDataTb and next(self.debuffDataTb) then
        local roundIndex = battleScene:getInstance():getCurrentRoundIndex()

        self.debuffContainer = G_addNode(self.container, ccp(G_getPx(self.HPBg) - G_getW(self.HPBg) * 0.5 + 10, G_getPy(self.HPBg) - 15), {anchorCcp = ccp(0, 1)})

        for k, v in pairs(self.debuffDataTb) do
            local debuffPic, debuffFrameName
            if v[1] == 'l' then
                debuffPic = 'CTB_Buff_Icon_ATKdown.png'
            elseif v[1] == 'i' then
                debuffPic = 'CTB_Buff_Icon_Fire.png'
                debuffFrameName = "CTB_Tank_Effect_ZR"
            elseif v[1] == 'j' then
                debuffPic = 'CTB_Buff_Icon_HPreduce.png'
            end
            if (v[2] - roundIndex) > 0 then
                if debuffPic then
                    local roundStr = tostring(v[2] - roundIndex)
                    local debuffIconSp = G_addSp3(self.debuffContainer, ccp((k - 1) * 19, 8), debuffPic, {anchorCcp = ccp(0, 1)})
                    local debuffRoundLb = G_addLb(debuffIconSp, ccp(0, 0),roundStr, 16,{anchorCcp = ccp(0.5, 0.5), fColor = G_ColorGreen})
                    G_setP(debuffRoundLb, ccp(G_getW(debuffIconSp) - G_getW(debuffRoundLb) * 0.5, G_getH(debuffRoundLb) * 0.5))
                    G_addStroke(debuffIconSp, debuffRoundLb, roundStr, 16) --加描边
                end

                if debuffFrameName and (not self.zrDebuffAnimSp or not tolua.cast(self.zrDebuffAnimSp, "CCSprite")) then
                    self.zrDebuffAnimSp = G_addSp3(self.container, getCenterPoint(self.container), string.format("%s%d.png", debuffFrameName, 1), {anchorCcp = ccp(0.5, 0.5)})
                    G_playFrame(self.zrDebuffAnimSp, {frmn = 10, perdelay = 0.1 * speed, frname = debuffFrameName, forever = {0}})
                end
            else
                if v[1] == 'i' and self.zrDebuffAnimSp and tolua.cast(self.zrDebuffAnimSp, "CCSprite") then
                    self.zrDebuffAnimSp:removeFromParentAndCleanup(true)
                    self.zrDebuffAnimSp = nil
                end
            end
        end
    end
end

function Tank:showDiffHpAnim(diffHp, isRecovery, isRebound)
    local hpStr, fontSrc = "", G_FontSrc
    if isRecovery then
        hpStr = string.format("+%d", diffHp)
        fontSrc = G_CrazyBattleGreenFontSrc
    else
        hpStr = string.format("-%d", diffHp)
        fontSrc = G_CrazyBattleRedFontSrc
    end

    local hpLb = G_addBMLb(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container) + G_getH(self.container) * 0.5 + ((self.area == 1) and 15 or 5)), hpStr, fontSrc, 24, {anchorCcp = Anchor.MiddleCenter, zorder = 50})
    hpLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
        -- if isRebound == nil then
        --     hpLb:removeFromParentAndCleanup(true)
        --     hpLb = nil
        -- end
        hpLb:removeFromParentAndCleanup(true)
        hpLb = nil
    end)))
    hpLb:setScale(self.BMSize)

    if isRebound == true then
        local spMark = G_addSp3(self.battleMap, ccp(hpLb:getPositionX() - G_getW(hpLb)/2, hpLb:getPositionY()), "crazytank_ReboundMark.png", {anchorCcp = ccp(1,0.5),scale = 1,childNum = 2})
        spMark:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
            spMark:removeFromParentAndCleanup(true)
            spMark = nil
        end)))
        spMark:setScale(self.BMSize)
    end
end

function Tank:tick()

end

--行进动作
function Tank:doMarch()
    local march = CTB_Tank_BattleCfg.tankMarch[self.area][self.stationId]
    local needEXTTime = 0
    if self.battleType == 4 then
        march = CTB_Tank_BattleCfg.tankMarch[3][self.area][self.stationId]
        needEXTTime = 0
    end
    local tid = string.format("t%d", self.tankId)
    local fb = 3
    local ft = 1 / 30 * speed
    local arr = CCArray:create()
    if CTB_Tank_BattleCfg.tankCfg.isBossType[tid] and self.bossAni then
        arr:addObject(CCCallFunc:create(function (...)
            self.bossAni:setOpacity(255)
            self.MainSp:setOpacity(0)
        end))
    end
    arr:addObject(CCMoveTo:create((21 + needEXTTime) * ft, march[2]))
    arr:addObject(CCMoveTo:create((3 + needEXTTime) * ft, march[3]))
    arr:addObject(CCMoveTo:create(0, march[2]))
    arr:addObject(CCMoveTo:create(0 ,march[3]))
    if CTB_Tank_BattleCfg.tankCfg.isBossType[tid] and self.bossAni then
        arr:addObject(CCCallFunc:create(function (...)
            self.bossAni:setOpacity(0)
            self.MainSp:setOpacity(255)
        end))
    end
    arr:addObject(CCDelayTime:create(1 * ft))
    arr:addObject(CCCallFunc:create(function (...)
        self:doSeek() --坦克进场后开始执行炮头巡逻动作
    end))
    -- PlayEffect(audioCrazypetCfg.battleComeOn)
    self.container:runAction(CCSequence:create(arr))

    -- local tankDustPosCfg = CTB_Tank_BattleCfg.tankMarchDust[tid][self.area]
    -- local anchor, rotate, tdflipy = ccp(0, 0), 0, false
    -- if self.area == 1 then
    --     anchor, rotate, tdflipy = ccp(1, 0.5), -30, true
    -- else
    --     anchor, rotate, tdflipy = ccp(1, 0.5), 140, true
    -- end
    -- local leftDustSp = G_addSp3(self.container, tankDustPosCfg.leftdust, "crazytank_jcyw1.png", {anchorCcp = anchor, rotate = rotate, flipY = tdflipy})
    -- G_playFrame(leftDustSp, {frmn = 11, perdelay = 0.1 * speed, frname = "crazytank_jcyw", callback = function ()
    --     leftDustSp:removeFromParentAndCleanup(true)
    --     leftDustSp = nil
    -- end})

    -- if self.area == 1 then
    --     anchor, rotate, tdflipy = ccp(1, 0.5), -30, false
    -- else
    --     anchor, rotate, tdflipy = ccp(1, 0.5), 140, false
    -- end
    -- local rightDustSp = G_addSp3(self.container, tankDustPosCfg.rightdust, "crazytank_jcyw1.png", {anchorCcp = anchor, rotate = rotate, flipY = tdflipy})
    -- G_playFrame(rightDustSp, {frmn = 11, perdelay = 0.1 * speed, frname = "crazytank_jcyw", callback = function ()
    --     rightDustSp:removeFromParentAndCleanup(true)
    --     rightDustSp = nil
    -- end})
end

--巡逻状态
function Tank:doSeek()
    if self.isDied then
        do return end
    end

    local tid = string.format("t%d", self.tankId)

    if CTB_Tank_BattleCfg.tankCfg.isPaoTaiFire[tid] then
        -- self:stopSeek()

        -- self.seeking = true

        -- local frameCount = CTB_Tank_BattleCfg.tankCfg.paoTaiStartFrame[tid][2] --炮头和炮管序列帧12帧

        -- for k = self.curFireFrameIndex, frameCount do
        --     table.insert(self.seekFrameOrder, k)
        -- end

        -- for k = frameCount - 1, 1, -1 do
        --     table.insert(self.seekFrameOrder, k)
        -- end

        -- if self.curFireFrameIndex > 2 then
        --     for k = 2, self.curFireFrameIndex - 1 do
        --         table.insert(self.seekFrameOrder, k)
        --     end
        -- end

        -- if self.seekFrameOrder and next(self.seekFrameOrder) then
        --     self.seekPerFrameDuration = 0.35 * speed
        --     self.seekFrameCount = #self.seekFrameOrder
        --     self.singleSeekDuration = self.seekFrameCount * self.seekPerFrameDuration
        --     self.seekNextFrameIndex = 0
        --     self.seekLoops = 40
        --     self.seekExecutedLoops = 0
        --     self.seekSplitTimes = {}

        --     self.PTSeekFrameArr = CCArray:create()
        --     self.PGSeekFrameArr = CCArray:create()

        --     local accumUnitsOfTime = 0
        --     local newUnitOfTimeValue = self.singleSeekDuration / self.seekFrameCount

        --     for k, v in pairs(self.seekFrameOrder) do
        --         self.PTSeekFrameArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_Area%d_PT%d.png", self.tankId, self.area, v)))
        --         self.PGSeekFrameArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_Area%d_PG%d_Fire1.png", self.tankId, self.area, v)))

        --         local value = (accumUnitsOfTime * newUnitOfTimeValue) / self.singleSeekDuration
        --         accumUnitsOfTime = accumUnitsOfTime + 1
        --         table.insert(self.seekSplitTimes, value)
        --     end
        --     self.PTSeekFrameArr:retain()
        --     self.PGSeekFrameArr:retain()
        -- end
    end
end

function Tank:stopSeek()
    local tid = string.format("t%d", self.tankId)
    -- if CTB_Tank_BattleCfg.tankCfg.isPaoTaiFire[tid] then
    --     self.seeking = false
    --     self.seekTotalTime = 0
    --     self.singleSeekDuration = 0
    --     self.singleFrameTime = 0
    --     self.seekFrameOrder = {}
    --     self.seekNextFrameIndex = 0
    --     self.seekLoops = 0
    --     self.seekExecutedLoops = 0
    --     if self.PTSeekFrameArr and tolua.cast(self.PTSeekFrameArr, "CCArray") then
    --         self.PTSeekFrameArr:removeAllObjects()
    --         self.PTSeekFrameArr:release()
    --         self.PTSeekFrameArr = nil
    --     end
    --     if self.PGSeekFrameArr and tolua.cast(self.PGSeekFrameArr, "CCArray") then
    --         self.PGSeekFrameArr:removeAllObjects()
    --         self.PGSeekFrameArr:release()
    --         self.PGSeekFrameArr = nil
    --     end
    --     self.PTSp:stopAllActions()
    --     self.PGSp:stopAllActions()
    -- end
end

function Tank:fastTick(dt)
    if self.seeking then
        self.seekTotalTime = (self.seekTotalTime or 0) + dt
        self:seekUpdate(math.max(0, math.min(1, self.seekTotalTime / math.max(self.singleSeekDuration * self.seekLoops, 1.192092896e-07))))
    end
    if self.battleType == 4 then
        self:playProBarAni(dt)
    end
end

function Tank:seekUpdate(t)
    if self.isDied then
        do return end
    end
    if (not self.PTSeekFrameArr) or (not self.PGSeekFrameArr) then
        self:stopSeek()
        do return end
    end
    if (t < 1.0) then
        t = t * self.seekLoops
        --new loop?  If so, reset frame counter
        local loopNumber = math.floor(t)
        if (loopNumber > self.seekExecutedLoops) then
            self.seekNextFrameIndex = 0
            self.seekExecutedLoops = self.seekExecutedLoops + 1
        end

        --new t for animations
        t = math.mod(t, 1.0)
    end

    for k = self.seekNextFrameIndex, self.seekFrameCount - 1 do
        local splitTime = self.seekSplitTimes[k + 1]
        if (splitTime <= t) then
            local PTDisplayFrame = tolua.cast(self.PTSeekFrameArr:objectAtIndex(k), "CCSpriteFrame")
            local PGDisplayFrame = tolua.cast(self.PGSeekFrameArr:objectAtIndex(k), "CCSpriteFrame")
            if self.PTSp and tolua.cast(self.PTSp, "CCSprite") and PTDisplayFrame then
                self.PTSp:setDisplayFrame(PTDisplayFrame)    
            end
            if self.PGSp and tolua.cast(self.PGSp, "CCSprite") and PGDisplayFrame then
                self.PGSp:setDisplayFrame(PGDisplayFrame)
            end
            self.seekNextFrameIndex = k + 1
        else
            do break end
        end
    end

    self.curFireFrameIndex = self.seekFrameOrder[self.seekNextFrameIndex]
end

--JZ 激战 FJ 反击 MY 免疫 YH 哑火击晕
function Tank:showBuffAnimEffect(buffType)
    local showTypeTb = {"JZ","FJ","MY","YH"}
    if G_table_contains(showTypeTb,buffType) then
        self.buffTextNum = self.buffTextNum + 1

        -- local picName = "crazytank_buffText_"..buffType.."_"..G_getLS("C","F")..".png"
        local picName = "crazytank_buffText_"..buffType.. "_F.png"
        local buffTextSp = G_addSp3(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container)+100-self.buffTextNum*5), picName, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
        buffTextSp:setScale(0.2)
        buffTextSp:setOpacity(0)
        
        local delayp1 = CCDelayTime:create(0.4 * self.buffTextNum)
        local spwanp1 = CCSpawn:createWithTwoActions(CCScaleTo:create(1/3*speed, 1),CCFadeTo:create(1/3*speed, 255))
        local delayp2 = CCDelayTime:create(1/3*speed)
        local spwanp2 = CCSpawn:createWithTwoActions(CCScaleTo:create(2/3*speed, 0.4),CCFadeTo:create(2/3*speed, 0))
        local spwanp3 = CCSpawn:createWithTwoActions(spwanp2,CCEaseSineInOut:create(CCMoveBy:create(2/3*speed,ccp(0,50))))

        local acArrp = CCArray:create()
        -- acArrp:addObject(CCCallFunc:create(function () self.buffTextNum = self.buffTextNum + 1 end))
        acArrp:addObject(delayp1)
        acArrp:addObject(CCCallFunc:create(function () self.buffTextNum = self.buffTextNum - 1 end))
        acArrp:addObject(spwanp1)
        acArrp:addObject(delayp2)
        acArrp:addObject(spwanp3)
        buffTextSp:runAction(CCSequence:create(acArrp))
    end
    
    -- do return end
    -- local buffIconSp = G_addSp3(self.container, getCenterPoint(self.container), string.format("CTB_Buff_Icon_%s.png", buffType), {anchorCcp = Anchor.MiddleCenter, scale = 0.5})

    -- local dt = 0.6 * speed
    -- local spawnarr = CCArray:create()
    -- spawnarr:addObject(CCMoveBy:create(dt, ccp(0, 30)))
    -- spawnarr:addObject(CCScaleTo:create(dt, 1.2))
    -- local arr = CCArray:create()
    -- arr:addObject(CCSpawn:create(spawnarr))
    -- arr:addObject(CCFadeOut:create(0.5 * speed))
    -- arr:addObject(CCCallFunc:create(function (...)
    --     buffIconSp:removeFromParentAndCleanup(true)
    --     buffIconSp = nil
    -- end))
    -- buffIconSp:runAction(CCSequence:create(arr))
end

--获取弹道的发射旋转角度
function Tank:getBallisticAngle(p1, p2)
    local deltax = p2.x - p1.x
    local deltay = p2.y - p1.y

    local angle = 0
    if deltax > 0 and deltay > 0 then
        angle = math.atan(math.abs(deltay / deltax))
    elseif deltax < 0 and deltay > 0 then
        angle = math.pi - math.atan(math.abs(deltay / deltax))
    elseif deltax < 0 and deltay < 0 then
        angle = math.pi + math.atan(math.abs(deltay / deltax))
    elseif deltax > 0 and deltay < 0 then
        angle = 2 * math.pi - math.atan(math.abs(deltay / deltax))
    end

    return math.deg(2 * math.pi - angle)
end

return Tank
