-- 狭路相逢 小组排名小界面
narrowBattleMatchRankSD=newSmallDialog:new()

function narrowBattleMatchRankSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    return nc
end

function narrowBattleMatchRankSD:initOtherParams(params)
    
end

function narrowBattleMatchRankSD:disposeOther()
    G_rp("public/acBbw/acBbwImages2021")
end

function narrowBattleMatchRankSD:initContent()

    self.headerLbPosXTb = {60, 195, 375, 475}
    self.headerLbWidthTb = {80, 185, 100, 100}
    local headerBgSp = G_addScale9Sp(self.contentBg, ccp(self.conW/2, self.conH), "newUI_bkg9.png", CCRect(14, 14, 2, 2), CCSizeMake(self.conW, G_getLS(30,60)), {anchorCcp=ccp(0.5, 1), childNum=1})
    for i = 1, #self.headerLbPosXTb, 1 do
        G_addWrapLb(headerBgSp, ccp(self.headerLbPosXTb[i],G_getH(headerBgSp)/2), getlocal("narrowBattle_matchRankHeader"..i), G_getLS(20,16), self.headerLbWidthTb[i], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    self.cellWidth = self.conW
    self.cellHeight = 97
    self.dataList = narrowBattleVoApi:getMatchRankList()
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-G_getH(headerBgSp)-5),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,0)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
		G_addWrapLb(self.contentBg, ccp(self.conW/2, self.conH/2), getlocal("serverWarLocal_noData"), G_t4, 350, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
	end

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.conH, 0}, 5}
end

function narrowBattleMatchRankSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.dataList[cellIdx]

        local cellBg = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), bgPic or "ac_bbw_rank_bkg"..(cellIdx < 4 and cellIdx or 4)..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        cellBg:setScale((self.cellWidth-15) / G_getW(cellBg))

        local bgWidth, bgHeight = self.cellWidth, self.cellHeight
        local fontColor = G_ColorWhite
        if tonumber(base.curZoneID) == cellData[1] and playerVoApi:getPlayerAid() == tonumber(cellData[2]) then
            fontColor = G_newYellowColor
        end

        if cellIdx < 4 then
            G_addSp(cell,ccp(self.headerLbPosXTb[1],bgHeight/2),"top"..(cellIdx)..".png",{noTouch=true,anchorCcp=ccp(0.5,0.5), childNum=1})
        else
            G_addSp(cell, ccp(self.headerLbPosXTb[1], bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            G_addLb(cell, ccp(self.headerLbPosXTb[1], bgHeight/2+5), cellIdx, 20, {anchorCcp=ccp(0.5,0.5), childNum=2, fColor=fontColor})
        end

        local aFlagInfo = G_Json.decode(cellData[7])
        narrowBattleVoApi:addAllianceFlag(cell,aFlagInfo,145,bgHeight)

        G_addWrapLb(cell, ccp(190,bgHeight/2+15), "S"..cellData[1], 20, 120, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom", fColor=fontColor})

        G_addWrapLb(cell, ccp(190,bgHeight/2+12), cellData[3], G_getLS(20,16), 140, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top", fColor=fontColor})

        local score1 = cellData[4] -- 分数
        local score2 = cellData[5] -- 旗帜
        local killNum = cellData[6] -- 击杀数
        
        if narrowBattleVoApi:getCurTurnIdx() == 1 and narrowBattleVoApi:getBattleSubStatus() == 2 then
            score1 = 0
            score2 = 0
            killNum = 0
        end

        G_addWrapLb(cell, ccp(self.headerLbPosXTb[3], bgHeight/2), score1.."/"..score2, G_getLS(22,18), self.headerLbWidthTb[3], {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", fColor=fontColor})

        G_addWrapLb(cell, ccp(self.headerLbPosXTb[4], bgHeight/2), killNum, G_getLS(22,18), self.headerLbWidthTb[4], {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", fColor=fontColor})

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end




