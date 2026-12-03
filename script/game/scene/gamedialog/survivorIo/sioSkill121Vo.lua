-- 燃烧弹
sioSkill121Vo={}
function sioSkill121Vo:new(parent, playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.bVoTb={}
    nc.sid=sid
    nc.isCd=false
    return nc
end

function sioSkill121Vo:init(cfg)
    self:updateCfg(cfg)

    self.shootTick=0
    self.pool={}
    self.shootRTb={{0}, {0, 180}, {0, 120, 240}, {0, 90, 180, 270}}
end

function sioSkill121Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.iconStr="sio_skill_s1.png"
    self.sType=self.cfg.sType
    self.level=self.cfg.level
    self.limit=self.cfg.limit
    self.speed=self.cfg.speed*(1+self.playerVo:getBulletSpeedRate())
    self.damage=self.playerVo:getDmg(self.cfg.damage)
    self.nextLevel=self.cfg.nextLevel

    self.shootDis=self.cfg.shootDis
    self.shootR=self.cfg.angle
    self.shootTime=self.cfg.CD*(1-self.playerVo:getAttSpeedRate())
    self.numCd=self.cfg.numCd
    self.num=self.cfg.num
    self.sustainTime=self.cfg.sustainTime
end

-- 技能升级
function sioSkill121Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill121Vo:shoot(dt)
    self.shootTick = self.shootTick + dt

    -- 检查正常射击
    if self.shootTick >= self.shootTime then
        self.shootTick = self.shootTick % self.shootTime

        for i=1,self.fsNum do
            local shootR=-self.playerVo.rotationNum+self.shootRTb[self.fsNum][i]
            
            local bVo, speed,dmg,mx,my=self:baseShoot(shootR)
            if bVo then
                table.insert(self.bVoTb, bVo)
            end
        end
    end
end

function sioSkill121Vo:baseShoot(shootR)
    local dmg=self.playerVo:getDmg(self.damage)
    local mx, my=G_moveXY2(self.playerVo.x, self.playerVo.y, shootR, self.shootDis)
    local bVo = sioFightPool:getBVo_s121(self.playerVo.x, self.playerVo.y, self.parent, self.speed, dmg, mx, my, self.cfg)
    return bVo, self.speed, dmg, mx, my
end

function sioSkill121Vo:move(dt)
    local mLen=#self.bVoTb
    for i=mLen,1,-1 do
        local v=self.bVoTb[i]
        v:move(dt)
        if v.isUsing==false then
            table.remove(self.bVoTb, i)
        end
    end
end

function sioSkill121Vo:checkHit(dt, mVo)
    local mLen=#self.bVoTb
    for i=mLen,1,-1 do
        if mVo.isUsing==false then
            return
        end
        
        if self.bVoTb[i]:checkHit(mVo)==true then
            table.remove(self.bVoTb, i)
        end
    end
end

function sioSkill121Vo:dispose()
    for k,v in pairs(self.bVoTb) do
        v:dispose()
    end
end
