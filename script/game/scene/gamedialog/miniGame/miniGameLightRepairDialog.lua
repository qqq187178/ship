-- 小游戏  机电维修
miniGameLightRepairDialog=commonDialog:new()

function miniGameLightRepairDialog:new(finishCallBack,gameId,beforeStartHandler)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- 常量
    -- nc.LIGHT_STATE_YELLOW = 2 -- 黄（此为切换状态时的中间状态）
    nc.LIGHT_STATE_GREEN = 0 -- 绿（正常）
    nc.LIGHT_STATE_RED = 1 -- 红（故障，需要维修）

    nc.finishCallBack = finishCallBack
    nc.gameId = gameId

    nc.gameState = 0 -- 1为游戏中,2为奖励时间,3为进入奖励时间,4为离开奖励时间,5倒计时状态
    nc.isInit = false
    nc.isPlaying = false
    nc.countdownSps = {}

    nc.lightStateTb = nil
    nc.lightRedTime = {}
    nc.lightRedStTb = {}
    nc.lightSpTb = nil
    nc.lightActionSpTb = nil
    nc.lightGreenSpTb = nil
    nc.lightMissSpTb = nil
    nc.lightPosTb = nil
    
    nc.gameStartTime = 0 -- 游戏开始时间
    nc.lastRedTime = 0 -- 上一次红灯产生的毫秒时间戳
    nc.leftBlood = 0 -- 血量
    nc.beforeStartHandler = beforeStartHandler -- 点击开始按钮之前需要处理的

    -- 游戏需要记录的数据 (除坚持的秒数)
    nc.clickRight = 0 -- 维修成功的次数


    spriteController:addPlist("public/miniGame/miniGameImage.plist")
    spriteController:addTexture("public/miniGame/miniGameImage.pvr.ccz")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/miniGame/lightRepair/lightRepairEffectImage.plist")
    spriteController:addTexture("public/miniGame/lightRepair/lightRepairEffectImage.png")

    spriteController:addPlist("public/miniGame/lightRepair/lightRepairClickImage.plist")
    spriteController:addTexture("public/miniGame/lightRepair/lightRepairClickImage.png")

    spriteController:addPlist("public/miniGame/lightRepair/lightRepairImage.plist")
    spriteController:addTexture("public/miniGame/lightRepair/lightRepairImage.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end


function miniGameLightRepairDialog:initGameData()

    local firstChar = string.sub(self.gameId,1,1)
    local cfg = nil
    if firstChar=="g" then
        cfg = greatRouteVoApi:getMiniGameCfg(self.gameId)
    else
        cfg = miniGameVoApi:getGameParamCfg(self.gameId)
    end
    local params = cfg~=nil and cfg["para"] or {}

    self.PARAM1 = params[1] or 2000 -- 产生红灯间隔的起始时间 毫秒
    self.PARAM2 = params[2] or 5000  -- 产生红灯间隔的衰减周期
    self.PARAM3 = params[3] or 0.2  -- 产生红灯间隔的衰减幅度
    self.PARAM4 = params[4] or 600  -- 产生红灯间隔的最低时间

    self.PARAM5 = params[5] or 3000  -- 维修红灯时间的起始时间 毫秒
    self.PARAM6 = params[6] or 5000  -- 维修红灯时间的衰减周期
    self.PARAM7 = params[7] or 0.2  -- 维修红灯时间的衰减幅度
    self.PARAM8 = params[8] or 500  -- 维修红灯时间的最低时间

    self.PARAM9 = cfg.require -- 完成任务的目标时间
    self.PARAM10 = params[10] or 5 -- 初始血量，每次-1

    self.leftBlood = self.PARAM10 -- 当前剩余血量

    self:computeTime()
end

--设置对话框里的tableView
function miniGameLightRepairDialog:initTableView()

	self.panelLineBg:setVisible(false)
    self.size = CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-73)

    self:initGameData()
    self:initUI()

    self.isInit = true

end

function miniGameLightRepairDialog:close()
    if(self.gameState~=0)then
        self:gameStop()
    else
        self:close2()
    end
end

function miniGameLightRepairDialog:initUI()

    self.UILayer = CCLayer:create()
    self.bgLayer:addChild(self.UILayer,1)
    -- self.UILayerLeft = CCLayer:create()
    -- self.bgLayer:addChild(self.UILayerLeft,1)
    -- self.UILayerRight = CCLayer:create()
    -- self.bgLayer:addChild(self.UILayerRight,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/greatRoute/greatRouteLightBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-83))
    self.bgLayer:addChild(xxBkg)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("miniGame_lightRepairInfo1"),getlocal("miniGame_lightRepairInfo2"),getlocal("miniGame_lightRepairInfo3"),}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(G_VisibleSizeWidth-25,G_VisibleSizeHeight-135)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(infoMenu)

    local function gameStartCallback()
        local function handlerCallBack()
            self:gameStart()
        end
        if self.beforeStartHandler then
            self.beforeStartHandler(handlerCallBack)
        else
            handlerCallBack()
        end
    end
    local gameStartItem=GetButtonItem4("miniGame_startBtn.png","miniGame_startBtnDown.png",nil,gameStartCallback)
    gameStartItem:setAnchorPoint(ccp(1,0))
    gameStartItem:setPosition(G_VisibleSizeWidth/2+gameStartItem:getContentSize().width/2,0)
    local gameStartMenu=CCMenu:createWithItem(gameStartItem)
    gameStartMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    gameStartMenu:setPosition(0,0)
    self.UILayer:addChild(gameStartMenu)

    local btnNameLb = GetTTFLabelWrap(getlocal("goStr2"),G_getLS(32,25),CCSizeMake(gameStartItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    btnNameLb:setAnchorPoint(ccp(0.5,0.5))
    btnNameLb:setPosition(gameStartItem:getContentSize().width/2,gameStartItem:getContentSize().height/2+22)
    gameStartItem:addChild(btnNameLb)

    -- 初始化游戏精灵
    local topDescLb = GetTTFLabelWrap(miniGameVoApi:getTopDescStr(self.gameId),G_getLS(20,16),CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    topDescLb:setAnchorPoint(ccp(0.5,0.5))
    topDescLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-130)
    self.bgLayer:addChild(topDescLb)

    local leftFontLb = GetTTFLabelWrap(getlocal("lightRepair_endFont"),G_getLS(20,16),CCSizeMake(G_getLS(100,110),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    leftFontLb:setAnchorPoint(ccp(0,0.5))
    leftFontLb:setPosition(2,G_VisibleSizeHeight-83-231)
    self.bgLayer:addChild(leftFontLb)

    local leftNumLb = GetTTFLabelWrap("0",G_t5,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    leftNumLb:setAnchorPoint(ccp(0.5,0.5))
    leftNumLb:setPosition(45,G_VisibleSizeHeight-83-162)
    leftNumLb:setColor(G_ColorRed)
    self.bgLayer:addChild(leftNumLb)

    local rightFontLb = GetTTFLabelWrap(getlocal("lightRepair_nowFont"),G_getLS(20,16),CCSizeMake(G_getLS(100,110),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rightFontLb:setAnchorPoint(ccp(1,0.5))
    rightFontLb:setPosition(G_VisibleSizeWidth-2,leftFontLb:getPositionY())
    self.bgLayer:addChild(rightFontLb)

    self.rightNumLb = GetTTFLabelWrap(self.PARAM10,G_t5,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.rightNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.rightNumLb:setPosition(G_VisibleSizeWidth-45,G_VisibleSizeHeight-83-162)
    self.rightNumLb:setColor(G_ColorEquipGreen)
    self.bgLayer:addChild(self.rightNumLb)

    local posY = G_VisibleSizeHeight - 83 - 240

    self.lineSp = CCSprite:createWithSpriteFrameName("lightRepair_redLine.png")
    self.lineSp:setAnchorPoint(ccp(0.05,0.5))
    self.lineSp:setPosition(G_VisibleSizeWidth/2,posY+4)
    self.bgLayer:addChild(self.lineSp)

    posY = posY - 30

    local maoHaoSp = CCSprite:createWithSpriteFrameName("lightRepair_maoHao.png")
    maoHaoSp:setAnchorPoint(ccp(0.5,1))
    maoHaoSp:setPosition(G_VisibleSizeWidth/2,posY-4)
    self.bgLayer:addChild(maoHaoSp)

    self.timeSpTb = {}
    local posXTb =  { -52, -22, 22, 52 }
    for k=1,4 do
        local timeSp = CCSprite:createWithSpriteFrameName("lightRepair_num0.png")
        timeSp:setAnchorPoint(ccp(0.5,1))
        timeSp:setPosition(G_VisibleSizeWidth/2+posXTb[k],posY)
        timeSp:setColor(G_ColorRed)
        self.bgLayer:addChild(timeSp)
        table.insert(self.timeSpTb,timeSp)
    end

    posY = posY -   73

    local perLightNum = 3
    local cellWidth = 170
    local cellHeight = 175
    self.lightBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 2, 2),function()end)
    self.lightBg:setContentSize(CCSizeMake(cellWidth*perLightNum,cellHeight*perLightNum))
    self.lightBg:setAnchorPoint(ccp(0.5,1))
    self.lightBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.lightBg:setOpacity(0)
    self.bgLayer:addChild(self.lightBg)

    local bgWidth = self.lightBg:getContentSize().width
    local bgHeight = self.lightBg:getContentSize().height

    local function touchLightHandler(p1,p2,lightIdx)
        if self.gameState~=1 then
            do return end
        end
        -- 只有故障红灯才可以点击维修
        if self.lightStateTb and self.lightStateTb[lightIdx]==self.LIGHT_STATE_RED then
            self.clickRight = self.clickRight + 1
            self:changeLight(lightIdx)
            local x,y = self:getLightPos(lightIdx)
            self:initCoinGetAction(x,y)
        else
            self:showMissAction(lightIdx)
        end
    end

    self.lightStateTb = {}
    self.lightSpTb = {}
    self.lightActionSpTb = {}
    self.lightGreenSpTb = {}
    self.lightPosTb = {}
    self.lightMissSpTb = {}
    for hIdx=1,perLightNum do 
        for wIdx=1,perLightNum do
            local lightIdx = (hIdx-1)*3 + wIdx

            local lightSp = LuaCCSprite:createWithSpriteFrameName("lightRepair_light0.png",touchLightHandler)
            lightSp:setAnchorPoint(ccp(0.5,0.5))
            local xdiff = 3
            local ydiff = 0
            local lightScale = 0.95
            if hIdx==2 then
                xdiff = 13
                lightScale = 1
                ydiff = 7
            elseif hIdx==3 then
                xdiff = 25
                lightScale = 1.05
            end
            if wIdx==1 then
                xdiff = 0 - xdiff
            elseif wIdx==3 then
                xdiff = 0 + xdiff
            else
                xdiff = 0
            end
            lightSp:setPosition(cellWidth/2+cellWidth*(wIdx-1)+xdiff,bgHeight-cellHeight/2+10-(hIdx-1)*cellHeight+ydiff)
            self.lightBg:addChild(lightSp,2)
            lightSp:setTag(lightIdx)
            lightSp:setTouchPriority(-(self.layerNum-1)*20-3)
            lightSp:setScale(lightScale)
            self.lightPosTb[lightIdx] = ccp(lightSp:getPositionX(),lightSp:getPositionY())

            local lightBedSp = CCSprite:createWithSpriteFrameName("lightRepair_lightBg.png")
            lightBedSp:setAnchorPoint(ccp(0.5,0.5))
            lightBedSp:setPosition(lightSp:getPositionX(),lightSp:getPositionY()+13)
            lightBedSp:setScale(lightScale)
            self.lightBg:addChild(lightBedSp,1)

            local lightBorderSp = CCSprite:createWithSpriteFrameName("lightRepair_lightBorder.png")
            lightBorderSp:setAnchorPoint(ccp(0.5,0.5))
            lightBorderSp:setPosition(lightBedSp:getPositionX(),lightBedSp:getPositionY())
            lightBorderSp:setScale(lightScale)
            self.lightBg:addChild(lightBorderSp,3)

            -- 加动画
            local lightActionSp = CCSprite:createWithSpriteFrameName("lightRepair_effect0.png")
            lightActionSp:setAnchorPoint(ccp(0.5,0.5))
            lightActionSp:setPosition(lightSp:getPositionX(),lightSp:getPositionY())
            lightActionSp:setScale(lightScale)
            lightActionSp:setVisible(false)
            self.lightBg:addChild(lightActionSp,4)

            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_ONE
            blendFunc.dst = GL_ONE
            lightActionSp:setBlendFunc(blendFunc)

            local rewardArr=CCArray:create()
            for kk=0,11 do
                local nameStr="lightRepair_effect"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                rewardArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(rewardArr)
            animation:setDelayPerUnit(0.05)
            local animate2=CCAnimate:create(animation)
            local repeatForever=CCRepeatForever:create(animate2)
            lightActionSp:runAction(repeatForever)

            local greenLightSp = LuaCCSprite:createWithSpriteFrameName("lightRepair_light0.png",touchLightHandler)
            greenLightSp:setAnchorPoint(ccp(0.5,0.5))
            greenLightSp:setScale(lightScale)
            greenLightSp:setPosition(lightSp:getPositionX(),lightSp:getPositionY())
            self.lightBg:addChild(greenLightSp,2)
            greenLightSp:setVisible(false)

            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_ONE
            blendFunc.dst = GL_ONE
            greenLightSp:setBlendFunc(blendFunc)

            local missSp=CCSprite:createWithSpriteFrameName("lightRepair_miss.png")
            missSp:setAnchorPoint(ccp(0.5,0.5))
            missSp:setPosition(lightSp:getPositionX(),lightSp:getPositionY())
            missSp:setVisible(false)
            self.lightBg:addChild(missSp,6)

            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_ONE
            blendFunc.dst = GL_ONE
            missSp:setBlendFunc(blendFunc)

            self.lightStateTb[lightIdx] = self.LIGHT_STATE_GREEN -- 初始状态 绿
            self.lightSpTb[lightIdx] = lightSp
            self.lightActionSpTb[lightIdx] = lightActionSp
            self.lightGreenSpTb[lightIdx] = greenLightSp
            self.lightMissSpTb[lightIdx] = missSp
        end
    end
end

-- 变光 
function miniGameLightRepairDialog:changeLight(lightIdx)
    if self.lightSpTb and self.lightSpTb[lightIdx] then
        local nowState = self.lightStateTb[lightIdx]
        local nextState = 1 - nowState
        local function showChange()
            -- 高亮
            if nextState==self.LIGHT_STATE_GREEN and self.lightGreenSpTb and self.lightGreenSpTb[lightIdx] then
                self.lightGreenSpTb[lightIdx]:setVisible(true)
                local fadeOut = CCFadeOut:create(0.3)
                local function removeSelf()
                    if self.lightGreenSpTb[lightIdx] then
                        self.lightGreenSpTb[lightIdx]:setVisible(false)
                    end
                end
                local removeFunc = CCCallFunc:create(removeSelf)
                local seq = CCSequence:createWithTwoActions(fadeOut,removeFunc)
                self.lightGreenSpTb[lightIdx]:runAction(seq)
            end
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("lightRepair_light"..nextState..".png")
            self.lightSpTb[lightIdx]:setDisplayFrame(frame)
            self.lightStateTb[lightIdx] = nextState
            if nextState==self.LIGHT_STATE_RED then -- 变红需要记录时间戳
                self.lightRedTime[lightIdx] = G_getCurDeviceMillTime()
                if self.lightActionSpTb and self.lightActionSpTb[lightIdx] then
                    self.lightActionSpTb[lightIdx]:setVisible(true)
                end
            else
                self.lightRedTime[lightIdx] = nil
                if self.lightActionSpTb and self.lightActionSpTb[lightIdx] then
                    self.lightActionSpTb[lightIdx]:setVisible(false)
                end
            end
        end
        local lightSp = self.lightSpTb[lightIdx]
        local lightPosX = self.lightPosTb[lightIdx].x
        local lightPosY = self.lightPosTb[lightIdx].y
        if nextState==self.LIGHT_STATE_RED then -- 绿变红
            local moveTo1 = CCMoveTo:create(0.04,ccp(lightPosX,lightPosY+10))
            local redFunc = CCCallFunc:create(showChange)
            local moveTo2 = CCMoveTo:create(0.04,ccp(lightPosX,lightPosY-11))
            local moveTo3 = CCMoveTo:create(0.01,ccp(lightPosX,lightPosY+4))
            local acArr = CCArray:create()
            acArr:addObject(moveTo1)
            acArr:addObject(redFunc)
            acArr:addObject(moveTo2)
            acArr:addObject(moveTo3)
            local seq = CCSequence:create(acArr)
            lightSp:runAction(seq)
        else  -- 红变绿
            local moveTo1 = CCMoveTo:create(0.01,ccp(lightPosX,lightPosY-4))
            local redFunc = CCCallFunc:create(showChange)
            local seq = CCSequence:createWithTwoActions(moveTo1,redFunc)
            lightSp:runAction(seq)
        end
    end
end

function miniGameLightRepairDialog:showMissAction(lightIdx)
    if self.lightMissSpTb and self.lightMissSpTb[lightIdx] then

        local x,y = self:getLightPos(lightIdx)
        local missSp = self.lightMissSpTb[lightIdx]
        missSp:setVisible(true)

        local delayTime1 = CCDelayTime:create(0.05)
        local fadeTo1 = CCFadeTo:create(0.001,77)
        local delayTime2 = CCDelayTime:create(0.05)
        local fadeTo2 = CCFadeTo:create(0.001,255)
        local delayTime3 = CCDelayTime:create(0.3)
        local fadeTo3 = CCFadeTo:create(0.001,128)
        local delayTime4 = CCDelayTime:create(0.05)
        local fadeTo4 = CCFadeTo:create(0.001,255)
        local delayTime5 = CCDelayTime:create(0.05)
        local fadeTo5 = CCFadeTo:create(0.01,0)
        local function hideSelf()
            if missSp then
                missSp:setVisible(false)
            end
        end
        local hideFunc = CCCallFunc:create(hideSelf)
        local acArr = CCArray:create()
        acArr:addObject(delayTime1)
        acArr:addObject(fadeTo1)
        acArr:addObject(delayTime2)
        acArr:addObject(fadeTo2)
        acArr:addObject(delayTime3)
        acArr:addObject(fadeTo3)
        acArr:addObject(delayTime4)
        acArr:addObject(fadeTo4)
        acArr:addObject(delayTime5)
        acArr:addObject(fadeTo5)
        acArr:addObject(hideFunc)
        local seq = CCSequence:create(acArr)
        missSp:runAction(seq)
    end
end

-- 获取灯的坐标
function miniGameLightRepairDialog:getLightPos(lightIdx)
    if self.lightSpTb and self.lightSpTb[lightIdx] then
        return self.lightSpTb[lightIdx]:getPositionX(),self.lightSpTb[lightIdx]:getPositionY()
    end
end

function miniGameLightRepairDialog:playUIAction()
    -- local moveLeft = CCMoveBy:create(0.5,CCPointMake(-450,0))
    -- local moveRight = CCMoveBy:create(0.5,CCPointMake(450,0))
    -- self.UILayerLeft:runAction(moveLeft)
    -- self.UILayerRight:runAction(moveRight)

    local moveDown = CCMoveBy:create(0.5,CCPointMake(0,-250))
    self.UILayer:runAction(moveDown)
end

function miniGameLightRepairDialog:gameStart()
    self.isPlaying = true 
    base.pauseSync = true
    base.pauseTips = true
    self.gameState = 5 
    collectgarbage("setpause", 100)
    collectgarbage("setstepmul", 100)
    self:playUIAction()
    self:playCountdownAction()
    self:initGameData()
end

function miniGameLightRepairDialog:gameStop(isFromBackground)
    
    local function collectgarbageCallback()
        collectgarbage("collect")
        collectgarbage("setpause", 100)
        collectgarbage("setstepmul", 5000)
    end
    local delay=CCDelayTime:create(1)
    local callFunc2=CCCallFunc:create(collectgarbageCallback)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
    
    local gameTime = 0
    if self.gameStartTime>0 then
        gameTime = G_getCurDeviceMillTime()-self.gameStartTime
    end
    self.gameState = 0
    self.gameStartTime = 0
    self.lastRedTime = 0

    for i = #self.countdownSps , 1, -1 do
        self.countdownSps[i]:removeFromParentAndCleanup(true)
    end
    self.countdownSps={}

    self.isPlaying = false 
    
    if self.finishCallBack then
        local function closeHandler()
            base.pauseSync=false
            base.pauseTips=false
            self:close()
        end
        local target = math.floor(gameTime/1000)
        -- 成就任务参数顺序：{游戏次数，游戏持续时间，维修正确的次数}
        local achievement = {1, target, self.clickRight}
        local params = {target1=target,achievement=achievement,resultFlag=1,handler=closeHandler}
        self.finishCallBack(params)
    end
end

function miniGameLightRepairDialog:tick()
    if self.gameState==1 and self.gameStartTime and self.gameStartTime>0 then
        if self.timeSpTb then
            local time = math.floor((G_getCurDeviceMillTime()-self.gameStartTime)/1000)
            local fen = math.floor(time/60)
            local miao = time%60
            local numTb = {}
            table.insert(numTb,math.floor(fen/10))
            table.insert(numTb,fen%10)
            table.insert(numTb,math.floor(miao/10))
            table.insert(numTb,miao%10)
            for k,v in pairs(self.timeSpTb) do
                local num = numTb[k]
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("lightRepair_num"..num..".png")
                v:setDisplayFrame(frame)
            end
        end
    end
end

function miniGameLightRepairDialog:computeTime()
    local time = G_getCurDeviceMillTime()-self.gameStartTime
    self.redIntervalTime = self.PARAM1*math.pow((1-self.PARAM3),math.floor(time/self.PARAM2))
    if self.redIntervalTime<self.PARAM4 then
        self.redIntervalTime = self.PARAM4
    end
    self.redLifeTime = self.PARAM5*math.pow((1-self.PARAM7),math.floor(time/self.PARAM6))
    if self.redLifeTime<self.PARAM8 then
        self.redLifeTime = self.PARAM8
    end
end

function miniGameLightRepairDialog:loseBlood()
    if self.lineSp then
        self.lineSp:stopAllActions()
        self.lineSp:setRotation(180*(self.leftBlood/self.PARAM10)-180)
        self.leftBlood = self.leftBlood - 1
        self.leftBlood = self.leftBlood<=0 and 0 or self.leftBlood
        local rotateTo = CCRotateTo:create(0.3,180*(self.leftBlood/self.PARAM10)-180)
        self.lineSp:runAction(rotateTo)
        if self.rightNumLb then
            self.rightNumLb:setString(self.leftBlood)
        end
        if self.leftBlood<=0 then
            self:gameStop()
        end
    end
end

function miniGameLightRepairDialog:fastTick(dt)

    if(dt<=0 or dt>=1)then
        do return end
    end

    if(self.isInit==false)then
        do return end
    end

    if self.gameState~=1 then
        do return end
    end

    if self.gameStartTime<=0 then
        do return end
    end

    if self.lastRedTime<=0 then
        do return end
    end

    self:computeTime()

    local greenTb = {}
    local redTb = {}
    -- 应该产生一个红灯
    if G_getCurDeviceMillTime()>(self.lastRedTime+self.redIntervalTime) then
        if self.lightStateTb then
            for k,v in pairs(self.lightStateTb) do
                if v==self.LIGHT_STATE_GREEN then
                    table.insert(greenTb,k)
                else
                    table.insert(redTb,k)
                end
            end
        end
        local num = #greenTb
        if num>0 then
            local randIdx = math.random(1,num)
            local tmpLightIdx = greenTb[randIdx]
            self.lastRedTime = G_getCurDeviceMillTime()
            self:changeLight(tmpLightIdx)
        end
    end

    -- 如果有红的未被维修，则检查是否到达爆炸时间
    if (#redTb)>0 then
        for k,v in pairs(redTb) do
            if self.lightRedTime[v] and (G_getCurDeviceMillTime()-self.lightRedTime[v])>=(self.redLifeTime) then
                local x,y = self:getLightPos(v)
                self:loseBlood() -- 游戏生命减少
                self:changeLight(v)
            end
        end
    end

    do return end
end

function miniGameLightRepairDialog:playCountdownAction()
    local nums = {"3","2","1"}
    for i=1,3 do
        local countdownSp = CCSprite:createWithSpriteFrameName("miniGame_cdNum"..nums[i]..".png")
        countdownSp:setAnchorPoint(ccp(0.5,0.5))
        countdownSp:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight/2))
        self.bgLayer:addChild(countdownSp,1) 
        countdownSp:setOpacity(0)
        table.insert(self.countdownSps,countdownSp)

        local function playCallback()
            if(i==3)then
                self.gameState = 1
                self.gameStartTime = G_getCurDeviceMillTime()
                self.lastRedTime = self.gameStartTime
            end
        end
        local delay=CCDelayTime:create((i-1)*1)
        local fadeIn=CCFadeIn:create(0.5)
        local fadeOut=CCFadeOut:create(0.5)
        local callFunc2=CCCallFunc:create(playCallback)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(fadeIn)
        acArr:addObject(fadeOut)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        countdownSp:runAction(seq)
    end
end

function miniGameLightRepairDialog:initCoinGetAction(x,y)

    if x==nil or y==nil then
        do return end
    end

    local frameInterval = 0.04
    local frameNum = 9

    local sp=CCSprite:createWithSpriteFrameName("lightRepair_click0.png")
    sp:setAnchorPoint(ccp(0.5,0.5))
    sp:setPosition(x,y+20)
    self.lightBg:addChild(sp,5)

    local  rewardArr=CCArray:create()
    for kk=0,frameNum do
        local nameStr="lightRepair_click"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        rewardArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(rewardArr)
    animation:setDelayPerUnit(frameInterval)
    local animate2=CCAnimate:create(animation)
    local fadeOut=CCFadeOut:create(0.8)
    local function playCallback()
        if sp then
            sp:removeFromParentAndCleanup(true)
            sp = nil
        end
    end
    local callFunc2=CCCallFunc:create(playCallback)
    local acArr = CCArray:create()
    acArr:addObject(animate2)
    acArr:addObject(fadeOut)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
end

function miniGameLightRepairDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function miniGameLightRepairDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil

    G_displayAllCommonDialog()

    spriteController:removePlist("public/miniGame/miniGameImage.plist")
    spriteController:removeTexture("public/miniGame/miniGameImage.pvr.ccz")

    spriteController:removePlist("public/miniGame/lightRepair/lightRepairClickImage.plist")
    spriteController:removeTexture("public/miniGame/lightRepair/lightRepairClickImage.png")

    spriteController:removePlist("public/miniGame/lightRepair/lightRepairEffectImage.plist")
    spriteController:removeTexture("public/miniGame/lightRepair/lightRepairEffectImage.png")

    spriteController:removePlist("public/miniGame/lightRepair/lightRepairImage.plist")
    spriteController:removeTexture("public/miniGame/lightRepair/lightRepairImage.png")
end
