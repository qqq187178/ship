-- 狭路相逢 回放结束显示战斗结果小界面
narrowBattleReplayResultSD=newSmallDialog:new()

function narrowBattleReplayResultSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function narrowBattleReplayResultSD:initOtherParams(params)
    if params.matchTurn then
        self.matchTurn = params.matchTurn
    end
    if params.turnIdx then
        self.turnIdx = params.turnIdx
    end
end

function narrowBattleReplayResultSD:initContent()

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    if G_isNull(self.contentBg) == false then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-30), getlocal("narrowBattle_replayResult"), G_getLS(32,26), self.dialogWidth-50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

    local winner = narrowBattleVoApi:getMatchWinnerByTurn(self.matchTurn, self.turnIdx)
    local scoreTb = {0, 0}
    if winner then
        if winner == 0 then -- 平手
            scoreTb[1] = narrowBattleVoApi:getMatchWinnerQiZhiNum(self.matchTurn, self.turnIdx)
            scoreTb[2] = narrowBattleVoApi:getMatchLoserQiZhiNum(self.matchTurn, self.turnIdx)
        else
            scoreTb[winner] = narrowBattleVoApi:getMatchWinnerQiZhiNum(self.matchTurn, self.turnIdx)
            scoreTb[narrowBattleVoApi:getCfg("branchs") - winner] = narrowBattleVoApi:getMatchLoserQiZhiNum(self.matchTurn, self.turnIdx)
        end
    end
    local vsNumTb = narrowBattleVoApi:getReplayResultDetailData(self.matchTurn, self.turnIdx)

    local flagPosX = 60
    local leftData, rightData = narrowBattleVoApi:getMatchCellData(self.matchTurn,self.turnIdx)
    local leftFlagInfo = G_Json.decode(leftData[7])
    local leftFlagSp = narrowBattleVoApi:addAllianceFlag(self.bgLayer, leftFlagInfo, flagPosX, 115)
    leftFlagSp:setPositionY(self.dialogHeight-130)
    G_addWrapLb(self.bgLayer, ccp(flagPosX*2-10,self.dialogHeight-128), "S"..leftData[1], 24, 100, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
    G_addWrapLb(self.bgLayer, ccp(flagPosX*2-10,self.dialogHeight-132), leftData[3], G_getLS(22,18), 150, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2-30,self.dialogHeight-130), scoreTb[1], 32, 50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_newGoldColor, isBold=true})

    local rightFlagInfo = G_Json.decode(rightData[7])
    local rightFlagSp = narrowBattleVoApi:addAllianceFlag(self.bgLayer, rightFlagInfo, self.dialogWidth-flagPosX, 115)
    rightFlagSp:setPositionY(self.dialogHeight-130)
    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-flagPosX*2+10,self.dialogHeight-128), "S"..rightData[1], 24, 100, {anchorCcp=ccp(1,0), childNum=1, lbType="right", lbTypeV="bottom"})
    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-flagPosX*2+10,self.dialogHeight-132), rightData[3], G_getLS(22,18), 150, {anchorCcp=ccp(1,1), childNum=1, lbType="right", lbTypeV="top"})
    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2+30,self.dialogHeight-130), scoreTb[2], 32, 50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_newGoldColor, isBold=true})

    
    local victoryParentSp = nil
    if winner == 1 then
        victoryParentSp = leftFlagSp
    elseif winner == 2 then
        victoryParentSp = rightFlagSp
    end

    if victoryParentSp then
        G_addSp(self.bgLayer, ccp(G_getPx(victoryParentSp)-35,G_getPy(victoryParentSp)+40), "narrow_match_victory.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
    end

    local posY = self.dialogHeight-205
    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2-150,posY), getlocal("narrowBattle_resultSocreWord"), G_getLS(20,16), 250, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=ccc3(168,168,168)})
    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2+150,posY), getlocal("narrowBattle_resultSocreWord"), G_getLS(20,16), 250, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=ccc3(168,168,168)})
    posY = self.dialogHeight-240
    for i = 1, narrowBattleVoApi:getCfg("branchs"), 1 do

        G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2-150,posY), getlocal("ac_redbagback_lb3",vsNumTb[i][1]), G_getLS(22,18), 100, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorEquipGreen})

        G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2,posY), getlocal("narrowBattle_line"..i), G_getLS(22,18), 160, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2+150,posY), getlocal("ac_redbagback_lb3",vsNumTb[i][2]), G_getLS(22,18), 100, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorRedFlower})

        posY = posY - 40
    end

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            local parent = self.parent
            self:close()
            if parent and parent.replay then
                parent:replay()
            end
        elseif tag == 12 then
            local layerNum = self.layerNum
            local turn = self.matchTurn
            local idx = self.turnIdx
            self:close()
            narrowBattleVoApi:showReportDialog(layerNum,turn,idx)
        end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(45, 45), nil, "narrow_replay_btn1.png", "narrow_replay_btn1.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8})
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-45, 45), nil, "narrow_replay_btn5.png", "narrow_replay_btn5.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=12, anchorCcp=ccp(0.5,0.5), touchNum=8})
end



