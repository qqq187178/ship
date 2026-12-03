-- 平台战 赛制（首页）
platWarDialogPageSign = {}
function platWarDialogPageSign:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function platWarDialogPageSign:init(layerNum, parent)
    self.layerNum = layerNum
    self.parent = parent
    self.bgLayer = CCLayer:create()
    self:initContent()
    return self.bgLayer
end

function platWarDialogPageSign:initContent()
    
    if self.contentBg ~= nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 155))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 155)
    self.contentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local titleLb = GetTTFLabel(getlocal("serverwar_help_title1"), G_getLS(23, 18))
    titleLb:setPosition(bgWidth / 2, bgHeight - 85)
    self.contentBg:addChild(titleLb, 2)
    
    local openTimeLb = GetTTFLabel(getlocal("killRace_war_time", {G_getDataTimeStr(platWarVoApi:getStarttime()), G_getDataTimeStr(platWarVoApi:getEndtime())}), G_getLS(G_t5,16))
    openTimeLb:setAnchorPoint(ccp(0.5, 1))
    openTimeLb:setPosition(bgWidth / 2, bgHeight - 110)
    self.contentBg:addChild(openTimeLb)
    
    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {}
        for k = 1, 16 do
            local params = {}
            if k == 2 then
                table.insert(params, platWarVoApi:getPlatWarCfg("rankLimit"))
            end
            table.insert(tabStr, getlocal("platWar_matchInfo" .. k,params))
        end
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("ladder_help_subtitle_1_2"), tabStr, nil, G_t5)
    end
    local infoItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfo, 11, nil, nil)
    infoItem:setPosition(bgWidth - 50, bgHeight - 85)
    infoItem:setScale(0.9)
    
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(0, 0)
    infoBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(infoBtn)

    local vsSp = CCSprite:createWithSpriteFrameName("platWar_vs.png")
    vsSp:setAnchorPoint(ccp(0.5, 0.5))
    vsSp:setPosition(bgWidth / 2, bgHeight - 220)
    self.contentBg:addChild(vsSp, 2)
    
    local actionSp = CCSprite:createWithSpriteFrameName("platWar_ac_2_3_1.png")
    actionSp:setAnchorPoint(ccp(0.5, 0.5))
    actionSp:setPosition(vsSp:getPosition())
    actionSp:setScale(2)
    self.contentBg:addChild(actionSp, 1)
    G_setBlendFunc(actionSp, GL_SRC_ALPHA, GL_ONE)

    local vsAction = G_getImageSequenceAnimate("platWar_ac_2_3_", 1, 10, 0.1, true)
    actionSp:runAction(vsAction)
    
    self:initPopularVS()
    
    self:initFuncBtn()
    
    local function refreshListener(event, data)
        if self.bgLayer then
            self:initPopularVS()
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("platWar.momentum.refresh", refreshListener) == false) then
        eventDispatcher:addEventListener("platWar.momentum.refresh", refreshListener)
    end
end

-- 声势比拼
function platWarDialogPageSign:initPopularVS()
    
    if self.progressBg then
        self.progressBg:removeFromParentAndCleanup(true)
        self.progressBg = nil
    end
    
    local function showAuction()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        platWarVoApi:showMomentumDialog(self.layerNum + 1)
    end
    
    self.progressBg = LuaCCScale9Sprite:createWithSpriteFrameName("warDirect_skillContentBg.png", CCRect(163, 49, 2, 2), showAuction)
    self.progressBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 100, 162))
    self.progressBg:setAnchorPoint(ccp(0.5, 0))
    self.progressBg:setPosition(G_VisibleSizeWidth / 2, 185)
    self.progressBg:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.bgLayer:addChild(self.progressBg)
    
    local gotoLb = GetTTFLabelWrap(getlocal("eliteShip_clickEnter"), G_getLS(18, 16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-Bold")
    gotoLb:setAnchorPoint(ccp(0.5, 0.5))
    gotoLb:setPosition(self.progressBg:getContentSize().width / 2, 0)
    gotoLb:setOpacity(100)
    self.progressBg:addChild(gotoLb)
    
    local fade1 = CCFadeTo:create(1, 255)
    local fade2 = CCFadeTo:create(1, 100)
    local fadeSeq = G_getActionSequence({fade1, fade2})
    local fadeForever = CCRepeatForever:create(fadeSeq)
    gotoLb:runAction(fadeForever)
    
    local titleLb = GetTTFLabelWrap(getlocal("platWar_momentum"), G_getLS(20, 16), CCSizeMake(165, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.progressBg:getContentSize().width / 2, self.progressBg:getContentSize().height - 15)
    self.progressBg:addChild(titleLb)
    
    local startPosY = self.progressBg:getContentSize().height - 55
    
    for k, v in pairs(platWarVoApi:getServerList()) do
        
        local platNameLb = GetTTFLabelWrap(v[2], G_getLS(20, 16), CCSizeMake(90, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentCenter)
        platNameLb:setAnchorPoint(ccp(0, 0.5))
        platNameLb:setPosition(15, startPosY)
        self.progressBg:addChild(platNameLb)
        
        local platTimer = AddProgramTimer(self.progressBg, ccp(platNameLb:getPositionX() + platNameLb:getContentSize().width + 165, platNameLb:getPositionY()), 11, 12, " ", "platWar_bar1_bg.png", "platWar_bar1.png", 13, 1, 1, nil, 18, 2)
        platTimer:setPercentage((platWarVoApi:getMomentumData(v[1]) / platWarVoApi:getMomentumMaxValue()) * 100)
        
        local platMomentumLb = GetTTFLabelWrap(FormatNumber(platWarVoApi:getMomentumData(v[1])), G_getLS(20, 16), CCSizeMake(80, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        platMomentumLb:setAnchorPoint(ccp(0, 0.5))
        platMomentumLb:setPosition(platTimer:getPositionX() + platTimer:getContentSize().width / 2 + 20, platTimer:getPositionY())
        self.progressBg:addChild(platMomentumLb)
        
        startPosY = startPosY - platNameLb:getContentSize().height / 2 - 25
        
    end
    
end

-- 功能按钮
function platWarDialogPageSign:initFuncBtn()
    
    if self.btnBg ~= nil then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    
    self.btnBg = LuaCCScale9Sprite:createWithSpriteFrameName("platWar_black.png", CCRect(2, 2, 2, 2), function()end)
    self.btnBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_is5x(165, 125)))
    self.btnBg:setAnchorPoint(ccp(0.5, 0))
    self.btnBg:setPosition(G_VisibleSizeWidth / 2, 0)
    self.btnBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.btnBg:setOpacity(0)
    self.contentBg:addChild(self.btnBg)
    
    local bgWidth = self.btnBg:getContentSize().width
    local bgHeight = self.btnBg:getContentSize().height
    
    local function clickBtnHandler(tag)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 1 then -- 参赛信息
            platWarVoApi:showMatchInfoSmallDialog(self.layerNum + 1, self)
        elseif tag == 2 then -- 入围名单
            platWarVoApi:showMemberListDialog(self.layerNum + 1)
        elseif tag == 3 then -- 奖励预览
            platWarVoApi:showRankRewardDialog(self.layerNum + 1)
        elseif tag == 4 then -- 集训
            platWarVoApi:showTrainingSmallDialog(self.layerNum + 1, self)
        elseif tag == 5 then -- 竞拍
            platWarVoApi:showAuctionDialog(self.layerNum + 1)
        end
    end
    
    local btnMenu = CCMenu:create()
    btnMenu:setPosition(0, 0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.btnBg:addChild(btnMenu)
    
    local picTb = {"adj_icon_book.png", "adj_icon_record.png", "platWar_rewardBtn.png", "platWar_exerciseBtn.png", "platWar_auctionBtn.png", }
    local posXTb = G_getIconSequencePosx(2, 110, bgWidth / 2, 5)
    for k = 1, 5 do
        local btnItem = GetButtonItem6(picTb[k], clickBtnHandler)
        btnItem:setAnchorPoint(ccp(0.5, 0.5))
        btnItem:setPosition(posXTb[k], G_is5x(bgHeight * 2 / 3, bgHeight / 2))
        btnMenu:addChild(btnItem)
        btnItem:setTag(k)
        
        local btnLb = GetTTFLabelWrap(getlocal("platWar_indexBtnName"..k), G_getLS(20, 18), CCSizeMake(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
        btnLb:setAnchorPoint(ccp(0.5, 1))
        btnLb:setPosition(btnItem:getPositionX(), btnItem:getPositionY() - btnItem:getContentSize().height / 2)
        self.btnBg:addChild(btnLb)
    end
    
end

function platWarDialogPageSign:tick()
    if self.progressBg then
        local flag = platWarVoApi:checkMomentumTaskCanReward()
        if flag then
            G_addRedPointSp(self.progressBg)
        else
            G_removeRedPointSp(self.progressBg)
        end
    end
end

function platWarDialogPageSign:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
