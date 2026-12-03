sioMonsterBulletVo={}
function sioMonsterBulletVo:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.isUsing=true
    nc.parent=parent
    nc.r=0
    return nc
end

function sioMonsterBulletVo:init()
    self.sp = G_addSp(self.parent, ccp(0, 0), "sioBullet.png", {anchorCcp = ccp(0.5, 0.5), childNum = 1})
    self.r=math.max(G_getW(self.sp),G_getH(self.sp))*0.5
end

function sioMonsterBulletVo:initData(px, py, mx, my, speed, dmg)
    local x,y,rotationNum,ax,ay=G_moveXY4(px, py, mx, my, speed)
    self.ax=ax
    self.ay=ay
    self.x=px
    self.y=py
    self.dmg = dmg
    self.sp:setRotation(0-rotationNum)
    self.sp:setVisible(true)
    self.isUsing=true
end

function sioMonsterBulletVo:move(dt, playerVo)
    if self.isUsing==true then
        self.x=self.x+self.ax*dt
        self.y=self.y+self.ay*dt
        self.sp:setPosition(self.x, self.y)
        local rect=sioFightVoApi:getCurMapRect()
        if M_inRect(rect.lx, rect.rx, rect.by, rect.ty, self.x, self.y)==false then
            sioFightPool:setBVo_monster(self)
            print("flsdjflsdjfldsjfls11", self)
            return true
        end
        return self:checkHit(playerVo)
    end
end

function sioMonsterBulletVo:checkHit(playerVo)
    if self.isUsing==true then
        local isHit=G_getDistance3(playerVo.x, playerVo.y, self.x, self.y, playerVo.r+self.r)
        if isHit then
            playerVo:beAtt(self.dmg)
            sioFightPool:setBVo_monster(self)
            print("flsdjflsdjfldsjfls22", self)
            return true
        end
        return false
    end
end

-- 放到缓存中停止所有
function sioMonsterBulletVo:hide()
    self.sp:stopAllActions()
    self.sp:setPosition(9999,9999)
    self.sp:setVisible(false)
    self.isUsing=false
end

-- 销毁
function sioMonsterBulletVo:dispose()
    self.sp:removeFromParentAndCleanup(true)
    self.sp=nil
    self=nil
end





