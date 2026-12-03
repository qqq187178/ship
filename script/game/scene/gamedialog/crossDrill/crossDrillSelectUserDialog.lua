
-- 跨服军演 挑战界面 选择对手
crossDrillSelectUserDialog=commonDialog:new()

function crossDrillSelectUserDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.refreshCdTime = 0

    G_ap("public/crossDrill/crossDrillImage1")
    return nc
end

function crossDrillSelectUserDialog:initTableView()

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self.curGrade = crossDrillVoApi:getMyGrade()

    self:initContent()

    base:addNeedRefresh(self)
end

function crossDrillSelectUserDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(ccp(0,0))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    self:refreshGradeSp()

    self.myRankLb = GetTTFLabelWrap(getlocal("shanBattle_rank",{crossDrillVoApi:getMyRankStr()}),G_getLS(22,16),CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.myRankLb:setAnchorPoint(ccp(0,0.5))
    self.myRankLb:setPosition(335,self.gradeBg:getContentSize().height-65)
    self.gradeBg:addChild(self.myRankLb)

    local fightFontLb = GetTTFLabelWrap(getlocal("platWar_power",{FormatNumber(playerVoApi:getPlayerPower())}),G_getLS(22,16),CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    fightFontLb:setAnchorPoint(ccp(0,0.5))
    fightFontLb:setPosition(self.myRankLb:getPositionX(),self.myRankLb:getPositionY()-self.myRankLb:getContentSize().height - 25)
    self.gradeBg:addChild(fightFontLb)

    local coinSp = crossDrillVoApi:getCoinSp()
    coinSp:setAnchorPoint(ccp(0,0.5))
    coinSp:setPosition(fightFontLb:getPositionX()-8,fightFontLb:getPositionY()-fightFontLb:getContentSize().height - 25)
    coinSp:setScale(40/coinSp:getContentSize().height)
    self.gradeBg:addChild(coinSp)

    self.coinGetLb = GetTTFLabel(crossDrillVoApi:getCoinOutputStr(),G_getLS(22,16))
    self.coinGetLb:setAnchorPoint(ccp(0,0.5))
    self.coinGetLb:setPosition(coinSp:getPositionX()+coinSp:getContentSize().width*coinSp:getScale()+5,coinSp:getPositionY())
    self.gradeBg:addChild(self.coinGetLb)

    self.endTimeLb = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.endTimeLb:setAnchorPoint(ccp(0.5,1))
    self.endTimeLb:setPosition(G_VisibleSizeWidth/2,self.gradeBg:getPositionY()-self.gradeBg:getContentSize().height-10)
    self.contentBg:addChild(self.endTimeLb)
    self:refreshTime()

    self:refreshTv()
    self.cellWidth = G_VisibleSizeWidth-30
    self.cellHeight = 135

    local posY1,posY2 = self.endTimeLb:getPositionY()-self.endTimeLb:getContentSize().height, 160
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,posY1-10-posY2),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,posY2)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,posY1)
    topForbidSp:setVisible(false)
    self.contentBg:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,posY2)
    bottomForbidSp:setVisible(false)
    self.contentBg:addChild(bottomForbidSp)

    local curNum, MaxNum = crossDrillVoApi:getLeftTimes()
    self.leftTimesLb = GetTTFLabel(getlocal("xxl_fight_lb6",{curNum,MaxNum}),G_getLS(22,18))
    self.leftTimesLb:setAnchorPoint(ccp(0.5,1))
    self.leftTimesLb:setPosition(G_VisibleSizeWidth/2-5,posY2-20)
    self.contentBg:addChild(self.leftTimesLb)

    local function operatorHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 101 then -- 换一批
            self:refreshUserHandler()
        elseif tag == 102 then -- 买挑战次数
            local function buyCallBack()
                self:refreshLeftTimes()
            end
            crossDrillVoApi:buyChallengeTimes(self.layerNum+1,buyCallBack)
        end
    end
    local refreshItem=GetButtonItem6("newUI_btn2.png",operatorHandler,getlocal("near_info_get_another"),G_getLS(23,18))
    refreshItem:setPosition(G_VisibleSizeWidth/2,60)

    self.buyTimesItem = GetButtonItem6("newUI_plusBtn.png",operatorHandler)
    self.buyTimesItem:setAnchorPoint(ccp(0,0.5))
    self.buyTimesItem:setPosition(self.leftTimesLb:getPositionX()+self.leftTimesLb:getContentSize().width/2+20,self.leftTimesLb:getPositionY()-self.leftTimesLb:getContentSize().height/2)
    self:refreshLeftTimes()
    
    local operatorBtn=CCMenu:createWithItem(refreshItem)
    operatorBtn:addChild(self.buyTimesItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(operatorBtn,2)

    refreshItem:setTag(101)
    self.buyTimesItem:setTag(102)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function crossDrillSelectUserDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local index = idx+1
        local cellData = self.tvData[index]
        if cellData== nil then
            do return cell end
        end
        local troopId = cellData[1]
        local userServerId = cellData[2]
        local userId = cellData[3]
        local userRank = cellData[4]
        local userPower = cellData[5]
        local userHeadPic = cellData[8]
        local headBorder = cellData[9]
        local headAdd = cellData[10]
        local userNickName = cellData[11]
        local coinAddRate = cellData[12] or 0

        local function cellClick()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function showTroopCallBack()
                    
                end
                crossDrillVoApi:showTroopDetailSmallDialog(self.layerNum+1,self,showTroopCallBack,cellData,2)
            end
        end

        local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("crossDrill_blackCell.png",CCRect(14, 11, 2, 2),cellClick)
        cellBg:setAnchorPoint(ccp(0.5,0.5))
        cellBg:setContentSize(CCSizeMake(self.cellWidth,self.cellHeight-5))
        cellBg:setPosition(G_VisibleSizeWidth/2,self.cellHeight/2)
        cellBg:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(cellBg)

        local bgWidth = cellBg:getContentSize().width
        local bgHeight = cellBg:getContentSize().height

        if cellData then

            local gradeSp = CCSprite:createWithSpriteFrameName(crossDrillVoApi:getGradePic(crossDrillVoApi:getGrade(userRank)))
            gradeSp:setAnchorPoint(ccp(0.5,0.5))
            gradeSp:setPosition(55,bgHeight/2)
            gradeSp:setScale(100/gradeSp:getContentSize().height)
            cellBg:addChild(gradeSp)

            local params = {}
            params.posX = gradeSp:getPositionX() + 55
            params.headWidth = bgHeight-50
            params.posY = bgHeight/2+params.headWidth/2
            params.parent = cellBg
            params.pic = userHeadPic
            params.border = headBorder
            params.add = headAdd
            G_addPhotoCommon(params)

            local rankLabel=GetTTFLabel(userRank,18)
            rankLabel:setPosition(params.posX+params.headWidth+35,params.posY-10)
            cellBg:addChild(rankLabel,3)
            
            local rankSp
            if tonumber(userRank)==1 then
                rankSp=CCSprite:createWithSpriteFrameName("top1.png")
            elseif tonumber(userRank)==2 then
                rankSp=CCSprite:createWithSpriteFrameName("top2.png")
            elseif tonumber(userRank)==3 then
                rankSp=CCSprite:createWithSpriteFrameName("top3.png")
            end
            if rankSp then
                rankSp:setScale(0.8)
                rankSp:setPosition(rankLabel:getPositionX(),rankLabel:getPositionY())
                cellBg:addChild(rankSp,4)
                rankLabel:setVisible(false)
            else
                local rankBg = CCSprite:createWithSpriteFrameName("crossDrill_rankBg.png")
                rankBg:setPosition(rankLabel:getPositionX(),rankLabel:getPositionY())
                cellBg:addChild(rankBg,2)
            end

            local nameLb = GetTTFLabelWrap(crossDrillVoApi:getChallengerName(userNickName,userId,userServerId),G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(rankLabel:getPositionX()+30,rankLabel:getPositionY())
            cellBg:addChild(nameLb)

            local powerIcon = CCSprite:createWithSpriteFrameName("crossDrill_fightIcon.png")
            powerIcon:setAnchorPoint(ccp(0.5,0))
            powerIcon:setPosition(rankLabel:getPositionX(),params.posY-params.headWidth-10)
            powerIcon:setScale(30/powerIcon:getContentSize().height)
            cellBg:addChild(powerIcon)

            local powerLb = GetTTFLabelWrap(FormatNumber(userPower),G_getLS(20,16),CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            powerLb:setAnchorPoint(ccp(0,0.5))
            powerLb:setPosition(powerIcon:getPositionX()+powerIcon:getContentSize().width*powerIcon:getScale()/2+5,powerIcon:getPositionY()+powerIcon:getContentSize().height*powerIcon:getScale()/2)
            cellBg:addChild(powerLb)

            local coinSp = crossDrillVoApi:getCoinSp()
            coinSp:setAnchorPoint(ccp(0,0.5))
            coinSp:setPosition(powerLb:getPositionX()+powerLb:getContentSize().width*powerIcon:getScale()+10,powerLb:getPositionY()-3)
            coinSp:setScale(50/coinSp:getContentSize().height)
            cellBg:addChild(coinSp)

            local coinGetLb = GetTTFLabel(crossDrillVoApi:getCoinOutputStr(userRank, coinAddRate),G_getLS(20,16))
            coinGetLb:setAnchorPoint(ccp(0,0.5))
            coinGetLb:setPosition(coinSp:getPositionX()+coinSp:getContentSize().width*coinSp:getScale()+2,coinSp:getPositionY())
            cellBg:addChild(coinGetLb)

            local function operatorHandler()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    -- 检查剩余挑战次数
                    if crossDrillVoApi:getLeftTimes()<=0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_battlePrompt2"),28)
                        return false
                    end
                    crossDrillVoApi:showSetTroopDialog(self.layerNum+1,cellData,self)
                end
            end

            local attackItem=GetButtonItem6("crossDrill_attackBtn.png",operatorHandler,getlocal("sham_fightTitle"),G_getLS(20,16))
            attackItem:setPosition(bgWidth-55,bgHeight/2)

            local touchBg = LuaCCScale9Sprite:createWithSpriteFrameName("crossDrill_blackCell.png",CCRect(14, 11, 2, 2),operatorHandler)
            touchBg:setAnchorPoint(ccp(0.5,0.5))
            touchBg:setContentSize(CCSizeMake(attackItem:getContentSize().width+20,bgHeight))
            touchBg:setPosition(attackItem:getPositionX(),attackItem:getPositionY())
            touchBg:setTouchPriority(-(self.layerNum-1)*20-3)
            touchBg:setVisible(false)
            cell:addChild(touchBg)

            local operatorBtn=CCMenu:createWithItem(attackItem)
            operatorBtn:setPosition(0,0)
            operatorBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(operatorBtn)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function crossDrillSelectUserDialog:refreshGradeSp()
    if self.contentBg == nil then
        do return end
    end

    local function initBg()
        local jpgPath = crossDrillVoApi:getGradePicBg(self.curGrade)
        self.gradeBg = G_addSp_noPlist(self.contentBg, jpgPath, ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90), {anchorCcp=ccp(0.5,1)})
    end

    local function initSp()
        self.gradeSp = CCSprite:createWithSpriteFrameName(crossDrillVoApi:getGradePic(self.curGrade))
        self.gradeSp:setAnchorPoint(ccp(0.5,0.5))
        self.gradeSp:setPosition(178,self.gradeBg:getContentSize().height/2-2)
        self.gradeBg:addChild(self.gradeSp)
    end

    if self.gradeBg == nil then
        initBg()
    end
    if self.gradeSp == nil then
        initSp()
    end

    if self.curGrade ~= crossDrillVoApi:getMyGrade() then
        self.curGrade = crossDrillVoApi:getMyGrade()
        self.gradeBg:removeFromParentAndCleanup(true)
        self.gradeBg = nil
        initBg()

        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(crossDrillVoApi:getGradePic(self.curGrade))
        self.gradeSp:setDisplayFrame(frame)
    end
end

function crossDrillSelectUserDialog:refreshInfo()
    if self.myRankLb and tolua.cast(self.myRankLb, "CCLabelTTF") then
        self.myRankLb:setString(getlocal("shanBattle_rank",{crossDrillVoApi:getMyRankStr()}))
    end
    if self.coinGetLb and tolua.cast(self.coinGetLb, "CCLabelTTF") then
        self.coinGetLb:setString(crossDrillVoApi:getCoinOutputStr())
    end
end

function crossDrillSelectUserDialog:refreshTime()
    if self.endTimeLb and tolua.cast(self.endTimeLb, "CCLabelTTF") then
        local status,leftTime,statusStr = crossDrillVoApi:getStatusAndLeftTime()
        self.endTimeLb:setString(statusStr.." "..GetTimeStrForDayAndFleetSlot(leftTime))
    end
end

function crossDrillSelectUserDialog:refreshTv(resetFlag)
    self.tvData = self:getShowData()
    self.tvNum = SizeOfTable(self.tvData)
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        if resetFlag == true then
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function crossDrillSelectUserDialog:getShowData()
    return crossDrillVoApi:getOpponentList()
end

function crossDrillSelectUserDialog:refreshLeftTimes()
    if self.leftTimesLb and tolua.cast(self.leftTimesLb, "CCLabelTTF") then
        local curNum, MaxNum = crossDrillVoApi:getLeftTimes()
        self.leftTimesLb:setString(getlocal("xxl_fight_lb6",{curNum,MaxNum}))
        self.buyTimesItem:setPosition(self.leftTimesLb:getPositionX()+self.leftTimesLb:getContentSize().width/2+5,self.leftTimesLb:getPositionY()-self.leftTimesLb:getContentSize().height/2)
    end
end

function crossDrillSelectUserDialog:refreshUserHandler()
    local function refreshCallBack()
        self:refreshTv(true)
    end
    crossDrillVoApi:requestRefreshUserList(refreshCallBack)
end

function crossDrillSelectUserDialog:tick()
    self:refreshTime()
    self:refreshLeftTimes()
end

function crossDrillSelectUserDialog:dispose()
    base:removeFromNeedRefresh(self)

    self.bgLayer = nil
    self = nil

    G_rp("public/crossDrill/crossDrillImage1")
end
