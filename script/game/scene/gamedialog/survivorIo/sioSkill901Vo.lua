-- 冲锋
sioSkill901Vo={}
function sioSkill901Vo:new(playerVo, mVo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.playerVo=playerVo
    nc.mVo = mVo
    nc.bVoTb={}
    nc.sid=sid
    return nc
end

function sioSkill901Vo:init(cfg)
    self:updateCfg(cfg)

    self.shootTick=0
end

function sioSkill901Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType

    -- 冲锋速度speed 偏转间隔dta 偏转角度限制dti
    self.speed=self.cfg.speed
    self.damage=self.cfg.damage
    self.shootTime=self.cfg.CD
    self.dta=self.cfg.dta
    self.dti=self.cfg.dti
end

function sioSkill901Vo:shoot(dt)
    self.shootTick = self.shootTick + dt
    if self.shootTick >= self.shootTime then
        self.shootTick = self.shootTick % self.shootTime
        self.mVo:skill901(self.cfg)
    end
end


function sioSkill901Vo:fastTick(dt)
    self:shoot(dt)
end

function sioSkill901Vo:move(dt)
end

function sioSkill901Vo:checkHit(dt)
end

function sioSkill901Vo:dispose()
end
