local lhljBoxTank = class("lhljBoxTank")

local TankCtrl = G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljTankCtrl")
G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljBoxBattleCfg")
local battleScene = G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljBoxBattleScene")

local speed = 1/1.8
-- speed = 1
function lhljBoxTank:ctor(tankId, hp, area, stationId, battleType, role)
    self.tankId = tankId
    self.hp = tonumber(hp)
    self.maxhp = tonumber(hp)
    self.area = tonumber(area)
    self.stationId = tonumber(stationId)
    self.battleType = tonumber(battleType)
    self.isDied = false
    self.role = role --1：主坦克，2：副坦克（宠物）
    self.debuffDataTb = {} --受击方挂载的debuff列表
    self.buffTextNum = -1
    self.specialFireDelay = 0.95--反击和激战开火的延迟 会受到speed影响
    self.tankCfg = acLhljBoxVoApi:getTroopsCfgById(self.tankId)
    self.tType = self.tankCfg.tType
    self.isAirMove = false      --航母的飞机一打多 也只飞一次动画
    self.isHDL = false          --boos 海德拉
    self:init()
end

function lhljBoxTank:init()
    self.proAniTime = 0.4--进度条变动动画 总时间
    self.proBarFixNum1 = 0--进度条变动动画 进度条需要变更的总值，正数代表进度条值增加
    self.proBarFixNum2 = 0--进度条变动动画 进度条已经变更的值
    self.proBarFixNum3 = 0--进度条变动动画 进度条变更目标的值
    self.isAirMove = false 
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
    local timg = string.format("ac_lhlj_battle_ship_%s_%d.png", self.tankId, self.area, 1)
    if self.area == 2 and self.battleType == 3  then    --海德拉
        self.isHDL = true
        timg = "ac_lhlj_t99999_1.png"
        scale = lhljBoxBattleCfg.hdlCfg.scale
    end

    --水波纹
    local sbwCfg = lhljBoxBattleCfg.sbwCfg[self.area]
    if self.tType == 8 then     --航母无需缩放
        sbwCfg = lhljBoxBattleCfg.sbwHMCfg[self.area]
    end
    if self.isHDL then
        sbwCfg = lhljBoxBattleCfg.hdlCfg.sbwCfg
    end
    local sbw = G_addOneEff(self.TankRootNode,sbwCfg.pos, 10, "ac_lhlj_battle_eff_sbw_", {scaleX = sbwCfg.scx,scaleY = sbwCfg.scy,rotation = sbwCfg.rota or 0,callBack = nil,delay = 0.15,isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA}})
    
    self.MainSp = G_addSp(self.TankRootNode, getCenterPoint(self.TankRootNode), timg, {anchorCcp = Anchor.MiddleCenter, scale = scale, zorder = bzorder})

    --血量
    local hpBg = self.area == 1 and "ac_lhlj_battle_wf_pbg.png" or "ac_lhlj_battle_df_pbg.png"
    self.hpNode = G_addNode(self.container,ccp(-12,40),{size = CCSize(115,30), anchorCcp = ccp(0.5,0.5)})
    local hpFl = G_addSp(self.hpNode,ccp(51,19), hpBg, {anchorCcp = Anchor.MiddleCenter})
    self.ship_num = G_addLb(self.hpNode, ccp(13, 19.5),"777", 16,{anchorCcp = ccp(0, 0.5)})

    local hpBar = self.area == 1 and "ac_lhlj_battle_wf_pro2.png" or "ac_lhlj_battle_df_pro2.png"
    local hpBarBg = self.area == 1 and "ac_lhlj_battle_wf_pro1.png" or "ac_lhlj_battle_df_pro1.png"

    self.HPBg = G_addSp(self.hpNode,ccp(57,5.5), hpBarBg, {anchorCcp = Anchor.MiddleCenter})
    self.HPBar = AddProgramTimer(self.HPBg, ccp(G_getW(self.HPBg) / 2, G_getH(self.HPBg) / 2), 9, 74751,"", nil, hpBar, nil, nil, nil, nil, nil, 18)

    if self.isHDL then
        self.hpNode:setPosition(lhljBoxBattleCfg.hdlCfg.hpPos)
    end

    self:updateHP()
    self.battleMap:addChild(self.container, lhljBoxBattleCfg.zorder[self.area][self.stationId])
end

--攻击 atkstr 本次攻击的数据串
function lhljBoxTank:fire(attacker_firedata, defender_firedataList)
    self.isAirMove = false
    local this = self
    local max = SizeOfTable(defender_firedataList)
    for k, v in pairs(defender_firedataList) do
        local defenderTank = TankCtrl:getInstance():getTank(v.defender_area, v.defender_pos)
        local able = k == max
        local dtime = 0.2
        local isHM = false
        if self.tankCfg.tType == 8 then
            isHM = true
            dtime = 0.08
        end
        local battleMap = battleScene:getInstance():getBattleMap()
        G_DelayTime(battleMap,function() 
            if k == 1 and (not isHM) then   --航母没有后坐力
                this:showShock(true)
            end
            this:doFire(defenderTank, function (...)
                this:onFireEndCallback(attacker_firedata, v,able)
            end,v,able)
        end,k * dtime - dtime)
    end
end

function lhljBoxTank:showHeroTalk(attacker_firedata, defender_firedata, callback)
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

function lhljBoxTank:doFire(defenderTank, doFireEndCallback,defender_firedata,lastAttack)
    if self.isDied then
        do return end
    end
    local tType = self.tankCfg.tType
    local quality = self.tankCfg.quality

    local effback = function(able)
        if able then  --如果是航母攻击
            if self.airSpMoveLayer then
                self.airSpMoveLayer:removeFromParentAndCleanup(true)
                self.airSpMoveLayer = nil
            end
        end
        if doFireEndCallback and type(doFireEndCallback) == "function" then
            doFireEndCallback()
        end
    end

    local effCfg = {
        --护卫舰
        [4] = {audio = audioLhljBoxCfg.hwj ,img = "ac_lhlj_battle_eff_ddc_",maxNum = 9,maxHeight = 600,anchorCcp = ccp(0,0)},
        --潜艇
        [2] = {audio = audioLhljBoxCfg.qt ,img = "ac_lhlj_battle_eff_attack2_",maxNum = 8,maxHeight = 800,anchorCcp = ccp(0,0.5),childNum = 1},
        --战列舰
        [1] = {audio = audioLhljBoxCfg.zlj ,img = "ac_lhlj_battle_eff_attack3_",maxNum = 5,maxHeight = 610,anchorCcp = ccp(0,0.5)},
        --航母
        [8] = {audio = audioLhljBoxCfg.qt ,img = "ac_lhlj_battle_eff_air_",maxNum = 10,anchorCcp = ccp(0.5,0.5)},
    }

    local cfg = effCfg[self.tankCfg.tType]
    -- cfg = effCfg[8]
    local battleMap = battleScene:getInstance():getBattleMap()
    if self.tankCfg.tType == 8  then --航母是 飞飞机特效 一打多也只是展示一次动画
        if self.isAirMove then
            G_DelayTime(battleMap,function() 
                effback()
            end,3)
        else
            self.airSpMoveLayer = CCLayer:create()
            self.airSpMoveLayer:setAnchorPoint(ccp(0,0))
            self.airSpMoveLayer:setPosition(0, 0)
            self.battleMap:addChild(self.airSpMoveLayer,40)
         
            local xfjFunc = function (...)
                local moveBack = function (...)
                    local airMovePos = lhljBoxBattleCfg.airMovePos
                    for k, v in ipairs(airMovePos) do
                        local seq
                        local y1 = G_SH - v.pos1.y
                        local y2 = G_SH - v.pos2.y
                        local airSp = G_addSp(self.airSpMoveLayer,ccp(v.pos1.x,y1),"ac_lhlj_battle_eff_air.png",{anchorCcp = ccp(0.5,0.5)})
                        local mvTo = CCMoveTo:create(0.8, ccp(v.pos2.x,y2))
                        if k == 6 then
                            local callFunc = CCCallFunc:create(function (...)
                                effback("air")
                            end)
                            seq = G_getActionSequence({mvTo,callFunc})
                        else
                            seq = G_getActionSequence({mvTo})
                        end
                        airSp:runAction(seq)
                    end
                end
                moveBack() 
                PlayEffect(audioLhljBoxCfg.plane)
            end
            local rota = 0
            local airp = {255,113}
            if self.area == 2 then
                rota = -185
                airp = {28,40}
                self.airSpMoveLayer:setRotation(180)
                self.airSpMoveLayer:setPosition(G_SW,G_SH)
            end
            G_addOneEff(self.MainSp,ccp(airp[1],G_getH(self.MainSp) - airp[2]), cfg.maxNum, cfg.img, {rotation = rota,callBack = xfjFunc,delay = 0.2, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = cfg.childNum or 30})
            self.isAirMove = true
        end
        return 
    end

    local curTankPos = ccp(G_getPx(self.container), G_getPy(self.container))
    local pos2 = ccp(G_getPx(defenderTank.container), G_getPy(defenderTank.container))

    if defender_firedata and defender_firedata.isEvade then --闪避
        pos2 = ccp(pos2.x + 35, pos2.y  + 35)
    end

    if self.isHDL then
        pos2 = ccp(pos2.x - 100, pos2.y  - 40)
    end

    local disNum=G_getDistance(curTankPos.x, curTankPos.y, pos2.x, pos2.y)
    local scaleY = disNum / cfg.maxHeight
    local angleDegrees = G_getAngle(nil,curTankPos,pos2)

    local scale = 1
    local scaleY = scaleY
    local effImg = cfg.img
    local maxNum = cfg.maxNum
    local anchorCcp = cfg.anchorCcp
    local anchorCcpArr = {ccp(40 / 750,0.5),ccp(35 / 540,0.5),ccp(20 / 440,0.5),ccp(35/ 350,0.5)}
    local blendInfo = {GL_SRC_ALPHA, GL_ONE}
    if  tType == 4 and quality >= 4 then
        local nCfg
        maxNum = 10
        scaleY = nil
        nCfg = lhljBoxBattleCfg.zljdd[self.stationId][defenderTank.stationId]
        if self.battleType == 3 then
            nCfg = lhljBoxBattleCfg.hdldd[self.stationId]
        end
        effImg = "ac_lhlj_battle_eff_dd" .. nCfg.dd .. "_"
        scale = nCfg.scale
        anchorCcp = anchorCcpArr[nCfg.dd]
        blendInfo =  {GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA}
        curTankPos = ccp(curTankPos.x+ 18, curTankPos.y+ 18)
    end

    if cfg then
        PlayEffect(cfg.audio)
        G_addOneEff(self.battleMap,curTankPos, maxNum, effImg, {scale = scale,callBack = effback,scaleX = scaleY,rotation = angleDegrees,anchorCcp = anchorCcp,delay = 0.1, isOne = true, isblend = true, blendInfo = blendInfo, childNum = cfg.childNum or 30})
    end
end

--后坐力
function lhljBoxTank:showShock(isFire)
    if tolua and tolua.isnull and tolua.isnull(self.container) then
        return 
    end
    if not self or not self.container then
        print("Error: Invalid self or self.container")
        return
    end

    local curTankPos = ccp(self.container:getPosition())
    local aimPos
    if self.area == 2 then --右方
        aimPos = ccp(curTankPos.x + 5, curTankPos.y + 5)
    else
        aimPos = ccp(curTankPos.x - 5, curTankPos.y - 5)
    end
    local ft = 1 
    local arr = CCArray:create()
    arr:addObject(CCMoveTo:create(0.15, aimPos))
    arr:addObject(CCMoveTo:create(0.15, curTankPos))
    self.container:runAction(CCSequence:create(arr))

    local pos = {ccp(40,10),ccp(-53,-40)}
    local tType = self.tankCfg.tType
    if isFire and tType ~= 2 and tType ~= 8 then --潜艇航母不要黑烟特效
        local kh = G_addOneEff(self.TankRootNode,pos[self.area],20, "newFire1_", {childNum = 31,rotation = -23,delay = 0.05, isOne = true, isblend = false, blendInfo = {GL_SRC_ALPHA, GL_ONE}})
        kh:setFlipX(true)
    end 
end

function lhljBoxTank:BombShow(tid,role,bznode,bzpos,speed,beAttTankData)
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
    local hiteffectSp = G_addSp(bznode, ccp(bzpos.x + addPosx,bzpos.y + addPosy), hitSpStr, {anchorCcp = Anchor.MiddleCenter,rotate = beAttEffRotataion,scale = effScale})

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

function lhljBoxTank:beAttSound(tid,role)
    if lhljBoxBattleCfg.tankCfg.huojiancheFireAudioCfg[tid] then
        if role == 1 then
            PlayEffect(audioCrazypetCfg.huojianche_beAtt_role1)
        else
            PlayEffect(audioCrazypetCfg.huojianche_beAtt_role2)
        end
    else
        if role == 1 then
            PlayEffect(audioCrazypetCfg.tank_beAtt_role1)
        else
            PlayEffect(audioCrazypetCfg.tank_beAtt_role2)
        end
    end
end

function lhljBoxTank:onFireEndCallback(attacker_firedata, defender_firedata,lastAttack)
   
    local defenderTank = TankCtrl:getInstance():getTank(defender_firedata.defender_area, defender_firedata.defender_pos)
    if defenderTank then
        defenderTank:beAttacked(defender_firedata, attacker_firedata,lastAttack)
    end
end

--被攻击
function lhljBoxTank:beAttacked(defender_firedata, attacker_firedata,lastAttack)
    local isAttackerDoubleHit = attacker_firedata.isDoubleHit
    if defender_firedata.curhp and defender_firedata.dmg and defender_firedata.dmg > 0 then
        self.hp = defender_firedata.curhp
        self:updateHP()
    end

    local pos = getCenterPoint(self.container)

    local img = "ac_lhlj_battle_eff_mz1_"
    if defender_firedata.isEvade then --闪避
        self:onTriggerEvade()
        img = "ac_lhlj_battle_eff_miss_"
        pos = ccp(pos.x + 65, pos.y + 30)
        if self.isHDL then
            pos = ccp(pos.x + 65, pos.y + 46)
        end
        PlayEffect(audioLhljBoxCfg.miss)
    else
        PlayEffect(audioLhljBoxCfg.story_bomb)
    end
    --被击中效果
    G_addOneEff(self.container,pos, 10, img, {delay = 0.1, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA}, childNum = 5})
   
    if not defender_firedata.isEvade then --闪避
        G_addOneEff(self.container,getCenterPoint(self.container), 20, "ac_lhlj_battle_eff_bjz_", {delay = 0.1, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA}, childNum = 5})
    end
    
    if self.tankCfg.tType ~= 8 then
        self:showShock()
    end

    -- if self.isHDL then  --测试boss死亡烟雾
    --     self:playDieAnim()
    -- end 
   
    -- if defender_firedata.isDazed then --被击晕
    --     self:beDazed()
    -- end
    if defender_firedata.isCrit then --被暴击
        self:beCriticallyHit(defender_firedata.dmg)  
    elseif defender_firedata.isBlock then --格挡
        self:beCriticallyBlock(defender_firedata.dmg)   
    elseif not defender_firedata.isEvade then   
        local dmgLb = G_addBMLb(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container) + G_getH(self.container) * 0.5 + ((self.area == 1) and 15 or 5)), string.format("-%d", defender_firedata.dmg), G_LhljBattleRedFontSrc, 32, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
        dmgLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(1 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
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
        local t = 1.5
        if self.isHDL and self.isDied then
            t = 4.5
        end
        if lastAttack then   --最后一个目标攻击完 进入下一回合
            self.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(t * speed), CCCallFunc:create(function (...)
                battleScene:getInstance():toNextFire()
            end)))
        end
    end

    self:refreshTankDebuffs()
end

function lhljBoxTank:getBoxNum()
    return #self.boxTb
end

function lhljBoxTank:recycleBox()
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

function lhljBoxTank:playBoxAni(i)
    local tid = string.format("t%d", self.tankId)
    if lhljBoxBattleCfg.tankCfg.isBossType[tid] and self.battleType == 4 then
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

function lhljBoxTank:playProBarAni(dt)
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

function lhljBoxTank:endProAni()
    if self.proBarFixNum1 ~= 0 then
        self.proBarFixNum1 = 0
        self.proBarFixNum2 = 0
        self.HPBar:setPercentage(self.proBarFixNum3)
    end
end

function lhljBoxTank:shakeBox()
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

function lhljBoxTank:updateHP(hp)
    if self.isDied then
        do return end
    end
    if hp then
        self.hp = hp
    end
    self.ship_num:setString(self.hp) 
    -- if self.battleType == 4 then
    --     self:endProAni()
    --     local tid = string.format("t%d", self.tankId)
    --     if lhljBoxBattleCfg.tankCfg.isBossType[tid] and self.battleType == 4 then
    --         local crazyBossCfg = crazytankVoApi:getBossCfg()
    --         local curNum, maxNum, lastNum, curBoxNum = (self.maxhp - self.hp), crazyBossCfg.dmgreward[#crazyBossCfg.dmgreward].value, 0, 0
    --         local proBarPer, proBarText
    --         local vo = crazytankVoApi:getActiveVo()
    --         local needShowNum = (vo.bossData[3] or 0) - crazytankVoApi:getNewBoxNum()
    --         for k, v in pairs(crazyBossCfg.dmgreward) do
    --             if k > needShowNum then
    --                 if v.value > curNum then
    --                     maxNum = v.value
    --                     break
    --                 else
    --                     lastNum = v.value
    --                     curBoxNum = k
    --                 end
    --             end
    --         end
    --         local addBoxNum = 0

    --         if curBoxNum > #self.boxTb then
    --             for i = (#self.boxTb + 1), curBoxNum, 1 do
    --                 self:playBoxAni(i)
    --                 addBoxNum = addBoxNum + 1
    --             end
    --         end
    --         if addBoxNum > 0 then
    --             self:shakeBox()
    --             self.container:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.8), CCCallFunc:create(function (...)
    --                 self:recycleBox()
    --             end)))
    --         end
    --         self.boxNumLb:setString(curBoxNum)
    --         self.proBarFixNum1 = addBoxNum * 100 + ((curNum - lastNum) / (maxNum - lastNum) * 100) - (self.HPBar:getPercentage() or 0)
    --         self.proBarFixNum3 = ((curNum - lastNum) / (maxNum - lastNum) * 100)
    --         -- self.HPBar:setPercentage((curNum - lastNum) / (maxNum - lastNum) * 100)
    --         if tolua.cast(self.HPBar:getChildByTag(74751), "CCLabelTTF") then
    --             tolua.cast(self.HPBar:getChildByTag(74751), "CCLabelTTF"):setString(FormatNumber(curNum) .. "/"..FormatNumber(maxNum))
    --         end
    --     else
    --         self.proBarFixNum1 = (self.hp / self.maxhp * 100) - (self.HPBar:getPercentage() or 0)
    --         self.proBarFixNum3 = (self.hp / self.maxhp * 100)
    --         -- self.HPBar:setPercentage(self.hp / self.maxhp * 100)
    --         if self.hp <= 0 then
    --             self:onDied()
    --             self.isDied = true
    --         end
    --     end
    -- else
        self.HPBar:setPercentage(self.hp / self.maxhp * 100)
        if self.hp <= 0 then
            self:onDied()
            self.isDied = true
        end
    -- end
end

--回血
function lhljBoxTank:recoverHP(addhp, curhp)
    PlayEffect(audioCrazypetCfg.backBlood)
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
function lhljBoxTank:beDazed()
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
    self.dazeSp = G_addSp(self.container, ccp(dizzPosX, dizzPosY), "crazytank_dizz1.png", {anchorCcp = Anchor.MiddleCenter, zorder = 5, scaleY = 0.85})
    G_setBlendFunc(self.dazeSp, GL_SRC_ALPHA, GL_ONE)
    G_playFrame(self.dazeSp, {frmn = 7, perdelay = 1 / 10 * speed, frname = "crazytank_dizz", forever = {0}})
    self:showBuffAnimEffect("YH")
end

--解除击晕
function lhljBoxTank:relieveDaze()
    if self.dazeSp and tolua.cast(self.dazeSp, "CCSprite") then
        self.dazeSp = tolua.cast(self.dazeSp, "CCSprite")
        self.dazeSp:stopAllActions()
        self.dazeSp:removeFromParentAndCleanup(true)
        self.dazeSp = nil
    end
end

--被暴击
function lhljBoxTank:beCriticallyHit(dmg)
    -- self:showBuffAnimEffect("BJ")
    local x = self:getPosByOffsetX()
    local dmgLb = G_addBMLb(self.battleMap, ccp(x, G_getPy(self.container) + G_getH(self.container) * 0.5 + ((self.area == 1) and 15 or 5)), string.format("-%d", dmg), G_LhljBattleDmgFontSrc, 32, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
    dmgLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(1 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
        dmgLb:removeFromParentAndCleanup(true)
        dmgLb = nil
    end)))
    dmgLb:setScale(self.BMSize)

    local picName = "ac_lhlj_buffText_BJ_"..G_getLS("C","F")..".png"
    local spMark = G_addSp(self.battleMap, ccp(dmgLb:getPositionX() - G_getW(dmgLb)/2 + 10, dmgLb:getPositionY()), picName, {anchorCcp = ccp(1,0.5),scale = 1,zorder = 30})
    spMark:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(1 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
        spMark:removeFromParentAndCleanup(true)
        spMark = nil
    end)))
end

--格挡
function lhljBoxTank:beCriticallyBlock(dmg)
    -- self:showBuffAnimEffect("GD")
    local x = self:getPosByOffsetX()
    local dmgLb = G_addBMLb(self.battleMap, ccp(x, G_getPy(self.container) + G_getH(self.container) * 0.5 + ((self.area == 1) and 15 or 5)), string.format("-%d", dmg), G_LhljBattleBlockFontSrc, 32, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
    dmgLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(1 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
        dmgLb:removeFromParentAndCleanup(true)
        dmgLb = nil
    end)))
    dmgLb:setScale(self.BMSize)
    local picName = "ac_lhlj_buffText_GD_"..G_getLS("C","F")..".png"
    local spMark = G_addSp(self.battleMap, ccp(dmgLb:getPositionX() - G_getW(dmgLb)/2 + 10, dmgLb:getPositionY()), picName, {anchorCcp = ccp(1,0.5),scale = 1,zorder = 30})
    spMark:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(1 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
        spMark:removeFromParentAndCleanup(true)
        spMark = nil
    end)))
end

function lhljBoxTank:getPosByOffsetX()
    local x = G_getPx(self.container)
    if self.area == 1 then --我方
        if self.stationId == 1 or self.stationId == 4 then
            x = x + 40
        end   
    end
    return x
end

--自身触发闪避
function lhljBoxTank:onTriggerEvade(evadeEndCallback)
    -- local evadeSp = G_addSp(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container)), "MISS.png", {anchorCcp = Anchor.MiddleCenter, zorder = 30})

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

    self:showBuffAnimEffect("SB")
end

--自身触发吸血
function lhljBoxTank:onTriggerSuckblood(suckhp, curhp)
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

function lhljBoxTank:onDied()
    PlayEffect(audioLhljBoxCfg.tankDestroy)
    self.TankRootNode:stopAllActions()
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

    -- local scale = 0.47

    -- local tid = string.format("t%d", self.tankId)

    -- if lhljBoxBattleCfg.tankCfg.isPaoTaiFire[tid] then
    --     local ShadowSp = G_addSp(self.container, getCenterPoint(self.container), string.format("CTB_Tk%d_Area%d_SD.png", self.tankId, self.area), {anchorCcp = Anchor.MiddleCenter, scale = scale})
    -- end
    self:playDieAnim()
    -- local DieMainSp = G_addSp(self.container, getCenterPoint(self.container), string.format("CTB_Tk%d_Area%d_Die.png", self.tankId, self.area), {anchorCcp = Anchor.MiddleCenter, scale = scale})
end

function lhljBoxTank:refreshTankDebuffData(debuff)
    for k, v in pairs(self.debuffDataTb) do
        --连续触发debuff的话，直接覆盖
        if v[1] == debuff[1] then
            self.debuffDataTb[k] = debuff
            do return end
        end
    end
    table.insert(self.debuffDataTb, debuff)
end

function lhljBoxTank:refreshTankDebuffs()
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
                    local debuffIconSp = G_addSp(self.debuffContainer, ccp((k - 1) * 19, 8), debuffPic, {anchorCcp = ccp(0, 1)})
                    local debuffRoundLb = G_addLb(debuffIconSp, ccp(0, 0),roundStr, 16,{anchorCcp = ccp(0.5, 0.5), fColor = G_ColorGreen})
                    G_setP(debuffRoundLb, ccp(G_getW(debuffIconSp) - G_getW(debuffRoundLb) * 0.5, G_getH(debuffRoundLb) * 0.5))
                    G_addStroke(debuffIconSp, debuffRoundLb, roundStr, 16) --加描边
                end

                if debuffFrameName and (not self.zrDebuffAnimSp or not tolua.cast(self.zrDebuffAnimSp, "CCSprite")) then
                    self.zrDebuffAnimSp = G_addSp(self.container, getCenterPoint(self.container), string.format("%s%d.png", debuffFrameName, 1), {anchorCcp = ccp(0.5, 0.5)})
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

function lhljBoxTank:showDiffHpAnim(diffHp, isRecovery, isRebound)
    local hpStr, fontSrc = "", G_FontSrc
    if isRecovery then
        hpStr = string.format("+%d", diffHp)
        fontSrc = G_CrazyBattleGreenFontSrc
    else
        hpStr = string.format("-%d", diffHp)
        fontSrc = G_LhljBattleRedFontSrc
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
        local spMark = G_addSp(self.battleMap, ccp(hpLb:getPositionX() - G_getW(hpLb)/2, hpLb:getPositionY()), "crazytank_ReboundMark.png", {anchorCcp = ccp(1,0.5),scale = 1,childNum = 2})
        spMark:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5 * speed, ccp(0, 50)), CCCallFunc:create(function (...)
            spMark:removeFromParentAndCleanup(true)
            spMark = nil
        end)))
        spMark:setScale(self.BMSize)
    end
end

function lhljBoxTank:tick()

end

--行进动作
function lhljBoxTank:doMarch()
    local mh = G_getH(self.battleMap)
    local march = lhljBoxBattleCfg.tankPos[self.area][self.stationId]
    if self.isHDL  then    --海德拉
        march = lhljBoxBattleCfg.hdlCfg
    end
    if self.area == 1 then
        self.container:setPosition(ccp(march.pos.x - 120,mh - march.pos.y + 75))
    else
        self.container:setPosition(ccp(march.pos.x + 120,mh - march.pos.y - 75))
    end
    
    local function inEnd()
        G_DelayTime(self.TankRootNode,function() 
            self:shipJump()
        end,self.stationId * 0.15 - 0.15)
    end
    local inMvTo = CCMoveTo:create(1.5,ccp(march.pos.x,mh - march.pos.y))
    local ffunc = CCCallFuncN:create(inEnd)
    local fseq = CCSequence:createWithTwoActions(inMvTo, ffunc)
    self.container:runAction(fseq)

    if true then
        return
    end

    local march = lhljBoxBattleCfg.tankMarch[self.area][self.stationId]
    local needEXTTime = 0
    if self.battleType == 4 then
        march = lhljBoxBattleCfg.tankMarch[3][self.area][self.stationId]
        needEXTTime = 0
    end
    local tid = string.format("t%d", self.tankId)
    local fb = 3
    local ft = 1 / 30 * speed
    local arr = CCArray:create()
    if lhljBoxBattleCfg.tankCfg.isBossType[tid] and self.bossAni then
        arr:addObject(CCCallFunc:create(function (...)
            self.bossAni:setOpacity(255)
            self.MainSp:setOpacity(0)
        end))
    end
    arr:addObject(CCMoveTo:create((21 + needEXTTime) * ft, march[2]))
    arr:addObject(CCMoveTo:create((3 + needEXTTime) * ft, march[3]))
    if lhljBoxBattleCfg.tankCfg.isBossType[tid] and self.bossAni then
        arr:addObject(CCCallFunc:create(function (...)
            self.bossAni:setOpacity(0)
            self.MainSp:setOpacity(255)
        end))
    end
    arr:addObject(CCDelayTime:create(1 * ft))
    arr:addObject(CCCallFunc:create(function (...)
        self:doSeek() --坦克进场后开始执行炮头巡逻动作
    end))
    PlayEffect(audioCrazypetCfg.battleComeOn)
    self.container:runAction(CCSequence:create(arr))
end

--巡逻状态
function lhljBoxTank:doSeek()
    if self.isDied then
        do return end
    end

    local tid = string.format("t%d", self.tankId)

    if lhljBoxBattleCfg.tankCfg.isPaoTaiFire[tid] then
        self:stopSeek()

        self.seeking = true

        local frameCount = lhljBoxBattleCfg.tankCfg.paoTaiStartFrame[tid][2] --炮头和炮管序列帧12帧

        for k = self.curFireFrameIndex, frameCount do
            table.insert(self.seekFrameOrder, k)
        end

        for k = frameCount - 1, 1, -1 do
            table.insert(self.seekFrameOrder, k)
        end

        if self.curFireFrameIndex > 2 then
            for k = 2, self.curFireFrameIndex - 1 do
                table.insert(self.seekFrameOrder, k)
            end
        end

        if self.seekFrameOrder and next(self.seekFrameOrder) then
            self.seekPerFrameDuration = 0.35 * speed
            self.seekFrameCount = #self.seekFrameOrder
            self.singleSeekDuration = self.seekFrameCount * self.seekPerFrameDuration
            self.seekNextFrameIndex = 0
            self.seekLoops = 40
            self.seekExecutedLoops = 0
            self.seekSplitTimes = {}

            self.PTSeekFrameArr = CCArray:create()
            self.PGSeekFrameArr = CCArray:create()

            local accumUnitsOfTime = 0
            local newUnitOfTimeValue = self.singleSeekDuration / self.seekFrameCount

            for k, v in pairs(self.seekFrameOrder) do
                self.PTSeekFrameArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_Area%d_PT%d.png", self.tankId, self.area, v)))
                self.PGSeekFrameArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_Area%d_PG%d_Fire1.png", self.tankId, self.area, v)))

                local value = (accumUnitsOfTime * newUnitOfTimeValue) / self.singleSeekDuration
                accumUnitsOfTime = accumUnitsOfTime + 1
                table.insert(self.seekSplitTimes, value)
            end
            self.PTSeekFrameArr:retain()
            self.PGSeekFrameArr:retain()
        end
    end
end

function lhljBoxTank:stopSeek()
    -- local tid = string.format("t%d", self.tankId)
    -- if lhljBoxBattleCfg.tankCfg.isPaoTaiFire[tid] then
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

function lhljBoxTank:fastTick(dt)
    -- if self.seeking then
    --     self.seekTotalTime = (self.seekTotalTime or 0) + dt
    --     self:seekUpdate(math.max(0, math.min(1, self.seekTotalTime / math.max(self.singleSeekDuration * self.seekLoops, 1.192092896e-07))))
    -- end
    if self.battleType == 4 then
        self:playProBarAni(dt)
    end
end

function lhljBoxTank:seekUpdate(t)
    -- if self.isDied then
    --     do return end
    -- end
    -- if (not self.PTSeekFrameArr) or (not self.PGSeekFrameArr) then
    --     self:stopSeek()
    --     do return end
    -- end
    -- if (t < 1.0) then
    --     t = t * self.seekLoops
    --     --new loop?  If so, reset frame counter
    --     local loopNumber = math.floor(t)
    --     if (loopNumber > self.seekExecutedLoops) then
    --         self.seekNextFrameIndex = 0
    --         self.seekExecutedLoops = self.seekExecutedLoops + 1
    --     end

    --     --new t for animations
    --     t = math.mod(t, 1.0)
    -- end

    -- for k = self.seekNextFrameIndex, self.seekFrameCount - 1 do
    --     local splitTime = self.seekSplitTimes[k + 1]
    --     if (splitTime <= t) then
    --         local PTDisplayFrame = tolua.cast(self.PTSeekFrameArr:objectAtIndex(k), "CCSpriteFrame")
    --         local PGDisplayFrame = tolua.cast(self.PGSeekFrameArr:objectAtIndex(k), "CCSpriteFrame")
    --         if self.PTSp and tolua.cast(self.PTSp, "CCSprite") and PTDisplayFrame then
    --             self.PTSp:setDisplayFrame(PTDisplayFrame)    
    --         end
    --         if self.PGSp and tolua.cast(self.PGSp, "CCSprite") and PGDisplayFrame then
    --             self.PGSp:setDisplayFrame(PGDisplayFrame)
    --         end
    --         self.seekNextFrameIndex = k + 1
    --     else
    --         do break end
    --     end
    -- end

    -- self.curFireFrameIndex = self.seekFrameOrder[self.seekNextFrameIndex]
end

--BJ暴击 SB 闪避 GD 格挡
function lhljBoxTank:showBuffAnimEffect(buffType)
    local showTypeTb = {"SB"}
    if table.contains(showTypeTb,buffType) then
        self.buffTextNum = self.buffTextNum + 1

        local picName = "ac_lhlj_buffText_"..buffType.."_"..G_getLS("C","F")..".png"
        local buffTextSp = G_addSp(self.battleMap, ccp(G_getPx(self.container), G_getPy(self.container)+50-self.buffTextNum*5), picName, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
        buffTextSp:setScale(0.2)
        buffTextSp:setOpacity(0)
        
        local delayp1 = CCDelayTime:create(0.4 * self.buffTextNum)
        local spwanp1 = CCSpawn:createWithTwoActions(CCScaleTo:create(1*speed, 1),CCFadeTo:create(1*speed, 255))
        local delayp2 = CCDelayTime:create(1*speed)
        local spwanp2 = CCSpawn:createWithTwoActions(CCScaleTo:create(1*speed, 0.4),CCFadeTo:create(1*speed, 0))
        local spwanp3 = CCSpawn:createWithTwoActions(spwanp2,CCEaseSineInOut:create(CCMoveBy:create(1*speed,ccp(0,50))))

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
    -- local buffIconSp = G_addSp(self.container, getCenterPoint(self.container), string.format("CTB_Buff_Icon_%s.png", buffType), {anchorCcp = Anchor.MiddleCenter, scale = 0.5})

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
function lhljBoxTank:getBallisticAngle(p1, p2)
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


function lhljBoxTank:playDieAnim(callBack) --播放死亡烟雾动画
    local sp,bombPosTb
    local bombPosTb1 = {
        {{1, ccp(0, 0), 1}, {2, ccp(-1, -11), 1.1}},
        {{2, ccp(44, -26), 0.85}},
        {{2, ccp(-58, -4), 0.85}},
        {{2, ccp(30, -54), 0.6}},
        {{2, ccp(-72, 28), 0.6}},
        {{1, ccp(72, -44), 0.45}}
    }

    local bombPosTbHdl = {
        {{1, ccp(-42, 81), 1}, },
        {{2, ccp(-43, 70),1.1}},
        {{2, ccp(2, 55), 0.85}},
        {{2, ccp(-100,77),0.851}},
        {{2, ccp(-12, 27),0.6}},
        {{2, ccp(-114, 109),0.6}},
        {{1, ccp(30, 37),0.45}},
        {{1, ccp(30, 37),0.45}},
        {{1, ccp(45, 24), 1}},
    }
    bombPosTb = bombPosTb1

    if self.isHDL then
        bombPosTb = bombPosTbHdl
        local sp0= G_addSp(self.container, getCenterPoint(self.container), "ac_lhlj_t99999_1.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.68, zorder = 10})
        sp= G_addSp(self.container, getCenterPoint(self.container), "ac_lhlj_t99999_2.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.68, zorder = 10})
    end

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
                if self.isHDL then
                    -- local sp0= G_addSp(self.container, getCenterPoint(self.container), "ac_lhlj_t99999_1.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.68, zorder = 10})
                    -- local sp= G_addSp(self.container, getCenterPoint(self.container), "ac_lhlj_t99999_2.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.68, zorder = 10})
                    local smokePos = {ccp(130, 305), ccp(326, 188)}
                    for i = 1, 2 do
                        local p1 = CCParticleSystemQuad:create("public/acLhlj/smoke.plist")
                        p1:setPositionType(kCCPositionTypeGrouped)
                        p1:setPosition(smokePos[i])
                        sp:addChild(p1)
                    end
                end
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
            dieSp:setPosition(ccp(j[2].x, j[2].y + 20))
            destoryAc:addChild(dieSp)
        end
    end
    local midP = getCenterPoint(self.container)
    local x,y = self.container:getPosition()
    local posX, posY = x / 2, y / 2--self.container:getPosition()
    destoryAc:setPosition(midP)
    self.container:addChild(destoryAc, 11)
    
    if self.isHDL then
        return 
    end
   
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
        destoryLayer:addChild(mzSp,15)
        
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

function lhljBoxTank:shipJump()
    local moveTo1 = CCMoveBy:create(1, ccp(0,5))
    local moveTo2 = CCMoveBy:create(1, ccp(0,-5))
    local seq = CCSequence:createWithTwoActions(moveTo1, moveTo2)
    self.TankRootNode:runAction(CCRepeatForever:create(seq))
end

return lhljBoxTank
