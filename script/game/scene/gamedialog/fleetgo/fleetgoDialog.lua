fleetgoDialog=commonDialog:new()

function fleetgoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.enemies = {}
    self.rewards = {}
    self.gameState = 0 -- 1为游戏中,2为奖励时间,3为进入奖励时间,4为离开奖励时间,5倒计时状态
    self.countdownSps={}
    self.isInit = false
    self.debugMode = 0 --1本地无限玩,无法领奖 2连接服务器有次数限制,奖励正常

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/fleetgo.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc;
end

function fleetgoDialog:initTableView()
    self.panelLineBg:setVisible(false)
    self.size = CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-73)

    self.scrollLayer = CCLayer:create()
    self.scrollLayer:setVisible(true)
    -- self.scrollLayer:setContentSize(self.size)
    self.scrollLayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.scrollLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-4,false)
    self.scrollLayer:setTouchPriority(-(self.layerNum-1)*20-4)
    self.scrollLayer:setPosition(0,0)
    self.bgLayer:addChild(self.scrollLayer)

    self:showGuide()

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
        -- xxBkg1:setScaleX(G_VisibleSizeWidth/xxBkg1:getContentSize().width)
        -- xxBkg1:setScaleY(self.clipperSize.height/xxBkg1:getContentSize().height)
        xxBkg1:setPosition(ccp(self.clipperSize.width*0.5, 0))
        clipper:addChild(xxBkg1)
        self.xxBkg1 = xxBkg1

        xxBkg2:setAnchorPoint(ccp(0.5,0))
        -- xxBkg2:setScaleX(G_VisibleSizeWidth/xxBkg2:getContentSize().width)
        -- xxBkg2:setScaleY(self.clipperSize.height/xxBkg2:getContentSize().height)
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

function fleetgoDialog:showGuide()
    local fleetgoOpenTime=CCUserDefault:sharedUserDefault():getIntegerForKey("fleetgo_open_time")
    if(G_isToday(fleetgoOpenTime)==false)then
        local td = fleetgoGuideDialog:new()
        td:init(self.layerNum+1)
        CCUserDefault:sharedUserDefault():setIntegerForKey("fleetgo_open_time",base.serverTime)
        CCUserDefault:sharedUserDefault():flush()
    end
end

function fleetgoDialog:playShipStartAction()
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

function fleetgoDialog:close()
    if(self.gameState~=0)then
        self:gameStop()
    else
        self:close2()
    end
end

function fleetgoDialog:updateUI()
    local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
    self.leftLb:setString(base.playnum.."/"..acVo.playLimit)
    self.weekHighScoreLb:setString(getlocal("fleet_go_week_high_score",{math.floor(acVo.weekHighScore)}))
    self.overPlayerLb:setString(getlocal("fleet_go_over_player",{math.floor(acVo.overPlayer*100)}))
end

function fleetgoDialog:initUI()
    self.UILayer = CCLayer:create()
    self.bgLayer:addChild(self.UILayer,1)
    self.UILayerLeft = CCLayer:create()
    self.bgLayer:addChild(self.UILayerLeft,1)
    self.UILayerRight = CCLayer:create()
    self.bgLayer:addChild(self.UILayerRight,1)
    local acVo = dailyActivityVoApi:getActivityVo("fleetgo")

    local function gameStartCallback()
        if(self.debugMode==1)then
            self:gameStart()
            return 
        end

        if(base.playnum>=acVo.playLimit)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("fleet_go_no_time"),30)
            return
        end

        self.gameStartBtn:setEnabled(false)
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                print_r(sData,"fleetgo_start")
                local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
                acVo:updateData(sData.data)

                self:gameStart()
            end
        end
        socketHelper:fleetgo_start(callback)
    end
    local gameStartBtn=GetButtonItem("fleetgo_start1.png","fleetgo_start2.png","fleetgo_start1.png",gameStartCallback,6,getlocal("fleet_go_start"),G_getLS(40,30),7)
    gameStartBtn:setAnchorPoint(ccp(1,0))
    self.gameStartBtn = gameStartBtn
    local gameStartMenu=CCMenu:createWithItem(gameStartBtn)
    gameStartMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    gameStartMenu:setPosition(ccp(G_VisibleSizeWidth-25,30))
    self.UILayerRight:addChild(gameStartMenu)

    local leftLb = GetTTFLabel(base.playnum.."/"..acVo.playLimit,20)
    leftLb:setAnchorPoint(ccp(0.5,0.5))
    leftLb:setPosition(ccp(G_VisibleSizeWidth-50+2, 52))
    self.UILayerRight:addChild(leftLb)
    self.leftLb = leftLb
    leftLb:setColor(G_ownedColor)

    -- local function gameSettingCallback()
    --     local td = acfleetgoSettingDialog:new()
    --     td:init(self.layerNum+1)
    -- end
    -- local gameSettingBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",gameSettingCallback,6,"设置",22,7)
    -- gameSettingBtn:setAnchorPoint(ccp(0.5,0.5))
    -- local gameSettingMenu=CCMenu:createWithItem(gameSettingBtn)
    -- gameSettingMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    -- gameSettingMenu:setPosition(ccp(G_VisibleSizeWidth/2,100))
    -- self.UILayer:addChild(gameSettingMenu)
    -- self.gameSettingMenu = gameSettingMenu

    local function rankCallback()  
        local function fleetgoRankCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                print_r(sData,"fleetgo_rank")
                local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
                acVo:updateData(sData.data)

                local td=fleetgoRankDialog:new()
                local tbArr={getlocal("RankScene_power"),getlocal("RankScene_star"),getlocal("military_rank_battlePoint")}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("rank"),false,self.layerNum+1)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
        end
        socketHelper:fleetgo_rank(fleetgoRankCallback)
    end
    local rankBtn=GetButtonItem("fleetgo_rank_btn1.png","fleetgo_rank_btn2.png","fleetgo_rank_btn1.png",rankCallback,6,"",22,7)
    rankBtn:setAnchorPoint(ccp(0,0))
    local rankMenu=CCMenu:createWithItem(rankBtn)
    rankMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    rankMenu:setPosition(ccp(30,30))
    self.UILayerLeft:addChild(rankMenu)

    local function rewardCallback()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                print_r(sData,"fleetgo_tasklist")
                local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
                acVo:updateData(sData.data)

                local td = fleetgoRewardDialog:new()
                td:init(self.layerNum+1)
            end
        end
        socketHelper:fleetgo_tasklist(callback) 
    end
    local highScoreBg=LuaCCSprite:createWithSpriteFrameName("fleetgo_left_top_bg.png",rewardCallback)
    highScoreBg:setAnchorPoint(ccp(0,1))
    highScoreBg:setTouchPriority(-(self.layerNum-1)*20-4)
    self.UILayerLeft:addChild(highScoreBg)
    highScoreBg:setPosition(19,G_VisibleSizeHeight-95)

    local weekHighScoreLb=GetTTFLabelWrap(getlocal("fleet_go_week_high_score",{math.floor(acVo.weekHighScore)}),G_getLS(20,16),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    weekHighScoreLb:setAnchorPoint(ccp(0,1))
    weekHighScoreLb:setPosition(ccp(25,G_VisibleSizeHeight-105))
    self.UILayerLeft:addChild(weekHighScoreLb)
    self.weekHighScoreLb = weekHighScoreLb
    weekHighScoreLb:setColor(G_ownedColor)

    local topMidBg=LuaCCScale9Sprite:createWithSpriteFrameName("fleetgo_common_bg.png",CCRect(8,8,52,52),function () end)
    topMidBg:setContentSize(CCSizeMake(360,70))
    topMidBg:setAnchorPoint(ccp(0.5,1))
    topMidBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95))
    self.UILayer:addChild(topMidBg)
    self.topMidBg = topMidBg

    local distanceLb = GetTTFLabel(getlocal("fleet_go_day_high_score",{acVo.dayHighScore}),G_getLS(20,18))
    distanceLb:setAnchorPoint(ccp(0.5,0.5))
    distanceLb:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-115))
    self.UILayer:addChild(distanceLb)
    self.distanceLb = distanceLb
    distanceLb:setColor(G_PropertyColor23)

    local overPlayerLb = GetTTFLabel(getlocal("fleet_go_over_player",{math.floor(acVo.overPlayer*100)}),20)
    overPlayerLb:setAnchorPoint(ccp(0.5,0.5))
    overPlayerLb:setPosition(ccp(G_VisibleSizeWidth/2, self.distanceLb:getPositionY()-25))
    self.UILayer:addChild(overPlayerLb)
    self.overPlayerLb = overPlayerLb

    local function clickBoxHandler()
        G_showReward(acVo.pool,self.layerNum+1,CCSizeMake(600,800),true,getlocal("fleet_go_reward_title"),getlocal("fleet_go_reward_pool_desc"))
    end
    local topRightBg=LuaCCScale9Sprite:createWithSpriteFrameName("fleetgo_common_bg.png",CCRect(8,8,52,52),clickBoxHandler)
    topRightBg:setContentSize(CCSizeMake(100,70))
    topRightBg:setTouchPriority(-(self.layerNum-1)*20-2)
    topRightBg:setAnchorPoint(ccp(1,1))
    topRightBg:setPosition(ccp(G_VisibleSizeWidth-28,G_VisibleSizeHeight-95))
    self.UILayerRight:addChild(topRightBg)
        
    local boxSp=CCSprite:createWithSpriteFrameName("fleetgo_reward1.png")
    boxSp:setAnchorPoint(ccp(0.5,1))
    boxSp:setPosition(G_VisibleSizeWidth-77,G_VisibleSizeHeight-100)
    self.UILayerRight:addChild(boxSp)
    self.rewardFrameTime = 0 --记录距离上次生成奖励的时间,为了使所有奖励帧动画一致用
    self:setRewardAction(boxSp,1)

    local function clickLogHandler()
        local function getReportLogCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.report ==nil or #sData.data.report ==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                    do return end
                end

                local record={}
                if sData.data.report then
                    for k,v in pairs(sData.data.report) do
                        local desc = getlocal("fleet_go_rank_desc_list",{v[3]})
                        local reward=FormatItem(v[2])
                        local colorTb={nil,G_ColorYellowPro,nil}
                        table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                    end
                end
                local function sortFunc(a,b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time)>tonumber(b.time)
                    end
                end
                table.sort(record,sortFunc)
                local recordCount=SizeOfTable(record)
                if recordCount==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("fleet_go_report_title"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:fleetgo_report(getReportLogCallback)
    end
    local logSp=GetButtonItem("fleetgo_report1.png","fleetgo_report2.png","fleetgo_report1.png",clickLogHandler,6,"",22,7)
    logSp:setAnchorPoint(ccp(0,0))
    local logMenu=CCMenu:createWithItem(logSp)
    logMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    logMenu:setPosition(ccp(30,110))
    self.UILayerLeft:addChild(logMenu)

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={getlocal("fleet_go_notice4",{acVo.doubleTime[1][1],acVo.doubleTime[1][2],acVo.doubleTime[2][1],acVo.doubleTime[2][2]})," ",getlocal("fleet_go_notice3")," ",getlocal("fleet_go_notice2",{acVo.vipLimit})," ",getlocal("fleet_go_notice1")," "}
        local tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}      
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("fleetgo_info.png","fleetgo_info_down.png","fleetgo_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-60,210))
    self.UILayerRight:addChild(menuDesc)

    -- if(G_curPlatName()=="0")then
    --     self.startTime = 0
    --     local timeLb = GetTTFLabel("0m0s",25)
    --     timeLb:setAnchorPoint(ccp(0.5,0.5))
    --     timeLb:setPosition(ccp(G_VisibleSizeWidth/2,50))
    --     self.bgLayer:addChild(timeLb,1)
    --     self.timeLb = timeLb
    -- end
end

function fleetgoDialog:playUIAction()
    local moveLeft = CCMoveBy:create(0.5,CCPointMake(-300,0))
    local moveRight = CCMoveBy:create(0.5,CCPointMake(300,0))

    self.UILayerLeft:runAction(moveLeft)
    self.UILayerRight:runAction(moveRight)
end

function fleetgoDialog:initGameData()
    local acVo = dailyActivityVoApi:getActivityVo("fleetgo")

    self.ENEMY_CD = acVo.ENEMY_CD --像素/个
    self.REWARD_CD = acVo.REWARD_CD --像素/个
    self.SPEED_UP_DISTANCE = acVo.SPEED_UP_DISTANCE -- 每x像素加速一次
    self.SPEED_UP_NUM = acVo.SPEED_UP_NUM --每次提速 像素/秒
    self.ROAD_WIDTH = acVo.ROAD_WIDTH
    self.speed = acVo.SPEED --(初)速度 像素/秒
    self.REWARD_TIME_DISTANCE =acVo.REWARD_TIME_DISTANCE --每x像素进入奖励路段
    self.REWARD_TIME_STR = acVo.REWARD_TIME_STR
    
    self.rewardTimes = 0 --已进入奖励段次数
    self.rewardLineIdx = 0 --奖励段行索引
    self.REWARD_TIME_CD = 100 -- 奖励段每行距离 像素
    self.rewardTimeCD = self.REWARD_TIME_CD

    self.distance = 0
    self.speedUpTimes = 0 --已加速次数
    self.enemyCD = self.ENEMY_CD
    self.rewardCD = self.REWARD_CD
    self.goalSpeed = 0 -- 目标速度,进入/离开奖励段时使用
    self.speedChangeSpeed = 0 -- 进入/离开奖励段时的加速度 像素/秒

    self.enemyWidth = 90
    self.roadPosX = G_VisibleSizeWidth/2
    self.roadGoalPosX = math.random(self.ROAD_WIDTH/2,G_VisibleSizeWidth-self.ROAD_WIDTH/2)

    self.coinNum = 0 -- 金币数
    self.hp = 1
    if(playerVoApi:getVipLevel()>=acVo.vipLimit)then
        self.hp = 2
    end
    self.itemNum = acVo.itemLimit
    self.startTime = base.serverTime

    -- self.UPDATE_FRAME_CD = 1 
    -- self.updateFrameCD = self.UPDATE_FRAME_CD
    self.SET_STRING_FRAME_CD = 10 --每隔x帧调用一次消耗性能的接口
    self.setStringFrameCD = self.SET_STRING_FRAME_CD
    self.BOUNDINGBOX_FRAME_CD = 3
    self.boundingBoxFrameCD = self.BOUNDINGBOX_FRAME_CD
    -- self.TOUCH_FRAME_CD = 1 
    -- self.touchFrameCD = self.TOUCH_FRAME_CD
    
    -- self.dt = 0
end

function fleetgoDialog:gameStart()
    local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
    acVo.isFromBackground = false 
    acVo.isPlaying = true 
    self.gameState = 5 
    -- base.isPlayingFleetGo = 1
    -- base.pauseSync=true
    -- collectgarbage("stop")
    collectgarbage("setpause", 100)
    collectgarbage("setstepmul", 100)
    -- self.UILayer:setPositionX(100000)
    -- self.gameSettingMenu:setPositionX(100000)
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

    self.distanceLb:setPositionY(G_VisibleSizeHeight-130)
    self.overPlayerLb:setVisible(false)
end

function fleetgoDialog:gameStop(isFromBackground)
    -- collectgarbage("restart")
    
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

    -- base.isPlayingFleetGo = 0
    -- base.pauseSync=false
    self.gameState = 0 
    local distance = (self.distance/100)-(self.distance/100)%0.01
    self.ship:setVisible(false)

    for i = #self.countdownSps , 1, -1 do
        self.countdownSps[i]:removeFromParentAndCleanup(true)
    end
    self.countdownSps={}

    local function gameStopCallback(reward)
        local function playCallback()
            if(isFromBackground and isFromBackground==1)then
            else
                local td = fleetgoOverDialog:new()
                td:init(distance,reward,self.layerNum+1,GetTimeForItemStr(base.serverTime-self.startTime))
            end
            -- self.UILayer:setPositionX(0)
            -- self.gameSettingMenu:setPositionX(G_VisibleSizeWidth/2)
            self.UILayerLeft:setPositionX(0)
            self.UILayerRight:setPositionX(0)
            self.gameStartBtn:setEnabled(true)

            self.topMidBg:setScale(1)
            self.distanceLb:setVisible(true)

            self.distanceLb:setPositionY(G_VisibleSizeHeight-115)
            self.overPlayerLb:setVisible(true)

            local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
            self.distanceLb:setString(getlocal("fleet_go_day_high_score",{acVo.dayHighScore}))
        end
        self:playBomb(self.ship:getPositionX(),self.ship:getPositionY(),playCallback)

        local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
        acVo.isPlaying = false 
        if(acVo.needSyncData==true)then
            acVo.needSyncData = false
            G_SyncData()
        end
    end

    if(self.debugMode==1)then
        gameStopCallback()
        return
    end

    if(isFromBackground and isFromBackground==1)then
        gameStopCallback()
    else
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                print_r(sData,"fleetgo_over")
                local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
                acVo:updateData(sData.data)

                base.playnum = base.playnum+1
                self:updateUI()
                gameStopCallback(sData.data.reward)

                local award = FormatItem(sData.data.reward)
                for k,obj in pairs(award) do
                    G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                end
            end
        end
        socketHelper:fleetgo_over(distance,self.coinNum,callback)
    end
end

function fleetgoDialog:touchEvent(fn,x,y,touch)
    if(self.gameState~=0 and self.gameState~=5 and self.isInit==true)then
    else
        return
    end

    local pos = ccp(0,0)
    local rect = self.size
    -- print("x,y",x,y)
    if fn=="began" then
        if(x>pos.x and y>pos.y and x<(pos.x+rect.width) and y<(pos.y+rect.height))then
            self.previousPos = ccp(x,y)
            self.originX = self.scrollLayer:getPositionX()
            return true
        end
        return false
    elseif fn=="moved" then
        -- self.touchFrameCD = self.touchFrameCD - 1 
        -- if(self.touchFrameCD<1)then
        --     self.touchFrameCD = self.TOUCH_FRAME_CD
        -- else
        --     return
        -- end
         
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

function fleetgoDialog:setRewardAction(sp,isUI)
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

function fleetgoDialog:setEnemyAction(sp)
    -- local moveUp = CCMoveBy:create(0.5,CCPointMake(0,math.random(5)))
    -- local moveDown = CCMoveBy:create(0.5,CCPointMake(0,-math.random(5)))
    -- local seq=CCSequence:createWithTwoActions(moveUp,moveDown)
    -- local repeatMove = CCRepeatForever:create(seq)
    -- sp:runAction(repeatMove)

    local moveLeft = CCMoveBy:create(1,CCPointMake(-math.random(5),0))
    local moveRight = CCMoveBy:create(1,CCPointMake(math.random(5),0))
    local seq=CCSequence:createWithTwoActions(moveLeft,moveRight)
    local repeatMove = CCRepeatForever:create(seq)
    sp:runAction(repeatMove)
end

function fleetgoDialog:tick()
    local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
    if(acVo.isFromBackground==true and self.gameState~=0)then 
        acVo.isFromBackground = false 
        self:gameStop(1)
    end
end

-- showType 0隐藏 1显示
function fleetgoDialog:playDistanceLbAction(showType)
    if(showType==0)then
        self.isShowDistanceLbAction = false --显示航行距离的开关,每隐藏后只显示一次
        self.distanceLb:setVisible(false)
        local scale = CCScaleTo:create(0.3,0,1)
        self.topMidBg:runAction(scale)
    elseif(showType==1)then
        self.isShowDistanceLbAction = true
        self.distanceLb:setVisible(true)
        local scale = CCScaleTo:create(0.3,1,1)
        self.topMidBg:runAction(scale)
    end
end

function fleetgoDialog:fastTick(dt)
    if(dt<=0 or dt>=1)then
        return 
    end

    if(self.isInit==false)then
        return
    end

    self.setStringFrameCD = self.setStringFrameCD - 1 
    local setStringChangeFlag = 0 -- 1则调用耗性能的接口,0则不调用
    if(self.setStringFrameCD<1)then
        self.setStringFrameCD = self.SET_STRING_FRAME_CD
        setStringChangeFlag = 1
    end

    -- self.updateFrameCD = self.updateFrameCD - 1 
    -- local updateChangeFlag = 0 -- 1则调用耗性能的接口,0则不调用
    -- if(self.updateFrameCD<1)then
    --     self.updateFrameCD = self.UPDATE_FRAME_CD
    --     updateChangeFlag = 1
    -- end

    self.boundingBoxFrameCD = self.boundingBoxFrameCD - 1 
    local boundingboxChangeFlag = 0 -- 1则调用耗性能的接口,0则不调用
    if(self.boundingBoxFrameCD<1)then
        self.boundingBoxFrameCD = self.BOUNDINGBOX_FRAME_CD
        boundingboxChangeFlag = 1
    end

    -- if(updateChangeFlag==1)then
    --     dt = dt + self.dt -- 因为改成不是每帧都会处理,所以要加上缓存的dt时间 
    -- else
    --     self.dt = self.dt + dt
    --     return
    -- end
    
    local speed = self.speed
    -- print(speed)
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
            self.distanceLb:setString(getlocal("fleet_go_distance",{distanceStr}))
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
                self.distanceLb:setString(getlocal("fleet_go_distance",{distanceStr}))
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

        -- if(G_curPlatName()=="0")then
            -- self.timeLb:setString(GetTimeForItemStr(base.serverTime-self.startTime))
        -- end
    end

    -- self.dt = 0
    -- self.distanceLb:setString(self.speed.." "..self.distance)
end

function fleetgoDialog:playScreenShake()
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

function fleetgoDialog:playBomb(x,y,callback)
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

function fleetgoDialog:playCountdownAction()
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

function fleetgoDialog:initCoinGetAction(x,y)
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
function fleetgoDialog:getRoadPos(dt,type)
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

--用户处理特殊需求,没有可以不写此方法
function fleetgoDialog:doUserHandler()
end

function fleetgoDialog:dispose()
    -- base.isPlayingFleetGo = 0
    -- base.pauseSync=false
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/fleetgo.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/fleetgo.png")
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self=nil
end

-------------------------------------------------------------------
fleetgoGuideDialog=smallDialog:new()

function fleetgoGuideDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function fleetgoGuideDialog:init(layerNum)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHander)
    self.dialogLayer=CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(590,580)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    -- 背景遮罩
    local function touchLuaSpr()
        self:close()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local titleLb = GetTTFLabel(getlocal("shuoming"),35)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(visibleSizeWidth/2, visibleSizeHeight-45))
    self.bgLayer:addChild(titleLb)

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

    local pics={"fleetgo_guide1","fleetgo_guide2","fleetgo_guide3"}
    for i=1,3 do
        local boxSp=CCSprite:createWithSpriteFrameName(pics[i]..".png")
        boxSp:setAnchorPoint(ccp(0.5,1))
        boxSp:setPosition(120+(i-1)*180,visibleSizeHeight-70-90)
        self.bgLayer:addChild(boxSp)

        local titleLb = GetTTFLabelWrap(getlocal("fleet_go_guide_desc"..i),20,CCSizeMake(140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        titleLb:setAnchorPoint(ccp(0.5,1))
        titleLb:setPosition(ccp(120+(i-1)*180, visibleSizeHeight-70-190-90))
        self.bgLayer:addChild(titleLb)
    end

    local function gameSettingCallback()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local confirmBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",gameSettingCallback,6,getlocal("confirm"),22,7)
    confirmBtn:setAnchorPoint(ccp(0.5,0.5))
    local confirmMenu=CCMenu:createWithItem(confirmBtn)
    confirmMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    confirmMenu:setPosition(ccp(visibleSizeWidth/2,80))
    self.bgLayer:addChild(confirmMenu)
end

-------------------------------------------------------------------

fleetgoOverDialog=smallDialog:new()

function fleetgoOverDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function fleetgoOverDialog:init(distance,reward,layerNum,time)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true
    self.reward = FormatItem(reward)

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHander)
    self.dialogLayer=CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(640,G_VisibleSizeHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    dialogBg:setOpacity(0)

    -- 背景遮罩
    local function touchLuaSpr()
        -- self:close()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local bg1=CCSprite:createWithSpriteFrameName("fleetgo_over_bg1.png")
    bg1:setAnchorPoint(ccp(0.5,0.5))
    bg1:setPosition(visibleSizeWidth/2,visibleSizeHeight-190)
    self.bgLayer:addChild(bg1) 

    local titleLb = GetTTFLabel(getlocal("fleet_go_over_title"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(visibleSizeWidth/2, visibleSizeHeight-190))
    self.bgLayer:addChild(titleLb)

    local bg2=CCSprite:createWithSpriteFrameName("fleetgo_over_bg2.png")
    bg2:setAnchorPoint(ccp(0.5,0.5))
    bg2:setPosition(visibleSizeWidth/2,visibleSizeHeight-260)
    self.bgLayer:addChild(bg2) 
    bg2:setScale(2)

    local kmLb = GetTTFLabel(distance.."KM",35)
    kmLb:setAnchorPoint(ccp(0.5,0.5))
    kmLb:setPosition(ccp(visibleSizeWidth/2, visibleSizeHeight-260))
    self.bgLayer:addChild(kmLb)
    kmLb:setColor(G_PropertyColor23)

    local bg3=LuaCCScale9Sprite:createWithSpriteFrameName("fleetgo_over_bg3.png",CCRect(241, 33, 159, 4),touchHander)
    bg3:setContentSize(CCSizeMake(640,visibleSizeHeight-280-195))
    bg3:setAnchorPoint(ccp(0.5,1))
    bg3:setPosition(visibleSizeWidth/2,visibleSizeHeight-280)
    self.bgLayer:addChild(bg3) 

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(400,visibleSizeHeight-240-320),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(110,240))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    if(next(self.reward)==nil)then
        local noRewardLb = GetTTFLabelWrap(getlocal("fleet_go_no_reward"),G_getLS(25,20),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noRewardLb:setAnchorPoint(ccp(0.5,0.5))
        noRewardLb:setPosition(ccp(visibleSizeWidth/2, visibleSizeHeight/2))
        self.bgLayer:addChild(noRewardLb)
    end

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        G_showRewardTip(self.reward,true)
        self:close()
    end
    local closeBtnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",close,nil,getlocal("confirm"),G_t8)
    closeBtnItem:setPosition(0,0)
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(visibleSizeWidth/2,160))
    self.bgLayer:addChild(self.closeBtn)

    if(G_curPlatName()=="0")then
        local timeLb = GetTTFLabel(time,25)
        timeLb:setAnchorPoint(ccp(0.5,0.5))
        timeLb:setPosition(ccp(visibleSizeWidth/2, 50))
        self.bgLayer:addChild(timeLb)
    end
end


function fleetgoOverDialog:eventHandler(handler,fn,idx,cel)
    local size = CCSizeMake(400,160)
    if fn=="numberOfCellsInTableView" then
        if(next(self.reward)==nil)then
            return 0
        end
        local num = math.floor(#self.reward/3)
        if(#self.reward%3>0)then --是否有未满格的最后一行
            num = num + 1
        end
        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        local num = 3
        --判断当前行是否为未满格的最后一行
        if(#self.reward%3>0 and (idx+1)==math.floor(#self.reward/3)+1)then
            num = #self.reward%3
        end

        for j=1,num do
            local icon,iconScale=G_getItemIcon(self.reward[idx*3+j],100,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(20+(j-1)*140,160/2+10))
            cell:addChild(icon)

            local numLabel=GetTTFLabel("x"..FormatNumber(self.reward[idx*3+j].num),18/iconScale)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-10,0)
            icon:addChild(numLabel,1)

            local nameLb=GetTTFLabelWrap(self.reward[idx*3+j].name,20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0.5,1))
            nameLb:setPosition(70+(j-1)*140,30)
            cell:addChild(nameLb,1)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

-------------------------------------------------------------------
fleetgoRewardDialog=smallDialog:new()

function fleetgoRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function fleetgoRewardDialog:init(layerNum)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHander)
    self.dialogLayer=CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(590,680)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    -- 背景遮罩
    local function touchLuaSpr()
        self:close()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40,self.bgLayer:getContentSize().height-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(0)

    local titleLb = GetTTFLabel(getlocal("fleet_go_reward_title"),35)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(visibleSizeWidth/2, visibleSizeHeight-45))
    self.bgLayer:addChild(titleLb)

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)
end


function fleetgoRewardDialog:eventHandler(handler,fn,idx,cel)
    local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
    local achievement = acVo.achievement
    local size = CCSizeMake(550,140)
    if fn=="numberOfCellsInTableView" then
        return #achievement
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local data = acVo.tasklist[achievement[idx+1][1].type]

        local award = FormatItem(achievement[idx+1][data.p].reward,nil,true)
        local icon,iconScale=G_getItemIcon(award[1],size.height-40,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-5)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(40,size.height/2)
        cell:addChild(icon)

        local numLabel=GetTTFLabel("x"..award[1].num,18/iconScale)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(icon:getContentSize().width-10,0)
        icon:addChild(numLabel,1)

        local bg=LuaCCScale9Sprite:createWithSpriteFrameName("fleetgo_common_bg.png",CCRect(8,8,52,52),function () end)
        bg:setContentSize(size)
        -- bg:setAnchorPoint(ccp(1,1))
        bg:setPosition(ccp(size.width/2,size.height/2))
        cell:addChild(bg)

        local lb = GetTTFLabelWrap(getlocal("fleet_go_reward_desc"..idx+1,{data.con}),20,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0,0.5))
        lb:setPosition(ccp(160, size.height/2))
        cell:addChild(lb)
        lb:setColor(G_subTitleColor)

        local btnStr = getlocal("ac_anniversary2_btn_get")
        if(data.r==2)then
            btnStr = getlocal("ac_anniversary2_btn_got")
        end

        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)

            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    print_r(sData,"fleetgo_taskreward")
                    local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
                    acVo:updateData(sData.data)

                    local reward = FormatItem(sData.data.reward)
                    for k,obj in pairs(reward) do
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    G_showRewardTip(reward,true)
                    self.tv:reloadData()
                end
            end
            socketHelper:fleetgo_taskreward(achievement[idx+1][1].type,data.p,callback)
        end
        local btnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",listBtnCallback,nil,btnStr,G_t8)
        btnItem:setScaleX(145/btnItem:getContentSize().width)
        btnItem:setScaleY(63/btnItem:getContentSize().height)
        local btnMenu=CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(470,56))
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5);
        cell:addChild(btnMenu)
        if(data.r==0 or data.r==2)then
            btnItem:setEnabled(false)
        end

        local numLb = GetTTFLabel(math.min(math.floor(data.cur),data.con).."/"..data.con,20)
        numLb:setAnchorPoint(ccp(0.5,0.5))
        numLb:setPosition(ccp(470, 110))
        cell:addChild(numLb)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end
-------------------------------------------------------------------
fleetgoRankDialog=commonDialog:new()

function fleetgoRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.cellHeight = 67

    return nc;
end

function fleetgoRankDialog:initTableView()
    local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
    self.reportTb=acVo.report

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40,self.bgLayer:getContentSize().height-300),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,35))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={" ",getlocal("fleet_go_rank_notice3")," ",getlocal("fleet_go_rank_notice2")," ",getlocal("fleet_go_rank_notice1")," "}
        local tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}      
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(60,G_VisibleSizeHeight-220))
    self.bgLayer:addChild(menuDesc)
 
    local descLb = GetTTFLabel(getlocal("fleet_go_rank_desc1"),22)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-220))
    self.bgLayer:addChild(descLb)
    self.descxLb=descLb

    local function clkBtnState(idx)
        local btn1
        local btn2

        if idx==0 then
            btn1=self.btn2
            btn2=self.btn1
         else
            btn1=self.btn1
            btn2=self.btn2
         end

        -- btn2:setEnabled(false)
        local tabBtnLabel1=tolua.cast(btn2:getChildByTag(31),"CCLabelTTF")
        tabBtnLabel1:setColor(G_tabTitleColorSelected)

        -- btn1:setEnabled(true)
        local tabBtnLabel2=tolua.cast(btn1:getChildByTag(31),"CCLabelTTF")
        tabBtnLabel2:setColor(G_tabTitleColorUnselected)
    end

    local function tabClk(idx)
        clkBtnState(idx)
        if idx==0 then
            self.reportTb=acVo.report
            self.descxLb:setString(getlocal("fleet_go_rank_desc1"))
        else
            self.reportTb=acVo.report1
            self.descxLb:setString(getlocal("fleet_go_rank_desc2"))
        end
        if self.tv then
            self.tv:reloadData()
        end
    end

    local picNamex,picNameDownx = G_getTabPicName(1)
    local btnItem1=GetButtonItem(picNamex,picNameDownx,picNameDownx,tabClk,0,getlocal("fleet_go_rank_desc1"),25,31)
    btnItem1:setAnchorPoint(ccp(0.5,1))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,G_VisibleSizeHeight-80))
    self.bgLayer:addChild(btn1)
    self.btn1=btnItem1

    local btnItem2=GetButtonItem(picNamex,picNameDownx,picNameDownx,tabClk,1,getlocal("fleet_go_rank_desc2"),25,31)
    btnItem2:setAnchorPoint(ccp(0.5,1))
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,G_VisibleSizeHeight-80))
    self.bgLayer:addChild(btn2)
    self.btn2=btnItem2

    clkBtnState(0)
end

function fleetgoRankDialog:eventHandler(handler,fn,idx,cel)
    local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
    local data = self.reportTb or {}
    if fn=="numberOfCellsInTableView" then
        return #data
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(G_VisibleSizeWidth-40,self.cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local function cellClick1()   
        end
        -- if idx==0 then
        --     backSprie =LuaCCSprite:createWithSpriteFrameName("newRankSelfItemBg.png",cellClick1)
        -- else
        if idx==0 then
            backSprie =LuaCCSprite:createWithSpriteFrameName("newRank1ItemBg.png",cellClick1)
        elseif idx==1 then
            backSprie =LuaCCSprite:createWithSpriteFrameName("newRank2ItemBg.png",cellClick1)
        elseif idx==2 then
            backSprie =LuaCCSprite:createWithSpriteFrameName("newRank3ItemBg.png",cellClick1)
        else
            backSprie =LuaCCSprite:createWithSpriteFrameName("newRankItemBg.png",cellClick1)
        end
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0.5,1))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)
        backSprie:setPosition(ccp((G_VisibleSizeWidth-40)/2,self.cellHeight))
        
        local height=backSprie:getContentSize().height/2
        local widthSpace=50
        
        local rankStr=idx+1
        local nameStr=data[idx+1][4]
        local levelStr=data[idx+1][3]
        -- local valueStr=data[idx+1][1]
        
        local rankLabel=GetTTFLabel(rankStr,G_t6)
        rankLabel:setPosition(widthSpace,height)
        cell:addChild(rankLabel,2)
        
        local rankSp
        if tonumber(rankStr)==1 then
            rankSp=CCSprite:createWithSpriteFrameName("top1.png")
        elseif tonumber(rankStr)==2 then
            rankSp=CCSprite:createWithSpriteFrameName("top2.png")
        elseif tonumber(rankStr)==3 then
            rankSp=CCSprite:createWithSpriteFrameName("top3.png")
        end
        if rankSp then
            rankSp:setPosition(ccp(widthSpace,height))
            backSprie:addChild(rankSp,3)
            rankLabel:setVisible(false)
        end

        local nameLabel=GetTTFLabel(nameStr,G_t6)
        nameLabel:setColor(G_ColorWhite)
        nameLabel:setPosition(widthSpace+150,height)
        cell:addChild(nameLabel,2)

        local levelLabel=GetTTFLabelWrap(getlocal("fleet_go_rank_desc_list",{levelStr}),G_t6,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        levelLabel:setAnchorPoint(ccp(0,0.5))
        levelLabel:setPosition(widthSpace+150*2,height)
        cell:addChild(levelLabel,2)

        -- local valueLabel=GetTTFLabel(FormatNumber(valueStr),G_t6)
        -- valueLabel:setPosition(widthSpace+150*3,height)
        -- cell:addChild(valueLabel,2)

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function fleetgoRankDialog:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self=nil
end

-------------------------------------------------------------------
acfleetgoSettingDialog=smallDialog:new()

function acfleetgoSettingDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acfleetgoSettingDialog:init(layerNum)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touchHander)
    self.dialogLayer=CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(580,6*150)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    -- 背景遮罩
    local function touchLuaSpr()
        self:close()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    --------------------------------------------------

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    --------------------------------------------------
    local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
    local function getValue(type)
        if(type==1)then
            return acVo.ENEMY_CD
        elseif(type==2)then
            return acVo.REWARD_CD
        elseif(type==3)then
            return acVo.SPEED
        elseif(type==4)then
            return acVo.SPEED_UP_DISTANCE
        elseif(type==5)then
            return acVo.SPEED_UP_NUM
        elseif(type==6)then
            return acVo.ROAD_WIDTH
        end
    end
    local function setValue(type,value)
        if(type==1)then
            acVo.ENEMY_CD = value
        elseif(type==2)then
            acVo.REWARD_CD = value
        elseif(type==3)then
            acVo.SPEED = value
        elseif(type==4)then
            acVo.SPEED_UP_DISTANCE = value
        elseif(type==5)then
            acVo.SPEED_UP_NUM = value
        elseif(type==6)then
            acVo.ROAD_WIDTH = value
        end
    end

    local descStr = {"敌人生成CD(像素/秒)","奖励生成CD(像素/秒)","初速度(像素/秒)","每次提速距离(像素)","每次提速速度(像素/秒)","行进道路宽度(像素)"}
    local sliderData = {{0,2000},{0,2000},{0,2000},{0,10000},{0,200},{0,300}}

    -- self.ENEMY_CD = 100 --1
    -- self.REWARD_CD = 500 --2
    -- self.SPEED = 100 --3
    -- self.SPEED_UP_DISTANCE = 1000 -- 4
    -- self.SPEED_UP_NUM = 30 --5
    -- self.ROAD_WIDTH = 100 --6
    local function addSlider(yPos,type)
        local descLb=GetTTFLabel(descStr[type],20)
        descLb:setPosition(visibleSizeWidth/2-100,visibleSizeHeight-yPos+50);
        self.bgLayer:addChild(descLb,2);

        local bgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_Bg.png");
        bgSp:setAnchorPoint(ccp(0.5,0.5));
        bgSp:setPosition(480+(570/2-63)+20,visibleSizeHeight-yPos);
        self.bgLayer:addChild(bgSp,1);

        local m_numLb=GetTTFLabel(" ",20)
        m_numLb:setPosition(480+20,visibleSizeHeight-yPos);
        self.bgLayer:addChild(m_numLb,2);

        local function sliderTouch(handler,object)
            local count = math.floor(object:getValue())
            m_numLb:setString(count)
            if(object:getValue()>0)then
                setValue(type,object:getValue())
            end 
        end
        local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
        local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
        local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
        local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
        slider:setTouchPriority(-(self.layerNum-1)*20-4);
        slider:setIsSallow(true);
        slider:setMinimumValue(sliderData[type][1]);
        slider:setMaximumValue(sliderData[type][2]);
        slider:setValue(getValue(type));
        slider:setPosition(ccp(220,visibleSizeHeight-yPos))
        self.bgLayer:addChild(slider,2)
        m_numLb:setString(math.floor(slider:getValue()))
      
        local function touchAdd()
            slider:setValue(slider:getValue()+1);
        end
      
        local function touchMinus()
            if slider:getValue()-1>0 then
                slider:setValue(slider:getValue()-1);
            end
        end
      
        local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
        minusSp:setPosition(ccp(70-35,visibleSizeHeight-yPos))
        self.bgLayer:addChild(minusSp,1)
        minusSp:setTouchPriority(-(self.layerNum-1)*20-4);

        local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
        addSp:setPosition(ccp(405,visibleSizeHeight-yPos))
        self.bgLayer:addChild(addSp,1)
        addSp:setTouchPriority(-(self.layerNum-1)*20-4);
    end

    for i=1,6 do
        addSlider(140*i-40,i)
    end
    --------------------------------------------------
end
