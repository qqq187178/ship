
-- 跨服军演 主界面
crossDrillDialog=commonDialog:new()

function crossDrillDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.jpgList = {}
    nc.pageIdx = 0

    G_ap("public/crossDrill/crossDrillImage1")
    G_ap("public/crossDrill/crossDrillImage2")

    return nc
end

function crossDrillDialog:initTableView()

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self.curGrade = crossDrillVoApi:getMyGrade()
    self.curRank = crossDrillVoApi:getMyRank()

    self:initContent()

    base:addNeedRefresh(self)

    local function refreshListener(event,data)
        if self.curRank ~= crossDrillVoApi:getMyRank() and tolua.cast(self.bgLayer, "CCLayer") then
            self.curRank = crossDrillVoApi:getMyRank()
            self:refreshGradeSp()
            self:refreshInfo()
            if data and data.noRank ~= true then
                self:refreshTv(true)
            end
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("crossDrill.main.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("crossDrill.main.refresh",refreshListener)
    end
end

function crossDrillDialog:initContent()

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
    self.myRankLb:setPosition(335,self.gradeBg:getPositionY()-65)
    self.contentBg:addChild(self.myRankLb,2)

    local fightFontLb = GetTTFLabelWrap(getlocal("platWar_power",{FormatNumber(playerVoApi:getPlayerPower())}),G_getLS(22,16),CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    fightFontLb:setAnchorPoint(ccp(0,0.5))
    fightFontLb:setPosition(self.myRankLb:getPositionX(),self.myRankLb:getPositionY()-self.myRankLb:getContentSize().height - 25)
    self.contentBg:addChild(fightFontLb,2)

    local coinSp = crossDrillVoApi:getCoinSp()
    coinSp:setAnchorPoint(ccp(0,0.5))
    coinSp:setPosition(fightFontLb:getPositionX()-8,fightFontLb:getPositionY()-fightFontLb:getContentSize().height - 25)
    coinSp:setScale(40/coinSp:getContentSize().height)
    self.contentBg:addChild(coinSp,2)

    self.coinGetLb = GetTTFLabel(crossDrillVoApi:getCoinOutputStr(),G_getLS(22,16))
    self.coinGetLb:setAnchorPoint(ccp(0,0.5))
    self.coinGetLb:setPosition(coinSp:getPositionX()+coinSp:getContentSize().width*coinSp:getScale()+5,coinSp:getPositionY())
    self.contentBg:addChild(self.coinGetLb,2)

    self.endTimeLb = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.endTimeLb:setAnchorPoint(ccp(0.5,1))
    self.endTimeLb:setPosition(G_VisibleSizeWidth/2,self.gradeBg:getPositionY()-self.gradeBg:getContentSize().height-10)
    self.contentBg:addChild(self.endTimeLb,2)
    self:refreshTime()

    self:refreshTv()
    self.cellWidth = G_VisibleSizeWidth-30
    self.cellHeight = 135

    local posY1,posY2 = self.endTimeLb:getPositionY()-self.endTimeLb:getContentSize().height, 130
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

    local btnPosX = G_getIconSequencePosx(2,G_VisibleSizeWidth/5,G_VisibleSizeWidth/2,5)

    local function operatorHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag==101 then -- 防守建队
            crossDrillVoApi:showSetTroopDialog(self.layerNum + 1)
        elseif tag==102 then -- 战斗记录
            crossDrillVoApi:showRecordDialog(self.layerNum + 1)
        elseif tag==103 then -- 挑战
            crossDrillVoApi:showSelectUserDialog(self.layerNum + 1)
        elseif tag==104 then -- 段位奖励
            crossDrillVoApi:showGradeRewardSmallDialog(self.layerNum + 1,self)
        elseif tag==105 then -- 商店
            crossDrillVoApi:showShopDialog(self.layerNum + 1)
        -- elseif tag==106 then -- 下一页
        --     self:clickPageHandler(1)
        -- elseif tag==107 then -- 上一页
        --     self:clickPageHandler(-1)
        end
    end
    local arenaItem=GetButtonItem6("crossDrill_troop.png",operatorHandler)--,getlocal("crossDrill_btn1"),G_getLS(23,18),nil,150,1)
    arenaItem:setPosition(btnPosX[1],65)

    local popularItem=GetButtonItem6("adj_icon_record.png",operatorHandler)--,getlocal("crossDrill_btn2"),G_getLS(23,18),nil,150,1)
    popularItem:setPosition(btnPosX[2]-25,arenaItem:getPositionY())

    local vsItem=GetButtonItem6("newUI_btn2.png",operatorHandler,getlocal("sham_fightTitle"),G_getLS(23,18))
    vsItem:setPosition(btnPosX[3],arenaItem:getPositionY())

    self.redPointSpForVs = CCSprite:createWithSpriteFrameName("newNumBg.png")
    self.redPointSpForVs:setPosition(vsItem:getContentSize().width, vsItem:getContentSize().height)
    self.redPointSpForVs:setVisible(false)
    vsItem:addChild(self.redPointSpForVs,1)

    local rankItem=GetButtonItem6("adj_icon_rewardPreview.png",operatorHandler)--,getlocal("crossDrill_btn3"),G_getLS(23,18),nil,150,1)
    rankItem:setPosition(btnPosX[4]+25,arenaItem:getPositionY())

    local shopItem=GetButtonItem6("crossDrill_market.png",operatorHandler)--,getlocal("crossDrill_btn4"),G_getLS(23,18),nil,150,1)
    shopItem:setPosition(btnPosX[5],arenaItem:getPositionY())

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
            getlocal("crossDrill_mainInfo1"),
            getlocal("crossDrill_mainInfo2"),
            getlocal("crossDrill_mainInfo3",{crossDrillVoApi:getConfig("maxScore")}),}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("shuoming"),strTb,nil,23)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11)
    infoItem:setPosition(G_VisibleSizeWidth-65,G_VisibleSizeHeight-145)
    
    local operatorBtn=CCMenu:create()
    operatorBtn:addChild(arenaItem)
    operatorBtn:addChild(popularItem)
    operatorBtn:addChild(rankItem)
    operatorBtn:addChild(shopItem)
    operatorBtn:addChild(vsItem)
    operatorBtn:addChild(infoItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(operatorBtn,2)

    arenaItem:setTag(101)
    popularItem:setTag(102)
    vsItem:setTag(103)
    rankItem:setTag(104)
    shopItem:setTag(105)

    -- self:initPageBtn(posY2-30)

    self:refreshBox()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function crossDrillDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local index = idx+1
        local cellData = self.tvData[index]

        if cellData == nil then
            do return cell end
        end

        local userServerId = cellData[1]
        local userId = cellData[2]
        local userRank = cellData[3]
        local userPower = cellData[4]
        local userHeadPic = cellData[5]
        local headBorder = cellData[6]
        local headAdd = cellData[7]
        local userNickName = cellData[8]
        local troopId = cellData[9]
        local coinAddRate = cellData[10] or 0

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
                crossDrillVoApi:showTroopDetailSmallDialog(self.layerNum+1,self,showTroopCallBack,cellData,1)
            end
        end

        local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("crossDrill_cell"..crossDrillVoApi:getGrade(userRank)..".png",CCRect(5, 64, 2, 2),cellClick)
        cellBg:setAnchorPoint(ccp(0.5,0.5))
        cellBg:setContentSize(CCSizeMake(self.cellWidth,self.cellHeight-5))
        cellBg:setPosition(G_VisibleSizeWidth/2,self.cellHeight/2)
        cellBg:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(cellBg)

        local bgWidth = cellBg:getContentSize().width
        local bgHeight = cellBg:getContentSize().height

        if cellData then

            local params = {}
            params.posX = 15
            params.posY = bgHeight-10
            params.headWidth = bgHeight-20
            params.parent = cellBg
            params.pic = userHeadPic
            params.border = headBorder
            params.add = headAdd
            G_addPhotoCommon(params)

            local rankLabel=GetTTFLabel(userRank,18)
            rankLabel:setPosition(params.posX+params.headWidth+35,params.posY-20)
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
            powerIcon:setPosition(rankLabel:getPositionX(),params.posY-params.headWidth)
            cellBg:addChild(powerIcon)

            local powerLb = GetTTFLabelWrap(FormatNumber(userPower),G_getLS(20,16),CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            powerLb:setAnchorPoint(ccp(0,0.5))
            powerLb:setPosition(powerIcon:getPositionX()+powerIcon:getContentSize().width/2+5,powerIcon:getPositionY()+powerIcon:getContentSize().height/2)
            cellBg:addChild(powerLb)

            local coinSp = crossDrillVoApi:getCoinSp()
            coinSp:setAnchorPoint(ccp(0,0.5))
            coinSp:setPosition(powerLb:getPositionX()+powerLb:getContentSize().width+10,powerLb:getPositionY()-3)
            coinSp:setScale(50/coinSp:getContentSize().height)
            cellBg:addChild(coinSp)

            local coinGetLb = GetTTFLabel(crossDrillVoApi:getCoinOutputStr(userRank, coinAddRate),G_getLS(20,16))
            coinGetLb:setAnchorPoint(ccp(0,0.5))
            coinGetLb:setPosition(coinSp:getPositionX()+coinSp:getContentSize().width*coinSp:getScale()+2,coinSp:getPositionY())
            cellBg:addChild(coinGetLb)

            local gradeSp = CCSprite:createWithSpriteFrameName(crossDrillVoApi:getGradeIconPic(crossDrillVoApi:getGrade(userRank)))
            gradeSp:setAnchorPoint(ccp(0.5,0.5))
            gradeSp:setPosition(bgWidth-65,bgHeight/2)
            cellBg:addChild(gradeSp)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function crossDrillDialog:addJpg(path)
    self.jpgList[path] = 1
end

function crossDrillDialog:removeJpg()
    for k, v in pairs(self.jpgList) do
        G_rj(k)
    end
end

function crossDrillDialog:refreshGradeSp()
    if self.contentBg == nil then
        do return end
    end

    local function initBg()
        local jpgPath = crossDrillVoApi:getGradePicBg(self.curGrade)
        self.gradeBg = G_addSp_noPlist(self.contentBg, jpgPath, ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-85), {anchorCcp=ccp(0.5,1), childNum=1})
        self:addJpg(jpgPath)

        self.gradeSp = nil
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
        if tolua.cast(self.gradeBg, "LuaCCSprite") then
            self.gradeBg:removeFromParentAndCleanup(true)
            self.gradeBg = nil
        end
        self:removeJpg()

        initBg()
        initSp()
    end
end

function crossDrillDialog:refreshInfo()
    if self.myRankLb then
        self.myRankLb:setString(getlocal("shanBattle_rank",{crossDrillVoApi:getMyRankStr()}))
    end
    if self.coinGetLb then
        self.coinGetLb:setString(crossDrillVoApi:getCoinOutputStr())
    end
end

function crossDrillDialog:refreshTime()
    if self.endTimeLb then
        local status,leftTime,statusStr = crossDrillVoApi:getStatusAndLeftTime()
        self.endTimeLb:setString(statusStr.." "..GetTimeStrForDayAndFleetSlot(leftTime))
    end
end

function crossDrillDialog:clickPageHandler()
    -- self.pageIdx = self.pageIdx + diff
    -- local maxIdx = self:getPageIdxMax()
    -- if self.pageIdx > maxIdx then
    --     self.pageIdx = 0
    -- end
    -- if self.pageIdx < 0 then
    --     self.pageIdx = maxIdx
    -- end
    local function pageCallBack()
        -- if self.pageIdxLb then
        --     self.pageIdxLb:setString(self.pageIdx+1)
        -- end
        self:refreshTv()
    end
    crossDrillVoApi:getRankPageData(self.pageIdx, pageCallBack)
end

function crossDrillDialog:refreshTv(resetFlag)
    self.tvData = self:getShowData()
    self.tvNum = crossDrillVoApi:getOnePageNum()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        if resetFlag == true then
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function crossDrillDialog:getShowData()
    return crossDrillVoApi:getRankList(self.pageIdx)
end

function crossDrillDialog:refreshBox()
    if self.boxSp == nil then
        local function clickBoxHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.boxSp and tolua.cast(self.boxSp,"LuaCCSprite") then
                local scale1 = CCScaleTo:create(0.1,0.9,0.9)
                local scale2 = CCScaleTo:create(0.1,1,1)
                local seq = G_getActionSequence({scale1,scale2})
                self.boxSp:runAction(seq)
            end
            local function getCoinCallBack()
                self:refreshBox()
            end
            crossDrillVoApi:requestGetCoin(getCoinCallBack)
        end
        self.boxStatus = crossDrillVoApi:getBoxStatus()
        self.boxSp = LuaCCSprite:createWithSpriteFrameName("crossDrill_box"..self.boxStatus..".png",clickBoxHandler)
        self.boxSp:setPosition(G_VisibleSizeWidth-70, G_VisibleSizeHeight-250)
        self.boxSp:setTouchPriority(-(self.layerNum-1)*20-6)
        self.contentBg:addChild(self.boxSp,3)

        self.boxActionSp = CCSprite:createWithSpriteFrameName("crossDrill_boxAction1.png")
        self.boxActionSp:setPosition(self.boxSp:getContentSize().width/2,self.boxSp:getContentSize().height/2)
        self.boxActionSp:setVisible(false)
        self.boxActionSp:setScale(2)
        self.boxSp:addChild(self.boxActionSp)

        local boxAction = G_getImageSequenceAnimate("crossDrill_boxAction",1,10,0.07,true)
        self.boxActionSp:runAction(boxAction)

        self.redPointSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
        self.redPointSp:setPosition(110,65)
        self.redPointSp:setVisible(false)
        self.boxSp:addChild(self.redPointSp)

        -- self.boxCoinLb = GetTTFLabelWrap(getlocal("ac_redbagback_lb3",{crossDrillVoApi:getBoxCurScore(),crossDrillVoApi:getScoreMax()}),G_t5,CCSizeMake(self.boxSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        -- self.boxCoinLb:setAnchorPoint(ccp(0.5,0))
        -- self.boxCoinLb:setPosition(self.boxSp:getContentSize().width/2,0)
        -- self.boxSp:addChild(self.boxCoinLb)
    else
        if self.boxStatus ~= crossDrillVoApi:getBoxStatus() then
            self.boxStatus = crossDrillVoApi:getBoxStatus()
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crossDrill_box"..self.boxStatus..".png")
            self.boxSp:setDisplayFrame(frame)
        end
        if self.boxStatus == 2 then
            self.boxActionSp:setVisible(true)
        else
            self.boxActionSp:setVisible(false)
        end

        if self.redPointSp and tolua.cast(self.redPointSp, "CCSprite") then
            if crossDrillVoApi:getBoxCurScore() < crossDrillVoApi:getScoreMax() then
                self.redPointSp:setVisible(false)
            else
                self.redPointSp:setVisible(true)
            end
        end
        -- self.boxCoinLb:setString(getlocal("ac_redbagback_lb3",{crossDrillVoApi:getBoxCurScore(),crossDrillVoApi:getScoreMax()}))
    end
end

function crossDrillDialog:getPageIdxMax()
    local maxIdx = math.floor(100 / crossDrillVoApi:getOnePageNum())
    return maxIdx
end

function crossDrillDialog:initPageBtn(posY)

    self.pageIdx = 0
    local maxIdx = self:getPageIdxMax()
    self.pageBtnTb = {}
    local posXTb = G_getIconSequencePosx(2,55,G_VisibleSizeWidth/2,maxIdx)

    local function clickPageBtn(p1,p2,tag)
        if tag == (self.pageIdx+1) then
            do return end
        end

        if self.pageBtnTb[self.pageIdx+1] and tolua.cast(self.pageBtnTb[self.pageIdx+1],"LuaCCSprite") then
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crossDrill_pagePoint1.png")
            self.pageBtnTb[self.pageIdx+1]:setDisplayFrame(frame)
        end

        if tag > self.pageIdx+1 then
            self.pageIdx = self.pageIdx + 1
            if self.pageIdx > 4 then
                self.pageIdx = 0
            end
        elseif tag < self.pageIdx+1 then
            self.pageIdx = self.pageIdx - 1
            if self.pageIdx < 0 then
                self.pageIdx = 4
            end
        end

        self:clickPageHandler()

        if self.pageBtnTb[self.pageIdx+1] and tolua.cast(self.pageBtnTb[self.pageIdx+1],"LuaCCSprite") then
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crossDrill_pagePoint2.png")
            self.pageBtnTb[self.pageIdx+1]:setDisplayFrame(frame)
        end
    end

    for k = 1, maxIdx, 1 do

        local pageSp = LuaCCSprite:createWithSpriteFrameName("crossDrill_pagePoint"..(k==(self.pageIdx+1) and 2 or 1)..".png",clickPageBtn)
        pageSp:setPosition(posXTb[k],posY)
        pageSp:setTag(k)
        pageSp:setTouchPriority(-(self.layerNum-1)*20-6)
        self.contentBg:addChild(pageSp)

        self.pageBtnTb[k] = pageSp
    end

    local function operatorHandler(tag)
        local btnTag = tag - 110
        local target = self.pageIdx + 1 + math.pow(-1,btnTag)
        clickPageBtn(nil,nil,target)
    end

    local operatorBtn=CCMenu:create()
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(operatorBtn,2)

    local rightItem=GetButtonItem6("crossDrill_arrow.png",operatorHandler)
    rightItem:setPosition(posXTb[maxIdx] + 80,posY)
    operatorBtn:addChild(rightItem)
    rightItem:setTag(110)

    local leftItem=GetButtonItem6("crossDrill_arrow.png",operatorHandler)
    leftItem:setRotation(180)
    leftItem:setPosition(posXTb[1] - 80,rightItem:getPositionY())
    operatorBtn:addChild(leftItem)
    leftItem:setTag(111)

    leftItem:setScale(0.8)
    rightItem:setScale(0.8)
    
end

function crossDrillDialog:tick()
    self:refreshTime()
    self:refreshBox()

    if self.redPointSpForVs and tolua.cast(self.redPointSpForVs,"CCSprite") then
        if crossDrillVoApi:getLeftTimes() > 0 then
            self.redPointSpForVs:setVisible(true)
        else
            self.redPointSpForVs:setVisible(false)
        end
    end
end

function crossDrillDialog:dispose()

    eventDispatcher:removeEventListener("crossDrill.main.refresh",self.refreshListener)

    base:removeFromNeedRefresh(self)

    self:removeJpg()

    self.bgLayer = nil
    self = nil

    G_rp("public/crossDrill/crossDrillImage1")
    G_rp("public/crossDrill/crossDrillImage2")
end
