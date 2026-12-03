
-- 狭路相逢 线路信息
narrowBattleLineInfoDialog=commonDialog:new()

function narrowBattleLineInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/narrowBattle/narrowBattleImage2")
    G_ap("public/narrowBattle/narrowBattleImage3")
    G_ap("public/narrowBattle/narrowBattleImage_lineAction1")
    G_ap("public/narrowBattle/narrowBattleImage_lineAction2")
    G_ap("public/narrowBattle/narrowBattleImage_lineAction3")
    return nc
end

function narrowBattleLineInfoDialog:dispose()
    eventDispatcher:removeEventListener("narrowBattle.lineInfo.refresh",self.refreshListener)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/narrowBattle/narrowBattleImage2")
    G_rp("public/narrowBattle/narrowBattleImage3")
    G_rp("public/narrowBattle/narrowBattleImage_lineAction1")
    G_rp("public/narrowBattle/narrowBattleImage_lineAction2")
    G_rp("public/narrowBattle/narrowBattleImage_lineAction3")
    G_rj("public/narrowBattle/narrow_bkg_6.jpg")
end

function narrowBattleLineInfoDialog:resetTab()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    self:initContent()
end

function narrowBattleLineInfoDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/narrowBattle/narrow_bkg_6.jpg", ccp(G_SW/2,G_SH-85), {anchorCcp=ccp(0.5,1), childNum=0})

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print(tag)
        if tag == 21 then
            narrowBattleVoApi:chatInviteUser()
        elseif tag == 22 then
            narrowBattleVoApi:showTeamInfoDialog(self.layerNum+1)
        elseif tag == 23 then
            narrowBattleVoApi:showSetTroopDialog(self.layerNum+1)
        elseif tag == 24 then
            narrowBattleVoApi:showOperateLogSD(self.layerNum+1)
        end
    end
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW/2-200,G_getLS(60,50)), getlocal("unionDrill_invite"), "newUI_btn4.png", "newUI_btn4.png", clickBtnHandler, {useBtn6=true, tag=21, anchorCcp=ccp(0.5,0.5), touchNum=5})
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW/2,G_getLS(60,50)), getlocal("narrowBattle_teamInfo"), "newUI_btn6.png", "newUI_btn6.png", clickBtnHandler, {useBtn6=true, tag=22, anchorCcp=ccp(0.5,0.5), touchNum=5})
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW/2+200,G_getLS(60,50)), getlocal("ac_hglx_lb3"), "newUI_btn5.png", "newUI_btn5.png", clickBtnHandler, {useBtn6=true, tag=23, anchorCcp=ccp(0.5,0.5), touchNum=5})
    G_addBtn(self.contentBg, self.layerNum, ccp(50,G_SH-140), nil, "adj_icon_record.png", "adj_icon_record.png", clickBtnHandler, {useBtn6=true, tag=24, anchorCcp=ccp(0.5,0.5), touchNum=5})

    self:initLineContent()
    self:initLineBtnInfo()

    local function refreshListener(event,data)
        if self:checkCanRefresh() and data then
            G_showLoginLoading()
            self:initLineContent()
            self:initLineBtnInfo()
            G_cancleLoginLoading()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("narrowBattle.lineInfo.refresh",refreshListener)
end

function narrowBattleLineInfoDialog:initLineContent()

    if self:checkCanRefresh() == false then
        do return end
    end
    
    if G_isNull(self.lineContent) == true then
        self.lineContent=CCNode:create()
        self.lineContent:setAnchorPoint(ccp(0,0))
        self.lineContent:setPosition(0,0)
        self.contentBg:addChild(self.lineContent, 1)
    
        local linePos = {ccp(268,G_SH-423), ccp(318,G_SH-449), ccp(388,G_SH-475)}
        local bigShipPos = {ccp(82,G_SH-639), ccp(553,G_SH-260)}
        local flagPos = {ccp(159,G_SH-349), ccp(333,G_SH-426), ccp(494,G_SH-548)}
        self.shipPos1 = {ccp(64,G_SH-559), ccp(162,G_SH-576), ccp(208,G_SH-636)}
        local shipPos2 = {ccp(434,G_SH-265), ccp(472,G_SH-325), ccp(574,G_SH-343)}
        local arrowPos = {{ccp(87,G_SH-483),ccp(348,G_SH-293)},{ccp(221,G_SH-524),ccp(402,G_SH-376)},{ccp(301,G_SH-620),ccp(549,G_SH-427)}}
        local arrowAngle = {{-62,-185},{-28,-209},{0,-245}}
    
        local function clickShipHandler(tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:clickShipHandler(tag - 100)
        end
    
        -- idx: 1=左路 2=中路 3=右路
        local function addOneLine(idx)
            local linePic = narrowBattleVoApi:getCurLineId() == idx and 2 or 1
            local lineSp = G_addSp(self.lineContent, linePos[idx], "narrow_line_"..idx.."_"..linePic..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=10+idx})

            local lineEffSp = G_addOneEff(self.lineContent, ccp(319,G_SH-462), 10, "narrow_lineEff"..idx.."_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=true, scale = 2, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, tag=20+idx})
            lineEffSp:setVisible(narrowBattleVoApi:getCurLineId() == idx)

            -- 左侧箭头
            local arrowSp1 = G_addOneEff(self.lineContent, arrowPos[idx][1], 10, "narrow_lineArrow_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=true, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=arrowAngle[idx][1],tag=30+idx})
            arrowSp1:setVisible(narrowBattleVoApi:getCurLineId() == idx)

            -- 右侧箭头
            local arrowSp2 = G_addOneEff(self.lineContent, arrowPos[idx][2], 10, "narrow_lineArrow_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=true, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=arrowAngle[idx][2],tag=40+idx})
            arrowSp2:setVisible(narrowBattleVoApi:getCurLineId() == idx)

            if idx == 1 then
                G_addSp(self.lineContent, bigShipPos[1], "narrow_teamBg11.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
                G_addSp(self.lineContent, bigShipPos[1], "narrow_team1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
                G_addSp(self.lineContent, bigShipPos[2], "narrow_teamBg21.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
                G_addSp(self.lineContent, bigShipPos[2], "narrow_team2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
            end

            local flagSp = G_addSp(self.lineContent, flagPos[idx], "narrow_flag.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
            
            G_addSp(self.lineContent, shipPos2[idx], "narrow_teamBg22.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
            local shipBgEffSp2 = G_addOneEff(self.lineContent, shipPos2[idx], 10, "narrow_teamBgLight2_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=true, childNum=3, blendInfo={GL_SRC_ALPHA,GL_ONE},tag=50+idx})
            shipBgEffSp2:setVisible(narrowBattleVoApi:getCurLineId() == idx)

            G_addSp(self.lineContent, shipPos2[idx], "narrow_team2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5, scale=0.55})
    
            G_addSp(self.lineContent, self.shipPos1[idx], "narrow_teamBg12.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
            local shipBgEffSp1 = G_addOneEff(self.lineContent, self.shipPos1[idx], 10, "narrow_teamBgLight1_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=true, childNum=3, blendInfo={GL_SRC_ALPHA,GL_ONE},tag=60+idx})
            shipBgEffSp1:setVisible(narrowBattleVoApi:getCurLineId() == idx)
    
            G_addBtn(self.lineContent, self.layerNum, self.shipPos1[idx], nil, "narrow_team1.png", "narrow_team1.png", clickShipHandler, {useBtn6=true, tag=(100+idx), anchorCcp=ccp(0.5,0.5), touchNum=3, scale=0.55, childNum=5})
        end
        for i = 1, 3, 1 do
            addOneLine(i)
        end
    else
        for i = 1, 3, 1 do
            local curLineId = narrowBattleVoApi:getCurLineId()
            local linePic = curLineId == i and 2 or 1
            local lineSp = tolua.cast(self.lineContent:getChildByTag(10+i),"CCSprite")
            if lineSp then
                lineSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("narrow_line_"..i.."_"..linePic..".png"))
            end
            local lineEffSp = tolua.cast(self.lineContent:getChildByTag(20+i),"CCSprite")
            if lineEffSp then
                lineEffSp:setVisible(curLineId == i)
            end
            local arrowSp1 = tolua.cast(self.lineContent:getChildByTag(30+i),"CCSprite")
            if arrowSp1 then
                arrowSp1:setVisible(curLineId == i)
            end
            local arrowSp2 = tolua.cast(self.lineContent:getChildByTag(40+i),"CCSprite")
            if arrowSp2 then
                arrowSp2:setVisible(curLineId == i)
            end
            local teamBgEffSp1 = tolua.cast(self.lineContent:getChildByTag(50+i),"CCSprite")
            if teamBgEffSp1 then
                teamBgEffSp1:setVisible(curLineId == i)
            end
            local teamBgEffSp2 = tolua.cast(self.lineContent:getChildByTag(60+i),"CCSprite")
            if teamBgEffSp2 then
                teamBgEffSp2:setVisible(curLineId == i)
            end
        end
    end
end

function narrowBattleLineInfoDialog:clickShipHandler(lineIdx)

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.lineContent) == true then
        do return end
    end

    if narrowBattleVoApi:checkMineSignUp() == false then
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt1"))
        do return end
    end

    if G_isNull(self.btnBg) == false then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end

    local pos = self.shipPos1[lineIdx]

    local function resetSelectStatus()
        if G_isNull(self.btnBg) == false then
            self.btnBg:removeFromParentAndCleanup(true)
            self.btnBg = nil
        end
        self:refreshLineBtnSelect()
    end

    local function clickBgHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        resetSelectStatus()
    end

    self.btnBg = G_addScale9Sp(self.lineContent, ccp(G_SW/2,G_SH/2), "newUI_bkg6.png", CCRect(14, 14, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=10, layerNum=self.layerNum, touchNum=7, opacity=0, callFun=clickBgHandler})

    local function clickBtn(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 21 then
            if narrowBattleVoApi:getCurLineId() == lineIdx then
                G_showTipsDialog(getlocal("narrowBattle_lineSwitchTips"))
                do return end
            end
            local function setCallBack()
                G_showLoginLoading()
                self:initLineContent()
                self:initLineBtnInfo()
                G_cancleLoginLoading()
            end
            narrowBattleVoApi:requestSetLine(setCallBack,lineIdx,playerVoApi:getUid())
        elseif tag == 22 then
            narrowBattleVoApi:showTeamInfoDialog(self.layerNum+1,lineIdx)
        end

        resetSelectStatus()
    end

    G_addBtn(self.btnBg, self.layerNum, ccp(pos.x-40,pos.y+50), nil, "narrow_lineSwitch.png", "narrow_lineSwitch.png", clickBtn, {useBtn6=true, tag=21, anchorCcp=ccp(0.5,0.5), touchNum=8, childNum=1})

    G_addBtn(self.btnBg, self.layerNum, ccp(pos.x+40,pos.y+50), nil, "narrow_lineTeam.png", "narrow_lineTeam.png", clickBtn, {useBtn6=true, tag=22, anchorCcp=ccp(0.5,0.5), touchNum=8, childNum=1})

    self:refreshLineBtnSelect(lineIdx)
end

function narrowBattleLineInfoDialog:initLineBtnInfo()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.contentBg) == true then
        do return end
    end

    if G_isNull(self.lineBtnInfo) == true then
        self.lineBtnInfo=CCNode:create()
        self.lineBtnInfo:setAnchorPoint(ccp(0,0))
        self.lineBtnInfo:setPosition(0,0)
        self.contentBg:addChild(self.lineBtnInfo, 1)

        self.lineBtnPosTb = {ccp(G_SW/2-200,G_getLS(120,100)+105.5), ccp(G_SW/2,G_getLS(120,100)+105.5), ccp(G_SW/2+200,G_getLS(120,100)+105.5)}

        local function clickHandler(p1,p2,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            print(tag)
            self:clickShipHandler(tag - 10)
        end
        self.lineBtnTb = {}
        for i = 1, 3, 1 do
            self.lineBtnTb[i] = G_addSp(self.lineBtnInfo, self.lineBtnPosTb[i], "narrow_lineInfoBg.png", {layerNum=self.layerNum, touchNum=5, callFun=clickHandler, tag=10+i, anchorCcp=ccp(0.5,0.5), childNum=1})
        end

        local lineId = narrowBattleVoApi:getCurLineId()
        local selectPos = ccp(-9999,-9999)
        if lineId and self.lineBtnTb[lineId] then
            selectPos = ccp(G_getPx(self.lineBtnTb[lineId]),G_getPy(self.lineBtnTb[lineId]))
        end

        self.lineInBorderSp = G_addSp(self.lineBtnInfo, ccp(selectPos.x,selectPos.y), "narrow_lineInfoSelect.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
        self.lineFocusSp = G_addSp(self.lineBtnInfo, ccp(selectPos.x+60,selectPos.y+70), "narrow_focus.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=5})

        for k, v in pairs(self.lineBtnTb) do
            
            G_addSp(v, ccp(31,189), "narrow_lineFlag"..k..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
            G_addWrapLb(v, ccp(G_getW(v)/2,190), getlocal("narrowBattle_line"..k), G_getLS(22,18), 80, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center", lbTypeV="center"})

            local lb1 = G_addWrapLb(v, ccp(G_getW(v)/2,160), getlocal("serverwarteam_member_num"), G_getLS(22,18), 150, {anchorCcp=ccp(0.5,1), childNum=2, lbType="center", lbTypeV="top", tag=21})

            local cur,max = narrowBattleVoApi:getLineMemerNum(k)
            local lb2 = G_addWrapLb(v, ccp(G_getPx(lb1),G_getPy(lb1)-G_getH(lb1)-5), getlocal("ac_redbagback_lb3",{cur,max}), G_getLS(22,18), 150, {anchorCcp=ccp(0.5,1), childNum=2, lbType="center", lbTypeV="top", tag=22})
            local lb3 = G_addWrapLb(v, ccp(G_getPx(lb1),G_getPy(lb2)-G_getH(lb2)-5), getlocal("narrowBattle_totalPower"), G_getLS(22,18), 150, {anchorCcp=ccp(0.5,1), childNum=2, lbType="center", lbTypeV="top", tag=23})
            local lb4 = G_addWrapLb(v, ccp(G_getPx(lb1),G_getPy(lb3)-G_getH(lb3)-5), FormatNumber(narrowBattleVoApi:getLineMemberTotalFight(k)), G_getLS(22,18), 150, {anchorCcp=ccp(0.5,1), childNum=2, lbType="center", lbTypeV="top", tag=24})
        end

        self.lineSelectSp = G_addOneEff(self.lineBtnInfo, ccp(-9999,-9999), 10, "narrow_lineSelectEff_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=true, scale = 2, childNum=6, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        self.lineSelectSp:setVisible(false)
    else
        local lineId = narrowBattleVoApi:getCurLineId()
        local selectPos = ccp(-9999,-9999)
        if lineId and self.lineBtnTb[lineId] then
            selectPos = ccp(G_getPx(self.lineBtnTb[lineId]),G_getPy(self.lineBtnTb[lineId]))
        end
        if G_isNull(self.lineInBorderSp) == false then
            self.lineInBorderSp:setPosition(selectPos.x,selectPos.y)
        end
        if G_isNull(self.lineFocusSp) == false then
            self.lineFocusSp:setPosition(selectPos.x+60,selectPos.y+70)
        end
        for i = 1, 3, 1 do
            local btnSp = self.lineBtnTb[i]
            local numLb = tolua.cast(btnSp:getChildByTag(22),"CCLabelTTF")
            if numLb then
                local cur,max = narrowBattleVoApi:getLineMemerNum(i)
                numLb:setString(getlocal("ac_redbagback_lb3",{cur,max}))
            end
            local powerLb = tolua.cast(btnSp:getChildByTag(24),"CCLabelTTF")
            if powerLb then
                powerLb:setString(FormatNumber(narrowBattleVoApi:getLineMemberTotalFight(i)))
            end
        end
    end
end

function narrowBattleLineInfoDialog:refreshLineBtnSelect(lineId)
    if G_isNull(self.lineBtnInfo) == true then
        do return end
    end
    if G_isNull(self.lineSelectSp) == false then
        local selectPos = ccp(-9999,-9999)
        if lineId and self.lineBtnTb[lineId] then
            selectPos = ccp(G_getPx(self.lineBtnTb[lineId]),G_getPy(self.lineBtnTb[lineId]))
            self.lineSelectSp:setVisible(true)
        else
            self.lineSelectSp:setVisible(false)
        end
        self.lineSelectSp:setPosition(selectPos.x,selectPos.y+6)
    end
end

function narrowBattleLineInfoDialog:initTableView()
end

function narrowBattleLineInfoDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
end