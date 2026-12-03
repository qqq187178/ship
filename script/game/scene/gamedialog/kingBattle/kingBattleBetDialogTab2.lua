-- 王者之争 竞猜第一页 胜负支持
kingBattleBetDialogTab2={}
function kingBattleBetDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.statusPointTb = {}

	return nc
end

function kingBattleBetDialogTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
    base:addNeedRefresh(self)
	return self.bgLayer
end

function kingBattleBetDialogTab2:initTabLayer()

    local posY = G_SH-190
    
    local coinBgSp = G_addScale9Sp(self.bgLayer, ccp(20, posY), "ac_common_bkg.png", CCRect(1,1,2,2), CCSizeMake(150, 40), {anchorCcp=ccp(0,0.5), childNum=1})
    local itemWidth = 35
    local coinItemSp = G_addItem(coinBgSp, self.layerNum, ccp(20,G_getH(coinBgSp)/2), itemWidth, kingBattleVoApi:getBetCoinItem(2), {isNoBg=true,isShowNum=false,anchorCcp=ccp(0.5,0.5)})
    self.coinNumLb = G_addWrapLb(coinBgSp, ccp(G_getPx(coinItemSp)+itemWidth/2+5, G_getPy(coinItemSp)), FormatNumber(kingBattleVoApi:getBetCoinNum(2)), 20, 70, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        kingBattleVoApi:showBetCoinGetWay(2,self.layerNum+1)
    end
    G_addBtn(coinBgSp, self.layerNum, ccp(G_getW(coinBgSp), G_getH(coinBgSp)/2), nil, "newUI_plus1.png","newUI_plus1.png", clickHandler, {scale=itemWidth/50, useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=6, childNum=1})

    local barCellLength = 120
    local cellNum = SizeOfTable(kingBattleVoApi:getCfg("guessList2"))
    self.statusBarWidth = barCellLength * cellNum
    local statusBarBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2-self.statusBarWidth/2,posY-50), "newUI_proBkg4.png", CCRect(136, 9, 2, 2), CCSizeMake(self.statusBarWidth, 20), {anchorCcp=ccp(0,0.5), childNum=1} )
    self.statusBarSp = G_addSp(statusBarBg, ccp(2, G_getH(statusBarBg)/2), "newUI_pro4.png", {anchorCcp=ccp(0,0.5), childNum=1, noTouch=true})
    self.statusBarSp:setScaleX(0)
    local pointStrList = self:getStatusList()
    for i=1,cellNum,1 do
        local stagePointSp = G_addSp(statusBarBg, ccp(barCellLength*(i-1), G_getH(statusBarBg)/2), "kingBattle_point1.png", {anchorCcp=ccp(0.5,0.5), childNum=2, noTouch=true})
        local sp = G_addSp(stagePointSp, getCenterPoint(stagePointSp), "kingBattle_point2.png", {tag=11, anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})
        local borderSp = G_addSp(stagePointSp, getCenterPoint(stagePointSp), "kingBattle_point3.png", {tag=12, anchorCcp=ccp(0.5,0.5), childNum=2, noTouch=true})
        self.statusPointTb[i] = stagePointSp
        sp:setVisible(false)
        borderSp:setVisible(false)
        G_addWrapLb(statusBarBg, ccp(G_getPx(stagePointSp),-20), pointStrList[i], G_getLS(19,16), barCellLength-5, {anchorCcp=ccp(0,1), childNum=3, lbType="left", lbTypeV="top"})
    end

    self.cellWidth = G_SW
    self.cellHeight = 180
    self.dataList = kingBattleVoApi:getVictorBetList()
    self.totalNum = SizeOfTable(self.dataList)
    self.tvNum = math.ceil(self.totalNum / 2)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-330),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(0,10)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
        G_addWrapLb(self.bgLayer, ccp(G_SW/2, (G_SH-230)/2), getlocal("serverWarLocal_noData"), G_t4, 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH-220)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)
end

local itemWidth = 30
function kingBattleBetDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function clickCellHandler(p1,p2,tag)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local cellData = self.dataList[tag]
                local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(cellData)
                local function operateCallBack()
                    self:refreshTv(true)
                end
                kingBattleVoApi:showBetDownSD(self.layerNum+1,allianceInfo,2,operateCallBack,cellData)
            end
        end

        for i=1,2,1 do
            local cellIdx = 2*idx+i
            if cellIdx <= self.totalNum then
                local cellData = self.dataList[cellIdx]
                local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(cellData)
                local bgWidth, bgHeight = 290, 160
                local cellBg = G_addScale9Sp(cell, ccp(self.cellWidth/4+(i-1)*self.cellWidth/2,self.cellHeight/2), "kingBattle_bet_cell2.png", CCRect(15,15,2,2), CCSizeMake(bgWidth, bgHeight), {callFun=clickCellHandler, layerNum=self.layerNum, tag=cellIdx, touchNum=3, anchorCcp=ccp(0.5,0.5), childNum=1})
                local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceInfo[5][1],allianceInfo[5][2],allianceInfo[5][3],allianceInfo[5][4],1)
                if allianceSp then
                    local scale=115/G_getH(allianceSp)
                    allianceSp:setScale(scale)
                    allianceSp:setAnchorPoint(ccp(0.5, 0.5))
                    allianceSp:setPosition(70, bgHeight-75)
                    cellBg:addChild(allianceSp, 1)

                    allianceIcon:setAnchorPoint(ccp(0.5,0.5))
                    allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
                    allianceSp:addChild(allianceIcon,1)

                    G_addSp(allianceSp, ccp(G_getW(allianceSp)*0.5, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})
                end
                local platAndServerLb = G_addWrapLb(cellBg, ccp(130, bgHeight-15), allianceInfo[1], G_getLS(20,16), 125, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
                local nameLb = G_addWrapLb(cellBg, ccp(G_getPx(platAndServerLb), G_getPy(platAndServerLb)-G_getH(platAndServerLb)-5), allianceInfo[2], G_getLS(20,16), G_getW(platAndServerLb), {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
                local totalLb = G_addWrapLb(cellBg, ccp(G_getPx(nameLb), G_getPy(nameLb)-G_getH(nameLb)-5), getlocal("kingBattle_betAllPlat"), G_getLS(20,16), G_getLS(60,80), {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
                local mySelfLb = G_addWrapLb(cellBg, ccp(G_getPx(totalLb), G_getPy(totalLb)-G_getH(totalLb)-5), getlocal("kingBattle_betMy"), G_getLS(20,16), G_getLS(60,80), {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

                local totalCoinItemSp = G_addItem(cellBg, self.layerNum, ccp(G_getPx(totalLb)+G_getW(totalLb),G_getPy(totalLb)-G_getH(totalLb)/2), itemWidth, kingBattleVoApi:getBetCoinItem(2), {isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5)})
                G_addWrapLb(cellBg, ccp(G_getPx(totalCoinItemSp)+itemWidth+2, G_getPy(totalCoinItemSp)), FormatNumber(kingBattleVoApi:getVictorBetTotalNum(cellData)), 18, 70, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

                local myBetNum = kingBattleVoApi:getVictorBetMyNum(cellData)
                local mySelfCoinItemSp = G_addItem(cellBg, self.layerNum, ccp(G_getPx(mySelfLb)+G_getW(mySelfLb),G_getPy(mySelfLb)-G_getH(mySelfLb)/2), itemWidth, kingBattleVoApi:getBetCoinItem(2), {isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5)})
                G_addWrapLb(cellBg, ccp(G_getPx(mySelfCoinItemSp)+itemWidth+2, G_getPy(mySelfCoinItemSp)), FormatNumber(myBetNum), 18, 70, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

                if myBetNum > 0 then
                    G_addSp(cellBg, ccp(15, bgHeight-10), "kingBattle_bet_flag.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=9})
                end

                local kingTurn = kingBattleVoApi:getKingScheduleTurn()
                if kingTurn == 5 or (kingTurn == 4 and kingBattleVoApi:getTimeLV() > 10) or kingBattleVoApi:checkIsOut(cellData) == true then
                    local function clickForbid()
                        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            if kingTurn == 5 or (kingTurn == 4 and kingBattleVoApi:getTimeLV() > 10) then
                                G_showTipsDialog(getlocal("kingBattle_betPrompt2"))
                            else
                                G_showTipsDialog(getlocal("kingBattle_betPrompt3"))
                            end
                        end
                    end
                    G_addScale9Sp(cellBg, getCenterPoint(cellBg), "kingBattle_bet_cell3.png", CCRect(15,15,2,2), CCSizeMake(bgWidth, bgHeight), {callFun=clickForbid, layerNum=self.layerNum, anchorCcp=ccp(0.5,0.5), touchNum=4, childNum=10})
                end
            end
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function kingBattleBetDialogTab2:refreshTv(recordPos)
    if self.parent and self.parent:checkCanRefresh() == true then
        G_showLoginLoading()
        if self.tv then
            self.dataList = kingBattleVoApi:getVictorBetList()
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            if recordPos == true then
                self.tv:recoverToRecordPoint(recordPoint)
            end
            if G_isNull(self.coinNumLb) == false then
                self.coinNumLb:setString(FormatNumber(kingBattleVoApi:getBetCoinNum(2)))
            end
        end
        G_cancleLoginLoading()
    end
end

function kingBattleBetDialogTab2:getStatusList()
    local cfg = kingBattleVoApi:getCfg("guessList2")
    local st = kingBattleVoApi:getMatchSt()
    local bRet = {}
    for k,v in pairs(cfg) do
        local s = st + v.days[1] * kingBattleVoApi:getOneDayTimes()
        local e = st + v.days[2] * kingBattleVoApi:getOneDayTimes()
        bRet[k] = getlocal("kingBattle_betRate",{v.rate}) .. "\n" .. G_getDateStr(s-1,false,true) .. "~" .. G_getDateStr(e-1,false,true)
    end
    return bRet
end

function kingBattleBetDialogTab2:refreshStatusBar()
    if G_isNull(self.statusBarSp) == true then
        do return end
    end
    local status, leftTime, totalTime = kingBattleVoApi:getStatus()
    local total = 4 -- 5个格子
    if status > 20 then -- 淘汰赛开始
        local gone = (totalTime - leftTime) / totalTime
        local turn = status % 20
        gone = gone + turn - 1
        for k,v in pairs(self.statusPointTb) do
            if gone >= (k - 1) then
                local sp = tolua.cast(v:getChildByTag(11),"CCSprite")
                if sp then
                    sp:setVisible(true)
                end
                if math.floor(gone) == (k - 1) then
                    local borderSp = tolua.cast(v:getChildByTag(12),"CCSprite")
                    if borderSp then
                        borderSp:setVisible(true)
                    end
                end
            end
        end
        local per = gone / total 
        if per > 1 then
            per = 1
        end
        self.statusBarSp:setScaleX((per * self.statusBarWidth) / G_getW(self.statusBarSp))
    end
end

function kingBattleBetDialogTab2:tick()

    if self.parent:checkCanRefresh() == false then
        do return end
    end

    self:refreshStatusBar()
end

function kingBattleBetDialogTab2:dispose()

    base:removeFromNeedRefresh(self)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
