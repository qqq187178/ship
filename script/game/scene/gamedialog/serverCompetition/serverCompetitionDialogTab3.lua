serverCompetitionDialogTab3={}

function serverCompetitionDialogTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
            
    nc.rankList = nil
    nc.rankNum = 0
    return nc
end

function serverCompetitionDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTopContent()
    return self.bgLayer
end

function serverCompetitionDialogTab3:initTopContent()

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-200))
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    contentBg:setOpacity(0)
    self.bgLayer:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(bgWidth/2,bgHeight)
    topBg:setScaleX((G_VisibleSizeWidth-50)/topBg:getContentSize().width)
    contentBg:addChild(topBg)

    local firstServerBg = LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_server_first.png",CCRect(149,44,1,1),function()end)
    firstServerBg:setContentSize(CCSizeMake(bgWidth-4,153))
    firstServerBg:setAnchorPoint(ccp(0.5,1))
    firstServerBg:setPosition(bgWidth/2,bgHeight)
    contentBg:addChild(firstServerBg)

    local firstServerTitleLb = GetTTFLabel(getlocal("serverCompetition_rank_first_server"),G_t5)
    firstServerTitleLb:setAnchorPoint(ccp(0.5,1))
    firstServerTitleLb:setPosition(firstServerBg:getContentSize().width/2,firstServerBg:getContentSize().height-3)
    firstServerBg:addChild(firstServerTitleLb)

    local fServerData = serverCompetitionVoApi:getRankFirstServer()
    local fServerName = getlocal("email_zanwu")
    local fServerPoint = 0
    local fServerZid = 0
    if fServerData and SizeOfTable(fServerData)>0 then
        fServerZid = tonumber(fServerData.zid)
        fServerName = GetServerNameByID(fServerZid)
        fServerPoint = fServerData.s
    end
    local firstServerLb = GetTTFLabel(fServerName,G_t5)
    firstServerLb:setAnchorPoint(ccp(0.5,0))
    firstServerLb:setPosition(firstServerBg:getContentSize().width/2,firstServerBg:getContentSize().height/2-7)
    firstServerBg:addChild(firstServerLb)

    local serverPointLb = GetTTFLabelWrap(getlocal("serverwar_point").."："..fServerPoint,G_t5,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    serverPointLb:setAnchorPoint(ccp(0.5,1))
    serverPointLb:setPosition(firstServerBg:getContentSize().width/2,firstServerBg:getContentSize().height/2-14)
    firstServerBg:addChild(serverPointLb)

    local firstServerFlagSp = CCSprite:createWithSpriteFrameName("serverCompete_gold_cup.png")
    firstServerFlagSp:setPosition(35+firstServerFlagSp:getContentSize().width/2,serverPointLb:getPositionY())
    firstServerBg:addChild(firstServerFlagSp)

    -- 显示第一服务器领奖按钮
    local function getFirstServerRewardHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick) 
        
        local rewardCfg = serverCompetitionVoApi:getConfig()
        local rewardTb = FormatItem(rewardCfg.srank, nil, true)

        local function rewardHandler()
            serverCompetitionVoApi:reciveFirstServerReward()
        end
        local tb1 = {}
        tb1.handler = rewardHandler
        tb1.name = getlocal("daily_scene_get")
        tb1.click = (serverCompetitionVoApi:getStatusAndTime()==3) and (fServerZid==tonumber(base.curZoneID)) and serverCompetitionVoApi:checkFirstServerCanReward()
        if serverCompetitionVoApi:getMyPoint() < rewardCfg.sGetLimit then
            tb1.click = false
        end
        if (serverCompetitionVoApi:getStatusAndTime() == 3) and serverCompetitionVoApi:checkFirstServerCanReward() == false then
            tb1.name = getlocal("activity_hadReward")
        end
        local titleStr = getlocal("serverCompetition_reward_title_3")
        G_showRewardSmallDialog(self.layerNum+1,rewardTb,{tb1},titleStr,getlocal("serverCompetition_first_server_desc",{rewardCfg.sGetLimit}))
    end
    local rewardItem = GetButtonItem6("serverCompete_first_server.png",getFirstServerRewardHandler)
    rewardItem:setAnchorPoint(ccp(0.5,0.5))
    rewardItem:setPosition(firstServerBg:getContentSize().width-85,serverPointLb:getPositionY()+10)
    -- rewardItem:setScale(0.75)

    local btnMenu = CCMenu:createWithItem(rewardItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    firstServerBg:addChild(btnMenu,2)

    local flagActionSp1 = CCSprite:createWithSpriteFrameName("serverCompete_first_server_1_1.png")
    flagActionSp1:setAnchorPoint(ccp(0.5,0.5))
    flagActionSp1:setPosition(firstServerBg:getContentSize().width-90,serverPointLb:getPositionY()+5)
    firstServerBg:addChild(flagActionSp1)
    local spcArr=CCArray:create()
    for kk=1,8 do
        local nameStr="serverCompete_first_server_1_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        spcArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(spcArr)
    animation:setDelayPerUnit(0.1)
    local animate=CCAnimate:create(animation)

    local function runStarAction()
        local flagActionSp2 = CCSprite:createWithSpriteFrameName("serverCompete_first_server_1_1.png")
        flagActionSp2:setPosition(flagActionSp1:getContentSize().width-11,flagActionSp1:getContentSize().height)
        flagActionSp1:addChild(flagActionSp2,1)
        local spcArr1=CCArray:create()
        for kk=1,11 do
            local nameStr="serverCompete_first_server_2_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr1:addObject(frame)
        end
        local animation1=CCAnimation:createWithSpriteFrames(spcArr1)
        animation1:setDelayPerUnit(0.08)
        local animate1=CCAnimate:create(animation1)
        local fadeIn = CCFadeIn:create(0.01)
        local fadeOut = CCFadeIn:create(0.3)
        local acArr = CCArray:create()
        acArr:addObject(fadeIn)
        acArr:addObject(animate1)
        acArr:addObject(fadeOut)
        local function removeSelfHandler()
            if flagActionSp2 then
                flagActionSp2:removeFromParentAndCleanup(true)
                flagActionSp2 = nil
            end
        end
        local removeSelfFunc = CCCallFunc:create(removeSelfHandler)
        acArr:addObject(removeSelfFunc)
        local seq = CCSequence:create(acArr)
        flagActionSp2:runAction(seq)
    end
    local runSartFunc = CCCallFunc:create(runStarAction)
    local delayNextTime = CCDelayTime:create(4)
    local acArr = CCArray:create()
    acArr:addObject(animate)
    acArr:addObject(runSartFunc)
    acArr:addObject(delayNextTime)
    local seq = CCSequence:create(acArr)
    local repeatForEver = CCRepeatForever:create(seq)
    flagActionSp1:runAction(repeatForEver)

    local tvBgSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    tvBgSp1:setContentSize(CCSizeMake(bgWidth,bgHeight-firstServerBg:getContentSize().height))
    tvBgSp1:setAnchorPoint(ccp(0,0))
    tvBgSp1:setPosition(0,0)
    tvBgSp1:setOpacity(0)
    contentBg:addChild(tvBgSp1)

    local cellWidth = G_VisibleSizeWidth-50
    local cellHeight = 116
    self.rankList = serverCompetitionVoApi:getRankList()
    self.rankNum = SizeOfTable(self.rankList)
    local myRank = "100+"
    for k,v in pairs(self.rankList) do
        if tonumber(v.uid)==tonumber(playerVoApi:getUid()) then
            myRank = tonumber(k)
        end
    end

    local selfCellBg =LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_my.png",CCRect(45,45,10,10),function()end)
    selfCellBg:setContentSize(CCSizeMake(cellWidth-4,110))
    selfCellBg:setAnchorPoint(ccp(0.5,1))
    selfCellBg:setPosition(bgWidth/2,firstServerBg:getPositionY()-firstServerBg:getContentSize().height)
    tvBgSp1:addChild(selfCellBg,1)

    if type(myRank)=="number" and myRank<3 then
        local selfHeaderSp=CCSprite:createWithSpriteFrameName("ad_activity_header_"..myRank..".png")
        selfHeaderSp:setAnchorPoint(ccp(0,1))
        selfHeaderSp:setPosition(0,selfCellBg:getContentSize().height)
        selfCellBg:addChild(selfHeaderSp,1)
    end

    local myRankLb = GetTTFLabel(getlocal("rankOne",{myRank}),G_t5)
    myRankLb:setAnchorPoint(ccp(0,0.5))
    myRankLb:setPosition(25,selfCellBg:getContentSize().height-18)
    selfCellBg:addChild(myRankLb,2)

    local myNameLb = GetTTFLabel(playerVoApi:getPlayerName()..G_LV()..playerVoApi:getPlayerLevel(),G_t4)
    myNameLb:setAnchorPoint(ccp(0,0.5))
    myNameLb:setPosition(25,selfCellBg:getContentSize().height/2)
    selfCellBg:addChild(myNameLb,2)

    local myServerLb = GetTTFLabel(GetServerNameByID(base.curZoneID),G_t4)
    myServerLb:setAnchorPoint(ccp(0,1))
    myServerLb:setPosition(25,selfCellBg:getContentSize().height/2-19)
    selfCellBg:addChild(myServerLb,2)
   
    local myPointLb = GetTTFLabelWrap(getlocal("serverwar_point").."："..serverCompetitionVoApi:getMyPoint(),G_t5,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    myPointLb:setAnchorPoint(ccp(0.5,1))
    myPointLb:setPosition(cellWidth/2+15,myServerLb:getPositionY())
    selfCellBg:addChild(myPointLb)

    -- 显示个人排行榜领奖按钮
    if type(myRank)=="number" then
        local rewardItem
        local function getRankRewardHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local rewardCfg = serverCompetitionVoApi:getConfig()
            local rewardTb = serverCompetitionVoApi:getPersonRankRewardData(myRank)
            local btnTb = {}

            local function rewardHandler()
                serverCompetitionVoApi:recivePersonRankReward()
            end
            local tb1 = {}
            tb1.handler = rewardHandler
            tb1.name = getlocal("daily_scene_get")
            tb1.click = (serverCompetitionVoApi:getStatusAndTime()==3) and serverCompetitionVoApi:checkPersonRankCanReward()
            if (serverCompetitionVoApi:getStatusAndTime()==3) and tb1.click==false then
                if serverCompetitionVoApi:getSendUid()>0 then
                    tb1.name = getlocal("serverCompetition_reward_has_send")
                else
                    tb1.name = getlocal("activity_hadReward")
                end
            end
            table.insert(btnTb,tb1)

            if tb1.click==true and serverCompetitionVoApi:checkCanSendReward(myRank)==true then
                local function sendHandler()
                    serverCompetitionVoApi:showSelectUserSmallDialog(self.layerNum+1)
                end
                local tb2 = {}
                tb2.handler = sendHandler
                tb2.name = getlocal("alien_tech_send")
                tb2.click = tb1.click
                table.insert(btnTb,tb2)
            end
            local titleStr = getlocal("serverCompetition_reward_title_4")
            G_showRewardSmallDialog(self.layerNum+1,rewardTb,btnTb,titleStr)
        end
        local rewardItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",getRankRewardHandler,nil,getlocal("award"),27)
        rewardItem:setAnchorPoint(ccp(0.5,0.5))
        rewardItem:setPosition(selfCellBg:getContentSize().width-85,myNameLb:getPositionY())
        rewardItem:setScale(0.7)

        local btnMenu = CCMenu:createWithItem(rewardItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        selfCellBg:addChild(btnMenu,2)
    end

    local tvHeight = G_VisibleSizeHeight-300-firstServerBg:getContentSize().height-selfCellBg:getContentSize().height

    if self.rankNum>0 then
        local function tvHandler(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return self.rankNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(G_VisibleSizeWidth-50,116)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local cellData = self.rankList[idx+1]
                
                local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_other.png",CCRect(45,45,10,10),function()end)
                backSprie:setContentSize(CCSizeMake(cellWidth-4,110))
                backSprie:setAnchorPoint(ccp(0.5,1))
                backSprie:setPosition(cellWidth/2,cellHeight-3)
                cell:addChild(backSprie,1)

                if idx<3 then
                    local headerSp=CCSprite:createWithSpriteFrameName("ad_activity_header_"..(idx+1)..".png")
                    headerSp:setAnchorPoint(ccp(0,1))
                    headerSp:setPosition(0,backSprie:getContentSize().height)
                    backSprie:addChild(headerSp,1)
                end

                local rankLb = GetTTFLabel(getlocal("rankOne",{idx+1}),G_t5)
                rankLb:setAnchorPoint(ccp(0.5,0.5))
                rankLb:setPosition(25+rankLb:getContentSize().width/2,backSprie:getContentSize().height-18)
                backSprie:addChild(rankLb,2)

                local nameLb = GetTTFLabel(cellData.nickname..G_LV()..cellData.level,G_t4)
                nameLb:setAnchorPoint(ccp(0,0.5))
                nameLb:setPosition(25,backSprie:getContentSize().height/2)
                backSprie:addChild(nameLb,2)

                local serverLb = GetTTFLabel(GetServerNameByID(cellData.zid),G_t4)
                serverLb:setAnchorPoint(ccp(0,1))
                serverLb:setPosition(25,backSprie:getContentSize().height/2-19)
                serverLb:setColor(G_ColorWhite)
                backSprie:addChild(serverLb,2)
               
                local pointLb = GetTTFLabelWrap(getlocal("serverwar_point").."："..cellData.score,G_t5,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                pointLb:setAnchorPoint(ccp(0.5,1))
                pointLb:setPosition(cellWidth/2+15,serverLb:getPositionY())
                backSprie:addChild(pointLb)

                return cell
            elseif fn=="ccTouchBegan" then
                self.isMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                self.isMoved=true
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd = LuaEventHandler:createHandler(tvHandler)
        self.tv1=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,tvHeight),nil)
        self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv1:setPosition(ccp(0,100))
        tvBgSp1:addChild(self.tv1)
        self.tv1:setMaxDisToBottomOrTop(120)
    else
        local noTaskLb = GetTTFLabel(getlocal("serverWarLocal_noData"),G_t4)
        noTaskLb:setAnchorPoint(ccp(0.5,0.5))
        noTaskLb:setPosition(getCenterPoint(tvBgSp1))
        tvBgSp1:addChild(noTaskLb)
    end

    local tvBgSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    tvBgSp2:setContentSize(CCSizeMake(bgWidth,bgHeight-firstServerBg:getContentSize().height))
    tvBgSp2:setAnchorPoint(ccp(0,0))
    tvBgSp2:setPosition(-9999,-9999)
    tvBgSp2:setVisible(false)
    contentBg:addChild(tvBgSp2)

    local config = serverCompetitionVoApi:getConfig()
    local sectionCfg = config.section
    self.sectionNum = SizeOfTable(sectionCfg)
    local rewardCfg = config.rank

    local function tvHandler2(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return self.sectionNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(G_VisibleSizeWidth-50,116)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellData = rewardCfg[idx+1]
            
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_other.png",CCRect(45,45,10,10),function()end)
            backSprie:setContentSize(CCSizeMake(cellWidth-4,110))
            backSprie:setAnchorPoint(ccp(0.5,1))
            backSprie:setPosition(cellWidth/2,cellHeight-3)
            cell:addChild(backSprie,1)

            if idx<3 then
                local headerSp=CCSprite:createWithSpriteFrameName("ad_activity_header_"..(idx+1)..".png")
                headerSp:setAnchorPoint(ccp(0,1))
                headerSp:setPosition(0,backSprie:getContentSize().height)
                backSprie:addChild(headerSp,1)
            end

            local rankStr = sectionCfg[idx+1]
            if type(rankStr)=="table" then
                rankStr = rankStr[1].."~"..rankStr[2]
            end
            local rankLb = GetTTFLabel(getlocal("rankOne",{rankStr}),G_t5)
            rankLb:setAnchorPoint(ccp(0,0.5))
            rankLb:setPosition(25,backSprie:getContentSize().height-18)
            backSprie:addChild(rankLb,2)

            local rewardData = FormatItem(rewardCfg[idx+1],nil,true)
            local rewardNum = SizeOfTable(rewardData)
            local rewardPosTb = G_getIconSequencePosx(1,75,50,rewardNum)
            for k,v in pairs(rewardData) do
                local iconSp = G_getItemIcon(v,60,true,self.layerNum+1,nil,nil,nil,nil,nil,true,60,20,true)
                iconSp:setPosition(rewardPosTb[k],35)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
                backSprie:addChild(iconSp)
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
    local hd2 = LuaEventHandler:createHandler(tvHandler2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(G_VisibleSizeWidth-50,tvHeight+90),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv2:setPosition(ccp(0,120))
    tvBgSp2:addChild(self.tv2)
    self.tv2:setMaxDisToBottomOrTop(120)

    local tvBgTb = {tvBgSp1,tvBgSp2}

     --串按钮 main_ui_42.png
    local function changeShowHander(tag,object)
        if self.m_menuToggleSmall then
            local selectIdx = self.m_menuToggleSmall:getSelectedIndex()
            for k,v in pairs(tvBgTb) do
                if k==(selectIdx+1) then
                    v:setPosition(0,0)
                    v:setVisible(true)
                    v:setOpacity(0)
                else
                    v:setPosition(-9999,-9999)
                    v:setVisible(false)
                end
            end
        end
    end

    local changeItem1 = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",function()end,nil,getlocal("serverCompetition_rank_to_reward"),G_t5)
    local changeItem2 = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",function()end,nil,getlocal("serverCompetition_reward_to_rank"),G_t5)

    self.m_menuToggleSmall = CCMenuItemToggle:create(changeItem1)
    self.m_menuToggleSmall:addSubItem(changeItem2)
    self.m_menuToggleSmall:registerScriptTapHandler(changeShowHander)
    self.m_menuToggleSmall:setAnchorPoint(ccp(0.5,0))
    self.m_menuToggleSmall:setPosition(bgWidth/2,10)
    self.m_menuToggleSmall:setScale(0.8)
    local menuAllSmall=CCMenu:createWithItem(self.m_menuToggleSmall)
    menuAllSmall:setPosition(0,0)
    menuAllSmall:setTouchPriority(-(self.layerNum-1)*20-4)
    contentBg:addChild(menuAllSmall)

    local rankDescLb = GetTTFLabelWrap(getlocal("serverCompetition_rank_desc",{config.rLimit}),G_t5,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    rankDescLb:setAnchorPoint(ccp(0.5,0))
    rankDescLb:setPosition(contentBg:getContentSize().width/2,self.m_menuToggleSmall:getPositionY()+self.m_menuToggleSmall:getContentSize().height*0.8+8)
    contentBg:addChild(rankDescLb)

end

function serverCompetitionDialogTab3:tick()
    
end

function serverCompetitionDialogTab3:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self.rankList = nil
    self.rankNum = nil

    self = nil
end