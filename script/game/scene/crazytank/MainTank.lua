local MainTank = class("MainTank")

local BattleSceneCfg = G_requireLua("game/scene/crazytank/BattleSceneCfg")

function MainTank:ctor(tid, hp, area, bpos, parent)
    self.tid = tid
    self.hp = hp
    self.maxhp = hp
    self.battleIdx = battleIdx
    self.area = area
    self.bpos = bpos
    self.parent = parent
    self.isApproaching = true

    self:init()
end

function MainTank:init()
    self.container = CCNode:create()
    self.container:setAnchorPoint(ccp(0.5, 0.5))
    self.container:setPosition(BattleSceneCfg.battle_pos[self.area][self.bpos])
    self.parent.battleMap:addChild(self.container)

    self.curFrameIndex = 6

    local shadowSp = G_addSp(self.container, getCenterPoint(self.container), string.format("crazytank_shadowt%d_%d.png", self.tid, self.area), {anchorCcp = Anchor.MiddleCenter})
    self.bodySp = G_addSp(self.container, getCenterPoint(self.container), string.format("crazytank_bodyt%d_%d.png", self.tid, self.area), {anchorCcp = Anchor.MiddleCenter})
    self.paotouSp = G_addSp(self.container, getCenterPoint(self.container), string.format("crazytank_t%d_%d_ptyz%d.png", self.tid, self.area, self.curFrameIndex), {anchorCcp = Anchor.MiddleCenter})
    self.paoguanSp = G_addSp(self.container, getCenterPoint(self.container), string.format("crazytank_t%d_%d_pgyz%d.png", self.tid, self.area, self.curFrameIndex), {anchorCcp = Anchor.MiddleCenter})

    local hpbarbg = G_addSp(self.container, ccp(G_getW(self.container) * 0.5, 60), "crazytank_hpbg.png", {anchorCcp = Anchor.MiddleCenter})
    self.hpbar = AddProgramTimer(hpbarbg, getCenterPoint(hpbarbg), 9, nil, nil, nil, "crazytank_hpbar.png")
    self:updateHp()
end

--攻击 atkstr 本次攻击的数据串
function MainTank:fire(attacker_firedata, defender_firedata)
    local angle, targetFrame = crazytankMath:getFireAngle(self.area, self.bpos, attacker_firedata.target_area, attacker_firedata.target_pos)

    local frameOrder = {}
    if targetFrame > self.curFrameIndex then
        for k = self.curFrameIndex, targetFrame do
            table.insert(frameOrder, k)
        end
    elseif targetFrame < self.curFrameIndex then
        for k = self.curFrameIndex, targetFrame, -1 do
            table.insert(frameOrder, k)
        end
    end

    local defenderTank = self.parent.tankTb[attacker_firedata.target_area][attacker_firedata.target_pos]

    self.curFrameIndex = targetFrame
    if frameOrder and next(frameOrder) then
        local ptxzarr = CCArray:create()
        local pgxzarr = CCArray:create()
        for k, v in pairs(frameOrder) do
            ptxzarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("crazytank_t%d_%d_ptyz%d.png", self.tid, self.area, v)))
            pgxzarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("crazytank_t%d_%d_pgyz%d.png", self.tid, self.area, v)))
        end
        local ptAnim = CCAnimation:createWithSpriteFrames(ptxzarr)
        ptAnim:setDelayPerUnit(0.1)
        local pgAnim = CCAnimation:createWithSpriteFrames(pgxzarr)
        pgAnim:setDelayPerUnit(0.1)
        self.paotouSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(ptAnim), CCCallFunc:create(function (...)

            self:doFire(defenderTank, angle, function ( ... )
                self:onFireEndCallback(attacker_firedata, defender_firedata)
            end)

        end)))
        self.paoguanSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(pgAnim), CCCallFunc:create(function (...)

        end)))
    else
        self:doFire(defenderTank, angle, function ( ... )
            self:onFireEndCallback(attacker_firedata, defender_firedata)
        end)
    end 
end

function MainTank:doFire(defenderTank, angle, doFireEndCallback)
    local aimPos = ccp(0, 0)
    local curTankPos = ccp(G_getPx(self.container), G_getPy(self.container))
    if self.area == 1 then --右方
        aimPos = ccp(curTankPos.x + 3, curTankPos.y + 1.5)
    else
        aimPos = ccp(curTankPos.x - 3, curTankPos.y - 1.5)
    end
    local pgssprefix = ""
    if angle == -5 then
        pgssprefix = string.format("crazytank_t%d_%d_a5_fire", self.tid, self.area)
    elseif angle == -10 then
        pgssprefix = string.format("crazytank_t%d_%d_a10_fire", self.tid, self.area)
    end
    local pgssarr = CCArray:create()
    for k = 1, 5 do
        pgssarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("%s%d.png", pgssprefix, k)))
    end
    local pgAnim = CCAnimation:createWithSpriteFrames(pgssarr)
    pgAnim:setDelayPerUnit(0.1)
    self.paoguanSp:runAction(CCAnimate:create(pgAnim))

    local arr = CCArray:create()
    arr:addObject(CCMoveTo:create(0.3, aimPos))
    arr:addObject(CCCallFunc:create(function ( ... )
        local bx, by = G_getPx(self.container), G_getPy(self.container)
        if self.area == 1 then
            bx = bx + 61.5
            by = by + 65.5
        else
            bx = bx - 41.5
            by = by - 24.5
        end
        local tx, ty = G_getPx(defenderTank.container), G_getPy(defenderTank.container)
        -- local angle = crazytankMath:getAngle(ccp(bx, by), ccp(tx, ty))
        -- print("angle ===== ", angle)
        local paodan = G_addScale9Sp(self.parent.battleMap, ccp(bx, by), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(10, 10), {anchorCcp = Anchor.MiddleCenter, rotate = 0})
        -- self.paodan = G_addNode(self.parent.battleMap, ccp(bx, by), {anchorCcp = Anchor.MiddleCenter, size = CCSizeMake(G_getW(self.bodySp), G_getH(self.bodySp))})
        local effect = CCParticleSystemQuad:create("public/crazytank/7.plist")
        effect:setPosition(getCenterPoint(paodan))
        effect:setAutoRemoveOnFinish(true)
        paodan:addChild(effect)

        local arr = CCArray:create()
        arr:addObject(CCMoveTo:create(0.3, ccp(tx, ty)))
        arr:addObject(CCDelayTime:create(0.2))
        arr:addObject(CCCallFunc:create(function ( ... )
            paodan:removeFromParentAndCleanup(true)
            paodan = nil
            effect = nil
        end))
        paodan:runAction(CCSequence:create(arr))
    end))
    arr:addObject(CCMoveTo:create(0.3, curTankPos))
    arr:addObject(CCDelayTime:create(0.2))
    arr:addObject(CCCallFunc:create(function (...)

        if doFireEndCallback and type(doFireEndCallback) == "function" then
            doFireEndCallback()
        end

    end))
    self.container:runAction(CCSequence:create(arr))
end

function MainTank:onFireEndCallback(attacker_firedata, defender_firedata)
    if attacker_firedata.isDoubleHit then --上一次攻击结束后，处理连击
        self.parent:toNextFire()
    end
    local defenderTank = self.parent.tankTb[attacker_firedata.target_area][attacker_firedata.target_pos]
    if defenderTank then
        defenderTank:beAttacked(defender_firedata, attacker_firedata.isDoubleHit)
    end
end

--被攻击
function MainTank:beAttacked(defender_firedata, isAttackerDoubleHit)
    if defender_firedata.curhp and defender_firedata.dmg and defender_firedata.dmg > 0 then
        self.hp = defender_firedata.curhp
        self:updateHp()
    end

    if defender_firedata.isEvade then --闪避
        self:onTriggerEvade()       
    else
        local hiteffectSp = G_addSp(self.container, ccp(G_getW(self.container) * 0.5, G_getH(self.container) * 0.5), "crazytank_behit1.png", {anchorCcp = Anchor.MiddleCenter})
        local hiteffectArr = CCArray:create()
        for kk = 1, 14 do
            hiteffectArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("crazytank_behit%d.png", kk)))
        end
        local hitAnim = CCAnimation:createWithSpriteFrames(hiteffectArr)
        hitAnim:setDelayPerUnit(0.08)
        hiteffectSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(hitAnim), CCCallFunc:create(function (...)
            hiteffectSp:removeFromParentAndCleanup(true)
            hiteffectSp = nil
        end)))

        self.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1.5), CCCallFunc:create(function ( ... )
            if not defender_firedata.isFireBack and not isAttackerDoubleHit then
                self.parent:toNextFire()
            end
        end)))
    end
    if defender_firedata.isDazed then --被击晕
        self:beDazed()
    end
    if defender_firedata.isCrit then --被暴击
        self:beCriticallyHit(defender_firedata.dmg)
    elseif not defender_firedata.isEvade then
        local dmgLb = G_addBMLb(self.container, getCenterPoint(self.container), string.format("-%d", defender_firedata.dmg), G_FontSrc, 30, {anchorCcp = Anchor.MiddleCenter})
        dmgLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5, ccp(0, 50)), CCCallFunc:create(function (...)
            dmgLb:removeFromParentAndCleanup(true)
            dmgLb = nil
        end)))
    end
    if defender_firedata.isFireBack then --反击
        local firebackLb = G_addLb(self.container, ccp(G_getW(self.container) * 0.5, G_getH(self.container) * 0.5), "反击", 35, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGreen, bold = true})
        firebackLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5, ccp(0, 50)), CCCallFunc:create(function (...)
            firebackLb:removeFromParentAndCleanup(true)
            firebackLb = nil
        end)))
        self.parent:toNextFire()
    end
end

--回血
function MainTank:recoverHp(addhp, curhp)
    local hpaSp = CCSprite:createWithSpriteFrameName("crazytank_hpa_e1.png")
    hpaSp:setPosition(getCenterPoint(self.container))
    self.container:addChild(hpaSp)
    local hpaarr = CCArray:create()
    for kk = 1, 10 do
        hpaarr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("crazytank_hpa_e%d.png", kk)))
    end
    local hpaAnim = CCAnimation:createWithSpriteFrames(hpaarr)
    hpaAnim:setDelayPerUnit(0.12)
    hpaSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(hpaAnim), CCCallFunc:create(function (...)
        hpaSp:removeFromParentAndCleanup(true)
        hpaSp = nil
    end)))    

    local recoverHpLb = G_addBMLb(self.container, getCenterPoint(self.container), string.format("+%d", addhp), G_FontSrc, 30, {anchorCcp = Anchor.MiddleCenter})
    recoverHpLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5, ccp(0, 50)), CCCallFunc:create(function (...)
        recoverHpLb:removeFromParentAndCleanup(true)
        recoverHpLb = nil
    end)))

    self.hp = curhp
    self:updateHp()
end

function MainTank:updateHp()
    self.hpbar:setPercentage(self.hp / self.maxhp * 100)
end

--被眩晕
function MainTank:beDazed()
    self:relieveDaze()
    self.dazeEffectSp = G_addSp(self.container, getCenterPoint(self.container), "crazytank_dizz1.png", {anchorCcp = Anchor.MiddleCenter})
    G_setBlendFunc(silentSp, GL_SRC_ALPHA, GL_ONE)
    G_playFrame(self.dazeEffectSp, {frmn = 13, perdelay = 1 / 10, frname = "crazytank_dizz", forever = {0}})
end

--解除击晕
function MainTank:relieveDaze()
    if self.dazeEffectSp and tolua.cast(self.dazeEffectSp, "CCLabelTTF") then
        self.dazeEffectSp:stopAllActions()
        self.dazeEffectSp:removeFromParentAndCleanup(true)
        self.dazeEffectSp = nil
    end
end

--被暴击
function MainTank:beCriticallyHit(dmg)
    local critMarkSp = G_addSp(self.container, ccp(0, 0), "IconGold.png", {anchorCcp = Anchor.MiddleLeft})
    local dmgLb = G_addBMLb(self.container, getCenterPoint(self.container), string.format("-%d", dmg), G_FontSrc, 30, {anchorCcp = Anchor.MiddleCenter})
    local totalW = G_getW(critMarkSp) + G_getW(dmgLb)

    G_setP(critMarkSp, ccp(G_getW(self.container) * 0.5 - totalW * 0.5, G_getH(self.container) * 0.5))
    G_setP(dmgLb, ccp(G_getPx(critMarkSp) + G_getW(critMarkSp), G_getPy(critMarkSp)))

    critMarkSp:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5, ccp(0, 50)), CCCallFunc:create(function (...)
        critMarkSp:removeFromParentAndCleanup(true)
        critMarkSp = nil
    end)))

    dmgLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5, ccp(0, 50)), CCCallFunc:create(function (...)
        dmgLb:removeFromParentAndCleanup(true)
        dmgLb = nil
    end)))
end

--自身触发闪避
function MainTank:onTriggerEvade()
    local evadeSp = G_addSp(self.container, getCenterPoint(self.container), "MISS.png", {anchorCcp = Anchor.MiddleCenter})

    local fadeArr = CCArray:create()
    fadeArr:addObject(CCMoveBy:create(0.5, ccp(0, 60)))
    fadeArr:addObject(CCFadeTo:create(0.5, 0))
    local spawn = CCSpawn:create(fadeArr)

    local arr = CCArray:create()
    arr:addObject(spawn)
    arr:addObject(CCCallFunc:create(function ( ... )
        evadeSp:removeFromParentAndCleanup(true)
        evadeSp = nil

        self.parent:toNextFire()
    end))
    evadeSp:runAction(CCSequence:create(arr))
end

--自身触发吸血
function MainTank:onTriggerSuckblood(suckhp)
    local suckbloodLb = G_addLb(self.container, ccp(G_getW(self.container) * 0.5, G_getH(self.container) * 0.5), "吸血"..suckhp, 35, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGreen, bold = true})
    suckbloodLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5, ccp(0, 50)), CCCallFunc:create(function (...)
        suckbloodLb:removeFromParentAndCleanup(true)
        suckbloodLb = nil
    end)))
end

function MainTank:tick()
    
end

--行进动作
function tank:doApproach()
    if self.tankWithBulletAnim[self.tankId] == nil then
        local curTankPos = ccp(self.container:getPosition())
        local aimPos
        if self.area == 1 then --右方
            aimPos = ccp(curTankPos.x + 3, curTankPos.y + 1.5)
        else
            aimPos = ccp(curTankPos.x - 3, curTankPos.y - 1.5)
        end
        self.container:setPosition(aimPos)
    end
end

function MainTank:fastTick(dt)
    if self.isApproaching then
        self.fastTickIndex = self.fastTickIndex + 1
        self.isApproaching = false
        self:doApproach()
    end
end

return MainTank
