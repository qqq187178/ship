sioPlayerVo={}
function sioPlayerVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.RATE_SHOOT_SPEED = "shootSpeed" --攻击间隔减少
    self.RATE_ADD_HP = "addHP" --回血量增加
    self.RATE_MOVE_SPEED = "moveSpeed" --移动速度增加
    self.RATE_MAX_HP = "maxHp" --血量上限增加
    self.RATE_DMG = "dmg" --攻击力增加
    self.RATE_BULLET_SPEED = "bulletSpeed" --子弹飞行速度增加
    self.RATE_GET_EXP = "getExp" --航母获得经验增加
    self.RATE_GET_RANGE = "getRange" --道具拾取范围增加
    self.RATE_GET_CRITICAL = "critical" --暴击
    self.RATE_GET_DMG_REDUCE = "dmgReduce" --伤害减免
    self.isDie = true
    return nc
end

function sioPlayerVo:initData(bulletBottomLayer,bulletLayer, cacheTb, bulletLayer_yh)
    self.bulletBottomLayer=bulletBottomLayer
    self.bulletLayer=bulletLayer
    self.bulletLayer_yh = bulletLayer_yh
    self.skillVoTb={} --玩家技能vo列表
    self.skillSXTb={} --技能加的所有属性
    self:getPlayer()
    if cacheTb then
        local skillTb = G_clone(cacheTb.hasSkillIdTb)
        cacheTb.hasSkillIdTb = {}
        self.cacheTb = cacheTb
        for k,v in pairs(skillTb) do
            self:addSkill(v)
        end
        self:refreshSkillRate()
    else
        local cfg=sioFightVoApi:getCfg()
        local playerCfg = cfg.player
        self.cacheTb = {}
        local _,_,tb = zjdmxVoApi:getPlayerInfoTb()
        self.cacheTb.playerInfoTb = tb
        self.cacheTb.scq = cfg.scq --当前武器卡权重
        self.cacheTb.fcq = cfg.fcq --当前辅助卡权重
        self.cacheTb.lxNum = 0 --连续升级次数，得存起来
        self.cacheTb.dr = playerCfg.dr --拾取范围
        self.cacheTb.beHitTime = 0 --碰撞掉血间隔
        self.cacheTb.hasSkillIdTb = {} --玩家拥有的技能id列表
        self.cacheTb.curHp = self.cacheTb.playerInfoTb.life*(1+self.cacheTb.playerInfoTb.hp) --玩家当前血量
        self.cacheTb.lxNum = 0
        local skillFirstId=zjdmxVoApi:getPlayeSkillId()
        self:addSkill(skillFirstId)
        -- self.skillVoTb={skillFirstId} --玩家技能vo列表
    end
    self.isDie = false
    self:refreshShip()

    self.checkHitNum=0
end

function sioPlayerVo:getCacheTb()
    return self.cacheTb
end

function sioPlayerVo:setInfo(key, subKey, value)
    if self.skillSXTb[key]==nil then
        self.skillSXTb[key] = {}
    end
    self.skillSXTb[key][subKey] = value
end

function sioPlayerVo:getAttNum()
    return self:getInfoByFight(self.RATE_DMG, 1)
end

-- 获取战斗里的属性
function sioPlayerVo:getInfoByFight(key, value, skillType)
    local skillValue = 0
    for k,v in pairs(self.skillSXTb[key] or {}) do
        skillValue = skillValue + v
    end
    value = value or 0
    -- print("获取战斗里的属性", key, value, skillType, skillValue)
    if key==self.RATE_SHOOT_SPEED then --攻击间隔减少
        return value*(1-skillValue)
    elseif key==self.RATE_ADD_HP then --回血量增加
        local playerCfg=sioFightVoApi:getCfg().player
        local addNum=self:getInfoByPlayer("fix") or 0
        addNum = addNum + playerCfg.fix
        -- print("add...", self:getMaxHp(), addNum, (1+value), self:getMaxHp()*addNum*(1+value))
        return self:getMaxHp()*addNum*(1+value)
    elseif key==self.RATE_MOVE_SPEED then --移动速度增加
        local playerCfg=sioFightVoApi:getCfg().player
        local playerSpeed=self:getInfoByPlayer("speed")
        return (playerCfg.moveSpeed+playerSpeed)*(1+skillValue)
    elseif key==self.RATE_MAX_HP then --血量上限增加
        local playerLife=self:getInfoByPlayer("life")
        local playerHp=self:getInfoByPlayer("hp")
        return playerLife*(1+playerHp)*(1+skillValue)
    elseif key==self.RATE_DMG then --攻击力增加
        local playerAttack=self:getInfoByPlayer("attack")
        local playerDmg=self:getInfoByPlayer("dmg")
        local attNum = playerAttack*(1+playerDmg)*(1+skillValue)*value
        if skillType~=nil then
            local jcNum = self:getInfoByPlayer("sc"..skillType.."dmg")
            if jcNum then
                attNum = attNum*(1+jcNum)
            end
        end
        -- print("计算攻击力:", playerAttack, playerDmg, skillValue, value, skillType, attNum)
        return attNum
    elseif key==self.RATE_BULLET_SPEED then --子弹飞行速度增加
        return value*(1+skillValue)
    elseif key==self.RATE_GET_EXP then --航母获得经验增加
        return value*(1+skillValue)
    elseif key==self.RATE_GET_RANGE then --道具拾取范围增加
        local playerCfg=sioFightVoApi:getCfg().player
        return playerCfg.dr*(1+skillValue)
    elseif key==self.RATE_GET_CRITICAL then  --暴击
        local criticalNum=self:getInfoByPlayer("critical")
        if math.random()<criticalNum then
            local critDmgNum=self:getInfoByPlayer("critDmg")
            return value*sioFightVoApi:getCfg().baseCritDmg*(1+critDmgNum), true
        end
        return value, false
    elseif key==self.RATE_GET_DMG_REDUCE then --伤害减免
        return self:getInfoByPlayer("dmgReduce")
    end
end

-- 血量回复
function sioPlayerVo:getAddHpRate()
    return self.addHpRate or 0
end

-- 移动速度
function sioPlayerVo:getMoveSpeed()
    return self:getInfoByFight(self.RATE_MOVE_SPEED)
end

-- 获取战斗外玩家的属性
function sioPlayerVo:getInfoByPlayer(key)
    return self.cacheTb.playerInfoTb[key] or 0
end

-- 道具拾取范围增加
function sioPlayerVo:getRangeProp()
    return self:getInfoByFight(self.RATE_GET_RANGE)
end

-- 航母获得经验增加
function sioPlayerVo:getExpAdd(baseNum)
    return self:getInfoByFight(self.RATE_GET_EXP, baseNum)
end

-- 血量上限
function sioPlayerVo:getMaxHp()
    return self:getInfoByFight(self.RATE_MAX_HP)
end

function sioPlayerVo:refreshSkillRate()
    for k,v in pairs(self.skillVoTb) do
        local sType = v.cfg.sType
        local buffRate = v.cfg.buffRate
        if sType==100 then --攻击间隔减少
            self:setInfo(self.RATE_SHOOT_SPEED, "a"..sType, buffRate)
        elseif sType==101 then --回血量增加
            self:setInfo(self.RATE_ADD_HP, "a"..sType, buffRate)
        elseif sType==102 then --移动速度增加
            self:setInfo(self.RATE_MOVE_SPEED, "a"..sType, buffRate)
        elseif sType==103 then --血量上限增加
            self:setInfo(self.RATE_MAX_HP, "a"..sType, buffRate)
        elseif sType==104 then --攻击力增加
            self:setInfo(self.RATE_DMG, "a"..sType, buffRate)
        elseif sType==105 then --子弹飞行速度增加
            self:setInfo(self.RATE_BULLET_SPEED, "a"..sType, buffRate)
        elseif sType==106 then --航母获得经验增加
            self:setInfo(self.RATE_GET_EXP, "a"..sType, buffRate)
        elseif sType==107 then --道具拾取范围增加
            self:setInfo(self.RATE_GET_RANGE, "a"..sType, buffRate)
        end
    end
    for k,v in pairs(self.skillVoTb) do
        if v.updateSkill then
            v:updateSkill()
        end
    end
    self:updateHp(0)
end

function sioPlayerVo:getSkillTb()
    local sVoTb1={}
    local sVoTb2={}
    for k,v in pairs(self.skillVoTb) do
        if v.cfg.sType<100 then
            table.insert(sVoTb1, v)
        else
            table.insert(sVoTb2, v)
        end
    end
    return sVoTb1,sVoTb2
end

-- 获取玩家当前技能列表
function sioPlayerVo:getCurSkillList()
    return self.skillVoTb
end

function sioPlayerVo:addSkill(id)
    local sCfg=sioFightVoApi:getCfg().skillList[id]
    local sVo
    if sCfg.sType==1 then
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill1Vo")
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill1BulletVo")
        sVo=sioSkill1Vo:new(self.bulletLayer_yh, self, id)
    elseif sCfg.sType==2 then
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill1Vo")
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill1BulletVo")
        sVo=sioSkill1Vo:new(self.bulletLayer_yh, self, id)
    elseif sCfg.sType==3 then
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill2Vo")
        sVo=sioSkill2Vo:new(self.bulletLayer, self, id)
    elseif sCfg.sType==4 then
       G_requireLua("game/scene/gamedialog/survivorIo/sioSkill3Vo")
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill3BulletVo")
        sVo=sioSkill3Vo:new(self.bulletLayer, self, id)
    elseif sCfg.sType==5 then
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill4Vo")
        sVo=sioSkill4Vo:new(self.bulletLayer, self, id)
    elseif sCfg.sType==6 then
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill5Vo")
        sVo=sioSkill5Vo:new(self.bulletLayer, self, id)
    elseif sCfg.sType==7 then
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill6Vo")
        sVo=sioSkill6Vo:new(self.bulletBottomLayer, self, id)
    elseif sCfg.sType==8 then
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill7Vo")
        sVo=sioSkill7Vo:new(self.bulletBottomLayer, self, id)
    else
        G_requireLua("game/scene/gamedialog/survivorIo/sioSkill10001Vo")
        sVo=sioSkill10001Vo:new(self, id)
    end
    sVo:init(sCfg)
    table.insert(self.skillVoTb, sVo)
    table.insert(self.cacheTb.hasSkillIdTb, id)
end

function sioPlayerVo:setCenter()
    local mapScale = sioFightVoApi:getMapScale()
    local cfg = sioFightVoApi:getMapVo().mapCfg
    local mw = G_SW/mapScale
    local mh = G_SH/mapScale
    local moveLayer = sioFightVoApi:getMoveLayer()
    moveLayer:setPosition(-cfg.w*0.5+mw*0.5, -cfg.h*0.5+mh*0.5)
    self.x = cfg.w*0.5
    self.y = cfg.h*0.5
    self.playerSp:setPosition(self.x, self.y)

    -- test====
    -- for k,v in pairs(self.testTb or {}) do
    --     v:setPosition(self.x, self.y)
    -- end
    -- if self.testCSp then
    --     self.testCSp:setPosition(self.x, self.y)
    -- end
end

--原地位移
function sioPlayerVo:showShipMove(sp)
    local up=CCMoveBy:create(1,CCPointMake(0,6))
    local down=CCMoveBy:create(1,CCPointMake(0,-6))
    local seq=CCSequence:createWithTwoActions(up,down)
    sp:runAction(CCRepeatForever:create(seq))
end

function sioPlayerVo:getPlayer()
    self.shipEquipPicTb = zjdmxVoApi:getShipPicTb()
    self.rotationNum=0
    self.rIdx = 0
    self.parent=sioFightVoApi:getMonsterLayer2()
    local curImgPic = "zjdmxPlayer0.png"
    local playerSp=G_addSp(self.parent, ccp(G_SW * 0.5, G_SH*0.5), curImgPic, {anchorCcp = ccp(0.5, 0.5), opacity=0})
    self:setPlayerSp(playerSp)
    self.playerImg = G_addSp(playerSp, G_getC(playerSp), curImgPic, {anchorCcp = ccp(0.5, 0.5), childNum=3})
    self.playerEquipSp1 = G_addSp(self.playerImg, G_getC(self.playerImg), curImgPic, {anchorCcp = ccp(0.5, 0.5), childNum=1})
    self.playerEquipSp2 = G_addSp(self.playerImg, G_getC(self.playerImg), curImgPic, {anchorCcp = ccp(0.5, 0.5), childNum=2})
    self.playerEquipSp3 = G_addSp(self.playerImg, G_getC(self.playerImg), curImgPic, {anchorCcp = ccp(0.5, 0.5), childNum=2})
    self.playerEquipSp4 = G_addSp(self.playerImg, G_getC(self.playerImg), curImgPic, {anchorCcp = ccp(0.5, 0.5), childNum=2})
    G_addSp(self.playerImg, ccp(G_getW(self.playerImg)*0.5, G_getH(self.playerSp)-1), "zjdmx_fight_my_proBkg.png", {anchorCcp = ccp(0.5, 0), childNum=2})

    if sioFightVoApi:getIsYouHua()==false then
        self:showShipMove(self.playerImg)
        self.shSp=G_addOneEff(playerSp, G_getC(playerSp), 10, "zjdmx_fight_waterBoss", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5), delay=0.1, chilNum=0})
    end

    self.w = G_getW(self.playerImg)
    self.h = G_getH(self.playerImg)

    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("zjdmx_fight_my_pro.png"));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setPercentage(100);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0,0));
    loadingProgress:setPosition(G_getW(self.playerImg)*0.5-112*0.5, G_getH(self.playerSp))
    self.playerImg:addChild(loadingProgress,5)
    self.hpSp=loadingProgress

    return playerSp
end

-- 设置攻击间隔的进度条
function sioPlayerVo:setAttPro(cdPro)
    -- self.attPro:setScaleX(math.max(0, math.min(cdPro, 1)))
end

function sioPlayerVo:setRotation(rotationNum)
    self.rotationNum=rotationNum
    local newRidx = self:getRidx(self.rotationNum)
    if self.rIdx ~= newRidx then
        self.rIdx = newRidx
        self:refreshShip()
    end
end

function sioPlayerVo:updateHp(addNum)
    if self.isDie == true then
        return
    end
    if addNum==0 then
        return
    end
    self.cacheTb.curHp = self.cacheTb.curHp + addNum
    self.cacheTb.curHp = math.min(self.cacheTb.curHp, self:getMaxHp())
    self.cacheTb.curHp = math.max(self.cacheTb.curHp, 0)
    local proNum = (self.cacheTb.curHp/self:getMaxHp())
    proNum = (proNum>1 and 1) or (proNum<0 and 0) or proNum
    self.hpSp:setPercentage(proNum*100)
    if addNum<0 then
        self:flyBlood(addNum)
    end
    if self.cacheTb.curHp<=0 then
        self:die()
        do return end
    end
    if addNum<0 then
        self:beHitEff()
    end
    local chapterVo=sioFightVoApi:getChapterVo()
    chapterVo:updateHp(self.cacheTb.curHp,self:getMaxHp())
end

function sioPlayerVo:die()
    -- G_addOneEff(self.parent, ccp(self.x, self.y), 8, "zjdmx_monster_die_boom", {blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, scale=1.2})
    self:playDieAnim()
    if self.playerSp then
        self.playerSp:setVisible(false)
    end
    local chapterVo=sioFightVoApi:getChapterVo()
    chapterVo:gameOver(2)
    self:dispose()
end

function sioPlayerVo:playDieAnim() --播放死亡烟雾动画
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
            animation:setDelayPerUnit(0.08)
            local animate = CCAnimate:create(animation)
            local delay = CCDelayTime:create((0.2 * (k - 1)))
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
    if self.parent then
        destoryAc:setPosition(ccp(self.x, self.y + 40))
        self.parent:addChild(destoryAc, 10)
    end
    
    if self.parent then
        local destoryLayer = CCNode:create()
        destoryLayer:setPosition(self.x, self.y)
        self.parent:addChild(destoryLayer)
        
        local waveCfg = {
            {ccp(71 - 65, 35 - 41), 1.5, 255, 0},
            {ccp(47 - 65, 35 - 45), 0.8, 200, 0},
            {ccp(69 - 65, 35 - 61), 0.5, 255, -16},
            {ccp(102 - 65, 35 - 33), 0.7, 255, 0},
            {ccp(25 - 65, 35 - 13), 1.1, 200, 0},
            {ccp(107 - 65, 35 - 58), 1.1, 200, 0},
        }
        
        local diePic = "newBoatDie.png"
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
            animation:setDelayPerUnit(0.08)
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
        animation:setDelayPerUnit(0.08)
        local animate = CCAnimate:create(animation)
        
        local repeatForever = CCRepeatForever:create(animate)
        mzSp:runAction(repeatForever)
        
        mzSp:setPosition(5, 51)
        destoryLayer:addChild(mzSp, 8)
        
        local moveTo1 = CCMoveTo:create(1, ccp(self.x, self.y + 5))
        local moveTo2 = CCMoveTo:create(1, ccp(self.x, self.y))
        local seq = CCSequence:createWithTwoActions(moveTo1, moveTo2)
        destoryLayer:runAction(CCRepeatForever:create(seq))
    end
end

function sioPlayerVo:beAtt(dmg, boomType, skillCd)
    if boomType==900 and self.boomTick==0 then
        self.boomTick = 1
        G_addOneEff(self.playerImg, ccp(G_getW(self.playerImg)*0.5, G_getH(self.playerImg)*0.5), 10, "beAtt_eff_s1_", {isOne=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    elseif boomType==902 then
        G_addOneEff(self.playerImg, ccp(G_getW(self.playerImg)*0.5, G_getH(self.playerImg)*0.5), 10, "beAtt_eff_s3_", {isOne=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    elseif boomType==903 then
        G_addOneEff(self.playerImg, ccp(G_getW(self.playerImg)*0.5, G_getH(self.playerImg)*0.5), 10, "beAtt_eff_s1_", {isOne=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    elseif boomType==904 and (self.skill904Cd==nil or self.skill904Cd<0) then
        self.skill904Cd = skillCd
        G_addOneEff(self.playerImg, ccp(G_getW(self.playerImg)*0.5, G_getH(self.playerImg)*0.5), 10, "beAtt_eff_s1_", {isOne=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    local dmg = dmg - self:getInfoByFight(self.RATE_GET_DMG_REDUCE)
    self:updateHp(-dmg)
end

-- 被撞击
function sioPlayerVo:beHit(mVo)
    if self.cacheTb.beHitTime<0 then
        self.cacheTb.beHitTime=sioFightVoApi:getCfg().invincibleTime
        self:updateHp(-mVo.dmg)
    end
end

function sioPlayerVo:beHitEff()
    if self.ShakeStTime and self.ShakeStTime>0 then
    else
        self.ShakeStTime=sioFightVoApi:getCfg().invincibleTime
        local panel = sioFightVoApi:getPanelLayer()
        if self.hitSp==nil then
            self.hitSp = G_addSp(panel, ccp(0,0), "zjdmx_fight_hit_eff.png", {anchorCcp = ccp(0, 0), childNum=20})
            self.hitSp:setScaleX(G_SW/G_getW(self.hitSp))
            self.hitSp:setScaleY(G_SH/G_getH(self.hitSp))
        end
        self.hitSp:setVisible(true)
        E_fade(self.hitSp, 0.23, 250*0.6)
        E_fade(self.hitSp, 0.23, 250, function()
            if self.hitSp then
                self.hitSp:setVisible(false)
            end
        end, 0.23)
    end
end

function sioPlayerVo:flyBlood(bloodNum)
    bloodNum=math.abs(math.ceil(bloodNum))
    sioBloodVoApi:flyBlood(self.x, self.y+self.r, bloodNum, 3)
end

function sioPlayerVo:tick()
    if self.isDie == true then
        return
    end
    self.boomTick = 0
    if self.cacheTb.curHp<self:getMaxHp() then
        local addHp = self:getInfoByFight(self.RATE_ADD_HP)
        self:updateHp(addHp)
    end
end

function sioPlayerVo:fastTick(dt)
    if self.isDie == true then
        return
    end
    -- self.beSp:setOpacity(self.beSp:getOpacity()-25)
    self.cacheTb.beHitTime = self.cacheTb.beHitTime - dt
    if self.skill904Cd then
        self.skill904Cd = self.skill904Cd - dt
    end

    local fightScene=sioFightVoApi:getFightScene()
    if self.ShakeStTime and self.ShakeStTime>0 then
        self.ShakeStTime = self.ShakeStTime - dt
    end
end

-- 保存坐标
function sioPlayerVo:move(x,y,ax,ay)
    if self.isDie == true then
        return
    end
    local mapVo=sioFightVoApi:getMapVo()
    self.x=G_getInt(x)
    self.y=G_getInt(y)
    self.x,self.y=mapVo:checkPlayerMove(x,y,ax,ay)
    self.playerSp:setPosition(x,y)
    -- self.hpSp:setPosition(x,y-self.r-6)
    -- self.parent:reorderChild(self.playerSp, 999999-self.y-self.r)

    -- -- test========
    -- for k,v in pairs(self.testTb or {}) do
    --     v:setPosition(G_getPx(v)+ax, G_getPy(v)+ay)
    -- end
    -- if self.testCSp then
    --     self.testCSp:setPosition(self.x, self.y)
    -- end
end

-- 设置玩家
function sioPlayerVo:setPlayerSp(playerSp)
    self.playerSp=playerSp
    self.x=G_getPx(playerSp)
    self.y=G_getPy(playerSp)
    self.r=G_getW(playerSp)*0.5
    self.w=G_getW(playerSp)
    self.h=G_getH(playerSp)
    self.playerNpcDis=self.r --玩家防御半径
    self.rotationNum=0
    self.rIdx = 0
end

-- 玩家升级选择了技能
function sioPlayerVo:selectSkill(sCfg)
    local isLevelUp=false
    -- 技能升级
    for k,v in pairs(self.skillVoTb) do
        if sCfg.sid==v.cfg.nextLevel then
            self.cacheTb.lxNum = self.cacheTb.lxNum + 1
            v:skillLevelUp(sCfg)
            isLevelUp=true
        end
    end
    -- 获得新技能
    if isLevelUp==false then
        self.cacheTb.lxNum = 0
        self:addSkill(sCfg.sid)
    end

    self:refreshSkillRate()
end

-- 播放特效
function sioPlayerVo:playEff(type)
    -- 技能升级
    if type=="skillLevelUp" then
        -- G_addOneEff(self.playerSp, G_getC(self.playerSp), 8, "acPlaneGame_buffb", {delay = 0.1, blendInfo = {GL_SRC_ALPHA, GL_ONE}, isOne=true})
    end
end

-- 获取坐标
function sioPlayerVo:getPos()
    return self.x, self.y
end

function sioPlayerVo:shoot(dt)
    for k,v in pairs(self.skillVoTb) do
        if v.shoot then
            v:shoot(dt)
        end
    end
end

function sioPlayerVo:bMove(dt)
    for k,v in pairs(self.skillVoTb) do
        if v.move then
            v:move(dt)
        end
    end
end

function sioPlayerVo:checkHit(dt, mVo)
    print("player skill...", dt)
    for k,v in pairs(self.skillVoTb) do
        if v.checkHit then
            v:checkHit(dt, mVo)
        end
    end
end

function sioPlayerVo:dispose()
    for k,v in pairs(self.skillVoTb) do
        if v.dispose then
            v:dispose()
        end
    end
    self.skillVoTb = {}
    self.skillSXTb = {}
end

function sioPlayerVo:refreshShip()
    if self.isDie == true then
        return
    end
    self.playerImg:initWithSpriteFrameName("zjdmxPlayer"..self.rIdx..".png")
    self.shipEquipPicTb = zjdmxVoApi:getShipPicTb()
    local tb = self.shipEquipPicTb[self.rIdx]
    if self.playerEquipSp1 then
        self.playerEquipSp1:initWithSpriteFrameName(tb[1])
        self.playerEquipSp2:initWithSpriteFrameName(tb[2])
        self.playerEquipSp3:initWithSpriteFrameName(tb[3])
        self.playerEquipSp4:initWithSpriteFrameName(tb[4])
    end
    self:changeShSp()

    -- -- test ============
    -- self.ox = self.ox or 0
    -- self.oy = self.oy or 0
    -- if self.ox==self.x and self.oy==self.y then
    --     return
    -- end
    -- self.ox = self.x
    -- self.oy = self.y
    -- for k,v in pairs(self.testTb or {}) do
    --     v:removeFromParentAndCleanup(true)
    --     v = nil
    -- end
    -- self.testTb = {}
    -- local cfg = sioFightVoApi:getCfg().playerColList[self.rIdx]
    -- if cfg.t==1 then
    --     local sx,sy = self:getTruePos(cfg.c[1][1], cfg.c[1][2])
    --     local sw = cfg.s[1][1]
    --     local sh = cfg.s[1][2]
    --     sx = sx-sw*0.5
    --     sy = sy-sh*0.5
    --     local testSp = G_addSp(self.parent, ccp(sx, sy), "zjdmx_rect.png", {anchorCcp = ccp(0, 0), childNum=20, opacity=50})
    --     testSp:setScaleX(sw/100)
    --     testSp:setScaleY(sh/100)
    --     table.insert(self.testTb, testSp)
    -- else
    --     local cTb = {}
    --     for k,v in pairs(cfg.c) do
    --         local sx,sy = self:getTruePos(v[1], v[2])
    --         local r = cfg.s[k][1]*0.5
    --         local testSp = G_addSp(self.parent, ccp(sx, sy), "test_circle.png", {anchorCcp = ccp(0.5, 0.5), childNum=20, opacity=50})
    --         testSp:setScale((r*2)/100)
    --         table.insert(self.testTb, testSp)
    --     end
    -- end
    -- if self.testCSp==nil then
    --     self.testCSp=G_addSp(self.parent, ccp(self.x, self.y), "test_circle.png", {anchorCcp = ccp(0.5, 0.5), childNum=20, scale=0.1})
    -- end
end

function sioPlayerVo:changeShSp()
    local rNum = self.rIdx
    -- 不要问候，策划说图不能改，以图为准，按需求做，如果改这里，看sioFightScene最上面注释
    if self.shSp then
        local spH = 135
        if rNum==3 then
            self.shSp:setPosition(125,spH-66)
            self.shSp:setScaleX(0.23)
            self.shSp:setScaleY(0.65)
            self.shSp:setRotation(245)
        elseif rNum==4 then
            self.shSp:setPosition(125,spH-76)
            self.shSp:setScaleX(0.15)
            self.shSp:setScaleY(0.75)
            self.shSp:setRotation(270)
        elseif rNum==5 then
            self.shSp:setPosition(125,spH-75)
            self.shSp:setScaleX(0.2)
            self.shSp:setScaleY(0.6)
            self.shSp:setRotation(295)
        elseif rNum==6 then
            self.shSp:setPosition(115,spH-75)
            self.shSp:setScaleX(0.3)
            self.shSp:setScaleY(0.4)
            self.shSp:setRotation(0)
        elseif rNum==7 then
            self.shSp:setPosition(115,spH-73)
            self.shSp:setScaleX(0.18)
            self.shSp:setScaleY(0.6)
            self.shSp:setRotation(245)
        elseif rNum==0 then
            self.shSp:setPosition(115,spH-75)
            self.shSp:setScaleX(0.15)
            self.shSp:setScaleY(0.79)
            self.shSp:setRotation(90)
        elseif rNum==1 then
            self.shSp:setPosition(110,spH-70)
            self.shSp:setScaleX(0.2)
            self.shSp:setScaleY(0.65)
            self.shSp:setRotation(115)
        elseif rNum==2 then
            self.shSp:setPosition(115,spH-60)
            self.shSp:setScaleX(0.28)
            self.shSp:setScaleY(0.45)
            self.shSp:setRotation(180)
        end
    end
end

function sioPlayerVo:getRidx(r)
    r=r==0 and 0 or math.floor(-1*r)
    if r<0 then
        r=360+r
    end
    local tr=45--间隔多少度
    local midR=tr*0.5 
    local rIdx=self:getRid(r)
    return rIdx
end

function sioPlayerVo:getRid(r)
    local tr=45--间隔多少度
    local midr=tr*0.5 
    if r>tr*8-midr or r<=tr*1-midr then
        return 0 --337.5-22.5
    elseif r>tr*1-midr and r<=tr*2-midr then
        return 1 --22.5-67.5
    elseif r>tr*2-midr and r<=tr*3-midr then
        return 2
    elseif r>tr*3-midr and r<=tr*4-midr then
        return 3
    elseif r>tr*4-midr and r<=tr*5-midr then
        return 4
    elseif r>tr*5-midr and r<=tr*6-midr then
        return 5
    elseif r>tr*6-midr and r<=tr*7-midr then
        return 6
    elseif r>tr*7-midr and r<=tr*8-midr then
        return 7
    end
end

function sioPlayerVo:canBeHit()
    return self.cacheTb.beHitTime<0
end

-- 检测是否碰撞线段
function sioPlayerVo:checkBeHit_line(lx1, ly1, lx2, ly2)
    local rIdx = self.rIdx
    local cfg = sioFightVoApi:getCfg().playerColList[rIdx]
    if cfg.t==1 then
        local sx,sy = self:getTruePos(cfg.c[1][1], cfg.c[1][2])
        local w = cfg.s[1][1]
        local h = cfg.s[1][2]
        sx = sx-w*0.5
        sy = sy-h*0.5

        local line0={x1=lx1, y1=ly1, x2=lx2, y2=ly2}
        local line1={x1=sx, y1=sy, x2=sx+w, y2=sy}
        local line2={x1=sx, y1=sy, x2=sx, y2=sy+h}
        local line3={x1=sx+w, y1=sy+h, x2=sx+w, y2=sy}
        local line4={x1=sx+w, y1=sy+h, x2=sx, y2=sy+h}
        local isHit = false
        if G_linesIntersect(line0, line1)==true then
            return true
        end
        if G_linesIntersect(line0, line2)==true then
            return true
        end
        if G_linesIntersect(line0, line3)==true then
            return true
        end
        if G_linesIntersect(line0, line4)==true then
            return true
        end
    else
        local cTb = {}
        for k,v in pairs(cfg.c) do
            local sx,sy = self:getTruePos(v[1], v[2])
            local r = cfg.s[k][1]*0.5
            if G_segment_circle_intersection(lx1, ly1, lx2, ly2, sx, sy, r)==true then
                return true
            end
        end
    end
    return false
end

function sioPlayerVo:getTruePos(rx, ry)
    local sx = self.x - self.w*0.5
    sx = sx + rx

    local sy = self.y - self.h*0.5 
    sy = sy + (self.h - ry)

    return sx, sy
end

-- 检测是否碰撞
function sioPlayerVo:checkBeHit(mx, my, mr)
    if self.checkHitNum==0 then
        self.checkHitNum = 1
        return
    end
    self.checkHitNum = 0
    local rIdx = self.rIdx
    local cfg = sioFightVoApi:getCfg().playerColList[rIdx]
    if cfg.t==1 then
        local sx,sy = self:getTruePos(cfg.c[1][1], cfg.c[1][2])
        local sw = cfg.s[1][1]
        local sh = cfg.s[1][2]
        sx = sx-sw*0.5
        sy = sy-sh*0.5
        return G_circleRectCollision({x=sx, y=sy, width=sw, height=sh}, {x=mx, y=my, radius=mr})
    else
        local cTb = {}
        for k,v in pairs(cfg.c) do
            local sx,sy = self:getTruePos(v[1], v[2])
            local r = cfg.s[k][1]*0.5
            if G_circleHit_easy(mx, my, sx, sy, mr, r)==true then
                return true
            end
        end
    end
    return false
end