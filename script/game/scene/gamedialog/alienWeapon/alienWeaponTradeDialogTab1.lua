alienWeaponTradeDialogTab1={} -- 异星武器 护航页签

function alienWeaponTradeDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bgLayer = nil
    nc.layerNum = nil 
    nc.parent = nil

    nc.offPosY = G_isIphoneX() == true and 250 or (G_VisibleSizeHeight>960 and 150 or 0) -- y坐标偏移量，适配分辨率

    nc.taskNumLb = nil -- 当前护航队列数label
    nc.fleetBgSp = nil -- 护航舰队的背景容器
    nc.lineSpTb = {} -- 行军路线table

    nc.checkRunFlag = false -- 是否检测护航任务开板

    nc.refreshListener1 = nil
    nc.refreshListener2 = nil

    nc.newsSp = nil -- 未读战报提示小红点

    return nc
end

function alienWeaponTradeDialogTab1:init(layerNum,parent)

    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local bgSp=CCSprite:create("public/alienWeapon/alienWeapon_trade_bg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-166))
    self.bgLayer:addChild(bgSp,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local signSp=CCSprite:create("public/alienWeapon/alienWeapon_trade_sign_image.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    signSp:setAnchorPoint(ccp(1,0))
    signSp:setPosition(ccp(bgSp:getContentSize().width,0))
    bgSp:addChild(signSp,1)

    local function clickBaseland()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("alienWeapon_trade_island_info_2"),getlocal("alienWeapon_trade_island_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    -- 初始化玩家基地海岛
    local baseIslandSp = LuaCCSprite:createWithSpriteFrameName("localWar_capital.png",clickBaseland)
    baseIslandSp:setAnchorPoint(ccp(0.5,0.5))
    baseIslandSp:setPosition(ccp(330,475+self.offPosY))
    baseIslandSp:setScale(0.7)
    baseIslandSp:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(baseIslandSp,2)

    -- 任务海岛
    local islandPosCfg = alienWeaponTradingCfg.protectCfg.islandPos
    local function clickIsland()--(object,name,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("alienWeapon_trade_island_info_4"),getlocal("alienWeapon_trade_island_info_3")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    for k,v in pairs(islandPosCfg) do
        local islandSp = LuaCCSprite:createWithSpriteFrameName("localWar_cityOut.png",clickIsland)
        islandSp:setAnchorPoint(ccp(0.5,0.5))
        islandSp:setPosition(ccp(v.x,v.y+self.offPosY))
        islandSp:setScale(0.8)
        islandSp:setTouchPriority(-(self.layerNum-1)*20-1)
        self.bgLayer:addChild(islandSp,2)
    end

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 18
    end
    -- 护航次数 已经护航/最大护航次数
    self.taskNumLb = GetTTFLabel(getlocal("alienWeapon_trade_fleet_num",{alienWeaponTradeVoApi:getCompleteTaskNum(),alienWeaponTradingCfg.taskNum}),G_t11)
    self.taskNumLb:setAnchorPoint(ccp(0,0.5))
    self.taskNumLb:setPosition(ccp(15,G_VisibleSizeHeight-210))
    self.bgLayer:addChild(self.taskNumLb,1)

    -- 说明按钮
    local function infoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("alienWeapon_trade_info_7"),getlocal("alienWeapon_trade_info_6"),getlocal("alienWeapon_trade_info_5"),getlocal("alienWeapon_trade_info_4"),getlocal("alienWeapon_trade_info_3"),getlocal("alienWeapon_trade_info_2"),getlocal("alienWeapon_trade_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    infoItem:setPosition(ccp(G_VisibleSizeWidth-infoItem:getContentSize().width/2,self.taskNumLb:getPositionY()))
    infoItem:setScale(0.85)

    -- 护航记录
    local function recordHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        alienWeaponTradeVoApi:showTradeReportDialog(self.layerNum+1,self)
    end
    local recordItem = GetButtonItem("protect_record_btn.png","protect_record_btn_down.png","protect_record_btn_down.png",recordHandler)
    recordItem:setAnchorPoint(ccp(0.5,0.5))
    recordItem:setPosition(ccp(G_VisibleSizeWidth-230,200))
    -- 未读日志小红点提示
    local iconWidth = 35
    local iconHeight = 35
    -- 数量label
    local newLb = GetTTFLabel(alienWeaponTradeReportVoApi:getUnreadNum(),23)
    -- 红色小点
    self.newsSp = LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),function()end)
    if (newLb:getContentSize().width+10)>iconWidth then
        iconWidth=newLb:getContentSize().width+10
    end
    self.newsSp:setContentSize(CCSizeMake(iconWidth,iconHeight))
    self.newsSp:setAnchorPoint(CCPointMake(0.5,0.5))
    self.newsSp:setPosition(ccp(recordItem:getContentSize().width-8,recordItem:getContentSize().height-8))
    self.newsSp:setVisible(false)
    recordItem:addChild(self.newsSp,1)

    newLb:setPosition(ccp(self.newsSp:getContentSize().width/2,self.newsSp:getContentSize().height/2))
    newLb:setColor(G_ColorWhite)
    newLb:setTag(202)
    self.newsSp:addChild(newLb,1)

    -- 刷新护航任务
    local function refreshHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if alienWeaponTradeVoApi:checkOldTradeStatus(0) ~= 0 then
            do return end
        end
        if alienWeaponTradeVoApi:checkStopTrade()==true then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alienWeapon_rob_stop_refresh"),nil,self.layerNum+1)
            do return end
        end
        -- 当前正在进行的护航任务数量到达上限
        if alienWeaponTradeVoApi:getTradingTaskNum()>=alienWeaponTradingCfg.tradeMaxNum then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alienWeapon_trade_queue_max"),nil,self.layerNum+1)
            do return end
        end
        -- 已经刷新的次数
        local refreshNum = alienWeaponTradeVoApi:getRefreshTaskNum()
        -- 最大刷新次数
        local maxRefreshNum = SizeOfTable(alienWeaponTradingCfg.cost)
        -- 次数用尽
        if (refreshNum+1)>maxRefreshNum then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alien_shop_buy_refresh_end"),nil,self.layerNum+1)
        else
            local costGems = alienWeaponTradingCfg.cost[refreshNum+1]
            local function refreshCallBack()
                --扣除钻石
                if costGems>0 then
                    playerVoApi:setGems(playerVoApi:getGems()-costGems)
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("refresh_success"),30)
                self:refreshTrade()
            end
            if costGems>0 then
                local function onConfirm()
                    -- 判断钻石是否足够
                    local needGem = costGems - playerVoApi:getGems()
                    if needGem>0 then
                        GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,costGems)
                    else
                        alienWeaponTradeVoApi:refreshTradeList(refreshCallBack)
                    end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_trade_task_refresh",{costGems}),nil,self.layerNum+1)
            else
                local function onConfirm()
                    alienWeaponTradeVoApi:refreshTradeList(refreshCallBack)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_trade_task_refresh_free"),nil,self.layerNum+1)
            end
        end
    end
    local refreshItem = GetButtonItem("protect_refresh_btn.png","protect_refresh_btn_down.png","protect_refresh_btn_down.png",refreshHandler)
    refreshItem:setAnchorPoint(ccp(0.5,0.5))
    refreshItem:setPosition(ccp(G_VisibleSizeWidth-90,200))

    local allMenu = CCMenu:createWithItem(infoItem)
    allMenu:addChild(recordItem)
    allMenu:addChild(refreshItem)
    allMenu:setPosition(ccp(0,0))
    allMenu:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(allMenu,1)

    -- 底部说明背景  
    local bottomBgSp = CCSprite:createWithSpriteFrameName("protect_bottom_bg.png")
    bottomBgSp:setAnchorPoint(ccp(0.5,0))
    bottomBgSp:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.bgLayer:addChild(bottomBgSp,1)

    local startTime = GetTimeStrForFleetSlot(alienWeaponTradingCfg.runTime[2])
    startTime = string.sub(startTime,1,5)
    local endTime = GetTimeStrForFleetSlot(alienWeaponTradingCfg.runTime[1])
    endTime = string.sub(endTime,1,5)
    -- 底部说明文字
    local infoLb1 = GetTTFLabelWrap(getlocal("alienWeapon_trade_fleet_info_1",{startTime.."~"..endTime}),fontSize,CCSizeMake(bottomBgSp:getContentSize().width-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    infoLb1:setAnchorPoint(ccp(0,0.5))
    infoLb1:setPosition(ccp(40,bottomBgSp:getContentSize().height*2/3))
    bottomBgSp:addChild(infoLb1,1)

    startTime = GetTimeStrForFleetSlot(alienWeaponTradingCfg.doubleTime[1])
    startTime = string.sub(startTime,1,5)
    endTime = GetTimeStrForFleetSlot(alienWeaponTradingCfg.doubleTime[2])
    endTime = string.sub(endTime,1,5)
    local infoLb2 = GetTTFLabelWrap(getlocal("alienWeapon_trade_fleet_info_2",{startTime.."~"..endTime}),fontSize,CCSizeMake(bottomBgSp:getContentSize().width-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    infoLb2:setAnchorPoint(ccp(0,0.5))
    infoLb2:setPosition(ccp(40,bottomBgSp:getContentSize().height/3-10))
    bottomBgSp:addChild(infoLb2,1)

    -- 初始化护航舰队信息
    self:refreshTrade()

    local function refreshListener1(event,data)
        if data.id then
            self:refreshTrade(tonumber(data.id))
        else
            self:refreshTrade()
        end
    end
    -- 监听护航事件
    self.refreshListener1=refreshListener1
    eventDispatcher:addEventListener("alienWeapon.trade.refresh",refreshListener1)

    local function refreshListener2(event,data)
        -- 护航任务被掠夺,刷新数据
        if data and data.awattack and data.awattack==0 then
            local function requestCallBack()
                self:refreshTrade()
            end
            alienWeaponTradeVoApi:requestTradeData(requestCallBack)
        end
        alienWeaponTradeReportVoApi:setUnreadNum(alienWeaponTradeReportVoApi:getUnreadNum()+1)
    end
    -- 监听战报数据,有此事件说明护航舰队被攻击，刷新护航舰队
    self.refreshListener2=refreshListener2
    eventDispatcher:addEventListener("alienWeapon.trade.request",refreshListener2)

    return self.bgLayer
end

-- 刷新舰队状态
function alienWeaponTradeDialogTab1:refreshTrade(tradeId)
    if self==nil or self.bgLayer==nil then
        do return end
    end

    if tolua.cast(self.bgLayer, "CCLayer") == nil then
        do return end
    end

    if tradeId==nil then

        if self.fleetBgSp~=nil then
            self.fleetBgSp:removeFromParentAndCleanup(true)
            self.fleetBgSp = nil
        end
        -- 所有舰队容器
        self.fleetBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
        self.fleetBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        self.fleetBgSp:setAnchorPoint(ccp(0.5,0.5))
        self.fleetBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        self.fleetBgSp:setOpacity(0)
        self.bgLayer:addChild(self.fleetBgSp,3)
    end
    -- 获取护航队列
    local tradeQueue = alienWeaponTradeVoApi:getTradeQueue()
    -- 海岛坐标
    local islandPos = alienWeaponTradingCfg.protectCfg.islandPos
    -- 船的起始坐标
    local shipPos = alienWeaponTradingCfg.protectCfg.shipStartPos
    -- 船的终点坐标
    local shipEndPos = alienWeaponTradingCfg.protectCfg.shipEndPos
    -- 遍历护航队列
    for k,v in pairs(tradeQueue) do

        if tradeId~=nil and tradeId~=v.id then
        else
            -- 船
            local shipSp = tolua.cast(self.fleetBgSp:getChildByTag(200+v.id),"CCSprite")
            if shipSp~=nil then
                shipSp:removeFromParentAndCleanup(true)
                shipSp = nil
            end
            local rewardBoxSp = tolua.cast(self.fleetBgSp:getChildByTag(300+v.id),"CCSprite")
            if rewardBoxSp~=nil then
                rewardBoxSp:removeFromParentAndCleanup(true)
                rewardBoxSp = nil
            end
            if self.lineSpTb[v.id]~=nil then
                self.lineSpTb[v.id]:removeFromParentAndCleanup(true)
                self.lineSpTb[v.id] = nil
            end
            -- 护航状态 0:等待领取护航任务  1:护航中  2:等待领取护航奖励
            local tradeState = alienWeaponTradeVoApi:getTradeState(v)
            -- 任务总时间
            local taskTime = alienWeaponTradeVoApi:getTime()
            -- 任务剩余时间
            local leftTime = 0
            -- 正在护航任务
            if tradeState==1 then
                leftTime = v.et - base.serverTime
            end
            -- 点击商船
            local function touchShipHandler()
                -- 可领状态，不在护航期间
                if tradeState==0 and alienWeaponTradeVoApi:checkStopTrade()==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_trade_task_stop_prompt"),30)
                    do return end
                end
                smallDialog:showAlienWeaponTradeTaskDialog("PanelHeaderPopup.png",CCSizeMake(550,580),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("alienWeapon_trade_task_name_"..v.color),v)
            end
            -- 船
            shipSp = LuaCCSprite:createWithSpriteFrameName("protect_fleet_"..v.id..".png",touchShipHandler)
            shipSp:setAnchorPoint(ccp(0.5,0.5))
            shipSp:setTouchPriority(-(self.layerNum-1)*20-2)
            shipSp:setTag(200+v.id)
            self.fleetBgSp:addChild(shipSp,1)

            -- 时间显示
            local leftTimeLb
            -- 文字大小
            local fontSize = 23
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontSize = 21
            end
            -- 护航中
            if tradeState==1 then

                leftTimeLb = GetTTFLabel(GetTimeStrForFleetSlot(leftTime),G_t6)
                if leftTime>taskTime then
                    leftTime = taskTime-1
                end
                local pos = self:getShipPos(ccp(shipPos[v.id].x,shipPos[v.id].y+self.offPosY),ccp(shipEndPos[v.id].x,shipEndPos[v.id].y+self.offPosY),leftTime/taskTime)
                shipSp:setPosition(pos)

                -- 行军路线
                local fleetLineSp
                if G_isShowLineSprite()==true then
                    fleetLineSp = LineSprite:create("boatImage/pressedPkg/tank_slot_line.png")
                    fleetLineSp:setColor(G_ColorGreenLine)
                    fleetLineSp:setSpeed(0.05)
                    self.bgLayer:addChild(fleetLineSp,1)
                    fleetLineSp:setLine(ccp(330,460+self.offPosY),ccp(islandPos[v.id].x,islandPos[v.id].y+self.offPosY-15))
                    self.lineSpTb[v.id] = fleetLineSp
                end

                local moveTo = CCMoveTo:create(leftTime,ccp(shipEndPos[v.id].x,shipEndPos[v.id].y+self.offPosY))
                local function moveEndHandler()
                    self:refreshTrade(v.id)
                    -- -- 移除掉船
                    -- if shipSp then
                    --     shipSp:stopAllActions()
                    --     shipSp:removeFromParentAndCleanup(true)
                    --     shipSp = nil
                    -- end
                    -- -- 移除掉行军路线
                    -- if fleetLineSp then
                    --     fleetLineSp:removeFromParentAndCleanup(true)
                    --     self.lineSpTb[v.id] = nil
                    --     fleetLineSp = nil
                    -- end
                    -- -- 显示奖励
                    -- self:showRewardBox(v,ccp(islandPos[v.id].x+7,islandPos[v.id].y+self.offPosY))
                end
                local moveEndFunc = CCCallFunc:create(moveEndHandler)
                local seq = CCSequence:createWithTwoActions(moveTo,moveEndFunc)
                shipSp:runAction(seq)
            elseif tradeState==2 then
                self:showRewardBox(v,ccp(islandPos[v.id].x+7,islandPos[v.id].y+self.offPosY))
                shipSp:setPosition(ccp(9999,0))
                shipSp:setVisible(false)
            else  
                leftTimeLb = GetTTFLabel(GetTimeStrForFleetSlot(taskTime),G_t6)  
                shipSp:setPosition(ccp(shipPos[v.id].x,shipPos[v.id].y+self.offPosY))

                if alienWeaponTradeVoApi:checkStopTrade()==true then
                    local fontSize = 25
                    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                        fontSize = 22
                    end
                    -- 停航文字
                    local stopLb = GetTTFLabel(getlocal("alienWeapon_trade_task_stop"),G_t11)
                    stopLb:setAnchorPoint(ccp(0.5,0.5))
                    stopLb:setPosition(getCenterPoint(shipSp))
                    shipSp:addChild(stopLb,2)

                    local stopWidth = (stopLb:getContentSize().width+30)<110 and 110 or (stopLb:getContentSize().width+30)
                    local stopHeight = stopLb:getContentSize().height<60 and 60 or stopLb:getContentSize().height
                    -- 停航背景
                    local stopBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("trade_stop_bg.png",CCRect(31, 19, 2, 2),function()end)
                    stopBgSp:setContentSize(CCSizeMake(stopWidth,stopHeight))
                    stopBgSp:setAnchorPoint(ccp(0.5,0.5))
                    stopBgSp:setPosition(getCenterPoint(shipSp))
                    stopBgSp:setOpacity(230)
                    shipSp:addChild(stopBgSp,1)

                    if self.checkRunFlag==false then
                        self.checkRunFlag = true
                    end
                end
            end

            -- 时间背景
            local timeBgSp = CCSprite:createWithSpriteFrameName("protect_time_bg_"..v.color..".png")
            timeBgSp:setAnchorPoint(ccp(0.5,0.5))
            timeBgSp:setPosition(ccp(shipSp:getContentSize().width/2,shipSp:getContentSize().height+timeBgSp:getContentSize().height/2-20))
            timeBgSp:setScale(0.6)
            shipSp:addChild(timeBgSp,1)
            
            if leftTimeLb~=nil then
                leftTimeLb:setAnchorPoint(ccp(0.5,0.5))
                leftTimeLb:setPosition(ccp(timeBgSp:getPositionX(),timeBgSp:getPositionY()))
                leftTimeLb:setTag(50)
                shipSp:addChild(leftTimeLb,1)
            end

            -- 额外奖励开始时间戳
            local addRwardSt = G_getWeeTs(base.serverTime) + alienWeaponTradingCfg.doubleTime[1]
            -- 额外奖励结束时间戳
            local addRwardEt = G_getWeeTs(base.serverTime) + alienWeaponTradingCfg.doubleTime[2]
            local checkTime = v.st
            if tradeState==0 then
                checkTime = base.serverTime
            end
            -- 在额外奖励时间之内
            if checkTime and checkTime>=addRwardSt and checkTime<=addRwardEt then
                -- 奖励翻倍背景
                local addRewardBgSp = CCSprite:createWithSpriteFrameName("protect_add_reward_bg.png")
                addRewardBgSp:setAnchorPoint(ccp(0,0.5))
                addRewardBgSp:setPosition(ccp(timeBgSp:getPositionX()+timeBgSp:getContentSize().width*0.6/2,timeBgSp:getPositionY()))
                shipSp:addChild(addRewardBgSp,1)

                -- 奖励翻倍文字
                local addRewardLb = GetTTFLabel((alienWeaponTradingCfg.rewardRate*100).."%",G_t11)
                addRewardLb:setAnchorPoint(ccp(0.5,0.5))
                addRewardLb:setPosition(getCenterPoint(addRewardBgSp))
                addRewardBgSp:addChild(addRewardLb,1)
            end

            -- 被掠夺背景
            local robBgSp = CCSprite:createWithSpriteFrameName("protect_rob_reward_bg.png")
            robBgSp:setAnchorPoint(ccp(0.5,1))
            robBgSp:setPosition(ccp(shipSp:getContentSize().width/2,25))
            robBgSp:setTag(51)
            robBgSp:setVisible(false)
            shipSp:addChild(robBgSp,1)

            -- 被掠夺文字
            local robLb = GetTTFLabel(getlocal("alienWeapon_trade_is_robbed"),G_t11)
            robLb:setAnchorPoint(ccp(0.5,0.5))
            robLb:setPosition(ccp(robBgSp:getContentSize().width/2+10,robBgSp:getContentSize().height/2))
            robBgSp:addChild(robLb,1)
        end
    end
end

function alienWeaponTradeDialogTab1:showRewardBox(tradeInfo,pos)
    -- 奖励宝箱
    local function rewardHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 显示领奖信息
        smallDialog:showAlienWeaponTradeRewardDialog("PanelHeaderPopup.png",CCSizeMake(550,720),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("alienWeapon_trade_task_name_"..tradeInfo.color),tradeInfo)
    end

    local boxBgSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    boxBgSp:setScale(0.8)
    boxBgSp:setOpacity(0)
    boxBgSp:setAnchorPoint(ccp(0.5,0.5))
    boxBgSp:setPosition(pos)
    boxBgSp:setTag(300+tradeInfo.id)
    self.fleetBgSp:addChild(boxBgSp,4)
    
    local oneParticle1 = CCParticleSystemQuad:create("public/rewardcenter1.plist")
    oneParticle1:setPositionType(kCCPositionTypeGrouped)
    oneParticle1:setPosition(ccp(boxBgSp:getContentSize().width/2-5,boxBgSp:getContentSize().height/2-5))
    boxBgSp:addChild(oneParticle1,1)

    local oneParticle2 = CCParticleSystemQuad:create("public/rewardcenter2.plist")
    oneParticle2:setPositionType(kCCPositionTypeGrouped)
    oneParticle2:setPosition(ccp(boxBgSp:getContentSize().width/2-5,boxBgSp:getContentSize().height/2-5))
    boxBgSp:addChild(oneParticle2,3)

    local boxSp=LuaCCSprite:createWithSpriteFrameName("giftBox.png",rewardHandler)
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setScale(0.8)
    boxSp:setPosition(ccp(boxBgSp:getContentSize().width/2-5,boxBgSp:getContentSize().height/2-5))
    boxSp:setIsSallow(true)
    boxSp:setTouchPriority(-(self.layerNum-1)*20-2)
    boxBgSp:addChild(boxSp,2)

    local time = 0.14
    local rotate1=CCRotateTo:create(time, 30)
    local rotate2=CCRotateTo:create(time, -30)
    local rotate3=CCRotateTo:create(time, 20)
    local rotate4=CCRotateTo:create(time, -20)
    local rotate5=CCRotateTo:create(time, 0)

    local delay=CCDelayTime:create(1)
    local acArr=CCArray:create()
    acArr:addObject(rotate1)
    acArr:addObject(rotate2)
    acArr:addObject(rotate3)
    acArr:addObject(rotate4)
    acArr:addObject(rotate5)
    acArr:addObject(delay)
    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    boxSp:runAction(repeatForever)
end

-- 获取当前船的坐标
-- sPos:起始点坐标
-- ePos:重点坐标
-- percent:剩余路的百分比
function alienWeaponTradeDialogTab1:getShipPos(sPos,ePos,percent)

    -- x方向的距离
    local xDis = (sPos.x - ePos.x)*percent
    -- y方向的距离
    local yDis = (sPos.y - ePos.y)*percent
    -- 返回坐标
    return CCPointMake(ePos.x+xDis,ePos.y+yDis)

end

-- 刷新船的状态
function alienWeaponTradeDialogTab1:refreshTradeState()

    -- 护航任务数量
    if self.taskNumLb~=nil and self.taskNumLb.setString then
        self.taskNumLb:setString(getlocal("alienWeapon_trade_fleet_num",{alienWeaponTradeVoApi:getCompleteTaskNum(),alienWeaponTradingCfg.taskNum}))
    end

    -- 获取护航队列
    local tradeQueue = alienWeaponTradeVoApi:getTradeQueue()
    for k,v in pairs(tradeQueue) do
        -- 护航状态 0:等待领取护航任务  1:护航中  2:等待领取护航奖励
        local tradeState = alienWeaponTradeVoApi:getTradeState(v)
        if tradeState==1 then
            -- 找到船精灵
            local shipSp = tolua.cast(self.fleetBgSp:getChildByTag(200+v.id),"CCSprite")
            -- 剩余时间
            local leftTime = v.et-base.serverTime
            if shipSp~=nil then
                if leftTime>0 then
                    -- 刷新剩余时间
                    local timeLb = tolua.cast(shipSp:getChildByTag(50),"CCLabelTTF")
                    if timeLb then
                        timeLb:setString(GetTimeStrForFleetSlot(leftTime))
                    end
                    if v.isRobbed>0 then
                        local robSp = tolua.cast(shipSp:getChildByTag(51),"CCSprite")
                        if robSp then
                            if robSp.isVisible and robSp:isVisible()==false then
                                robSp:setVisible(true)
                            end
                        end
                        local actionSp = tolua.cast(shipSp:getChildByTag(52),"CCSprite")
                        if actionSp==nil then
                            -- 冒烟序列帧
                            local smokeSp = CCSprite:createWithSpriteFrameName("protect_ship_smoke_1.png")
                            smokeSp:setAnchorPoint(ccp(0,0))
                            smokeSp:setPosition(ccp(shipSp:getContentSize().width/2-30,shipSp:getContentSize().height/2-20))
                            smokeSp:setTag(52)
                            shipSp:addChild(smokeSp,1)

                            local pzArr=CCArray:create()
                            for kk=1,8 do
                                local nameStr="protect_ship_smoke_"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                pzArr:addObject(frame)
                            end
                            local animation=CCAnimation:createWithSpriteFrames(pzArr)
                            animation:setDelayPerUnit(0.1)
                            local animate=CCAnimate:create(animation)
                            local repeatForever = CCRepeatForever:create(animate)
                            smokeSp:runAction(repeatForever)

                            -- 着火粒子
                            local fireParticle = CCParticleSystemQuad:create("public/alienWeapon/alienWeapon_fireFlicks.plist")
                            fireParticle:setPositionType(kCCPositionTypeGrouped)
                            fireParticle:setPosition(ccp(shipSp:getContentSize().width/2,shipSp:getContentSize().height/2))
                            fireParticle:setAutoRemoveOnFinish(true) -- 自动移除
                            shipSp:addChild(fireParticle,1)
                        end
                    end
                end
            end
        end
    end
end

-- 刷新护航日志未读小红点
function alienWeaponTradeDialogTab1:refreshUnReadReport()
    if self.newsSp==nil then
        do return end
    end
    local newsNum = alienWeaponTradeReportVoApi:getUnreadNum()
    local newsLb = tolua.cast(self.newsSp:getChildByTag(202),"CCLabelTTF")
    if newsLb and newsLb.setString then
        newsLb:setString(alienWeaponTradeReportVoApi:getUnreadNum())
    end
    if newsNum>0 then 
        self.newsSp:setVisible(true)
    else
        self.newsSp:setVisible(false)
    end
end

function alienWeaponTradeDialogTab1:tick()
    -- 每秒更新护航队列状态
    self:refreshTradeState()
    -- 刷新未读日志小红点
    self:refreshUnReadReport()
    -- 判断开板停板状态
    if self.checkRunFlag==true then
        -- 开板状态才刷新
        if alienWeaponTradeVoApi:checkStopTrade()==false then
            self.checkRunFlag = false
            self:refreshTrade()
        end
    end
end

function alienWeaponTradeDialogTab1:dispose()
    
    -- 移除事件
    eventDispatcher:removeEventListener("alienWeapon.trade.refresh",self.refreshListener1)
    self.refreshListener1 = nil
    eventDispatcher:removeEventListener("alienWeapon.trade.request",self.refreshListener2)
    self.refreshListener2 = nil
    self.layerNum = nil 
    self.parent = nil
    self.taskNumLb = nil -- 当前护航队列数
    self.fleetBgSp = nil -- 护航小船的背景容器
    self.offPosY = 0
    self.lineSpTb = {} -- 行军路线table
    self.checkRunFlag = nil
    self.newsSp = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/alienWeapon_trade_sign_image.jpg")
end
