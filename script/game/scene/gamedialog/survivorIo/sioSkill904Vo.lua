-- 磁力场
sioSkill904Vo={}
function sioSkill904Vo:new(playerVo, mVo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.playerVo=playerVo
    nc.mVo = mVo
    nc.bVoTb={}
    nc.sid=sid
    return nc
end

function sioSkill904Vo:init(cfg)
    self:updateCfg(cfg)
    self.sp=G_addOneEff(self.mVo.mSp, ccp(self.mVo.r, self.mVo.r), 10, "zjdmx_skill_s904_", {delay=0.1, anchorCcp=ccp(0.5,0.5), chilNum=1, isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self.sp:setScale(self.cfg.radius*2/G_getW(self.sp))
    self.isRuning = true
    self.shootTick=0
end

function sioSkill904Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType

    -- sustainTime=3,shootDis=4000,CD=5,radius=50,dotDam=0.1,dotCD=0.2
   self.sustainTime=self.cfg.sustainTime
   self.damage=self.mVo.dmg * self.cfg.dotDam
   self.dotCD=self.cfg.dotCD
   self.shootTime = self.cfg.CD
end

function sioSkill904Vo:shoot(dt)
    self.shootTick = self.shootTick + dt
    if self.shootTick >= self.shootTime then
        self.shootTick = self.shootTick % self.shootTime
        self.sp:setVisible(true)
        self.isRuning = true
    end
end


function sioSkill904Vo:fastTick(dt)
    self:shoot(dt)
end

function sioSkill904Vo:move(dt)
    self.sustainTime = self.sustainTime - dt
    if self.sustainTime<0 then
        self.sp:setVisible(false)
        self.isRuning = false
    end
end

function sioSkill904Vo:checkHit(dt)
    if self.isRuning==true then
        local isHit = G_circleHit(self.playerVo.x, self.playerVo.y, self.mVo.x, self.mVo.y, self.playerVo.r, self.mVo.r)
        if isHit==true then
           self.playerVo:beAtt(self.damage, 904, self.dotCD)
        end
    end
end

function sioSkill904Vo:dispose()
end
