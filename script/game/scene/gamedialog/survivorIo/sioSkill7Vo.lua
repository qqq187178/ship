-- 水雷
sioSkill7Vo={}
function sioSkill7Vo:new(parent, playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.bVoTb={}
    nc.sid=sid
    return nc
end

function sioSkill7Vo:init(cfg)
    self:updateCfg(cfg)

    self.pool={}
    self.waitTb={} -- 连发的射击，先存起来后续子弹，达到time在发射
end

-- numCd 放置间隔 cd攻击间隔 rangeRadius落雷范围 damage落雷击中伤害 dotDam落雷爆炸伤害 num放置数量
function sioSkill7Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType
    
    self:updateSkill()
    self.shootTick = self.shootTime --上来就开火
    self.numCd=self.cfg.numCd
    self.num=self.cfg.num
    self.rangeRadius=self.cfg.rangeRadius
end

function sioSkill7Vo:updateSkill()
    print("updateSkill7")
    self.rangeDam=self.playerVo:getInfoByFight(sioPlayerVo.RATE_DMG, self.cfg.rangeDam, self.cfg.sType)
    self.shootTime=self.playerVo:getInfoByFight(sioPlayerVo.RATE_SHOOT_SPEED, self.cfg.CD)
end

-- 技能升级
function sioSkill7Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill7Vo:shoot(dt)
    self.shootTick = self.shootTick + dt
    -- sioFightVoApi:getPlayerVo():setAttPro(self.shootTick/self.shootTime)

    -- 检查连发子弹后续
    for k=#self.waitTb, 1, -1 do
        self.waitTb[k].time=self.waitTb[k].time-dt
        if self.waitTb[k].time<0 then
            self:baseShoot()
            table.remove(self.waitTb, k, 1)
        end
    end

    -- 检查正常射击
    if self.shootTick >= self.shootTime then
        self.shootTick = self.shootTick % self.shootTime
        self:baseShoot()
        if self.num>1 then
            for i=2,self.num do
                table.insert(self.waitTb, {time=self.numCd*(i-1)})
            end
        end
    end
end

function sioSkill7Vo:baseShoot()
    local bSp = G_addSp(self.parent, ccp(self.playerVo.x+math.random(-25, 25), self.playerVo.y+math.random(-25, 25)), "zjdmx_skill_monster_sl.png", {anchorCcp = ccp(0.5, 0.5), childNum = 0})
    table.insert(self.pool, bSp)
    G_addOneEff(bSp, G_getC(bSp), 10, "zjdmx_fight_waterBoss", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5), delay=0.1, childNum=-1, scale=0.25})
end

function sioSkill7Vo:checkHit(dt, mVo)
    if mVo.isDie==true then
        return
    end
    for k=#self.pool, 1, -1 do
        local bSp = self.pool[k]
        local x1 = G_getPx(bSp)
        local y1 = G_getPy(bSp)
        local r1 = G_getW(bSp)*0.5--self.rangeRadius
        local isHit = mVo:checkBeAttRect(x1, y1, r1)--G_circleHit(x1,y1,mVo.x,mVo.y,r1,mVo.r)
        if isHit==true then
            local dSp = G_addSp(bSp, G_getC(bSp), "zjdmx_skill_monster_sl2.png", {anchorCcp = ccp(0.5, 0.5), scale=0.2})
            local blendFunc=ccBlendFunc:new()
            blendFunc.src=GL_SRC_ALPHA
            blendFunc.dst=GL_ONE
            dSp:setBlendFunc(blendFunc)
            dSp:setOpacity(0)
            E_fadeIn(dSp, 0.5)
            table.remove(self.pool, k, 1)
            E_scaleTo(dSp, 1, 0.5, function()
                dSp:removeFromParentAndCleanup(true)
                dSp = nil
                E_dealyFun(self.parent, 0.1, function()
                    zjdmxSoundMag:playSound(3)
                end)
                -- 如果范围内有怪，爆炸
                local boomSp = G_addOneEff(self.parent, ccp(x1, y1), 8, "zjdmx_skill_s8_", {delay=0.05, anchorCcp=ccp(0.5,0.5), childNum=300, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                boomSp:setScale(self.cfg.rangeRadius*2/300*1.2)
                local mVoTb=sioFightVoApi:getBoomMonster(x1, y1, self.cfg.rangeRadius)
                for k,v in pairs(mVoTb) do
                    if v and v.isDie==false then
                        v:beAtt(self.rangeDam)
                    end
                end
                bSp:removeFromParentAndCleanup(true)
                bSp = nil
            end)
        end
    end
end

function sioSkill7Vo:dispose()
    -- for k,v in pairs(self.bVoTb) do
    --     v:dispose()
    -- end
end
