-- 王者之争 竞猜第一页 胜负支持
kingBattleBetDialogTab1={}
function kingBattleBetDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function kingBattleBetDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function kingBattleBetDialogTab1:initTabLayer()

    local posY = G_SH-190
    local st, et = kingBattleVoApi:getBetDate()
    if st and et then
        local dateStr = G_getDateStr(st) .. " ~ " .. G_getDateStr(et)
        G_addWrapLb(self.bgLayer, ccp(G_SW/2,posY), dateStr, 20, 500, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="top"})
    end
    
    local coinBgSp = G_addScale9Sp(self.bgLayer, ccp(20, posY), "ac_common_bkg.png", CCRect(1,1,2,2), CCSizeMake(150, 40), {anchorCcp=ccp(0,0.5), childNum=1})
    local itemWidth = 35
    local coinItemSp = G_addItem(coinBgSp, self.layerNum, ccp(20,G_getH(coinBgSp)/2), itemWidth, kingBattleVoApi:getBetCoinItem(1), {isNoBg=true,isShowNum=false,anchorCcp=ccp(0.5,0.5)})
    self.coinNumLb = G_addWrapLb(coinBgSp, ccp(G_getPx(coinItemSp)+itemWidth/2+5, G_getPy(coinItemSp)), FormatNumber(kingBattleVoApi:getBetCoinNum(1)), 20, 70, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        kingBattleVoApi:showBetCoinGetWay(1,self.layerNum+1)
    end
    G_addBtn(coinBgSp, self.layerNum, ccp(G_getW(coinBgSp), G_getH(coinBgSp)/2), nil, "newUI_plus1.png","newUI_plus1.png", clickHandler, {scale=itemWidth/50, useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=6, childNum=1})

    self.cellWidth = G_SW
    self.cellHeight = 320
    self.dataList, self.tvNum = kingBattleVoApi:getWinBetList()
    -- print("dataList  num == ",self.tvNum)
    -- G_dayin(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-230),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,10)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
        G_addWrapLb(self.bgLayer, ccp(G_SW/2, (G_SH-230)/2), getlocal("serverWarLocal_noData"), G_t4, 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH-220)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)
end

function kingBattleBetDialogTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellBg = G_addScale9Sp(cell, ccp(self.cellWidth/2,self.cellHeight/2), "kingBattle_bet_cell1.png", CCRect(0,40,600,1), CCSizeMake(self.cellWidth-40, self.cellHeight-20), {anchorCcp=ccp(0.5,0.5), childNum=1})
        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        G_addSp(cellBg, ccp(bgWidth/2+31, bgHeight-51), "kingBattle_sche_cellBgW2.png", {scale=1, flipX=true, flipY=true, noTouch=true, anchorCcp=ccp(1, 0.5), childNum=0})
        G_addSp(cellBg, ccp(bgWidth/2-31, bgHeight-51), "kingBattle_sche_cellBgW1.png", {scale=1, noTouch=true, anchorCcp=ccp(0, 0.5), childNum=0})
        G_addSp(cellBg, ccp(bgWidth/2, bgHeight-60), "kingBattle_sche_vs.png", {scale=0.6, noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local teamKeyLb = G_addWrapLb(cellBg, ccp(bgWidth/2, bgHeight-43), "", G_getLS(28,22), 80, {fColor=ccc3(252,227,117), anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="bottom"})

        local betNum = {0, 0}
        local cellData = self.dataList[idx + 1]
        for k=1,2,1 do
            local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(cellData[k])
            local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceInfo[5][1],allianceInfo[5][2],allianceInfo[5][3],allianceInfo[5][4],1)
            if allianceSp then
                local midW=G_getW(allianceSp)*0.5
                local scale=115/G_getH(allianceSp)
                local sx=k==1 and 55 or bgWidth-55
                allianceSp:setScale(scale)
                allianceSp:setAnchorPoint(ccp(0.5, 0.5))
                allianceSp:setPosition(sx, bgHeight-63)
                cellBg:addChild(allianceSp, 1)

                allianceIcon:setAnchorPoint(ccp(0.5,0.5))
                allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
                allianceSp:addChild(allianceIcon,1)

                G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})
            end

            local platAndServerLb = G_addWrapLb(cellBg, ccp(bgWidth/2+math.pow(-1,k)*55, bgHeight-5), allianceInfo[1], G_getLS(18,16), 125, {anchorCcp=ccp(k%2==1 and 1 or 0,1), childNum=1, lbType=k%2==1 and "left" or "right", lbTypeV="top"})
            local nameLb = G_addWrapLb(cellBg, ccp(G_getPx(platAndServerLb), G_getPy(platAndServerLb)-G_getH(platAndServerLb)-5), allianceInfo[2], G_getLS(18,16), G_getW(platAndServerLb), {anchorCcp=ccp(k%2==1 and 1 or 0,1), childNum=1, lbType=k%2==1 and "left" or "right", lbTypeV="top"})
            local powerLb = G_addWrapLb(cellBg, ccp(G_getPx(platAndServerLb), G_getPy(nameLb)-G_getH(nameLb)-5), getlocal("alliance_info_power")..FormatNumber(allianceInfo[3]), G_getLS(18,16), G_getW(platAndServerLb), {anchorCcp=ccp(k%2==1 and 1 or 0,1), childNum=1, lbType=k%2==1 and "left" or "right", lbTypeV="top"})
            
            betNum[k] = kingBattleVoApi:getWinBetTotalNum(allianceInfo[6],allianceInfo[7],allianceInfo[8])
            if k==1 then
                teamKeyLb:setString(getlocal("kingBattle_scheduleTeamName",{kingBattleVoApi:getTeamKeyByIdx(math.floor((allianceInfo[7]-1)/2))}))
            end
        end

        local proBar = AddProgramTimer(cellBg,ccp(bgWidth/2, bgHeight-140),211,222,nil,"kingBattle_bet_proRed.png","kingBattle_bet_proBlue.png",233,nil,nil,nil,nil,3)
        local percent = betNum[1]/(betNum[1]+betNum[2])
        proBar:setPercentage(percent*100)
        G_addSp(proBar, ccp(G_getW(proBar)*percent, G_getH(proBar)/2), "kingBattle_bet_proLight.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=5})
        local leftNumLb = G_addWrapLb(cellBg, ccp(G_getPx(proBar)-G_getW(proBar)/2, G_getPy(proBar)-G_getH(proBar)/2-5), getlocal("kingBattle_betNum",{betNum[1]}), G_getLS(20,16), 200, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
        local rightNumLb = G_addWrapLb(cellBg, ccp(G_getPx(proBar)+G_getW(proBar)/2, G_getPy(proBar)-G_getH(proBar)/2-5), getlocal("kingBattle_betNum",{betNum[2]}), G_getLS(20,16), 200, {anchorCcp=ccp(1,1), childNum=1, lbType="right", lbTypeV="top"})

        local function operateCallBack()
            self:refreshTv(true)
        end

        local function clickLeftHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(cellData[1])
            kingBattleVoApi:showBetDownSD(self.layerNum+1,allianceInfo,1,operateCallBack)
        end
        local leftItem = G_addBtn(cellBg, self.layerNum, ccp(0,0), getlocal("kingBattle_betVictory"), "kingBattle_btn3.png","kingBattle_btn3.png", clickLeftHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=1})
        leftItem:setPosition(bgWidth/2-165, 47)

        local function clickRightHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(cellData[2])
            kingBattleVoApi:showBetDownSD(self.layerNum+1,allianceInfo,1,operateCallBack)
        end
        local rightItem = G_addBtn(cellBg, self.layerNum, ccp(0,0), getlocal("kingBattle_betVictory"), "kingBattle_btn3.png","kingBattle_btn3.png", clickRightHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=1})
        rightItem:setPosition(bgWidth/2+165, 47)

        local btnTb = {leftItem,rightItem}
        for k=1,2,1 do
            local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(cellData[k])
            local betDownNum = kingBattleVoApi:getWinBetMyNum(allianceInfo[6],allianceInfo[7],allianceInfo[8])
            if betDownNum > 0 then
                btnTb[3-k]:setEnabled(false)
                G_addWrapLb(cellBg, ccp(G_getPx(btnTb[3-k]), 100), getlocal("kingBattle_betOther"), G_getLS(20,16), 150, {fColor=G_ColorRedFlower, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                local itemWidth = 35
                local coinItemSp = G_addItem(cellBg, self.layerNum, ccp(G_getPx(btnTb[k])-30,100), itemWidth, kingBattleVoApi:getBetCoinItem(1), {isNoBg=true,isShowNum=false,anchorCcp=ccp(0.5,0.5)})
                G_addWrapLb(cellBg, ccp(G_getPx(coinItemSp)+itemWidth/2+10, G_getPy(coinItemSp)), FormatNumber(betDownNum), 20, 100, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
                do break end
            end
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function kingBattleBetDialogTab1:refreshTv(recordPos)
    if self.parent and self.parent:checkCanRefresh() == true then
        G_showLoginLoading()
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            if recordPos == true then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
        if G_isNull(self.coinNumLb) == false then
            self.coinNumLb:setString(FormatNumber(kingBattleVoApi:getBetCoinNum(1)))
        end
        G_cancleLoginLoading()
    end
end

function kingBattleBetDialogTab1:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
