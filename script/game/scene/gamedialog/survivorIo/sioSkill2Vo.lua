-- 激光
sioSkill2Vo={}
function sioSkill2Vo:new(parent, playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.bVoTb={}
    nc.sid=sid
    return nc
end

function sioSkill2Vo:init(cfg)
    self.waitTb={} -- 连发的射击，先存起来后续子弹，达到time在发射
    self:updateCfg(cfg)
end

-- 细长直线高频伤害（瞬间射出），攻击范围内随机单体及一条线上的敌人（CD攻击间隔 sustainTime激光持续时间 rangeRadius激光寻敌范围 num一次发射多少激光）
function sioSkill2Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType
    self.level=self.cfg.level
    self.limit=self.cfg.limit
    self:updateSkill()
    self.nextLevel=self.cfg.nextLevel
    self.shootTick = self.shootTime --上来就开火
    self.shootDis = self.cfg.shootDis
    self.sustainTime = self.cfg.sustainTime
    self.numCd=self.cfg.numCd
    self.num=self.cfg.num
end

function sioSkill2Vo:updateSkill()
    self.damage=self.playerVo:getInfoByFight(sioPlayerVo.RATE_DMG, self.cfg.damage, self.cfg.sType)
    self.shootTime=self.playerVo:getInfoByFight(sioPlayerVo.RATE_SHOOT_SPEED, self.cfg.CD)
end

-- 技能升级
function sioSkill2Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill2Vo:shoot(dt)
    self.shootTick = self.shootTick + dt

    -- 检查连发子弹后续
    for k=#self.waitTb, 1, -1 do
        self.waitTb[k].time=self.waitTb[k].time-dt
        if self.waitTb[k].time<0 then
            self:att()
            table.remove(self.waitTb, k, 1)
        end
    end

    -- 检查正常射击
    if self.shootTick >= self.shootTime then
        self.shootTick = self.shootTick % self.shootTime
        self:att()
        if self.num>1 then
            for i=2,self.num do
                table.insert(self.waitTb, {time=self.numCd*(i-1)})
            end
        end
    end
end

function sioSkill2Vo:att()
    -- 找敌人
    local mVoTb=sioFightVoApi:getBoomMonster(self.playerVo.x, self.playerVo.y, self.shootDis)
    if #mVoTb<1 then
        return
    end
    zjdmxSoundMag:playSound(2)
    local mVo = mVoTb[math.random(1, #mVoTb)]
    local mRotation = G_getAngleByPos(ccp(self.playerVo.x, self.playerVo.y), ccp(mVo.x, mVo.y))


    local lineSp = G_addOneEff(self.playerVo.playerImg, G_getC(self.playerVo.playerImg), 12, "zjdmx_skill_s3a_", {isOne=true, anchorCcp=ccp(0,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0, delay = 0.033})
    lineSp:setRotation(-mRotation)
    local lineSp2 = G_addOneEff(self.playerVo.playerImg, G_getC(self.playerVo.playerImg), 12, "zjdmx_skill_s3b_", {isOne=true, anchorCcp=ccp(0,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0, delay = 0.033})
    lineSp2:setRotation(-mRotation)

    local lineW = 730
    local lineH = 24
    local tx,ty = G_moveXY2(self.playerVo.x, self.playerVo.y, mRotation, lineW)
    for k,v in pairs(mVoTb) do
        if v.isDie==true then
            return
        end
        local linePosTb = G_calculateParallelLines(self.playerVo.x, self.playerVo.y,tx,ty, lineH)
        -- 判断和怪物的碰撞
        local isHit = false
        if v.cfg.model==14 or v.cfg.model==15 or v.cfg.model==16 then
            isHit = v:checkBeHit_line(linePosTb[1][1], linePosTb[1][2], linePosTb[1][3], linePosTb[1][4])
            if isHit==false then
                isHit = v:checkBeHit_line(linePosTb[2][1], linePosTb[2][2], linePosTb[2][3], linePosTb[2][4])
            end
        else
            isHit = G_segment_circle_intersection(linePosTb[1][1], linePosTb[1][2], linePosTb[1][3], linePosTb[1][4], v.x, v.y, v.r)
            if isHit==false then
                isHit = G_segment_circle_intersection(linePosTb[2][1], linePosTb[2][2], linePosTb[2][3], linePosTb[2][4], v.x, v.y, v.r)
            end
        end
        if isHit==true then
            v:beAtt(self.damage)
        end
    end
end

function sioSkill2Vo:move(dt)
end

function sioSkill2Vo:checkHit(dt, mVo)
end

function sioSkill2Vo:dispose()
end
