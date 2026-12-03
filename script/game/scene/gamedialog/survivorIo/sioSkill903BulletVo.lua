sioSkill903BulletVo={}
function sioSkill903BulletVo:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent=parent
    nc.r=0
    return nc
end

function sioSkill903BulletVo:init()
end

function sioSkill903BulletVo:initData(playerVo, damage, cfg, mVo)
    self.cfg = cfg
    self.playerVo = playerVo
    self.damage = damage
    self.sustainTime = cfg.sustainTime

    local x,y,rotationNum,ax,ay=G_moveXY4(mVo.x, mVo.y, playerVo.x, playerVo.y, cfg.speed)
    self.x = mVo.x
    self.y = mVo.y
    self.sp = G_addOneEff(self.parent, ccp(0,0), 10, "zjdmx_skill_s903_", {delay=0.1, anchorCcp=ccp(0,0.5), chilNum=300, isOne=false, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self.r=math.max(G_getW(self.sp),G_getH(self.sp))*0.5
    self.sp:setRotation(0-rotationNum)
end

function sioSkill903BulletVo:move(dt)
    self.sustainTime = self.sustainTime - dt
    if self.sustainTime<0 then
        self:dispose()
        return true
    end
    
    local px = self.playerVo.x
    local py = self.playerVo.y
    -- 冲锋速度speed 偏转间隔dta 偏转角度限制dti
    local dta = self.cfg.dta
    local dti = self.cfg.dti
    -- 偏转检测间隔
    if self.dtaTime==nil or self.dtaTime<0 then
        self.dtaTime = dta
        local newRNum = G_getAngleByPos(ccp(self.x,self.y), ccp(px, py))
        local oldRNum = self.oldRNum or newRNum
        newRNum = sioMonsterVo:normalizeAngle(newRNum)
        oldRNum = sioMonsterVo:normalizeAngle(oldRNum)
        -- 计算角度差值
        local angleDiff = sioMonsterVo:angleDifference(oldRNum, newRNum)
        -- 应用角度限制
        local limitedDiff = 0
        if math.abs(angleDiff) > dti then
            limitedDiff = (angleDiff > 0) and dti or -dti
        else
            limitedDiff = angleDiff
        end
        -- 更新追逐者角度
        local getRNum = sioMonsterVo:normalizeAngle(oldRNum + limitedDiff)
        local sx, sy, ax, ay = G_moveXY2(self.x, self.y, getRNum, self.cfg.speed*dt)
        -- print("ccc....", math.ceil(ax), math.ceil(ay), oldRNum, newRNum, angleDiff, limitedDiff, getRNum, self.x, self.y, sx, sy, dt)
        self.x=G_getInt(sx)
        self.y=G_getInt(sy)
        self.ax_skill903 = ax/dt
        self.ay_skill903 = ay/dt
        self.oldRNum = getRNum
    else
        self.dtaTime = self.dtaTime - dt or 0
        self.x=G_getInt(self.x+self.ax_skill903*dt)
        self.y=G_getInt(self.y+self.ay_skill903*dt)
        -- print("ddd....", self.x, self.y, self.ax_skill903, self.ay_skill903)
    end
    -- print("abc....", self.dtaTime and self.dtaTime>0, math.ceil(self.x), math.ceil(self.y), math.ceil(self.ax_skill903), math.ceil(self.ay_skill903))
    self.sp:setPosition(self.x, self.y)
    self.sp:setRotation(-self.oldRNum)
end

function sioSkill903BulletVo:checkHit()
    local isRemove = false
    -- local isHit=G_getDistance3(self.playerVo.x, self.playerVo.y, self.x, self.y, self.playerVo.r+self.r)
    local isHit=self.playerVo:checkBeHit(self.x, self.y, self.r)
    if isHit then
        self.playerVo:beAtt(self.damage, 903)
        isRemove = true
    end
    if isRemove==true then
        self:dispose()
        return true
    end
    return false
end

-- 销毁
function sioSkill903BulletVo:dispose()
    self.isUsing = false
    self.sp:removeFromParentAndCleanup(true)
    self.sp=nil
end





