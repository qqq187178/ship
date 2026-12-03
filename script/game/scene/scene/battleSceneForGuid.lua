battleSceneForGuid={}

function battleSceneForGuid:new()
    local nc={

    }
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer=nil
	self.bulletLayer=nil
    self.traceLayer=nil
    self.shellLayer=nil
    self.tankLayer=nil
    self.bombLayer=nil
    self.bombLayer2=nil
    self.weatherLayer=nil
    -- self.topLayer=nil

	self.myCfg = {{10064,1},{10114,1},{10124,1},{20154,1},{20055,1},{20065,1},{10084,1},{10095,1}}
    self.enemyCfg = {{99999,1},{10082,1},{20153,1}}
    self.fireTimer=nil
    self.fightIndex = 0
    self.fightTurn = 1
    --1对1进攻，战列舰开3炮都达到同一个对象身上
    self.fightCfg = {
        {1,1,1},
        {1,5,1},
        {0,1,2},
        {0,1,6},

        {1,2,3},
        {1,6,2},
        {0,3,1},
        {0,2,5},

        {1,3,1},
        {1,7,1},
        {0,1,4},
        {0,1,8},

        {1,4,3},
        {1,8,2},
        {0,3,3},
        {0,2,7},
    }

    self.fightCfg2 = {
        {1,5,1},
        {1,2,3,true},--true 代表被攻击者死亡   1
        {0,1,4},
        {0,2,7},

        {1,8,2,true},--true 代表被攻击者死亡  2
        {1,2,1},
        {0,1,6},
        {0,1,1,true},--true 代表被攻击者死亡    3

        {1,4,1},
        {1,3,1},
        {0,1,2,true},--true 代表被攻击者死亡  4
        {0,1,3,true},--true 代表被攻击者死亡   5


        {1,5,1},
        {1,8,1},
        {0,1,4,true},--true 代表被攻击者死亡   6
        {0,1,5,true},--true 代表被攻击者死亡   7
    }
    self.myTank=nil
	self.enemyTank=nil
	self.tickIndex=0
    self.warSpeed = 1.5

    self.fireTankTb={}--当前正在开炮的船

	self.addResPathTb = {}


    self.endCallFun = nil

    self.isBattleEnd = false

    return nc
end

function battleSceneForGuid:init(storyBg)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ship/tankRestraint.plist")
    self.bgLayer= storyBg

    self.bulletLayer=CCLayer:create()
    self.traceLayer=CCLayer:create() 
    self.shellLayer=CCLayer:create()
    self.tankLayer=CCLayer:create()
    self.bombLayer=CCLayer:create()
    self.bombLayer2=CCLayer:create()
    self.weatherLayer=CCLayer:create()
    -- self.topLayer=CCLayer:create()

    self.bgLayer:addChild(self.bulletLayer,1)--鱼雷子弹层,3
    self.bgLayer:addChild(self.traceLayer,2)--右边痕迹层,4
    self.bgLayer:addChild(self.tankLayer,3)--右边坦克层,5
    self.bgLayer:addChild(self.shellLayer,4)--右边子弹层6
    self.bgLayer:addChild(self.bombLayer,5)--右边爆炸效果层7
    self.bgLayer:addChild(self.bombLayer2,6)--最后海德拉得爆炸层
    self.bgLayer:addChild(self.weatherLayer,7)--天气层8

    -- self.topLayer:setAnchorPoint(ccp(0,0))
    -- self.bgLayer:addChild(self.topLayer,8)

    local rainParticle = CCParticleSystemQuad:create("boatImage/rain.plist")
    rainParticle:setPositionType(kCCPositionTypeFree)
    rainParticle:setAnchorPoint(ccp(0.5,0.5))
    rainParticle:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height))
    self.weatherLayer:addChild(rainParticle,1)

    local rainParticle2 = CCParticleSystemQuad:create("boatImage/Raindrop.plist")
    rainParticle2:setPositionType(kCCPositionTypeFree)
    rainParticle2:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height))
    self.weatherLayer:addChild(rainParticle2,2)
   
    self:addOtherWeatherByType()

    require "luascript/script/game/scene/tank/tankForGuid"
    --己方
    self.myTank = {}
    for i=1,SizeOfTable(self.myCfg) do
        self:addRes(self.myCfg[i][1])
        local tank=tankForGuid:new("a"..self.myCfg[i][1],self.myCfg[i][2],i,1,false,self)
        self.myTank[i]=tank
    end
end

function battleSceneForGuid:initEnemy()
    --对方
    self.enemyTank = {}
    for i=1,SizeOfTable(self.enemyCfg) do
        self:addRes(self.enemyCfg[i][1])
        local tank=tankForGuid:new("a"..self.enemyCfg[i][1],self.enemyCfg[i][2],i,2,false,self)
        self.enemyTank[i]=tank
    end
end

function battleSceneForGuid:startBattle(endBattleCallBack)
    self.endCallFun = endBattleCallBack
    local function fireTickHandler()
        self:fireTick()
    end
    self.fireTimer=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(fireTickHandler,0.5,false)
end


function battleSceneForGuid:endBattle(area,tankId)
    if area == 1 and tankId == 20055 and self.endCallFun then
        self.isBattleEnd = true
        if self.fireTimer~=nil then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
            self.fireTimer = nil
        end
        if self.fireTankTb then
            self.fireTankTb = nil
        end

        if self.endCallFun then
            self.endCallFun()
            self.endCallFun = nil
        end
    end
end

function battleSceneForGuid:fireTick()
    if self.bgLayer == nil then
        do return end
    end
    local maxLen = SizeOfTable(self.fightCfg)
    if self.fightTurn == 2 then
        maxLen = SizeOfTable(self.fightCfg2)
    end

    if self.fightIndex >= maxLen then
        self.fightTurn = self.fightTurn + 1
        if self.fightTurn > 2 then
            if self.fireTimer~=nil then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
                self.fireTimer = nil
                do return end
            end
        end
        self.fightIndex = 0
    end

    local fireTank,beAttackedTank,cfg
    for i=1,2 do
        self.fightIndex = self.fightIndex + 1
        -- print("~~~~~~fireTick: ", self.fightIndex, self.fightTurn)
        if self.fightTurn == 2 then
            cfg = self.fightCfg2[self.fightIndex]
        else
            cfg = self.fightCfg[self.fightIndex]
        end

        if cfg[1] == 0 then
            fireTank = self.enemyTank[cfg[2]]
            beAttackedTank=self.myTank[cfg[3]]
        elseif cfg[1] == 1 then
            fireTank = self.myTank[cfg[2]]
            beAttackedTank=self.enemyTank[cfg[3]]
        end

        local fightData = "256-63"
        local attackType=fireTank.attackType[fireTank.tankId] --攻击类型 1:单体 2:横排 3:纵排 6:全体
        local fireNum = 1
        if attackType == 1 then
            fireNum = 1
        elseif attackType == 2 then
            fireNum = 2
        elseif attackType == 3 then
            fireNum = 3
        elseif attackType == 6 then
            fireNum = 6
        end
        fireTank:setFire(fireNum)
        table.insert(self.fireTankTb,fireTank)
        local willDie = false
        if tankCfg[fireTank.tankId].type~="8" then
            local stindex=1
            local edindex=fireNum
            local stepindex=1

            if fireTank.area==2 and tankCfg[fireTank.tankId].type=="1" then
                stindex=fireNum
                edindex=1
                stepindex=-1
            end

            for mm=stindex,edindex,stepindex do
                if mm == edindex and cfg[4] and cfg[4] == true then
                    fightData = "256-0"
                    willDie = true
                else
                    fightData = "256-63"
                    willDie = false
                end
                if self.bgLayer == nil then
                    do return end
                end
                if tankCfg[fireTank.tankId].type=="1" then
                    local fireShellPos=mm
                    if fireTank.area==2 then
                        fireShellPos=fireNum-mm+1
                    end
                    if willDie == true then
                        beAttackedTank:beAttacked2(
                        (0.3+0.15*fireShellPos)/self.warSpeed,
                        fireTank.tid,
                        23,
                        fightData,
                        nil,
                        beAttackerData,
                        fireTank.isG,--暂时没用
                        nil,
                        fireTank.pos,
                        fireShellPos
                        )
                    else
                        beAttackedTank:beAttacked(
                            (0.3+0.15*fireShellPos)/self.warSpeed,
                            fireTank.tid,
                            23,
                            fightData,
                            nil,
                            beAttackerData,
                            fireTank.isG,--暂时没用
                            nil,
                            fireTank.pos,
                            fireShellPos
                            )
                    end
                elseif tankCfg[fireTank.tankId].type=="4" then
                    if willDie == true then
                        beAttackedTank:beAttacked2(
                        (0.4+0.5*(mm-1))/self.warSpeed,
                        fireTank.tid,
                        23,
                        fightData,
                        nil,
                        beAttackerData,
                        fireTank.isG,
                        nil,
                        fireTank.pos,
                        mm
                        )
                    else  
                        beAttackedTank:beAttacked(
                            (0.4+0.5*(mm-1))/self.warSpeed,
                            fireTank.tid,
                            23,
                            fightData,
                            nil,
                            beAttackerData,
                            fireTank.isG,
                            nil,
                            fireTank.pos,
                            mm
                            )
                    end
                else
                    if willDie == true then
                        beAttackedTank:beAttacked2(
                        0.5/self.warSpeed,
                        fireTank.tid,
                        23,
                        fightData,
                        nil,
                        beAttackerData,
                        fireTank.isG,
                        nil,
                        fireTank.pos
                        )
                    else
                        beAttackedTank:beAttacked(
                            0.5/self.warSpeed,
                            fireTank.tid,
                            23,
                            fightData,
                            nil,
                            beAttackerData,
                            fireTank.isG,
                            nil,
                            fireTank.pos
                            )
                    end
                end
            end
        else
            local dataID=1    
            for tsk=1,6 do
                if self.bgLayer == nil then
                    do return end
                end
                if tsk == 6 and cfg[4] and cfg[4] == true then
                    fightData = "256-0"
                    beAttackedTank:beAttacked2(
                    0.5/self.warSpeed,
                    fireTank.tid,
                    23,
                    fightData,
                    true,
                    beAttackerData,
                    nil,
                    nil,
                    fireTank.pos,
                    tsk
                    )
                else
                    fightData = "256-63"
                    beAttackedTank:beAttacked(
                    0.5/self.warSpeed,
                    fireTank.tid,
                    23,
                    fightData,
                    true,
                    beAttackerData,
                    nil,
                    nil,
                    fireTank.pos,
                    tsk
                    )
                end                
                dataID=dataID+1
            end
        end
    end
end


function battleSceneForGuid:addOtherWeatherByType()
    if self.tickIndex % 60 == 0 then
        local function removeLightSP1()
            if self.LightningSp~=nil then
                self.LightningSp:stopAllActions()
                self.LightningSp:removeFromParentAndCleanup(true)
                self.LightningSp=nil
            end
        end

        local function whiteLightSPReMove()
            if self.whiteLightSp~=nil then
                self.whiteLightSp:stopAllActions()
                self.whiteLightSp:removeFromParentAndCleanup(true)
                self.whiteLightSp=nil
            end
        end
        removeLightSP1()
        whiteLightSPReMove()
        PlayEffect(audioCfg.lightningMusic)

        self.whiteLightSp=CCSprite:createWithSpriteFrameName("WhiteLightning.png")
        self.whiteLightSp:setScaleX(G_VisibleSize.width/self.whiteLightSp:getContentSize().width)
        self.whiteLightSp:setScaleY(G_VisibleSize.height/self.whiteLightSp:getContentSize().height)
        self.whiteLightSp:setPosition(G_VisibleSize.width/2,G_VisibleSize.height/2)
        self.weatherLayer:addChild(self.whiteLightSp,3)
        self.whiteLightSp:setOpacity(0)

        self.LightningSp=CCSprite:createWithSpriteFrameName("Lightning_1.png")
        self.LightningSp:setPosition(0,G_VisibleSize.height)
        self.LightningSp:setAnchorPoint(ccp(0,1))
        self.weatherLayer:addChild(self.LightningSp,4)
        self.LightningSp:setOpacity(0)
        local function removeLightSP()
            removeLightSP1()
            whiteLightSPReMove()

            self.whiteLightSp=CCSprite:createWithSpriteFrameName("WhiteLightning.png")
            self.whiteLightSp:setScaleX(G_VisibleSize.width/self.whiteLightSp:getContentSize().width)
            self.whiteLightSp:setScaleY(G_VisibleSize.height/self.whiteLightSp:getContentSize().height)
            self.whiteLightSp:setPosition(G_VisibleSize.width/2,G_VisibleSize.height/2)
            self.weatherLayer:addChild(self.whiteLightSp,3)
            self.whiteLightSp:setOpacity(0)

            PlayEffect(audioCfg.lightningMusic)
            self.LightningSp=CCSprite:createWithSpriteFrameName("Lightning_2.png")
            self.LightningSp:setPosition(0,G_VisibleSize.height)
            self.LightningSp:setAnchorPoint(ccp(0,1))
            self.weatherLayer:addChild(self.LightningSp,4)
            self.LightningSp:setOpacity(0)

            local fadeto=CCFadeTo:create(0.1,200)
            local fadeOut=CCFadeTo:create(0.1,0)
            local lightRemoveFun = CCCallFunc:create(removeLightSP1)
            local arr = CCArray:create()
            arr:addObject(fadeto)
            arr:addObject(fadeOut)
            arr:addObject(lightRemoveFun)
            local seq = CCSequence:create(arr)
            self.LightningSp:runAction(seq)

            local whiteLightArr = CCArray:create()
            local fadeto1=CCFadeTo:create(0.1,100)
            local fadeOut1=CCFadeTo:create(0.1,0)
            local whiteLightRemoveFun = CCCallFunc:create(whiteLightSPReMove)
            whiteLightArr:addObject(fadeto1)
            whiteLightArr:addObject(fadeOut1)
            whiteLightArr:addObject(whiteLightRemoveFun)
            local seq = CCSequence:create(whiteLightArr)
            self.whiteLightSp:runAction(seq)
        end
          
        local fadeto=CCFadeTo:create(0.1,200)
        local fadeOut=CCFadeTo:create(0.1,0)
        local lightRemoveFun = CCCallFunc:create(removeLightSP)
        local arr = CCArray:create()
        arr:addObject(fadeto)
        arr:addObject(fadeOut)
        arr:addObject(lightRemoveFun)
        local seq = CCSequence:create(arr)
        self.LightningSp:runAction(seq)

        local whiteLightArr = CCArray:create()
        local fadeto1=CCFadeTo:create(0.1,100)
        local fadeOut1=CCFadeTo:create(0.1,0)
        whiteLightArr:addObject(fadeto1)
        whiteLightArr:addObject(fadeOut1)
        -- whiteLightArr:addObject(lightRemoveFun)
        local seq = CCSequence:create(whiteLightArr)
        self.whiteLightSp:runAction(seq)
    end
end


function battleSceneForGuid:addRes(tid)
    local str,str2
    if tid == 99999 then
        str = "ship/t99999Image.plist"
        str2 = "ship/t99999Image.pvr.ccz"
    else
        local tid= GetTankOrderByTankId(tid)
        str = "boatImage/pressedPkg/newBoat/boat"..tid.."Image.plist"
        str2 = "boatImage/pressedPkg/newBoat/boat"..tid.."Image.png"
    end
    local tb = {str,str2,isPvr}
    table.insert(self.addResPathTb,tb)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(str)
end

function battleSceneForGuid:removeRes()
    if self.addResPathTb and SizeOfTable(self.addResPathTb)>0 then
        for k,v in pairs(self.addResPathTb) do
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(v[1])
            CCTextureCache:sharedTextureCache():removeTextureForKey(v[2])
        end
    end
end


function battleSceneForGuid:tick()
    if self.isBattleEnd == true then
        do return end
    end

    self.tickIndex=self.tickIndex+1
    self:addOtherWeatherByType()

    if self.fireTankTb then
        for k,v in pairs(self.fireTankTb) do
            v:tick()
            if v.bufShowMask then
                if self.isNewBufShow ==false then
                  v.bufShowMask:setVisible(false)
                end
            end
        end
    end
end

--添加爆炸冒烟动画
function battleSceneForGuid:addDie(area,pos,sp)
    sp:setPosition(pos)
    self.bombLayer:addChild(sp,10)
end


function battleSceneForGuid:t9999BeAttackedByRocket(endCallBack)
    for k,v in pairs(self.enemyTank) do
        if v.tid == 99999 then
            v:beAttackedByRocket(endCallBack)
        end
    end
end


function battleSceneForGuid:quitEnemy(endCallBack)
    for k,v in pairs(self.enemyTank) do
        if v.tid == 99999 then
            v:quit(endCallBack)
        end
    end
end

function battleSceneForGuid:dispose()
    if self.bulletLayer then
        self.bulletLayer:removeAllChildrenWithCleanup(true)
        self.bulletLayer:removeFromParentAndCleanup(true)
        self.bulletLayer=nil
    end

    if self.traceLayer then
        self.traceLayer:removeAllChildrenWithCleanup(true)
        self.traceLayer:removeFromParentAndCleanup(true)
        self.traceLayer=nil
    end

    if self.shellLayer then
        self.shellLayer:removeAllChildrenWithCleanup(true)
        self.shellLayer:removeFromParentAndCleanup(true)
        self.shellLayer=nil
    end

    if self.tankLayer then
        self.tankLayer:removeAllChildrenWithCleanup(true)
        self.tankLayer:removeFromParentAndCleanup(true)
        self.tankLayer=nil
    end
    if self.bombLayer then
        self.bombLayer:removeAllChildrenWithCleanup(true)
        self.bombLayer:removeFromParentAndCleanup(true)
        self.bombLayer=nil
    end

    if self.bombLayer2 then
        self.bombLayer2:removeAllChildrenWithCleanup(true)
        self.bombLayer2:removeFromParentAndCleanup(true)
        self.bombLayer2=nil
    end

    if self.weatherLayer then
        self.weatherLayer:removeAllChildrenWithCleanup(true)
        self.weatherLayer:removeFromParentAndCleanup(true)
        self.weatherLayer=nil
    end

    -- if self.topLayer then
    --     self.topLayer:removeAllChildrenWithCleanup(true)
    --     self.topLayer:removeFromParentAndCleanup(true)
    --     self.topLayer=nil
    -- end

    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeAllChildrenWithCleanup(true)
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    if self.fireTimer~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
        self.fireTimer = nil
    end

    if self.myTank then
        for k,v in pairs(self.myTank) do
            v:dispose()
        end
        self.myTank = nil
    end

    if self.enemyTank then
        for k,v in pairs(self.enemyTank) do
            v:dispose()
        end
        self.enemyTank = nil
    end

    self.myCfg = nil
    self.enemyCfg = nil
    self.fireTimer=nil
    self.fightIndex = nil
    self.fightTurn = nil
    --1对1进攻，战列舰开3炮都达到同一个对象身上
    self.fightCfg = nil
    self.myTank=nil
    self.enemyTank=nil
    self.tickIndex=nil
    self.warSpeed = nil

    self.fireTankTb=nil

    self:removeRes()
    self.addResPathTb = nil

    self.endCallFun = nil

    self.isBattleEnd = nil
    
end
