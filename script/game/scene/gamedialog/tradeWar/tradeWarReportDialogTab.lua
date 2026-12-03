
-- 贸易战 个人护航报告 页签
tradeWarReportDialogTab={}

function tradeWarReportDialogTab:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.cellHeightTb = {}

    return nc
end

function tradeWarReportDialogTab:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end

function tradeWarReportDialogTab:init(layerNum,parent,tabType)

    self.layerNum = layerNum
    self.parent = parent
    self.tabType = tabType

    self.bgLayer = CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:setPosition(0,0)

    self.cellWidth = G_SW
    self.dataList = tabType == 1 and tradeWarVoApi:getRobReportList() or tradeWarVoApi:getTradeReportList()
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-210),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,50)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
        G_addWrapLb(self.bgLayer, ccp(G_SW/2, 40+(G_SH-200)/2), getlocal("serverWarLocal_noData"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    G_addWrapLb(self.bgLayer, ccp(G_SW/2, 30), getlocal("allianceWar2_limitNumLog",{20}), G_getLS(20,16), 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})

    return self.bgLayer
end

function tradeWarReportDialogTab:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self:getCellHeight(idx+1))
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        if self.tabType == 1 then
            self:initCellForRob(cell,idx)
        else
            self:initCellForTrade(cell,idx)
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function tradeWarReportDialogTab:initCellForRob(cell,idx)

    local cellIdx = idx + 1
    local cellData = self.dataList[cellIdx] or {}
    local emailId = cellData[1]
    local userInfo = cellData[2]
    local isAttacker = G_checkIsSameNumber(cellData[4], playerVoApi:getUid())
    local isWin = 2 - cellData[3] -- 后端：1=赢 2=输 前端：1=赢 0=输
    local userType = cellData[5] -- 1=玩家 2=npc 3=火车
    local time = cellData[6] -- 发生时间
    local isRead = cellData[7] -- 是否已读
    local br = {0,0,0} -- 火车的三场战斗结果
    if cellData[9] then
        for k, v in pairs(cellData[9]) do
            local tmpWin = (2 - v)
            br[k] = isAttacker == true and tmpWin or 1 - tmpWin
        end
    end

    local bgPic = "tradeWar_reportRead_"..isRead..".png"

    local cellBg
    local function clickHandler()
        if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if G_isNull(cellBg) == false then
                G_changeSprite(cellBg, "tradeWar_reportRead_1.png")
            end

            tradeWarVoApi:requestRecordSetRead(nil,emailId)

            if userType == 3 then
                local tmp = {nickname=userInfo[3],zid=userInfo[1],pic=userInfo[4],bpic=userInfo[5],apic=userInfo[6]}
                local params = {br=br,id=emailId,win=isWin,isReplay=true,userInfo=tmp,rw=cellData[8]}
                tradeWarVoApi:showAllianceRobResultSD(self.layerNum+1,self,params)
            else
                tradeWarVoApi:playRecordBattle(emailId,1)
            end
        end
    end
    local cellHeight = self:getCellHeight(cellIdx)
    cellBg = G_addSp(cell, ccp(self.cellWidth/2, cellHeight/2), bgPic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    local touchSp = G_addSp(cellBg, getCenterPoint(cellBg), bgPic, {layerNum=self.layerNum, touchNum=3, callFun=clickHandler, anchorCcp=ccp(0.5, 0.5), childNum=1})
    touchSp:setVisible(false)
    
    local bgWidth, bgHeight = G_getW(cellBg), G_getH(cellBg)
    
    G_addSp(cellBg, ccp(bgWidth-60, bgHeight/2), "tradeWar_reportResult_"..isWin..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local timeLb = G_addWrapLb(cellBg, ccp(110, bgHeight/2+5), G_getDateStr(time,true,false), G_getLS(20, 16), 370, {anchorCcp=ccp(0, 0), lbType="left",lbTypeV="center"})

    local carNameStr = getlocal("tradeWar_reportRobTarget"..(userType == 3 and 2 or 1))
    local strTb = {getlocal("boatRace_betSuccess"),getlocal("boatRace_betLose")}
    local resultStr
    if isAttacker == true then
        resultStr = strTb[cellData[3]]
    else
        resultStr = strTb[3-cellData[3]]
    end
    local descStr = getlocal("tradeWar_reportRobDesc"..(isAttacker and 1 or 2),{alienWeaponTradeVoApi:getRobotNameStr(userInfo[3]), carNameStr, resultStr})
    local descLb = G_addWrapLb(cellBg, ccp(G_getPx(timeLb), bgHeight/2-5), descStr, G_getLS(20, 16), 450, {anchorCcp=ccp(0, 1), lbType="left",lbTypeV="center"})
end

function tradeWarReportDialogTab:initCellForTrade(cell,idx)
    local cellIdx = idx + 1
    local cellData = self.dataList[cellIdx] or {}
    local uType = cellData[1]
    local taskLv = uType == 3 and 4 or cellData[3]
    local dateTime = cellData[9]

    local function checkTvScroll()
        if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if checkTvScroll() == true then
            tradeWarVoApi:showTradeDetailDialog(self.layerNum+1,cellData)
        end
    end

    local rwdTb = tradeWarVoApi:getTradeDetailRewardTb(cellData)
    local cellHeight = self:getCellHeight(cellIdx)
    local rowNum = 6
    local diff = 70
    local cellBg
    if taskLv == 4 then
        local height = 55 + math.ceil(#rwdTb/rowNum) * diff + 10
        cellBg = G_addScale9Sp(cell, ccp(self.cellWidth/2, cellHeight/2), "tradeWar_tradeReportCell_4.png", CCRectMake(0,54,622,1), CCSizeMake(622,height), {layerNum=self.layerNum, touchNum=3, callFun=clickHandler, anchorCcp=ccp(0.5, 0.5), childNum=1})

        G_addSp(cellBg, ccp(G_getW(cellBg), 0), "tradeWar_tradeReportCell4_flag.png", {noTouch=true, anchorCcp=ccp(1, 0), childNum=1})
    else
        cellBg = G_addSp(cell, ccp(self.cellWidth/2, cellHeight/2), "tradeWar_tradeReportCell_"..taskLv..".png", {layerNum=self.layerNum, touchNum=3, callFun=clickHandler, anchorCcp=ccp(0.5, 0.5), childNum=1})

        G_addSp(cellBg, ccp(G_getW(cellBg)-50, 50), "tradeWar_grade"..taskLv..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10, scale=0.7})
    end
    
    local bgWidth, bgHeight = G_getW(cellBg), G_getH(cellBg)

    local timeLb = G_addWrapLb(cellBg, ccp(15, bgHeight-20), G_getDateStr(dateTime,true,true).."  "..getlocal("tradeWar_reportRobTarget"..(uType == 3 and 2 or 1)), G_t5, 450, {anchorCcp=ccp(0, 0.5), lbType="left",lbTypeV="center",isBold=true})
    
    local posXTb = G_getIconSequencePosx(1,diff,15,rowNum)
    local posY = bgHeight - 60
    if #rwdTb <= 6 then
        posY = bgHeight - 90
    end
    for k, v in pairs(rwdTb) do
        local sp = G_addItem(cellBg, self.layerNum, ccp(posXTb[(k-1)%rowNum+1],posY-math.floor((k-1)/rowNum)*diff), diff-10, v, {callFun=checkTvScroll,anchorCcp=ccp(0,1),touchNum=3,isShowNum=true,numSize=18})

        if v.robFlag == true then
            G_addSp(sp, ccp(G_getW(sp)/2, G_getH(sp)/2), "tradeWar_robFlag.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10})
        end
    end
end

function tradeWarReportDialogTab:getCellHeight(index)

    if self.cellHeightTb[index] then
        return self.cellHeightTb[index]
    end

    if self.dataList == nil then
        return 0
    end

    local cellData = self.dataList[index]
    if cellData == nil then
        return 0
    end

    if self.tabType == 1 then
        return 110
    end

    local uType = cellData[1]
    local taskLv = uType == 3 and 4 or cellData[3]

    local height = 210

    if taskLv == 4 then
        local rwdTb = {}
        if uType == 3 then
            rwdTb = tradeWarVoApi:formatAllianceTradeReward(cellData[6])
        else
            local tmpData = {cr=cellData[6], qgd=cellData[11][1], qr=cellData[11][2]}
            local tmp = tradeWarVoApi:formatPersonTradeReward(tmpData)
            for kk, vv in pairs(tmp) do
                table.insert(rwdTb, vv)
            end
        end

        local rowNum = 6
        local diff = 70
        height = 55 + math.ceil(#rwdTb/rowNum) * diff + 20
    end

    return height
end