
-- 日常小游戏中心 （日常活动）
miniGameCenterDialog=commonDialog:new()

function miniGameCenterDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showClose = false

    spriteController:addPlist("public/avtImages2.plist")
    spriteController:addTexture("public/avtImages2.pvr.ccz")

    spriteController:addPlist("public/miniGame/miniGameImage.plist")
    spriteController:addTexture("public/miniGame/miniGameImage.pvr.ccz")

    return nc
end

function miniGameCenterDialog:refreshContent()

    -- 今天的游戏id
    local todayGameId = miniGameVoApi:getTodayGameId()
    local todayGameCfg = miniGameVoApi:getMiniGameCfg(todayGameId)

    if todayGameCfg==nil then
        if self.showClose==false then
            self.showClose = true
            local function confirm()
                self:close()
            end
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("acOver"),nil,self.layerNum+1,nil,confirm)
        end
        do return end
    end 

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil

        if self.jpgName then
            CCTextureCache:sharedTextureCache():removeTextureForKey(self.jpgName)
            self.jpgName = nil
        end
    end

    self.contentBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0.5,0.5))
    self.contentBg:setOpacity(0)
    self.contentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:addChild(self.contentBg,1)

    local topBg=LuaCCScale9Sprite:createWithSpriteFrameName("avt_infoBg.png",CCRect(79, 43, 1, 1),function()end)
    topBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,125))
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-125)
    self.contentBg:addChild(topBg)

    local iconBgSp = CCSprite:createWithSpriteFrameName("miniGame_yellowIconBg.png")
    iconBgSp:setAnchorPoint(ccp(0,1))
    iconBgSp:setPosition(5,topBg:getContentSize().height)
    topBg:addChild(iconBgSp)

    local function showTargetHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if miniGameVoApi:checkOpen()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
            do return end
        end
        miniGameVoApi:showTargetRewardSmallDialog(self.layerNum+1)
    end
    local iconSp = GetButtonItem6("miniGame_rewardIcon.png",showTargetHandler)
    iconSp:setAnchorPoint(ccp(0.5,1))
    iconSp:setPosition(iconBgSp:getContentSize().width/2,iconBgSp:getContentSize().height)

    local iconMenu = CCMenu:createWithItem(iconSp)
    iconMenu:setPosition(0,0)
    iconMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    iconBgSp:addChild(iconMenu)

    local rewardLb = GetTTFLabelWrap(getlocal("miniGame_targetReward"),G_getLS(22,18),CCSizeMake(iconBgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    rewardLb:setAnchorPoint(ccp(0.5,1))
    rewardLb:setPosition(iconBgSp:getContentSize().width/2,iconSp:getPositionY()-iconSp:getContentSize().height+6)
    iconBgSp:addChild(rewardLb)

    local dateLb = GetTTFLabelWrap(getlocal("miniGame_cycle",{miniGameVoApi:getWeekFlag()}),G_getLS(22,16),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    dateLb:setAnchorPoint(ccp(0,1))
    dateLb:setPosition(iconBgSp:getPositionX()+iconBgSp:getContentSize().width+10,topBg:getContentSize().height-G_getLS(10,5))
    topBg:addChild(dateLb)

    local todayScoreLb = GetTTFLabelWrap(getlocal("miniGame_todayScore",{miniGameVoApi:getTodayMaxScore()}),G_getLS(22,16),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    todayScoreLb:setAnchorPoint(ccp(0,0.5))
    todayScoreLb:setPosition(dateLb:getPositionX(),topBg:getContentSize().height/2)
    topBg:addChild(todayScoreLb)

    local percentLb = GetTTFLabelWrap(getlocal("miniGame_percent",{miniGameVoApi:getScorePercent()}),G_getLS(22,16),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    percentLb:setAnchorPoint(ccp(0,0))
    percentLb:setPosition(dateLb:getPositionX(),G_getLS(10,5))
    topBg:addChild(percentLb)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("miniGame_info1"),getlocal("miniGame_info2"),getlocal("miniGame_info3"),getlocal("miniGame_info4"),}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(topBg:getContentSize().width-20,topBg:getContentSize().height/2)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    topBg:addChild(infoMenu)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.jpgName = "public/miniGame/miniGameIndexPic_"..todayGameCfg.type..".jpg"
    local gamePicSp =CCSprite:create(self.jpgName)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    gamePicSp:setAnchorPoint(ccp(0.5,1))
    gamePicSp:setPosition(G_VisibleSizeWidth*0.5, topBg:getPositionY()-topBg:getContentSize().height-55)
    self.contentBg:addChild(gamePicSp,2)

    local borderSp = LuaCCScale9Sprite:createWithSpriteFrameName("miniGame_borderBg.png",CCRect(44, 44, 2, 2),function()end)
    borderSp:setContentSize(CCSizeMake(gamePicSp:getContentSize().width+44,gamePicSp:getContentSize().height+44))
    borderSp:setPosition(gamePicSp:getPositionX(),gamePicSp:getPositionY()-gamePicSp:getContentSize().height/2)
    self.contentBg:addChild(borderSp,3)
    
    local leftBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    leftBgSp:setContentSize(CCSizeMake(120,460))
    leftBgSp:setAnchorPoint(ccp(1,0))
    leftBgSp:setOpacity(180)
    leftBgSp:setPosition(gamePicSp:getPositionX()-gamePicSp:getContentSize().width/2+60,gamePicSp:getPositionY()-gamePicSp:getContentSize().height+25)
    self.contentBg:addChild(leftBgSp,1)
    leftBgSp:setRotation(-8)

    local rightBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    rightBgSp:setContentSize(CCSizeMake(120,460))
    rightBgSp:setAnchorPoint(ccp(0,0))
    rightBgSp:setOpacity(180)
    rightBgSp:setPosition(gamePicSp:getPositionX()+gamePicSp:getContentSize().width/2-60,leftBgSp:getPositionY())
    self.contentBg:addChild(rightBgSp,1)
    rightBgSp:setRotation(8)

    local function buyTimesHandler()
        local function gameEnd(param)
            local function endCallBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    local reward = {}
                    if sData.data.reward then
                        reward = FormatItem(sData.data.reward)
                    end
                    local function clickOkHandler()
                        G_showRewardTip(reward)
                        for m,n in pairs(reward) do
                            G_addPlayerAward(n.type,n.key,n.id,n.num)
                        end
                        if param and param.handler then
                            param.handler()
                        end
                        self:refreshContent()
                    end
                    local descStr = getlocal("greatRoute_miniGame_reward_"..todayGameCfg.type..param.resultFlag,{param["target"..param.resultFlag] or 0})
                    greatRouteVoApi:showGameRardSD(self.layerNum+3,self,2,descStr,reward,clickOkHandler)
                else
                    if param and param.handler then
                        param.handler()
                    end
                end
            end
            local target = param["target"..param.resultFlag]
            local achievement = param.achievement
            socketHelper:miniGameOver(endCallBack,todayGameId,target,achievement)
        end
        local function beforeStart(paramHandler)
            local function beforeCallBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if paramHandler then
                        paramHandler()
                    end
                end
            end
            socketHelper:miniGameStart(beforeCallBack,todayGameId)
        end
        miniGameVoApi:showGameDialog(self.layerNum+2,gameEnd,todayGameCfg.type,todayGameId,beforeStart)
    end

    local function gameStartCallback()
        if miniGameVoApi:checkOpen()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
            do return end
        end
        if miniGameVoApi:getLeftGameTimes()<=0 then
            if miniGameVoApi:getTodayBuyTimes()>=miniGameVoApi:getBuyTimesMax() then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_fuben_num_not_enough"),28)
                do return end
            else
                local costItem = minigameCfg.costItem
                costItem = FormatItem(costItem)
                costItem = costItem[1]
                local costGems = 0
                -- 如果剩余道具数量超过消耗数量
                if bagVoApi:getItemNumId(costItem.id)>=costItem.num then
                else -- 需要消耗钻石
                    costGems = minigameCfg.costGem
                end
                if costGems>0 and costGems>playerVoApi:getGems() then
                    GemsNotEnoughDialog(nil,nil,costGems - playerVoApi:getGems(),self.layerNum+1,costGems)
                else
                    local function onConfirm()
                        local function buyGameTimesCallBack(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret==true then
                                if costGems==0 then
                                    bagVoApi:useItemNumId(costItem.id,costItem.num)
                                else
                                    playerVoApi:setGems(playerVoApi:getGems()-costGems)
                                end
                                if self.leftNumLb then
                                    self.leftNumLb:setString(getlocal("arena_numLeft",{miniGameVoApi:getTodayGameTimes().."/"..miniGameVoApi:getGameTimesMax()}))
                                end
                                buyTimesHandler()
                            end
                        end
                        socketHelper:miniGameBuyTimes(buyGameTimesCallBack,todayGameId,costGems)
                    end
                    local buyDesc = ""
                    if costGems>0 then
                        buyDesc = getlocal("miniGame_buyTimePrompt1",{costGems})
                    else
                        buyDesc = getlocal("miniGame_buyTimePrompt2",{costItem.name.."x"..costItem.num})
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),buyDesc,nil,self.layerNum+1)
                end
            end
        else
            buyTimesHandler()
        end
    end
    local gameStartItem=GetButtonItem4("miniGame_startBtn.png","miniGame_startBtnDown.png",nil,gameStartCallback)
    gameStartItem:setAnchorPoint(ccp(0.5,0))
    if G_VisibleSizeHeight>1136 then
        gameStartItem:setPosition(G_VisibleSizeWidth/2,70)
    else
        gameStartItem:setPosition(G_VisibleSizeWidth/2,0)
    end
    local gameStartMenu=CCMenu:createWithItem(gameStartItem)
    gameStartMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    gameStartMenu:setPosition(0,0)
    self.contentBg:addChild(gameStartMenu,5)

    self.leftNumLb = GetTTFLabelWrap(getlocal("miniGame_times",{miniGameVoApi:getTodayGameTimes(),miniGameVoApi:getGameTimesMax()}),G_t15,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.leftNumLb:setAnchorPoint(ccp(0.5,0))
    self.leftNumLb:setPosition(G_VisibleSizeWidth/2,gameStartItem:getPositionY()+gameStartItem:getContentSize().height+10)
    self.contentBg:addChild(self.leftNumLb)

    local btnNameLb = GetTTFLabelWrap(getlocal("goStr2"),G_getLS(40,25),CCSizeMake(gameStartItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    btnNameLb:setAnchorPoint(ccp(0.5,0.5))
    btnNameLb:setPosition(gameStartItem:getContentSize().width/2,gameStartItem:getContentSize().height/2+18)
    gameStartItem:addChild(btnNameLb)
end

--设置对话框里的tableView
function miniGameCenterDialog:initTableView()

    self.panelLineBg:setVisible(false)

    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 0))
    bottomBg:setPosition(G_VisibleSizeWidth / 2, 0)
    local scaleY = G_VisibleSizeHeight>1136 and 1.65 or 1.3
    bottomBg:setScaleY(scaleY)
    self.bgLayer:addChild(bottomBg)

    self:refreshContent()  
end

function miniGameCenterDialog:tick()
    if G_isToday(miniGameVoApi:getInitTime())==false then
        local function requestCallBack()
            self:refreshContent()
        end
        miniGameVoApi:crossSkyResetData(requestCallBack)
    end
end

function miniGameCenterDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil    

    spriteController:removePlist("public/avtImages2.plist")
    spriteController:removeTexture("public/avtImages2.pvr.ccz")

    spriteController:removePlist("public/miniGame/miniGameImage.plist")
    spriteController:removeTexture("public/miniGame/miniGameImage.pvr.ccz")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/aD_contentBg.jpg")
end
