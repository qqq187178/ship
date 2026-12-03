-- 佣兵挑战 军团挑战页签
ybtzChallengeTab2=commonDialog:new()

function ybtzChallengeTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self


    return nc
end

function ybtzChallengeTab2:dispose()
    G_rj("public/acJyxz/ac_jyxz_tab1Bg.jpg")
    if self.resetListener then
        eventDispatcher:removeEventListener("ybtz.refresh.callBoss",self.resetListener)
        self.resetListener = nil
    end

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function ybtzChallengeTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.selectIdx=ybtzVoApi:getLastBossIdx()
    self.barY = G_SH-530

    self:initTableView()

    local function onCallBoss(event,data)
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if(selfAlliance==nil)then
            do return end
        end

        if data.callUid and G_checkIsSameString(data.callUid, playerVoApi:getUid()) == true then
            do return end
        end

        if data and data.ybtzBossData then
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) then
                ybtzVoApi:formatAData(data.ybtzBossData)
                self:refreshBoss()
            end
        end
    end
    self.resetListener = onCallBoss
    eventDispatcher:addEventListener("ybtz.refresh.callBoss",self.resetListener)

    return self.bgLayer
end

function ybtzChallengeTab2:initTableView()
    -- 背景图
    local banner = G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_mainBg3.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    local botBg = G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_mainBg4.png", ccp(G_SW*0.5, banner:getPositionY()-G_getH(banner)), {anchorCcp=ccp(0.5, 1), childNum=0})
    self.attackBtnY = G_is5x(205, 35)

    -- banner特效
    local glowSp = G_addOneEff(self.bgLayer, ccp(G_SW/2, G_SH-388), 9, "ybtz_eff_glow", {childNum=1,startIdx=0,anchorCcp=ccp(0.5, 0.5), scale=2.0, isblend=false})
    local lightningShowCfg = {
        {0, {0, 3}, ccp(320, G_SH-388), -40},
        {1, {10, 14}, ccp(320, G_SH-388), -40},
    }
    for k, v in pairs(lightningShowCfg) do
        local lightningSp = G_addSp(self.bgLayer, v[3], "ybtz_eff_aLightning"..k.."_"..v[2][1]..".png", {anchorCcp=ccp(0.5, 0.5),childNum=1})
        G_setBlendFunc(lightningSp, GL_SRC_ALPHA, GL_ONE)
        lightningSp:setVisible(false)

        local actionSeq = G_getImageSequenceAnimate("ybtz_eff_aLightning"..k.."_", v[2][1], v[2][2], 0.1)
        local function showSp()
            lightningSp:setVisible(true)
        end
        local function hideSp()
            lightningSp:setVisible(false)
        end
        lightningSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(v[1]), CCCallFunc:create(showSp), actionSeq, CCCallFunc:create(hideSp), CCDelayTime:create(2-v[1]-0.1*(v[2][2]-v[2][1]+1))})))
    end
    -- 体力
    self:initTop()

    -- boss展示信息
    self:refreshBoss()

    -- boss列表
    self:initBossList()

end

-- boss列表
function ybtzChallengeTab2:initBossList()
    -- 难度切换TV
    local tvX = 19
    local tvY = self.attackBtnY + 50
    local tvH = 130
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

function ybtzChallengeTab2:refreshBoss()
    if self.showNode and G_isNull(self.showNode) == false then
        self.showNode:removeFromParentAndCleanup(true)
        self.showNode = nil
    end
    self.showNode = CCNode:create()
    self.showNode:setPosition(ccp(0, 0))
    self.showNode:setAnchorPoint(ccp(0, 0))
    self.showNode:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(self.showNode, 3)

    local bInfo=ybtzVoApi:getBossInfo() -- 军团boss信息

    -- 进攻 || 召唤
    local btnLb
    local function challenge()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if ybtzVoApi:isRewardTime(true) == true then
            do return end
        end

        local status = ybtzVoApi:getBossState(self.selectIdx)  -- 0 未解锁 1 未召唤 2 还没消失 3 消失
        if status == 1 then
            local selfAlliance = allianceVoApi:getSelfAlliance()
            local aRole
            if selfAlliance ~= nil then
                aRole = tonumber(selfAlliance.role)
            end
            if not (aRole == 1 or aRole == 2) then
                G_showTipsDialog(getlocal("ac_ylbd_tips_noPri"))
                do return end
            end

            local function openCallback()
                G_showTipsDialog(getlocal("yblz_tips_callBossSuccess"))
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) then
                    self:refreshBoss()
                end
            end
            ybtzVoApi:callBoss(self.selectIdx, openCallback)
        elseif status == 0 then -- 没解锁
            G_showTipsDialog(getlocal("ybtz_tips_bossLock"))
        elseif status == 3 then -- 消失了
            G_showTipsDialog(getlocal("task_tab3_fb_lab7"))
        else -- 前往攻打
            if ybtzVoApi:isRewardTime(true) == true then
                do return end
            end
            if bInfo.mapPosTb then
                local bPosX, bPosY = self:getFocusPos()
                if mainUI:changeToWorld()==true and bPosX and bPosY then
                    worldScene:focus(bPosX, bPosY)
                end
            end

            G_closeAllCommonDialog()
        end

    end
    local bStatus = ybtzVoApi:getBossState(self.selectIdx)  -- 0 未解锁 1 未召唤 2 还没消失 3 消失

    local btnStr = getlocal("acYlc_lb6")
    if bStatus == 2 then
        btnStr = getlocal("activity_heartOfIron_goto")
    elseif bStatus == 3 then
        btnStr = getlocal("task_tab3_fb_lab7")
    end
    local funBtn = G_addBtn(self.showNode, self.layerNum, ccp(G_SW/2, self.attackBtnY), btnStr, "ybtz_btnC.png", "ybtz_btnC.png", challenge, {anchorCcp=ccp(0.5, 0.5), fsize=G_getLS(24, 20), touchNum=4, lbTag=111})
    local btnLb = tolua.cast(funBtn:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(0, 0, 0))
    end

    -- boss奖励
    local bCfg = ybtzVoApi:getBCfg(self.selectIdx)
    local poolCfg = ybtzVoApi:getCfg("b"..self.selectIdx)
    local multiple = bCfg.num[k] or 1 -- 奖励数量倍数
    local rTb = FormatItem(poolCfg, nil, true, multiple)

    local rBg = G_addSp(self.showNode, ccp(G_SW/2, G_SH-585), "ybtz_rTitle.png", {anchorCcp=ccp(0.5, 1),childNum=2})
    local titleLb = G_addWrapLb(rBg, ccp(G_getW(rBg)/2, G_getH(rBg)-23), getlocal("ybtz_lb_rTitle2"), G_getLS(20, 16), G_getW(rBg) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 2})
    local itemNum = #rTb
    local iconSpaceX = 15
    local iconW = 80
    local cellH = 115

    local function eventHandler(handler, fn, index, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            local tmpSize
            tmpSize = CCSizeMake(itemNum * (iconW + iconSpaceX) + 10, cellH)
            return tmpSize
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()

            local iconBeginX = 5 + iconW/2
            for i = 1, itemNum, 1 do
                if rTb[i] then
                    local iconX = iconBeginX + (i-1)*(iconSpaceX+iconW)
                    G_addItem(cell, self.layerNum, ccp(iconX, 20+iconW/2), iconW, rTb[i], {anchorCcp = ccp(0.5,0.5),isShowNum=true, showNumStr=rTb[i].num,touchNum=2,showFdj=true,layerNum=self.layerNum})
                end
            end
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local function callback(...)
        return eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callback)
    local rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_getW(rBg)-40, cellH), nil)
    rewardTv:setPosition(ccp(20, 0))
    rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    rewardTv:setMaxDisToBottomOrTop(50)
    rBg:addChild(rewardTv, 2)

    -- 难度星级
    local dif = bCfg.bdifficulty
    local starBg = G_addSp(self.showNode, ccp(G_SW, G_SH-218), "ybtz_starBg1.png",{anchorCcp=ccp(1, 0.5), childNum=1, noTouch=true})
    local beginX = G_getW(starBg) - 44
    for i = 1, dif, 1 do
        G_addSp(starBg, ccp(beginX - (i-1)*37, G_getH(starBg)/2), "ybtz_star.png",{anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true, scale=1})
    end

    if bStatus == 0 then
        -- 解锁条件
        local flag, reachNum = ybtzVoApi:getUnlock1Flag(self.selectIdx)
        local unlock1 = bCfg.unlock1
        local descStr = getlocal("ybtz_lb_bossUnlock", {unlock1[1], ybtzVoApi:getMGradeName(unlock1[2]), unlock1[3], math.min(reachNum, unlock1[1])})
        local descLb = G_addWrapLb(self.showNode, ccp(G_SW/2, self.barY), descStr, G_getLS(20, 16), G_SW-10, {anchorCcp=ccp(0.5, 0.5),lbType="center",childNum=2})

        -- 是否击杀过
        local preBid = self.selectIdx - 1
        if preBid >= 1 then
            local bossState = ybtzVoApi:getBossState(preBid)
            local bName = ybtzVoApi:getBossName(preBid)
            local str = getlocal("ybtz_lb_preBossKill1", {bName})
            if bossState == 3 then
                str = getlocal("ybtz_lb_preBossKill2", {bName})
            end
            G_addLb(self.showNode, ccp(G_SW/2, descLb:getPositionY()-G_getH(descLb)/2-25), str, G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5), childNum=3})
        end
        do return end
    end

    -- boss血量信息
    local maxHp = bCfg.hp
    local leftHp = maxHp
    if bInfo.hp and bInfo.curGrade == self.selectIdx then
        if bStatus == 1 then
        else
            leftHp = math.min(maxHp, bInfo.hp)
        end
    end
    if bInfo.curGrade and bInfo.curGrade > 0 and bInfo.curGrade > self.selectIdx then -- 已经打完的
        leftHp = 0
    end
    local per = tonumber(string.format("%.4f",leftHp/maxHp))*100
    AddProgramTimer(self.showNode,ccp(G_SW/2, self.barY),112,12,"","ybtz_proBg.png","ybtz_pro.png",131,1,1,nil,18)
    local bloodBar = self.showNode:getChildByTag(112)
    bloodBar=tolua.cast(bloodBar,"CCProgressTimer")
    bloodBar:setPercentage(per)

    local progressLb=tolua.cast(bloodBar:getChildByTag(12),"CCLabelTTF")
    progressLb:setString(getlocal("ac_ghost_lb3", {per}))
    progressLb:setPositionY(G_getH(bloodBar)/2)

    if leftHp <= 0 then
        if bInfo.curGrade > self.selectIdx or (bInfo.curGrade == self.selectIdx and bStatus == 3) then
            funBtn:setEnabled(false)
        end
    end

    -- 逃跑时间
    if bStatus == 2 then
        local escapeTS = bInfo.dis or 0
        self.leftTimeLb = G_addWrapLb(self.showNode, ccp(G_SW/2, self.barY-26), "", G_getLS(20, 16), G_SW-20, {anchorCcp=ccp(0.5, 0.5),lbType="center",childNum=2})
        local timeStr = GetTimeStrForFleetSlot(escapeTS - base.serverTime)
        local lbStr = getlocal("ybtz_lb_escape1",{timeStr})
        if leftHp <= 0 then
            lbStr = getlocal("ybtz_lb_escape2",{timeStr})
        end
        self.leftTimeLb:setString(lbStr)
    end

    -- 获奖信息
    if (leftHp <= 0 and bInfo.dis and base.serverTime >= bInfo.dis) or (bInfo.curGrade and self.selectIdx < bInfo.curGrade) then
        local function showBossRInfo()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            
            ybtzVoApi:showBossReward(self.layerNum+1, self.selectIdx) -- 成员已经获得的奖励信息
        end
        G_addBtn(self.showNode, self.layerNum, ccp(G_SW-73, self.barY+5), "", "ybtz_box.png", "ybtz_box.png", showBossRInfo, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=4})
    end
end
-- boss需要focus的位置
function ybtzChallengeTab2:getFocusPos()
    local bInfo=ybtzVoApi:getBossInfo() -- 军团boss信息
    local posTb = bInfo.mapPosTb
    local retX, retY

    for k, v in pairs(posTb) do
        if retX == nil or (retX and v[1] > retX) then
            retX = v[1]
        end
        if retY == nil or (retY and v[2] > retY) then
            retY = v[2]
        end
    end

    return retX, retY
end

function ybtzChallengeTab2:eventHandler(handler,fn,idx,cel)
    local strSize = G_getLS(22,20)
    local cellWidth = 215

    if fn=="numberOfCellsInTableView" then
        local bCfgTb = ybtzVoApi:getBCfg()
        return #bCfgTb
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

            -- local status = ybtzVoApi:getBossState(tag) -- 0 未解锁 1 未召唤 2 还没消失 3 消失
            -- if status == 0 then
            --     G_showTipsDialog(getlocal("ybtz_tips_bossLock"))
            -- else
            --     self.selectIdx = tag
            --     self:refreshBoss()
            -- end

            self.selectIdx = tag
            self:refreshBoss()
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end

        local gradeIdx = idx+1
        local bCfg = ybtzVoApi:getBCfg(gradeIdx)
        local iconBgStr = "ybtz_bCard.png"
        local bgSp = G_addSp(cell, ccp(0, self.cellHeight/2), iconBgStr,{anchorCcp=ccp(0, 0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=selectGrade, tag=gradeIdx})
        local bIcon = G_addSp(bgSp, getCenterPoint(bgSp), "ybtz_bossIcon1.png",{anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
        -- 解锁状态
        local unlockStatus = ybtzVoApi:getBossState(gradeIdx)
        if unlockStatus == 0 or unlockStatus == 3 then
            local maskSp = G_addScale9Sp(bgSp, getCenterPoint(bgSp), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(bgSp)-15, G_getH(bgSp)-10), {anchorCcp=ccp(0.5, 0.5), childNum=4, opacity=180})
            if unlockStatus == 0 then
                G_addSp(maskSp, getCenterPoint(maskSp), "ybtz_lock.png",{anchorCcp=ccp(0.5, 0.5), childNum=1})
            elseif unlockStatus == 3 then
                G_addWrapLb(maskSp, getCenterPoint(maskSp), getlocal("task_tab3_fb_lab7"), G_getLS(20, 16), G_getW(maskSp)-10, {anchorCcp=ccp(0.5, 0.5),lbType="center",childNum=2})
            end
        end

        -- 选中框
        if self.selectIdx == gradeIdx then
            G_addOneEff(bgSp, getCenterPoint(bgSp), 9, "ybtz_eff_aFighting_", {childNum=1,startIdx=0,anchorCcp=ccp(0.5, 0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
            G_addSp(bgSp, getCenterPoint(bgSp), "ybtz_boss_select.png",{anchorCcp=ccp(0.5, 0.5), childNum=5, noTouch=true})
        end

        -- 难度星级
        local dif = bCfg.bdifficulty
        local starBg = G_addSp(bgSp, ccp(G_getW(bgSp)/2, 10), "ybtz_starBg2.png",{anchorCcp=ccp(0.5, 0), childNum=1, noTouch=true})
        local beginX = (G_getW(starBg) - 25*dif + 3)/2 + 11
        for i = 1, dif, 1 do
            G_addSp(starBg, ccp(beginX + (i-1)*25, G_getH(starBg)/2), "ybtz_star.png",{anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true, scale=0.6})
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function ybtzChallengeTab2:updateUI(membersInfo)
    self.membersInfo = membersInfo
    self:refreshBoss()

    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function ybtzChallengeTab2:initTop()
    local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()


    -- 下点兵力值恢复时间
    local timeStr = " "
    if energyNum < maxEnergyNum then
        timeStr = getlocal("armyGather_powerCd", {GetTimeStrWithMinUnit(nextRecoverTime), 1})
    end
    self.energyTimeLb = G_addWrapLb(self.bgLayer, ccp(20, G_SH-251), timeStr, G_getLS(20, 16), 400, {anchorCcp=ccp(0, 0.5),lbType="left",childNum=2})


    local iconY = self.energyTimeLb:getPositionY()+G_getH(self.energyTimeLb)+32
    local iconNumBg = G_addSp(self.bgLayer, ccp(130, iconY), "item_numBg.png", {anchorCcp=ccp(1, 0.5),childNum=2})
    -- 体力值
    local iconSize = 40
    local energyProp = ybtzVoApi:getEnergyPInfo()
    local energyIcon = G_addItem(self.bgLayer,self.layerNum,ccp(5, iconY),iconSize,energyProp,{isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=3})
    self.energyLb = G_addLb(self.bgLayer, ccp(energyIcon:getPositionX()+iconSize, iconY), getlocal("ac_redbagback_lb3", {energyNum, ybtzVoApi:getCfg("str")}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3})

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

        if ybtzVoApi:isRewardTime(true) == true then
            do return end
        end

        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        if energyNum >= maxEnergyNum then
            G_showTipsDialog(getlocal("ybtz_tips_energyMax"))
            do return end
        end

        local gemCost = ybtzVoApi:getBuyEnergyCost()
        local function reqCallback()
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) then
                self:tick() -- 刷新兵力值展示
            end
        end
        local function onConfirm()
            ybtzVoApi:buyEnergy(reqCallback, gemCost)
        end
        local tipStr = getlocal("ybtz_tips_energyBuy", {gemCost, ybtzVoApi:getCfg("buy")})
        G_checkGem(gemCost,tipStr,self.layerNum+1,onConfirm)
    end
    local addBtn, addMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(iconNumBg:getPositionX()-2, iconY), "", "newUI_plus1.png", "newUI_plus1.png", addFunc, {anchorCcp=ccp(0, 0.5), scale=0.5, touchNum=4, childNum=2})
end

function ybtzChallengeTab2:tick()
    if self.energyTimeLb then
        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        self.energyLb:setString(getlocal("ac_redbagback_lb3", {energyNum, ybtzVoApi:getCfg("str")}))
        if energyNum <= 0 then
            self.energyLb:setColor(G_ColorRed)
        elseif energyNum >= maxEnergyNum then
            self.energyLb:setColor(G_ColorGreenNew)
        end
        -- 下点兵力值恢复时间
        local timeStr = " "
        if energyNum < maxEnergyNum then
            timeStr = getlocal("armyGather_powerCd", {GetTimeStrWithMinUnit(nextRecoverTime), 1})
        end
        self.energyTimeLb:setString(timeStr)
    end

    -- 刷新boss逃跑时间
    if G_isNull(self.leftTimeLb)==false then
        local bCfg = ybtzVoApi:getBCfg(self.selectIdx)
        local maxHp = bCfg.hp
    
        local bInfo = ybtzVoApi:getBossInfo()
        local escapeTS = bInfo.dis or 0
        local leftHp = bInfo.hp or maxHp

        local lbStr = ""
        if escapeTS and escapeTS > base.serverTime then
            local timeStr = GetTimeStrForFleetSlot(escapeTS - base.serverTime)
            lbStr = getlocal("ybtz_lb_escape1",{timeStr})
            if leftHp <= 0 then
                lbStr = getlocal("ybtz_lb_escape2",{timeStr})
            end
        end

        self.leftTimeLb:setString(lbStr)

        if escapeTS <= base.serverTime then
            self:refreshBoss()
        end
    end
end