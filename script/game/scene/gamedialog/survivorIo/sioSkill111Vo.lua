-- 辐射圈
sioSkill111Vo={}
function sioSkill111Vo:new(playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.sid=sid
    nc.r=0
    nc.shootTick=0
    return nc
end

function sioSkill111Vo:init(cfg)
    self.sp=G_addSp(self.playerVo.playerSp, ccp(self.playerVo.r, self.playerVo.r), "sio_beAtt_boss.png", {anchorCcp = ccp(0.5, 0.5), childNum = 0, opacity=60})

    self:updateCfg(cfg)
end

function sioSkill111Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.iconStr="sio_skill_s1.png"
    self.sType=self.cfg.sType
    self.level=self.cfg.level
    self.limit=self.cfg.limit
    self.nextLevel=self.cfg.nextLevel

    self.dotCD=self.cfg.dotCD
    self.dotDam=self.playerVo:getDmg(self.cfg.dotDam)
    self.rangeRadius=self.cfg.rangeRadius

    self.sp:setScale(self.rangeRadius/G_getW(self.sp))
end

-- 技能升级
function sioSkill111Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill111Vo:shoot(dt)
    self.shootTick = self.shootTick + dt
    if self.shootTick>self.dotCD then
        self.shootTick=self.shootTick%self.dotCD
        local mVoTb=sioFightVoApi:getBoomMonster(self.playerVo.x, self.playerVo.y, self.rangeRadius)
        for k,v in pairs(mVoTb) do
            v:beAtt(self.dotDam)
        end
    end
end

function sioSkill111Vo:move(dt)
    
end

function sioSkill111Vo:checkHit(dt, mVo)
    
end

function sioSkill111Vo:dispose()
end
