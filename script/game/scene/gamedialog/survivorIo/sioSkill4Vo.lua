-- 旋转轮盘 多个轮盘围绕玩家旋转
sioSkill4Vo={}
function sioSkill4Vo:new(parent, playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.sid=sid
    nc.shootTick=0
    nc.bSpTb={}
    nc.skillR=0 --单个转轮的半径
    return nc
end

function sioSkill4Vo:init(cfg)
    self:updateCfg(cfg)
    self.skillR=G_getW(self.bSpTb[1])*0.5
end

function sioSkill4Vo:addSp()
    local sp=G_addOneEff(self.playerVo.playerSp, ccp(self.playerVo.r,self.playerVo.r), 10, "zjdmx_skill_s5_", {delay=0.1, chilNum=0, isOne=false,isblend=false})
    sp:setAnchorPoint(ccp(0.5, -self.rangeRadius/G_getH(sp)))
    table.insert(self.bSpTb, sp)
    self.isRuning = true

    -- if self.testSpTb==nil then
    --     self.testSpTb = {}
    -- end
    -- local sp = G_addSp(self.parent, ccp(0,0), "test_circle.png", {anchorCcp = ccp(0.5, 0.5), childNum=1, opacity=50})
    -- table.insert(self.testSpTb, sp)
end

function sioSkill4Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType
    self.level=self.cfg.level
    self.limit=self.cfg.limit
    self.nextLevel=self.cfg.nextLevel
    self.dotCD=self.cfg.dotCD
    self.sustainTime = self.cfg.sustainTime
    self.soundId = nil
    self:updateSkill()
    self.rangeRadius=self.cfg.rangeRadius
    self.speed = self.cfg.speed
    self.shootTick = self.shootTime --上来就开火
    while #self.bSpTb<self.cfg.num do
        self:addSp()
    end

    local midR = 360/#self.bSpTb
    for k,v in pairs(self.bSpTb) do
        if v then
            v:setRotation(midR*k)
        end
    end
    self:move(0)
end

function sioSkill4Vo:updateSkill()
    self.damage=self.playerVo:getInfoByFight(sioPlayerVo.RATE_DMG, self.cfg.damage, self.cfg.sType)
    self.shootTime=self.playerVo:getInfoByFight(sioPlayerVo.RATE_SHOOT_SPEED, self.cfg.CD)
end

-- 技能升级
function sioSkill4Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill4Vo:shoot(dt)
    self.shootTick = self.shootTick + dt

    -- 检查正常射击
    if self.shootTick >= self.shootTime then
        self.shootTick = self.shootTick % self.shootTime
        self.isRuning = true
        self.sustainTime = self.cfg.sustainTime
        for k,v in pairs(self.bSpTb) do
            v:setVisible(true)
        end
        if self.soundId then
            zjdmxSoundMag:stopSound(self.soundId)
        end
        self.soundId=zjdmxSoundMag:playSound(4, true)
    end
end

function sioSkill4Vo:move(dt)
    if self.isRuning==false then
        return
    end
    self.sustainTime = self.sustainTime - dt
    if self.sustainTime<0 then
        self.isRuning = false
        for k,v in pairs(self.bSpTb) do
            v:setVisible(false)
        end
        zjdmxSoundMag:stopSound(self.soundId)
        return
    end

    -- 检查子弹拦截
    local chapterVo=sioFightVoApi:getChapterVo()
    for k,v in pairs(self.bSpTb) do
        if v ~= nil and tolua.isnull(v) == true then
            return
        end
        v:setRotation(v:getRotation()+self.speed*dt)
        local x,y = G_moveXY2(0, self.skillR, -v:getRotation()+90, self.rangeRadius+self.skillR)
        v.mx = self.playerVo.x + x
        v.my = self.playerVo.y + y

        -- local sp = self.testSpTb[k]
        -- if sp then
        --     sp:setPosition(v.mx,v.my)
        -- end

        if chapterVo then
            local mbvoTb = sioFightVoApi:getMonsterBVoTb()
            for kIdx,mbvo in pairs(mbvoTb) do
                if mbvo.isUsing==false then
                    return
                end
                local x1 = v.mx
                local y1 = v.my
                local r1 = self.skillR
                local isHit = G_circleHit(x1,y1,mbvo.x,mbvo.y,r1,mbvo.r)
                if isHit==true then
                    local bvo = table.remove(mbvoTb, kIdx)
                    if bvo.hide then
                        sioFightPool:setBVo_monster(bvo)
                    else
                        bvo:dispose()
                    end
                end
            end
        end
    end
end

function sioSkill4Vo:checkHit(dt, mVo)
    if mVo.isDie==true then
        return
    end
    if self.isRuning==false then
        return
    end
    for k,v in pairs(self.bSpTb) do
        if mVo:canBeAttSkill(self.sid.."a"..k)==false then
            return
        end
        local x1 = v.mx
        local y1 = v.my
        local r1 = self.skillR
        local isHit = mVo:checkBeAttRect(x1, y1, r1)--G_circleHit(x1,y1,mVo.x,mVo.y,r1,mVo.r)
        if isHit==true then
            -- 每个圆都有单独的伤害间隔
            mVo:beAttSkill(self.damage, self.sid.."a"..k, self.dotCD)
        end
    end
end

function sioSkill4Vo:dispose()
    self.isRuning = false
    for k,v in pairs(self.bSpTb) do
        if v ~= nil and tolua.isnull(v) == true then
        else
            v:removeFromParentAndCleanup(true)
        v = nil
        end
    end
    self.bSpTb = {}
end
