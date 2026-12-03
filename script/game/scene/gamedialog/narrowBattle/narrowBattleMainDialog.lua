
-- 狭路相逢 主界面
narrowBattleMainDialog=commonDialog:new()

function narrowBattleMainDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.loadPlistId = {}

    G_ap("public/narrowBattle/narrowBattleImage1")
    return nc
end

function narrowBattleMainDialog:dispose()
    -- eventDispatcher:removeEventListener("blueCave.main.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    for k, v in pairs(self.loadPlistId) do
        G_ap("public/narrowBattle/narrowBattleImage_grade"..k)
    end

    self = nil

    base.pauseSync = false

    G_rp("public/narrowBattle/narrowBattleImage1")
    G_rj("public/narrowBattle/narrow_bkg_1.jpg")
end

function narrowBattleMainDialog:resetTab()

    self.panelLineBg:setVisible(false)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)

    if narrowBattleVoApi:checkCanTakeBackFleet() == true then
        narrowBattleVoApi:showTakeBackFleetSD(self.layerNum + 1)
    end

    self:initContent()

    base.pauseSync = true
end

function narrowBattleMainDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/narrowBattle/narrow_bkg_1.jpg", ccp(G_SW/2,G_SH-85), {anchorCcp=ccp(0.5,1), childNum=0})

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            narrowBattleVoApi:showMatchSD(self.layerNum+1,self)
        elseif tag == 12 then
            narrowBattleVoApi:showInfoDialog(self.layerNum+1)
        elseif tag == 13 then
            narrowBattleVoApi:showShopDialog(self.layerNum+1)
        elseif tag == 14 then
            narrowBattleVoApi:showMatchRewardSD(self.layerNum+1)
        end
    end
    if narrowBattleVoApi:getStatus() > 2 then
        G_addBtn(self.contentBg, self.layerNum, ccp(55, 660), nil, "narrow_main_btn1.png", "narrow_main_btn1.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8})
    end
    G_addBtn(self.contentBg, self.layerNum, ccp(55, 460), nil, "narrow_main_btn2.png", "narrow_main_btn2.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=12, anchorCcp=ccp(0.5,0.5), touchNum=8})
    G_addBtn(self.contentBg, self.layerNum, ccp(55, 360), nil, "narrow_main_btn3.png", "narrow_main_btn3.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=13, anchorCcp=ccp(0.5,0.5), touchNum=8})
    self.rewardBtnItem = G_addBtn(self.contentBg, self.layerNum, ccp(55, 560), nil, "narrow_main_btn4.png", "narrow_main_btn4.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=14, anchorCcp=ccp(0.5,0.5), touchNum=8})

    self:refreshGrade()

    self:initStatusContent()
    
    base:addNeedRefresh(self)

    -- local function refreshListener(event,data)
    --     if self:checkCanRefresh() and data then
    --         self:refresh()
    --     end
    -- end
    -- self.refreshListener=refreshListener
    -- eventDispatcher:addEventListener("blueCave.main.refresh",refreshListener)
end

function narrowBattleMainDialog:refreshGrade()

    if G_isNull(self.contentBg) == true then
        do return end
    end

    if G_isNull(self.gradeNode) == false and narrowBattleVoApi:checkMyGradeIsMax() then
        if G_isNull(self.curStarNumLb) == false then
            local grade = narrowBattleVoApi:getMyGrade()
            self.curStarNumLb:setString("x"..narrowBattleVoApi:getStarOfGrade(narrowBattleVoApi:getMyStar()))
        end
        do return end
    end
    
    if self.gradeNode then
        self.gradeNode:removeFromParentAndCleanup(true)
        self.gradeNode = nil
    end

    self.gradeNode=CCNode:create()
    self.gradeNode:setAnchorPoint(ccp(0,0))
    self.gradeNode:setPosition(0,0)
    self.contentBg:addChild(self.gradeNode, 1)

    local curGrade, curGradeLv = narrowBattleVoApi:getMyGrade()

    local plistId = narrowBattleVoApi:getGradeEffPlistId(curGrade)
    G_ap("public/narrowBattle/narrowBattleImage_grade"..plistId)
    self.loadPlistId[plistId] = 1

    local gradeSp = G_addSp(self.gradeNode, ccp(G_SW/2,G_SH-435), narrowBattleVoApi:getGradePic(curGrade), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local picIdx = narrowBattleVoApi:getGradeEffPicId(curGrade)
    G_addOneEff(self.gradeNode, ccp(G_SW/2, G_getPy(gradeSp)-60), 10, "narrow_eff_grade"..picIdx.."_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale = 2, childNum=0})

    local startMaxNum = narrowBattleVoApi:getGradeStarNum(narrowBattleVoApi:getMyStar())
    if startMaxNum > 0 then
        local posY = G_getPy(gradeSp)+250
        local posTb = {ccp(G_SW/2-220,posY-30),ccp(G_SW/2-110,posY-6),ccp(G_SW/2,posY),ccp(G_SW/2+110,posY-6),ccp(G_SW/2+220,posY-30),}
        for i = 1, startMaxNum, 1 do
            local pic = i <= narrowBattleVoApi:getStarOfGrade(narrowBattleVoApi:getMyStar()) and "narrow_star_1.png" or "narrow_star_2.png"
            local starSp = G_addSp(self.gradeNode, posTb[i], pic, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        end
    else
        local starSp = G_addSp(self.gradeNode, ccp(G_SW/2,G_SH-685), "narrow_star_1.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=2,scale=0.6})
        G_addSp(self.gradeNode, ccp(G_SW/2,G_getPy(starSp)), "narrow_star_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        self.curStarNumLb = G_addWrapLb(self.gradeNode, ccp(G_SW/2+5,G_getPy(starSp)-5), "x"..narrowBattleVoApi:getStarOfGrade(narrowBattleVoApi:getMyStar()), 28, 200, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left", lbTypeV="center", isBold=true})
    end
    
    local gradeBgSp = G_addSp(self.gradeNode, ccp(G_SW/2,340), "narrow_main_lbBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    G_addWrapLb(gradeBgSp, getCenterPoint(gradeBgSp), narrowBattleVoApi:getGradeAndLvStr(curGrade, curGradeLv), 26, 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

    local acMove1 = CCMoveTo:create(2, ccp(G_SW/2, G_getPy(gradeSp)-10))
    local acMove2 = CCMoveTo:create(2, ccp(G_SW/2, G_getPy(gradeSp)))
    local seq = CCSequence:createWithTwoActions(acMove1, acMove2)
    gradeSp:runAction(CCRepeatForever:create(seq))
end

function narrowBattleMainDialog:initStatusContent()
    
    if self.statusNode then
        self.statusNode:removeFromParentAndCleanup(true)
        self.statusNode = nil
    end

    self.statusNode=CCNode:create()
    self.statusNode:setAnchorPoint(ccp(0,0))
    self.statusNode:setPosition(0,0)
    self.contentBg:addChild(self.statusNode, 2)

    self.bottomBgSp = G_addSp(self.statusNode, ccp(G_SW/2,0), "narrow_main_bottomBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})
    
    local statusStr, leftTimeStr = narrowBattleVoApi:getStatusStr()
    self.statusLb = G_addWrapLb(self.bottomBgSp, ccp(G_getW(self.bottomBgSp)/2,G_getH(self.bottomBgSp)-33), statusStr, 26, G_SW-100, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

    self.leftTimeLb = G_addWrapLb(self.bottomBgSp, ccp(G_getW(self.bottomBgSp)/2,G_getH(self.bottomBgSp)-99), leftTimeStr, 26, G_SW-100, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

    self:refreshStatusTips()

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        narrowBattleVoApi:showLineInfoDialog(self.layerNum+1)
    end
    local status = narrowBattleVoApi:getStatus()
    local btnPic,btnStr = "newUI_btn7.png", getlocal("ac_hglx_lb3")
    local btnClick = true
    if status == 3 then
        btnStr = getlocal("activity_heartOfIron_over")
        btnClick = false
    end
    local btnItem = G_addBtn(self.bottomBgSp, self.layerNum, ccp(G_getW(self.bottomBgSp)/2, 70), btnStr, btnPic, btnPic, clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=8})
    btnItem:setEnabled(btnClick)
end

function narrowBattleMainDialog:refreshStatusTips()

    if G_isNull(self.bottomBgSp) == true then
        do return end
    end

    local str1, str2 = " ", " "
    local enemyAllianceFlagInfo = nil
    if G_isNull(self.joinWordLb) == true then
        self.joinWordLb = G_addLb(self.bottomBgSp, ccp(G_getW(self.bottomBgSp)/2-70,G_getH(self.bottomBgSp)-130), str1, G_getLS(20,16), {anchorCcp=ccp(1,1), childNum=1, fColor=G_newColorBlue1})
    end
    if G_isNull(self.joinNeedLb) == false then
        self.joinNeedLb:removeFromParentAndCleanup(true)
        self.joinNeedLb = nil
    end
    
    if narrowBattleVoApi:getStatus() > 10 then
        str1 = getlocal("narrowBattle_vsWord")
        local enemyInfo = narrowBattleVoApi:getCurTurnEnemyInfo()
        if enemyInfo then -- 小组赛只有一个军团，比赛轮空
            if enemyInfo[1] == nil then -- 没找到对手，本轮轮空
                str2 = getlocal("narrowBattle_vsNull")
            else
                str2 = "S"..enemyInfo[1].." "..enemyInfo[3]
                enemyAllianceFlagInfo = enemyInfo[7]
            end
        else
            str1 = ""
            str2 = ""
        end

        self.joinWordLb:setString(str1)
        self.joinWordLb:setAnchorPoint(ccp(1,1))
        self.joinWordLb:setPosition(G_getW(self.bottomBgSp)/2+50,G_getH(self.bottomBgSp)-130)

        self.joinNeedLb = G_addLb(self.bottomBgSp, ccp(G_getPx(self.joinWordLb)-10,G_getPy(self.joinWordLb)-G_getH(self.joinWordLb)-10), str2, G_getLS(20,16),{anchorCcp=ccp(1,1), childNum=1, fColor=G_newColorBlue1})
    else
        str1 = getlocal("narrowBattle_joinNeed1")
        str2 = narrowBattleVoApi:getJoinNeedStr()

        self.joinWordLb:setString(str1)
        self.joinWordLb:setAnchorPoint(ccp(1,1))
        self.joinWordLb:setPosition(G_getW(self.bottomBgSp)/2-70,G_getH(self.bottomBgSp)-130)

        self.joinNeedLb = G_addWrapLb(self.bottomBgSp, ccp(G_getPx(self.joinWordLb),G_getPy(self.joinWordLb)), str2, G_getLS(20,16), 320, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top", fColor=G_newColorBlue1})
    end

    if enemyAllianceFlagInfo and G_Json.decode(enemyAllianceFlagInfo) then
        enemyAllianceFlagInfo = G_Json.decode(enemyAllianceFlagInfo)
        if G_isNull(self.enemyFlagSp) == true then
            self.enemyFlagInfo = enemyAllianceFlagInfo
            self.enemyFlagSp = narrowBattleVoApi:addAllianceFlag(self.bottomBgSp, enemyAllianceFlagInfo, G_getPx(self.joinNeedLb)+50, 80, G_getPy(self.joinNeedLb))
        elseif self.enemyFlagInfo[1]~=enemyAllianceFlagInfo[1] or self.enemyFlagInfo[2]~=enemyAllianceFlagInfo[2] or self.enemyFlagInfo[3]~=enemyAllianceFlagInfo[3] or self.enemyFlagInfo[4]~=enemyAllianceFlagInfo[4] then
            self.enemyFlagSp:removeFromParentAndCleanup(true)
            self.enemyFlagSp = nil
            self.enemyFlagSp = narrowBattleVoApi:addAllianceFlag(self.bottomBgSp, enemyAllianceFlagInfo, G_getPx(self.joinNeedLb)+50, 80, G_getPy(self.joinNeedLb))
        end
    else
        if G_isNull(self.enemyFlagSp) == false then
            self.enemyFlagSp:removeFromParentAndCleanup(true)
            self.enemyFlagSp = nil
        end
    end
end

function narrowBattleMainDialog:initTableView()
end

function narrowBattleMainDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    local statusStr, leftTimeStr = narrowBattleVoApi:getStatusStr()
    if G_isNull(self.statusLb) == false then
        self.statusLb:setString(statusStr)
    end
    if G_isNull(self.leftTimeLb) == false then
        self.leftTimeLb:setString(leftTimeStr)
    end

    self:refreshStatusTips()

    if G_isNull(self.rewardBtnItem) == false then
        if narrowBattleVoApi:checkCanReward() == true then
            G_addRedPointSp(self.rewardBtnItem,ccp(58,62))
        else
            G_removeRedPointSp(self.rewardBtnItem)
        end
    end
end