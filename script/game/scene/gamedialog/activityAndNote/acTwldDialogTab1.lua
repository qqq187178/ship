-- 活动 天外来敌 第1页 
acTwldDialogTab1={}

function acTwldDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acTwld/acTwldEffectImage1")

	return nc
end

function acTwldDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acTwldDialogTab1:initContent()
	
    G_addSp_noPlist(self.bgLayer, "public/acTwld/acTwld_bkg_1.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {
        nil,
        {acTwldVoApi:getCfg("exploreNeed")}, 
        {acTwldVoApi:getCfg("exploreTime"), acTwldVoApi:getCfg("duration")/3600}, 
        {acTwldVoApi:getCfg("exploreLimit")}, 
        nil,
        {acTwldVoApi:getCfg("rankLimit")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-195), 6, "ac_twld_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, strKeyTb=strKeyTb, childNum=5, labelCanScroll=true})

    local st1, et1 = acTwldVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-170), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)-G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = acTwldVoApi:getDisplayDate()
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_getPy(activeTimeLb) - G_getH(activeTimeLb) - 3), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=ccc3(236,218,98), isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            local function closeCb()
                self:initBtn()
            end
            acTwldVoApi:showTaskSD(self.layerNum+1, self, closeCb)
        elseif tag == 12 then
            acTwldVoApi:showRewardShowSD(self.layerNum+1, self)
        elseif tag == 13 then
            acTwldVoApi:showLogSD(self.layerNum+1, self)
        end
    end

    local taskBtnItem, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), nil, "adj_icon_task.png", "adj_icon_task.png", btnHandler, {useBtn6=true, touchNum=6, childNum=10, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11})
    taskBtnItem:setPosition(40, G_SH-325)
    self.taskBtnItem = taskBtnItem

    local rwdBtnItem = GetButtonItem6("adj_icon_rewardPreview.png",btnHandler)
    rwdBtnItem:setPosition(G_SW-G_getPx(taskBtnItem), G_getPy(taskBtnItem))
    btnMenu:addChild(rwdBtnItem)
    rwdBtnItem:setTag(12)

    local recordBtnItem = GetButtonItem6("adj_icon_record.png",btnHandler)
    recordBtnItem:setPosition(G_SW-G_getPx(taskBtnItem), G_getPy(taskBtnItem)-85)
    btnMenu:addChild(recordBtnItem)
    recordBtnItem:setTag(13)

    -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acTwldVoApi:getJumpFlag()
        local setValue
        if temp == nil or temp == "" or tonumber(temp) == 0 then
            setValue = 1
            showSp1:setVisible(false)
            showSp2:setVisible(true)
        else
            setValue = 0
            showSp1:setVisible(true)
            showSp2:setVisible(false)
        end
        acTwldVoApi:setJumpFlag(setValue)
    end
    local posY = G_is5x(340, 220)
    local touchBg = G_addSp(self.bgLayer, ccp(G_SW/2, posY), "newUI_label_blackBg.png", {touchNum=6, layerNum=self.layerNum, callFun=jumpTouch, anchorCcp=ccp(0.5, 0.5), childNum=3})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_select2.png", {noTouch=true,anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_select1.png", {noTouch=true,anchorCcp=ccp(0.46, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(22, 18), {anchorCcp=ccp(0,0.5), childNum=3, boldFlag=true})
    local jumpFlag = acTwldVoApi:getJumpFlag()
    showSp2:setVisible(tonumber(jumpFlag) == 1)

    self:initBossHp()
    self:initBossInfo()
    self:initBtn()
    self:initCore(true)
    self:initBoss()
end

function acTwldDialogTab1:initBoss()
    if self and self.parent and self.parent:checkCanRefresh() == true then
        if G_isNull(self.bossLayer) == true then

            self.bossLayer = CCLayer:create()
            self.bossLayer:setContentSize(CCSizeMake(G_SW, G_SH))
            self.bossLayer:setPosition(0, 0)
            self.bgLayer:addChild(self.bossLayer, 1)

            local bossSp = G_addSp(self.bossLayer, ccp(G_SW/2, G_SH-490), "acTwld_bossPic.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10, tag=11})

            local redLightSp = G_addSp(bossSp, ccp(378, 345), "acTwld_bossRedLight.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=101, opacity=255*0.25})

            self:showLightFadeAction(redLightSp)

            -- 浪花
            G_addSp(self.bossLayer, ccp(G_SW/2, G_SH-650), "acTwld_bossWater.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11, tag=12})

            -- 船
            G_addSp(self.bossLayer, ccp(G_SW/2, G_SH-810), "acTwld_bossShip.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=15})
        end
    end
end

function acTwldDialogTab1:playHandler(fireType, playCallBack, twldData)
    
    if G_isNull(self.bossLayer) == true then
        do return end
    end

    if self.parent == nil then
        do return end
    end

    self.parent:startForbidTouch()

    local function fireCallBack()
        if twldData.killflag == 1 then
            local function dieCallBack()
                self:playBossCreateAction()
                if playCallBack then
                    playCallBack()
                end
                self.parent:cancelForbidTouch()
            end
            self:playBossDieAction(dieCallBack)
            self:initBossHp(twldData.killflag == 1)
        else
            if playCallBack then
                playCallBack()
            end
            self.parent:cancelForbidTouch()
        end
    end
    self:playAttackAction(fireType, fireCallBack, twldData.totaldmg)
end

function acTwldDialogTab1:playAttackAction(fireType, cb, dmg)
    
    if G_isNull(self.bossLayer) == true then
        do return end
    end

    G_addOneEff(self.bossLayer, ccp(241, G_SH-810+120), 6, "acTwld_eff_fire"..fireType.."_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=20, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true, rotation=40})

    local bossSp = tolua.cast(self.bossLayer:getChildByTag(11), "CCSprite")
    if bossSp then
        G_addOneEff(bossSp, ccp(348, 467), 8, "acTwld_eff_hit_", {delay = 0.1, scale = 0.75, anchorCcp=ccp(0.5, 0.5), childNum=1, isblend=false, isOne=true, callBack=cb, delayTime1=0.39, opacity=0, fadeInTime=0.01})

        local bossDelay1 = CCDelayTime:create(0.4)
        local function loseHpActionHandler()
            if dmg and dmg > 0 then
                local dmgLb = G_addBMLb(self.bossLayer, ccp(G_SW/2+50,G_SH-490+50), string.format("-%d", dmg), G_LhljBattleDmgFontSrc, 32, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
                dmgLb:setOpacity(0)

                local dmgDelay = CCDelayTime:create(0.4)
                local dmgFadeIn = CCFadeIn:create(0.01)
                local dmgMove = CCMoveBy:create(1, ccp(0, 50))
                local removeFunc = CCCallFunc:create(function (...)
                    if G_isNull(dmgLb) == false then
                        dmgLb:removeFromParentAndCleanup(true)
                        dmgLb = nil
                    end
                end)
                dmgLb:runAction(G_getActionSequence({dmgDelay, dmgFadeIn, dmgMove, removeFunc}))
            end
        end
        local loseHpActionFunc1 = CCCallFunc:create(loseHpActionHandler)
        local bossMove1 = CCMoveTo:create(0.1, ccp(G_SW/2-5, G_SH-490+5))
        local bossMove2 = CCMoveTo:create(0.1, ccp(G_SW/2+5, G_SH-490-5))
        local bossMove3 = CCMoveTo:create(0.1, ccp(G_SW/2, G_SH-490))
        local bossSeq = G_getActionSequence({bossDelay1, loseHpActionFunc1, bossMove1, bossMove2, bossMove3})
        bossSp:runAction(bossSeq)
    end

    G_addOneEff(self.bossLayer, ccp(438, G_SH-810+180), 6, "acTwld_eff_fire"..fireType.."_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=20, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true, rotation=-40})

    if bossSp then
        G_addOneEff(bossSp, ccp(290, 310), 8, "acTwld_eff_hit_", {delay = 0.1, scale = 1, anchorCcp=ccp(0.5, 0.5), childNum=1, isblend=false, isOne=true, delayTime1=0.39, opacity=0, fadeInTime=0.01})
    end
end

function acTwldDialogTab1:showLightFadeAction(sp)
    if G_isNull(sp) == false then
        local fade1 = CCFadeTo:create(1, 255)
        local fade2 = CCFadeTo:create(1, 255*0.25)
        local seq = CCSequence:createWithTwoActions(fade1, fade2)
        sp:runAction(CCRepeatForever:create(seq))
    end
end

function acTwldDialogTab1:playBossCreateAction(cb)
    
    if G_isNull(self.bossLayer) == true then
        do return end
    end

    local bossSp = tolua.cast(self.bossLayer:getChildByTag(11), "CCSprite")
    if bossSp then
        bossSp:setVisible(true)
        bossSp:setOpacity(0)

        local redLightSp = tolua.cast(bossSp:getChildByTag(101), "CCSprite")
        if redLightSp then
            redLightSp:stopAllActions()
            redLightSp:setOpacity(0)
        end

        G_addOneEff(bossSp, ccp(G_getW(bossSp)/2, G_getH(bossSp)/2), 10, "acTwld_eff_create_", {delay = 0.1, scale = 2, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true})

        local acDelay1 = CCDelayTime:create(0.5)
        local acFade1 = CCFadeTo:create(0.5, 255)
        local function acHandler1()
            redLightSp:setOpacity(255*0.25)
            self:showLightFadeAction(redLightSp)
            if cb then
                cb()
            end
        end
        local acFunc1 = CCCallFunc:create(acHandler1)
        local seq1 = G_getActionSequence({acDelay1, acFade1, acFunc1})
        bossSp:runAction(seq1)

        local seaSp = tolua.cast(self.bossLayer:getChildByTag(12), "CCSprite")
        if seaSp then
            local acDelay2 = CCDelayTime:create(0.5)
            local acFade2 = CCFadeTo:create(0.5, 255)
            local seq2 = G_getActionSequence({acDelay2, acFade2})
            seaSp:runAction(seq2)
        end
    end
end

function acTwldDialogTab1:playBossDieAction(cb)
    
    if G_isNull(self.bossLayer) == true then
        do return end
    end
    
    local bossSp = tolua.cast(self.bossLayer:getChildByTag(11), "CCSprite")
    if bossSp then

        G_addOneEff(bossSp, ccp(175, 225), 10, "acTwld_eff_dizz", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true, opacity=0, fadeInTime=0.01})

        G_addOneEff(bossSp, ccp(297, 355), 10, "acTwld_eff_dizz", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true, opacity=0, fadeInTime=0.01,  delayTime1=0.4, scale=0.5, rotation=120})

        G_addOneEff(bossSp, ccp(400, 310), 10, "acTwld_eff_dizz", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}, isOne=true, opacity=0, fadeInTime=0.01, delayTime1=0.8, scale=0.5, rotation=120})

        local function dieEndHandler()
            if cb then
                cb()
            end
        end

        G_addOneEff(bossSp, ccp(320, 340), 10, "acTwld_eff_die_", {delay = 0.1, scale = 2, anchorCcp=ccp(0.5, 0.5), childNum=1, isblend=false, isOne=true, delayTime1=1.2, opacity=0, fadeInTime=0.01, callBack=dieEndHandler})

        local bossAcDelay1 = CCDelayTime:create(1.61)
        local bossAcFade1 = CCFadeTo:create(0.3, 0)
        local function bossHandler1()
            if G_isNull(bossSp) == false then
                bossSp:setVisible(false)
            end
        end
        local bossFunc1 = CCCallFunc:create(bossHandler1)
        local bossSeq = G_getActionSequence({bossAcDelay1, bossAcFade1, bossFunc1})
        bossSp:runAction(bossSeq)

        local redLightSp = tolua.cast(bossSp:getChildByTag(101), "CCSprite")
        if redLightSp then
            redLightSp:stopAllActions()
            local redLightAcDelay1 = CCDelayTime:create(1.61)
            local redLightAcFade1 = CCFadeTo:create(0.3, 0)
            local redLightSeq = G_getActionSequence({redLightAcDelay1, redLightAcFade1})
            redLightSp:runAction(redLightSeq)
        end

        local seaSp = tolua.cast(self.bossLayer:getChildByTag(12), "CCSprite")
        if seaSp then
            local acDelay2 = CCDelayTime:create(1.61)
            local acFade2 = CCFadeTo:create(0.3, 0)
            local seq2 = G_getActionSequence({acDelay2, acFade2})
            seaSp:runAction(seq2)
        end
    end
end

function acTwldDialogTab1:initBossHp(isDie)

    if G_isNull(self.bossHpLayer) == true then
        
        self.bossHpLayer = CCLayer:create()
        self.bossHpLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.bossHpLayer:setPosition(0, 0)
        self.bgLayer:addChild(self.bossHpLayer,11)

        local leftHp, maxHp = acTwldVoApi:getBossCurHp(), acTwldVoApi:getCfg("bossHP")

        local proPos = ccp(G_SW/2,G_SH-245)
        -- 进度条
        self.bossLifeBar = AddProgramTimer(self.bossHpLayer, proPos, 9, nil, nil, "acTwld_hpBar1.png", "acTwld_hpBar2.png", 10)
        self.bossLifeBar:setPercentage(leftHp/maxHp * 100)

        G_addSp(self.bossHpLayer, ccp(G_getPx(self.bossLifeBar)-G_getW(self.bossLifeBar)/2, G_getPy(self.bossLifeBar)), "acTwld_bossIcon.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})

        self.bossLifeLb = G_addLb(self.bossHpLayer, ccp(G_getPx(self.bossLifeBar), G_getPy(self.bossLifeBar)), getlocal("ac_redbagback_lb3", {leftHp, maxHp}), 20, {anchorCcp=ccp(0.5,0.5), childNum=11, bold=true})
    else
        if G_isNull(self.bossLifeBar) == false then
            local leftHp, maxHp = acTwldVoApi:getBossCurHp(), acTwldVoApi:getCfg("bossHP")
            if isDie == true then
                leftHp = 0
            end
            self.bossLifeBar:setPercentage(leftHp/maxHp * 100)

            if G_isNull(self.bossLifeLb) == false then
                self.bossLifeLb:setString(getlocal("ac_redbagback_lb3", {leftHp, maxHp}))
            end
        end
    end
end

function acTwldDialogTab1:initBossInfo()
    if self and self.parent and self.parent:checkCanRefresh() == true then

        if G_isNull(self.bossInfoLayer) == false then
            self.bossInfoLayer:removeFromParentAndCleanup(true)
            self.bossInfoLayer = nil
        end
    
        self.bossInfoLayer = CCLayer:create()
        self.bossInfoLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.bossInfoLayer:setPosition(0, 0)
        self.bgLayer:addChild(self.bossInfoLayer, 10)

        local bgPosY, fontWidth = G_is5x(300,195), 140

        local curDmgBgSp = G_addSp(self.bossInfoLayer, ccp(G_SW/2-20, bgPosY), "acTwld_dmgBg1.png", {noTouch=true, anchorCcp=ccp(1,1), childNum=10})

        local fontLb1 = G_addWrapLb(curDmgBgSp, ccp(10, G_getH(curDmgBgSp)/2), getlocal("ac_twld_curDmg"), G_getLS(20, 16), fontWidth, {anchorCcp=ccp(0,0.5), childNum=1, isBold=true})

        G_addWrapLb(curDmgBgSp, ccp(G_getPx(fontLb1)+G_getW(fontLb1), G_getH(curDmgBgSp)/2), FormatNumber(acTwldVoApi:getCurDmgValue()), G_getLS(24, 20), 100, {anchorCcp=ccp(0,0.5), childNum=1, fColor=ccc3(244,52,54), isBold=true})

        local coreNumBgSp = G_addSp(self.bossInfoLayer, ccp(G_SW/2+20, bgPosY), "acTwld_dmgBg2.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=10})

        local fontLb2 = G_addWrapLb(coreNumBgSp, ccp(10, G_getH(curDmgBgSp)/2), getlocal("ac_twld_coreNum"), G_getLS(20, 16), fontWidth, {anchorCcp=ccp(0,0.5), childNum=1, isBold=true})

        G_addWrapLb(coreNumBgSp, ccp(G_getPx(fontLb2)+G_getW(fontLb2), G_getH(curDmgBgSp)/2), FormatNumber(acTwldVoApi:getCoreNumValue()), G_getLS(24, 20), 120, {anchorCcp=ccp(0,0.5), childNum=1, fColor=ccc3(236,218,98), isBold=true})

        local totalDmgBgSp = G_addSp(self.bossInfoLayer, ccp(G_SW/2, bgPosY-50), "acTwld_dmgBg3.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=10})

        local fontLb3 = G_addWrapLb(totalDmgBgSp, ccp(G_getW(totalDmgBgSp)/2, G_getH(totalDmgBgSp)/2), getlocal("ac_twld_totalDmg"), G_getLS(20, 16), G_getW(totalDmgBgSp)/2, {lbType="right", lbTypeV="center", anchorCcp=ccp(1,0.5), childNum=1, isBold=true})

        G_addWrapLb(totalDmgBgSp, ccp(G_getPx(fontLb3), G_getH(totalDmgBgSp)/2), FormatNumber(acTwldVoApi:getTotalDmgValue()), G_getLS(24, 20), G_getW(totalDmgBgSp)/2, {anchorCcp=ccp(0,0.5), childNum=1, fColor=ccc3(244,52,54), isBold=true})

    end
end

function acTwldDialogTab1:initBtn()
    if self and self.parent and self.parent:checkCanRefresh() == true then

        if G_isNull(self.btnLayer) == false then
            self.btnLayer:removeFromParentAndCleanup(true)
            self.btnLayer = nil
        end

        self.btnLayer = CCLayer:create()
        self.btnLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.btnLayer:setPosition(0, 0)
        self.bgLayer:addChild(self.btnLayer, 10)

        local btnPosY = G_is5x(120,50)

        -- 单抽
        local costItem1 = acTwldVoApi:getPropItemByCfgKey("drawProp")
        -- 十连抽
        local costItem2 = acTwldVoApi:getPropItemByCfgKey("tDrawProp")

        local function btnHandler(tag)
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if acTwldVoApi:checkIsDisplayStatus() == true then
                G_showTipsDialog(getlocal("backstage1986"))
                do return end
            end
            
            local lotteryNum = tag == 11 and 1 or 10
            local costItem = tag == 11 and costItem1 or costItem2
            if costItem and costItem.num > acTwldVoApi:getPropNum(costItem.key) then
                G_showTipsDialog(getlocal("backstage30055"))
                do return end
            end

            local function rCallBack(twldData)
                self:initBtn()
                local function playCallBack()
                    self:initBossHp()
                    self:initBossInfo()
                    self:initCore()
                end
                local jumpFlag = acTwldVoApi:getJumpFlag()
                if tonumber(jumpFlag) == 1 then
                    playCallBack()
                else
                    self:playHandler(tag-10, playCallBack, twldData)
                end
            end
            acTwldVoApi:requestAttack(rCallBack, lotteryNum)
        end

        -- 转1次
        local btnItem1, btnMenu, btnLb1 = G_addBtn(self.btnLayer, self.layerNum, ccp(0, 0), getlocal("ac_twld_btnLottery",{1}), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11})
        btnItem1:setPosition(G_SW/2-110, btnPosY)

        if costItem1 then

            local hasNum = acTwldVoApi:getPropNum(costItem1.key)
            local needNum = costItem1.num

            local iconSp = G_addItem(btnItem1, self.layerNum, ccp(G_getW(btnItem1)/2-15,G_getH(btnItem1)+20), 40, costItem1, {anchorCcp=ccp(1,0.5),touchNum=5,isShowNum=false, isNoBg=true})

            local numLb = G_addLb(btnItem1, ccp(G_getPx(iconSp), G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, boldFlag=true})

            if hasNum >= needNum then
                numLb:setColor(G_ColorEquipGreen)
            else
                numLb:setColor(G_ColorRedFlower)
            end

            local function showGetWay()
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if acTwldVoApi:checkIsDisplayStatus() == true then
                    G_showTipsDialog(getlocal("backstage1986"))
                    do return end
                end

                local function buyCallBack()
                    G_showTipsDialog(getlocal("ac_hhjj_lb14"))
                    self:initBtn()
                end
                acTwldVoApi:showBuyPropSD(self.layerNum+1, buyCallBack)
            end
            G_addSp(btnItem1, ccp(G_getPx(numLb)+G_getW(numLb)+5, G_getPy(numLb)), "newUI_plusBtn.png", {layerNum=self.layerNum, touchNum=6, callFun=showGetWay, anchorCcp=ccp(0,0.5), childNum=1})
        end

        -- 转10次
        local btnItem2, btnLb2 = GetButtonItem6("newUI_btn4.png",btnHandler,getlocal("ac_twld_btnLottery",{10}),G_getLS(20,16),37)
        btnItem2:setPosition(G_SW/2+110, G_getPy(btnItem1))
        btnMenu:addChild(btnItem2)
        btnItem2:setTag(12)

        if costItem2 then

            local hasNum = acTwldVoApi:getPropNum(costItem2.key)
            local needNum = costItem2.num

            local iconSp = G_addItem(btnItem2, self.layerNum, ccp(G_getW(btnItem2)/2-15,G_getH(btnItem2)+20), 40, costItem2, {anchorCcp=ccp(1,0.5),touchNum=5,isShowNum=false, isNoBg=true})

            local numLb = G_addLb(btnItem2, ccp(G_getPx(iconSp), G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, boldFlag=true})

            if hasNum >= needNum then
                numLb:setColor(G_ColorEquipGreen)
            else
                numLb:setColor(G_ColorRedFlower)
            end

            local function showGetWay()
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if acTwldVoApi:checkIsDisplayStatus() == true then
                    G_showTipsDialog(getlocal("backstage1986"))
                    do return end
                end

                local function buyCallBack()
                    G_showTipsDialog(getlocal("ac_hhjj_lb14"))
                    self:initBtn()
                end
                acTwldVoApi:showBuyPropSD(self.layerNum+1, buyCallBack)
            end
            G_addSp(btnItem2, ccp(G_getPx(numLb)+G_getW(numLb)+5, G_getPy(numLb)), "newUI_plusBtn.png", {layerNum=self.layerNum, touchNum=6, callFun=showGetWay, anchorCcp=ccp(0,0.5), childNum=1})
        end
    end
end

function acTwldDialogTab1:initCore(forceRefresh)
    if self and self.parent and self.parent:checkCanRefresh() == true then

        local oldCoreList = self.coreList

        if G_isNull(self.coreLayer) == false then
            self.coreLayer:removeFromParentAndCleanup(true)
            self.coreLayer = nil
        end

        self.coreLayer = CCLayer:create()
        self.coreLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.coreLayer:setPosition(0, 0)
        self.bgLayer:addChild(self.coreLayer, 10)

        self.coreList = acTwldVoApi:getCoreList()
        
        if forceRefresh ~= true and (self.coreList == nil or #self.coreList <= 0) and oldCoreList and #oldCoreList > 0 then
            local tempList = {}
            for i = 1, #oldCoreList, 1 do
                local cellData = oldCoreList[i]
                if cellData and cellData.et and cellData.et > base.serverTime then
                    table.insert(tempList, cellData)
                end
            end
            if #tempList > 0 then
                self.coreList = tempList
            end
        end
        if self.coreList and #self.coreList > 0 then
            
            local posTb = {ccp(80,G_SH-585), ccp(370,G_SH-650), ccp(570,G_SH-600)}
            
            local function clickHandler(p1,p2,tag)
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                
                if (acTwldVoApi:getCfg("exploreLimit") - acTwldVoApi:getExploreNum()) <= 0 then
                    G_showTipsDialog(getlocal("ac_twld_corePrompt1"))
                    do return end
                end

                local coreIdx = tag-100000
                if self.coreList then
                    local cellData = self.coreList[coreIdx]
                    if cellData then
                        if cellData.et and cellData.et <= base.serverTime then
                            G_showTipsDialog(getlocal("backstage40203"))
                            do return end
                        end
                        local function rCallBack(rlog)
                            local coreData = {}
                            coreData.endTime = cellData.et
                            coreData.logList = rlog
                            acTwldVoApi:showCoreRwdSD(self.layerNum+1,self,coreData)
                            self:initCore(true)
                        end
                        acTwldVoApi:requestCoreReward(rCallBack,cellData.rid)
                    end
                end
            end

            for i = 1, 3, 1 do
                local cellData = self.coreList[i]
                if cellData then
                    
                    local coreSp = G_addTouchSprite(self.coreLayer, posTb[i], "acTwld_coreIcon.png", {layerNum=self.layerNum, touchNum=6, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=5, tag=100000+i})

                    local timeBgSp = G_addSp(coreSp, ccp(G_getW(coreSp)/2, 10), "acTwld_coreTimeBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

                    local leftTime = cellData.et - base.serverTime
                    G_addLb(coreSp, ccp(G_getPx(timeBgSp), G_getPy(timeBgSp)), GetTimeStrForFleetSlot(leftTime), 20, {anchorCcp=ccp(0.5,0.5), childNum=2, isBold=true, tag=37})

                    local acDelay1 = CCDelayTime:create(math.random(1,8)*0.1)
                    local function acHandler1()
                        if G_isNull(coreSp) == false then
                            local acMove1 = CCMoveTo:create(1, ccp(posTb[i].x, posTb[i].y+math.random(3,5)))
                            local acMove2 = CCMoveTo:create(1, ccp(posTb[i].x, posTb[i].y-math.random(3,5)))
                            local acSeq =CCSequence:createWithTwoActions(acMove1, acMove2)
                            coreSp:runAction(CCRepeatForever:create(acSeq))
                        end
                    end
                    local acFunc1 = CCCallFunc:create(acHandler1)
                    coreSp:runAction(CCSequence:createWithTwoActions(acDelay1, acFunc1))
                end
            end

        end
    end
end

function acTwldDialogTab1:tick()
    if self and self.parent and self.parent:checkCanRefresh() == true then
        if G_isNull(self.taskBtnItem) == false then
            if acTwldVoApi:checkBoxHasCanReward() == true or acTwldVoApi:checkTaskCanReward() == true then
                G_addRedPointSp(self.taskBtnItem, ccp(45, 48))
            else
                G_removeRedPointSp(self.taskBtnItem)
            end
        end

        if G_isNull(self.coreLayer) == false and self.coreList then
            local removeFlag = false
            for i = 1, 3, 1 do
                local coreSp = tolua.cast(self.coreLayer:getChildByTag(100000+i), "CCSprite")
                if coreSp then
                    local cellData = self.coreList[i]
                    if cellData then
                        local leftTime = cellData.et - base.serverTime
                        if leftTime > 0 then
                            local leftTimeLb = tolua.cast(coreSp:getChildByTag(37), "CCLabelTTF")
                            if leftTimeLb then
                                leftTimeLb:setString(GetTimeStrForFleetSlot(leftTime))
                            end
                        else
                            removeFlag = true
                            coreSp:removeFromParentAndCleanup(true)
                        end
                    end
                end
            end
            if removeFlag == true then
                self.coreList = nil
            end
        end
    end
end

function acTwldDialogTab1:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acTwld/acTwld_bkg_1.jpg")
    G_rp("public/acTwld/acTwldEffectImage1")
end
