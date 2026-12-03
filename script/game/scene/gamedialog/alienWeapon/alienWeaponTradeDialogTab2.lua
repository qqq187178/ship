alienWeaponTradeDialogTab2={} -- 异星武器 护航页签

function alienWeaponTradeDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bgLayer = nil
    nc.layerNum = nil 
    nc.parent = nil

    nc.robNumLb = nil -- 当前可掠夺次数
    nc.fleetBgSp = nil -- 可掠夺舰队的背景容器
    nc.forbidLayer = nil -- 刷新列表的时候，防止点击，遮罩住
    nc.newsSp = nil -- 掠夺日志未读小红点
    nc.requestFlag = false -- 当前是否在请求数据
    return nc
end

function alienWeaponTradeDialogTab2:init(layerNum,parent)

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
    self.bgLayer:addChild(bgSp)

    -- 底部说明背景  
    local bottomBgSp = CCSprite:createWithSpriteFrameName("protect_bottom_bg.png")
    bottomBgSp:setAnchorPoint(ccp(0.5,0))
    bottomBgSp:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.bgLayer:addChild(bottomBgSp,1)

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 22
    end
    -- 当前可掠夺次数
    self.robNumLb = GetTTFLabelWrap(getlocal("alienWeapon_rob_left_num",{alienWeaponTradeVoApi:getLeftRobNum()}),G_t7,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.robNumLb:setAnchorPoint(ccp(0,0.5))
    self.robNumLb:setPosition(ccp(40,bottomBgSp:getContentSize().height/2-6))
    bottomBgSp:addChild(self.robNumLb,1)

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
        local tabStr = {" ",getlocal("alienWeapon_rob_info_2"),getlocal("alienWeapon_rob_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    infoItem:setPosition(ccp(G_VisibleSizeWidth-infoItem:getContentSize().width/2,G_VisibleSizeHeight-210))
    infoItem:setScale(0.85)
    
    -- 掠夺记录
    local function recordHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        alienWeaponTradeVoApi:showRobReportDialog(self.layerNum+1,self)
    end
    local recordItem = GetButtonItem("protect_record_btn.png","protect_record_btn_down.png","protect_record_btn_down.png",recordHandler)
    recordItem:setAnchorPoint(ccp(0.5,0.5))
    recordItem:setPosition(ccp(G_VisibleSizeWidth-115,200))
    -- 未读日志小红点提示
    local iconWidth = 35
    local iconHeight = 35
    -- 数量label
    local newLb = GetTTFLabel(alienWeaponRobReportVoApi:getUnreadNum(),G_t11)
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
    newLb:setTag(201)
    self.newsSp:addChild(newLb,1)

    -- 换一批玩家
    local function refreshHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local checkStopRobFlag,stopRobLeftTime = alienWeaponTradeVoApi:checkStopRob()
        if checkStopRobFlag==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_rob_stop_refresh"),30)
            do return end
        end
        -- 已经刷新的次数
        local refreshNum = alienWeaponTradeVoApi:getRefreshRobNum()
        if refreshNum then
            local costGems = alienWeaponTradingCfg.robCost[refreshNum+1] or alienWeaponTradingCfg.robCost[SizeOfTable(alienWeaponTradingCfg.robCost)]
            local function refreshCallBack(flag)
                alienWeaponTradeVoApi:setRefreshRobNum(alienWeaponTradeVoApi:getRefreshRobNum()+1)
                if flag==true then
                    if costGems and costGems>0 then
                        --扣除钻石
                        playerVoApi:setGems(playerVoApi:getGems()-costGems)
                    end
                else
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alienWeapon_refresh_rob_list_error"),nil,self.layerNum+1)
                    self:forbidTouch(true)
                    do return end
                end
                self:forbidTouch(true)
                self:refreshRob()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dailyTaskFlush")..getlocal("taskCompleted"),30)
            end
            if costGems and costGems>0 then
                local function onConfirm()
                    -- 判断钻石是否足够
                    local needGem = costGems - playerVoApi:getGems()
                    if needGem>0 then
                        GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,costGems)
                    else
                        alienWeaponTradeVoApi:refreshRobList(refreshCallBack)
                    end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_trade_task_refresh",{costGems}),nil,self.layerNum+1)
            else
                alienWeaponTradeVoApi:refreshRobList(refreshCallBack)
            end
        end
    end
    local refreshItem = GetButtonItem("newUI_btn.png","newUI_btn_down.png","newUI_btn_down.png",refreshHandler,nil,getlocal("near_info_get_another"),G_t8)
    refreshItem:setAnchorPoint(ccp(0.5,0.5))
    refreshItem:setPosition(ccp(G_VisibleSizeWidth-115,self.robNumLb:getPositionY()))

    local allMenu = CCMenu:createWithItem(infoItem)
    allMenu:addChild(recordItem)
    allMenu:addChild(refreshItem)
    allMenu:setPosition(ccp(0,0))
    allMenu:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(allMenu,2)

    -- 刷新掠夺玩家
    self:refreshRob(true)

    local function refreshListener(event,data)
        self:refreshRob(true)
    end
    -- 监听掠夺事件
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alienWeapon.rob.refresh",refreshListener)

    return self.bgLayer
end

function alienWeaponTradeDialogTab2:forbidTouch(isShow)
    -- 是否屏蔽点击
    if isShow==true then
        if self.forbidLayer==nil then
            local function skipActionHandler()
            end
            self.forbidLayer = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),skipActionHandler)
            self.forbidLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
            self.forbidLayer:setAnchorPoint(ccp(0.5,0.5))
            self.forbidLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
            self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-20)
            self.forbidLayer:setOpacity(0)
            self.bgLayer:addChild(self.forbidLayer,10)
        end
    else
        if self.forbidLayer~=nil then
            self.forbidLayer:removeFromParentAndCleanup(true)
            self.forbidLayer = nil
        end
    end
end

-- 刷新可掠夺的玩家舰队
function alienWeaponTradeDialogTab2:refreshRob(noAction)
    -- noAction: ture不显示动画 
    local function refreshHandler()
        if self.fleetBgSp~=nil then
            self.fleetBgSp:removeFromParentAndCleanup(true)
            self.fleetBgSp = nil
        end

        self.fleetBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
        self.fleetBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        self.fleetBgSp:setAnchorPoint(ccp(0.5,0.5))
        local bgPosX = G_VisibleSizeWidth*3/2
        if noAction==true then
            bgPosX = G_VisibleSizeWidth/2
        end
        self.fleetBgSp:setPosition(ccp(bgPosX,G_VisibleSizeHeight/2))
        self.fleetBgSp:setOpacity(0)
        self.bgLayer:addChild(self.fleetBgSp,2)

        -- 可掠夺的队列
        local robQueue = alienWeaponTradeVoApi:getRobQueue()
        -- 舰队坐标
        local shipPos = alienWeaponTradingCfg.robCfg.shipPos
        -- 颜色
        local colorTb = {G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple}
        -- 是否停止掠夺
        local checkStopRobFlag,stopRobLeftTime = alienWeaponTradeVoApi:checkStopRob()
        -- 掠夺列表为空，则显示停板
        if checkStopRobFlag==true and robQueue and SizeOfTable(robQueue)<1 then
            -- 背景尺寸
            local bgSize = CCSizeMake(G_VisibleSizeWidth-50,200)
            local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("rewardPanelMask.png",CCRect(115, 15, 1, 1),function()end)
            bgSp:setContentSize(bgSize)
            bgSp:setAnchorPoint(ccp(0.5,0.5))
            bgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
            bgSp:setTag(301)
            self.fleetBgSp:addChild(bgSp,10)

            local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
            lineTop:setScaleX(bgSize.width/lineTop:getContentSize().width)
            lineTop:setPosition(bgSize.width/2, bgSize.height)
            bgSp:addChild(lineTop,1)

            local lineButtom = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
            lineButtom:setScaleX(bgSize.width/lineButtom:getContentSize().width)
            lineButtom:setPosition(bgSize.width/2,0)
            bgSp:addChild(lineButtom,1)

            local promptLb = GetTTFLabelWrap(getlocal("alienWeapon_rob_stop_prompt",{GetTimeStr(stopRobLeftTime)}),G_t5,CCSizeMake(G_VisibleSizeWidth-150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            promptLb:setAnchorPoint(ccp(0.5,0.5))
            promptLb:setPosition(getCenterPoint(bgSp))
            promptLb:setTag(302)
            bgSp:addChild(promptLb,1)
        end

        -- 遍历护航队列
        for k,v in pairs(robQueue) do

            local function touchShipHandler(object,fn,tag)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                smallDialog:showAlienWeaponRobInfoDialog("PanelHeaderPopup.png",CCSizeMake(550,680),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("alienMines_plunder"),v)
            end
            -- 船
            local shipSp = LuaCCSprite:createWithSpriteFrameName("rob_fleet_image.png",touchShipHandler)
            shipSp:setAnchorPoint(ccp(0.5,0.5))
            shipSp:setTouchPriority(-(self.layerNum-1)*20-2)
            if G_isIphoneX() == true then
                shipSp:setPosition(ccp(shipPos[k].x,shipPos[k].y + 250))
            elseif G_isIphone5() == true then
                shipSp:setPosition(ccp(shipPos[k].x,shipPos[k].y + 130))
            else
                shipSp:setPosition(ccp(shipPos[k].x,shipPos[k].y))
            end
            self.fleetBgSp:addChild(shipSp,1)

            -- 船浮动动画
            local posx,posy = shipSp:getPosition()
            local delay=CCDelayTime:create(math.random()*4+4)
            local moveto = CCMoveTo:create(1.0,ccp(posx,posy + 3))
            local moveback = CCMoveTo:create(1.0,ccp(posx,posy))
            local moveArr = CCArray:create()
            moveArr:addObject(delay)
            moveArr:addObject(moveto)
            moveArr:addObject(moveback)
            local moveSeq = CCSequence:create(moveArr)
            shipSp:runAction(CCRepeatForever:create(moveSeq))

            -- 船尾水波粒子
            local shipWaveParticle = CCParticleSystemQuad:create("public/alienWeapon/alienWeapon_ship_wave.plist")
            shipWaveParticle:setPositionType(kCCPositionTypeGrouped)
            shipWaveParticle:setPosition(ccp(shipSp:getContentSize().width-40,shipSp:getContentSize().height/2-8))
            shipWaveParticle:setAutoRemoveOnFinish(true)
            shipSp:addChild(shipWaveParticle,-1)

            -- 船上品阶粒子
            local shipColorParticle = CCParticleSystemQuad:create("public/alienWeapon/alienWeapon_ship_light_"..v.color..".plist")
            shipColorParticle:setPositionType(kCCPositionTypeGrouped)
            shipColorParticle:setPosition(ccp(shipSp:getContentSize().width/2,shipSp:getContentSize().height/2))
            shipColorParticle:setAutoRemoveOnFinish(true)
            shipSp:addChild(shipColorParticle,1)

            if v.userInfo then

                local fontSize = 22 
                if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                    fontSize = 20
                end
                local nameLb = GetTTFLabelWrap(alienWeaponTradeVoApi:getRobotNameStr(v.userInfo.name),G_t11,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0.5,0.5))

                local levelLb = GetTTFLabel(G_LV()..v.userInfo.level,G_t11)
                levelLb:setAnchorPoint(ccp(0.5,0))
                
                local bgHeight = nameLb:getContentSize().height + levelLb:getContentSize().height + 16

                local infoBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("rob_fleet_info_bg.png",CCRect(50, 26, 2, 2),function()end)
                infoBgSp:setContentSize(CCSizeMake(150,bgHeight))
                infoBgSp:setAnchorPoint(ccp(0.5,1))
                infoBgSp:setPosition(ccp(shipSp:getPositionX(),shipSp:getPositionY()-shipSp:getContentSize().height/2-10))
                self.fleetBgSp:addChild(infoBgSp)

                nameLb:setPosition(ccp(infoBgSp:getContentSize().width/2,infoBgSp:getContentSize().height*2/3))
                infoBgSp:addChild(nameLb,1)

                levelLb:setPosition(ccp(infoBgSp:getContentSize().width/2,5))
                infoBgSp:addChild(levelLb,1)

                nameLb:setColor(colorTb[v.color])
                levelLb:setColor(colorTb[v.color])
            end
        end
        -- 移除屏蔽层
        local function afterActionHandler()
            self:forbidTouch(false)
        end
        -- 入场动画
        if noAction~=true then
            local moveTo = CCMoveTo:create(0.3,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
            local moveCall = CCCallFunc:create(afterActionHandler)
            local seq = CCSequence:createWithTwoActions(moveTo,moveCall)
            self.fleetBgSp:runAction(seq)
        else
            afterActionHandler()
        end
    end
    -- 第一次不显示动画
    if self.fleetBgSp==nil then
        refreshHandler()
    else
        local moveTo = CCMoveTo:create(0.3,ccp(-G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        local moveCall = CCCallFunc:create(refreshHandler)
        local seq = CCSequence:createWithTwoActions(moveTo,moveCall)
        self.fleetBgSp:runAction(seq)
    end
end

-- 刷新护航日志未读小红点
function alienWeaponTradeDialogTab2:refreshUnReadReport()
    if self.newsSp==nil then
        do return end
    end
    local newsNum = alienWeaponRobReportVoApi:getUnreadNum()
    local newsLb = tolua.cast(self.newsSp:getChildByTag(201),"CCLabelTTF")
    if newsLb and newsLb.setString then
        newsLb:setString(newsNum)
    end
    if newsNum>0 then 
        self.newsSp:setVisible(true)
    else
        self.newsSp:setVisible(false)
    end
end

function alienWeaponTradeDialogTab2:tick()
    -- 剩余掠夺次数刷新
    if self.robNumLb then
        self.robNumLb:setString(getlocal("alienWeapon_rob_left_num",{alienWeaponTradeVoApi:getLeftRobNum()}))
    end
    -- 刷新护航日志未读小红点
    self:refreshUnReadReport()
    -- 是否停止掠夺
    local checkStopRobFlag,stopRobLeftTime = alienWeaponTradeVoApi:checkStopRob()
    if checkStopRobFlag==true then
        if self.fleetBgSp then
            local bgSp = tolua.cast(self.fleetBgSp:getChildByTag(301),"CCSprite")
            if bgSp then
                local label = tolua.cast(bgSp:getChildByTag(302),"CCLabelTTF")
                if label and label.setString then
                    label:setString(getlocal("alienWeapon_rob_stop_prompt",{GetTimeStr(stopRobLeftTime)}))
                end
            end
        end
    else
        if self.fleetBgSp then
            local bgSp = tolua.cast(self.fleetBgSp:getChildByTag(301),"CCSprite")
            if bgSp then
                if self.requestFlag==false then
                    self.requestFlag = true
                    -- 玩家列表过期时间重置
                    alienWeaponTradeVoApi:setRobQueueTime(nil)
                    local function requestCallBack()
                        self:refreshRob()
                        self.requestFlag=false
                    end
                    alienWeaponTradeVoApi:requestRobData(requestCallBack)
                end
            end
        end
    end
end

function alienWeaponTradeDialogTab2:dispose()
    
    -- 移除事件
    eventDispatcher:removeEventListener("alienWeapon.rob.refresh",self.refreshListener)

    self.layerNum = nil 
    self.parent = nil
    self.robNumLb = nil -- 当前护航队列数
    self.fleetBgSp = nil -- 护航小船的背景容器
    self.forbidLayer = nil
    self.newsSp = nil
    self.requestFlag = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
