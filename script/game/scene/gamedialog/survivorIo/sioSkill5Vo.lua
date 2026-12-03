-- 落雷
sioSkill5Vo={}
function sioSkill5Vo:new(parent, playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.bVoTb={}
    nc.sid=sid
    return nc
end

function sioSkill5Vo:init(cfg)
    self:updateCfg(cfg)

    self.pool={}
    self.waitTb={} -- 连发的射击，先存起来后续子弹，达到time在发射
end

-- numCd 多个落雷间隔 cd攻击间隔 rangeRadius落雷范围 damage落雷击中伤害 dotDam落雷爆炸伤害
function sioSkill5Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType
    self.level=self.cfg.level
    self.limit=self.cfg.limit
    self.nextLevel=self.cfg.nextLevel

    self:updateSkill()
    self.numCd=self.cfg.numCd
    self.num=self.cfg.num
    self.isPenetrate=self.cfg.isPenetrate
    self.shootTick = self.shootTime --上来就开火
end

function sioSkill5Vo:updateSkill()
    self.damage=self.playerVo:getInfoByFight(sioPlayerVo.RATE_DMG, self.cfg.damage, self.cfg.sType)
    self.rangeDam=self.playerVo:getInfoByFight(sioPlayerVo.RATE_DMG, self.cfg.rangeDam, self.cfg.sType)
    self.shootTime=self.playerVo:getInfoByFight(sioPlayerVo.RATE_SHOOT_SPEED, self.cfg.CD)
end

-- 技能升级
function sioSkill5Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill5Vo:shoot(dt)
    self.shootTick = self.shootTick + dt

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

function sioSkill5Vo:baseShoot()
    local mVo=sioFightVoApi:getNearMonsterSceen()
    if mVo then
        local mx,my = mVo.x,mVo.y
        zjdmxSoundMag:playSound(5)
        G_addOneEff(self.parent, ccp(mx,my), 6, "zjdmx_skill_s6_a", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.08, anchorCcp=ccp(0.5,0), chilNum=300, isOne=true})
        E_dealyFun(self.parent,0.1, function()
            mVo:beAtt(self.damage)
            local boomSp = G_addOneEff(self.parent, ccp(mx,my), 10, "zjdmx_skill_s6_b", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.08, anchorCcp=ccp(0.5,0.5), chilNum=300, isOne=true})
            boomSp:setScale(self.cfg.rangeRadius*2/G_getW(boomSp)*1.2)
            local mVoTb=sioFightVoApi:getBoomMonster(mx,my, self.cfg.rangeRadius)
            for k,v in pairs(mVoTb) do
                if v~=mVo then
                    v:beAtt(self.rangeDam)
                end
            end
        end)
    end
end

function sioSkill5Vo:dispose()
    -- for k,v in pairs(self.bVoTb) do
    --     v:dispose()
    -- end
end
