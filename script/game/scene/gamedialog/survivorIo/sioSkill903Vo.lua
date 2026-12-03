-- 追踪导弹
sioSkill903Vo={}
function sioSkill903Vo:new(parent, playerVo, mVo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.mVo = mVo
    nc.bVoTb={}
    nc.sid=sid
    return nc
end

function sioSkill903Vo:init(cfg)
    self:updateCfg(cfg)                             

    self.shootTick=0
    self.pool={}
    self.waitTb={} -- 连发的射击，先存起来后续子弹，达到time在发射
end

function sioSkill903Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType

    self.speed=self.cfg.speed
    self.damage=self.cfg.damage * self.mVo.dmg
    self.shootTime=self.cfg.CD
    self.numCd=self.cfg.numCd
    self.num=self.cfg.num
    self.sustainTime=self.cfg.sustainTime
end

function sioSkill903Vo:shoot(dt)
    self.shootTick = self.shootTick + dt
    -- 检查连发子弹后续
    for k=#self.waitTb, 1, -1 do
        self.waitTb[k].time=self.waitTb[k].time-dt
        if self.waitTb[k].time<0 then
            local bVo=self:baseShoot()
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

function sioSkill903Vo:baseShoot()
    local bVo=sioSkill903BulletVo:new(self.parent)
    bVo:initData(self.playerVo, self.damage, self.cfg, self.mVo)
    table.insert(sioFightVoApi:getMonsterBVoTb(), bVo)
end

function sioSkill903Vo:fastTick(dt)
    self:shoot(dt)
    -- self:move(dt)
    -- self:checkHit(dt)
end

-- function sioSkill903Vo:move(dt)
--     local mLen=#self.bVoTb
--     for i=mLen,1,-1 do
--         local v=self.bVoTb[i]
--         v:move(dt)
--         if v.isUsing==false then
--             table.remove(self.bVoTb, i)
--         end
--     end
-- end

-- function sioSkill903Vo:checkHit(dt)
--     local mLen=#self.bVoTb
--     for i=mLen,1,-1 do
--         if self.bVoTb[i].isUsing==false then
--             table.remove(self.bVoTb, i)
--             return
--         end
        
--         if self.bVoTb[i]:checkHit(self.playerVo)==true then
--             table.remove(self.bVoTb, i)
--         end
--     end
-- end

function sioSkill903Vo:dispose()
    -- for k,v in pairs(self.bVoTb) do
    --     v:dispose()
    -- end
end
