
-- 海域争霸主界面
serverSeaWarTeamDialog=commonDialog:new()

function serverSeaWarTeamDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/serverSeaWarTeam/serverSeaWarTeamImage1")
    return nc
end

function serverSeaWarTeamDialog:dispose()
    eventDispatcher:removeEventListener("sswt.main.refresh",self.refreshListener)
    base.pauseSync = false
    base:removeFromNeedRefresh(self)
    G_rp("public/serverSeaWarTeam/serverSeaWarTeamImage1")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end

function serverSeaWarTeamDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)
    self.closeBtn:setPositionX(G_getPx(self.closeBtn)+1000)
    self.titleLabel:setVisible(false)

    self:initContent()

    base.pauseSync = true
end

function serverSeaWarTeamDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=G_addScale9Sp(self.bgLayer, ccp(0,0), "new_content_black.png", CCRect(9, 9, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=9, opacity=0} )  
    G_addSp_noPlist(self.contentBg, "public/serverSeaWarTeam/sswt_mainBkg.jpg", ccp(0,G_SH), {anchorCcp=ccp(0,1), childNum=0})

    self:initTop()
    self:initMid()
    self:initBottom()
    self:initBtn()

    base:addNeedRefresh(self)

    local function refreshListener(event,data)
        if self:checkCanRefresh() and data then
            if data.oType == "roadFlag" then
                self:refreshRoadFlag()
            elseif data.oType == "totalScore" then
                self:refreshTotalScore(data.score)
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("sswt.main.refresh",refreshListener)
end

function serverSeaWarTeamDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end

    if self.proSp then
        self.proSp:setPercentage(serverSeaWarTeamVoApi:getTimeSchedule()*100)
    end

    if self.leftTimeLb then
        self.leftTimeLb:setString(serverSeaWarTeamVoApi:getStatusStr())
    end

    if serverSeaWarTeamVoApi:checkShow() == false then
        do return end
    end

    if self.taskRewardBtn and G_isNull(self.taskRewardBtn) == false then
        local redSp = self.taskRewardBtn:getChildByTag(30303)
        if serverSeaWarTeamVoApi:checkTaskCanReward() == true and redSp == nil then
            G_addRedPointSp(self.taskRewardBtn,ccp(G_getW(self.taskRewardBtn)-13,G_getH(self.taskRewardBtn)-13))
        elseif serverSeaWarTeamVoApi:checkTaskCanReward() == false and redSp ~= nil then
            redSp:removeFromParentAndCleanup(true)
            redSp = nil
        end
    end

    if self.setTroopsBtn and G_isNull(self.setTroopsBtn) == false then
        local redSp = self.setTroopsBtn:getChildByTag(30303)
        if serverSeaWarTeamVoApi:checkSetAllTroops() == false and redSp == nil and serverSeaWarTeamVoApi:checkIsPrepare() == true then
            G_addRedPointSp(self.setTroopsBtn,ccp(G_getW(self.setTroopsBtn)-13,G_getH(self.setTroopsBtn)-13))
        elseif serverSeaWarTeamVoApi:checkSetAllTroops() == true and redSp ~= nil and G_isNull(redSp) == false then
            redSp:removeFromParentAndCleanup(true)
            redSp = nil
        end
    end
end

function serverSeaWarTeamDialog:initTop()
    local topBkg=G_addScale9Sp(self.contentBg, ccp(0,G_SH), "seaWar_main_topBkg.png", CCRect(5, 50, 1, 1), CCSizeMake(G_SW, 110), {anchorCcp=ccp(0,1), childNum=1,} )
    local function quitFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    G_addSp(topBkg, ccp(G_SW-10, G_getH(topBkg)/2), "seaWar_quitBtn.png", {anchorCcp=ccp(1,0.5), childNum=101, layerNum=self.layerNum, callFun=quitFun})

    local cfg=serverSeaWarTeamVoApi:getCfg()
    local len=cfg.fightDays+1
    local curNum=0.5
    local maxNum=len

    local barPosX, barPosY = 20+253, G_SH-50
    AddProgramTimer(self.contentBg,ccp(barPosX, barPosY),211,222,"","seaWar_proBkg1.png","seaWar_pro1.png",233)
    self.proSp = tolua.cast(self.contentBg:getChildByTag(211),"CCProgressTimer")
    self.proSp:setPercentage(serverSeaWarTeamVoApi:getTimeSchedule()*100)

    local total = serverSeaWarTeamVoApi:getTimeScheduleTotal()
    local posXTb = G_getIconSequencePosx(2,101,barPosX,total)
    for i=1,total,1 do
        local str = ""
        if i==1 then
            str = getlocal("serverSeaWarTeam_main_timeLb1")
        elseif i == total then
            str = getlocal("serverSeaWarTeam_main_timeLb2")
        else
            str = getlocal("serverSeaWarTeam_main_timeLb4",{i-1})
        end

        local pic = "seaWar_main_arrow2.png"
        if serverSeaWarTeamVoApi:checkShow() and (serverSeaWarTeamVoApi:getTimeSchedule()*total) >= (i-1) then
            pic = "seaWar_main_arrow1.png"
        end
        
        G_addSp(self.contentBg, ccp(posXTb[i],barPosY+5), pic, {anchorCcp=ccp(0.5,0), childNum=10})
        G_addWrapLb(self.contentBg, ccp(posXTb[i],barPosY+25), str, G_getLS(20,16), 95, {anchorCcp=ccp(0.5,0), childNum=3, lbType="center", lbTypeV="bottom"})
    end

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        serverSeaWarTeamVoApi:showIntroduceDialog(self.layerNum+1)
    end
    G_addBtn(self.contentBg, self.layerNum, ccp(20, G_getPy(self.proSp)-35), "", "new_info_btn.png","new_info_btn_down.png", showInfoHandler, {anchorCcp=ccp(0,0.5), scale=0.9})
    self.leftTimeLb = G_addLb(self.contentBg, ccp(80, G_getPy(self.proSp)-35), serverSeaWarTeamVoApi:getStatusStr(), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
end

-- 添加军团旗帜
function serverSeaWarTeamDialog:addAllianceFlag(parent, bkgH, idx, flagInfo)
    local allianceFlagInfo = {1,1,1,1}
    if flagInfo and flagInfo[4] and type(flagInfo[4]) == "table" then
        for k,v in pairs(flagInfo[4]) do
            allianceFlagInfo[k] = v
        end
    end
    local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceFlagInfo[1],allianceFlagInfo[2],allianceFlagInfo[3],allianceFlagInfo[4])
    if allianceSp then
        local midW=G_getW(allianceSp)*0.5
        local scale=(bkgH-20)/G_getH(allianceSp)
        local sx=idx==1 and midW*scale+20 or G_SW-midW*scale-20
        allianceSp:setScale(scale)
        allianceSp:setAnchorPoint(ccp(0.5, 0.5))
        allianceSp:setPosition(sx, bkgH*0.5-5)
        allianceSp:setTag(444)
        parent:addChild(allianceSp, 2)

        allianceIcon:setAnchorPoint(ccp(0.5,0.5))
        allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
        allianceSp:addChild(allianceIcon,1)

        G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {anchorCcp=ccp(0.5, 1), childNum=-1})
        G_addWrapLb(parent, ccp(sx, 25), serverSeaWarTeamVoApi:getAllianceNameStr(flagInfo), G_getLS(20,16), G_getW(allianceSp)-6, {anchorCcp=ccp(0.5,0), childNum=9, lbType="center"})

        local lbx=idx==1 and sx+midW*scale or sx-midW*scale
        local ax=idx==1 and 0 or 1
        local lby=bkgH-40
        G_addLb(parent, ccp(lbx, lby), getlocal("serverSeaWarTeam_main_teamScore"), G_getLS(20,16), {anchorCcp=ccp(ax,0.5)})
        lby=lby-25
        local totolScoreLb = G_addLb(parent, ccp(lbx, lby), flagInfo[5], 20, {anchorCcp=ccp(ax,0.5)})
        lby=lby-25
        G_addLb(parent, ccp(lbx, lby), getlocal("serverSeaWarTeam_main_buildNum"), G_getLS(20,16), {anchorCcp=ccp(ax,0.5)})
        lby=lby-25
        local curNum,totalNum = serverSeaWarTeamVoApi:getAllianceCitySchedule(flagInfo)
        G_addLb(parent, ccp(lbx, lby), getlocal("ac_redbagback_lb3",{curNum, totalNum}), 20, {anchorCcp=ccp(ax,0.5)})

        if serverSeaWarTeamVoApi:checkShow() == false then
            allianceSp:setColor(G_ColorWhite)
        end
        return totolScoreLb
    end
end


function serverSeaWarTeamDialog:initMid()
    local midBkg=G_addSp(self.contentBg, ccp(0,G_SH-110), "seaWar_main_vsBkg.png", {anchorCcp=ccp(0,1), childNum=10})
    local bkgH=G_getH(midBkg)

    local selfAlliance, otherAlliance = serverSeaWarTeamVoApi:getAllianceInfo(true)
    self.totalScoreLbTb = {}
    self.totalScoreLbTb[1] = self:addAllianceFlag(midBkg, bkgH, 1, selfAlliance)
    self.totalScoreLbTb[2] = self:addAllianceFlag(midBkg, bkgH, 2, otherAlliance)

    if serverSeaWarTeamVoApi:checkShow() then
        -- 积分排行
        local function rankFun()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if serverSeaWarTeamVoApi:checkShow(true) == false then
                do return end
            end
            local rankList={1}
            if rankList and #rankList>0 then
                serverSeaWarTeamVoApi:showJFPanel(self.layerNum+1)
            else
                mallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_main_nojf"),30)
            end
        end
        local rankBtn=G_addSp(midBkg, ccp(G_SW*0.5, 5), "seaWar_rankBtn.png", {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, childNum=5, callFun=rankFun, scale=0.8})
        local rankBgScale = 1.5
        local nameBg=G_addSp(rankBtn, ccp(G_getW(rankBtn)/2, 12), "seaWar_rankBtnBg.png", {scale=rankBgScale, anchorCcp=ccp(0.5, 0.5), childNum=1})
        G_addLb(nameBg, ccp(G_getW(nameBg)/2,G_getH(nameBg)/2), getlocal("serverSeaWarTeam_main_rankBtn"), G_getLS(20,16), {scale=1/rankBgScale, anchorCcp=ccp(0.5,0.5)})
    end

    if serverSeaWarTeamVoApi:checkIsPrepare() == true and serverSeaWarTeamVoApi:getCurSelectRoad() == 0 then
        self.lineTipBg = G_addSp(self.contentBg, ccp(G_SW/2,G_getPy(midBkg)-G_getH(midBkg)), "seaWar_main_lineBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=10})
        G_addWrapLb(self.lineTipBg, ccp(G_getW(self.lineTipBg)/2, G_getH(self.lineTipBg)/2), getlocal("serverSeaWarTeam_lineTip"), G_getLS(20,16), 400, {anchorCcp=ccp(0.5,0.5), lbType="center",lbTypeV="center"})
    end
end



function serverSeaWarTeamDialog:initBottom()
    local bkgH=G_SH-280-120
    local bottomBkg=G_addScale9Sp(self.contentBg, ccp(0,0), "new_content_black.png", CCRect(9, 9, 1, 1), CCSizeMake(G_SW, 860), {opacity=0,anchorCcp=ccp(0,0),childNum=1} )
    if G_is5x(true, false)==false then
        bottomBkg:setScale(0.89)
        bottomBkg:setPosition(40,-75)
    end

    local function clickBuildHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print("点击直辖市 ：",tag)
        if serverSeaWarTeamVoApi:checkShow(true) == false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_buildPrompt7"),28)
            do return end
        end
        if serverSeaWarTeamVoApi:checkIsDisplay() == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_buildPrompt6"),28)
            do return end
        end
        if tag > 4 then
            if serverSeaWarTeamVoApi:checkIsPrepare() == true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_buildPrompt2"),28)
                do return end
            end
        end
        serverSeaWarTeamVoApi:showMapDialog(self.layerNum+1,tag)
    end

    -- 我方
    local sy=100
    local posTb={ccp(134.5, 525.5), ccp(342, 443.5), ccp(430, 280), ccp(163.5, 300)}
    for i=1,4 do
        local info={}
        info.index=i
        local cur, total = serverSeaWarTeamVoApi:getCityNumStatus(1,i)
        info.numStr= getlocal("ac_redbagback_lb3",{cur,total})
        info.pos=posTb[i]
        serverSeaWarTeamVoApi:addBuiding(bottomBkg, info, clickBuildHandler, self.layerNum, cur <= 0)
    end

    -- 敌方
    sy=bkgH-100
    local posTb={ccp(280, 794.5), ccp(347.5, 647.5), ccp(557.5, 569.5), ccp(512, 762),}
    for i=1,4 do
        local ax=i+4
        local info={}
        local cur, total = serverSeaWarTeamVoApi:getCityNumStatus(2,i)
        info.numStr= getlocal("ac_redbagback_lb3",{cur,total})
        info.index=ax
        info.pos=posTb[i]
        serverSeaWarTeamVoApi:addBuiding(bottomBkg, info, clickBuildHandler, self.layerNum, cur <= 0)
    end

    local function fightLineSelectFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if serverSeaWarTeamVoApi:checkIsPrepare() == false then
            do return end
        end
        serverSeaWarTeamVoApi:showFightLineSelectPanel(self.layerNum+1)
    end
    local roadPosTb={ccp(162-25, 634.5), ccp(350-25, 518), ccp(520-25, 394.5)}
    if G_SH == 1250 then
        for k,v in pairs(roadPosTb) do
            v.y = v.y + 60
        end
    elseif G_SH == 1136 then
        for k,v in pairs(roadPosTb) do
            v.y = v.y - 15
        end
    end
    self.roadSpTb = {}
    self.roadSpTb[1] = G_addSp(bottomBkg, roadPosTb[1], "seaWar_main_line21.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=4, callFun=fightLineSelectFun, childNum=2})
    self.roadSpTb[2] = G_addSp(bottomBkg, roadPosTb[2], "seaWar_main_line22.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=4, callFun=fightLineSelectFun, childNum=2})
    self.roadSpTb[3] = G_addSp(bottomBkg, roadPosTb[3], "seaWar_main_line23.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=4, callFun=fightLineSelectFun, childNum=2})

    for k,v in pairs(self.roadSpTb) do
        local fade1 = CCFadeTo:create(0.3, 100)
        local fade2 = CCFadeTo:create(0.3, 255)
        local seq = G_getActionSequence({fade1,fade2})
        v:runAction(CCRepeatForever:create(seq))
    end

    self.roadFlagPosTb = roadPosTb
    self.roadFlagPosTb[1].x = self.roadFlagPosTb[1].x - 35
    self.roadFlagPosTb[1].y = self.roadFlagPosTb[1].y + 22
    self.roadFlagPosTb[2].x = self.roadFlagPosTb[2].x + -2
    self.roadFlagPosTb[2].y = self.roadFlagPosTb[2].y - 3
    self.roadFlagPosTb[3].x = self.roadFlagPosTb[3].x + 32
    self.roadFlagPosTb[3].y = self.roadFlagPosTb[3].y - 8
    self.roadFlagSp = G_addSp(bottomBkg, ccp(-999,-999), "seaWar_roadFlag.png", {noTouch = true, anchorCcp=ccp(0.5, 0.5), childNum=3})
    local fade1 = CCFadeTo:create(0.8, 100)
    local fade2 = CCFadeTo:create(0.8, 255)
    local seq = G_getActionSequence({fade1,fade2})
    self.roadFlagSp:runAction(CCRepeatForever:create(seq))

    -- 指向雷霆战区的箭头，需要西中东战区打通才能显示
    local roadPosTb2={ccp(360, 634.5+180), ccp(380, 518+175), ccp(570, 394.5+255)}
    if G_SH == 1250 then
        for k,v in pairs(roadPosTb2) do
            v.y = v.y + 60
        end
    elseif G_SH == 1136 then
        for k,v in pairs(roadPosTb2) do
            v.y = v.y - 15
        end
    end
    self.roadSpTb2 = {}
    self.roadSpTb2[1] = G_addSp(bottomBkg, roadPosTb2[1], "seaWar_main_line31.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=2})
    self.roadSpTb2[2] = G_addSp(bottomBkg, roadPosTb2[2], "seaWar_main_line32.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=2})
    self.roadSpTb2[3] = G_addSp(bottomBkg, roadPosTb2[3], "seaWar_main_line33.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=2})

    self:refreshRoadFlag()

    local status, str = serverSeaWarTeamVoApi:getUnlockStatus()
    if status > 0 then
        local addHeight = 0
        if G_SH==1250 then
            addHeight = 180
        elseif G_SH == 960 then
            addHeight = 150
        end
        local blackBg = G_addScale9Sp(bottomBkg, ccp(-50,0), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW+100,bottomBkg:getContentSize().height*bottomBkg:getScale()+addHeight), {layerNum=self.layerNum,touchNum=5,opacity=180,anchorCcp=ccp(0,0),childNum=99} )
        G_addWrapLb(blackBg, ccp(G_getW(blackBg)/2, G_getH(blackBg)*0.5+50), str, 30, 400, {fColor=G_ColorRed,anchorCcp=ccp(0.5,0.5), lbType="center",lbTypeV="center"})
    end
end

function serverSeaWarTeamDialog:refreshRoadFlag()
    if self:checkCanRefresh() == true then
        if self.roadFlagSp then
            local road = serverSeaWarTeamVoApi:getCurSelectRoad()
            if road > 0 and road < 4 and self.roadFlagPosTb[road] then
                for k,v in pairs(self.roadSpTb) do
                    v:stopAllActions()
                    if G_checkIsSameNumber(k, road) == true then
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seaWar_main_line2"..k..".png")
                        v:setDisplayFrame(frame)
                    else
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seaWar_main_line"..k..".png")
                        v:setDisplayFrame(frame)
                    end
                end
                self.roadFlagSp:setVisible(true)
                self.roadFlagSp:setPosition(self.roadFlagPosTb[road])

                if self.lineTipBg and G_isNull(self.lineTipBg) == false then
                    self.lineTipBg:removeFromParentAndCleanup(true)
                    self.lineTipBg = nil
                end
            else
                self.roadFlagSp:setVisible(false)
            end
        end
        if self.roadSpTb2 then
            for road, line2Sp in pairs(self.roadSpTb2) do
                line2Sp:setVisible(serverSeaWarTeamVoApi:checkEnemyRoadPass(road))
            end
        end
    end
end

function serverSeaWarTeamDialog:initBtn()
    G_addSp(self.contentBg, ccp(0,0), "seaWar_main_btnBkg.png", {anchorCcp=ccp(0,0), childNum=1})
    -- 战报
    local function reprotFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if serverSeaWarTeamVoApi:checkShow(true) == false then
            do return end
        end
        serverSeaWarTeamVoApi:showReportPanel(self.layerNum+1)
    end
    -- 设置部队
    local function setTroopsFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if serverSeaWarTeamVoApi:checkShow(true) == false then
            do return end
        end
        if serverSeaWarTeamVoApi:checkIsDisplay() == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_buildPrompt6"),28)
            do return end
        end
        serverSeaWarTeamVoApi:showSetTroopDialog(self.layerNum+1)
    end
    -- 奖励
    local function rewardFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if serverSeaWarTeamVoApi:checkShow(true) == false then
            do return end
        end
        serverSeaWarTeamVoApi:showRewardDialog(self.layerNum+1)
    end
    -- 商店
    local function shopFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        serverSeaWarTeamVoApi:showShopDialog(self.layerNum+1)
    end
    local reportBtn=G_addSp(self.contentBg, ccp(G_SW*0.4, 15), "seaWar_main_report.png", {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, touchNum=5, callFun=reprotFun, childNum=5})
    local setTroopsBtn=G_addSp(self.contentBg, ccp(G_SW*0.2, 15), "seaWar_main_troops.png", {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, touchNum=5, callFun=setTroopsFun, childNum=5})
    self.setTroopsBtn = setTroopsBtn
    local rewardBtn=G_addSp(self.contentBg, ccp(G_SW*0.6, 15), "seaWar_main_reward.png", {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, touchNum=5, callFun=rewardFun, childNum=5})
    self.taskRewardBtn = rewardBtn
    local shopBtn=G_addSp(self.contentBg, ccp(G_SW*0.8, 15), "seaWar_main_shop.png", {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, touchNum=5, callFun=shopFun, childNum=5})
end

function serverSeaWarTeamDialog:refreshUI()
    self:initContent()
end

function serverSeaWarTeamDialog:refreshTotalScore(data)
    if self.totalScoreLbTb and data then
        for k,v in pairs(self.totalScoreLbTb) do
            local cur = tonumber(v:getString())
            if data[k] and data[k] > 0 and data[k] > cur then
                v:setString(data[k])
            end
        end
    end
end




