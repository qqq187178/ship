-- 抵抗叛军第一个页签（叛军来袭）
defenceEnemyTab1=commonDialog:new()

function defenceEnemyTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.nextRoundReachTime = 0
    self.nextRoundNum = nil

    spriteController:addPlist("public/platWar/platWarImage.plist")
    spriteController:addTexture("public/platWar/platWarImage.pvr.ccz")

    spriteController:addPlist("public/serverWarLocal/serverWarLocalImage1.plist")
    spriteController:addTexture("public/serverWarLocal/serverWarLocalImage1.pvr.ccz")

    spriteController:addPlist("public/serverWarLocal/serverWarLocalImage2.plist")
    spriteController:addTexture("public/serverWarLocal/serverWarLocalImage2.pvr.ccz")

    return nc
end

function defenceEnemyTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.endFlag = defenceEnemyVoApi:getDefenceEndFlag()

    local function requestEnd()
        local function callBack()
            self:initTableView()

            -- 自动弹i
            local str = defenceEnemyVoApi:getShowInfoFlag()
            if str=="true" then
            else
                self:showInfo()
                defenceEnemyVoApi:setShowInfoFlag()
            end
        end
        defenceEnemyVoApi:requestUserData(callBack)
    end
    -- defenceEnemyVoApi:requestAllianceData(requestEnd)
    requestEnd()

    return self.bgLayer
end

function defenceEnemyTab1:initTableView()
    self.fleetIndexTab = G_clone(tankVoApi:getDefenceEnemyFleetIndexTb()) -- 作战部队的排列顺序
    self.nextRoundReachTime = defenceEnemyVoApi:getNextRoundReachTime() -- 下一波到达时间
    self.nextRoundNum = defenceEnemyVoApi:getNextRoundNum() -- 下一波是哪波
    
    self.troopsStatusTb = defenceEnemyVoApi:getTroopsStatus() -- 各支部队当前状态

    local topHeight, bannerSp = self:initTopContent()

    -- 一行描述文字（根据顺序抵抗叛军）
    local descLb = G_addWrapLb(self.bgLayer, ccp(20, bannerSp:getPositionY() - topHeight - 5), getlocal("rebelReactor_lb13"), G_getLS(20,16), G_getW(self.bgLayer) - 40, {anchorCcp=ccp(0, 1), lbType="left", fColor=ccc3(207,129,109)})

    local tvY = 5
    self.tvW = G_SW
    self.tvH = descLb:getPositionY() - G_getH(descLb) - tvY - 5
    self.cellHeight = 170

    local cellNum = defenceEnemyVoApi:getAllTroopsNum()
    if cellNum > 0 then
        -- 个人部队信息的tableview
        local function callFun(cell,idx,cellH)
            self:tvHandler(cell,idx,cellH)
        end
        local function callFun2(isMoved)
            self.isMoved = isMoved
        end
        self.tv = G_addTv(self.bgLayer, ccp(0,tvY), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.cellHeight, cellNum, {childNum = 3})
    end


    -- 玩家等级不足的处理
    if defenceEnemyVoApi:getBattleResultFlag() == 0 then
        -- 挡板
        local function nilFunc()
        end
        local blackMask = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, tvY + self.tvH), {layerNum=self.layerNum, anchorCcp=ccp(0,0), childNum=10, touchNum=5, opacity=180, callFun=nilFunc})
        G_addWrapLb(blackMask, getCenterPoint(blackMask), getlocal("rebelReactor_lb20",{defenceEnemyVoApi:getConfig("openLv")}), G_getLS(30, 28), G_getW(blackMask) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorRed})
    end

    -- 盖章效果
    self:showEndEff()

    ------测试---------
    -- self:showEndEff(true)
    -- self.moveSp:setVisible(true)
    -- self.moveSp1:setVisible(true)
    -- self.warnIcon:setVisible(true)
    -- self:showSGEff()
    -- self:showBattle()
    ------测试---------
end

 -- 页面顶部的活动时间、i、下一波来袭倒计时、操作按钮以及叛军NPC的简要信息
function defenceEnemyTab1:initTopContent()

    -- 背景
    local sy = G_SH - 80
    local backSprite = G_addSp_noPlist(self.bgLayer, "public/defenceEnemy/acDE_tab1Banner.jpg", ccp(G_VisibleSizeWidth*0.5, sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=3, childNum=1})
    local topHeight = G_getH(backSprite)
    local fontSize = G_getLS(20, 14)
    local topWidth = G_SW - 20
    
    -- 活动时间
    local acTimeStr = getlocal("activity_timeLabel").." : "..defenceEnemyVoApi:getAcTimeStr()
    local acTimeLb = G_addLb(backSprite, ccp(10, topHeight - 85), acTimeStr, fontSize, {anchorCcp=ccp(0, 1), childNum=1})

    -- 领奖时间
    -- local awardTimeStr = getlocal("recRewardTime").." : "..defenceEnemyVoApi:getAwardTimeStr()
    -- local awardTimeStr = " "
    -- local awardTimeLb = G_addLb(backSprite, ccp(acTimeLb:getPositionX(), acTimeLb:getPositionY() - G_getH(acTimeLb) - 5), awardTimeStr, fontSize, {anchorCcp=ccp(0, 1), childNum=1})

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
        self:showInfo()
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(ccp(G_SW - 15, sy - 100))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu,11)

    -- 活动时间下面的一行文字
    local topStr = ""
    if defenceEnemyVoApi:getAcOpenFlag() == 0 then
        topStr = getlocal("rebelReactor_lb3")
    else
        if self.endFlag == 1 then
            topStr = getlocal("acOver")
        else
            topStr = getlocal("activity_ljczsjb_desc2")
        end
    end
    local leftTimeLb = G_addLb(backSprite, ccp(acTimeLb:getPositionX(), topHeight - 120), topStr, fontSize, {anchorCcp=ccp(0, 1), childNum=1})
    self.leftTimeLb = leftTimeLb

    local lbX = 20
    local lbY = 5
    local lbW = 140
    local btnY = 70
    local lbInterval = 20

    -- 团长设置文字及按钮
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance ~= nil then -- 没军团
        -- if selfAlliance.role and tonumber(selfAlliance.role)==2 then
        if true then
            local function callFunc4()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                -- 团长设置弹板
                local function refreshFunc()
                    self.nextRoundReachTime = defenceEnemyVoApi:getNextRoundReachTime()
                    self.nextRoundNum = defenceEnemyVoApi:getNextRoundNum()
                    self:updateUI()

                    self.moveSp:setVisible(true)
                    self.moveSp1:setVisible(true)
                    self.warnIcon:setVisible(true)
                    self:showSGEff()
                end
                defenceEnemyVoApi:showOpenAcDialog(self.layerNum, refreshFunc)
            end
            -- 文字
            local setLb = G_addWrapLb(backSprite, ccp(lbX, lbY), getlocal("rebelReactor_lb4"), fontSize, lbW, {anchorCcp=ccp(0, 0), lbType="center", childNum=1})

            -- 按钮
            local settingOpenBtn = G_addBtn(backSprite, self.layerNum, ccp(lbX + G_getW(setLb)/2,  btnY), "", "acDE_icon_ownerSet.png","acDE_icon_ownerSet.png", callFunc4, {anchorCcp=ccp(0.5, 0.5), touchNum=5, childNum=1})
            lbX = lbX + lbW + lbInterval
        end
    end

    -- 战报文字及按钮
    local function callFunc1()
        if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)

        local function requestCallBack()
            defenceEnemyVoApi:showReportListDialog(self.layerNum)
        end
        defenceEnemyVoApi:getAllReports(requestCallBack)
    end
    local reportLb = G_addWrapLb(backSprite, ccp(lbX, lbY), getlocal("allianceWar_battleReport"), fontSize, lbW, {anchorCcp=ccp(0, 0), childNum=1, lbType="center"})
    local reportBtn = G_addBtn(backSprite, self.layerNum, ccp(lbX + G_getW(reportLb)/2,  btnY), "", "adj_icon_record.png","adj_icon_record.png", callFunc1, {anchorCcp=ccp(0.5, 0.5), touchNum=5, childNum=1})

    -- 个人奖励文字及按钮
    local lbX1 = G_getW(backSprite) - 20
    local function callFunc3()
        if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)

        local function refreshFunc()
        end
        defenceEnemyVoApi:showPersonalRewardDialog(self.layerNum, refreshFunc)
    end
    local personalRewardLb = G_addWrapLb(backSprite, ccp(lbX1, lbY), getlocal("allianceDomain_war_reward_2"), fontSize, lbW, {anchorCcp=ccp(1, 0), childNum=1, lbType="center"})
    local personalRewardBtn = G_addBtn(backSprite, self.layerNum, ccp(lbX1 - G_getW(personalRewardLb)/2,  btnY), "", "acDE_icon_pReward.png","acDE_icon_pReward.png", callFunc3, {anchorCcp=ccp(0.5, 0.5), touchNum=5, childNum=1})
    -- 是否有可领取的个人奖励
    local rewardTb = defenceEnemyVoApi:checkHasPReward()

    local redPointIcon = G_addSp(personalRewardBtn, ccp(G_getW(personalRewardBtn) - 2, G_getH(personalRewardBtn)-5), "NumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum = 1})
    redPointIcon:setScale(0.8)
    redPointIcon:setVisible(SizeOfTable(rewardTb) > 0)
    self.redPoint = redPointIcon

    lbX1 = lbX1 - lbW - lbInterval
    -- 叛军详情文字及按钮
    local function callFunc2()
        if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)

        -----测试------
        -- defenceEnemyVoApi:showRebelDetailDialog(1, self.layerNum)
        -- do return end
        --------------

        local tipStr = ""
        if defenceEnemyVoApi:getAcOpenFlag() == 0 then -- 没开
            tipStr = getlocal("rebelReactor_lb18")
        else
            if self.endFlag == 1 then -- 抵抗结束了
                tipStr = getlocal("acOver")
            end
        end

        if tipStr == "" then -- 叛军的数据
            local rebelTotalCfg = defenceEnemyVoApi:getRoundConfig(self.nextRoundNum) -- 叛军总体配置信息
            if rebelTotalCfg == nil then -- 没下一波了
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_over"), 28)
            else
                defenceEnemyVoApi:showRebelDetailDialog(self.nextRoundNum, self.layerNum)
            end
        else -- 没有叛军详情
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 28)
        end

    end
    local rebelDetailLb = G_addWrapLb(backSprite, ccp(lbX1, lbY), getlocal("rebelReactor_lb5"), fontSize, lbW, {anchorCcp=ccp(1, 0), childNum=1, lbType="center"})
    local rebelDetailBtn = G_addBtn(backSprite, self.layerNum, ccp(lbX1 - G_getW(rebelDetailLb)/2,  btnY), "", "adj_icon_book.png","adj_icon_book.png", callFunc2, {anchorCcp=ccp(0.5, 0.5), touchNum=5, childNum=1})

    -- NPC波次信息（先用下一波的配置）
    local fontSize1 = G_getLS(30, 24)

    -- 文字背景
    local lbBg = G_addScale9Sp(backSprite, ccp(G_getW(backSprite)*0.5, 115), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(backSprite), 130), {anchorCcp=ccp(0.5, 0), opacity=0})

    self.lbBg = lbBg

    self.topCenterLb = G_addLb(lbBg, ccp(G_getW(lbBg)/2, G_getH(lbBg) - 10), " ", fontSize1, {anchorCcp=ccp(0.5, 1), childNum=3})
    self.typeAndLvLb = G_addLb(lbBg, ccp(G_getW(lbBg)/2, self.topCenterLb:getPositionY() - G_getH(self.topCenterLb) - 5), "", fontSize1, {anchorCcp=ccp(0.5, 1), childNum=3, fColor=ccc3(253, 158, 73)})
    self.battlePointLb = G_addLb(lbBg, ccp(G_getW(lbBg)/2, self.typeAndLvLb:getPositionY() - G_getH(self.typeAndLvLb) - 5), "", fontSize1, {anchorCcp=ccp(0.5, 1), childNum=3, fColor=G_ColorRed})

    self.topCenterLb:setVisible(false)
    self.battlePointLb:setVisible(false)

    -- 移动的背景
    local lbBgWidth = G_getW(self.lbBg)
    self.moveSp = CCSprite:createWithSpriteFrameName("acDE_effBg.png")
    self.moveSp:setPosition(ccp(lbBgWidth, G_getH(self.lbBg)/2))
    self.moveSp:setAnchorPoint(ccp(1, 0.5))
    self.lbBg:addChild(self.moveSp, 2)
    self.moveSp:setVisible(false)

    self.moveSp1 = CCSprite:createWithSpriteFrameName("acDE_effBg.png")
    self.moveSp1:setPosition(ccp(lbBgWidth, G_getH(self.lbBg)/2))
    self.moveSp1:setAnchorPoint(ccp(0, 0.5))
    self.lbBg:addChild(self.moveSp1, 2)
    self.moveSp1:setVisible(false)

    -- 叹号
    self.warnIcon = CCSprite:createWithSpriteFrameName("acDE_iconWarn.png")
    self.warnIcon:setPosition(ccp(90, G_getH(self.lbBg)/2))
    self.warnIcon:setAnchorPoint(ccp(0, 0.5))
    self.lbBg:addChild(self.warnIcon, 3)
    self.warnIcon:setVisible(false)

    self:showTopEff()

    self:refreshTop()

    return topHeight, backSprite
end

function defenceEnemyTab1:showInfo()
    local strTb = {
        getlocal("rebelReactor_info1", {defenceEnemyVoApi:getAllianceLimitLv(), defenceEnemyVoApi:getFightTimeCfg()[1], defenceEnemyVoApi:getFightTimeCfg()[2]}),
        getlocal("rebelReactor_info2", {defenceEnemyVoApi:getConfig("openLv")}),
        getlocal("rebelReactor_info3"),
        getlocal("rebelReactor_info4"),
        getlocal("rebelReactor_info5"),
        getlocal("rebelReactor_info6")
    }
    tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
end

function defenceEnemyTab1:tvHandler(cell,idx,cellH)
    local cellIndex = idx + 1
    local sx = 20
    local fontSize = G_getLS(20, 18)
    local state = self.troopsStatusTb[cellIndex] -- 部队状态
    local leftPer = defenceEnemyVoApi:getFleetLeftPer(cellIndex) -- 部队存量
    local helpTroops = defenceEnemyVoApi:getHelpSelfTroops() -- 别人协防自己的部队

    -- 这支部队的船的id
    local curTroopsInfo = nil  -- 当前部队信息
    local selfTroopsNum = defenceEnemyVoApi:getSelfMaxTroopsNum() -- 自己设置部队的最大数量

    -- 背景
    local backSprie = G_addScale9Sp(cell, ccp(self.tvW/2, self.cellHeight), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(self.tvW - 20, self.cellHeight - 10), {anchorCcp=ccp(0.5, 1)})
    local bgW = G_getW(backSprie)
    local bgH = G_getH(backSprie)

    -- 第几队
    local titleBgStr = "acDE_myTroops_titleBg.png"
    local fleetNumStr = getlocal("super_weapon_troopIndex", {cellIndex})
    if cellIndex > selfTroopsNum then
        fleetNumStr = getlocal("rebelReactor_lb30")
        if helpTroops and next(helpTroops) ~=nil then
            local nameStr = defenceEnemyVoApi:getHelpSelfName() -- 协防者名字
            fleetNumStr = fleetNumStr.." ("..nameStr..")"
        end
        titleBgStr = "acDE_otherTroops_titleBg.png"
    end
    local titleBg = G_addSp(backSprie, ccp(0, bgH), titleBgStr, {anchorCcp=ccp(0,1)})
    local fleetPosNumlb=G_addLb(titleBg, ccp(sx, G_getH(titleBg)/2), fleetNumStr, fontSize, {anchorCcp=ccp(0, 0.5)})

    -- 状态
    local stateStr, lbColor = defenceEnemyVoApi:getFleetStateStrByState(state)
    
    local descLbX = bgW - 20
    local descLbY = bgH - 15

    local statelb=G_addLb(backSprie, ccp(descLbX, descLbY), stateStr, fontSize, {fColor=lbColor, anchorCcp=ccp(1, 0.5)})
    local descLb = G_addLb(backSprie, ccp(statelb:getPositionX() - G_getW(statelb), descLbY), getlocal("unionDrill_status", {""}), fontSize, {anchorCcp=ccp(1, 0.5)})

    -- 首位置船的图标
    local bgSize = 100
    local shipBg = G_addSp(cell, ccp(sx, titleBg:getPositionY() - G_getH(titleBg) - 5), "platWar_troopBg.png", {anchorCcp=ccp(0, 1), childNum=2})
    shipBg:setScale(bgSize/G_getW(shipBg))

    local tankId
    local shipSp
    if cellIndex > selfTroopsNum then -- 协防部队
        if defenceEnemyVoApi:getHelpSelfUid() > 0 then
            tankId = defenceEnemyVoApi:getHelpSelfTroopsFirstTankId()
        end
    else -- 自己设置的部队
        tankId=tankVoApi:getTankIdByIndex(cellIndex,self.fleetIndexTab,cellIndex+G_troopType_defenceEnemy_troop1-1)
    end
    if tankId then
        local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
        if tid and tankCfg[tid] then
            shipSp=CCSprite:createWithSpriteFrameName(tankCfg[tid].icon)
            shipSp:setPosition(getCenterPoint(shipBg))
            shipSp:setScale(bgSize/G_getW(shipSp))
            shipBg:addChild(shipSp,2)
        end
    end

    if shipSp then
        -- 部队存量
        local leftStr = ""
        if leftPer and state ~= 3 then
            leftStr = getlocal("rebelReactor_lb76")
        end
        local leftLb = G_addLb(backSprie, ccp(shipBg:getPositionX() + G_getW(shipBg) + 15, shipBg:getPositionY() - G_getH(shipBg)/2), leftStr, fontSize, {anchorCcp=ccp(0, 0)})

        -- 进度条
        local proX = leftLb:getPositionX()
        local proY = leftLb:getPositionY() - 10

        local proBg = CCSprite:createWithSpriteFrameName("acDE_progressBg.png")
        proBg:setAnchorPoint(ccp(0, 1));
        proBg:setPosition(proX, proY);
        backSprie:addChild(proBg,1);
    
        local pro = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("acDE_progress.png"))
        pro:setType(kCCProgressTimerTypeBar);
        pro:setMidpoint(ccp(0,0));
        pro:setBarChangeRate(ccp(1,0));
        pro:setAnchorPoint(ccp(0, 1));
        pro:setPercentage(leftPer*100);
        pro:setPosition(proX, proY);
        backSprie:addChild(pro,2)

        local leftPerLb = G_addLb(backSprie, ccp(proX + G_getW(proBg)/2, proY - G_getH(proBg)/2), getlocal("ac_ghost_lb3", {G_keepNumber(leftPer * 100, 2)}), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=3})
    end


    local weekDay = G_getFormatWeekDay(base.serverTime) -- 现在是周几
    local setSt = G_getWeeTs(base.serverTime)-(weekDay-1)*86400-- 可设置部队的起始时间点
    local setEt = defenceEnemyVoApi:getOpenTimeStage() -- 开启活动的截止时间点
    local openFlag = defenceEnemyVoApi:getAcOpenFlag() -- 活动开启的flag
    local openTimes = defenceEnemyVoApi:getOpenTimes()-- 第几期

    -- 舰队详情按钮
    local function setHandler()
        local openSt, openEt = defenceEnemyVoApi:getOpenTimeStage()
        if base.serverTime >= openEt and openFlag == 0 then -- 活动没开
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb3"),30)
            do return end
        end

        local lastSendMsgTime = defenceEnemyVoApi:getSendMsgTime()
        local sendCD = defenceEnemyVoApi:getSendMsgCD()
        if cellIndex > selfTroopsNum then -- 协防部队的处理
            -- 别人协防我自己的部队
            if helpTroops and next(helpTroops) ~= nil and defenceEnemyVoApi:getHelpSelfUid() > 0 then
                local function refresh()
                    if self:checkCanRefresh() == true then
                        self:updateUI()
                    end
                end
                defenceEnemyVoApi:showHelpSelfSD(self.layerNum, helpTroops, refresh)
            elseif lastSendMsgTime ~= nil and (base.serverTime - lastSendMsgTime) < sendCD then -- 冷却时间内
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb79", {lastSendMsgTime + sendCD - base.serverTime}),28)
            else -- 求助
                -- 已经战败
                if defenceEnemyVoApi:getSelfWinFlag() == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb89"),28)
                    do return end
                end

                -- 没军团
                if allianceVoApi:isHasAlliance() == false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_allianceshare_lab5"),28)
                    do return end
                end

                defenceEnemyVoApi:setSendMsgTime() -- 刷新冷却时间
                -- 向军团聊天发送求助消息
                base.lastSendTime=base.serverTime
                local channelType=3
        
                local sender=playerVoApi:getUid()
                local senderName=playerVoApi:getPlayerName()
                local chatContent = getlocal("rebelReactor_lb70", {senderName})

                local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,chatContent)
                params["defenceEmemyShareData"] = {bid = openTimes, uid = sender}
                local aid=playerVoApi:getPlayerAid()
                chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_sendSuccess"),28)
            end
        else -- 设置部队弹板
            local tatalTroops = 0
            for i = 1, 3 do
                if defenceEnemyVoApi:checkTroopsEmpty(i) == false then
                    tatalTroops = tatalTroops + 1
                    break
                end
            end

            -- 已经开始并且前三直部队都失败了点不进去（包括没部队的）
            local loseNum = 0
            for i = 1, 3 do
                local state = self.troopsStatusTb[i]
                if state == 0 or state == 3 then
                    loseNum = loseNum + 1
                end
            end

            if openFlag == 1 and loseNum >= 3 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb90"),28)
                do return end
            end

            -- 同步部队数据
            local function open()
                local function refreshFunc()
                    if self:checkCanRefresh() == true then
                        self:updateUI()
                    end
                end
                defenceEnemyVoApi:showTroopSetDialog(self.layerNum + 1, refreshFunc)
            end
            defenceEnemyVoApi:refreshTroops(open)
        end
    end
    local btnStr
    local btnPic1, btnPic2

    if cellIndex > selfTroopsNum then -- 协防部队
        btnStr = getlocal("fleet_slot_title")
        btnPic1, btnPic2 = "ac_common_btn15.png", "ac_common_btn16.png"
        if defenceEnemyVoApi:getHelpSelfUid() == 0 then
            btnStr = getlocal("rebelReactor_lb40")
        end
    else -- 自己设置的部队
        if openFlag == 0 then
            btnStr = getlocal("ac_hglx_lb3")
            btnPic1, btnPic2 = "ac_common_btn15.png", "ac_common_btn16.png"
        else
            btnStr = ""
            btnPic1, btnPic2 = "acDE_troopsDetail_arrowBtn.png", "acDE_troopsDetail_arrowBtn.png"
        end
    end

    local settingBtn = G_addBtn(backSprie, self.layerNum, ccp(bgW - 70, bgH/2 - 10), btnStr, btnPic1, btnPic2, setHandler, {touchNum=2, anchorCcp=ccp(0.5, 0.5), childNum=1})

    if cellIndex > selfTroopsNum then -- 协防部队
        if state == 0 and next(helpTroops) == nil then
            settingBtn:setEnabled(false)
        end
    end
end

-- 刷新倒计时
function defenceEnemyTab1:refreshTop()
    local acNowDays = defenceEnemyVoApi:getAcNowDays() -- 现在是活动周期的第几天
    local fightDay = defenceEnemyVoApi:getFightDayCfg()
    local rewardDay = defenceEnemyVoApi:getRewardDayCfg()
    local leftTime = self.nextRoundReachTime - base.serverTime -- 下一波到达的剩余时间
    local openFlag = defenceEnemyVoApi:getAcOpenFlag() -- 活动开启的flag
    local maxRound = defenceEnemyVoApi:getMaxRoundNum()

    if self and self.topCenterLb and self.typeAndLvLb and self.battlePointLb then

        -- 中心位置的叛军波次信息
        local lbStr1 = " "
        local lbStr2 = " "
        local lbStr3 = " "

        if openFlag == 1 and self.endFlag == 0 then -- 抵抗中
            self.lbBg:setOpacity(0)
            if leftTime >= 0 then
                local rebelTotalCfg = defenceEnemyVoApi:getRoundConfig(self.nextRoundNum) -- 叛军总体配置信息
                if rebelTotalCfg then
                    -- 顶上的警告的动画
                    if self.moveSp and self.moveSp1 and self.warnIcon then
                        self.moveSp:setVisible(true)
                        self.moveSp1:setVisible(true)
                        self.warnIcon:setVisible(true)
                    end

                    -- 第几波
                    lbStr1 = getlocal("alliance_boss_checkpoint", {self.nextRoundNum})
                    
                    -- 叛军类型及等级
                    self.topCenterLb:setVisible(true)
                    lbStr2 = defenceEnemyVoApi:getRebelTypeAndLvStr(rebelTotalCfg.bossType, rebelTotalCfg.lv)

                    -- 叛军战力
                    self.battlePointLb:setVisible(true)
                    lbStr3 = getlocal("activity_pdd_tab2_list_time", {leftTime})
                else
                    lbStr1 = " "
                    lbStr2 = " "
                end
            end
        elseif acNowDays < fightDay or (acNowDays == fightDay and openFlag == 0) then -- 等待团长开启中
            lbStr1 = getlocal("rebelReactor_lb10")
        elseif (acNowDays == fightDay and self.endFlag == 1) or (acNowDays > fightDay) then -- 抵抗结束
            lbStr1 = getlocal(" ")
        end

        self.topCenterLb:setString(lbStr1)
        self.typeAndLvLb:setString(lbStr2)
        self.battlePointLb:setString(lbStr3)
        self.typeAndLvLb:setPositionY(self.topCenterLb:getPositionY() - G_getH(self.topCenterLb) - 5)
        self.battlePointLb:setPositionY(self.typeAndLvLb:getPositionY() - G_getH(self.typeAndLvLb) - 5)
    end

    if openFlag == 1 and self.endFlag == 0 then -- 抵抗中
        if leftTime >= 0 then
            str = getlocal("rebelReactor_lb1", {leftTime})
            if leftTime == 0 and defenceEnemyVoApi:getSelfWinFlag() ~= 2 then
                self:showBattle()
            end
            if leftTime > 0 then
                self:hideDataProcessing()
            end
        else
            if self.nextRoundNum then
                if self.nextRoundNum >= maxRound then -- 现在是最后一波
                    -- local endStr = getlocal("activity_heartOfIron_over")
                    -- self.typeAndLvLb:setString(endStr)
                    self:showEndEff(true)
                    self.endFlag = 1
                else
                    defenceEnemyVoApi:setAFinishRoundNum(self.nextRoundNum) -- 重置已经打完的波数
                    self.nextRoundReachTime = self.nextRoundReachTime + defenceEnemyVoApi:getReachInterval()
                    self.nextRoundNum = self.nextRoundNum + 1
                    defenceEnemyVoApi:setNextRoundReachTime(self.nextRoundReachTime) -- 重置下一波达到时间
                    self:showSGEff() -- 扫光动画
                end
            end
        end
    end

    -- 活动时间下面的一行文字
    local openSt, openEt = defenceEnemyVoApi:getOpenTimeStage()
    if self.leftTimeLb then
        local topStr = ""
        if openFlag == 0 then
            topStr = getlocal("rebelReactor_lb3")
            -- 等待团长开启中
            if base.serverTime <= openEt and base.serverTime >= openSt then
                topStr = getlocal("rebelReactor_lb10")
            end
        else
            if self.endFlag == 1 then
                topStr = getlocal("acOver")
            else
                topStr = getlocal("activity_ljczsjb_desc2")
            end
        end
        self.leftTimeLb:setString(topStr)
    end
end

function defenceEnemyTab1:tick()
    self.nextRoundReachTime = defenceEnemyVoApi:getNextRoundReachTime()
    self.nextRoundNum = defenceEnemyVoApi:getNextRoundNum()
    if self.nextRoundReachTime and self.nextRoundReachTime ~= 0 then
        local leftTime = self.nextRoundReachTime - base.serverTime -- 下一波到达的剩余时间
        -- 剩余时间的绝对值
        local needTime = (self.nextRoundNum == 1) and defenceEnemyVoApi:getConfig("initCountdown") or defenceEnemyVoApi:getReachInterval()
        local absValue = math.abs(leftTime)
        if leftTime <= 0 and absValue <= needTime and self.nextRoundNum and self.nextRoundNum <= defenceEnemyVoApi:getMaxRoundNum() then -- 有下一波
            local function requestEnd()
                if self:checkCanRefresh() == true then                
                    self:updateUI()
                end
            end
            defenceEnemyVoApi:requestUserData(requestEnd)
        end
    end
    -- 倒计时
    self:refreshTop()

    -- 红点
    local rewardTb = defenceEnemyVoApi:checkHasPReward()
    if rewardTb and self.redPoint then
        self.redPoint:setVisible(SizeOfTable(rewardTb) > 0)
    end
end

function defenceEnemyTab1:stopTopAction()
    if self.lbBg then
        self.lbBg:stopAllActions()
    end

    if self.moveSp then
        self.moveSp:stopAllActions()
        self.moveSp:removeFromParentAndCleanup(true)
        self.moveSp = nil
    end

    if self.moveSp1 then
        self.moveSp1:stopAllActions()
        self.moveSp1:removeFromParentAndCleanup(true)
        self.moveSp1 = nil
    end

    if self.warnIcon then
        self.warnIcon:stopAllActions()
        self.warnIcon:removeFromParentAndCleanup(true)
        self.warnIcon = nil
    end
end

-- 战斗表现
function defenceEnemyTab1:showBattle()
    -- 等级不够的需要做限制不

    -- 显示开炮动画
	local function showAction()
		
		local bgSp = tolua.cast(self.dataProcessingBg:getChildByTag(99),"CCSprite")
		if bgSp then

			local fadeTime = 0.2

			local fadeIn1 = CCFadeIn:create(fadeTime)
			bgSp:runAction(fadeIn1)

			local lineSp = tolua.cast(self.dataProcessingBg:getChildByTag(100),"CCSprite")
			if lineSp then 
				fadeIn1 = CCFadeIn:create(fadeTime)
				lineSp:runAction(fadeIn1)
			end

			local lightSp = tolua.cast(self.dataProcessingBg:getChildByTag(101),"CCSprite")
			if lightSp then 
				local delayTime = CCDelayTime:create(fadeTime)
				local move = CCMoveTo:create(0.5,ccp(self.dataProcessingBg:getContentSize().width+lightSp:getContentSize().width/2,lightSp:getPositionY()))
				local seq = CCSequence:createWithTwoActions(delayTime,move)
				lightSp:runAction(seq)
			end

			local function getAnimate(picStr,len,time)
				local pzArr=CCArray:create()
			    for kk=1,len do
			        local nameStr = picStr..kk..".png"
			        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
			        pzArr:addObject(frame)
			    end
			    local animation=CCAnimation:createWithSpriteFrames(pzArr)
			    animation:setDelayPerUnit(time)
			    local animate=CCAnimate:create(animation)
			    return animate
			end

			local fleetSp = tolua.cast(self.dataProcessingBg:getChildByTag(102),"CCSprite")
			if fleetSp then
				local delayTime = CCDelayTime:create(fadeTime)
				local move = CCMoveTo:create(0.3,ccp(self.dataProcessingBg:getContentSize().width-fleetSp:getContentSize().width+40,fleetSp:getPositionY()))
				local delayTime11 = CCDelayTime:create(10*0.08+0.15+(0.08+0.04+13*0.05)*2+0.15-0.3)
				local fleetFadeOut = CCFadeOut:create(0.5)
				local acArr = CCArray:create()
				acArr:addObject(delayTime)
				acArr:addObject(move)
				local seq = CCSequence:create(acArr)
				fleetSp:runAction(seq)

				local waveSp1 = tolua.cast(fleetSp:getChildByTag(103),"CCSprite")
				if waveSp1 then
					delayTime = CCDelayTime:create(fadeTime)
					local action = getAnimate("swl_load_wave_",10,0.08)
					local fadeOut = CCFadeOut:create(0.15)
					acArr = CCArray:create()
					acArr:addObject(delayTime)
					acArr:addObject(action)
					acArr:addObject(fadeOut)
					seq = CCSequence:create(acArr)
					waveSp1:setOpacity(255)
					waveSp1:runAction(seq)
				end

				local function showFireHandler(sprite)

					local function fireAction(sprite,diffX,diffY,time)
						local fireDelay = CCDelayTime:create(time or 0)
						local move1 = CCMoveBy:create(0.08,ccp(diffX,-diffY))
						local move2 = CCMoveBy:create(0.04,ccp(-diffX,diffY))
						local function fire()
							local fireSp1 = tolua.cast(sprite:getChildByTag(200),"CCSprite")
							if fireSp1 then
								local fireAc = getAnimate("swl_load_fire_",13,0.05)
								local fadeOut = CCFadeOut:create(0.15)
								local fireSeq = CCSequence:createWithTwoActions(fireAc,fadeOut)
								fireSp1:setOpacity(255)
								fireSp1:runAction(fireSeq)
								self:mapShake()
							end
						end
						local fireFunc = CCCallFunc:create(fire)
						acArr = CCArray:create()
						acArr:addObject(fireDelay)
						acArr:addObject(move1)
						acArr:addObject(move2)
						acArr:addObject(fireFunc)
						local fireSeq = CCSequence:create(acArr)
						sprite:runAction(fireSeq)
					end

					local gunSp1 = tolua.cast(fleetSp:getChildByTag(105),"CCSprite")
					if gunSp1 then
						fireAction(gunSp1,gunSp1:getContentSize().width*2/3,gunSp1:getContentSize().height*2/3)
					end

					local gunSp2 = tolua.cast(fleetSp:getChildByTag(106),"CCSprite")
					if gunSp2 then
						fireAction(gunSp2,gunSp2:getContentSize().width*3/4,gunSp2:getContentSize().height*3/4,0.08+0.04+13*0.05)
					end
				end

				local waveSp2 = tolua.cast(fleetSp:getChildByTag(104),"CCSprite")
				if waveSp2 then
					delayTime = CCDelayTime:create(fadeTime)
					local action = getAnimate("swl_load_wave_",10,0.08)
					local fadeOut = CCFadeOut:create(0.15)
					local fireFunc = CCCallFunc:create(showFireHandler)
					acArr = CCArray:create()
					acArr:addObject(delayTime)
					acArr:addObject(action)
					acArr:addObject(fadeOut)
					acArr:addObject(fireFunc)
					seq = CCSequence:create(acArr)
					waveSp2:setOpacity(255)
					waveSp2:runAction(seq)
				end
			end
		end
	end

	if self.dataProcessingBg==nil then
        local function stopEff()
            self:hideDataProcessing()
        end
		self.dataProcessingBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),stopEff)
		self.dataProcessingBg:setTouchPriority(-(self.layerNum-1)*20-7)
		self.dataProcessingBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight - 160))
		self.dataProcessingBg:setAnchorPoint(ccp(0,0))
		self.dataProcessingBg:setPosition(ccp(0,0))
		self.bgLayer:addChild(self.dataProcessingBg,6)

		-- 背景
		local bgSp = CCSprite:createWithSpriteFrameName("swl_load_bg.png")
		bgSp:setAnchorPoint(ccp(0.5,0.5))
		bgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+80))
		bgSp:setOpacity(0)
		bgSp:setTag(99)
		self.dataProcessingBg:addChild(bgSp,1)

		-- 底线
		local lineSp = CCSprite:createWithSpriteFrameName("swl_load_line.png")
		lineSp:setAnchorPoint(ccp(0.5,0.5))
		lineSp:setPosition(ccp(self.dataProcessingBg:getContentSize().width/2,bgSp:getPositionY()-bgSp:getContentSize().height/2))
		lineSp:setOpacity(0)
		lineSp:setTag(100)
		self.dataProcessingBg:addChild(lineSp,10)

		-- 滑动炫光
		local lightSp = CCSprite:createWithSpriteFrameName("swl_load_light.png")
		lightSp:setAnchorPoint(ccp(0.5,0.5))
		lightSp:setPosition(ccp(-lightSp:getContentSize().width/2,bgSp:getPositionY()-bgSp:getContentSize().height/2))
		lightSp:setTag(101)
		self.dataProcessingBg:addChild(lightSp,11)

		-- 大船
		local fleetSp = CCSprite:createWithSpriteFrameName("swl_load_fleet.png")
		fleetSp:setAnchorPoint(ccp(0,0))
		fleetSp:setPosition(ccp(self.dataProcessingBg:getContentSize().width,bgSp:getPositionY()-bgSp:getContentSize().height/2+10))
		fleetSp:setTag(102)
		self.dataProcessingBg:addChild(fleetSp,3)

		-- 船后静态波浪
		local staticWaveSp1 = CCSprite:createWithSpriteFrameName("swl_load_static_wave_2.png")
		staticWaveSp1:setAnchorPoint(ccp(0,0))
		staticWaveSp1:setPosition(ccp(-50,0))
		fleetSp:addChild(staticWaveSp1,-1)

		-- 船前静态波浪
		local staticWaveSp2 = CCSprite:createWithSpriteFrameName("swl_load_static_wave_1.png")
		staticWaveSp2:setAnchorPoint(ccp(0,0))
		staticWaveSp2:setPosition(ccp(-6,-10))
		fleetSp:addChild(staticWaveSp2,1)

		-- 船身后的波浪
		local waveDownSp = CCSprite:createWithSpriteFrameName("swl_load_wave_1.png")
		waveDownSp:setAnchorPoint(ccp(0,0.5))
		waveDownSp:setPosition(ccp(-40,-13))
		waveDownSp:setRotation(-29)
		waveDownSp:setTag(103)
		fleetSp:addChild(waveDownSp,-1)

		-- 船身前的波浪
		local waveUpSp = CCSprite:createWithSpriteFrameName("swl_load_wave_1.png")
		waveUpSp:setAnchorPoint(ccp(0,0.5))
		waveUpSp:setPosition(ccp(-40,22))
		waveUpSp:setTag(104)
		fleetSp:addChild(waveUpSp,2)

		-- 第1炮管
		local gunSp1 = CCSprite:createWithSpriteFrameName("swl_load_gun_2.png")
		gunSp1:setAnchorPoint(ccp(1,0))
		gunSp1:setPosition(ccp(237,135))
		gunSp1:setTag(105)
		fleetSp:addChild(gunSp1,-1)

		-- 第1炮火
		local fireSp1 = CCSprite:createWithSpriteFrameName("swl_load_fire_1.png")
		fireSp1:setAnchorPoint(ccp(1,0.5))
		fireSp1:setPosition(ccp(3,gunSp1:getContentSize().height))
		fireSp1:setTag(200)
		fireSp1:setRotation(45)
		fireSp1:setOpacity(0)
		gunSp1:addChild(fireSp1,2)

		-- 第2炮管
		local gunSp2 = CCSprite:createWithSpriteFrameName("swl_load_gun_1.png")
		gunSp2:setAnchorPoint(ccp(1,0))
		gunSp2:setPosition(ccp(188,118))
		gunSp2:setTag(106)
		fleetSp:addChild(gunSp2,-1)

		-- 第2炮火
		local fireSp2 = CCSprite:createWithSpriteFrameName("swl_load_fire_1.png")
		fireSp2:setAnchorPoint(ccp(1,0.5))
		fireSp2:setPosition(ccp(3,gunSp2:getContentSize().height))
		fireSp2:setTag(200)
		fireSp2:setRotation(30)
		fireSp2:setOpacity(0)
		gunSp2:addChild(fireSp2,2)

	else
		local bgSp = tolua.cast(self.dataProcessingBg:getChildByTag(99),"CCSprite")
		if bgSp then
			bgSp:setOpacity(0)
		end

		local lineSp = tolua.cast(self.dataProcessingBg:getChildByTag(100),"CCSprite")
		if lineSp then 
			lineSp:setOpacity(0)
		end

		local lightSp = tolua.cast(self.dataProcessingBg:getChildByTag(101),"CCSprite")
		if lightSp then 
			lightSp:setOpacity(0)
		end

		local fleetSp = tolua.cast(self.dataProcessingBg:getChildByTag(102),"CCSprite")
		if fleetSp then
			fleetSp:setPosition(ccp(self.dataProcessingBg:getContentSize().width,bgSp:getPositionY()-bgSp:getContentSize().height/2+10))
		end

		self.dataProcessingBg:setPosition(ccp(0,0))
		self.dataProcessingBg:setVisible(true)
	end
	-- 显示动画
	showAction()
end

-- 屏幕震动
function defenceEnemyTab1:mapShake()
    self.ShakeStTime=G_getCurDeviceMillTime()
end

-- 每帧执行
function defenceEnemyTab1:fastTick()
	if self.ShakeStTime and self.ShakeStTime~=0 and (G_getCurDeviceMillTime()-self.ShakeStTime)<=13*50 then
        self.isShakeing=true
        local rndx =3-(deviceHelper:getRandom()/100)*10
        local rndy =3-(deviceHelper:getRandom()/100)*10
        self.bgLayer:setPosition(ccp(rndx,rndy))

    else
        if self.isShakeing==true then
            if self.parent then
                self.bgLayer:setPosition(ccp(0,0))
             end
            self.isShakeing=false
        end
    end
end

-- 不显示数据处理中
function defenceEnemyTab1:hideDataProcessing()
	if self.dataProcessingBg then
		self.dataProcessingBg:setPosition(ccp(-9999,-9999))
		self.dataProcessingBg:setVisible(false)
	end
end

-- 飘字及盖章效果
function defenceEnemyTab1:showEndEff(forcePlayEff)
    local result = defenceEnemyVoApi:getBattleResultFlag()
    local tipStr
    local spStr
    if (defenceEnemyVoApi:getDefenceEndFlag() == 1 and (result == 1 or result == 2)) or forcePlayEff then
        self:stopTopAction()
        self:hideDataProcessing()

        if result == 1 then
            tipStr = getlocal("rebelReactor_lb24")
            spStr = "acDE_winFlag_en.png"
            if G_is3KwanPlat() then
                spStr = "acDE_winFlag_cn.png"
            end
        elseif result == 2 then
            tipStr = getlocal("fight_defeated")
            spStr = "acDE_loseFlag_en.png"
            if G_is3KwanPlat() then
                spStr = "acDE_loseFlag_cn.png"
            end
        end
    end

    if tipStr then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 28)
    end

    if spStr then
        -- 底下的内容不让点了
        local function nilFunc()
        end
        local touchBlock = G_addScale9Sp(self.bgLayer, ccp(0, 5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, self.tvH), {layerNum=self.layerNum, anchorCcp=ccp(0,0), childNum=8, touchNum=5, opacity=180, callFun=nilFunc})

        -- 盖章
        local stampSp=LuaCCSprite:createWithSpriteFrameName(spStr, nilFunc)
        stampSp:setAnchorPoint(ccp(0.5, 0.5))
        stampSp:setPosition(ccp(G_SW/2, (G_SH - 550)/2))
        self.bgLayer:addChild(stampSp, 9)
        stampSp:setOpacity(0)
        stampSp:setScale(3)

        local fade = CCFadeTo:create(0.3, 255)
        local scale = CCScaleTo:create(0.3, 2)

        local spawn1 = G_getActionSpawn({fade,scale})
        local stampSeq = G_getActionSequence({spawn1})
        stampSp:runAction(stampSeq)
    end
end

-- 顶部的动画
function defenceEnemyTab1:showTopEff()
    if self.lbBg then
        local lbBgWidth = G_getW(self.lbBg)

        -- 第一块
        local function animationEnd()
            if self.moveSp then
                self.moveSp:setPositionX(lbBgWidth)
            end
        end

        local acArr=CCArray:create()
        local moveTo = CCMoveTo:create(2,ccp(0, G_getH(self.lbBg)/2))
        local callFunc=CCCallFunc:create(animationEnd)
        acArr:addObject(moveTo)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        self.moveSp:runAction(repeatForever)

        -- 第二块
        local function animationEnd1()
            if self.moveSp1 then
                self.moveSp1:setPositionX(lbBgWidth)
            end
        end

        local acArr1=CCArray:create()
        local moveTo1 = CCMoveTo:create(2,ccp(0, G_getH(self.lbBg)/2))
        local callFunc1=CCCallFunc:create(animationEnd1)
        acArr1:addObject(moveTo1)
        acArr1:addObject(callFunc1)
        local seq1=CCSequence:create(acArr1)
        local repeatForever1=CCRepeatForever:create(seq1)
        self.moveSp1:runAction(repeatForever1)

        -- 叹号
        local warnEffSp = G_addOneEff(self.warnIcon, getCenterPoint(self.warnIcon), 10, "acDE_effWarn_",{delay=0.1,isblend=false})
        warnEffSp:setScale(1.2)
    end
end

-- 扫光
function defenceEnemyTab1:showSGEff()
    if self.lbBg then
        local sgSp = CCSprite:createWithSpriteFrameName("acDE_SG.png")
        sgSp:setPosition(ccp(G_getW(self.lbBg), G_getH(self.lbBg)/2))
        sgSp:setAnchorPoint(ccp(0, 0.5))
        self.lbBg:addChild(sgSp, 4)

        local function animationEnd()
            if sgSp then
                sgSp:removeFromParentAndCleanup(true)
                sgSp = nil
            end
        end

        local acArr=CCArray:create()
        local moveTo = CCMoveTo:create(2,ccp(0 - G_getW(sgSp), G_getH(self.lbBg)/2))
        local callFunc=CCCallFunc:create(animationEnd)
        acArr:addObject(moveTo)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        sgSp:runAction(seq)
    end
end

-- 界面刷新
function defenceEnemyTab1:updateUI()
    self.fleetIndexTab = G_clone(tankVoApi:getDefenceEnemyFleetIndexTb()) -- 作战部队的排列顺序
    self.troopsStatusTb = defenceEnemyVoApi:getTroopsStatus()
    if self and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function defenceEnemyTab1:dispose()
    spriteController:removePlist("public/platWar/platWarImage.plist")
    spriteController:removeTexture("public/platWar/platWarImage.pvr.ccz")

    spriteController:removePlist("public/serverWarLocal/serverWarLocalImage1.plist")
    spriteController:removeTexture("public/serverWarLocal/serverWarLocalImage1.pvr.ccz")

    spriteController:removePlist("public/serverWarLocal/serverWarLocalImage2.plist")
    spriteController:removeTexture("public/serverWarLocal/serverWarLocalImage2.pvr.ccz")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/defenceEnemy/acDE_tab1Banner.jpg")

    self.layerNum = nil
    self.leftTimeLb = nil
    self.fleetIndexTab = nil
    self.nextRoundReachTime = nil
    self.nextRoundNum = nil
    self.tvW = nil
    self.tvH = nil
    self.tv = nil
    self.lbBg = nil
    self.topCenterLb = nil
    self.typeAndLvLb = nil
    self.battlePointLb = nil
    self.moveSp = nil
    self.moveSp1 = nil
    self.warnIcon = nil
    self.redPoint = nil
    self.effLayer = nil
    self.fireList = nil
    self.dataProcessingBg = nil
    self.ShakeStTime = 0
    self.endFlag = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end