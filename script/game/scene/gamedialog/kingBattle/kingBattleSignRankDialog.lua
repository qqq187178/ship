
-- 王者之争报名排行榜
kingBattleSignRankDialog=commonDialog:new()

function kingBattleSignRankDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
    return nc
end

function kingBattleSignRankDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end

function kingBattleSignRankDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)
end

function kingBattleSignRankDialog:initTableView()
    self.posXTb = {60,175,320,450,560}
    self.lbWidthTb = {60,120,170,80,120}
    local wordTb = {getlocal("rank"),getlocal("kingBattle_plat"),getlocal("ac_wsjkh_tab3_lb1"),getlocal("ac_wsjkh_tab3_lb2"),getlocal("city_info_power")}
    for k,v in pairs(wordTb) do
        G_addWrapLb(self.bgLayer, ccp(self.posXTb[k], G_SH-120), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    self.cellWidth = G_SW
    self.cellHeight = 115
    self.dataList = kingBattleVoApi:getSignRankList()
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-280),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,120)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local myRank,myAlliancePower = self:getMyRank()
    local myRankBg = G_addSp(self.bgLayer, ccp(G_SW/2, 10), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})
    local bgWidth,bgHeight = G_getW(myRankBg), G_getH(myRankBg)
    local powerLb = G_addWrapLb(myRankBg, ccp(25, bgHeight*3/4), getlocal("kingBattle_signRankMyPower",{FormatNumber(myAlliancePower)}), G_getLS(20,16), 500, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
    local ranklLb = G_addWrapLb(myRankBg, ccp(G_getPx(powerLb), bgHeight/4), getlocal("kingBattle_signRankMy",{myRank > 0 and myRank or getlocal("ac_qcbs_wsb")}), G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

    -- 一行描述
    G_addWrapLb(myRankBg, ccp(G_getW(myRankBg)-10, ranklLb:getPositionY()), getlocal("kingBattle_rankRefreshDesc"), G_getLS(20,16), 300, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})
end

function kingBattleSignRankDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellRank = idx + 1
        local cellData = self.dataList[cellRank]
        local cellBg = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), "ac_bbw_rank_bkg4.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        if idx < 3 then
            G_addSp(cellBg,ccp(0,bgHeight/2),"seaDrillWar_rank"..(cellRank)..".png",{anchorCcp=ccp(0,0.5), childNum=1})
        end
        local wordTb = {cellRank,kingBattleVoApi:getPlatAndServer(cellData[1],cellData[2]),cellData[4],cellData[5],FormatNumber(cellData[6])}
        for k,v in pairs(wordTb) do
            if k == 1 then
                if v > 3 then
                    G_addSp(cellBg, ccp(self.posXTb[k]-17, bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                    G_addWrapLb(cellBg, ccp(self.posXTb[k]-17, bgHeight/2+5), v, 20, self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                end
            else
                G_addWrapLb(cellBg, ccp(self.posXTb[k]-13, bgHeight/2), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
            end
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function kingBattleSignRankDialog:getMyRank()
    local rank,power = 0,0
    for k,v in pairs(self.dataList) do
        if G_checkIsSameString(v[1],kingBattleVoApi:getPlatId()) and G_checkIsSameNumber(v[2],base.curZoneID) and G_checkIsSameNumber(v[3],playerVoApi:getPlayerAid()) then
            rank = k
            power = tonumber(v[6])
        end
    end
    if power <= 0 then
        power = allianceMemberVoApi:getAllianceTotalPower()
    end
    return rank,power
end
