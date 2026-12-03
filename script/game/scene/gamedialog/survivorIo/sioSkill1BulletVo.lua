sioSkill1BulletVo={}
function sioSkill1BulletVo:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.isUsing=true
    nc.parent=parent
    nc.r=0
    return nc
end

function sioSkill1BulletVo:init()
end

function sioSkill1BulletVo:initData(px, py, mx, my, speed, dmg, cfg, rangeDam, sustainTime)
    local x,y,rotationNum,ax,ay=G_moveXY4(px, py, mx, my, speed)
    self.ax=ax
    self.ay=ay
    self.x=px
    self.y=py
    self.mx=mx
    self.my=my
    self.dmg = dmg
    self.isUsing=true
    self.rangeRadius=cfg.rangeRadius or 0
    self.rangeDam = rangeDam
    self.sustainTime = sustainTime

    -- self.sp:initWithSpriteFrameName("zjdmx_skill_bullet"..cfg.sType..".png")
    if self.sp then
        self.sp:removeFromParentAndCleanup(true)
        self.sp = nil
    end
    self.sp = G_addSp(self.parent, ccp(0, 0), "zjdmx_skill_bullet"..cfg.sType..".png", {anchorCcp = ccp(0.5, 0.5), childNum = 1})
    self.r=math.min(G_getW(self.sp),G_getH(self.sp))*0.5
    self.sp:setRotation(0-rotationNum)
    self.boomLayer = sioFightVoApi:getBulletLayer()
end

-- function sioSkill1BulletVo:initData2(px, py, rotationNum, speed, dmg)
--     local r=0-rotationNum
--     local x,y,ax,ay=G_moveXY2(px, py, r, speed)
--     self.ax=ax
--     self.ay=ay
--     self.x=px
--     self.y=py
--     self.dmg = dmg
--     self.sp:setRotation(rotationNum)
--     self.sp:setVisible(true)
--     self.isUsing=true
-- end

function sioSkill1BulletVo:move(dt)
    self.sustainTime = self.sustainTime - dt
    self.x=self.x+self.ax*dt
    self.y=self.y+self.ay*dt
    self.sp:setPosition(self.x, self.y)
    local rect=sioFightVoApi:getCurMapRect()
    if self.sustainTime<0 then
        sioFightPool:setBVo_s1(self)
    -- elseif G_getDistance3(self.x, self.y, self.mx, self.my, 10) then
    --     sioFightPool:setBVo_s1(self)
    end
end

function sioSkill1BulletVo:checkHit(mVo)
    local isRemove = false
    local isHit=mVo:checkBeAttRect(self.x, self.y, self.r)--G_getDistance3(mVo.x, mVo.y, self.x, self.y, mVo.r+self.r)
    if isHit then
        mVo:beAtt(self.dmg)
        isRemove = true
        if self.rangeRadius<=0 then
            if sioFightVoApi:getIsYouHua()==false then
                G_addOneEff(self.boomLayer, ccp(mVo.x, mVo.y), 10, "beAtt_eff_s1_", {isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
        end
    end
    -- 爆炸
    if self.rangeRadius>0 then
        local isHit=mVo:checkBeAttRect(self.x, self.y, self.r)--G_getDistance3(mVo.x, mVo.y, self.x, self.y, mVo.r+self.r)
        if isHit then
            local boomSp = G_addOneEff(self.boomLayer, ccp(mVo.x, mVo.y), 9, "beAtt_eff_s2_", {isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            boomSp:setScale(self.rangeRadius*2/240)
            local mVoTb=sioFightVoApi:getBoomMonster(mVo.x, mVo.y, self.rangeRadius)
            for k,v in pairs(mVoTb) do
                v:beAtt(self.rangeDam)
            end
            zjdmxSoundMag:playSound(3)
            isRemove = true
        end
    end
    if isRemove==true then
        sioFightPool:setBVo_s1(self)
        return true
    end
    return false
end

-- 放到缓存中停止所有
function sioSkill1BulletVo:hide()
    self.sp:stopAllActions()
    self.sp:setPosition(9999,9999)
    self.sp:setVisible(false)
    self.isUsing=false
end

-- 销毁
function sioSkill1BulletVo:dispose()
    self.sp:removeFromParentAndCleanup(true)
    self.sp=nil
    self=nil
end





