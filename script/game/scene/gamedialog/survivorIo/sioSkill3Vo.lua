-- 反弹技能
sioSkill3Vo={}
function sioSkill3Vo:new(parent, playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.sid=sid
    nc.bVoTb = {}
    return nc
end

function sioSkill3Vo:init(cfg)
    self:updateCfg(cfg)
end

-- num发射数量  sustainTime持续时间 speed飞行速度 dotCD伤害间隔
function sioSkill3Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self:updateSkill()
    self.sType=self.cfg.sType
    self.level=self.cfg.level
    self.limit=self.cfg.limit
    self.shootTick = self.shootTime --上来就开火
end

function sioSkill3Vo:updateSkill()
    self.damage=self.playerVo:getInfoByFight(sioPlayerVo.RATE_DMG, self.cfg.damage, self.cfg.sType)
    self.shootTime=self.playerVo:getInfoByFight(sioPlayerVo.RATE_SHOOT_SPEED, self.cfg.CD)
end

function sioSkill3Vo:shoot(dt)
    self.shootTick = self.shootTick + dt

    -- 检查正常射击
    if self.shootTick >= self.shootTime then
        self.shootTick = self.shootTick % self.shootTime
        for i=1,self.cfg.num do
            local bVo=sioSkill3BulletVo:new(self.parent)
            bVo:initData(self.playerVo, self.damage, self.cfg)
            table.insert(self.bVoTb, bVo)
        end
    end
end

-- 技能升级
function sioSkill3Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill3Vo:move(dt)
    local mLen=#self.bVoTb
    for i=mLen,1,-1 do
        local v=self.bVoTb[i]
        v:move(dt)
        if v.isDie==true then
            table.remove(self.bVoTb, i)
        end
    end
end

function sioSkill3Vo:checkHit(dt, mVo)
    if mVo.isDie==true then
        return
    end
    for k,v in pairs(self.bVoTb) do
        if v.isDie==false and mVo:canBeAttSkill(self.sid.."a"..k)==true then
            local sx, sy, r, sp = v:getInfo() 
            local isHit=mVo:checkBeAttRect(sx, sy, r)--G_getDistance3(mVo.x, mVo.y, sx, sy, mVo.r+r)
            if isHit==true then
                -- 每个子弹都有单独的伤害间隔
                mVo:beAttSkill(self.damage, self.sid.."a"..k, self.cfg.dotCD)
            end
        end
    end
end

function sioSkill3Vo:dispose()
    for k,v in pairs(self.bVoTb) do
        v:dispose()
    end
    self.bVoTb = {}
end
