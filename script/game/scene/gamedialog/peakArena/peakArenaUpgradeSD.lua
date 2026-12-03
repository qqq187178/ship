
-- 巅峰竞技场 晋级 选手界面
peakArenaUpgradeSD=smallDialog:new()
function peakArenaUpgradeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = G_VisibleSizeWidth-20
    nc.dialogHeight = 500
    nc.refreshCdTime = 0 -- 换一批cd
    return nc
end

function peakArenaUpgradeSD:init(layerNum,parent,closeCallBack)

    self.layerNum = layerNum
    self.parent = parent
    self.closeCallBack = closeCallBack
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleLb=GetTTFLabel(getlocal("killRace_Grade_change_1"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self:initContent()

    local function refreshHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if peakArenaVoApi:checkPeakStatus1(1)==false then
            do return end
        end
        if peakArenaVoApi:checkPeakStatus2(3)==false then
            do return end
        end
        if self.refreshCdTime>base.serverTime then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_refreshCd",{self.refreshCdTime-base.serverTime}),28)
        else
            local function refreshCallBack()
                self.refreshCdTime = base.serverTime + peakArenaCfg.main.changeInterval
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                self:initContent()
            end
            peakArenaVoApi:requestInitData(refreshCallBack,2,2)
        end
    end
    local refreshItem = GetButtonItem6("peakArena_btn.png",refreshHandler,getlocal("near_info_get_another"),G_getLS(20,16))
    refreshItem:setAnchorPoint(ccp(0.5,0.5))
    refreshItem:setPosition(self.dialogWidth/2,45)

    local addTimesBgSp = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
    addTimesBgSp:setAnchorPoint(ccp(0,1))
    addTimesBgSp:setPosition(8,self.contentBg:getPositionY()-self.contentBg:getContentSize().height-10)
    self.bgLayer:addChild(addTimesBgSp,1)

    local leftTimes,MaxTimes = peakArenaVoApi:getLeftTimes()
    self.leftTimesLb = GetTTFLabel("",G_getLS(22,16))
    self.leftTimesLb:setAnchorPoint(ccp(0,0.5))
    self.leftTimesLb:setPosition(15,addTimesBgSp:getContentSize().height/2)
    addTimesBgSp:addChild(self.leftTimesLb)
    self:refreshLeftTimes()

    local function addTimesHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if peakArenaVoApi:checkPeakStatus1(1)==false then
            do return end
        end
        if peakArenaVoApi:checkPeakStatus2(3)==false then
            do return end
        end
        local function buyCallBack()
            self:refreshLeftTimes()
        end
        peakArenaVoApi:buyChallengeTimes(layerNum+1,buyCallBack)
    end
    local addTimesItem=GetButtonItem("acc_more_btn.png","acc_more_btnDown.png","acc_more_btnDown.png",addTimesHandler)
    addTimesItem:setAnchorPoint(ccp(0,0.5))
    addTimesItem:setPosition(self.leftTimesLb:getPositionX()+self.leftTimesLb:getContentSize().width+30,addTimesBgSp:getPositionY()-addTimesBgSp:getContentSize().height/2)
    addTimesItem:setScale(0.65)

    local operatorBtn=CCMenu:createWithItem(refreshItem)
    operatorBtn:addChild(addTimesItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(operatorBtn,2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function peakArenaUpgradeSD:refreshLeftTimes()
    if self.leftTimesLb then
        local leftTimes,MaxTimes = peakArenaVoApi:getLeftTimes()
        self.leftTimesLb:setString(getlocal("super_weapon_challenge_num")..leftTimes.." / "..MaxTimes)
        if leftTimes<=0 then
            self.leftTimesLb:setColor(G_ColorRedFlower)
        else
            self.leftTimesLb:setColor(G_ColorWhite)
        end
    end
end

function peakArenaUpgradeSD:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-195))
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(self.dialogWidth/2,self.dialogHeight-55)
    self.bgLayer:addChild(self.contentBg)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local cellWidth = bgWidth
    local cellHeight = 145
    local dataList = peakArenaVoApi:getUpgradeOpponentList()
    local cellNum = math.ceil(SizeOfTable(dataList)/2)
    
    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for k=1,2 do

                local index = idx*2+k
                local cellData = dataList[index]

                local function cellClick()
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        if peakArenaVoApi:checkPeakStatus1(1)==false then
                            do return end
                        end
                        if peakArenaVoApi:checkPeakStatus2(3)==false then
                            do return end
                        end
                        if peakArenaVoApi:getMyGrade()<=0 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_upgradePrompt"),28)
                            do return end
                        end
                        local function showOpponentInfo()
                            peakArenaVoApi:showTroopDetailSmallDialog(self.layerNum+1,self,peakArenaVoApi:getOpponentTroopInfo(index,2))
                        end
                        peakArenaVoApi:requestOpponentInfo(showOpponentInfo,index,2)
                    end
                end

                local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("peakArena_cell.png",CCRect(5, 5, 1, 1),cellClick)
                cellBg:setAnchorPoint(ccp(k==1 and 0 or 1,0.5))
                cellBg:setPosition(k==1 and 5 or cellWidth-5,cellHeight/2)
                cellBg:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(cellBg)

                local bgWidth = cellBg:getContentSize().width
                local bgHeight = cellBg:getContentSize().height

                if cellData then

                    local params = {}
                    params.posX = 10
                    params.posY = bgHeight-5
                    params.headWidth = 90
                    params.parent = cellBg
                    params.pic = cellData.pic
                    params.border = cellData.bpic==nil and "" or cellData.bpic
                    params.add = cellData.apic==nil and "" or cellData.apic
                    G_addPhotoCommon(params)

                    local gradeLb = GetTTFLabelWrap(peakArenaVoApi:getGradeAndRank(cellData.grade,cellData.rank),G_getLS(20,16),CCSizeMake(105,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    gradeLb:setAnchorPoint(ccp(0.5,1))
                    gradeLb:setPosition(params.posX+params.headWidth/2,bgHeight-params.headWidth-10)
                    cellBg:addChild(gradeLb)

                    local nameLb = GetTTFLabelWrap(peakArenaVoApi:getChallengerName(cellData.nickname),G_getLS(19,16),CCSizeMake(G_getLS(135,145),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    nameLb:setAnchorPoint(ccp(0,1))
                    nameLb:setPosition(params.posX+params.headWidth+G_getLS(20,10),params.posY-1)
                    nameLb:setColor(G_weakWarningColor)
                    cellBg:addChild(nameLb)

                    local serverNameLb = GetTTFLabelWrap(GetServerNameByID(cellData.zid),G_getLS(19,16),CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    serverNameLb:setAnchorPoint(ccp(0,0.5))
                    serverNameLb:setPosition(nameLb:getPositionX(),params.posY-params.headWidth/2+3)
                    cellBg:addChild(serverNameLb)

                    local powerLb = GetTTFLabelWrap(getlocal("alliance_info_power")..FormatNumber(cellData.fc),G_getLS(19,16),CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                    powerLb:setAnchorPoint(ccp(0,0))
                    powerLb:setPosition(nameLb:getPositionX(),params.posY-params.headWidth+5)
                    cellBg:addChild(powerLb)

                    local infoSp = CCSprite:createWithSpriteFrameName("peakArena_info.png")
                    infoSp:setAnchorPoint(ccp(0.5,0.5))
                    infoSp:setPosition(bgWidth-25,bgHeight-22)
                    cellBg:addChild(infoSp)

                    local function challengeHandler()
                        if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            peakArenaVoApi:showSetTroopDialog(self.layerNum+1,index,2)
                            self:close()
                        end
                    end
                    local challengeItem = GetButtonItem6("peakArena_btn.png",challengeHandler,getlocal("alliance_challenge_fight"),G_getLS(20,16),nil,120)
                    challengeItem:setAnchorPoint(ccp(0,0))
                    challengeItem:setPosition(nameLb:getPositionX(),5)

                    local operatorBtn=CCMenu:createWithItem(challengeItem)
                    operatorBtn:setPosition(0,0)
                    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-3)
                    cellBg:addChild(operatorBtn)
                end
            end 
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,self.contentBg:getContentSize().height-10),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    self.contentBg:addChild(listTv)
end

function peakArenaUpgradeSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end




