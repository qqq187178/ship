sioSkill1Vo={}
function sioSkill1Vo:new(parent, playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.bVoTb={}
    return nc
end

function sioSkill1Vo:init(cfg)
    self:updateCfg(cfg)

    self.pool={}
    self.waitTb={} -- 连发的射击，先存起来后续子弹，达到time在发射
end

-- rangeRadius攻击范围（屏幕宽一半320）num连发数量 numCd连发间隔 damage伤害 sustainTime持续时间 speed飞行速度
function sioSkill1Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType
    self.level=self.cfg.level
    self.limit=self.cfg.limit
    self:updateSkill()
    self.nextLevel=self.cfg.nextLevel
    self.sustainTime = self.cfg.sustainTime
    self.shootDis=self.cfg.shootDis
    self.rangeRadius=cfg.rangeRadius or 0
    self.shootTick = self.shootTime --上来就开火
    self.numCd=self.cfg.numCd
    self.num=self.cfg.num
end

function sioSkill1Vo:updateSkill()
    self.speed=self.playerVo:getInfoByFight(sioPlayerVo.RATE_BULLET_SPEED, self.cfg.speed)
    self.damage=self.playerVo:getInfoByFight(sioPlayerVo.RATE_DMG, self.cfg.damage, self.cfg.sType)
    self.rangeDam = self.playerVo:getInfoByFight(sioPlayerVo.RATE_DMG, (self.cfg.rangeDam or 0), self.cfg.sType)
    self.shootTime=self.playerVo:getInfoByFight(sioPlayerVo.RATE_SHOOT_SPEED, self.cfg.CD)
end

-- 技能升级
function sioSkill1Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill1Vo:shoot(dt)
    self.shootTick = self.shootTick + dt
    -- sioFightVoApi:getPlayerVo():setAttPro(self.shootTick/self.shootTime)

    -- 检查连发子弹后续
    for k=#self.waitTb, 1, -1 do
        self.waitTb[k].time=self.waitTb[k].time-dt
        if self.waitTb[k].time<0 then
            local bVo=self:baseShoot()
            if bVo then
                table.insert(self.bVoTb, bVo)
            end
            table.remove(self.waitTb, k, 1)
        end
    end

    -- 检查正常射击
    if self.shootTick >= self.shootTime then
        self.shootTick = self.shootTick % self.shootTime
        local bVo=self:baseShoot()
        if bVo then
            table.insert(self.bVoTb, bVo)
            if self.num>1 then
                for i=2,self.num do
                    table.insert(self.waitTb, {time=self.numCd*(i-1)})
                end
            end
        end
    end
end

function sioSkill1Vo:baseShoot()
    local mVo
    if self.rangeRadius>0 then
        mVo=sioFightVoApi:getNearMonster2(self.shootDis)
    else
        mVo=sioFightVoApi:getNearMonster3(self.shootDis)
    end
    if mVo then
        if self.rangeRadius>0 then
            zjdmxSoundMag:playSound(6)
        else
            zjdmxSoundMag:playSound(1)
        end
        local bVo = sioFightPool:getBVo_s1(self.playerVo.x, self.playerVo.y, self.parent, self.speed, self.damage, mVo.x, mVo.y, self.cfg, self.rangeDam, self.sustainTime)
        return bVo
    end
end

function sioSkill1Vo:move(dt)
    local mLen=#self.bVoTb
    for i=mLen,1,-1 do
        local v=self.bVoTb[i]
        v:move(dt)
        if v.isUsing==false then
            table.remove(self.bVoTb, i)
        end
    end
end

function sioSkill1Vo:checkHit(dt, mVo)
    local mLen=#self.bVoTb
    for i=mLen,1,-1 do
        if mVo.isDie==true then
            return
        end
        
        if self.bVoTb[i]:checkHit(mVo)==true then
            table.remove(self.bVoTb, i)
        end
    end
end

function sioSkill1Vo:dispose()
    for k,v in pairs(self.bVoTb) do
        v:dispose()
    end
    self.bVoTb = {}
end
