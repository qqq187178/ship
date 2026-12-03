-- 巅峰竞技场 竞技场第一页 对决
peakArenaDialogTab1={}

function peakArenaDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.refreshCdTime = 0

	return nc
end

function peakArenaDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function peakArenaDialogTab1:initContent()

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),function()end)
    topBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,210))
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-170)
    self.bgLayer:addChild(topBg)

    self.gradeSp = CCSprite:createWithSpriteFrameName(peakArenaVoApi:getGradePic(peakArenaVoApi:getMyGrade()))
    self.gradeSp:setAnchorPoint(ccp(0,0.5))
    self.gradeSp:setPosition(35,topBg:getContentSize().height-70)
    topBg:addChild(self.gradeSp)

    -- 晋级
    local function gradeUpHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        peakArenaVoApi:showGradeInfoSmallDialog(self.layerNum+1,self)
    end
    local gradeUpItem = GetButtonItem6("peakArena_btn.png",gradeUpHandler,getlocal("killRace_Grade_change_1"),G_getLS(20,16))
    gradeUpItem:setAnchorPoint(ccp(0.5,0.5))
    gradeUpItem:setPosition(self.gradeSp:getPositionX()+self.gradeSp:getContentSize().width/2,40)

    local function recoderHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        peakArenaVoApi:showRecordDialog(self.layerNum+1)
    end
    local recoderItem = GetButtonItem6("aliencampsite_history_v2.png",recoderHandler,getlocal("arena_fightRecord"),G_getLS(20,18),nil,120,1)
    recoderItem:setAnchorPoint(ccp(1,0.5))
    recoderItem:setPosition(topBg:getContentSize().width-40,topBg:getContentSize().height/2+35)

    self.endTimeLb = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.endTimeLb:setAnchorPoint(ccp(0.5,1))
    self.endTimeLb:setPosition(topBg:getContentSize().width/2,-10)
    topBg:addChild(self.endTimeLb)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local leftTimes, freeNum = peakArenaVoApi:getLeftTimes()
        
        local strTb = {getlocal("peakArena_arenaInfo1"),
            getlocal("peakArena_arenaInfo2",{freeNum}),
            getlocal("peakArena_arenaInfo3")}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(topBg:getContentSize().width-10,-25)
    infoItem:setScale(0.8)

    local operatorBtn=CCMenu:createWithItem(recoderItem)
    operatorBtn:addChild(gradeUpItem)
    operatorBtn:addChild(infoItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    topBg:addChild(operatorBtn,2)

    local rankFontLb = GetTTFLabelWrap(getlocal("shanBattle_rank",{""}),G_getLS(22,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    rankFontLb:setAnchorPoint(ccp(0,1))
    rankFontLb:setPosition(self.gradeSp:getPositionX()+self.gradeSp:getContentSize().width+40,topBg:getContentSize().height-40)
    rankFontLb:setColor(G_subTitleColor)
    topBg:addChild(rankFontLb)

    self.myRankLb = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.myRankLb:setAnchorPoint(ccp(0,0.5))
    self.myRankLb:setPosition(rankFontLb:getPositionX()+rankFontLb:getContentSize().width,rankFontLb:getPositionY()-rankFontLb:getContentSize().height/2)
    topBg:addChild(self.myRankLb)

    local battleTimesFontLb = GetTTFLabelWrap(getlocal("peakArena_battleTimes"),G_getLS(22,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    battleTimesFontLb:setAnchorPoint(ccp(0,1))
    battleTimesFontLb:setPosition(rankFontLb:getPositionX(),rankFontLb:getPositionY()-rankFontLb:getContentSize().height-22)
    battleTimesFontLb:setColor(G_subTitleColor)
    topBg:addChild(battleTimesFontLb)

    self.battleTimesLb = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.battleTimesLb:setAnchorPoint(ccp(0,0.5))
    self.battleTimesLb:setPosition(battleTimesFontLb:getPositionX()+battleTimesFontLb:getContentSize().width,battleTimesFontLb:getPositionY()-battleTimesFontLb:getContentSize().height/2)
    topBg:addChild(self.battleTimesLb)

    local winTimesFontLb = GetTTFLabelWrap(getlocal("peakArena_winTimes1"),G_getLS(22,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    winTimesFontLb:setAnchorPoint(ccp(0,1))
    winTimesFontLb:setPosition(rankFontLb:getPositionX(),battleTimesFontLb:getPositionY()-battleTimesFontLb:getContentSize().height-22)
    winTimesFontLb:setColor(G_subTitleColor)
    topBg:addChild(winTimesFontLb)

    self.winTimesLb = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.winTimesLb:setAnchorPoint(ccp(0,0.5))
    self.winTimesLb:setPosition(winTimesFontLb:getPositionX()+winTimesFontLb:getContentSize().width,winTimesFontLb:getPositionY()-winTimesFontLb:getContentSize().height/2)
    topBg:addChild(self.winTimesLb)

    self.tvData = peakArenaVoApi:getOpponentList()
    self.tvNum = math.ceil((#self.tvData)/2)
    self.cellWidth = G_VisibleSizeWidth-30
    self.cellHeight = 150

	local function tvCallBack(...)
	   	return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(tvCallBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-170-G_is5x(135,160)-210-50),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.tv:setPosition(15,G_is5x(135,160))
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(0)

    local leftTimes,MaxTimes = peakArenaVoApi:getLeftTimes()
    self.leftTimesLb = GetTTFLabel("",G_getLS(22,16))
    self.leftTimesLb:setAnchorPoint(ccp(0.5,0.5))
    self.leftTimesLb:setPosition(G_VisibleSizeWidth/2-20,G_is5x(200,125))
    self.bgLayer:addChild(self.leftTimesLb)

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
            self:refreshContentLabel()
        end
        peakArenaVoApi:buyChallengeTimes(self.layerNum+1,buyCallBack)
    end
    self.addTimesItem=GetButtonItem("acc_more_btn.png","acc_more_btnDown.png","acc_more_btnDown.png",addTimesHandler)
    self.addTimesItem:setAnchorPoint(ccp(0,0.5))
    self.addTimesItem:setPosition(0,self.leftTimesLb:getPositionY())

    local function scoreHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function refreshRedPoint()
            self:refreshScoreRedPoint()
        end
        peakArenaVoApi:showDailyTaskSmallDialog(self.layerNum+1,self,refreshRedPoint)
    end
    self.scoreItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",scoreHandler,nil,getlocal("ac_cwdfs_lab5"),23)
    self.scoreItem:setAnchorPoint(ccp(0.5,0.5))
    self.scoreItem:setPosition(G_VisibleSizeWidth/4,G_is5x(85,55))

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
                self:refreshContentLabel()
                self:refreshTv()
            end
            peakArenaVoApi:requestInitData(refreshCallBack,1,2)
        end
    end
    local refreshItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",refreshHandler,nil,getlocal("near_info_get_another"),23)
    refreshItem:setAnchorPoint(ccp(0.5,0.5))
    refreshItem:setPosition(G_VisibleSizeWidth*3/4,self.scoreItem:getPositionY())

    local bottomBtn=CCMenu:createWithItem(self.addTimesItem)
    bottomBtn:addChild(self.scoreItem)
    bottomBtn:addChild(refreshItem)
    bottomBtn:setPosition(0,0)
    bottomBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(bottomBtn,2)

    self:refreshContentLabel()

    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            self:refreshContentLabel()
            self:refreshTv()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("peakArena.main.refresh",refreshListener)
end

function peakArenaDialogTab1:refreshTv()
    if self.tv then
        self.tvData = peakArenaVoApi:getOpponentList()
        self.tvNum = math.ceil((#self.tvData)/2)
        self.tv:reloadData()
    end
end

function peakArenaDialogTab1:refreshScoreRedPoint()
    if self.scoreItem then
        if peakArenaVoApi:checkCanOneKeyReward()>0 then
            if self.scoreItemFlagSp==nil then
                self.scoreItemFlagSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
                self.scoreItemFlagSp:setAnchorPoint(ccp(0.5,0.5))
                self.scoreItemFlagSp:setPosition(self.scoreItem:getContentSize().width-5,self.scoreItem:getContentSize().height-5)
                self.scoreItemFlagSp:setScale(1.1)
                self.scoreItem:addChild(self.scoreItemFlagSp)
            end
        else
            if self.scoreItemFlagSp then
                self.scoreItemFlagSp:removeFromParentAndCleanup(true)
                self.scoreItemFlagSp = nil
            end
        end
    end
end

function peakArenaDialogTab1:refreshEndTimeLb()
    if self.endTimeLb then
        local status,leftTime = peakArenaVoApi:getStatusAndLeftTime()
        if status<100 then
            self.endTimeLb:setString(getlocal("ac_smpm_lb3",{GetTimeStrForFleetSlot(leftTime)}))
        else
            self.endTimeLb:setString(getlocal("serverwarteam_all_end"))
        end
    end
end

function peakArenaDialogTab1:refreshContentLabel()
    if self.gradeSp then
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(peakArenaVoApi:getGradePic(peakArenaVoApi:getMyGrade()))
        self.gradeSp:setDisplayFrame(frame)
    end
    if self.myRankLb then
        local str = peakArenaVoApi:getMyRank()
        if str==0 then
            str = getlocal("dimensionalWar_out_of_rank")
        end
        self.myRankLb:setString(str)
    end
    if self.battleTimesLb then
        self.battleTimesLb:setString(peakArenaVoApi:getMyBattleTimes())
    end
    if self.winTimesLb then
        self.winTimesLb:setString(peakArenaVoApi:getMyWinTimes())
    end
    if self.leftTimesLb then
        local leftTimes,MaxTimes = peakArenaVoApi:getLeftTimes()
        self.leftTimesLb:setString(getlocal("super_weapon_challenge_num")..leftTimes.." / "..MaxTimes)
        if leftTimes<=0 then
            self.leftTimesLb:setColor(G_ColorRedFlower)
        else
            self.leftTimesLb:setColor(G_ColorWhite)
        end
        if self.addTimesItem then
            self.addTimesItem:setPositionX(self.leftTimesLb:getPositionX()+self.leftTimesLb:getContentSize().width/2+20)
        end
    end
    self:refreshScoreRedPoint()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function peakArenaDialogTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
        
        for k=1,2 do

            local index = idx*2+k
            local cellData = self.tvData[index]

            local function cellClick()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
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
                    local function showOpponentInfo()
                        peakArenaVoApi:showTroopDetailSmallDialog(self.layerNum+1,self,peakArenaVoApi:getOpponentTroopInfo(index,1),index)
                    end
                    peakArenaVoApi:requestOpponentInfo(showOpponentInfo,index,1)
                end
            end

            local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("peakArena_cell.png",CCRect(5, 5, 1, 1),cellClick)
            cellBg:setAnchorPoint(ccp(k==1 and 0 or 1,0.5))
            cellBg:setPosition(k==1 and 0 or self.cellWidth,self.cellHeight/2)
            cellBg:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(cellBg)

            local bgWidth = cellBg:getContentSize().width
            local bgHeight = cellBg:getContentSize().height

            if cellData then

                local params = {}
                params.posX = 10
                params.posY = bgHeight-10
                params.headWidth = 90
                params.parent = cellBg
                params.pic = cellData.pic
                params.border = cellData.bpic==nil and "" or cellData.bpic
                params.add = cellData.apic==nil and "" or cellData.apic
                G_addPhotoCommon(params)

                local gradeLb = GetTTFLabelWrap(peakArenaVoApi:getGradeAndRank(cellData.grade,cellData.rank),G_getLS(20,16),CCSizeMake(105,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                gradeLb:setAnchorPoint(ccp(0.5,0.5))
                gradeLb:setPosition(params.posX+params.headWidth/2,bgHeight-params.headWidth-25)
                cellBg:addChild(gradeLb)

                local higherThanMe = peakArenaVoApi:checkOpponentGradeWithMe(cellData.grade,cellData.rank)
                if higherThanMe~=true then
                    gradeLb:setColor(G_ownedColor)
                end

                local nameLb = GetTTFLabelWrap(peakArenaVoApi:getChallengerName(cellData.nickname),G_getLS(19,16),CCSizeMake(G_getLS(135,145),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0,1))
                nameLb:setPosition(params.posX+params.headWidth+G_getLS(20,10),params.posY)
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
                    if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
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
                        if peakArenaVoApi:checkCanBattle()==false then
                            do return end
                        end
                        if higherThanMe==true then
                            peakArenaVoApi:showSetTroopDialog(self.layerNum+1,index,1)
                        else
                            -- 扫荡 处理
                            local function selectNumCallBack(selectNum)
                                local function raidCallBack(fn,data)
                                    local ret,sData=base:checkServerData(data)
                                    if ret==true then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionRaidFinish"),28)
                                        if sData.data.peakarena.reward then
                                            local rewardTb = FormatItem(sData.data.peakarena.reward)
                                            for k,v in pairs(rewardTb) do
                                                G_addPlayerAward(v.type,v.key,v.id,v.num)
                                            end
                                            G_showRewardTip(rewardTb, true)
                                        end
                                        self:refreshContentLabel()
                                        self:refreshTv()
                                    end
                                end
                                socketHelper:peakArenaRaid(raidCallBack,index,selectNum)
                            end
                            tenderVoApi:showSelectNumSmallDialog(self.layerNum+1,self,peakArenaVoApi:getLeftTimes(),selectNumCallBack,nil,getlocal("peakArena_raidSelectNum"))
                        end
                    end
                end
                local btnStr = getlocal("elite_challenge_raid_btn")
                if higherThanMe==true then
                    btnStr = getlocal("alliance_challenge_fight")
                end
                local challengeItem = GetButtonItem6("peakArena_btn.png",challengeHandler,btnStr,G_getLS(20,16),nil,120)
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

function peakArenaDialogTab1:tick()
    self:refreshEndTimeLb()
end

function peakArenaDialogTab1:dispose()
    eventDispatcher:removeEventListener("peakArena.main.refresh",self.refreshListener)
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self = nil

end
