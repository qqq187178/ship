-- 王者之争 赛程表 32进16 16进8 通用
kingBattleScheduleDialogTab2={}
function kingBattleScheduleDialogTab2:new(maxNum)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.maxNum = maxNum -- 展示的军团数  32就是32进16

	return nc
end

function kingBattleScheduleDialogTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function kingBattleScheduleDialogTab2:initTabLayer()
    local posY = G_SH-143
    self.cellWidth = G_SW
    self.cellHeight = posY-10
    self.tvNum = 4
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.cellWidth, self.cellHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,10)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

function kingBattleScheduleDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellBg = G_addScale9Sp(cell, ccp(self.cellWidth/2,self.cellHeight/2), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.cellWidth-20, self.cellHeight-20), {anchorCcp=ccp(0.5,0.5), childNum=1} )
        cellBg:setOpacity(0)

        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        local posYDiff = G_isIOS() == true and 5 or 0
        local fontSize = G_getLS(18,16)
        local dataList = self:getCellData(idx + 1)
        local st, et = kingBattleVoApi:getKingMatchTurnDate(self.maxNum == 32 and 1 or 2,true)
        local areaAndDateStr = getlocal("kingBattle_scheduleAreaName"..(idx + 1)) .. " " .. G_getDateStr(st) .. " ~ " .. G_getDateStr(et)
        G_addWrapLb(cellBg, ccp(bgWidth/2,bgHeight-5), areaAndDateStr, G_getLS(22,18), 500, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
        local posY = bgHeight-55
        local winnerData, winnerInfo = nil, nil
        for i = 1, self.maxNum / 4, 1 do
            local aData = dataList[i]
            local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(aData)
            local aBg = G_addScale9Sp(cellBg, ccp(20,posY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(240, 80), {opacity=0, anchorCcp=ccp(0,1), childNum=1} )
            G_addSp(aBg, ccp(G_getW(aBg), G_getH(aBg)/2), "kingBattle_sche_cellBgW"..(1+i%2)..".png", {scale=0.8, flipX=true, flipY=true, noTouch=true, anchorCcp=ccp(1, 0.5), childNum=0})
            local platAndServerLb = G_addWrapLb(aBg, ccp(G_getW(aBg)-60, G_getH(aBg)), allianceInfo[1], fontSize, 170, {anchorCcp=ccp(1,1), childNum=1, lbType="right", lbTypeV="top"})
            local nameLb = G_addWrapLb(aBg, ccp(G_getPx(platAndServerLb), G_getPy(platAndServerLb)-G_getH(platAndServerLb)-posYDiff), allianceInfo[2], fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(1,1), childNum=1, lbType="right", lbTypeV="top"})
            local powerLb = G_addWrapLb(aBg, ccp(G_getPx(platAndServerLb), G_getPy(nameLb)-G_getH(nameLb)-posYDiff), getlocal("alliance_info_power")..FormatNumber(allianceInfo[3]), fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(1,1), childNum=1, lbType="right", lbTypeV="top"})
            local scoreLb = G_addWrapLb(aBg, ccp(G_getW(aBg)-5, G_getH(aBg)/2+math.pow(-1,i%2-1)*(self.maxNum == 32 and 2 or 7)), getlocal("lldj_task_point",{FormatNumber(allianceInfo[4])}), fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(0,1-i%2), childNum=1, lbType="left", lbTypeV=i%2==1 and "bottom" or "top"})
            if i % 2 == 1 then
                -- 添加胜利方
                local winnerBg = G_addScale9Sp(cellBg, ccp(G_getPx(aBg)+G_getW(aBg)+70,posY-G_getH(aBg)-self:getPosYDiff(1)/2), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(260, 100), {opacity=0, anchorCcp=ccp(0,0.5), childNum=1} )
                -- 线
                G_addSp(cellBg, ccp(G_getW(cellBg)/2-15, G_getPy(winnerBg)), self:getGrayLinePic(), {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=0})

                if kingBattleVoApi:getKingScheduleShowType(self.maxNum == 32 and 1 or 2) == 2 then
                    winnerData = kingBattleVoApi:getWinnerData(aData, dataList[i+1])
                    winnerInfo = kingBattleVoApi:getScheduleAllianceInfo(winnerData)
                    local lightLineSp = G_addSp(cellBg, ccp(G_getW(cellBg)/2-15, G_getPy(winnerBg)), self:getLightLinePic(), {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=0})
                    local winnerBgPic = "kingBattle_sche_cellBgW2.png"
                    if allianceInfo[1] ~= winnerInfo[1] or allianceInfo[9] ~= winnerInfo[9] then
                        winnerBgPic = "kingBattle_sche_cellBgW1.png"
                        lightLineSp:setScaleY(-1)
                    end
                    G_addSp(winnerBg, ccp(0, G_getH(winnerBg)/2), winnerBgPic, {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=0})
                    local platAndServerLb = G_addWrapLb(winnerBg, ccp(80, G_getH(winnerBg)-8), winnerInfo[1], fontSize, 150, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
                    local nameLb = G_addWrapLb(winnerBg, ccp(65, G_getPy(platAndServerLb)-G_getH(platAndServerLb)-posYDiff), winnerInfo[2], fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
                    local powerLb = G_addWrapLb(winnerBg, ccp(45, G_getPy(nameLb)-G_getH(nameLb)-posYDiff), getlocal("alliance_info_power")..FormatNumber(winnerInfo[3]), fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

                    local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(winnerInfo[5][1],winnerInfo[5][2],winnerInfo[5][3],winnerInfo[5][4],1)
                    if allianceSp and winnerInfo[1] ~= "-" then
                        local midW=G_getW(allianceSp)*0.5
                        local scale=G_getH(winnerBg)/G_getH(allianceSp)
                        local sx=G_getW(winnerBg)-25
                        allianceSp:setScale(scale)
                        allianceSp:setAnchorPoint(ccp(0.5, 0.5))
                        allianceSp:setPosition(sx, G_getH(winnerBg)*0.5-7)
                        winnerBg:addChild(allianceSp, 1)

                        allianceIcon:setAnchorPoint(ccp(0.5,0.5))
                        allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
                        allianceSp:addChild(allianceIcon,1)

                        G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})
                    end
                else
                    local winnerBgPic = "kingBattle_sche_cellBgW3.png"
                    G_addSp(winnerBg, ccp(0, G_getH(winnerBg)/2), winnerBgPic, {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=0})
                    G_addWrapLb(winnerBg, ccp(70, G_getH(winnerBg)/2), getlocal("kingBattle_scheduleWait"), G_getLS(20,16), 150, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
                end

                posY = posY - G_getH(aBg) - self:getPosYDiff(1)
            else
                posY = posY - G_getH(aBg) - self:getPosYDiff(2)
            end
            if kingBattleVoApi:getKingScheduleShowType(self.maxNum == 32 and 1 or 2) == 2 then
                if allianceInfo[1] == winnerInfo[1] and allianceInfo[9] == winnerInfo[9] then
                    scoreLb:setColor(G_ColorEquipGreen)
                else
                    scoreLb:setColor(G_ColorRedFlower)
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

function kingBattleScheduleDialogTab2:getCellData(cellIdx)
    local list = kingBattleVoApi:getKingScheduleList(self.maxNum == 32 and 1 or 2)
    local bRet = {}
    if list then
        local diff = self.maxNum / 8
        local e = cellIdx * diff
        local s = e - diff + 1
        for i=s,e,1 do
            for k,v in pairs(list[i]) do
                table.insert(bRet,v)
            end
        end
    end
    return bRet
end

function kingBattleScheduleDialogTab2:getPosYDiff(flag)
    if flag == 1 then
        if self.maxNum == 32 then
            return 10
        else
            return G_is5x(80,50)
        end
    else
        if self.maxNum == 32 then
            return G_is5x(40,20)
        else
            return G_is5x(170,100)
        end
    end
end

function kingBattleScheduleDialogTab2:getGrayLinePic()
    if self.maxNum == 32 then
        return "kingBattle_sche_grayLine1.png"
    else
        return "kingBattle_sche_grayLine2.png"
    end
end

function kingBattleScheduleDialogTab2:getLightLinePic()
    if self.maxNum == 32 then
        return "kingBattle_sche_lightLine1.png"
    else
        return "kingBattle_sche_lightLine2.png"
    end
end

function kingBattleScheduleDialogTab2:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
