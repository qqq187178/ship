-- 伟大航线  海底侦查小游戏
greatRouteFleetGoDialog=commonDialog:new()

function greatRouteFleetGoDialog:new(finishCallBack,gameId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.finishCallBack = finishCallBack
    nc.gameId = gameId

    nc.enemies = {}
    nc.rewards = {}
    nc.gameState = 0 -- 1为游戏中,2为奖励时间,3为进入奖励时间,4为离开奖励时间,5倒计时状态
    nc.countdownSps={}
    nc.isInit = false
    nc.isPlaying = false

    -- nc.debugMode = 1 --1本地无限玩,无法领奖 2连接服务器有次数限制,奖励正常

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/fleetgo.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    require "luascript/script/game/scene/gamedialog/fleetgo/fleetgoDialog"
    return nc
end


function greatRouteFleetGoDialog:initGameData()

    local params = greatRouteVoApi:getMiniGameCfg(self.gameId)["para"]
    self.ENEMY_CD = params[1] -- 多少像素出一个敌人
    self.REWARD_CD = params[2] -- 多少像素出一个金币
    self.SPEED_INIT = params[3] -- 初始速度
    self.SPEED_UP_DISTANCE = params[4] -- 每x像素加速一次
    self.SPEED_UP_NUM = params[5] --每次提速 像素/秒
    self.ROAD_WIDTH = params[6] -- 安全道路宽度
    self.REWARD_TIME_DISTANCE = params[7] --每x像素进入奖励路段
    self.GOLD_MAX = params[8] -- 金币上限
	self.REWARD_TIME_CD = params[9] -- 奖励段每行距离 像素
    self.RESULT_FLAG = params[10] or 1 -- 取距离还是金币数作为结果 1：距离 2：金币数
    self.SET_STRING_FRAME_CD = 10 -- 每隔10帧调用一次消耗性能的接口
    self.BOUNDINGBOX_FRAME_CD = 3  -- 每隔3帧条用一次消耗性能的接口
    self.REWARD_TIME_STR = {}
    self.distance = 0
    self.speed = self.SPEED_INIT --(初)速度 像素/秒
    self.speedUpTimes = 0 --已加速次数
    self.enemyCD = self.ENEMY_CD
    self.rewardCD = self.REWARD_CD
    self.goalSpeed = 0 -- 目标速度,进入/离开奖励段时使用
    self.speedChangeSpeed = 0 -- 进入/离开奖励段时的加速度 像素/秒
    self.rewardTimes = 0 --已进入奖励段次数
    self.rewardLineIdx = 0 --奖励段行索引
    self.rewardTimeCD = self.REWARD_TIME_CD
    self.enemyWidth = 90
    self.roadPosX = G_VisibleSizeWidth/2
    self.roadGoalPosX = math.random(self.ROAD_WIDTH/2,G_VisibleSizeWidth-self.ROAD_WIDTH/2)
    self.coinNum = 0 -- 金币数
    self.hp = 1
    self.itemNum = self.GOLD_MAX
    self.startTime = base.serverTime
    self.setStringFrameCD = self.SET_STRING_FRAME_CD
    self.boundingBoxFrameCD = self.BOUNDINGBOX_FRAME_CD

end

function greatRouteFleetGoDialog:initUI()


end

--设置对话框里的tableView
function greatRouteFleetGoDialog:initTableView()
	self.panelLineBg:setVisible(false)
    self.size = CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-73)

    self.scrollLayer = CCLayer:create()
    self.scrollLayer:setVisible(true)

    self.scrollLayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.scrollLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-4,false)
    self.scrollLayer:setTouchPriority(-(self.layerNum-1)*20-4)
    self.scrollLayer:setPosition(0,0)
    self.bgLayer:addChild(self.scrollLayer)

    local function initClipper( ... )
        -- 裁切节点
        self.clipperSize = CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-110)
        local clipper=CCClippingNode:create()
        -- clipper:setAnchorPoint(ccp(0.5,0.5))
        clipper:setInverted(false)
        local sight=CCDrawNode:getAPolygon(self.clipperSize, 1 , 1)
        clipper:setStencil(sight) --遮罩
        clipper:setPosition(ccp(20,20))
        self.bgLayer:addChild(clipper)
        self.clipper = clipper

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local xxBkg1 =CCSprite:create("public/fleetgo_bg.jpg")
        local xxBkg2 =CCSprite:create("public/fleetgo_bg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        
        xxBkg1:setAnchorPoint(ccp(0.5,0))
        xxBkg1:setPosition(ccp(self.clipperSize.width*0.5, 0))
        clipper:addChild(xxBkg1)
        self.xxBkg1 = xxBkg1

        xxBkg2:setAnchorPoint(ccp(0.5,0))
        xxBkg2:setPosition(ccp(self.clipperSize.width*0.5, xxBkg1:getContentSize().height))
        clipper:addChild(xxBkg2)
        self.xxBkg2 = xxBkg2

        local ship=CCSprite:createWithSpriteFrameName("fleetgo_ship.png")
        ship:setAnchorPoint(ccp(0.5,0.5))
        self.clipper:addChild(ship)
        ship:setPosition(G_VisibleSizeWidth/2-20,-200)
        self.ship = ship

        local shipBox=CCSprite:createWithSpriteFrameName("fleetgo_shipbox.png")
        shipBox:setAnchorPoint(ccp(0.5,0.5))
        shipBox:setScaleX(0.4)
        shipBox:setScaleY(0.8)
        self.clipper:addChild(shipBox)
        shipBox:setPosition(ccp(G_VisibleSizeWidth/2-20,-200))
        self.shipBox = shipBox
        shipBox:setVisible(false)

        local shipShadow=CCSprite:createWithSpriteFrameName("fleetgo_shadow.png")
        shipShadow:setAnchorPoint(ccp(0,0))
        ship:addChild(shipShadow,-1)
        shipShadow:setPosition(20,-20)

        local shipShield=CCSprite:createWithSpriteFrameName("fleetgo_shield.png")
        shipShield:setAnchorPoint(ccp(0.5,0.5))
        ship:addChild(shipShield)
        shipShield:setPosition(ship:getContentSize().width/2,ship:getContentSize().height/2)
        self.shipShield = shipShield
        self.shipShield:setVisible(false)

        local fadeTo1=CCFadeTo:create(1,255)
        local fadeTo2=CCFadeTo:create(1,100)
        local acArr=CCArray:create()
        acArr:addObject(fadeTo1)
        acArr:addObject(fadeTo2)
        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        shipShield:runAction(repeatForever)

        local shipWind=CCSprite:createWithSpriteFrameName("fleetgo_wind1.png")
        shipWind:setAnchorPoint(ccp(0.5,0.5))
        ship:addChild(shipWind)
        shipWind:setPosition(ship:getContentSize().width/2,ship:getContentSize().height/2)
        self.shipWind = shipWind

        local  shipWindArr=CCArray:create()
        for kk=1,3 do
            local nameStr="fleetgo_wind"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            shipWindArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(shipWindArr)
        animation:setDelayPerUnit(0.4)
        local animate2=CCAnimate:create(animation)
        local repeatForever=CCRepeatForever:create(animate2)
        shipWind:runAction(repeatForever)

        self.isInit = true
    end
    local acArr=CCArray:create()
    local delay=CCDelayTime:create(0.3)
    acArr:addObject(delay)
    local callFunc1=CCCallFuncN:create(initClipper)
    acArr:addObject(callFunc1)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)

    self:initUI()
    self:initGameData()

    local testGoal=CCSprite:createWithSpriteFrameName("IconTank_10113.png")
    testGoal:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(testGoal)
    testGoal:setPosition(ccp(self.roadPosX,G_VisibleSizeHeight))
    self.testGoal = testGoal
    testGoal:setVisible(false)
end

function greatRouteFleetGoDialog:playShipStartAction()
    self.ship:setPosition(ccp(G_VisibleSizeWidth/2-20,-200))
    self.shipBox:setPosition(ccp(G_VisibleSizeWidth/2-20,-200))
    self.shipWind:setVisible(true)
    self.shipWind:setOpacity(255)

    local function playCallback()
        self.shipBox:setPosition(ccp(G_VisibleSizeWidth/2-20,200))
        self.shipWind:setVisible(false)
    end
    local move1 = CCMoveTo:create(1,CCPointMake(G_VisibleSizeWidth/2-20,G_VisibleSizeHeight/2+100))
    local move2 = CCMoveTo:create(2,CCPointMake(G_VisibleSizeWidth/2-20,200))
    local callFunc2=CCCallFuncN:create(playCallback)
    local acArr=CCArray:create()
    acArr:addObject(move1)
    acArr:addObject(move2)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    self.ship:runAction(seq)

    local delay=CCDelayTime:create(1)
    local fadeOut=CCFadeOut:create(0.5)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(fadeOut)
    local seq=CCSequence:create(acArr)
    self.shipWind:runAction(seq)
end

function greatRouteFleetGoDialog:close()
    if(self.gameState~=0)then
        self:gameStop()
    else
        self:close2()
    end
end

function greatRouteFleetGoDialog:updateUI()
    -- local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
    -- self.leftLb:setString(base.playnum.."/"..acVo.playLimit)
    -- self.weekHighScoreLb:setString(getlocal("fleet_go_week_high_score",{math.floor(acVo.weekHighScore)}))
    -- self.overPlayerLb:setString(getlocal("fleet_go_over_player",{math.floor(acVo.overPlayer*100)}))
end

function greatRouteFleetGoDialog:initUI()
    self.UILayer = CCLayer:create()
    self.bgLayer:addChild(self.UILayer,1)
    self.UILayerLeft = CCLayer:create()
    self.bgLayer:addChild(self.UILayerLeft,1)
    self.UILayerRight = CCLayer:create()
    self.bgLayer:addChild(self.UILayerRight,1)

    local leftLb = GetTTFLabel("1",20)
    local function gameStartCallback()
        leftLb:setString("0")
        leftLb:setColor(G_ColorRed)
		self:gameStart()
    end
    local gameStartItem=GetButtonItem("fleetgo_start1.png","fleetgo_start2.png","fleetgo_start1.png",gameStartCallback,6,getlocal("fleet_go_start"),G_getLS(40,30),7)
    gameStartItem:setAnchorPoint(ccp(1,0))
    gameStartItem:setPosition(G_VisibleSizeWidth/2+gameStartItem:getContentSize().width/2,55)
    local gameStartMenu=CCMenu:createWithItem(gameStartItem)
    gameStartMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    gameStartMenu:setPosition(0,0)
    self.UILayerRight:addChild(gameStartMenu)

    leftLb:setAnchorPoint(ccp(0.5,0.5))
    leftLb:setPosition(gameStartItem:getPositionX()-23,78)
    self.UILayerRight:addChild(leftLb)

    -- local distanceLb = GetTTFLabel(getlocal("fleet_go_day_high_score",{acVo.dayHighScore}),G_getLS(20,18))
    -- distanceLb:setAnchorPoint(ccp(0.5,0.5))
    -- distanceLb:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-115))
    -- self.UILayer:addChild(distanceLb)
    -- self.distanceLb = distanceLb
    -- distanceLb:setColor(G_PropertyColor23)

    self.rewardFrameTime = 0 --记录距离上次生成奖励的时间,为了使所有奖励帧动画一致用
    -- self:setRewardAction(boxSp,1)

    self.gameCfg = greatRouteVoApi:getMiniGameCfg(self.gameId)
    -- 目标文字
    local targetLb = GetTTFLabel(getlocal("greatRoute_task_target",{FormatNumber(self.gameCfg.require)}),G_t4)
    targetLb:setAnchorPoint(ccp(1,0.5))
    targetLb:setPosition(G_VisibleSizeWidth-30,G_VisibleSizeHeight-130)
    self.bgLayer:addChild(targetLb,2)

    local completeFontLb = GetTTFLabel(getlocal("activity_jinjiezhuangbei_2").."：",G_t4)
    completeFontLb:setAnchorPoint(ccp(0,0.5))
    completeFontLb:setPosition(30,G_VisibleSizeHeight-130)
    self.bgLayer:addChild(completeFontLb,2)

    self.completeNum = 0 -- 已经完成的
    self.completeLb = GetTTFLabel(self.completeNum,G_t4)
    self.completeLb:setAnchorPoint(ccp(0,0.5))
    self.completeLb:setPosition(completeFontLb:getPositionX()+completeFontLb:getContentSize().width+8,completeFontLb:getPositionY())
    self.completeLb:setColor(G_ColorRedFlower)
    self.bgLayer:addChild(self.completeLb,2)
end

function greatRouteFleetGoDialog:playUIAction()
    local moveLeft = CCMoveBy:create(0.5,CCPointMake(-450,0))
    local moveRight = CCMoveBy:create(0.5,CCPointMake(450,0))

    self.UILayerLeft:runAction(moveLeft)
    self.UILayerRight:runAction(moveRight)
end

function greatRouteFleetGoDialog:gameStart()
    -- local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
    -- acVo.isFromBackground = false 
    self.isPlaying = true 
    base.pauseSync = true
    base.pauseTips = true
    self.gameState = 5 
    collectgarbage("setpause", 100)
    collectgarbage("setstepmul", 100)
    self:playUIAction()
    self:playCountdownAction()
    self:playShipStartAction()
    self:initGameData()

    for k,v in pairs(self.enemies) do
        v:removeFromParentAndCleanup(true)
    end
    self.enemies = {}

    for k,v in pairs(self.rewards) do
        v:removeFromParentAndCleanup(true)
    end
    self.rewards={}

    self.ship:setVisible(true)
    if(self.hp>1)then
        self.shipShield:setVisible(true)
    else
        self.shipShield:setVisible(false)
    end

    -- self.distanceLb:setPositionY(G_VisibleSizeHeight-130)
    -- self.overPlayerLb:setVisible(false)
end

function greatRouteFleetGoDialog:gameStop(isFromBackground)
    
    local function collectgarbageCallback()
        collectgarbage("collect")
        collectgarbage("setpause", 100)
        collectgarbage("setstepmul", 5000)
    end
    local delay=CCDelayTime:create(1)
    local callFunc2=CCCallFuncN:create(collectgarbageCallback)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)

    self.gameState = 0 
    local distance = (self.distance/100)-(self.distance/100)%0.01
    self.ship:setVisible(false)

    for i = #self.countdownSps , 1, -1 do
        self.countdownSps[i]:removeFromParentAndCleanup(true)
    end
    self.countdownSps={}
    -- 游戏结束
    self:playBomb(self.ship:getPositionX(),self.ship:getPositionY(),playCallback)

    self.isPlaying = false 
    base.pauseSync=false
    base.pauseTips=false
    
    if self.finishCallBack then
        local function closeHandler()
            self:close()
        end
        local params = {target1=distance,target2=self.coinNum,resultFlag=self.RESULT_FLAG,handler=closeHandler}
        self.finishCallBack(params)
    end
    
end

function greatRouteFleetGoDialog:touchEvent(fn,x,y,touch)
    if(self.gameState~=0 and self.gameState~=5 and self.isInit==true)then
    else
        do return end
    end
    local pos = ccp(0,0)
    local rect = self.size
    if fn=="began" then
        if(x>pos.x and y>pos.y and x<(pos.x+rect.width) and y<(pos.y+rect.height))then
            self.previousPos = ccp(x,y)
            self.originX = self.scrollLayer:getPositionX()
            return true
        end
        return false
    elseif fn=="moved" then
         
        if( self.ship:getPositionX()+(x-self.previousPos.x)-self.ship:getContentSize().width/2>0 and
            self.ship:getPositionX()+(x-self.previousPos.x)+self.ship:getContentSize().width/2<self.clipperSize.width
            )then
            self.ship:setPositionX(self.ship:getPositionX()+(x-self.previousPos.x))
            self.shipBox:setPositionX(self.ship:getPositionX())
        end
        
        if( self.ship:getPositionY()+(y-self.previousPos.y)-self.ship:getContentSize().height/2>0 and 
            self.ship:getPositionY()+(y-self.previousPos.y)+self.ship:getContentSize().height/2<self.clipperSize.height
            )then
            self.ship:setPositionY(self.ship:getPositionY()+(y-self.previousPos.y))
            self.shipBox:setPositionY(self.ship:getPositionY())
        end
        
        self.previousPos = ccp(x,y)
    elseif fn=="ended" then
        
    end
end

function greatRouteFleetGoDialog:setRewardAction(sp,isUI)
    local frameInterval = 0.1
    local frameNum = 10
    local firstFrameIdx = math.floor((self.rewardFrameTime-self.rewardFrameTime%0.1)*frameNum%frameNum +1)

    local  rewardArr=CCArray:create()
    for kk=1,frameNum do
        local curFrameIdx = firstFrameIdx+kk
        if(curFrameIdx>frameNum)then
            curFrameIdx = curFrameIdx - frameNum
        end
        local nameStr="fleetgo_reward"..curFrameIdx..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        rewardArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(rewardArr)
    animation:setDelayPerUnit(frameInterval)
    local animate2=CCAnimate:create(animation)
    local repeatForever=CCRepeatForever:create(animate2)
    sp:runAction(repeatForever)

    if(isUI and isUI==1)then
    else
        local shadow=CCSprite:createWithSpriteFrameName("fleetgo_shadow0.png")
        shadow:setAnchorPoint(ccp(0,0))
        sp:addChild(shadow,-1)
        shadow:setPosition(20,-20)
    end
end

function greatRouteFleetGoDialog:setEnemyAction(sp)
    local moveLeft = CCMoveBy:create(1,CCPointMake(-math.random(5),0))
    local moveRight = CCMoveBy:create(1,CCPointMake(math.random(5),0))
    local seq=CCSequence:createWithTwoActions(moveLeft,moveRight)
    local repeatMove = CCRepeatForever:create(seq)
    sp:runAction(repeatMove)
end

function greatRouteFleetGoDialog:tick()
    -- local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
    -- if(acVo.isFromBackground==true and self.gameState~=0)then 
    --     acVo.isFromBackground = false 
    --     self:gameStop(1)
    -- end
end

-- showType 0隐藏 1显示
function greatRouteFleetGoDialog:playDistanceLbAction(showType)
    if(showType==0)then
        self.isShowDistanceLbAction = false --显示航行距离的开关,每隐藏后只显示一次
        -- self.distanceLb:setVisible(false)
        local scale = CCScaleTo:create(0.3,0,1)
        -- self.topMidBg:runAction(scale)
    elseif(showType==1)then
        self.isShowDistanceLbAction = true
        -- self.distanceLb:setVisible(true)
        local scale = CCScaleTo:create(0.3,1,1)
        -- self.topMidBg:runAction(scale)
    end
end

function greatRouteFleetGoDialog:fastTick(dt)
    if(dt<=0 or dt>=1)then
        do return end
    end

    if(self.isInit==false)then
        do return end
    end

    self.setStringFrameCD = self.setStringFrameCD - 1 
    local setStringChangeFlag = 0 -- 1则调用耗性能的接口,0则不调用
    if(self.setStringFrameCD<1)then
        self.setStringFrameCD = self.SET_STRING_FRAME_CD
        setStringChangeFlag = 1
    end

    self.boundingBoxFrameCD = self.boundingBoxFrameCD - 1 
    local boundingboxChangeFlag = 0 -- 1则调用耗性能的接口,0则不调用
    if(self.boundingBoxFrameCD<1)then
        self.boundingBoxFrameCD = self.BOUNDINGBOX_FRAME_CD
        boundingboxChangeFlag = 1
    end
    
    local speed = self.speed
    self.rewardFrameTime = self.rewardFrameTime + dt

    if(self.gameState==4)then -- 加速
        if(self.speed < self.goalSpeed)then
            self.speed = self.speed + dt*self.speedChangeSpeed
            speed = self.speed
            if(self.speed > self.goalSpeed*0.9 and self.isShowDistanceLbAction==false)then
                -- 显示航行距离
                self:playDistanceLbAction(1)
            end
        else
            self.gameState = 1
        end
    elseif(self.gameState==3)then --减速
        if(self.speed > self.goalSpeed)then
            self.speed = self.speed - dt*self.speedChangeSpeed
            speed = self.speed
        else
            self.gameState = 2
        end
    elseif(self.gameState==2)then
        self.rewardTimeCD = self.rewardTimeCD - speed*dt
        if(self.rewardTimeCD<0)then
            self.rewardTimeCD = self.REWARD_TIME_CD
            -- local curRewardTimeStrIndex = (self.rewardTimes-1)%#self.REWARD_TIME_STR+1 --循环奖励段的表达式
            local curRewardTimeStrIndex = self.rewardTimes --奖励段只出现一遍

            -- 离开奖励段
            if(self.rewardLineIdx>=#self.REWARD_TIME_STR[curRewardTimeStrIndex])then
                -- self.gameState = 1
                self.gameState = 4
                self.goalSpeed = self.goalSpeed * 2
                self.speedChangeSpeed = (self.goalSpeed-self.speed)/6

                self.rewardLineIdx = 0
            else
                local str = self.REWARD_TIME_STR[curRewardTimeStrIndex][#self.REWARD_TIME_STR[curRewardTimeStrIndex] - self.rewardLineIdx]
                local num = string.len(str)
                for i=1,num do
                    if(string.sub(str,i,i)=="8")then
                        local reward=CCSprite:createWithSpriteFrameName("fleetgo_reward1.png")
                        reward:setAnchorPoint(ccp(0.5,0.5))
                        self.clipper:addChild(reward)
                        reward:setPosition(self.clipper:convertToNodeSpace(ccp(self.clipperSize.width/num*(i--[[-1]]),G_VisibleSizeHeight)))
                        table.insert(self.rewards,reward)
                        self.itemNum = self.itemNum - 1

                        self:setRewardAction(reward)
                    end
                end
                self.rewardLineIdx = self.rewardLineIdx + 1
            end
        end
    elseif(self.gameState==1)then
        -- 加速
        if(math.floor(self.distance/self.SPEED_UP_DISTANCE)>self.speedUpTimes)then
            self.speedUpTimes = self.speedUpTimes + 1
            self.speed = self.speed + self.SPEED_UP_NUM
        end

        -- 记录路程
        self.distance = self.distance + speed*dt
        if(setStringChangeFlag==1)then
            local distanceStr = string.format("%.2f", self.distance/100)
            -- self.distanceLb:setString(getlocal("fleet_go_distance",{distanceStr}))
        end

        -- 进入奖励段
        if(self.rewardTimes>=#self.REWARD_TIME_STR)then --超过奖励段数量则不再进入奖励段
        elseif(math.floor(self.distance/self.REWARD_TIME_DISTANCE)>self.rewardTimes)then
            self.rewardTimes = self.rewardTimes + 1
            -- self.gameState = 2
            self.gameState = 3
            self.goalSpeed = self.speed/2
            self.speedChangeSpeed = (self.speed-self.goalSpeed)/2
            -- 隐藏航行距离
            self:playDistanceLbAction(0)

            if(setStringChangeFlag==1)then
                local distanceStr = string.format("%.2f", math.floor(self.distance/100))
                -- self.distanceLb:setString(getlocal("fleet_go_distance",{distanceStr}))
            end
        end

        -- 敌人生成
        self.enemyCD = self.enemyCD - speed*dt
        if(self.enemyCD<0)then
            self.enemyCD = self.ENEMY_CD

            local enemyStr,shadowStr
            if(math.random()<0.4)then
                enemyStr = "fleetgo_enemy1.png"
                shadowStr = "fleetgo_shadow1.png"
            elseif(math.random()<0.8)then
                enemyStr = "fleetgo_enemy2.png"
                shadowStr = "fleetgo_shadow2.png"
            else
                enemyStr = "fleetgo_enemy3.png"
                shadowStr = "fleetgo_shadow3.png"
            end

            local enemy=CCSprite:createWithSpriteFrameName(enemyStr)
            enemy:setAnchorPoint(ccp(0.5,0.5))
            self.clipper:addChild(enemy)
            enemy:setPosition(self.clipper:convertToNodeSpace(ccp(self:getRoadPos(dt,1),G_VisibleSizeHeight)))
            table.insert(self.enemies,enemy)

            if(shadowStr~=nil)then
                local shadow=CCSprite:createWithSpriteFrameName(shadowStr)
                shadow:setAnchorPoint(ccp(0,0))
                enemy:addChild(shadow,-1)
                shadow:setPosition(10,-10)
                self:setEnemyAction(enemy)
            end
        end

        -- 奖励生成
        if(self.itemNum>0)then
            self.rewardCD = self.rewardCD - speed*dt
            if(self.rewardCD<0)then
                self.rewardCD = self.REWARD_CD

                local reward=CCSprite:createWithSpriteFrameName("fleetgo_reward1.png")
                reward:setAnchorPoint(ccp(0.5,0.5))
                self.clipper:addChild(reward)
                reward:setPosition(self.clipper:convertToNodeSpace(ccp(self:getRoadPos(dt,2),G_VisibleSizeHeight)))
                table.insert(self.rewards,reward)
                self.itemNum = self.itemNum - 1

                self:setRewardAction(reward)
            end
        end
    end

    if(self.gameState~=0)then
         -- 背景移动
        if(self.xxBkg1 and self.xxBkg2)then
            if(self.xxBkg1:getPositionY()<-self.xxBkg1:getContentSize().height)then
                self.xxBkg1:setPositionY(self.xxBkg2:getPositionY()+self.xxBkg1:getContentSize().height)
            end
            if(self.xxBkg2:getPositionY()<-self.xxBkg2:getContentSize().height)then
                self.xxBkg2:setPositionY(self.xxBkg1:getPositionY()+self.xxBkg2:getContentSize().height)
            end

            self.xxBkg1:setPositionY(self.xxBkg1:getPositionY()-speed*dt)
            self.xxBkg2:setPositionY(self.xxBkg2:getPositionY()-speed*dt)
        end

        -- 敌人移动
        for k,v in pairs(self.enemies) do
            v:setPositionY(v:getPositionY()-speed*dt)
        end 

        if(boundingboxChangeFlag==1)then
            for i = #self.enemies, 1, -1 do
                -- 碰撞
                if(self.shipBox:boundingBox():intersectsRect(self.enemies[i]:boundingBox()))then
                    self.hp = self.hp - 1

                    if(self.hp==1)then
                        self.shipShield:setVisible(false)
                    elseif(self.hp<1)then
                        self:gameStop()
                    end
                    self:playBomb(self.enemies[i]:getPositionX(),self.enemies[i]:getPositionY())
                    self.enemies[i]:removeFromParentAndCleanup(true)
                    table.remove(self.enemies,i)
                    self:playScreenShake()
                elseif(self.enemies[i]:getPositionY()<0)then -- 离开视野销毁
                    self.enemies[i]:removeFromParentAndCleanup(true)
                    table.remove(self.enemies,i)
                end
            end
        end

        -- 奖励移动
        for k,v in pairs(self.rewards) do
            v:setPositionY(v:getPositionY()-speed*dt)
        end 

        if(boundingboxChangeFlag==1)then
            for i = #self.rewards, 1, -1 do
                -- 碰撞销毁
                if(self.ship:boundingBox():intersectsRect(self.rewards[i]:boundingBox()))then
                    self:initCoinGetAction(self.rewards[i]:getPositionX(),self.rewards[i]:getPositionY())
                    
                    self.rewards[i]:removeFromParentAndCleanup(true)
                    table.remove(self.rewards,i)
                    self.coinNum = self.coinNum + 1
                elseif(self.rewards[i]:getPositionY()<0)then -- 离开视野销毁
                    self.rewards[i]:removeFromParentAndCleanup(true)
                    table.remove(self.rewards,i)
                end
            end
        end

        --  显示路程
        if self.completeLb then
            if self.RESULT_FLAG==1 then
                local distance = (self.distance/100)-(self.distance/100)%0.01
                if self.completeNum~=distance then
                    self.completeNum = math.floor(distance)
                    self.completeLb:setString(FormatNumber(self.completeNum))
                end
            elseif self.RESULT_FLAG==2 and self.completeNum~=self.coinNum then
                self.completeNum = self.coinNum
                self.completeLb:setString(FormatNumber(self.completeNum))
            end
        end
    end
end

function greatRouteFleetGoDialog:playScreenShake()
    local move1 = CCMoveBy:create(0.05,CCPointMake(10,-10))
    local move2 = CCMoveBy:create(0.05,CCPointMake(-20,20))
    local move3 = CCMoveBy:create(0.05,CCPointMake(10,-10))

    local acArr=CCArray:create()
    acArr:addObject(move1)
    acArr:addObject(move2)
    acArr:addObject(move3)
    local seq=CCSequence:create(acArr)
    self.clipper:runAction(seq)
end

function greatRouteFleetGoDialog:playBomb(x,y,callback)
    local bombBoomSp=CCSprite:createWithSpriteFrameName("fleetgo_bomb1.png")
    bombBoomSp:setAnchorPoint(ccp(0.5,0.5))
    bombBoomSp:setPosition(x,y)
    self.clipper:addChild(bombBoomSp,3)

    local  boomArr=CCArray:create()
    for kk=1,16 do
        local nameStr="fleetgo_bomb"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        boomArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(boomArr)
    animation:setDelayPerUnit(0.05)
    local animate1=CCAnimate:create(animation)
    bombBoomSp:runAction(animate1)

    local function playCallback()
        if(callback)then
            callback()
        end
    end
    local delay=CCDelayTime:create(16*0.05)
    local callFunc2=CCCallFuncN:create(playCallback)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function greatRouteFleetGoDialog:playCountdownAction()
    local nums = {"3","2","1"}
    for i=1,3 do
        local countdownSp = CCSprite:createWithSpriteFrameName("fleetgo_cd"..nums[i]..".png")
        countdownSp:setAnchorPoint(ccp(0.5,0.5))
        countdownSp:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight/2))
        self.bgLayer:addChild(countdownSp,1) 
        countdownSp:setOpacity(0)
        table.insert(self.countdownSps,countdownSp)

        local function playCallback()
            --改为在游戏结束时移除精灵
            -- countdownSp:removeFromParentAndCleanup(true)
            if(i==3)then
                self.gameState = 1
            end
        end
        local delay=CCDelayTime:create((i-1)*1)
        local fadeIn=CCFadeIn:create(0.5)
        local fadeOut=CCFadeOut:create(0.5)
        local callFunc2=CCCallFuncN:create(playCallback)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(fadeIn)
        acArr:addObject(fadeOut)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        countdownSp:runAction(seq)
    end
end

function greatRouteFleetGoDialog:initCoinGetAction(x,y)
    local frameInterval = 0.01
    local frameNum = 10

    local sp=CCSprite:createWithSpriteFrameName("fleetgo_reward1.png")
    sp:setAnchorPoint(ccp(0.5,0.5))
    sp:setPosition(self.clipper:convertToWorldSpace(ccp(x,y)))
    self.bgLayer:addChild(sp,1)

    local  rewardArr=CCArray:create()
    for kk=1,frameNum do
        local nameStr="fleetgo_reward"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        rewardArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(rewardArr)
    animation:setDelayPerUnit(frameInterval)
    local animate2=CCAnimate:create(animation)
    local repeatForever=CCRepeatForever:create(animate2)
    sp:runAction(repeatForever)

    local fade=CCFadeOut:create(0.8)
    local scale=CCScaleTo:create(0.5,1.5)
    local carray2=CCArray:create()
    carray2:addObject(fade)
    carray2:addObject(scale)
    -- carray2:addObject(repeatForever)
    local spawn2=CCSpawn:create(carray2)

    local function playCallback()
        sp:removeFromParentAndCleanup(true)
    end
    local callFunc2=CCCallFuncN:create(playCallback)
    local acArr=CCArray:create()
    acArr:addObject(spawn2)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
end

-- type1 敌人 type2 奖励
function greatRouteFleetGoDialog:getRoadPos(dt,type)
    local roadSpeed = self.speed*0.5 --每秒左右移动像素

    if(self.roadPosX-self.roadGoalPosX > self.ROAD_WIDTH/2)then -- 在目标右侧
        self.roadPosX = self.roadPosX - roadSpeed*dt
    elseif(self.roadPosX-self.roadGoalPosX < -self.ROAD_WIDTH/2)then -- 在目标左侧
        self.roadPosX = self.roadPosX + roadSpeed*dt
    else
        self.roadGoalPosX = math.random(self.ROAD_WIDTH/2,G_VisibleSizeWidth-self.ROAD_WIDTH/2) -- 重新生成目标位置
    end

    self.testGoal:setPositionX(self.roadPosX)

    local function getRandomPos(isLeft)
        if(isLeft==1)then --在左侧生成
            local first = (G_VisibleSizeWidth - self.clipperSize.width)/2+self.enemyWidth/2
            local second = self.roadPosX-self.ROAD_WIDTH/2-self.enemyWidth/2
            return math.random(math.min(first,second),math.max(first,second))
        else -- 在右侧生成
            local first = self.roadPosX+self.ROAD_WIDTH/2+self.enemyWidth/2
            local second = G_VisibleSizeWidth-(G_VisibleSizeWidth - self.clipperSize.width)/2-self.enemyWidth/2
            return math.random(math.min(first,second),math.max(first,second))
        end
    end

    if(type==1)then
        if(self.roadPosX<=G_VisibleSizeWidth/2)then --路径在左侧
            if(math.random()>0.75)then
                return getRandomPos(1)
            else
                return getRandomPos(0)
            end
        elseif(self.roadPosX>G_VisibleSizeWidth/2)then --路径在右侧
            if(math.random()>0.75)then
                return getRandomPos(0)
            else
                return getRandomPos(1)
            end
        end
    elseif(type==2)then
        return self.roadPosX
    end
end

function greatRouteFleetGoDialog:showCompleted()
    G_hideAllCommonDialog(self)
end


function greatRouteFleetGoDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil

    G_displayAllCommonDialog()

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/fleetgo_bg.jpg")
end