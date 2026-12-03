-- 火箭
sioSkill101Vo={}
function sioSkill101Vo:new(parent, playerVo, sid)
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

function sioSkill101Vo:init(cfg)
    self:updateCfg(cfg)

    self.shootTick=0
    self.pool={}
    self.waitTb={} -- 连发的射击，先存起来后续子弹，达到time在发射
end

function sioSkill101Vo:updateCfg(cfg)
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
    self.isPenetrate=self.cfg.isPenetrate
end

-- 技能升级
function sioSkill101Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill101Vo:shoot(dt)
    self.shootTick = self.shootTick + dt
    sioFightVoApi:getPlayerVo():setAttPro(self.shootTick/self.shootTime)

    -- 检查连发子弹后续
    for k=#self.waitTb, 1, -1 do
        self.waitTb[k].time=self.waitTb[k].time-dt
        if self.waitTb[k].time<0 then
            local bVo = sioFightPool:getBVo_s101(self.playerVo.x, self.playerVo.y, self.parent, self.waitTb[k].speed, self.waitTb[k].dmg, self.waitTb[k].mx, self.waitTb[k].my, self.cfg)
            if bVo then
                table.insert(self.bVoTb, bVo)
            end
            table.remove(self.waitTb, k, 1)
        end
    end

    -- 检查正常射击
    if self.shootTick >= self.shootTime then
        self.shootTick = self.shootTick % self.shootTime
        local bVo, speed,dmg,mx,my=self:baseShoot()
        if bVo then
            table.insert(self.bVoTb, bVo)
            if self.num>1 then
                for i=2,self.num do
                    table.insert(self.waitTb, {time=self.numCd*(i-1), speed=speed, dmg=dmg, mx=mx, my=my})
                end
            end
        end
    end
end

function sioSkill101Vo:baseShoot()
    local dmg=self.playerVo:getDmg(self.damage)
    local mVo=sioFightVoApi:getNearMonster2()
    local mx
    local my
    if mVo==nil then
        mx, my=G_moveXY2(self.playerVo.x, self.playerVo.y, -self.playerVo.rotationNum, self.shootDis)
    else
        mx=mVo.x
        my=mVo.y
    end
    local bVo = sioFightPool:getBVo_s101(self.playerVo.x, self.playerVo.y, self.parent, self.speed, dmg, mx, my, self.cfg)
    return bVo, self.speed, dmg, mx, my
end

function sioSkill101Vo:move(dt)
    local mLen=#self.bVoTb
    for i=mLen,1,-1 do
        local v=self.bVoTb[i]
        v:move(dt)
        if v.isUsing==false then
            table.remove(self.bVoTb, i)
        end
    end
end

function sioSkill101Vo:checkHit(dt, mVo)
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

function sioSkill101Vo:dispose()
    -- for k,v in pairs(self.bVoTb) do
    --     v:dispose()
    -- end
end
