TDBulletVo = {}

function TDBulletVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    return nc
end

function TDBulletVo:init(towerVo, msp)
    -- self.bid="b"..(base.serverTime+math.random(0,1))
    self.msp=msp
    self.mVo=msp.vo
    self.type=towerVo.type
    self.sx=towerVo.sx
    self.sy=towerVo.sy
    self.attNum=towerVo.dmg
    self.attackRange=towerVo.attackRange
    self.speed=towerVo.bulletSPerSec
    self.eValue=towerVo.eValue
    self.eValue2=towerVo.eValue2
end

function TDBulletVo:move(msp, x, y, r)
    self.sx=x
    self.sy=y
    self.r=r
    msp:setPosition(x, y)
    msp:setRotation(r)
end