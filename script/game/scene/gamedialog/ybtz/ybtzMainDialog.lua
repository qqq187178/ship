-- 佣兵挑战 主界面
ybtzMainDialog=commonDialog:new()

function ybtzMainDialog:new(callBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self
    nc.selectGrade = ybtzVoApi:getUnlockGrade()
    nc.closeCallBack = callBack

    G_ap("public/ybtz/ybtzImages")
    G_ap("public/ybtz/ybtzEff")

    return nc
end

function ybtzMainDialog:dispose()
    G_rp("public/ybtz/ybtzImages")
    G_rp("public/ybtz/ybtzEff")
    G_rj("public/ybtz/ybtz_mainBg1.jpg")
    G_rj("public/ybtz/ybtz_mainBg2.png")
    G_rj("public/ybtz/ybtz_decoBot.png")
    if self.closeCallBack then
        self.closeCallBack()
    end

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function ybtzMainDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local showBanner = G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_mainBg1.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})

    -- banner
    self.bannerSp = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(showBanner), G_getH(showBanner)), {anchorCcp=ccp(0.5, 1), childNum=5, opacity=0})
    G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_mainBg2.png", ccp(G_SW*0.5, self.bannerSp:getPositionY()-G_getH(self.bannerSp)), {anchorCcp=ccp(0.5, 1), childNum=0})
    G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_decoBot.png", ccp(G_SW*0.5, 0), {anchorCcp=ccp(0.5, 0), childNum=1})
    -- banner特效
    local glowSp = G_addOneEff(self.bgLayer, ccp(G_SW/2, G_SH-388), 9, "ybtz_eff_glow", {childNum=1,startIdx=0,anchorCcp=ccp(0.5, 0.5), scale=2.0, isblend=false})
    local fireSp = G_addOneEff(self.bgLayer, ccp(591, G_SH-283), 9, "ybtz_eff_pFire", {childNum=1,startIdx=0,anchorCcp=ccp(0.5, 0.5)})
    local bulletShowCfg = {
        {0, 0.8, ccp(130, G_SH-215), -40},
        {0.6, 0.6, ccp(80, G_SH-180), -40},
        {1.2, 1, ccp(250, G_SH-245), -40},
    }
    for k, v in pairs(bulletShowCfg) do
        local bulletSp = G_addSp(self.bgLayer, v[3], "ybtz_eff_pBullet12.png", {anchorCcp=ccp(0.5, 0.5),childNum=2, scale=v[2]})
        bulletSp:setRotation(v[4])
        bulletSp:setVisible(false)
        local actionSeq = G_getImageSequenceAnimate("ybtz_eff_pBullet", 12, 19, 0.1)
        local function showSp()
            bulletSp:setVisible(true)
        end
        local function hideSp()
            bulletSp:setVisible(false)
        end
        bulletSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(v[1]), CCCallFunc:create(showSp), actionSeq, CCCallFunc:create(hideSp), CCDelayTime:create(2-v[1]-0.8)})))
    end
    -- 标题
    local titleBg = G_addSp(self.bannerSp, ccp(0, G_getH(self.bannerSp)-98), "ybtz_mainTitleBg.png", {anchorCcp=ccp(0, 0.5),childNum=2})
    local titlePos = ccp(190, G_getH(titleBg)/2)
    local titleLb = G_addWrapLb(titleBg, titlePos, getlocal("ybtz_lb_mainTitle"), G_getLS(34,20), 380, {anchorCcp=ccp(0.5, 0.5),bold=true, lbType="center", fColor=ccc3(253, 243, 229), childNum = 2})
    local titleLb1 = G_addWrapLb(titleBg, ccp(titlePos.x+2, titlePos.y-2), getlocal("ybtz_lb_mainTitle"), G_getLS(34,20), 380, {anchorCcp=ccp(0.5, 0.5),bold=true, lbType="center", fColor=ccc3(52, 46, 41), childNum = 1})
    titleLb:setRotationX(15)
    titleLb1:setRotationX(15)
    -- 时间
    local sy=G_SH-100
    local fontSize = G_getLS(20, 18)
    local timeStr1 = ybtzVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 2})
    -- i
    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
            getlocal("ybtz_info1"),
            getlocal("ybtz_info2"),
            getlocal("ybtz_info3"),
            getlocal("ybtz_info4"),
            getlocal("ybtz_info5"),
            getlocal("ybtz_info6"),
            getlocal("ybtz_info7"),
            getlocal("ybtz_info8"),
            getlocal("ybtz_info9"),
            getlocal("ybtz_info10"),
            getlocal("ybtz_info11", {FormatNumber(ybtzVoApi:getBCfg(1).min)}),
            getlocal("ybtz_info12"),
            getlocal("ybtz_info13"),
        }
        -- tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
        ybtzVoApi:showIntroduction(self.layerNum+1, strTb, "ybtz", getlocal("ladder_help_subtitle_1_2"))
    end
    local btnX = G_getW(self.bannerSp)-G_getLS(45, 100)
    local btnY = 65
    local btn_introduce = G_addBtn(self.bannerSp, self.layerNum, ccp(btnX, btnY), "", "ybtz_btnI.png", "ybtz_btnI.png", showInfoHandler, {anchorCcp=ccp(0.5, 0.5), scale=1, touchNum=6, fsize=G_getLS(20, 18), childNum=1})
    local btnLb = G_addLb(self.bannerSp, ccp(btnX, btnY-G_getH(btn_introduce)/2+15), getlocal("activity_des_title"), G_getLS(20,16), {anchorCcp=ccp(0.5, 1), childNum=2})

    self:initTop()
    self:initBottom()
end

function ybtzMainDialog:initTop()
    local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()


    -- 下点兵力值恢复时间
    local timeStr = ""
    if energyNum < maxEnergyNum then
        timeStr = getlocal("armyGather_powerCd", {GetTimeStrWithMinUnit(nextRecoverTime), 1})
    end
    self.energyTimeLb = G_addWrapLb(self.bannerSp, ccp(20, 17), timeStr, G_getLS(20, 16), 400, {anchorCcp=ccp(0, 0.5),lbType="left",childNum=2})


    local iconY = self.energyTimeLb:getPositionY()+G_getH(self.energyTimeLb)+20
    local iconNumBg = G_addSp(self.bannerSp, ccp(130, iconY), "item_numBg.png", {anchorCcp=ccp(1, 0.5),childNum=2})
    -- 体力值
    local iconSize = 40
    local energyProp = ybtzVoApi:getEnergyPInfo()
    local energyIcon = G_addItem(self.bannerSp,self.layerNum,ccp(5, iconY),iconSize,energyProp,{isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=3})
    self.energyLb = G_addLb(self.bannerSp, ccp(energyIcon:getPositionX()+iconSize, iconY), getlocal("ac_redbagback_lb3", {energyNum, ybtzVoApi:getCfg("str")}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3})

    if energyNum <= 0 then
        self.energyLb:setColor(G_ColorRed)
    elseif energyNum >= maxEnergyNum then
        self.energyLb:setColor(G_ColorGreenNew)
    end

    -- 加号（购买兵力值）
    local function addFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        if energyNum >= maxEnergyNum then
            G_showTipsDialog(getlocal("ybtz_tips_energyMax"))
            do return end
        end

        local gemCost = ybtzVoApi:getBuyEnergyCost()
        local function reqCallback()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:tick() -- 刷新兵力值展示
            end
        end
        local function onConfirm()
            ybtzVoApi:buyEnergy(reqCallback, gemCost)
        end
        local tipStr = getlocal("ybtz_tips_energyBuy", {gemCost, ybtzVoApi:getCfg("buy")})
        G_checkGem(gemCost,tipStr,self.layerNum+1,onConfirm)
    end
    local addBtn, addMenu = G_addBtn(self.bannerSp, self.layerNum, ccp(iconNumBg:getPositionX()-2, iconY), "", "newUI_plus1.png", "newUI_plus1.png", addFunc, {anchorCcp=ccp(0, 0.5), scale=0.5, touchNum=4})
    self.addMenu = addMenu
end

function ybtzMainDialog:initBottom()
    -- 挑战按钮
    local challengeBtnY = G_is5x(180, 35)
    local function challenge()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function showDialog()
            ybtzVoApi:showChallengeDialog(self.selectGrade, self.layerNum+1)
            self:close()
        end
        -- 选择难度
        local curSelectGrade = ybtzVoApi:getSelectGrade()
        if curSelectGrade == nil or curSelectGrade == 0 then
            local function onConfirm()
                ybtzVoApi:selectMonsterGrade(self.selectGrade, showDialog)
            end
            local gradeName = ybtzVoApi:getMGradeName(self.selectGrade)
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("ybtz_tips_selConfirm", {gradeName}),nil,self.layerNum+1)
        else
            showDialog()
        end
    end
    local btnC = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2, challengeBtnY), getlocal("ybtz_lb_challenge"), "ybtz_btnC.png", "ybtz_btnC.png", challenge, {anchorCcp=ccp(0.5, 0.5), fsize=G_getLS(24, 20), touchNum=4, lbTag=111})
    local btnLb = tolua.cast(btnC:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(0, 0, 0))
    end
    local recommendP = ybtzVoApi:getRecommendPower(self.selectGrade)
    self.powerLb = G_addLb(self.bgLayer, ccp(G_SW/2, challengeBtnY+40), getlocal("alienTower_proposePower", {FormatNumber(recommendP)}), G_getLS(20,16), {anchorCcp=ccp(0.5,0), childNum=4, fColor=ccc3(227, 139, 105)})
    -- 难度切换TV
    local tvX = 27
    local tvY = challengeBtnY + 100
    local tvH = 255
    self.cellHeight = tvH
    self.tvW = G_SW-(tvX*2)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(tvX,tvY))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.tv,4)

end

function ybtzMainDialog:eventHandler(handler,fn,idx,cel)
    local strSize = G_getLS(22,20)
    local cellWidth = 190

    if fn=="numberOfCellsInTableView" then
        local mCfgTb = ybtzVoApi:getMCfg()
        return #mCfgTb
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function selectGrade(a, b, tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local isUnlock = ybtzVoApi:checkMGradeUnlock(tag)
            if isUnlock == false then
                G_showTipsDialog(getlocal("ybtz_tips_monsterLock"))
            else
                self.selectGrade = tag

                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)

                local recommendP = ybtzVoApi:getRecommendPower(tag)
                self.powerLb:setString(getlocal("alienTower_proposePower", {FormatNumber(recommendP)}))
            end
        end

        local gradeIdx = idx+1
        local iconStr = "ybtz_mGrade"..gradeIdx..".png"
        local bgSp = G_addSp(cell, ccp(0, self.cellHeight/2), iconStr,{anchorCcp=ccp(0, 0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=selectGrade, tag=gradeIdx})

        -- 难度级别
        local nameStr = ybtzVoApi:getMGradeName(gradeIdx)
        G_addWrapLb(bgSp, ccp(G_getW(bgSp)*0.5, 35), nameStr, G_getLS(22, 20), G_getW(bgSp)-10, {anchorCcp=ccp(0.5, 0.5),lbType="center",childNum=1})
        -- 解锁状态
        local isUnlock = ybtzVoApi:checkMGradeUnlock(gradeIdx)
        if isUnlock == false then
            local maskSp = G_addScale9Sp(bgSp, getCenterPoint(bgSp), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(bgSp)-30, G_getH(bgSp)-30), {anchorCcp=ccp(0.5, 0.5), childNum=4, opacity=180})
            G_addSp(maskSp, getCenterPoint(maskSp), "ybtz_lock.png",{anchorCcp=ccp(0.5, 0.5), childNum=1})
        end

        -- 奖励预览按钮
        local function showR(tag, obj)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local rCfg = ybtzVoApi:getCfg("show"..tag)
            local ptb = {}
            ptb.okBtnStr = getlocal("confirm")
            ptb.okFunc = function () end
            ptb.showProNum = true
            G_showReward5(self.layerNum+1, CCSizeMake(540, 532),nil,rCfg,getlocal("ac_jjhd_award"), 4, ptb)
        end
        G_addBtn(bgSp, self.layerNum, ccp(G_getW(bgSp)-37, G_getH(bgSp)-40), "", "ybtz_btnR.png", "ybtz_btnR.png", showR, {anchorCcp=ccp(0.5, 0.5), touchNum=4, tag=gradeIdx})
        -- 选中框
        if self.selectGrade == gradeIdx then
            G_addSp(bgSp, getCenterPoint(bgSp), "ybtz_selectFrame.png",{anchorCcp=ccp(0.5, 0.5), childNum=5, noTouch=true})
        end
        -- 全部通关的标识
        local maxGrade = ybtzVoApi:getMaxGrade()
        local maxLv = ybtzVoApi:getMaxLv()
        local maxGradeCfg = ybtzVoApi:getMCfg(maxGrade)
        if maxGrade > gradeIdx or (gradeIdx == maxGrade and maxLv == #maxGradeCfg) then
            G_addSp(bgSp, ccp(G_getW(bgSp)-20, 20), "ybtz_gou.png",{anchorCcp=ccp(1, 0), childNum=4, noTouch=true})
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function ybtzMainDialog:tick()
    if ybtzVoApi:isOpen()==false then
        self:close()
        do return end
    end

    if self.energyTimeLb then
        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        self.energyLb:setString(getlocal("ac_redbagback_lb3", {energyNum, ybtzVoApi:getCfg("str")}))
        if energyNum <= 0 then
            self.energyLb:setColor(G_ColorRed)
        elseif energyNum >= maxEnergyNum then
            self.energyLb:setColor(G_ColorGreenNew)
        end
        -- 下点兵力值恢复时间
        local timeStr = ""
        if energyNum < maxEnergyNum then
            timeStr = getlocal("armyGather_powerCd", {GetTimeStrWithMinUnit(nextRecoverTime), 1})
        end

        self.energyTimeLb:setString(timeStr)
    end

end

function ybtzMainDialog:update()
    
end