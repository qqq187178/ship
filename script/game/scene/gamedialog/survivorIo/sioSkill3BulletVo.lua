sioSkill3BulletVo={}
function sioSkill3BulletVo:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.isUsing=true
    nc.parent=parent
    nc.r=0
    return nc
end

function sioSkill3BulletVo:initData(playerVo, dmg, cfg)
    self.cfg = cfg
    self.lifeTime = cfg.sustainTime
    self.playerVo = playerVo
    self.dmg = dmg
    self.isDie=false
    self.skillCD = cfg.dotCD --技能持续时间
    self.sp=G_addOneEff(self.parent, ccp(self.playerVo.x, self.playerVo.y), 4, "zjdmx_skill_s4_a", {startIdx=0, delay=0.1, anchorCcp=ccp(0.5,0.5), chilNum=0, isOne=false,isblend=false})
    self.r = G_getW(self.sp)*0.5
    self.moveLayer = sioFightVoApi:getMoveLayer()
    self.rotation = math.random() * 2 * math.pi
    self.speedX = math.cos(self.rotation) * self.cfg.speed
    self.speedY = math.sin(self.rotation) * self.cfg.speed
    self.sp:setRotation(-self.rotation * 180 / math.pi)
end

function sioSkill3BulletVo:move(dt)
    self.lifeTime = self.lifeTime - dt
    if self.lifeTime<0 then
        self:dispose()
        return
    end

    local sx = G_getPx(self.sp)
    local sy = G_getPy(self.sp)
    local mx,my = sx+self.speedX, sy+self.speedY

    local mapScale = self.moveLayer:getScale() 
    local layerX,layerY=G_getPx(self.moveLayer)/mapScale, G_getPy(self.moveLayer)/mapScale
    local lx = 0-layerX
    local rx = lx+G_SW/mapScale
    local by = 0-layerY
    local ty = by+G_SH/mapScale

    -- 检测碰撞并反弹
    -- 左右边界碰撞
    if mx - self.r < lx then
        mx = lx + self.r
        self.speedX = -self.speedX
    elseif mx + self.r > rx then
        mx = rx - self.r
        self.speedX = -self.speedX
    end
    
    -- 上下边界碰撞
    if my - self.r < by then
        my = by + self.r
        self.speedY = -self.speedY
    elseif my + self.r > ty then
        my = ty - self.r
        self.speedY = -self.speedY
    end
    self.sp:setPosition(mx, my)

    local x1,y1,x2,y2=sx,sy,mx,my
    local r=math.atan2(y2-y1,x2-x1)*180/math.pi
    r=r==0 and 0 or math.floor(-1*r)
    if r<0 then
        r=360+r
    end
    self.sp:setRotation(r+90)
end

function sioSkill3BulletVo:getInfo()
    return G_getPx(self.sp), G_getPy(self.sp), self.r, self.sp
end

-- 销毁
function sioSkill3BulletVo:dispose()
    self.isDie = true
    self.sp:removeFromParentAndCleanup(true)
    self.sp=nil
    self=nil
end





