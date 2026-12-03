serverCompetitionDialogTab2={}

function serverCompetitionDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
        
    nc.contentBg = nil
    nc.refreshListener = nil

    G_ap("public/allianceDomain/allianceDomainMiniMap")
    
    return nc
end

function serverCompetitionDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:refreshContentBg()

    local function refreshListener(event,data)
        if self.bgLayer and self.bgLayer:isVisible()==true then
            self:refreshContentBg()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("server.competition.refreshBox",refreshListener)

    return self.bgLayer
end

function serverCompetitionDialogTab2:refreshContentBg()

    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-200))
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)

    local bgHeightDiff = 0
    local posYDiff = 0
    if G_isIphone5()==true or G_isIphoneX()==true then
        bgHeightDiff = 100
        posYDiff = 35
    end
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    -- 个人积分
    local personScore = serverCompetitionVoApi:getMyPoint()
    -- 本服积分
    local serverScore = serverCompetitionVoApi:getMyServerPoint()
    -- 个人、服务器积分上限
    local personScoreMax,serverScoreMax = serverCompetitionVoApi:getScoreMax()
    local config = serverCompetitionVoApi:getConfig()
    local posXTb = G_getIconSequencePosx(2,185,bgWidth/2,3)
    local posY = self.contentBg:getContentSize().height-45

    local function clickBoxItemHandler(tag)
        local boxId = tonumber(tag - 100)
        local function rewardHandler()
            local function callBack()
                eventDispatcher:dispatchEvent("server.competition.refreshBox")
            end
            serverCompetitionVoApi:recivePersonPointReward(callBack,boxId)
        end
        
        local rewardCfg = serverCompetitionVoApi:getRewardBoxCfg(boxId)
        local rewardTb = FormatItem(rewardCfg, nil, true)

        local tb1 = {}
        tb1.handler = rewardHandler
        tb1.click = serverCompetitionVoApi:checkBoxCanReward(boxId) and (serverCompetitionVoApi:getRewardBoxStatus(boxId)~=1)
        if boxId>3 then
            local myPoint = serverCompetitionVoApi:getMyPoint()
            local needPoint = config.sGiftLimit[boxId-3]
            if myPoint<needPoint then
                tb1.click = false
            end
        end
        tb1.name = getlocal("daily_scene_get")
        if serverCompetitionVoApi:getRewardBoxStatus(boxId)==1 then
            tb1.name = getlocal("activity_hadReward")
        end
        local titleStr = getlocal("serverCompetition_reward_title_1")
        local descStr = nil
        if boxId>3 then
            titleStr = getlocal("serverCompetition_reward_title_2")
            descStr = getlocal("serverCompetition_box_reward_limit",{config.sGiftLimit[boxId-3]})
        end
        G_showRewardSmallDialog(self.layerNum+1,rewardTb,{tb1},titleStr,descStr)
    end

    local boxMenu = CCMenu:create()

    local titleBg = CCSprite:createWithSpriteFrameName("aD_bgTitle.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(bgWidth/2,posY)
    local titleBgScaleX = bgWidth/titleBg:getContentSize().width
    titleBg:setScaleX(titleBgScaleX)
    self.contentBg:addChild(titleBg)

    posY = posY - titleBg:getContentSize().height

    local titleLb = GetTTFLabel(getlocal("serverCompetition_person_title"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2+3)
    titleLb:setScaleX(1/titleBgScaleX)
    titleBg:addChild(titleLb)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local rewardBg = CCSprite:create("public/player/playerPhoto_titleBg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    rewardBg:setAnchorPoint(ccp(0.5,1))
    rewardBg:setPosition(titleBg:getPositionX(),posY)
    rewardBg:setScaleX(bgWidth/rewardBg:getContentSize().width)
    rewardBg:setScaleY(1+(bgHeightDiff/rewardBg:getContentSize().height))
    self.contentBg:addChild(rewardBg)

    
    -- 个人积分配置
    for k,v in pairs(config.personalScore) do

        local boxBg = CCSprite:createWithSpriteFrameName("serverCompete_box_bg_blue.png")
        boxBg:setPosition(posXTb[k],posY-15-boxBg:getContentSize().height/2-posYDiff)
        self.contentBg:addChild(boxBg,1)

        local centerPic = "serverCompete_blue_box_1.png"
        if k==3 then
            centerPic = "serverCompete_blue_box_2.png"
        end
        local boxItem = GetButtonItem6(centerPic,clickBoxItemHandler)
        boxItem:setAnchorPoint(ccp(0.5,0.5))
        boxItem:setPosition(posXTb[k],posY-15-boxBg:getContentSize().height/2-posYDiff+8)
        boxMenu:addChild(boxItem)
        boxItem:setTag(100+k)

        local btnLb = GetTTFLabel((personScoreMax*v)..getlocal("serverwar_point"),20)
        btnLb:setAnchorPoint(ccp(0.5,0))
        btnLb:setPosition(boxBg:getContentSize().width/2,10)
        boxBg:addChild(btnLb)

        if k==3 then
            posY = posY-15-boxBg:getContentSize().height-posYDiff
        end
        -- 达到标准
        if personScore>=(personScoreMax*v) then
            -- 已领取
            if serverCompetitionVoApi:getRewardBoxStatus(k)==1 then
                local checkSp=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
                checkSp:setPosition(boxItem:getContentSize().width/2,boxItem:getContentSize().height/2)
                boxItem:addChild(checkSp)
            else
                -- 添加动态圈
                local lightSp=CCSprite:createWithSpriteFrameName("serverCompete_box_light.png")
                lightSp:setPosition(boxBg:getContentSize().width/2,boxBg:getContentSize().height/2+8)
                lightSp:setScale(0.9)
                lightSp:setOpacity(125)
                boxBg:addChild(lightSp)

                local scaleBig = CCScaleTo:create(1,1.1,1.1)
                local fadeIn = CCFadeTo:create(1,255)
                local scaleSmall = CCScaleTo:create(1,0.9,0.9)
                local fadeOut = CCFadeTo:create(1,125)
                local spawn1 = CCSpawn:createWithTwoActions(scaleBig,fadeIn)
                local spawn2 = CCSpawn:createWithTwoActions(scaleSmall,fadeOut)
                local seq = CCSequence:createWithTwoActions(spawn1,spawn2)
                local repeatForEver = CCRepeatForever:create(seq)
                lightSp:runAction(repeatForEver)

                local time = 0.12
                local rotate1=CCRotateTo:create(time, 15)
                local rotate2=CCRotateTo:create(time, -15)
                local rotate3=CCRotateTo:create(time, 10)
                local rotate4=CCRotateTo:create(time, -10)
                local rotate5=CCRotateTo:create(time, 0)

                local delay=CCDelayTime:create(2)
                local acArr=CCArray:create()
                acArr:addObject(rotate1)
                acArr:addObject(rotate2)
                acArr:addObject(rotate3)
                acArr:addObject(rotate4)
                acArr:addObject(rotate5)
                acArr:addObject(delay)
                seq=CCSequence:create(acArr)
                repeatForever=CCRepeatForever:create(seq)
                boxItem:runAction(repeatForever)
            end
        end
    end

    posY = posY - 10 - posYDiff

    local myPointLb = GetTTFLabel(getlocal("serverwar_my_point")..personScore,G_t5)
    myPointLb:setAnchorPoint(ccp(0.5,1))
    myPointLb:setPosition(bgWidth/2,posY)
    self.contentBg:addChild(myPointLb)

    posY = posY - myPointLb:getContentSize().height - 20

    AddProgramTimer(self.contentBg,ccp(bgWidth/2,posY),11,12,nil,"newUI_task_time_bg.png","newUI_task_time_bar.png",13,1.35,0.8,nil,nil,nil,true)
    local timerSpriteLv = self.contentBg:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    local percent = personScore/personScoreMax
    timerSpriteLv:setPercentage(percent*100)

    posY = rewardBg:getPositionY() - rewardBg:getContentSize().height - 50 - bgHeightDiff

    titleBg = CCSprite:createWithSpriteFrameName("aD_bgTitle.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(bgWidth/2,posY)
    titleBg:setScaleX(titleBgScaleX)
    self.contentBg:addChild(titleBg)

    posY = posY - titleBg:getContentSize().height

    titleLb = GetTTFLabel(getlocal("serverCompetition_server_title"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2+3)
    titleLb:setScaleX(1/titleBgScaleX)
    titleBg:addChild(titleLb)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    rewardBg = CCSprite:create("public/player/playerPhoto_titleBg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    rewardBg:setAnchorPoint(ccp(0.5,1))
    rewardBg:setPosition(titleBg:getPositionX(),posY)
    rewardBg:setScaleX(bgWidth/rewardBg:getContentSize().width)
    rewardBg:setScaleY(1+(bgHeightDiff/rewardBg:getContentSize().height))
    self.contentBg:addChild(rewardBg)

    
    -- 服务器积分配置
    for k,v in pairs(config.serverScore) do
        local boxBg = CCSprite:createWithSpriteFrameName("serverCompete_box_bg_red.png")
        boxBg:setPosition(posXTb[k],posY-15-boxBg:getContentSize().height/2-posYDiff)
        self.contentBg:addChild(boxBg,1)

        local centerPic = "serverCompete_red_box_1.png"
        if k==3 then
            centerPic = "serverCompete_red_box_2.png"
        end
        local boxItem = GetButtonItem6(centerPic,clickBoxItemHandler)
        boxItem:setAnchorPoint(ccp(0.5,0.5))
        boxItem:setPosition(posXTb[k],posY-15-boxBg:getContentSize().height/2-posYDiff+8)
        boxMenu:addChild(boxItem)
        boxItem:setTag(100+k+3)

        local btnLb = GetTTFLabel((serverScoreMax*v)..getlocal("serverwar_point"),20)
        btnLb:setAnchorPoint(ccp(0.5,0))
        btnLb:setPosition(boxBg:getContentSize().width/2,10)
        boxBg:addChild(btnLb)

        if k==3 then
            posY = posY-15-boxBg:getContentSize().height-posYDiff
        end

        -- 达到标准
        if serverScore>=(serverScoreMax*v) then
            -- 已领取
            if serverCompetitionVoApi:getRewardBoxStatus(k+3)==1 then
                local checkSp=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
                checkSp:setPosition(boxItem:getContentSize().width/2,boxItem:getContentSize().height/2)
                boxItem:addChild(checkSp)
            else
                -- 添加动态圈
                local lightSp=CCSprite:createWithSpriteFrameName("serverCompete_box_light.png")
                lightSp:setPosition(boxBg:getContentSize().width/2,boxBg:getContentSize().height/2+8)
                lightSp:setScale(0.9)
                lightSp:setOpacity(125)
                boxBg:addChild(lightSp)

                local scaleBig = CCScaleTo:create(1,1.1,1.1)
                local fadeIn = CCFadeTo:create(1,255)
                local scaleSmall = CCScaleTo:create(1,0.9,0.9)
                local fadeOut = CCFadeTo:create(1,125)
                local spawn1 = CCSpawn:createWithTwoActions(scaleBig,fadeIn)
                local spawn2 = CCSpawn:createWithTwoActions(scaleSmall,fadeOut)
                local seq = CCSequence:createWithTwoActions(spawn1,spawn2)
                local repeatForEver = CCRepeatForever:create(seq)
                lightSp:runAction(repeatForEver)

                local time = 0.12
                local rotate1=CCRotateTo:create(time, 15)
                local rotate2=CCRotateTo:create(time, -15)
                local rotate3=CCRotateTo:create(time, 10)
                local rotate4=CCRotateTo:create(time, -10)
                local rotate5=CCRotateTo:create(time, 0)

                local delay=CCDelayTime:create(2)
                local acArr=CCArray:create()
                acArr:addObject(rotate1)
                acArr:addObject(rotate2)
                acArr:addObject(rotate3)
                acArr:addObject(rotate4)
                acArr:addObject(rotate5)
                acArr:addObject(delay)
                seq=CCSequence:create(acArr)
                repeatForever=CCRepeatForever:create(seq)
                boxItem:runAction(repeatForever)
            end
        end
    end

    posY = posY - 10-posYDiff

    myPointLb = GetTTFLabel(getlocal("serverCompetition_server_point").."："..serverScore,G_t5)
    myPointLb:setAnchorPoint(ccp(0.5,1))
    myPointLb:setPosition(bgWidth/2,posY)
    self.contentBg:addChild(myPointLb)

    posY = posY - myPointLb:getContentSize().height - 20

    AddProgramTimer(self.contentBg,ccp(bgWidth/2,posY),14,15,nil,"newUI_task_time_bg.png","newUI_task_time_bar.png",16,1.35,0.8,nil,nil,nil,true)
    timerSpriteLv = self.contentBg:getChildByTag(14)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    percent = serverScore/serverScoreMax
    timerSpriteLv:setPercentage(percent*100)

    boxMenu:setPosition(0,0)
    boxMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.contentBg:addChild(boxMenu,3)
end

function serverCompetitionDialogTab2:tick()
    
end

function serverCompetitionDialogTab2:dispose()
    eventDispatcher:removeEventListener("server.competition.refreshBox",self.refreshListener)
    self.refreshListener = nil

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self.contentBg = nil
    
    self = nil

    G_rp("public/allianceDomain/allianceDomainMiniMap")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/playerPhoto_titleBg.png")
end