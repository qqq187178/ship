sioSkill101BulletVo={}
function sioSkill101BulletVo:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.isUsing=true
    nc.parent=parent
    nc.r=0
    return nc
end

function sioSkill101BulletVo:init()
    self.sp = G_addSp(self.parent, ccp(0, 0), "sioBullet.png", {anchorCcp = ccp(0.5, 0.5), childNum = 1})
    self.r=math.max(G_getW(self.sp),G_getH(self.sp))*0.5
end

function sioSkill101BulletVo:initData(px, py, mx, my, speed, dmg, cfg)
    local x,y,rotationNum,ax,ay=G_moveXY4(px, py, mx, my, speed)
    self.ax=ax
    self.ay=ay
    self.x=px
    self.y=py
    self.mx=mx
    self.my=my
    self.dmg = dmg
    self.sp:setRotation(0-rotationNum)
    self.sp:setVisible(true)
    self.isUsing=true
    self.isPenetrate=cfg.isPenetrate
    self.rangeRadius=cfg.rangeRadius

    -- if self.sType==10 then
    --     self.sp:initWithSpriteFrameName("sio_fight_numBkg.png")
    -- else
    --     self.sp:initWithSpriteFrameName("sioBullet.png")
    -- end
end

-- function sioSkill101BulletVo:initData2(px, py, rotationNum, speed, dmg)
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

function sioSkill101BulletVo:move(dt)
    self.x=self.x+self.ax*dt
    self.y=self.y+self.ay*dt
    self.sp:setPosition(self.x, self.y)
    local rect=sioFightVoApi:getCurMapRect()
    if M_inRect(rect.lx, rect.rx, rect.by, rect.ty, self.x, self.y)==false then
        sioFightPool:setBVo_s101(self)
    elseif G_getDistance3(self.x, self.y, self.mx, self.my, 10) then
        sioFightPool:setBVo_s101(self)
    end
end

function sioSkill101BulletVo:checkHit(mVo)
    -- 爆炸
    if self.rangeRadius>0 then
        local isHit=G_getDistance3(mVo.x, mVo.y, self.x, self.y, mVo.r+self.r)
        if isHit then
            G_addOneEff(self.parent, ccp(self.x, self.y), 8, "sio_beAttEff", {isOne=true, scale=self.rangeRadius/74*1.2})
            local mVoTb=sioFightVoApi:getBoomMonster(self.x, self.y, self.rangeRadius)
            for k,v in pairs(mVoTb) do
                v:beAtt(self.dmg)
            end
            sioFightPool:setBVo_s101(self)
            return true
        end
    else
        local isHit=G_getDistance3(mVo.x, mVo.y, self.x, self.y, mVo.r+self.r)
        if isHit then
            mVo:beAtt(self.dmg)
            print("fjdslfjdslfjdslf", self.isPenetrate)
            if self.isPenetrate and self.isPenetrate==0 then
                print("set444......", self)
                sioFightPool:setBVo_s101(self)
                return true
            end
        end
    end
    
    return false
end

-- 放到缓存中停止所有
function sioSkill101BulletVo:hide()
    self.sp:stopAllActions()
    self.sp:setPosition(9999,9999)
    self.sp:setVisible(false)
    self.isUsing=false
end

-- 销毁
function sioSkill101BulletVo:dispose()
    print("fdsljflsdjfsl", self.isUsing, self.sp, self)
    self.sp:removeFromParentAndCleanup(true)
    self.sp=nil
    self=nil
end





