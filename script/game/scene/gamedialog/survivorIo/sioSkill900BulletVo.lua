sioSkill900BulletVo={}
function sioSkill900BulletVo:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.isUsing=true
    nc.parent=parent
    nc.r=0
    return nc
end

function sioSkill900BulletVo:init()
    self.sp = G_addOneEff(self.parent, ccp(0,0), 9, "zjdmx_skill_s900_", {delay=0.1, anchorCcp=ccp(0.5,0.5), chilNum=300, isOne=false, isblend = false, startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self.r=math.max(G_getW(self.sp),G_getH(self.sp))*0.5
end

function sioSkill900BulletVo:initData(px, py, speed, dmg, shootR, sustainTime)
    local x,y,ax,ay=G_moveXY2(px, py, shootR, speed)
    self.ax=ax
    self.ay=ay
    self.x=px
    self.y=py
    self.dmg = dmg
    self.sustainTime = sustainTime
    self.sp:setRotation(0-shootR)
    self.sp:setVisible(true)
    self.isUsing=true
end

function sioSkill900BulletVo:move(dt)
    if self.isUsing==true then
        self.sustainTime = self.sustainTime - dt
        self.x=self.x+self.ax*dt
        self.y=self.y+self.ay*dt
        self.sp:setPosition(self.x, self.y)
        local rect=sioFightVoApi:getCurMapRect()
        if self.sustainTime<0 then
            sioFightPool:setBVo_monster(self)
            return true
        end
    end
end

function sioSkill900BulletVo:checkHit(playerVo)
    if self.isUsing==true then
        -- local isHit=G_getDistance3(playerVo.x, playerVo.y, self.x, self.y, playerVo.r+self.r)
        local isHit=playerVo:checkBeHit(self.x, self.y, self.r)
        if isHit then
            playerVo:beAtt(self.dmg, 900)
            sioFightPool:setBVo_monster(self)
            return true
        end
        return false
    end
end

-- 放到缓存中停止所有
function sioSkill900BulletVo:hide()
    -- self.sp:stopAllActions()
    self.sp:setPosition(9999,9999)
    self.sp:setVisible(false)
    self.isUsing=false
end

-- 销毁
function sioSkill900BulletVo:dispose()
    self.sp:stopAllActions()
    self.sp:removeFromParentAndCleanup(true)
    self.sp=nil
    self=nil
end





