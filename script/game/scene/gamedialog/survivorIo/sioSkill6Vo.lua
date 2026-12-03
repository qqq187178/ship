-- 辐射圈
sioSkill6Vo={}
function sioSkill6Vo:new(parent, playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.playerVo=playerVo
    nc.sid=sid
    nc.r=0
    nc.shootTick=0
    return nc
end

function sioSkill6Vo:init(cfg)
    self.sp=G_addOneEff(self.playerVo.playerSp, G_getC(self.playerVo.playerSp), 10, "zjdmx_skill_s7_", {delay=0.1, anchorCcp=ccp(0.5,0.5), chilNum=1, isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})

    self:updateCfg(cfg)
end

-- rangeRadius 范围  dotDam伤害 dotCD伤害间隔
function sioSkill6Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType
    self.level=self.cfg.level
    self.limit=self.cfg.limit
    self.nextLevel=self.cfg.nextLevel

    self.dotCD=self.cfg.dotCD
    self.rangeRadius=self.cfg.rangeRadius

    self.sp:setScale(self.rangeRadius*2/G_getW(self.sp))
    self:updateSkill()
end

function sioSkill6Vo:updateSkill()
    self.dotDam=self.playerVo:getInfoByFight(sioPlayerVo.RATE_DMG, self.cfg.dotDam, self.cfg.sType)
end

-- 技能升级
function sioSkill6Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end

function sioSkill6Vo:move(dt)
    
end

function sioSkill6Vo:checkHit(dt, mVo)
    if mVo.isDie==true then
        return
    end
    if mVo:canBeAttSkill(self.sid)==false then
        return
    end
    local x1 = self.playerVo.x
    local y1 = self.playerVo.y
    local isHit = mVo:checkBeAttRect(x1, y1, self.rangeRadius)--G_circleHit(x1, y1, mVo.x, mVo.y, self.rangeRadius, mVo.r)
    if isHit==true then
        mVo:beAttSkill(self.dotDam, self.sid, self.dotCD)
    end
end

function sioSkill6Vo:dispose()
end
