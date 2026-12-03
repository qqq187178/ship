-- 散射
sioSkill900Vo={}
function sioSkill900Vo:new(parent, playerVo, mVo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.mVo = mVo
    nc.sid=sid
    return nc
end

function sioSkill900Vo:init(cfg)
    self:updateCfg(cfg)

    self.shootTick=0
    self.pool={}
    self.waitTb={} -- 连发的射击，先存起来后续子弹，达到time在发射
end

function sioSkill900Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType

    -- -- sid stype speed angle弹道间隔角度 damage伤害 CD攻击间隔 fsNum弹道数量 num连发次数 numCd连发间隔
    self.speed=self.cfg.speed
    self.damage=self.cfg.damage * self.mVo.dmg
    self.shootTime=self.cfg.CD
    self.numCd=self.cfg.numCd
    self.num=self.cfg.num
    self.sustainTime=self.cfg.sustainTime
    self.fsNum=self.cfg.fsNum or self.num
    local angle = cfg.angle
    self.shootRTb={{0}, {-angle*0.5, angle*0.5}, {-angle, 0, angle}, {-angle*1.5, -angle*0.5, angle*0.5, angle*1.5},{-angle*2, -angle, 0, angle, angle*2}}
end

function sioSkill900Vo:shoot(dt)
    self.shootTick = self.shootTick + dt
    -- 检查连发子弹后续
    for k=#self.waitTb, 1, -1 do
        self.waitTb[k].time=self.waitTb[k].time-dt
        if self.waitTb[k].time<0 then
            local bVo = self:baseShoot(self.waitTb[k].shootR)
            if bVo then
                table.insert(sioFightVoApi:getMonsterBVoTb(), bVo)
            end
            table.remove(self.waitTb, k, 1)
        end
    end

    -- 检查正常射击
    if self.shootTick >= self.shootTime then
        self.shootTick = self.shootTick % self.shootTime
        for i=1,self.fsNum do
            local shootR=self.mVo.rNum+self.shootRTb[self.fsNum][i]
            if shootR<0 then
                shootR=360+shootR
            end
            local bVo=self:baseShoot(shootR)
            if bVo then
                table.insert(sioFightVoApi:getMonsterBVoTb(), bVo)

                if self.num>1 then
                    for i=2,self.num do
                        table.insert(self.waitTb, {time=self.numCd*(i-1), shootR=shootR})
                    end
                end
            end
        end
    end
end

function sioSkill900Vo:baseShoot(shootR)
    local bVo = sioFightPool:getBVo_monster(self.mVo.x, self.mVo.y, self.parent, self.speed, self.damage, shootR, self.sustainTime)
    return bVo
end

function sioSkill900Vo:fastTick(dt)
    self:shoot(dt)
    -- self:move(dt)
    -- self:checkHit(dt)
end

-- function sioSkill900Vo:move(dt)
--     local mLen=#self.bVoTb
--     for i=mLen,1,-1 do
--         local v=self.bVoTb[i]
--         v:move(dt)
--         if v.isUsing==false then
--             table.remove(self.bVoTb, i)
--         end
--     end
-- end

-- function sioSkill900Vo:checkHit(dt)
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

function sioSkill900Vo:dispose()
    -- for k,v in pairs(self.bVoTb) do
    --     v:dispose()
    -- end
end
