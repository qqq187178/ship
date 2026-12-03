
-- 王者之争 3v3 排行榜界面 
trioWarRankDialog=commonDialog:new()

function trioWarRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
    return nc
end

function trioWarRankDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end

function trioWarRankDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)
end

function trioWarRankDialog:initTableView()
    self.posXTb = {60,250,420,540}
    self.lbWidthTb = {120,200,120,120}
    local wordTb = {getlocal("rank"),getlocal("trioWar_teamNameWord"),getlocal("city_info_power"),getlocal("serverwar_point")}
    for k,v in pairs(wordTb) do
        G_addWrapLb(self.bgLayer, ccp(self.posXTb[k], G_SH-120), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    self.cellWidth = G_SW
    self.cellHeight = 115
    self.dataList = trioWarVoApi:getRankList()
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

    local myRankData = trioWarVoApi:getMyRankData()
    if myRankData then
        local myRankBg = G_addSp(self.bgLayer, ccp(G_SW/2, 10), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})
        local bgWidth,bgHeight = G_getW(myRankBg), G_getH(myRankBg)
        local myWordTb = {myRankData.rank > 0 and myRankData.rank or getlocal("ac_qcbs_wsb"),myRankData.name,FormatNumber(myRankData.power),myRankData.score}
        for k,v in pairs(myWordTb) do
            if k == 1 then
                G_addSp(myRankBg, ccp(self.posXTb[k]-12, bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            end
            G_addWrapLb(myRankBg, ccp(self.posXTb[k]-12, bgHeight/2), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        end
    end

    -- 一行描述
    -- G_addWrapLb(myRankBg, ccp(G_getW(myRankBg)-10, ranklLb:getPositionY()), getlocal("kingBattle_rankRefreshDesc"), G_getLS(20,16), 300, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})
end

function trioWarRankDialog:eventHandler(handler,fn,idx,cel)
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
        local wordTb = {cellRank,cellData.name,FormatNumber(cellData.power),cellData.score}
        for k,v in pairs(wordTb) do
            if k == 1 then
                if v > 3 then
                    G_addSp(cellBg, ccp(self.posXTb[k]-12, bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                    G_addWrapLb(cellBg, ccp(self.posXTb[k]-12, bgHeight/2+5), v, 20, self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                end
            else
                G_addWrapLb(cellBg, ccp(self.posXTb[k]-12, bgHeight/2), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
            end
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end
