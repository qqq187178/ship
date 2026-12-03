-- 旋转轮盘 多个轮盘围绕玩家旋转
sioSkill131Vo={}
function sioSkill131Vo:new(playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.sid=sid
    nc.shootTick=0
    nc.bSpTb={}
    nc.hitDis=0 --碰撞距离 当物体跟玩家距离小于这个时候转轮不再向外推物体，否则向外推物体
    nc.skillR=0 --单个转轮的半径
    return nc
end

function sioSkill131Vo:init(cfg)
    self:updateCfg(cfg)
    self.skillR=G_getW(self.bSpTb[1])*0.5
    self.hitDis=self.playerVo.r+self.rangeRadius-self.skillR
end

function sioSkill131Vo:addSp()
    local sp=G_addSp(self.playerVo.playerSp, ccp(self.playerVo.r, self.playerVo.r), "sio_beAtt_monster.png", {anchorCcp = ccp(0.5, 0.5), childNum = 0})
    table.insert(self.bSpTb, sp)
end

function sioSkill131Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.iconStr="sio_skill_s1.png"
    self.sType=self.cfg.sType
    self.level=self.cfg.level
    self.limit=self.cfg.limit
    self.nextLevel=self.cfg.nextLevel
    self.dotCD=self.cfg.dotCD

    self.rangeRadius=self.cfg.rangeRadius

    while #self.bSpTb<self.cfg.num do
        self:addSp()
    end

    self.curStartR=0 --当前起始旋转角度
    self.curStartR2=0 --当前起始旋转角度
    self.midR= (360/#self.bSpTb) * 3.14 / 180 --每个旋转球间隔弧度
    self:move()
end

function sioSkill131Vo:getSkill13Data()
    return self.rangeRadius, self.bSpTb, self.cfg.damage, self.skillR
end

-- 技能升级
function sioSkill131Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill131Vo:shoot(dt)
    self.shootTick = self.shootTick + dt
    if self.shootTick>self.dotCD then
        self.shootTick=self.shootTick%self.dotCD
        return true
    end
    return false
end

function sioSkill131Vo:move(dt)
    local cr = self.curStartR * 3.14 / 180
    for k,v in pairs(self.bSpTb) do
        local sr = cr + (k-1) * self.midR
        x = self.playerVo.r + (math.cos(sr) * self.rangeRadius) 
        y = self.playerVo.r + (math.sin(sr) * self.rangeRadius) 
        v:setPosition(x ,y)
        v:setRotation(-self.curStartR2)
    end
    self.curStartR = self.curStartR - 8
    self.curStartR2 = self.curStartR2 - 8
end

function sioSkill131Vo:checkHit(dt, mVo)
    
end

function sioSkill131Vo:dispose()
end
