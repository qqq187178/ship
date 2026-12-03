-- 王者之争外围 竞猜记录
kingBattleBetRecordSD=newSmallDialog:new()

function kingBattleBetRecordSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bkg = "kingBattle_smallBg.png"
    nc.bkgRect = CCRect(7,70,524,10)
    nc.closeBtnPic = "kingBattle_btnClose.png"

    return nc
end

function kingBattleBetRecordSD:initContent()
    local promptLb = G_addWrapLb(self.contentBg, ccp(self.conW/2, self.conH), getlocal("kingBattle_betRecordPrompt",{20}), G_getLS(20,16), 500, {fColor=G_newColorGray, anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})

    self.cellWidth = 524
    self.cellHeight = 140
    self.dataList = kingBattleVoApi:getBetRecordList()
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-G_getH(promptLb)-20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(5,10)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum < 1 then
        G_addWrapLb(self.contentBg, ccp(G_getW(self.contentBg)/2, G_getH(self.contentBg)/2), getlocal("serverWarLocal_noData"), G_getLS(22,18), 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end
end

function kingBattleBetRecordSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = self.tvNum - idx
        local cellData = self.dataList[index] or {}
        local allianceData = cellData[1] -- 双方军团数据
        local betPos = cellData[2] -- 押注哪一方
        local betNum = cellData[3] -- 押注数量
        local groupId = cellData[4] -- 组 or 战区
        local battleStatus = cellData[5] -- 小组赛1 淘汰赛2
        local betGetNum = cellData[6] -- 输赢结果 大于0是获得  小于0是失去
        local betDate = cellData[7] -- 下注时间
        local battleTurn = cellData[8] -- 第几轮
        local bkgSp = G_addScale9Sp(cell, ccp(self.cellWidth/2,self.cellHeight-5-30-50), "newUI_bkg6.png", CCRect(2,2,2,2), CCSizeMake(self.cellWidth, 100), {anchorCcp=ccp(0.5,0.5)} )
        local bgWidth, bgHeight = G_getW(bkgSp), G_getH(bkgSp)
        local titleBgSp = G_addScale9Sp(bkgSp, ccp(bgWidth/2,bgHeight), "kingBattle_bet_header"..(betGetNum>0 and 1 or 2)..".png", CCRect(2,2,2,2), CCSizeMake(bgWidth, 30), {anchorCcp=ccp(0.5,0)} )
        local dateStr = G_getDateStr(betDate,true,true)
        if battleStatus == 1 then
            dateStr = dateStr .." ".. getlocal("kingBattle_status4") .. getlocal("ac_hyhx_lab11",{battleTurn})
        else
            dateStr = dateStr .." ".. getlocal("kingBattle_status"..(5+battleTurn))
        end
        local dateLb = G_addWrapLb(titleBgSp, ccp(15, G_getH(titleBgSp)/2), dateStr, 20, 250, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
        local coinItemSp = G_addItem(titleBgSp, self.layerNum, ccp(G_getPx(dateLb)+G_getW(dateLb)+20,G_getH(titleBgSp)/2), G_getH(titleBgSp), kingBattleVoApi:getBetCoinItem(1), {isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5)})
        local coinNumLb = G_addWrapLb(titleBgSp, ccp(G_getPx(coinItemSp)+G_getH(titleBgSp)+5, G_getPy(coinItemSp)), FormatNumber(betGetNum), 20, 150, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
        G_addSp(bkgSp, ccp(bgWidth/2+31, bgHeight/2), "kingBattle_sche_cellBgW2.png", {scale=1, flipX=true, flipY=true, noTouch=true, anchorCcp=ccp(1, 0.5), childNum=0})
        G_addSp(bkgSp, ccp(bgWidth/2-31, bgHeight/2), "kingBattle_sche_cellBgW1.png", {scale=1, noTouch=true, anchorCcp=ccp(0, 0.5), childNum=0})
        G_addSp(bkgSp, ccp(bgWidth/2, bgHeight-60), "kingBattle_sche_vs.png", {scale=0.6, noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local teamStr = nil
        if battleStatus == 1 then
            teamStr = getlocal("kingBattle_scheduleTeamName",{kingBattleVoApi:getTeamKeyByIdx(groupId)})
        else
            local areaId = kingBattleVoApi:getKingAreaByIdx(battleTurn,groupId)
            if areaId then
                teamStr = getlocal("kingBattle_scheduleAreaName"..areaId)
            end
        end
        if teamStr then
            G_addWrapLb(bkgSp, ccp(bgWidth/2, bgHeight-38), teamStr, G_getLS(22,18), 110, {fColor=ccc3(252,227,117), anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="center", isBold=true})
        end
        G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)-15, G_getH(titleBgSp)/2), getlocal("kingBattle_betResult"..(betGetNum >= betNum and 1 or 2)), G_getLS(20,16), 130, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})
        for k=1,2,1 do
            local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(allianceData[k])
            local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceInfo[5][1],allianceInfo[5][2],allianceInfo[5][3],allianceInfo[5][4],1)
            if allianceSp then
                local midW=G_getW(allianceSp)*0.5
                local scale=100/G_getH(allianceSp)
                local sx=k==1 and 50 or bgWidth-50
                allianceSp:setScale(scale)
                allianceSp:setAnchorPoint(ccp(0.5, 0.5))
                allianceSp:setPosition(sx, bgHeight-58)
                bkgSp:addChild(allianceSp, 1)

                allianceIcon:setAnchorPoint(ccp(0.5,0.5))
                allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
                allianceSp:addChild(allianceIcon,1)

                G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})
            end

            local platAndServerLb = G_addWrapLb(bkgSp, ccp(bgWidth/2+math.pow(-1,k)*55, bgHeight-5), allianceInfo[1], G_getLS(18,16), 125, {anchorCcp=ccp(k%2==1 and 1 or 0,1), childNum=1, lbType=k%2==1 and "left" or "right", lbTypeV="top"})
            local nameLb = G_addWrapLb(bkgSp, ccp(G_getPx(platAndServerLb), G_getPy(platAndServerLb)-G_getH(platAndServerLb)-5), allianceInfo[2], G_getLS(18,16), G_getW(platAndServerLb), {anchorCcp=ccp(k%2==1 and 1 or 0,1), childNum=1, lbType=k%2==1 and "left" or "right", lbTypeV="top"})
            local powerLb = G_addWrapLb(bkgSp, ccp(G_getPx(platAndServerLb), G_getPy(nameLb)-G_getH(nameLb)-5), getlocal("alliance_info_power")..FormatNumber(allianceInfo[3]), G_getLS(18,16), G_getW(platAndServerLb), {anchorCcp=ccp(k%2==1 and 1 or 0,1), childNum=1, lbType=k%2==1 and "left" or "right", lbTypeV="top"})
        
            if k==betPos then
                local flagPosX = k%2==1 and 27 or G_getPx(allianceSp)+25
                G_addSp(bkgSp, ccp(flagPosX, G_getPy(allianceSp)+40), "kingBattle_bet_flag.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3})
            end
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




