-- 王者之争 赛程表 8进4 半决赛 决赛
kingBattleScheduleDialogTab3={}
function kingBattleScheduleDialogTab3:new(maxNum)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.showType = 1 -- 1=未出结果 2=已出结果

	return nc
end

function kingBattleScheduleDialogTab3:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function kingBattleScheduleDialogTab3:initTabLayer()

    local posY = G_SH-143

    self.cellWidth = G_SW
    self.cellHeight = posY-10
    self.dataList = kingBattleVoApi:getKingScheduleList(3)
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

function kingBattleScheduleDialogTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 3
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellBg = G_addScale9Sp(cell, ccp(self.cellWidth/2,self.cellHeight/2), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.cellWidth-20, self.cellHeight-20), {opacity=0, anchorCcp=ccp(0.5,0.5), childNum=1} )
        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        local st, et = kingBattleVoApi:getKingMatchTurnDate(3+idx,true)
        local areaAndDateStr = getlocal("kingBattle_scheduleTab"..(5+idx)) .. " " .. G_getDateStr(st) .. " ~ " .. G_getDateStr(et)
        G_addWrapLb(cellBg, ccp(bgWidth/2,bgHeight-5), areaAndDateStr, G_getLS(22,18), 500, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})

        if idx == 0 then
            self:initCellContent1(cellBg)
        elseif idx == 1 then
            self:initCellContent2(cellBg,1)
        elseif idx == 2 then
            self:initCellContent2(cellBg,2)
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

-- 8进4
function kingBattleScheduleDialogTab3:initCellContent1(cellBg)
    local posY = G_getH(cellBg)-80
    local posYDiff = G_isIOS() == true and 5 or 0
    local fontSize = G_getLS(18,16)
    local list = self:getCellData(3)
    local winnerData, winnerInfo = nil, nil
    for i = 1, 8, 1 do
        local aData = list[i]
        local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(aData)
        local aBg = G_addScale9Sp(cellBg, ccp(20,posY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(240, 80), {opacity=0, anchorCcp=ccp(0,1), childNum=1} )
        G_addSp(aBg, ccp(G_getW(aBg), G_getH(aBg)/2), "kingBattle_sche_cellBgW"..(1+i%2)..".png", {scale=0.8, flipX=true, flipY=true, noTouch=true, anchorCcp=ccp(1, 0.5), childNum=0})
        local platAndServerLb = G_addWrapLb(aBg, ccp(G_getW(aBg)-60, G_getH(aBg)), allianceInfo[1], fontSize, 170, {anchorCcp=ccp(1,1), childNum=1, lbType="right", lbTypeV="top"})
        local nameLb = G_addWrapLb(aBg, ccp(G_getPx(platAndServerLb), G_getPy(platAndServerLb)-G_getH(platAndServerLb)-posYDiff), allianceInfo[2], fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(1,1), childNum=1, lbType="right", lbTypeV="top"})
        local powerLb = G_addWrapLb(aBg, ccp(G_getPx(platAndServerLb), G_getPy(nameLb)-G_getH(nameLb)-posYDiff), getlocal("alliance_info_power")..FormatNumber(allianceInfo[3]), fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(1,1), childNum=1, lbType="right", lbTypeV="top"})
        local scoreLb = G_addWrapLb(aBg, ccp(G_getW(aBg)-5, G_getH(aBg)/2+math.pow(-1,i%2-1)*(self.maxNum == 32 and 2 or 7)), getlocal("lldj_task_point",{FormatNumber(allianceInfo[4])}), fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(0,1-i%2), childNum=1, lbType="left", lbTypeV=i%2==1 and "bottom" or "top"})
        if i % 2 == 1 then
            -- 添加胜利方
            local winnerBg = G_addScale9Sp(cellBg, ccp(G_getPx(aBg)+G_getW(aBg)+70,posY-G_getH(aBg)-5), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(260, 100), {opacity=0, anchorCcp=ccp(0,0.5), childNum=1} )
            -- 线
            G_addSp(cellBg, ccp(G_getW(cellBg)/2-15, G_getPy(winnerBg)), "kingBattle_sche_grayLine1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=0})

            if kingBattleVoApi:getKingScheduleShowType(3) == 2 then
                winnerData = kingBattleVoApi:getWinnerData(aData,list[i+1])
                winnerInfo = kingBattleVoApi:getScheduleAllianceInfo(winnerData)
                local lightLineSp = G_addSp(cellBg, ccp(G_getW(cellBg)/2-15, G_getPy(winnerBg)), "kingBattle_sche_lightLine1.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=0})
                local winnerBgPic = "kingBattle_sche_cellBgW2.png"
                if allianceInfo[1] ~= winnerInfo[1] or allianceInfo[9] ~= winnerInfo[9] then
                    winnerBgPic = "kingBattle_sche_cellBgW1.png"
                    lightLineSp:setScaleY(-1)
                end
                G_addSp(winnerBg, ccp(0, G_getH(winnerBg)/2), winnerBgPic, {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=0})
                local platAndServerLb = G_addWrapLb(winnerBg, ccp(80, G_getH(winnerBg)-8), winnerInfo[1], fontSize, 150, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
                local nameLb = G_addWrapLb(winnerBg, ccp(60, G_getPy(platAndServerLb)-G_getH(platAndServerLb)-posYDiff), winnerInfo[2], fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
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

            posY = posY - G_getH(aBg) - 10
        else
            posY = posY - G_getH(aBg) - G_is5x(40,20)
        end
        if kingBattleVoApi:getKingScheduleShowType(3) == 2 then
            if allianceInfo[1] == winnerInfo[1] and allianceInfo[2] == winnerInfo[2] then
                scoreLb:setColor(G_ColorEquipGreen)
            else
                scoreLb:setColor(G_ColorRedFlower)
            end
        end
    end
end

-- flag: 1=半决赛 2=决赛
function kingBattleScheduleDialogTab3:initCellContent2(cellBg,flag)
    local list = self:getCellData(3+flag)
    local posX = 10
    local winnerData, winnerInfo = nil, nil
    for k = 1, 4, 1 do
        local aData = list[k]
        local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(aData)
        local aBg = G_addScale9Sp(cellBg, ccp(posX,G_is5x(80,20)), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(140, 280), {opacity=0, anchorCcp=ccp(0,0), childNum=1} )
        G_addSp(aBg, ccp(G_getW(aBg)/2, G_getH(aBg)), "kingBattle_sche_cellBgH"..(1+k%2)..".png", {scale=0.875, flipY=true, noTouch=true, anchorCcp=ccp(0.5, 1), childNum=0})
        local platAndServerLb = G_addWrapLb(aBg, ccp(G_getW(aBg)/2, G_getH(aBg)-50), allianceInfo[1], G_getLS(20,16), G_getW(aBg)-10, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
        local nameLb = G_addWrapLb(aBg, ccp(G_getPx(platAndServerLb), G_getPy(platAndServerLb)-G_getH(platAndServerLb)-120), allianceInfo[2], G_getLS(20,16), G_getW(platAndServerLb), {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
        local powerLb = G_addWrapLb(aBg, ccp(G_getPx(platAndServerLb), G_getPy(nameLb)-G_getH(nameLb)-10), getlocal("alliance_info_power")..FormatNumber(allianceInfo[3]), G_getLS(20,16), G_getW(platAndServerLb), {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
        local scoreLbPosX
        if flag == 2 then
            if k < 3 then
                scoreLbPosX = k % 2 == 1 and G_getW(aBg) - 35 or -15
            else
                scoreLbPosX = k % 2 == 1 and G_getW(aBg) + 15 or 35
            end
        else
            scoreLbPosX = k % 2 == 1 and G_getW(aBg) - 5 or 5
        end
        local scoreLb = G_addWrapLb(aBg, ccp(scoreLbPosX, G_getH(aBg)+60), getlocal("lldj_task_point",{FormatNumber(allianceInfo[4])}), G_getLS(20,16), 170, {anchorCcp=ccp(k%2,0), childNum=1, lbType=k%2==1 and "right" or "left", lbTypeV="bottom"})
        local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceInfo[5][1],allianceInfo[5][2],allianceInfo[5][3],allianceInfo[5][4],1)
        if allianceSp and allianceInfo[1] ~= "-" then
            local midW=G_getW(allianceSp)*0.5
            local scale=115/G_getH(allianceSp)
            local sx=G_getW(aBg)/2
            allianceSp:setScale(scale)
            allianceSp:setAnchorPoint(ccp(0.5, 0.5))
            allianceSp:setPosition(sx, G_getPy(platAndServerLb)-G_getH(platAndServerLb)-65)
            aBg:addChild(allianceSp, 1)

            allianceIcon:setAnchorPoint(ccp(0.5,0.5))
            allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
            allianceSp:addChild(allianceIcon,1)

            G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})
        end

        if k == 1 and flag == 2 then
            local victorList = self:getResultWinnerList()
            for kk = 1, 3, 1 do
                local posX = self:getBgPosX(kk)
                local winnerBg = G_addSp(cellBg, ccp(posX, G_getPy(aBg)+G_getH(aBg)+106), "kingBattle_sche_winnerBg"..kk..".png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=0})
                local flagSp = G_addSp(winnerBg, ccp(G_getW(winnerBg)/2, G_getH(winnerBg)), "kingBattle_sche_flag"..kk..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=0})
                if kingBattleVoApi:getKingScheduleShowType(3+flag) == 2 then
                    local victorData = victorList[kk]
                    local victorInfo = kingBattleVoApi:getScheduleAllianceInfo(victorData)
                    local platAndServerLb = G_addWrapLb(winnerBg, ccp(G_getW(winnerBg)/2, G_getPy(flagSp)-G_getH(flagSp)/2-5), victorInfo[1], G_getLS(20,16), G_getW(winnerBg)-10, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
                    local nameLb = G_addWrapLb(winnerBg, ccp(G_getPx(platAndServerLb), G_getPy(platAndServerLb)-G_getH(platAndServerLb)-130), victorInfo[2], G_getLS(20,16), G_getW(platAndServerLb), {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
                    local powerLb = G_addWrapLb(winnerBg, ccp(G_getPx(platAndServerLb), G_getPy(nameLb)-G_getH(nameLb)-2), getlocal("alliance_info_power")..FormatNumber(victorInfo[3]), G_getLS(20,16), G_getW(platAndServerLb), {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
                    local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(victorInfo[5][1],victorInfo[5][2],victorInfo[5][3],victorInfo[5][4],1)
                    if allianceSp and victorInfo[1] ~= "-" then
                        local midW=G_getW(allianceSp)*0.5
                        local scale=140/G_getH(allianceSp)
                        local sx=G_getW(winnerBg)/2
                        allianceSp:setScale(scale)
                        allianceSp:setAnchorPoint(ccp(0.5, 0.5))
                        allianceSp:setPosition(sx, G_getPy(platAndServerLb)-G_getH(platAndServerLb)-75)
                        winnerBg:addChild(allianceSp, 1)

                        allianceIcon:setAnchorPoint(ccp(0.5,0.5))
                        allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
                        allianceSp:addChild(allianceIcon,1)

                        G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})
                    end
                else
                    G_addWrapLb(winnerBg, ccp(G_getW(winnerBg)/2, 150), getlocal("kingBattle_scheduleWait"), G_getLS(20,16), 130, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                end
            end
        end

        if k % 2 == 1 then
            -- 线
            local lineSp = G_addSp(cellBg, ccp(G_getPx(aBg)+G_getW(aBg)+5, G_getPy(aBg)+G_getH(aBg)), "kingBattle_sche_grayLine"..(2+flag)..".png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=0})
            if flag == 1 then
                local winnerBg = G_addScale9Sp(cellBg, ccp(G_getPx(aBg)+G_getW(aBg)+5,G_getPy(aBg)+G_getH(aBg)+108), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(160, 305), {opacity=0, anchorCcp=ccp(0.5,0), childNum=1} )
                if kingBattleVoApi:getKingScheduleShowType(3+flag) == 2 then
                    winnerData = kingBattleVoApi:getWinnerData(aData,list[k+1])
                    winnerInfo = kingBattleVoApi:getScheduleAllianceInfo(winnerData)
                    local lightLineSp = G_addSp(cellBg, ccp(G_getPx(aBg)+G_getW(aBg)+5, G_getPy(aBg)+G_getH(aBg)), "kingBattle_sche_lightLine3.png", {noTouch=true, anchorCcp=ccp(1, 0), childNum=0})
                    -- 亮线
                    if allianceInfo[1] == winnerInfo[1] and allianceInfo[9] == winnerInfo[9] then
                        scoreLb:setColor(G_ColorEquipGreen)
                    else
                        scoreLb:setColor(G_ColorRedFlower)
                        lightLineSp:setScaleX(-1)
                    end
                    local winnerBgPic = "kingBattle_sche_cellBgH2.png"
                    if allianceInfo[1] ~= winnerInfo[1] or allianceInfo[9] ~= winnerInfo[9] then
                        winnerBgPic = "kingBattle_sche_cellBgH1.png"
                    end
                    G_addSp(winnerBg, ccp(0, 0), winnerBgPic, {noTouch=true, anchorCcp=ccp(0, 0), childNum=0})
                    local platAndServerLb = G_addWrapLb(winnerBg, ccp(G_getW(winnerBg)/2, G_getH(winnerBg)-20), winnerInfo[1], G_getLS(20,16), G_getW(winnerBg)-10, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
                    local nameLb = G_addWrapLb(winnerBg, ccp(G_getPx(platAndServerLb), G_getPy(platAndServerLb)-G_getH(platAndServerLb)-125), winnerInfo[2], G_getLS(20,16), G_getW(platAndServerLb), {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
                    local powerLb = G_addWrapLb(winnerBg, ccp(G_getPx(platAndServerLb), G_getPy(nameLb)-G_getH(nameLb)-10), getlocal("alliance_info_power")..FormatNumber(winnerInfo[3]), G_getLS(20,16), G_getW(platAndServerLb), {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
                    local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(winnerInfo[5][1],winnerInfo[5][2],winnerInfo[5][3],winnerInfo[5][4],1)
                    if allianceSp and winnerInfo[1] ~= "-" then
                        local midW=G_getW(allianceSp)*0.5
                        local scale=140/G_getH(allianceSp)
                        local sx=G_getW(winnerBg)/2
                        allianceSp:setScale(scale)
                        allianceSp:setAnchorPoint(ccp(0.5, 0.5))
                        allianceSp:setPosition(sx, G_getPy(platAndServerLb)-G_getH(platAndServerLb)-70)
                        winnerBg:addChild(allianceSp, 1)

                        allianceIcon:setAnchorPoint(ccp(0.5,0.5))
                        allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
                        allianceSp:addChild(allianceIcon,1)

                        G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})
                    end
                else
                    local winnerBgPic = "kingBattle_sche_cellBgH3.png"
                        G_addSp(winnerBg, ccp(G_getW(winnerBg)/2, 0), winnerBgPic, {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=0})
                    G_addWrapLb(winnerBg, ccp(G_getW(winnerBg)/2, 150), getlocal("kingBattle_scheduleWait"), G_getLS(20,16), 130, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                end
                if kingBattleVoApi:getKingScheduleShowType(3+flag) == 2 then
                    if allianceInfo[1] == winnerInfo[1] and allianceInfo[9] == winnerInfo[9] then
                        scoreLb:setColor(G_ColorEquipGreen)
                    else
                        scoreLb:setColor(G_ColorRedFlower)
                    end
                end
            else
                if k == 3 then
                    lineSp:setFlipX(true)
                end
                if kingBattleVoApi:getKingScheduleShowType(3+flag) == 2 then
                    local victorList = self:getResultWinnerList()
                    winnerData = victorList[k]
                    winnerInfo = kingBattleVoApi:getScheduleAllianceInfo(winnerData)
                    local linePicIdx = 4
                    if allianceInfo[1] == winnerInfo[1] and allianceInfo[9] == winnerInfo[9] then
                        linePicIdx = k == 1 and 4 or 5
                    else
                        linePicIdx = k == 1 and 5 or 4
                    end
                    local lightLineSp = G_addSp(lineSp, ccp(0, 0), "kingBattle_sche_lightLine"..linePicIdx..".png", {noTouch=true, anchorCcp=ccp(0, 0), childNum=0})
                    if allianceInfo[1] == winnerInfo[1] and allianceInfo[9] == winnerInfo[9] then
                    else
                        lightLineSp:setFlipX(true)
                        lightLineSp:setAnchorPoint(ccp(1,0))
                        lightLineSp:setPositionX(G_getW(lineSp))
                    end
                end
            end
            posX = posX + G_getW(aBg) + 10
        else
            posX = posX + G_getW(aBg) + 20
        end
    end
end

function kingBattleScheduleDialogTab3:getBgPosX(idx)
    if idx == 1 then
        return 132
    elseif idx == 2 then
        return 132+115+80
    else
        return 488
    end
end

function kingBattleScheduleDialogTab3:getCellData(turn)
    local list = kingBattleVoApi:getKingScheduleList(turn)
    local bRet = {}
    if list then
        bRet = {}
        for k,v in pairs(list) do
            for kk,vv in pairs(v) do
                table.insert(bRet,vv)
            end
        end
    end
    return bRet
end

function kingBattleScheduleDialogTab3:getResultWinnerList()
    local list = kingBattleVoApi:getKingScheduleList(5)
    local bRet = {}
    if list then
        bRet = {}
        if list[1] and list[1][1] and list[1][2] then
            local d1,d2 = kingBattleVoApi:getWinnerData(list[1][1],list[1][2])
            bRet = {d1,d2}
        else
            bRet = {{},{}}
        end
        if list[2] and list[2][1] and list[2][2] then
            local d1,d2 = kingBattleVoApi:getWinnerData(list[2][1],list[2][2])
            table.insert(bRet,d1)
        else
            table.insert(bRet,{})
        end
    end
    return bRet
end

function kingBattleScheduleDialogTab3:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
