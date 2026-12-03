-- 伟大航线 岛屿小面板 （一共四种岛屿，所以有四种初始化方法）
greatRouteIslandSmallDialog=smallDialog:new()
function greatRouteIslandSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.lockFlag = false

    return nc
end

function greatRouteIslandSmallDialog:init(layerNum,parent,landId)

    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = 530
    self.dialogHeight = 660
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        self.dialogHeight = 700
    end

    self.landId = landId
    self.islandCfg = greatRouteVoApi:getIslandCfg(self.landId)
    self.landType = self.islandCfg.type
    self.landVo = greatRouteVoApi:getIslandVo(self.landId)
    self.landStatus = greatRouteVoApi:getIslandStatus(self.landId)
    
    print("landId type",self.landId,self.landType)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("greatRoute_island_name"..self.landType),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-65-100))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    dialogBg:addChild(blackBg)

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/greatRoute/greatRouteSmallBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height)
    blackBg:addChild(topBg)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        for i=1,5 do
            local str = getlocal("greatRoute_islandInfo_"..self.landType..i)
            if str~="**greatRoute_islandInfo_"..self.landType..i and str~="greatRoute_islandInfo_"..self.landType..i then
                table.insert(tabStr,str)
            end
        end
        local titleStr=getlocal("greatRoute_islandInfo_title")
        local textSize = 23
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,textSize)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0))
    infoItem:setPosition(topBg:getContentSize().width-25,25)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    topBg:addChild(infoMenu,1)

    local islandSp = CCSprite:createWithSpriteFrameName("greatRoute_island"..self.landType..".png")
    islandSp:setAnchorPoint(ccp(0.5,0.5))
    islandSp:setPosition(topBg:getContentSize().width/2,topBg:getContentSize().height/2)
    topBg:addChild(islandSp,1)

    local enemySp
    if self.landType==6 and self.landStatus==3 and self.landVo.leftEnemy and self.landVo.leftEnemy>0 then -- 矿场有敌军来袭
        enemySp=CCSprite:createWithSpriteFrameName("greatRoute_enemy.png")
        enemySp:setAnchorPoint(ccp(0,0))
        enemySp:setPosition(40,25)
        topBg:addChild(enemySp,4)
    end

    local barPosX = 15
    local barFontWidth = 120
    local posYDiff = 18
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        barFontWidth = 150
    end

    local startPosY = topBg:getPositionY()-topBg:getContentSize().height-posYDiff-100

    local landDescTv,landDescLb = G_LabelTableView(CCSizeMake(bgWidth-30,100),getlocal("greatRoute_island_desc"..self.landType),G_t15,kCCTextAlignmentLeft)
    blackBg:addChild(landDescTv)
    landDescTv:setPosition(15,startPosY)
    landDescTv:setAnchorPoint(ccp(0,0))
    landDescTv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    landDescTv:setMaxDisToBottomOrTop(50)

    -- local landDescLb=GetTTFLabelWrap(,G_t15,CCSizeMake(bgWidth-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    -- landDescLb:setAnchorPoint(ccp(0.5,1))
    -- landDescLb:setPosition(bgWidth/2,topBg:getPositionY()-topBg:getContentSize().height-posYDiff)
    -- blackBg:addChild(landDescLb)

    startPosY = startPosY - posYDiff

    if self.islandCfg.completeNeed then
        local barFontLb=GetTTFLabelWrap(getlocal("greatRoute_island_progress"..self.landType),G_getLS(20,16),CCSizeMake(barFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        barFontLb:setAnchorPoint(ccp(0,1))
        barFontLb:setPosition(barPosX,startPosY)
        barFontLb:setColor(G_subTitleColor)
        blackBg:addChild(barFontLb)

        startPosY = barFontLb:getPositionY()-barFontLb:getContentSize().height-posYDiff

        AddProgramTimer(blackBg,ccp(barPosX+barFontWidth+(blackBg:getContentSize().width-barFontWidth-barPosX)/2-42,barFontLb:getPositionY()-barFontLb:getContentSize().height/2-1),111,112,"","ProduceTankSlideBg.png","ProduceTankSlideBar.png",113,1,1)
        self.exploreTimer = blackBg:getChildByTag(111)
        self.exploreTimer = tolua.cast(self.exploreTimer,"CCProgressTimer")
        self.exploreNumLb = self.exploreTimer:getChildByTag(112)
        self.exploreNumLb = tolua.cast(self.exploreNumLb,"CCLabelTTF")
        self.exploreNumLb:setString("")
    end

    local statusFontLb=GetTTFLabelWrap(getlocal("greatRoute_island_statusLabel"..self.landType),G_getLS(20,16),CCSizeMake(barFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    statusFontLb:setAnchorPoint(ccp(0,1))
    statusFontLb:setPosition(barPosX,startPosY)
    statusFontLb:setColor(G_subTitleColor)
    blackBg:addChild(statusFontLb)

    self.statusLb=GetTTFLabelWrap("",G_t5,CCSizeMake(bgWidth-barFontWidth-2*barPosX,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.statusLb:setAnchorPoint(ccp(0,0.5))
    self.statusLb:setPosition(statusFontLb:getPositionX()+statusFontLb:getContentSize().width,statusFontLb:getPositionY()-statusFontLb:getContentSize().height/2)
    blackBg:addChild(self.statusLb)

    local outPutFontLb=GetTTFLabelWrap(getlocal("greatRoute_island_outPut"..self.landType),G_getLS(20,16),CCSizeMake(barFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    outPutFontLb:setAnchorPoint(ccp(0,1))
    outPutFontLb:setPosition(barPosX,statusFontLb:getPositionY()-statusFontLb:getContentSize().height-posYDiff)
    outPutFontLb:setColor(G_subTitleColor)
    blackBg:addChild(outPutFontLb)

    self.outPutLb=GetTTFLabelWrap("",G_t5,CCSizeMake(bgWidth-barFontWidth-2*barPosX,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.outPutLb:setAnchorPoint(ccp(0,0.5))
    self.outPutLb:setPosition(outPutFontLb:getPositionX()+outPutFontLb:getContentSize().width,outPutFontLb:getPositionY()-outPutFontLb:getContentSize().height/2)
    blackBg:addChild(self.outPutLb)

    self:refresh()

    local btnPosY = 45

    local function detailHandler()
        PlayEffect(audioCfg.mouseClick)
        greatRouteVoApi:showIslandDetailDialog(self.layerNum+1,self.landId,self.landType)
    end
    local detailItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",detailHandler,nil,getlocal("playerInfo"),27)
    detailItem:setAnchorPoint(ccp(0.5,0.5))
    detailItem:setScale(0.7)
    detailItem:setPosition(bgWidth/4,btnPosY)

    local acPoint = greatRouteCfg.main.pointCost
    local priceLb=GetTTFLabel("x"..acPoint,20)

    local function refreshContent()
        self:refresh()
        if priceLb then
            if greatRouteVoApi:getActionPoint()<acPoint then
                priceLb:setColor(G_ColorRed)
            else
                priceLb:setColor(G_ColorWhite)
            end
        end
        if self.parent and self.parent.stepPointLb then
            self.parent.stepPointLb:setString(greatRouteVoApi:getActionPoint().." / "..greatRouteCfg.main.initialPoint)
        end
        self.landVo = greatRouteVoApi:getIslandVo(self.landId)
        if self.landType==6 then
            if self.landStatus==3 and self.landVo.leftEnemy and self.landVo.leftEnemy>0 then

            else 
                if enemySp~=nil then
                    enemySp:removeFromParentAndCleanup(true)
                    enemySp = nil
                end
            end
        end
    end

    local function exploreHandler()
        PlayEffect(audioCfg.mouseClick)
        local retFlag = greatRouteVoApi:canExplore(self.landId)
        if retFlag>0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("greatRoute_explore_prompt"..retFlag),28)
            do return end
        end
        if greatRouteVoApi:getActionPoint()<acPoint then
            local buyCost = greatRouteVoApi:getAcPointBuyCost()
            local function confirm()
                local function buyCallBack()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),28)
                    refreshContent()
                    playerVoApi:setGems(playerVoApi:getGems()-buyCost)
                end
                greatRouteVoApi:buyActionPoint(buyCallBack,buyCost)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("greatRoute_acPoint_prompt",{buyCost,greatRouteCfg.main.buyGet}),nil,self.layerNum+1)
            do return end
        end
        local function exploreCallBack(battleData)
            refreshContent()
            if self.landType==5 then-- 未知海域探索  显示随机事件
                local eventData = {id=battleData.buffId,params=battleData.items}
                greatRouteVoApi:showRandEventSmallDialog(self.layerNum+1,self,eventData)
            elseif battleData and battleData.report then
                greatRouteVoApi:battlePlay(self.landId,battleData,false,self.layerNum+1)
                self:close()
            else
                greatRouteVoApi:showExploreReward(self.landId,nil,self.layerNum+1)
            end
        end
        if self.landVo.leftEnemy and self.landVo.leftEnemy>0 then
            greatRouteVoApi:requestAttackInvader(exploreCallBack,self.landId)
        elseif self.landType==4 then
            local gameId = self.islandCfg.miniGame
            -- 游戏结束回调
            local function GameOverCallBack(params)
                if params then
                    self:setDisplay(false)
                    local gameCfg = greatRouteCfg.minigame[gameId]
                    local resultValue = params["target"..params.resultFlag]
                    local checkExplored = greatRouteVoApi:checkExplored(self.landId)
                    local reward = {}
                    local passFlag = false
                    local percent = (resultValue/gameCfg.require)>1 and 1 or (resultValue/gameCfg.require)
                    local personScore = 0
                    if checkExplored==false and percent==1 then -- 还未完成过目标
                        personScore = self.islandCfg.perScore
                        table.insert(reward,{name=getlocal("greatRoute_eventAddPoint1"),value=personScore})
                        table.insert(reward,{name=getlocal("greatRoute_eventAddPoint2"),value=self.islandCfg.aliExScore})
                        passFlag = true
                    else
                        personScore = math.floor(percent*self.islandCfg.perScore)
                        if personScore>0 then
                            table.insert(reward,{name=getlocal("greatRoute_eventAddPoint1"),value=personScore})
                        end
                    end
                    local descStr = getlocal("greatRoute_miniGame_reward_"..gameCfg.type..params.resultFlag,{resultValue})
                    local function resultCallBack()
                        refreshContent()
                        greatRouteVoApi:showGameRardSD(self.layerNum+2,self,1,descStr,reward,params.handler)
                        self:setDisplay(true)
                    end
                    greatRouteVoApi:requestExplore(resultCallBack,self.landId,self.landType,passFlag,personScore)
                end
            end
            -- 随机小游戏
            greatRouteVoApi:showGameDialog(self.layerNum+1,gameId,GameOverCallBack)
        else
            local function requestHandler(portCost)
                greatRouteVoApi:requestExplore(exploreCallBack,self.landId,self.landType,nil,nil,portCost)
            end
            -- 港口攻击叛军，可以花费钻石三倍攻击
            if self.landType==3 then
                local function okHandler()
                    requestHandler(self.islandCfg.portCost)
                end
                local function cancelHandler()
                    requestHandler(0)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("greatRoute_attack_threeDesc",{self.islandCfg.portCost}),nil,100,nil,nil,cancelHandler,getlocal("greatRoute_attack_three"),getlocal("greatRoute_attack_normal"),true)
            else
                requestHandler(0)
            end
        end
    end
    local btnStr = getlocal("greatRoute_btnName"..self.landType)
    if self.landVo.leftEnemy and self.landVo.leftEnemy>0 then
        btnStr = getlocal("greatRoute_btnName2") -- 有入侵者时 显示攻击
    end
    local exploreItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",exploreHandler,nil,btnStr,27)
    exploreItem:setAnchorPoint(ccp(0.5,0.5))
    exploreItem:setScale(0.7)
    exploreItem:setPosition(bgWidth*3/4,btnPosY)

    local btnMenu=CCMenu:createWithItem(detailItem)
    if self.landStatus<3 or (self.landVo.leftEnemy and self.landVo.leftEnemy>0) then
        btnMenu:addChild(exploreItem)
    else
        detailItem:setPositionX(bgWidth/2)
        exploreItem:setVisible(false)
        exploreItem:setPositionX(-99999)
        exploreItem:setEnabled(false)
    end
    
    btnMenu:setTouchPriority(-(layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu,1)

    local priceIcon=CCSprite:createWithSpriteFrameName("greatRoute_stepPoint.png")
    priceIcon:setScale(35/priceIcon:getContentSize().width)
    dialogBg:addChild(priceIcon)
    if(greatRouteVoApi:getActionPoint()<acPoint)then
        priceLb:setColor(G_ColorRed)
    end
    priceLb:setAnchorPoint(ccp(0,0.5))
    dialogBg:addChild(priceLb)
    priceIcon:setPosition(exploreItem:getPositionX()-20,exploreItem:getPositionY()+exploreItem:getContentSize().height*0.7/2+20)
    priceLb:setPosition(exploreItem:getPositionX()+3,priceIcon:getPositionY())

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
        
    base:addNeedRefresh(self)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    local function refreshListener(event,landId)
        if landId and self.landId==landId then
            refreshContent()
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("greatRoute.island.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("greatRoute.island.refresh",refreshListener)
    end
end

function greatRouteIslandSmallDialog:refresh()
    
    if self.exploreTimer then
        local percent = greatRouteVoApi:getIslandExploreTimes(self.landId)/greatRouteVoApi:getIslandExploreMax(self.landId)
        self.exploreTimer:setPercentage(percent*100)
        if self.exploreNumLb then
            if self.landType==2 then
                local percentNew = percent==0 and 0 or string.format("%.2f", percent*100).."%"
                self.exploreNumLb:setString(percentNew)
            else
                self.exploreNumLb:setString(greatRouteVoApi:getIslandExploreTimes(self.landId).."/"..greatRouteVoApi:getIslandExploreMax(self.landId))
            end
        end
    end

    if self.statusLb then
        self.landStatus = greatRouteVoApi:getIslandStatus(self.landId)
        self.statusLb:setString(getlocal("greatRoute_island_status"..self.landStatus))
        if self.landStatus==3 then
            self.statusLb:setColor(G_PropertyColor25)
        end
    end

    if self.outPutLb then
        local outPutNum,debuffNum = greatRouteVoApi:getLandOutPut(self.landId)
        local outPutStr = getlocal("greatRoute_island_outPut",{outPutNum})
        -- if debuffNum>0 then
        --     outPutStr = outPutStr.."(-"..(debuffNum*100).."%)"
        -- end
        local landCfg = greatRouteVoApi:getIslandCfg(self.landId)
        if landCfg.type==5 then
            outPutStr = getlocal("greatRoute_no_output")
        end
        self.outPutLb:setString(outPutStr)
        if debuffNum>0 then
            self.outPutLb:setColor(G_ColorRedFlower)
        else
            self.outPutLb:setColor(G_PropertyColor25)
        end
    end
end

function greatRouteIslandSmallDialog:tick()
    if self.landType==6 and self.lockFlag==false and greatRouteVoApi:checkMineralLock()==true then
        self.lockFlag = true
        local function sureCallBack()
            self:close()
        end
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("greatRoute_explore_prompt3",{greatRouteCfg.main.preInvadeTime}),nil,self.layerNum+1,nil,sureCallBack)
        do return end
    end
end

function greatRouteIslandSmallDialog:dispose()
    eventDispatcher:removeEventListener("greatRoute.island.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)
    self.bgLayer = nil
    self = nil

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/greatRoute/greatRouteSmallBg.jpg")
end




