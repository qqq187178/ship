-- 狭路相逢 排行榜
narrowBattleInfoDialogTabRank={}
function narrowBattleInfoDialogTabRank:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
	return nc
end

function narrowBattleInfoDialogTabRank:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function narrowBattleInfoDialogTabRank:initTabLayer()

    self.headerLbPosXTb = {45, 210, 370, 510}
    local headerLbWidthTb = {90, 180, 130, 100}
    local headerBgSp = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-155), "newUI_bkg9.png", CCRect(14, 14, 2, 2), CCSizeMake(G_SW - 20, G_getLS(30,60)), {anchorCcp=ccp(0.5, 1), childNum=1})
    for i = 1, #self.headerLbPosXTb, 1 do
        G_addWrapLb(headerBgSp, ccp(self.headerLbPosXTb[i],G_getH(headerBgSp)/2), getlocal("narrowBattle_rankHeader"..i), G_getLS(20,16), headerLbWidthTb[i], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    self.cellWidth = G_SW
    self.cellHeight = 110
    self.rankList = narrowBattleVoApi:getRankList() or {}
    self.tvNum = SizeOfTable(self.rankList)

    local bottomHeight = 110
    if allianceVoApi:checkIsHasAlliance() == false then
        bottomHeight = 0
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_getPy(headerBgSp)-G_getH(headerBgSp)-5-bottomHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,bottomHeight)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
        G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH/2), getlocal("ac_qcbs_zwsj"), G_t4, 500, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    if allianceVoApi:checkIsHasAlliance() == true then
        local myRankBg = G_addSp(self.bgLayer, ccp(G_SW/2, 10), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})
        local bgWidth, bgHeight = G_getW(myRankBg), G_getH(myRankBg)
        local gradeStr, curRank = narrowBattleVoApi:getGradeStarStrAndRank()
        local gradeLb = G_addLb(myRankBg, ccp(15, bgHeight*3/4), getlocal("narrowBattle_allianceGrade",{gradeStr}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1,})
        G_addSp(myRankBg, ccp(G_getPx(gradeLb)+G_getW(gradeLb), G_getPy(gradeLb)), "narrow_star_1.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=1, scale=0.5})
        local rankStr = curRank ~= nil and curRank or narrowBattleVoApi:getCfg("showRank").."+"
        local rankLb = G_addWrapLb(myRankBg, ccp(15, bgHeight/4), getlocal("narrowBattle_allianceRank",{rankStr}), G_getLS(20,16), 500, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
    end
end

function narrowBattleInfoDialogTabRank:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellRank = idx + 1
        local cellData = self.rankList[cellRank]
        local cellBg = G_addSp(cell, ccp(G_SW/2, self.cellHeight/2), "ac_bbw_rank_bkg"..(cellRank < 4 and cellRank or 4)..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        if idx < 3 then
            G_addSp(cellBg,ccp(self.headerLbPosXTb[1],bgHeight/2),"top"..(cellRank)..".png",{noTouch=true,anchorCcp=ccp(0.5,0.5), childNum=1})
        else
            G_addSp(cellBg, ccp(self.headerLbPosXTb[1], bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            G_addLb(cellBg, ccp(self.headerLbPosXTb[1], bgHeight/2+5), cellRank, 20, {anchorCcp=ccp(0.5,0.5), childNum=2})
        end

        local flagStr = cellData[5]
        if flagStr then
            flagStr = G_Json.decode(flagStr)
        end
        narrowBattleVoApi:addAllianceFlag(cellBg,flagStr,145)

        G_addWrapLb(cellBg, ccp(190,G_getH(cellBg)/2), cellData[3], G_getLS(20,16), 120, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

        G_addWrapLb(cellBg, ccp(self.headerLbPosXTb[3],G_getH(cellBg)/2), "S"..cellData[1], G_getLS(20,16), 120, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        
        local starNum = cellData[4]
        local grade, gradeLv = narrowBattleVoApi:getGradeByStar(starNum)
        local showStarNum = narrowBattleVoApi:getStarOfGrade(starNum)
        local gradeStarLb = G_addWrapLb(cellBg, ccp(530,G_getH(cellBg)/2), narrowBattleVoApi:getGradeStarStr(grade,gradeLv,showStarNum), G_getLS(20,16), 120, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})
        G_addSp(cellBg, ccp(G_getPx(gradeStarLb)+5, bgHeight/2+5), "narrow_star_1.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=1, scale=0.65})

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end



function narrowBattleInfoDialogTabRank:getMyRank()
    if self.dataList then
        for k, v in pairs(self.dataList) do
            if G_checkIsSameString(v[1],playerVoApi:getUid()) == true then
                return k
            end
        end
    end
    return 0
end

function narrowBattleInfoDialogTabRank:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end
