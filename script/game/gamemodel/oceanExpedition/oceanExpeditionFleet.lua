-- 远洋出征 战场战斗中的舰队精灵
oceanExpeditionFleet = {
    parent = nil,
    
    area = 1, -- 己方还是地方 1=屏幕下方（己方） 2=屏幕上方
    pos = 1, -- 自己在几号位
    num = 1000, -- 剩余队员数量（当前血量）
    maxNum = 1000, -- 初始队员数量（总血量）
    isDead = false, -- 已经死亡
    
    serverId = 0, -- 服务器id
    teamId = 0, -- 队伍id
    
    fleetSp = nil, -- 舰队精灵
    bloodBar = nil, -- 舰队血量进度条
    fireContainer = nil, -- 炮火动画层
}

--实例化一个坦克 tid:坦克类型(1-20),num:坦克数量 pos:坦克位置1-6  area:坦克所在的区域 1：右上角 2:左下角
function oceanExpeditionFleet:new(parent)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
        
    nc.parent = parent

    return nc
end

-- 刷新数据
function oceanExpeditionFleet:refreshData(data)
    if data.area then
        self.area = data.area -- 己方还是地方 1=屏幕下方（己方） 2=屏幕上方
    end
    if data.pos then 
        self.pos = data.pos -- 自己在几号位
    end
    if data.num then 
        self.num = data.num  -- 剩余队员数量（当前血量）
    end
    if data.maxNum then 
        self.maxNum = data.maxNum -- 初始队员数量（总血量）
    end
    if data.isDead then
        if self.isDead==false and data.isDead==true then
            self.isDead = data.isDead -- 已经死亡
            if self.fleetSp then
                self:showDead()
            end
        else
            self.isDead = data.isDead -- 已经死亡
        end
    end
    if data.serverId then 
        self.serverId = data.serverId -- 服务器id
    end
    if data.teamId then 
        self.teamId = data.teamId -- 队伍id
    end
end

-- 初始化
function oceanExpeditionFleet:init(data,layer,pos,batchLayer)
        
    self:refreshData(data)

    self.fleetSp = CCSprite:createWithSpriteFrameName("oe_formation_fleet.png")
    self.fleetSp:setAnchorPoint(ccp(0.5,0.5))
    self.fleetSp:setPosition(pos)
    layer:addChild(self.fleetSp,1)

    if self.isDead==true then
        self:showDead()
        do return end
    end

    AddProgramTimer(self.fleetSp,ccp(self.fleetSp:getContentSize().width/2,-25),11,12,nil,"oe_battle_bar_bg.png","oe_battle_bar.png",13,1,1)
    self.bloodBar = tolua.cast(self.fleetSp:getChildByTag(11),"CCProgressTimer")
    if self.bloodBar then
        local percent = self.num/self.maxNum
        self.bloodBar:setPercentage(percent*100)
    end

    self.fireContainer = CCSprite:createWithSpriteFrameName("oe_formation_fleet.png")
    self.fireContainer:setOpacity(0)
    self.fireContainer:setAnchorPoint(ccp(0.5,0.5))
    self.fireContainer:setPosition(pos)
    batchLayer:addChild(self.fireContainer,2)

    self.boomContainer = CCSprite:createWithSpriteFrameName("oe_formation_fleet.png")
    self.boomContainer:setOpacity(0)
    self.boomContainer:setAnchorPoint(ccp(0.5,0.5))
    self.boomContainer:setPosition(pos)
    batchLayer:addChild(self.boomContainer,3)
end

-- 检测是否已经阵亡
function oceanExpeditionFleet:checkDead()
    return self.isDead
end

-- 获取位置
function oceanExpeditionFleet:getPos()
    return self.pos
end

-- 获取服务器id
function oceanExpeditionFleet:getServer()
    return self.serverId
end

-- 播放炮火动画
function oceanExpeditionFleet:fire(target,loseBlood,delayTime)
    -- 自己死了  不能开炮 
    if self:checkDead()==true then
        do return end
    end
    -- 敌人死了不能开炮
    if target and target:checkDead()==true then
        do return end
    end

    local unitTime = 0.05

    for k=1,2 do

        local diffX = -15
        local diffY = -20
        if self.area==2 then
            diffX = -25
            if k==2 then
                diffX = 25
            end

            diffY = 20
        else
            if k==2 then
                diffX = 15
            end
        end

        local tankFireFrameName = "oe_fire_1.png" --开火动画
        local tankFireSp = CCSprite:createWithSpriteFrameName(tankFireFrameName)
        local fireArr = CCArray:create()
        for kk = 1, 20 do
            local nameStr = "oe_fire_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                fireArr:addObject(frame)
            end
        end
        local animation = CCAnimation:createWithSpriteFrames(fireArr)
        animation:setDelayPerUnit(unitTime)
        local animate = CCAnimate:create(animation)
        tankFireSp:setAnchorPoint(ccp(1,0.5))
        tankFireSp:setPosition(self.fireContainer:getContentSize().width/2+diffX,self.fireContainer:getContentSize().height/2+diffY)
        tankFireSp:setOpacity(0)
        self.fireContainer:addChild(tankFireSp)

        local selfPos = self:getSpritePosition()
        local targetPos = target:getSpritePosition()
        local rotation,length = self:getShellRotation(ccp(selfPos.x+diffX,selfPos.y),ccp(targetPos.x+diffX,targetPos.y))
        if rotation then
            tankFireSp:setRotation(rotation)
        end
        if length then
            tankFireSp:setScaleX((length+50)/tankFireSp:getContentSize().width)
        end
        
        local function removeFireSp()
            tankFireSp:removeFromParentAndCleanup(true)
            tankFireSp = nil
        end
        local delayTime1 = delayTime or 0
        local delayTime1 = delayTime1 + (k-1)*tonumber(math.random(5,15)/100)
        local delayTimeAc = CCDelayTime:create(delayTime1)
        local fadeIn = CCFadeIn:create(0.01)
        local ffunc = CCCallFuncN:create(removeFireSp)
        local acArr = CCArray:create()
        acArr:addObject(delayTimeAc)
        acArr:addObject(fadeIn)
        acArr:addObject(animate)
        acArr:addObject(ffunc)
        local fseq = CCSequence:create(acArr)
        tankFireSp:runAction(fseq)

        if target then
            target:beAttacked(delayTime1+(unitTime*11),k,loseBlood)
        end
    end
end

-- 显示轰炸动画
function oceanExpeditionFleet:beAttacked(delayTime,posType,loseBlood)
    
    local unitTime = 0.03
    local diffX = -15
    if posType==2 then
        diffX = 25
    end
    if self.area==1 then
        diffX = -20
        if posType==2 then
            diffX = 30
        end
        if self.pos<4 then
            diffX = diffX - 10
        end
    else
        if self.pos>3 then
            diffX = diffX - 15
        end
    end

    local tankBoomFrameName = "oe_battle_boom_1.png" -- 轰炸动画
    local tankBoomSp = CCSprite:createWithSpriteFrameName(tankBoomFrameName)
    local fireArr = CCArray:create()
    for kk = 1, 20 do
        local nameStr = "oe_battle_boom_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        if frame then
            fireArr:addObject(frame)
        end
    end
    local animation = CCAnimation:createWithSpriteFrames(fireArr)
    animation:setDelayPerUnit(unitTime)
    local animate = CCAnimate:create(animation)
    tankBoomSp:setAnchorPoint(ccp(0.5,0.5))
    tankBoomSp:setPosition(self.boomContainer:getContentSize().width/2+diffX,self.boomContainer:getContentSize().height/2)
    tankBoomSp:setScale(0.5)
    tankBoomSp:setOpacity(0)
    self.boomContainer:addChild(tankBoomSp,1)
    
    local delayTimeAc = CCDelayTime:create(delayTime)
    local fadeIn = CCFadeIn:create(0.01)
    local function showColorRed()
        if self.fleetSp and posType==1 then
            self.fleetSp:setColor(G_ColorRed)
            local function colorBack()
                self.fleetSp:setColor(G_ColorWhite)
            end
            local delayTimeAc1 = CCDelayTime:create(0.5)
            local colorFunc = CCCallFunc:create(colorBack)
            local colorSeq=CCSequence:createWithTwoActions(delayTimeAc1,colorFunc)
            self.fleetSp:runAction(colorSeq)
        end
    end
    local colorFunc = CCCallFuncN:create(showColorRed)
    local function removeFireSp()
        if posType==2 then
            self:attackedSelf(loseBlood)
        end

        tankBoomSp:removeFromParentAndCleanup(true)
        tankBoomSp = nil
    end
    local ffunc = CCCallFuncN:create(removeFireSp)

    local acArr = CCArray:create()
    acArr:addObject(delayTimeAc)
    acArr:addObject(fadeIn)
    acArr:addObject(colorFunc)
    acArr:addObject(animate)
    acArr:addObject(ffunc)
    local fseq = CCSequence:create(acArr)
    tankBoomSp:runAction(fseq)
end

-- 自己掉血
function oceanExpeditionFleet:attackedSelf(loseBlood)
    self.num = self.num - loseBlood
    if self.num<0 then
        self.num = 0 
    end
    if self.bloodBar then
        self.bloodBar:setPercentage((self.num/self.maxNum)*100)
    end
    if self.num==0 then -- 已经死亡
        self.isDead = true
        self:showDead(true)
    end
end

function oceanExpeditionFleet:showDead(needAction)
    local function actionCallBack()
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("oe_battle_ship_dead.png")
        if frame then
            if self.fleetSp then
                self.fleetSp:setDisplayFrame(frame)
            end
            if self.bloodBar then
                local barBg = self.fleetSp:getChildByTag(13)
                if barBg then
                    barBg:removeFromParentAndCleanup(true)
                    barBg = nil
                end
                self.bloodBar:removeFromParentAndCleanup(true)
                self.bloodBar = nil
            end
        end
    end
    if needAction==true then
        local unitTime = 0.03
        for k=1,8 do
            local tankBoomFrameName = "oe_battle_boom_1.png" -- 轰炸动画
            local tankBoomSp = CCSprite:createWithSpriteFrameName(tankBoomFrameName)
            local fireArr = CCArray:create()
            for kk = 1, 20 do
                local nameStr = "oe_battle_boom_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    fireArr:addObject(frame)
                end
            end
            local animation = CCAnimation:createWithSpriteFrames(fireArr)
            animation:setDelayPerUnit(unitTime)
            local animate = CCAnimate:create(animation)
            tankBoomSp:setAnchorPoint(ccp(0.5,0.5))
            local minX = self.boomContainer:getContentSize().width/2-43
            local maxX = self.boomContainer:getContentSize().width/2+43
            local minY = self.boomContainer:getContentSize().height/2-32
            local maxY = self.boomContainer:getContentSize().height/2+32
            local posX = math.random(minX,maxX)
            local posY = math.random(minY,maxY)
            tankBoomSp:setPosition(posX,posY)
            tankBoomSp:setScale(0.5)
            tankBoomSp:setOpacity(0)
            self.boomContainer:addChild(tankBoomSp,1)

            local function removeFireSp()
                if k==5 then
                    actionCallBack()
                end

                tankBoomSp:removeFromParentAndCleanup(true)
                tankBoomSp = nil
            end
            local delayTimeAc = CCDelayTime:create(0.15*(k-1))
            local fadeIn = CCFadeIn:create(0.01)
            local ffunc = CCCallFuncN:create(removeFireSp)
            local acArr = CCArray:create()
            acArr:addObject(delayTimeAc)
            acArr:addObject(fadeIn)
            acArr:addObject(animate)
            acArr:addObject(ffunc)
            local fseq = CCSequence:create(acArr)
            tankBoomSp:runAction(fseq)
        end
    else
        actionCallBack()
    end
end

function oceanExpeditionFleet:getSpritePosition()
    return ccp(self.fleetSp:getPositionX(),self.fleetSp:getPositionY())
end

-- 获取炮火角度
function oceanExpeditionFleet:getShellRotation(startPos, endPos)
    local diffX = startPos.x - endPos.x
    local diffY = startPos.y - endPos.y
    local length = math.sqrt((diffX*diffX)+(diffY*diffY))
    local rotation
    if self.area == 1 then
        rotation = 90
    else
        rotation = -90
    end
    return rotation,length
end

function oceanExpeditionFleet:dispose()
    
end
